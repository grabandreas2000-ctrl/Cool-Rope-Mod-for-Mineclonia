local S = cool_rope.S
local WATER = "cool_rope:hero_water"
local LAVA = "cool_rope:hero_lava"
local BEDROCK = "cool_rope:bedrock_fragment"
local HERO_PICK = "cool_rope:hero_pickaxe"
local CHESTPLATE = "cool_rope:chestplate_hero"
local LEGGINGS = "cool_rope:leggings_hero"
local HELMET = "cool_rope:helmet_hero"
local BOOTS = "cool_rope:boots_hero"

-- Colorized variants of this mod's own artwork make distinct item icons
-- without bundling or copying third-party textures.
local HERO_INGOT_TEXTURE = "cool_rope_green.png^[colorize:#ffd447:180"
local HERO_PICK_TEXTURE = "cool_rope_restore_block.png^[colorize:#32d9a0:150"

core.register_craftitem("cool_rope:hero_ingot", {
    description = S("Hero Ingot"),
    inventory_image = HERO_INGOT_TEXTURE,
    groups = {craftitem = 1, rarity = 1},
})

core.register_craftitem(WATER, {
    description = S("Collected Water"),
    inventory_image = "mcl_core_water_source.png",
    groups = {craftitem = 1},
})
core.register_craftitem(LAVA, {
    description = S("Collected Lava"),
    inventory_image = "cool_rope_radioactive_spider.png",
    groups = {craftitem = 1},
})
core.register_craftitem(BEDROCK, {
    description = S("Bedrock Fragment"),
    inventory_image = "cool_rope_restore_block.png",
    groups = {craftitem = 1},
})

core.register_craft({
    output = "cool_rope:hero_ingot",
    recipe = {
        {"mcl_core:diamond", "mcl_redstone:redstone", "mcl_core:diamond"},
        {"mcl_redstone:redstone", "mcl_core:emerald", "mcl_redstone:redstone"},
        {"mcl_core:diamond", "mcl_redstone:redstone", "mcl_core:diamond"},
    },
})

local function hero_pickaxe_capabilities()
    local groupcaps = {}
    for _, def in pairs(core.registered_nodes) do
        for group, value in pairs(def.groups or {}) do
            if value > 0 and group ~= "not_in_creative_inventory" then
                groupcaps[group] = {
                    times = {[1] = 0.1, [2] = 0.1, [3] = 0.1, [4] = 0.1, [5] = 0.1},
                    uses = 0,
                    maxlevel = 999,
                }
            end
        end
    end
    groupcaps.cracky = groupcaps.cracky or {
        times = {[1] = 0.1, [2] = 0.1, [3] = 0.1, [4] = 0.1},
        uses = 0,
        maxlevel = 999,
    }
    return {
        full_punch_interval = 0.1,
        max_drop_level = 999,
        groupcaps = groupcaps,
        damage_groups = {fleshy = 8},
    }
end

core.register_tool(HERO_PICK, {
    description = S("Hero Pickaxe"),
    inventory_image = HERO_PICK_TEXTURE,
    wield_image = HERO_PICK_TEXTURE,
    tool_capabilities = hero_pickaxe_capabilities(),
    groups = {pickaxe = 1, tool = 1, rarity = 1},
})

core.register_craft({
    output = HERO_PICK,
    recipe = {
        {"cool_rope:hero_ingot", "cool_rope:hero_ingot", "cool_rope:hero_ingot"},
        {"", "mcl_core:stick", ""},
        {"", "mcl_core:stick", ""},
    },
})

local function has_hero_pick(player)
    return player and player:is_player()
        and player:get_wielded_item():get_name() == HERO_PICK
end

