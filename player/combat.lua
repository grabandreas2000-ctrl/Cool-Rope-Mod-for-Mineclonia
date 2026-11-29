-- Super-Faustschaden für PvP-Ziele; Mineclonia-Mobschaden besitzt keinen
-- universellen Engine-Hook, der alle Mob-Implementierungen sicher abdeckt.
core.register_on_punchplayer(function(target, hitter, time_from_last_punch, tool_capabilities, dir, damage)
 if not hitter or not hitter:is_player() or not cool_rope.has_powers(hitter) then return end
 local inv = hitter:get_inventory()
 local held = inv and inv:get_stack("main", hitter:get_wield_index())
 if not held or not held:is_empty() then return end
 if type(damage) ~= "number" or damage <= 0 then return end
 local extra = damage * 9
 target:set_hp(math.max(0, target:get_hp() - extra), {type="punch", from="cool_rope_super_strength", object=hitter})
 return true
end)
