local function empty_main_hand(player)
    local inventory = player:get_inventory()
    local stack = inventory and inventory:get_stack("main", player:get_wield_index())
    return stack ~= nil and stack:is_empty()
end

local function ray_target(player)
    local player_pos = player:get_pos()
    if not player_pos then return nil end
    local eye = vector.add(player_pos, {x=0,y=1.5,z=0})
    local finish = vector.add(eye, vector.multiply(player:get_look_dir(), cool_rope.settings.max_range))
    for hit in core.raycast(eye, finish, true, true) do
        if hit.type == "node" and hit.under then
            return hit
        elseif hit.type == "object" and hit.ref and hit.ref ~= player then
            return hit
        end
    end
    return nil
end

function cool_rope.try_web_shot(player)
    local name = player:get_player_name()
    if not cool_rope.has_powers(player) or not empty_main_hand(player) then return false end
    if cool_rope.webs[name] or cool_rope.projectiles[name] then return false end

    local player_pos = player:get_pos()
    if not player_pos then return false end
    local origin = vector.add(player_pos, {x=0,y=1.35,z=0})
    local direction = player:get_look_dir()
    local target = ray_target(player)
    local shot_id = (cool_rope.shot_ids[name] or 0) + 1
    cool_rope.shot_ids[name] = shot_id
    local projectile = core.add_entity(origin, "cool_rope:web_projectile", core.serialize({
        owner=name,
        shot_id=shot_id,
        target_type=target and target.type or nil,
    }))
    if not projectile then return false end

    cool_rope.projectiles[name] = projectile
    projectile:set_velocity(vector.multiply(direction, cool_rope.settings.projectile_speed))
    return true
end

function cool_rope.is_current_web_shot(name, shot_id, object)
    return name ~= nil and shot_id ~= nil
        and cool_rope.shot_ids[name] == shot_id
        and cool_rope.projectiles[name] == object
end

function cool_rope.clear_web_projectile(name, shot_id, object)
    if not cool_rope.is_current_web_shot(name, shot_id, object) then return end
    cool_rope.projectiles[name] = nil
    local state = cool_rope.players[name]
    local web = cool_rope.webs[name]
    if state and (not web or web.shot_id ~= shot_id) then
        state.web_active = false
    end
end

function cool_rope.attach_web(player, anchor, shot_id, projectile)
    if not player or not anchor then return false end
    local name = player:get_player_name()
    if not cool_rope.is_current_web_shot(name, shot_id, projectile) then
        anchor:remove()
        return false
    end
    local state = cool_rope.players[name]
    local anchor_pos = anchor:get_pos()
    local player_pos = player:get_pos()
    if not state or not state.active or not state.web_active or not anchor_pos or not player_pos then
        anchor:remove()
        cool_rope.clear_web_projectile(name, shot_id, projectile)
        return false
    end

    local old = cool_rope.webs[name]
    if old and old.anchor then old.anchor:remove() end
    local distance = vector.distance(player_pos, anchor_pos)
    cool_rope.webs[name] = {
        anchor=anchor,
        shot_id=shot_id,
        length=math.max(2, math.min(cool_rope.settings.max_range, distance * 0.98)),
        line_timer=0,
    }
    cool_rope.clear_web_projectile(name, shot_id, projectile)
    return true
end

function cool_rope.stop_web(name)
    -- Invalidate callbacks from any projectile that was removed or already hit.
    cool_rope.shot_ids[name] = (cool_rope.shot_ids[name] or 0) + 1
    local state = cool_rope.players[name]
    if state then state.web_active = false end
    local web = cool_rope.webs[name]
    if web then
        if web.anchor then web.anchor:remove() end
        cool_rope.webs[name] = nil
    end
    local projectile = cool_rope.projectiles[name]
    cool_rope.projectiles[name] = nil
    if projectile and projectile:get_pos() then projectile:remove() end
end

function cool_rope.update_swing(player, dt)
    local name = player:get_player_name()
    local web = cool_rope.webs[name]
    if not web then return end
    if not web.anchor or not web.anchor:get_pos() then
        cool_rope.webs[name] = nil
        local state = cool_rope.players[name]
        if state then state.web_active = false end
        return
    end

    local position, anchor_pos = player:get_pos(), web.anchor:get_pos()
    if not position or not anchor_pos then
        cool_rope.stop_web(name)
        return
    end
    local delta = vector.subtract(position, anchor_pos)
    local distance = vector.length(delta)
    if distance > cool_rope.settings.max_range + 2 then
        cool_rope.stop_web(name)
        return
    end

    if distance > 0.01 then
        local outward = vector.divide(delta, distance)
        local velocity = player:get_velocity() or {x=0,y=0,z=0}
        local radial_velocity = vector.dot(velocity, outward)

        -- A taut rope constrains only motion along its length, preserving the
        -- tangential velocity needed for a natural pendulum swing.
        if distance >= web.length and radial_velocity > 0 then
            velocity = vector.subtract(velocity, vector.multiply(outward, radial_velocity))
            player:set_velocity(velocity)
            radial_velocity = 0
        end

        -- Reel in decisively, but smoothly: shorten the rope and accelerate
        -- toward the anchor until the player reaches a safe inward speed.
        web.length = math.max(2, web.length - 4.5 * dt)
        local inward_speed = math.max(0, -radial_velocity)
        if inward_speed < 14 then
            local pull = math.min(22, (14 - inward_speed) * 2.2)
            player:add_velocity(vector.multiply(outward, -pull * dt))
        end

        -- Rope tension increases with stretch and outward speed. This acts like
        -- a damped spring, rather than snapping the player back to the rope.
        local stretch = math.max(0, distance - web.length)
        if stretch > 0 then
            local outward_speed = math.max(0, radial_velocity)
            local tension = math.min(48, stretch * 20 + outward_speed * 5)
            player:add_velocity(vector.multiply(outward, -tension * dt))
        end
    end

    web.line_timer = (web.line_timer or 0) + dt
    if web.line_timer >= 0.06 then
        web.line_timer = 0
        cool_rope.draw_web_line(position, anchor_pos)
    end
end