-- Bedrock normally cannot be dug. Make its dig callback available, then gate
-- removal and drops strictly on the hero pickaxe and normal protection checks.
core.register_on_mods_loaded(function()
    local bedrock = core.registered_nodes["mcl_core:bedrock"]
    if bedrock then
        local groups = table.copy(bedrock.groups or {})
        groups.cracky = math.max(groups.cracky or 0, 1)
        core.override_item("mcl_core:bedrock", {
            diggable = true,
            groups = groups,
            on_dig = function(pos, node, digger)
                if not has_hero_pick(digger) then return end
                local name = digger:get_player_name()
                if core.is_protected(pos, name) then
                    core.record_protection_violation(pos, name)
                    return
                end
                core.remove_node(pos)
                if not core.is_creative_enabled(name) then
                    local stack = ItemStack(BEDROCK)
                    local inv = digger:get_inventory()
                    local leftover = inv and inv:add_item("main", stack) or stack
                    if not leftover:is_empty() then
                        core.add_item(pos, leftover)
                    end
                end
            end,
        })
    end
    -- Include groups registered by mods which load after this mod.
    core.override_item(HERO_PICK, {tool_capabilities = hero_pickaxe_capabilities()})
end)

local armor_slots = {helmet = 2, chestplate = 3, leggings = 4, boots = 5}
local function get_armor_stack(player, part)
    local inv = player and mcl_util.get_inventory(player, true)
    return inv and inv:get_stack("armor", armor_slots[part]) or ItemStack("")
end

local function wearing(player, part)
    return get_armor_stack(player, part):get_name() == ("cool_rope:" .. part .. "_hero")
end

local function update_max_health(player)
    if not player or not player:is_player() then return end
    local meta = player:get_meta()
    if meta:get_int("cool_rope_hero_base_hp_saved") == 0 then
        local props = player:get_properties() or {}
        meta:set_float("cool_rope_hero_base_hp", tonumber(props.hp_max) or 20)
        meta:set_int("cool_rope_hero_base_hp_saved", 1)
    end
    local base = meta:get_float("cool_rope_hero_base_hp")
    player:set_properties({hp_max = base + (wearing(player, "chestplate") and 10 or 0)})
end

local function armor_equip(part)
    return function(player)
        update_max_health(player)
    end
end

local function armor_unequip(part)
    return function(player)
        update_max_health(player)
    end
end

local armor_defs = {
    {part="helmet", description=S("Hero Water Helmet"), material=WATER, points=3,
        recipe={{WATER, WATER, WATER}, {WATER, "", WATER}, {"", "", ""}}},
    {part="chestplate", description=S("Bedrock Hero Chestplate (+10 HP)"), material=BEDROCK, points=8,
        recipe={{BEDROCK, "", BEDROCK}, {BEDROCK, BEDROCK, BEDROCK}, {BEDROCK, BEDROCK, BEDROCK}}},
    {part="leggings", description=S("Lava Hero Leggings"), material=LAVA, points=6,
        recipe={{LAVA, LAVA, LAVA}, {LAVA, "", LAVA}, {LAVA, "", LAVA}}},
    {part="boots", description=S("Water Hero Boots"), material=WATER, points=3,
        recipe={{WATER, "", WATER}, {WATER, "", WATER}}},
}

for _, armor in ipairs(armor_defs) do
    local part = armor.part
    local itemname = "cool_rope:" .. part .. "_hero"
    local groups = {
        armor = 1, combat_armor = 1,
        ["armor_" .. part] = 1, ["combat_armor_" .. part] = 1,
        mcl_armor_points = armor.points, mcl_armor_toughness = 4,
        mcl_armor_uses = 1001, enchantability = 20,
        armor_hero = 1,
    }
    core.register_tool(itemname, {
        description = armor.description,
        _doc_items_longdesc = mcl_armor.longdesc,
        _doc_items_usagehelp = mcl_armor.usage,
        inventory_image = "cool_rope_green.png",
        groups = groups,
        sounds = {
            _mcl_armor_equip = "mcl_armor_equip_diamond",
            _mcl_armor_unequip = "mcl_armor_unequip_diamond",
        },
        on_place = mcl_armor.equip_on_use,
        on_secondary_use = mcl_armor.equip_on_use,
        _mcl_armor_element = part == "helmet" and "head"
            or part == "chestplate" and "torso"
            or part == "leggings" and "legs" or "feet",
        _mcl_armor_texture = "cool_rope_green.png",
        _on_equip = armor_equip(part),
        _on_unequip = armor_unequip(part),
    })
    core.register_craft({output = itemname, recipe = armor.recipe})
