local function empty_main_hand(player)
 local inventory = player:get_inventory()
 local stack = inventory and inventory:get_stack("main", player:get_wield_index())
 return stack ~= nil and stack:is_empty()
end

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
 local name = player:get_player_name()
 if not cool_rope.has_powers(player) or not empty_main_hand(player) then return false end
 if cool_rope.webs[name] or cool_rope.projectiles[name] then return false end
 local origin = vector.add(player:get_pos(), {x=0,y=1.35,z=0})
 local direction = player:get_look_dir()
 local target = ray_target(player)
 local data = core.serialize({owner=name, target=target and target.object and "object" or "node"})
 local projectile = core.add_entity(origin, "cool_rope:web_projectile", data)
 if not projectile then return false end
 cool_rope.projectiles[name] = projectile
 projectile:set_velocity(vector.multiply(direction, cool_rope.settings.projectile_speed))
 return true
end

function cool_rope.attach_web(player, anchor)
 local name = player:get_player_name()
 local old = cool_rope.webs[name]
 if old and old.anchor and old.anchor:get_luaentity() then old.anchor:remove() end
 cool_rope.webs[name] = nil
 cool_rope.projectiles[name] = nil
 local anchor_pos = anchor and anchor:get_pos()
 if not anchor_pos then return end
 local distance = vector.distance(player:get_pos(), anchor_pos)
 cool_rope.webs[name] = {
  anchor=anchor,
  length=math.max(2, math.min(cool_rope.settings.max_range, distance * 0.97)),
  line_timer=0,
  reeling=true,
 }
end

function cool_rope.stop_web(name)
 local web = cool_rope.webs[name]
 if web then
  if web.anchor and web.anchor:get_luaentity() then web.anchor:remove() end
  cool_rope.webs[name] = nil
 end
 local projectile = cool_rope.projectiles[name]
 if projectile then
  if projectile:get_pos() then projectile:remove() end
  cool_rope.projectiles[name] = nil
 end
end

function cool_rope.update_swing(player, dt)
 local name = player:get_player_name()
 local web = cool_rope.webs[name]
 if not web then return end
 if not web.anchor or not web.anchor:get_pos() then cool_rope.webs[name] = nil; return end
 local position, anchor_pos = player:get_pos(), web.anchor:get_pos()
 local delta = vector.subtract(position, anchor_pos)
 local distance = vector.length(delta)
 if distance > cool_rope.settings.max_range + 2 then cool_rope.stop_web(name); return end
 if distance > 0.01 then
  local outward = vector.divide(delta, distance)
  local velocity = player:get_velocity()
  local radial_velocity = vector.dot(velocity, outward)

  -- A rope cannot push the player outward once taut; preserve sideways speed
  -- to create a pendulum instead of snapping the player to the anchor.
  if distance >= web.length and radial_velocity > 0 then
   velocity = vector.subtract(velocity, vector.multiply(outward, radial_velocity))
   player:set_velocity(velocity)
  end

  if web.reeling then
   web.length = math.max(2, web.length - 5 * dt)
   -- Smooth inward acceleration while held, with a speed cap to avoid runaway.
   local inward_speed = math.max(0, -vector.dot(velocity, outward))
   if inward_speed < 10 then
    player:add_velocity(vector.multiply(outward, -math.min(8, (10 - inward_speed) * 2) * dt))
   end
  end

  local stretch = math.max(0, distance - web.length)
  if stretch > 0 then
   local correction = math.min(30, stretch * 14)
   player:add_velocity(vector.multiply(outward, -correction * dt))
  end
 end
 web.line_timer = (web.line_timer or 0) + dt
 if web.line_timer >= 0.08 then
  web.line_timer = 0
  cool_rope.draw_web_line(position, anchor_pos)
 end
end
