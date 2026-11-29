-- Normal falls do not hurt powered players; void damage always remains lethal.
core.register_on_player_hpchange(function(player, hp_change, reason)
 if hp_change >= 0 or not cool_rope.has_powers(player) then return hp_change end
 local kind = reason and reason.type or "unknown"
 if kind == "void" then return hp_change end
 if kind == "fall" then
  local pos = player:get_pos()
  local limit = tonumber(core.get_mapgen_setting("mapgen_limit")) or 31000
  if pos and pos.y <= -limit + 8 then return hp_change end
  return 0
 end
 if kind == "punch" or kind == "projectile" or kind == "explosion" then
  if cool_rope.try_dodge(player) then return 0 end
 end
 return hp_change * 0.20
end, true)
