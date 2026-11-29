local function emit_web_particle(pos, size)
    core.add_particle({
        pos=pos,
        velocity={x=0,y=0,z=0},
        acceleration={x=0,y=0,z=0},
        expirationtime=0.18,
        size=size or 1.6,
        texture="cool_rope_white.png",
        glow=3,
    })
end

function cool_rope.particles(pos, texture, amount)
    core.add_particlespawner({
        amount=amount or 8,
        time=0.35,
        minpos=pos,
        maxpos=pos,
        minvel={x=-1,y=0,z=-1},
        maxvel={x=1,y=2,z=1},
        minacc={x=0,y=-1,z=0},
        maxacc={x=0,y=0,z=0},
        minexptime=0.3,
        maxexptime=0.8,
        minsize=1,
        maxsize=2,
        texture=texture,
    })
end

local function draw_thread(a, b, density, size)
    local distance = vector.distance(a, b)
    local count = math.max(1, math.min(28, math.ceil(distance * density)))
    local delta = vector.subtract(b, a)
    for i = 0, count do
        local point = vector.add(a, vector.multiply(delta, i / count))
        emit_web_particle(point, size)
    end
end

function cool_rope.draw_web_line(a, b)
    local delta = vector.subtract(b, a)
    local distance = vector.length(delta)
    if distance < 0.01 then return end

    -- Build a visible braided line with a light zig-zag mesh pattern. Offset
    -- perpendicular to the rope direction so the web reads clearly at a distance.
    local direction = vector.divide(delta, distance)
    local side = vector.cross(direction, {x=0,y=1,z=0})
    if vector.length(side) < 0.01 then
        side = vector.cross(direction, {x=1,y=0,z=0})
    end
    side = vector.multiply(vector.normalize(side), 0.045)
    local left_a, left_b = vector.subtract(a, side), vector.subtract(b, side)
    local right_a, right_b = vector.add(a, side), vector.add(b, side)

    draw_thread(a, b, 1.7, 1.8)
    draw_thread(left_a, left_b, 1.2, 1.3)
    draw_thread(right_a, right_b, 1.2, 1.3)

    local sections = math.max(2, math.min(10, math.ceil(distance / 1.4)))
    for i = 0, sections - 1 do
        local t1 = i / sections
        local t2 = (i + 1) / sections
        local p1 = vector.add(a, vector.multiply(delta, t1))
        local p2 = vector.add(a, vector.multiply(delta, t2))
        local start_point = (i % 2 == 0) and vector.subtract(p1, side) or vector.add(p1, side)
        local end_point = (i % 2 == 0) and vector.add(p2, side) or vector.subtract(p2, side)
        draw_thread(start_point, end_point, 3, 1.25)
    end
end