end

-- Keep the bonus maximum HP correct after reconnecting with armor equipped.
core.register_on_joinplayer(function(player)
    update_max_health(player)
end)

-- The boots nullify normal fall damage; void damage remains untouched.
mcl_damage.register_modifier(function(obj, damage, reason)
    if obj:is_player() and reason.type == "fall" and wearing(obj, "boots") then
        return 0
    end
    return damage
end, -1000)

-- Fire/lava damage is canceled while the lava leggings are equipped.
mcl_damage.register_modifier(function(obj, damage, reason)
    if obj:is_player() and wearing(obj, "leggings")
        and (reason.type == "fire" or reason.type == "fire_tick" or reason.type == "lava") then
        return 0
    end
    return damage
end, -1000)

-- The helmet continuously restores the normal breath reserve while submerged.
local breath_timer = 0
core.register_globalstep(function(dtime)
    breath_timer = breath_timer + dtime
    if breath_timer < 0.5 then return end
    breath_timer = 0
    for _, player in ipairs(core.get_connected_players()) do
        if wearing(player, "helmet") and player:get_breath() < 10 then
            player:set_breath(10)
        end
    end
end)

-- The leggings ignite players and Mineclonia mobs hit by their wearer.
mcl_damage.register_on_damage(function(target, _, reason)
    local source = reason and reason.source
    if not source or not source:is_valid() or not source:is_player()
        or not wearing(source, "leggings") or not target or not target:is_valid() then
        return
    end
    local entity = target:get_luaentity()
    if target:is_player() or (entity and entity.is_mob) then
        mcl_burning.set_on_fire(target, 5)
    end
end)

local function collect_liquid(player, pointed_thing)
    if not pointed_thing or pointed_thing.type ~= "node" then return false end
    local pos = pointed_thing.under
    local node = core.get_node_or_nil(pos)
    local def = node and core.registered_nodes[node.name]
    if not def or (core.get_item_group(node.name, "water") == 0
        and core.get_item_group(node.name, "lava") == 0) then
        return false
    end
    -- Only collect a source block; flowing liquid is left alone.
    if def.liquidtype == "flowing" or def.liquid_alternative_source ~= node.name then
        return false
    end
    local playername = player:get_player_name()
    if core.is_protected(pos, playername) then
        core.record_protection_violation(pos, playername)
        return true
    end
    local itemname = core.get_item_group(node.name, "lava") > 0 and LAVA or WATER
    core.remove_node(pos)
    if not core.is_creative_enabled(playername) then
        local inv = player:get_inventory()
        local leftover = inv:add_item("main", ItemStack(itemname))
        if not leftover:is_empty() then
            core.add_item(player:get_pos(), leftover)
        end
    end
    return true
end

-- Sneak + dig with the hero pickaxe harvests source water/lava as crafting items.
local liquid_dig_was_down = {}
core.register_globalstep(function()
    for _, player in ipairs(core.get_connected_players()) do
        local name = player:get_player_name()
        local controls = player:get_player_control()
        local active = controls.dig and controls.sneak and has_hero_pick(player)
        if active and not liquid_dig_was_down[name] then
            local pointed = mcl_util.get_pointed_thing(player, false, true)
            collect_liquid(player, pointed)
        end
        liquid_dig_was_down[name] = active or false
    end
end)
core.register_on_leaveplayer(function(player)
    liquid_dig_was_down[player:get_player_name()] = nil
end)
