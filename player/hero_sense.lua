-- Periodische, kostengünstige Suche nach feindlichen Entities.
local function is_hostile(obj)
 local ent = obj:get_luaentity()
 if not ent then return false end
 local def = core.registered_entities[ent.name] or {}
 if ent._cool_rope_webbed_until then return false end
 if ent.type == "monster" or def.type == "monster" then return true end
 if ent._cmi_is_mob and ent.passive == false then return true end
 if def.groups and (def.groups.monster or 0) > 0 then return true end
 return false
end

function cool_rope.update_spider_sense(player, dt)
 local state = cool_rope.players[player:get_player_name()]
 if not state then return end
 state.sense_timer = (state.sense_timer or 0) + dt
 if state.sense_timer < 0.35 then return end
 state.sense_timer = 0
 local pos = player:get_pos()
 local nearest, nearest_dist
 for _, obj in ipairs(core.get_objects_inside_radius(pos, 20)) do
  if obj ~= player and not obj:is_player() and is_hostile(obj) then
   local p = obj:get_pos()
   if p then
    local d = vector.distance(pos, p)
    if not nearest_dist or d < nearest_dist then nearest, nearest_dist = obj, d end
   end
  end
 end
 -- Bewegte Objekte, die direkt auf den Spieler zufliegen, gelten ebenfalls als Gefahr.
 for _, obj in ipairs(core.get_objects_inside_radius(pos, 20)) do
  if obj ~= player and not obj:is_player() and obj:get_luaentity() then
   local p = obj:get_pos()
   local v = obj:get_velocity()
   if p and v and vector.length(v) > 2 then
    local toward = vector.subtract(pos, p)
    if vector.length(toward) > 0.01 and vector.dot(vector.normalize(v), vector.normalize(toward)) > 0.88 then
     local d = vector.distance(pos, p)
     if not nearest_dist or d < nearest_dist then nearest, nearest_dist = obj, d end
    end
   end
  end
 end
 state.sense_target = nearest
 state.sense_distance = nearest_dist
 state.sense_active = nearest ~= nil
 if nearest then
  local target_pos = nearest:get_pos()
  local delta = vector.subtract(target_pos, pos)
  local look = player:get_look_dir()
  local flat_delta = {x=delta.x,y=0,z=delta.z}
  local flat_look = {x=look.x,y=0,z=look.z}
  if vector.length(flat_delta) > 0.01 and vector.length(flat_look) > 0.01 then
   local dot = vector.dot(vector.normalize(flat_delta), vector.normalize(flat_look))
   local cross = flat_look.x * flat_delta.z - flat_look.z * flat_delta.x
   if dot < -0.35 then state.sense_direction = "BEHIND"
   elseif dot > 0.65 then state.sense_direction = "FRONT"
   elseif cross < 0 then state.sense_direction = "RIGHT"
   else state.sense_direction = "LEFT" end
  else
   state.sense_direction = "NEARBY"
  end
 end
 if state.sense_active and state.sense_cooldown <= 0 then
  if core.sound_play then
   core.sound_play("cool_rope_spider_sense", {to_player=player:get_player_name(), gain=0.35}, true)
  end
  state.sense_cooldown = 2.0
 end
 state.sense_cooldown = math.max(0, (state.sense_cooldown or 0) - 0.35)
end
