function cool_rope.update_hud(player)
 local name = player:get_player_name()
 local state = cool_rope.players[name]
 if not state or not state.active then return end
 local web = cool_rope.webs[name] ~= nil
 local sense = state.sense_active and ("HERO SENSE: " .. (state.sense_direction or "ALERT")) or "HERO SENSE: CLEAR"
 local rope = web and "WEB: ATTACHED" or "WEB: READY"
 local text = "[ COOL ROPE ]\n" .. sense .. "\n" .. rope .. "\nPOWERS: ACTIVE"
 if not state.hud_icon then
  state.hud_icon = player:hud_add({
   hud_elem_type="image", position={x=0.01,y=0.99}, offset={x=2,y=-2},
   text="cool_rope_hud_spider.png", scale={x=0.016,y=0.016}, alignment={x=0,y=1},
  })
 end
 if not state.hud then
  state.hud = player:hud_add({
   hud_elem_type="text", position={x=0.5,y=0.035}, offset={x=0,y=0},
   text=text, scale={x=100,y=20}, alignment={x=0,y=0},
   number=0xE53935, style=1,
  })
 else
  player:hud_change(state.hud, "text", text)
  player:hud_change(state.hud, "number", state.sense_active and 0xFF3333 or 0xE53935)
 end
end
function cool_rope.remove_hud(player)
 local state = cool_rope.players[player:get_player_name()]
 if state and state.hud then player:hud_remove(state.hud); state.hud=nil end
 if state and state.hud_icon then player:hud_remove(state.hud_icon); state.hud_icon=nil end
end
