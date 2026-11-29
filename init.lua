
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

cool_rope.settings = {
    enabled = core.settings:get_bool("cool_rope_enabled", true),

    projectile_speed =
        core.settings:get("cool_rope_projectile_speed")
        and tonumber(core.settings:get("cool_rope_projectile_speed"))
        or 24,

    max_range =
        core.settings:get("cool_rope_max_range")
        and tonumber(core.settings:get("cool_rope_max_range"))
        or 30,

    hand_range =
        tonumber(core.settings:get("mcl_hand_range") or "")
        or tonumber(core.settings:get("cool_rope_hand_range") or "")
        or 4.5,

    swing_strength =
        core.settings:get("cool_rope_swing_strength")
        and tonumber(core.settings:get("cool_rope_swing_strength"))
        or 9,

    spawn_chance =
        core.settings:get("cool_rope_super_hero_spawn_chance")
        and tonumber(core.settings:get("cool_rope_super_hero_spawn_chance"))
        or 0.05,
}

for _, file in ipairs({
    "player/persistence.lua",
    "player/abilities.lua",
    "player/dodge.lua",
    "player/damage.lua",
    "player/combat.lua",
    "player/hero_sense.lua",
    "player/web_fetter.lua",
    "player/web_swinging.lua",
    "player/wall_crawling.lua",

    "entities/web_anchor.lua",
    "entities/web_projectile.lua",
    "entities/radioactive_creature.lua",
    "entities/web_knot.lua",

    "items/super_hero_restore.lua",
    "hud/super_hero_hud.lua",

    "effects/particles.lua"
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
    local m = player:get_meta()

    if m:get_int("cool_rope_ever_bitten") == 1
    and m:get_int("cool_rope_active") == 0 then
        cool_rope.give_restore(player)
    end
end)

core.register_globalstep(function(dt)
    if not cool_rope.settings.enabled then
        return
    end

    local step = dt

    for _, player in ipairs(core.get_connected_players()) do
        local name = player:get_player_name()
        local state = cool_rope.players[name]

        if state and state.active then
            local controls = player:get_player_control()
            local pressed = controls.place == true

            if pressed and not state.place_was_down then
                cool_rope.try_web_shot(player)

            elseif not pressed and state.place_was_down then
                cool_rope.stop_web(name)
            end

            state.place_was_down = pressed

            cool_rope.update_swing(player, step)
            cool_rope.update_wall_crawl(player, controls, step)
            cool_rope.update_spider_sense(player, step)
            cool_rope.update_abilities(player, step, controls)
            cool_rope.update_hud(player)
        end
    end

    cool_rope.update_webbed()
end)

core.log("action", "[cool_rope] Cool Rope Mod for Mineclonia loaded")

core.register_chatcommand("cool_rope_test_spider", {
    description = "Spawnt eine Test-Kreatur für Cool Rope",
    privs = {server = true},

    func = function(name)
        local player = core.get_player_by_name(name)

        if not player then
            return false, "Spieler nicht gefunden."
        end

        local pos = vector.add(
            player:get_pos(),
            {x = 0, y = 1, z = 2}
        )

        core.add_entity(pos, "cool_rope:super_hero_creature")

        return true,
            "Test-Kreatur gespawnt. Mit ihr interagieren, um die Kräfte zu testen."
    end,
})
