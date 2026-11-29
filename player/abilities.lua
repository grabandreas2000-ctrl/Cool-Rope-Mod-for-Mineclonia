local function get_base(player)
 local m = player:get_meta()
 if m:get_int("cool_rope_base_saved") == 1 then
  return {
   speed=m:get_float("cool_rope_base_speed"),
   jump=m:get_float("cool_rope_base_jump"),
   gravity=m:get_float("cool_rope_base_gravity"),
  }
 end
 local current = player:get_physics_override() or {}
 local base = {
  speed=tonumber(current.speed) or 1,
  jump=tonumber(current.jump) or 1,
  gravity=tonumber(current.gravity) or 1,
 }
 m:set_float("cool_rope_base_speed", base.speed)
 m:set_float("cool_rope_base_jump", base.jump)
 m:set_float("cool_rope_base_gravity", base.gravity)
 m:set_int("cool_rope_base_saved", 1)
 return base
end

function cool_rope.apply_physics(player, gravity_override)
 local base = get_base(player)
 player:set_physics_override({
  speed=base.speed * 4,
  jump=base.jump * 10,
  gravity=gravity_override or base.gravity,
 })
end

function cool_rope.restore_physics(player)
 local m = player:get_meta()
 local base = get_base(player)
 player:set_physics_override({speed=base.speed, jump=base.jump, gravity=base.gravity})
end

function cool_rope.update_abilities(player, dt, controls)
 local state = cool_rope.players[player:get_player_name()]
 if not state then return end
 state.regen = (state.regen or 0) + dt
 -- Verbesserte Luftkontrolle: nur horizontale Beschleunigung, keine Positions-Teleports.
 if controls and ((controls.movement_x or 0) ~= 0 or (controls.movement_y or 0) ~= 0) then
  local pos = player:get_pos()
  local below = core.get_node_or_nil({x=pos.x, y=pos.y-0.15, z=pos.z})
  local below_def = below and core.registered_nodes[below.name]
  if not below_def or not below_def.walkable then
   local look = player:get_look_dir()
   local forward = {x=look.x, y=0, z=look.z}
   if vector.length(forward) > 0.01 then forward = vector.normalize(forward) end
   local right = {x=forward.z, y=0, z=-forward.x}
   local mx, my = controls.movement_x or 0, controls.movement_y or 0
   local move = vector.add(vector.multiply(right, mx), vector.multiply(forward, my))
   if vector.length(move) > 1 then move = vector.normalize(move) end
   player:add_velocity({x=move.x * 5 * dt, y=0, z=move.z * 5 * dt})
  end
 end
 if state.regen >= 5 then
  state.regen = state.regen - 5
  local props = player:get_properties() or {}
  local max_hp = props.hp_max or 20
  if player:get_hp() > 0 and player:get_hp() < max_hp then
   player:set_hp(math.min(max_hp, player:get_hp() + 1), {type="set_hp", from="cool_rope_regeneration"})
  end
 end
end
