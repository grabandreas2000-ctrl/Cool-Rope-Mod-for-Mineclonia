-- Persönlicher Wiederherstellungsblock. Die Besitzer-ID bleibt im Item-Metadatum erhalten.
core.register_node("cool_rope:spiderman_restore", {
 description = "Persönlicher Spider-Man-Wiederherstellungsblock",
 tiles = {"cool_rope_restore_block.png"},
 is_ground_content = false,
 groups = {cracky=2, oddly_breakable_by_hand=1},
 stack_max = 1,
 on_place = function(itemstack, placer, pointed_thing)
  if not placer or not placer:is_player() or not pointed_thing or pointed_thing.type ~= "node" then
   return itemstack
  end
  local owner = itemstack:get_meta():get_string("cool_rope_owner")
  if owner == "" or owner ~= placer:get_player_name() then
   core.chat_send_player(placer:get_player_name(), "Dieser Wiederherstellungsblock gehört nicht dir.")
   return itemstack
  end
  return core.item_place_node(itemstack, placer, pointed_thing)
 end,
 after_place_node = function(pos, placer, itemstack)
  local owner = itemstack and itemstack:get_meta():get_string("cool_rope_owner") or ""
  core.get_meta(pos):set_string("owner", owner)
 end,
 on_rightclick = function(pos, node, clicker)
  if not clicker or not clicker:is_player() then return end
  local name = clicker:get_player_name()
  local owner = core.get_meta(pos):get_string("owner")
  if owner == "" or owner ~= name then
   core.chat_send_player(name, "Dieser Wiederherstellungsblock gehört jemand anderem.")
   return
  end
  if cool_rope.has_powers(clicker) then return end
  if cool_rope.activate(clicker, true) then
   core.remove_node(pos)
  end
 end,
 can_dig = function(pos, player)
  return player and player:is_player() and core.get_meta(pos):get_string("owner") == player:get_player_name()
 end,
 preserve_metadata = function(pos, oldnode, oldmeta, drops)
  local owner = oldmeta.fields and oldmeta.fields.owner or ""
  for i, item in ipairs(drops) do
   local stack = ItemStack(item)
   if stack:get_name() == "cool_rope:spiderman_restore" then
    stack:get_meta():set_string("cool_rope_owner", owner)
    stack:get_meta():set_string("description", "Persönlicher Spider-Man-Wiederherstellungsblock (" .. owner .. ")")
    drops[i] = stack
   end
  end
 end,
})
