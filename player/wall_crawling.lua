-- Wand- und Deckenbewegung über eine temporäre Null-Gravitation.
local dirs = {
 {x=1,y=0,z=0}, {x=-1,y=0,z=0}, {x=0,y=0,z=1}, {x=0,y=0,z=-1},
 {x=0,y=1,z=0}, {x=0,y=-1,z=0},
}
local function solid_near(pos, dir)
 local p = vector.add(pos, vector.multiply(dir, 0.72))
 local node = core.get_node_or_nil(vector.round(p))
 local def = node and core.registered_nodes[node.name]
 return def and def.walkable
end
function cool_rope.update_wall_crawl(player, controls, dt)
 local state = cool_rope.players[player:get_player_name()]
 if not state then return end
 if (state.wall_detach_timer or 0) > 0 then
  state.wall_detach_timer = math.max(0, state.wall_detach_timer - dt)
  if state.wall then cool_rope.apply_physics(player); state.wall=false; state.wall_normal=nil end
  return
 end
 if not controls.aux1 then
  if state.wall then
   cool_rope.apply_physics(player)
   state.wall = false
   state.wall_normal = nil
  end
  return
 end
 local pos = player:get_pos()
 local normal
 for _, dir in ipairs(dirs) do
  if solid_near(pos, dir) then normal = dir; break end
 end
 if not normal then
  if state.wall then cool_rope.apply_physics(player); state.wall=false; state.wall_normal=nil end
  return
 end
 state.wall = true
 state.wall_normal = normal
 cool_rope.apply_physics(player, 0)
 local look = player:get_look_dir()
 local forward = vector.subtract(look, vector.multiply(normal, vector.dot(look, normal)))
 if vector.length(forward) < 0.05 then
  if math.abs(normal.y) < 0.5 then forward = {x=0,y=1,z=0} else forward = {x=0,y=0,z=1} end
 end
 forward = vector.normalize(forward)
 local right = vector.normalize(vector.cross(normal, forward))
 local mx = controls.movement_x or 0
 local my = controls.movement_y or 0
 local velocity = vector.add(vector.multiply(right, mx * 3.5), vector.multiply(forward, my * 3.5))
 if controls.jump then
  cool_rope.apply_physics(player)
  player:set_velocity(vector.add(vector.multiply(normal, -5), {x=0,y=4,z=0}))
  state.wall_detach_timer = 0.35
  state.wall = false
  state.wall_normal = nil
 else
  player:set_velocity(velocity)
 end
end
