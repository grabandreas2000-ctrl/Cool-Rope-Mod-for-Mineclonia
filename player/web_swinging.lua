local function ray_target(player)
 local eye = vector.add(player:get_pos(), {x=0, y=1.5, z=0})
 local dir = player:get_look_dir()
 local finish = vector.add(eye, vector.multiply(dir, cool_rope.settings.max_range))
 local ray = core.raycast(eye, finish, true, true)
 for hit in ray do
  if hit.type == "node" and hit.under then
   local point = hit.intersection_point or vector.add(hit.under, {x=0.5,y=0.5,z=0.5})
   if vector.distance(eye, point) > cool_rope.settings.hand_range then return point end
   return nil
  elseif hit.type == "object" and hit.ref and hit.ref ~= player then
   local p = hit.ref:get_pos()
   if p and vector.distance(eye, p) > cool_rope.settings.hand_range then
    return {object=hit.ref, pos=p}
   end
   return nil
  end
 end
 return nil
end

function cool_rope.try_web_shot(player)
 -- Don't require an empty hand: mobile and Mineclonia controls can report
 -- a wielded item even when the player is trying to use the web ability.
 if not cool_rope.has_powers(player) then return false end
 local target = ray_target(player)
 if not target then return false end
 local pos = player:get_pos()
 local dir = player:get_look_dir()
 local data = core.serialize({owner=player:get_player_name(), target=target.object and "object" or "node"})
 local obj = core.add_entity(vector.add(pos, {x=0,y=1.35,z=0}), "cool_rope:web_projectile", data)
 if not obj then return false end
 obj:set_velocity(vector.multiply(dir, cool_rope.settings.projectile_speed))
 return true
end

function cool_rope.attach_web(player, anchor)
 local name = player:get_player_name()
 cool_rope.stop_web(name)
 local anchor_pos = anchor and anchor:get_pos()
 if not anchor_pos then return end
 local distance = vector.distance(player:get_pos(), anchor_pos)
 -- A little initial tension makes the line respond as soon as the player swings.
 cool_rope.webs[name] = {
  anchor=anchor,
  length=math.max(2, math.min(cool_rope.settings.max_range, distance * 0.96)),
  line_timer=0,
 }
end

function cool_rope.stop_web(name)
 local web = cool_rope.webs[name]
 if web then
  if web.anchor and web.anchor:get_luaentity() then web.anchor:remove() end
  cool_rope.webs[name] = nil
 end
end

function cool_rope.update_swing(player, dt)
 local name = player:get_player_name()
 local web = cool_rope.webs[name]
 if not web then return end
 if not web.anchor or not web.anchor:get_pos() then cool_rope.webs[name] = nil; return end
 local p, a = player:get_pos(), web.anchor:get_pos()
 local delta = vector.subtract(p, a)
 local dist = vector.length(delta)
 if dist > cool_rope.settings.max_range + 2 then cool_rope.stop_web(name); return end
 if dist > 0.01 then
  local outward = vector.divide(delta, dist)
  local velocity = player:get_velocity()
  -- Remove velocity that stretches the rope, retaining tangential momentum.
  local radial = vector.dot(velocity, outward)
  if dist >= web.length and radial > 0 then
   velocity = vector.subtract(velocity, vector.multiply(outward, radial))
   player:set_velocity(velocity)
  end
  -- Gently pull back if the player moved beyond the rope length.
  local stretch = math.max(0, dist - web.length)
  if stretch > 0 then
   local correction = math.min(18, stretch * 10)
   player:add_velocity(vector.multiply(outward, -correction * dt))
  end
 end
 web.line_timer = (web.line_timer or 0) + dt
 if web.line_timer >= 0.08 then
  web.line_timer = 0
  cool_rope.draw_web_line(p, a)
 end
end
