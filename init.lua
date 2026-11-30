local modpath = core.get_modpath(core.get_current_modname())

cool_rope = {
    modpath = modpath,
    players = {},
    webs = {},
    projectiles = {},
    shot_ids = {},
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
    max_range = tonumber(core.settings:get("cool_rope_max_range")) or 50,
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
    "items/super_hero_restore.lua", "items/hero_items.lua", "items/hero_swords.lua",
    "hud/super_hero_hud.lua", "effects/particles.lua"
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

local function shoot_fresh_web(player, name, state)
    cool_rope.stop_web(name)
    state.web_active = cool_rope.try_web_shot(player)
end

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
            local dig_down = controls.dig == true
            local place_down = controls.place == true

            -- PC left-click fires on its press edge. Every press replaces the
            -- player's existing projectile or rope with one new independent shot.
            if dig_down and not state.web_button_was_down then
                shoot_fresh_web(player, name, state)
            end
            state.web_button_was_down = dig_down

            -- A place/touch press removes the current web immediately. If it is
            -- a short mobile tap, the release starts a fresh shot; if the user
            -- holds it, mark it handled so release cannot accidentally re-fire.
            if place_down then
                if not state.web_place_was_down then
                    state.web_place_held = 0
                    state.web_place_handled = false
                    if state.web_active or cool_rope.webs[name] or cool_rope.projectiles[name] then
                        cool_rope.stop_web(name)
                    end
                end
                state.web_place_held = (state.web_place_held or 0) + dt
                if not state.web_place_handled and state.web_place_held >= 0.25 then
                    cool_rope.stop_web(name)
                    state.web_place_handled = true
                end
            elseif state.web_place_was_down and not state.web_place_handled then
                shoot_fresh_web(player, name, state)
            end
            state.web_place_was_down = place_down
            if not place_down then
                state.web_place_held = 0
                state.web_place_handled = false
            end

            cool_rope.update_swing(player, dt)
            cool_rope.update_wall_crawl(player, controls, dt)
            cool_rope.update_spider_sense(player, dt)
            cool_rope.update_abilities(player, dt, controls)
            cool_rope.update_hud(player)
        elseif state then
            state.web_button_was_down = false
            state.web_place_was_down = false
            state.web_place_held = 0
            state.web_place_handled = false
        end
    end
    cool_rope.update_webbed()
end)

core.log("action", "[cool_rope] Cool Rope loaded")

local function find_test_spawn(player)
    local origin = vector.round(player:get_pos())
    for radius = 0, 4 do
        for x = -radius, radius do
            for z = -radius, radius do
                if radius == 0 or math.abs(x) == radius or math.abs(z) == radius then
                    local ground_pos = {x=origin.x+x, y=origin.y-1, z=origin.z+z}
                    local spawn_pos = {x=origin.x+x, y=origin.y, z=origin.z+z}
                    local head_pos = {x=origin.x+x, y=origin.y+1, z=origin.z+z}
                    local ground = core.get_node_or_nil(ground_pos)
                    local floor_def = ground and core.registered_nodes[ground.name]
                    local feet = core.get_node_or_nil(spawn_pos)
                    local head = core.get_node_or_nil(head_pos)
                    local feet_def = feet and core.registered_nodes[feet.name]
                    local head_def = head and core.registered_nodes[head.name]
                    if floor_def and floor_def.walkable and feet_def and not feet_def.walkable
                        and head_def and not head_def.walkable then
                        return spawn_pos
                    end
                end
            end
        end
    end
    return vector.add(player:get_pos(), {x=0, y=1, z=0})
end

core.register_chatcommand("cool_rope_test_spider", {
    description = "Spawn a test radioactive crawler nearby",
    func = function(name)
        local player = core.get_player_by_name(name)
        if not player then return false, "Player not found." end
        local obj = core.add_entity(find_test_spawn(player), "cool_rope:radioactive_spider")
        if not obj then return false, "Could not spawn the crawler. Try standing in an open area." end
        return true, "Test crawler spawned nearby. Right-click it to activate the abilities."
    end,
})
