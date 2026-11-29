core.register_entity("cool_rope:radioactive_spider", {
 initial_properties = {
  physical=true, collide_with_objects=true, pointable=true,
  collisionbox={-0.18,-0.08,-0.18,0.18,0.08,0.18},
  selectionbox={-0.2,-0.1,-0.2,0.2,0.1,0.2},
  visual="sprite", textures={"cool_rope_radioactive_spider.png"},
  visual_size={x=0.45,y=0.45}, hp_max=3, makes_footstep_sound=false,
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
   if core.sound_play then core.sound_play("cool_rope_spider_bite", {pos=self.object:get_pos(), gain=0.7, max_hear_distance=12}, true) end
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

-- Mineclonia-Endstädte und die dortigen Schiff-/Wrackstrukturen verwenden Purpurblöcke.
-- Mineclonia platziert den End-Bereich weit unterhalb der normalen Welt.
if core.registered_nodes["mcl_end:purpur_block"] then
 core.register_abm({
  label="Cool Rope: seltene radioaktive Spinne bei End-Purpurstrukturen",
  nodenames={"mcl_end:purpur_block"},
  interval=30, chance=math.max(1, math.floor(1 / math.max(0.001, cool_rope.settings.spawn_chance))), catch_up=false,
  action=function(pos)
   if not cool_rope.settings.enabled or cool_rope.settings.spawn_chance <= 0 then return end
   if pos.y > -20000 or pos.y < -31000 then return end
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
