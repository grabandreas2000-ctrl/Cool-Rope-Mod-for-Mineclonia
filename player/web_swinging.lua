local function empty_main_hand(player)
    local inventory = player:get_inventory()
    local stack = inventory and inventory:get_stack("main", player:get_wield_index())
    return stack ~= nil and stack:is_empty()
end

local function ray_target(player)
    local player_pos = player:get_pos()
    if not player_pos then return nil end
    local eye = vector.add(player_pos, {x=0,y=1.5,z=0})
    local look = player:get_look_dir()
    local finish = vector.add(eye, vector.multiply(look, cool_rope.settings.max_range))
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
    -- The caller replaces any old shot first. This guard also protects against
    -- duplicate input events and delayed callbacks creating a second projectile.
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
        cool_rope.webs[name] = nil
        if web.anchor and web.anchor:get_pos() then web.anchor:remove() end
    end
    local projectile = cool_rope.projectiles[name]
    cool_rope.projectiles[name] = nil
    if projectile and projectile:get_pos() then projectile:remove() end
end

function cool_rope.update_swing(player, dt)
    local name = player:get_player_name()
    local web = cool_rope.webs[name]
    if not web then return end
    local anchor_pos = web.anchor and web.anchor:get_pos()
    if not anchor_pos then
        -- Clear the complete per-player web state so a lost anchor cannot leave
        -- the player marked as attached or affect the next shot.
        cool_rope.stop_web(name)
        return
    end

    local position = player:get_pos()
    if not position then
        cool_rope.stop_web(name)
        return
    end
    dt = math.min(math.max(dt, 0), 0.1)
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
        local tangent_velocity = vector.subtract(velocity, vector.multiply(outward, radial_velocity))

        -- A taut rope removes only outward radial velocity. Tangential momentum
        -- is retained, allowing gravity to produce a natural pendulum arc.
        if distance >= web.length and radial_velocity > 0 then
            velocity = vector.subtract(velocity, vector.multiply(outward, radial_velocity))
            player:set_velocity(velocity)
            radial_velocity = 0
        end

        -- Reel in more strongly while keeping acceleration capped. The small
        -- tangential drag damps oscillation without cancelling swing momentum.
        web.length = math.max(2, web.length - 5.5 * dt)
        local inward_speed = math.max(0, -radial_velocity)
        if inward_speed < 18 then
            local pull = math.min(30, (18 - inward_speed) * 2.5)
            player:add_velocity(vector.multiply(outward, -pull * dt))
        end
        if vector.length(tangent_velocity) > 0.01 then
            player:add_velocity(vector.multiply(tangent_velocity, -0.035 * dt))
        end

        -- Damped rope tension responds to both extension and outward motion,
        -- and acts only along the rope so it does not erase tangential speed.
        local stretch = math.max(0, distance - web.length)
        if stretch > 0 then
            local outward_speed = math.max(0, radial_velocity)
            local tension = math.min(60, stretch * 24 + outward_speed * 6)
            player:add_velocity(vector.multiply(outward, -tension * dt))
        end
    end

    web.line_timer = (web.line_timer or 0) + dt
    if web.line_timer >= 0.06 then
        web.line_timer = 0
        cool_rope.draw_web_line(position, anchor_pos)
    end
end
