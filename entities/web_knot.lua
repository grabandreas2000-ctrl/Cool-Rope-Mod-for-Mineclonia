local entity_name = "cool_rope:web_knot"

-- Kept as a separate visual entity for compatibility with existing worlds.
if not core.registered_entities[entity_name] then
    core.register_entity(entity_name, {
        initial_properties={
            physical=false,
            pointable=false,
            visual="sprite",
            textures={"cool_rope_web_knot.png"},
            visual_size={x=0.22,y=0.22},
            static_save=false,
            glow=5,
        },
    })
end
