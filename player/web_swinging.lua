local function empty_main_hand(player)
 local inv = player:get_inventory()
 local stack = inv and inv:get_stack("main", player:get_wield_index())
 return stack ~= nil and stack:is_empty()
end
local function ray_target(player)
 local eye = vector.add(player:get_pos(), {x=0, y=1.5, z=0})
 local dir = player:get_look_dir()
 local finish = vector.add(eye, vector.multiply(dir, cool_rope.settings.max_range))
 local ray = core.raycast(eye, finish, true, true)
 for hit in ray do
  if hit.type == "node" and hit.under then
   local dist = vector.distance(eye, hit.intersection_point or hit.under)
   if dist > cool_rope.settings.hand_range then return hit.intersection_point or hit.under end
   return nil
  elseif hit.type == "object" and hit.ref and hit.ref ~= player then
   local p = hit.ref:get_pos()
   if p and vector.distance(eye, p) > cool_rope.settings.hand_range then
    return { object = hit.ref, pos = p }
   end
   return nil
  end
 end
 return nil
end
function cool_rope.try_web_shot(player)
 if not cool_rope.has_powers(player) or not empty_main_hand(player) then return end
 local target = ray_target(player)
 if not target then return end
 local pos = player:get_pos()
 local dir = player:get_look_dir()
 local obj = core.add_entity(vector.add(pos, {x=0,y=1.35,z=0}), "cool_rope:web_projectile", core.serialize({ owner = player:get_player_name(), target = target.object and "object" or "node" }))
 if obj then obj:set_velocity(vector.multiply(dir, cool_rope.settings.projectile_speed)) end
end
function cool_rope.attach_web(player, anchor)
 local name = player:get_player_name()
 cool_rope.stop_web(name)
 cool_rope.webs[name] = { anchor = anchor, length = math.min(cool_rope.settings.max_range, vector.distance(player:get_pos(), anchor:get_pos())), line_timer = 0 }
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
 local delta = vector.subtract(a, p)
 local dist = vector.length(delta)
 if dist > cool_rope.settings.max_range + 2 then cool_rope.stop_web(name); return end
 local vel = player:get_velocity()
 if dist > web.length and dist > 0.01 then
  local dir = vector.divide(delta, dist)
  local radial = vector.dot(vel, dir)
  if radial < 0 then
   local tangent = vector.subtract(vel, vector.multiply(dir, radial))
   player:set_velocity(tangent)
  end
  local pull = math.min(cool_rope.settings.swing_strength, (dist - web.length) * 3)
  player:add_velocity(vector.multiply(dir, pull * dt))
 end
 web.line_timer = (web.line_timer or 0) + dt
 if web.line_timer >= 0.10 then
  web.line_timer = 0
  cool_rope.draw_web_line(p, a)
 end
end
