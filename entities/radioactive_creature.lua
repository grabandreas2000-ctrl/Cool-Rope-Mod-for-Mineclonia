local spider_mesh = "cool_rope_radioactive_spider.obj"
core.register_entity("cool_rope:radioactive_spider", {
 initial_properties = {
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
   local p = self.object:get_pos()
   if p then cool_rope.particles(p, "cool_rope_green.png", 3) end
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

-- Spawn attempts on registered purpur blocks throughout loaded End areas.
if core.registered_nodes["mcl_end:purpur_block"] then
 core.register_abm({
  label="Cool Rope: radioactive crawler",
  nodenames={"mcl_end:purpur_block"},
  interval=20,
  chance=math.max(1, math.floor(1 / math.max(0.001, cool_rope.settings.spawn_chance))),
  catch_up=false,
  action=function(pos)
   if not cool_rope.settings.enabled or cool_rope.settings.spawn_chance <= 0 then return end
   for _, obj in ipairs(core.get_objects_inside_radius(pos, 20)) do
    local ent = obj:get_luaentity()
    if ent and ent.name == "cool_rope:radioactive_spider" then return end
   end
   local spawn = {x=pos.x, y=pos.y+1, z=pos.z}
   local above = core.get_node_or_nil(spawn)
   local def = above and core.registered_nodes[above.name]
   if above and (above.name == "air" or (def and not def.walkable)) then
    core.add_entity(spawn, "cool_rope:radioactive_spider")
   end
  end,
 })
end
