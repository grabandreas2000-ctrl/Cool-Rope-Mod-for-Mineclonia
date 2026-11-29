local function ray_target(player)
 local eye = vector.add(player:get_pos(), {x=0,y=1.5,z=0})
 local finish = vector.add(eye, vector.multiply(player:get_look_dir(), cool_rope.settings.max_range))
 local ray = core.raycast(eye, finish, true, true)
 for hit in ray do
  if hit.type == "node" and hit.under then
   return hit.intersection_point or vector.add(hit.under, {x=0.5,y=0.5,z=0.5})
  elseif hit.type == "object" and hit.ref and hit.ref ~= player then
   local pos = hit.ref:get_pos()
   if pos then return {object=hit.ref, pos=pos} end
  end
 end
 return nil
end

function cool_rope.try_web_shot(player)
 if not cool_rope.has_powers(player) then return false end
 local origin = vector.add(player:get_pos(), {x=0,y=1.35,z=0})
 local dir = player:get_look_dir()
 local target = ray_target(player)
 -- Fire even when the ray has no immediate target: the moving projectile can
 -- still hit geometry as it travels, which makes touch taps feel responsive.
 local data = core.serialize({owner=player:get_player_name(), target=target and target.object and "object" or "node"})
 local obj = core.add_entity(origin, "cool_rope:web_projectile", data)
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
 cool_rope.webs[name] = {
  anchor=anchor,
  length=math.max(2, math.min(cool_rope.settings.max_range, distance * 0.97)),
  line_timer=0,
  reeling=false,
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
  -- Enforce the rope constraint without removing tangential swing momentum.
  local radial = vector.dot(velocity, outward)
  if dist >= web.length and radial > 0 then
   velocity = vector.subtract(velocity, vector.multiply(outward, radial))
   player:set_velocity(velocity)
  end
  local stretch = math.max(0, dist - web.length)
  if stretch > 0 then
   local correction = math.min(24, stretch * 12)
   player:add_velocity(vector.multiply(outward, -correction * dt))
  end
  if web.reeling then
   web.length = math.max(2, web.length - 7 * dt)
   player:add_velocity(vector.multiply(outward, -math.min(12, 8 * dt)))
  end
 end
 web.line_timer = (web.line_timer or 0) + dt
 if web.line_timer >= 0.08 then
  web.line_timer = 0
  cool_rope.draw_web_line(p, a)
 end
end
