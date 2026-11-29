-- HP-Modifier: Ausweichen zuerst, danach eine einzige 80-%-Reduktion.
core.register_on_player_hpchange(function(player, hp_change, reason)
 if hp_change >= 0 or not cool_rope.has_powers(player) then return hp_change end
 local kind = reason and reason.type or "unknown"
 if kind == "fall" then return 0 end
 if kind == "punch" or kind == "projectile" or kind == "explosion" then
  if cool_rope.try_dodge(player) then return 0 end
 end
 return hp_change * 0.20
end, true)
