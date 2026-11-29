-- Keep ordinary fall damage disabled while allowing the engine's void damage.
core.register_on_player_hpchange(function(player, hp_change, reason)
 if hp_change >= 0 or not cool_rope.has_powers(player) then return hp_change end
 local kind = reason and reason.type or "unknown"
 if kind == "void" then return hp_change end
 if kind == "fall" then
  -- The bottom of Luanti's map is the void boundary. Preserve lethal fall
  -- damage there, but cancel normal falls everywhere inside the world.
  local pos = player:get_pos()
  local limit = tonumber(core.get_mapgen_setting("mapgen_limit")) or 31000
  if pos and pos.y <= -limit + 16 then return hp_change end
  return 0
 end
 if kind == "punch" or kind == "projectile" or kind == "explosion" then
  if cool_rope.try_dodge(player) then return 0 end
 end
 return hp_change * 0.20
end, true)
