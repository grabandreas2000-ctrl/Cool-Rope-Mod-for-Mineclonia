local spider_mesh = "cool_rope_radioactive_spider.obj"
core.register_entity("cool_rope:radioactive_spider", {
 initial_properties={
  physical=true, collide_with_objects=true, pointable=true,
  collisionbox={-0.28,-0.12,-0.35,0.28,0.22,0.35},
  selectionbox={-0.32,-0.15,-0.4,0.32,0.25,0.4},
  visual="mesh", mesh=spider_mesh, textures={"cool_rope_radioactive_spider.png"},
  visual_size={x=1,y=1}, hp_max=3, makes_footstep_sound=false,
 },
 timer=0,
 on_step=function(self, dt)
  self.timer = self.timer + dt
  if self.timer >= 0.8 then
   self.timer = 0
   local pos = self.object:get_pos()
   if pos then cool_rope.particles(pos, "cool_rope_green.png", 3) end
  end
 end,
 on_rightclick=function(self, clicker)
  if clicker and clicker:is_player() and cool_rope.activate(clicker, false) then
   cool_rope.particles(self.object:get_pos(), "cool_rope_green.png", 24)
   self.object:remove()
  end
 end,
 on_punch=function(self, puncher)
  if puncher and puncher:is_player() and cool_rope.activate(puncher, false) then
   cool_rope.particles(self.object:get_pos(), "cool_rope_green.png", 24)
   self.object:remove()
  end
 end,
})

-- Try spawning around End-city ship materials. ABMs only run on loaded mapblocks,
-- so the chance is evaluated as players explore or visit loaded End structures.
local spawn_nodes = {}
for _, node_name in ipairs({
 "mcl_end:purpur_block",
 "mcl_end:purpur_pillar",
 "mcl_end:purpur_slab",
 "mcl_end:purpur_stairs",
 "mcl_end:end_stone_brick",
 "mcl_end:end_stone_bricks",
}) do
 if core.registered_nodes[node_name] then
  spawn_nodes[#spawn_nodes + 1] = node_name
 end
end

if #spawn_nodes > 0 then
 local chance = math.max(1, math.floor(1 / math.max(0.001, cool_rope.settings.spawn_chance)))
 core.register_abm({
  label="Cool Rope: radioactive crawler near End ships",
  nodenames=spawn_nodes,
  interval=20,
  chance=chance,
  catch_up=false,
  action=function(pos)
   if not cool_rope.settings.enabled or cool_rope.settings.spawn_chance <= 0 then return end
   for _, obj in ipairs(core.get_objects_inside_radius(pos, 24)) do
    local ent = obj:get_luaentity()
    if ent and ent.name == "cool_rope:radioactive_spider" then return end
   end
   -- Require two clear nodes above the structure surface so the creature isn't
   -- created inside the ship or hidden inside a solid block.
   local spawn = {x=pos.x, y=pos.y+1, z=pos.z}
   local head = {x=pos.x, y=pos.y+2, z=pos.z}
   local feet_node = core.get_node_or_nil(spawn)
   local head_node = core.get_node_or_nil(head)
   local feet_def = feet_node and core.registered_nodes[feet_node.name]
   local head_def = head_node and core.registered_nodes[head_node.name]
   if feet_def and not feet_def.walkable and head_def and not head_def.walkable then
    local obj = core.add_entity(spawn, "cool_rope:radioactive_spider")
    if obj then
     core.log("action", "[cool_rope] Spawned radioactive crawler near End structure")
    end
   end
  end,
 })
else
 core.log("warning", "[cool_rope] No supported End-ship spawn nodes found; automatic crawler spawning is disabled")
end
