core.register_entity("cool_rope:web_projectile", {
 initial_properties={
  physical=false, collide_with_objects=true, pointable=false, visual="sprite",
  textures={"cool_rope_web_projectile.png"}, visual_size={x=0.3,y=0.3}, static_save=false, glow=4,
 },
 on_activate=function(self, staticdata)
  local data = core.deserialize(staticdata or "") or {}
  self.owner = data.owner
  self.age = 0
  self.travelled = 0
  self.last_pos = self.object:get_pos()
 end,
 on_step=function(self, dt)
  self.age = self.age + dt
  local pos = self.object:get_pos()
  if not pos or self.age > 2 then
   if self.owner then cool_rope.projectiles[self.owner] = nil end
   self.object:remove()
   return
  end
  local old = self.last_pos or pos
  self.travelled = self.travelled + vector.distance(old, pos)
  if self.travelled > cool_rope.settings.max_range then
   if self.owner then cool_rope.projectiles[self.owner] = nil end
   self.object:remove()
   return
  end
  local player = self.owner and core.get_player_by_name(self.owner)
  if player and player:get_pos() then
   local pp = player:get_pos()
   self.line_timer = (self.line_timer or 0) + dt
   if self.line_timer >= 0.08 then
    self.line_timer = 0
    cool_rope.draw_web_line({x=pp.x,y=pp.y+1.35,z=pp.z}, pos)
   end
  end

  -- Raycast along the full movement segment to avoid skipping thin blocks.
  local ray = core.raycast(old, pos, true, true)
  for hit in ray do
   if hit.type == "node" and hit.under then
    local anchor_pos = hit.intersection_point or vector.add(hit.under, {x=0.5,y=0.5,z=0.5})
    local anchor = core.add_entity(anchor_pos, "cool_rope:web_anchor")
    if anchor and player then cool_rope.attach_web(player, anchor) end
    if self.owner then cool_rope.projectiles[self.owner] = nil end
    self.object:remove()
    return
   elseif hit.type == "object" and hit.ref and hit.ref ~= player then
    local ent = hit.ref:get_luaentity()
    if ent and ent.name ~= "cool_rope:web_projectile" then
     cool_rope.fetter_object(hit.ref, self.owner)
     if self.owner then cool_rope.projectiles[self.owner] = nil end
     self.object:remove()
     return
    end
   end
  end
  self.last_pos = pos
  core.add_particlespawner({
   amount=2, time=0.08, minpos=pos, maxpos=pos,
   minvel={x=0,y=0,z=0}, maxvel={x=0,y=0.1,z=0},
   minacc={x=0,y=0,z=0}, maxacc={x=0,y=0,z=0},
   minexptime=0.2, maxexptime=0.4, minsize=1, maxsize=2,
   texture="cool_rope_web_projectile.png",
  })
 end,
})
