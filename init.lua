local modpath = core.get_modpath(core.get_current_modname())

cool_rope = {
    modpath = modpath,
    players = {},
    webs = {},
    accum = 0
}

local S = core.get_translator and core.get_translator("cool_rope")
    or function(s) return s end
cool_rope.S = S

local configured_spawn_chance = tonumber(core.settings:get("cool_rope_spider_spawn_chance"))
    or tonumber(core.settings:get("cool_rope_super_hero_spawn_chance")) or 0.05

cool_rope.settings = {
    enabled = core.settings:get_bool("cool_rope_enabled", true),
    projectile_speed = tonumber(core.settings:get("cool_rope_projectile_speed")) or 24,
    max_range = tonumber(core.settings:get("cool_rope_max_range")) or 30,
    hand_range = tonumber(core.settings:get("mcl_hand_range") or "")
        or tonumber(core.settings:get("cool_rope_hand_range") or "") or 4.5,
    swing_strength = tonumber(core.settings:get("cool_rope_swing_strength")) or 9,
    spawn_chance = configured_spawn_chance,
}

for _, file in ipairs({
    "player/persistence.lua", "player/abilities.lua", "player/dodge.lua",
    "player/damage.lua", "player/combat.lua", "player/hero_sense.lua",
    "player/web_fetter.lua", "player/web_swinging.lua", "player/wall_crawling.lua",
    "entities/web_anchor.lua", "entities/web_projectile.lua",
    "entities/radioactive_creature.lua", "entities/web_knot.lua",
    "items/super_hero_restore.lua", "hud/super_hero_hud.lua", "effects/particles.lua"
}) do
    dofile(modpath .. "/" .. file)
end

core.register_on_joinplayer(function(player)
    cool_rope.load_player(player)
    cool_rope.update_hud(player)
end)
core.register_on_leaveplayer(function(player)
    cool_rope.stop_web(player:get_player_name())
    cool_rope.remove_hud(player)
    cool_rope.players[player:get_player_name()] = nil
end)
core.register_on_dieplayer(function(player)
    cool_rope.deactivate(player, false)
end)
core.register_on_respawnplayer(function(player)
    local meta = player:get_meta()
    if meta:get_int("cool_rope_ever_bitten") == 1 and meta:get_int("cool_rope_active") == 0 then
        cool_rope.give_restore(player)
    end
end)

core.register_globalstep(function(dt)
    if not cool_rope.settings.enabled then return end
    local limit = tonumber(core.get_mapgen_setting("mapgen_limit")) or 31000
    for _, player in ipairs(core.get_connected_players()) do
        local pos = player:get_pos()
        if pos and pos.y <= -limit + 8 and player:get_hp() > 0 then
            player:set_hp(0, {type="void", from="cool_rope_void"})
        end

        local name = player:get_player_name()
        local state = cool_rope.players[name]
        if state and state.active then
            local controls = player:get_player_control()
            local place_pressed = controls.place == true
            local dig_pressed = controls.dig == true

            -- Right-click / place edge fires only with an empty main hand.
            if place_pressed and not state.place_was_down then
                if cool_rope.webs[name] then
                    local web = cool_rope.webs[name]
                    web.reeling = not web.reeling
                else
                    cool_rope.try_web_shot(player)
                end
            end
            -- Left-click / dig edge releases the attached line.
            if dig_pressed and not state.dig_was_down and cool_rope.webs[name] then
                cool_rope.stop_web(name)
            end

            state.place_was_down = place_pressed
            state.dig_was_down = dig_pressed
            cool_rope.update_swing(player, dt)
            cool_rope.update_wall_crawl(player, controls, dt)
            cool_rope.update_spider_sense(player, dt)
            cool_rope.update_abilities(player, dt, controls)
            cool_rope.update_hud(player)
        end
    end
    cool_rope.update_webbed()
end)

core.log("action", "[cool_rope] Cool Rope loaded")

core.register_chatcommand("cool_rope_test_spider", {
    description = "Spawn a test radioactive crawler",
    privs = {server = true},
    func = function(name)
        local player = core.get_player_by_name(name)
        if not player then return false, "Player not found." end
        local pos = vector.add(player:get_pos(), {x=0, y=1, z=2})
        local obj = core.add_entity(pos, "cool_rope:radioactive_spider")
        if not obj then return false, "Could not spawn the crawler here." end
        return true, "Test crawler spawned. Interact with it to activate the abilities."
    end,
})
