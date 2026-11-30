local S = cool_rope.S

local WATER = "cool_rope:hero_water"
local LAVA = "cool_rope:hero_lava"
local BEDROCK = "cool_rope:bedrock_fragment"
local STICK = "mcl_core:stick"

local swords = {
    {
        name = "hero_sword",
        description = S("Hero Sword"),
        material = "cool_rope:hero_ingot",
        texture = "cool_rope_green.png^[colorize:#ffd447:180",
        damage = 10,
        recipe = {
            {"", "cool_rope:hero_ingot", ""},
            {"", "cool_rope:hero_ingot", ""},
            {"", STICK, ""},
        },
    },
    {
        name = "water_sword",
        description = S("Water Sword (heals on hit)"),
        material = WATER,
        texture = "cool_rope_white.png^[colorize:#26bfff:180",
        damage = 7,
        recipe = {
            {"", WATER, ""},
            {"", WATER, ""},
            {"", STICK, ""},
        },
    },
    {
        name = "lava_sword",
        description = S("Lava Sword (sets targets on fire)"),
        material = LAVA,
        texture = "cool_rope_radioactive_spider.png^[colorize:#ff4b18:160",
        damage = 8,
        recipe = {
            {"", LAVA, ""},
            {"", LAVA, ""},
            {"", STICK, ""},
        },
    },
    {
        name = "bedrock_sword",
        description = S("Bedrock Sword (massive damage and knockback)"),
        material = BEDROCK,
        texture = "cool_rope_restore_block.png^[colorize:#34343b:200",
        damage = 30,
        recipe = {
            {"", BEDROCK, ""},
            {"", BEDROCK, ""},
            {"", STICK, ""},
        },
    },
}

local sword_abilities = {}
for _, sword in ipairs(swords) do
    local itemname = "cool_rope:" .. sword.name
    sword_abilities[itemname] = sword.name
    core.register_tool(itemname, {
        description = sword.description,
        inventory_image = sword.texture,
        wield_image = sword.texture,
        tool_capabilities = {
            full_punch_interval = 0.8,
            max_drop_level = 1,
            groupcaps = {},
            damage_groups = {fleshy = sword.damage},
        },
        groups = {sword = 1, weapon = 1, rarity = 1},
    })
    core.register_craft({output = itemname, recipe = sword.recipe})
end

local function get_ability_sword(player)
    if not player or not player:is_player() then return nil end
    local stack = player:get_wielded_item()
    return stack and sword_abilities[stack:get_name()] or nil
end

-- Sword abilities are applied through Mineclonia's damage event so they work
-- with both players and Mineclonia mobs without replacing normal damage handling.
mcl_damage.register_on_damage(function(target, _, reason)
    local source = reason and reason.source
    if not source or not source:is_valid() or not source:is_player()
        or not target or not target:is_valid() then
        return
    end

    local ability = get_ability_sword(source)
    if ability == "lava_sword" then
        local entity = target:get_luaentity()
        if target:is_player() or (entity and entity.is_mob) then
            mcl_burning.set_on_fire(target, 5)
        end
    elseif ability == "water_sword" then
        local hp = source:get_hp()
        local props = source:get_properties() or {}
        local max_hp = tonumber(props.hp_max) or 20
        if hp > 0 and hp < max_hp then
            source:set_hp(math.min(max_hp, hp + 2), {
                type = "set_hp",
                from = "cool_rope_water_sword",
            })
        end
    elseif ability == "bedrock_sword" then
        local source_pos = source:get_pos()
        local target_pos = target:get_pos()
        if source_pos and target_pos and target.add_velocity then
            local direction = vector.subtract(target_pos, source_pos)
            direction.y = 0
            if vector.length(direction) < 0.01 then
                direction = source:get_look_dir()
                direction.y = 0
            end
            if vector.length(direction) > 0.01 then
                direction = vector.normalize(direction)
                -- Strong launch matching the sword's high damage.
                target:add_velocity({x = direction.x * 22, y = 7, z = direction.z * 22})
            end
        end
    elseif ability == "hero_sword" then
        -- The all-purpose blade briefly burns the target as its special effect.
        local entity = target:get_luaentity()
        if target:is_player() or (entity and entity.is_mob) then
            mcl_burning.set_on_fire(target, 3)
        end
    end
end)
