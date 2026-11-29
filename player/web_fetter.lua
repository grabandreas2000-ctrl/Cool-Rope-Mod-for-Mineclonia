-- Multiple mobs can be webbed independently.
cool_rope.webbed = cool_rope.webbed or {}

function cool_rope.fetter_object(obj, owner)
    if not obj or not obj:get_pos() or obj:is_player() then return false end
    local ent = obj:get_luaentity()
    if not ent then return false end
    local id = tostring(obj)
    local old = cool_rope.webbed[id]
    if old then
        old.until_time = math.max(old.until_time, core.get_us_time() + 6500000)
        return true
    end
    cool_rope.webbed[id] = {
        object = obj,
        velocity = obj:get_velocity() or {x=0,y=0,z=0},
        acceleration = obj:get_acceleration() or {x=0,y=0,z=0},
        until_time = core.get_us_time() + 6500000,
    }
    ent._cool_rope_webbed_until = core.get_us_time() + 6500000
    cool_rope.particles(obj:get_pos(), "cool_rope_white.png", 16)
    return true
end

function cool_rope.update_webbed()
    local now = core.get_us_time()
    for id, data in pairs(cool_rope.webbed) do
        local obj = data.object
        if not obj or not obj:get_pos() then
            cool_rope.webbed[id] = nil
        elseif now >= data.until_time then
            local ent = obj:get_luaentity()
            if ent then ent._cool_rope_webbed_until = nil end
            if obj.set_velocity then obj:set_velocity(data.velocity) end
            if obj.set_acceleration then obj:set_acceleration(data.acceleration) end
            cool_rope.webbed[id] = nil
        else
            if obj.set_velocity then obj:set_velocity({x=0,y=0,z=0}) end
            if obj.set_acceleration then obj:set_acceleration({x=0,y=0,z=0}) end
            data.line_timer = (data.line_timer or 0) + 0.05
            local pos = obj:get_pos()
            if pos and data.line_timer >= 0.15 then
                data.line_timer = 0
                cool_rope.draw_web_line({x=pos.x,y=pos.y-0.4,z=pos.z},{x=pos.x,y=pos.y+0.7,z=pos.z})
            end
        end
    end
end
