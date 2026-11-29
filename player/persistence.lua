local function meta(player) return player:get_meta() end

function cool_rope.new_state(active)
    return {
        active=active == true, web_button_was_down=false, web_active=false,
        dig_was_down=false, regen=0, sense_timer=0, sense_cooldown=0,
        sense_active=false, wall=false, wall_detach_timer=0, ability_timer=0, hud=nil,
    }
end

function cool_rope.load_player(player)
    local m = meta(player)
    local active = m:get_int("cool_rope_active") == 1
    cool_rope.players[player:get_player_name()] = cool_rope.new_state(active)
    if active then cool_rope.apply_physics(player) end
end

function cool_rope.has_powers(player)
    local state = cool_rope.players[player:get_player_name()]
    return state ~= nil and state.active == true
end

function cool_rope.make_restore_stack(owner)
    local stack = ItemStack("cool_rope:spiderman_restore")
    stack:get_meta():set_string("cool_rope_owner", owner)
    stack:get_meta():set_string("description", "Personal ability restoration block (" .. owner .. ")")
    return stack
end

function cool_rope.give_restore(player)
    local m = meta(player)
    if m:get_int("cool_rope_restore_pending") == 1 then return end
    local inv = player:get_inventory()
    if not inv then return end
    local stack = cool_rope.make_restore_stack(player:get_player_name())
    local leftover = inv:add_item("main", stack)
    if not leftover:is_empty() then core.add_item(player:get_pos(), leftover) end
    m:set_int("cool_rope_restore_pending", 1)
end

function cool_rope.activate(player, from_restore)
    local m = meta(player)
    if not from_restore and m:get_int("cool_rope_ever_bitten") == 1 then return false end
    m:set_int("cool_rope_ever_bitten", 1)
    m:set_int("cool_rope_active", 1)
    m:set_int("cool_rope_restore_pending", 0)
    cool_rope.players[player:get_player_name()] = cool_rope.new_state(true)
    cool_rope.apply_physics(player)
    cool_rope.particles(player:get_pos(), "cool_rope_green.png", 24)
    cool_rope.update_hud(player)
    return true
end

function cool_rope.deactivate(player, give_restore)
    local name = player:get_player_name()
    local state = cool_rope.players[name]
    cool_rope.stop_web(name)
    if state then state.active=false; state.wall=false end
    cool_rope.restore_physics(player)
    meta(player):set_int("cool_rope_active", 0)
    cool_rope.remove_hud(player)
    if give_restore and meta(player):get_int("cool_rope_ever_bitten") == 1 then
        cool_rope.give_restore(player)
    end
end
