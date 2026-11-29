-- 90-%-Ausweichen mit vollständiger Prüfung der Spieler-Kollisionsbox.
local function box_is_clear(player, pos)
 local props = player:get_properties() or {}
 local box = props.collisionbox or {-0.3, 0, -0.3, 0.3, 1.7, 0.3}
 local minp = {x = pos.x + box[1] + 0.02, y = pos.y + box[2] + 0.02, z = pos.z + box[3] + 0.02}
 local maxp = {x = pos.x + box[4] - 0.02, y = pos.y + box[5] - 0.02, z = pos.z + box[6] - 0.02}
 for x = math.floor(minp.x), math.floor(maxp.x) do
  for y = math.floor(minp.y), math.floor(maxp.y) do
   for z = math.floor(minp.z), math.floor(maxp.z) do
    local node = core.get_node_or_nil({x=x,y=y,z=z})
    if not node or node.name == "ignore" then return false end
    local def = core.registered_nodes[node.name]
    if not def or def.walkable then return false end
   end
  end
 end
 return true
end

function cool_rope.try_dodge(player)
 if not cool_rope.has_powers(player) or math.random() > 0.90 then return false end
 local pos = player:get_pos()
 if not pos then return false end
 local look = player:get_look_dir()
 local right = {x = -look.z, y = 0, z = look.x}
 if vector.length(right) < 0.01 then
  local yaw = player:get_look_horizontal()
  right = {x=math.cos(yaw), y=0, z=math.sin(yaw)}
 else
  right = vector.normalize(right)
 end
 local candidates = {
  vector.add(pos, right),
  vector.subtract(pos, right),
 }
 local valid = {}
 for _, target in ipairs(candidates) do
  if box_is_clear(player, target) then valid[#valid + 1] = target end
 end
 if #valid == 0 then return false end
 local target = valid[math.random(#valid)]
 player:set_pos(target)
 player:set_velocity({x=0,y=0,z=0})
 cool_rope.particles(pos, "cool_rope_white.png", 7)
 return true
end
