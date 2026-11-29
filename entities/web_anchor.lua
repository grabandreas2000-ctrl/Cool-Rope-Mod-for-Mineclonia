local entity_name = "cool_rope:web_anchor"

-- Avoid replacing an entity definition when this file is loaded more than once.
if not core.registered_entities[entity_name] then
    core.register_entity(entity_name, {
        initial_properties = {
            physical = false,
            pointable = false,
            visual = "sprite",
            textures = {"cool_rope_web_knot.png"},
            visual_size = {x=0.18,y=0.18},
            static_save = false,
            glow = 8,
        },
    })
end
