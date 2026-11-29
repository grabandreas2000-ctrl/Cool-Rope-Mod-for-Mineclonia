local entity_name = "cool_rope:web_projectile"

local function remove_projectile(self)
    if self.removing then return end
    self.removing = true
    cool_rope.clear_web_projectile(self.owner, self.shot_id, self.object)
    if self.object and self.object:get_pos() then self.object:remove() end
end

if not core.registered_entities[entity_name] then
    core.register_entity(entity_name, {
        initial_properties={
            physical=false,
            collide_with_objects=true,
            pointable=false,
            visual="sprite",
            textures={"cool_rope_web_projectile.png"},
            visual_size={x=0.3,y=0.3},
            static_save=false,
            glow=4,
        },
        on_activate=function(self, staticdata)
            local data = core.deserialize(staticdata or "") or {}
            self.owner = data.owner
            self.shot_id = data.shot_id
            self.age = 0
            self.travelled = 0
            self.last_pos = self.object:get_pos()
            self.removing = false
        end,
        on_step=function(self, dt)
            if self.removing then return end
            self.age = self.age + dt
            local pos = self.object:get_pos()
            if not pos or self.age > 3 then
                remove_projectile(self)
                return
            end

            local old = self.last_pos or pos
            local player = self.owner and core.get_player_by_name(self.owner)
            local state = player and cool_rope.players[self.owner]
            if not player or not state or not state.active or not state.web_active
                or not cool_rope.is_current_web_shot(self.owner, self.shot_id, self.object) then
                remove_projectile(self)
                return
            end

            -- Sweep the entire movement segment so fast shots still hit thin
            -- nodes and objects between server updates.
            for hit in core.raycast(old, pos, true, true) do
                if hit.type == "node" and hit.under then
                    local anchor_pos = hit.intersection_point
                    if not anchor_pos then
                        anchor_pos = {x=hit.under.x+0.5,y=hit.under.y+0.5,z=hit.under.z+0.5}
                    end
                    local anchor = core.add_entity(anchor_pos, "cool_rope:web_anchor")
                    if anchor then
                        cool_rope.attach_web(player, anchor, self.shot_id, self.object)
                    else
                        remove_projectile(self)
                    end
                    -- attach_web clears the per-player projectile slot; marking
                    -- removal prevents duplicate cleanup if callbacks race.
                    self.removing = true
                    if self.object:get_pos() then self.object:remove() end
                    return
                elseif hit.type == "object" and hit.ref and hit.ref ~= player then
                    local ent = hit.ref:get_luaentity()
                    if ent and ent.name ~= entity_name and ent.name ~= "cool_rope:web_anchor" then
                        cool_rope.fetter_object(hit.ref, self.owner)
                        remove_projectile(self)
                        return
                    end
                end
            end

            self.travelled = self.travelled + vector.distance(old, pos)
            if self.travelled > cool_rope.settings.max_range then
                remove_projectile(self)
                return
            end

            self.line_timer = (self.line_timer or 0) + dt
            if self.line_timer >= 0.08 then
                self.line_timer = 0
                local player_pos = player:get_pos()
                if player_pos then
                    cool_rope.draw_web_line({x=player_pos.x,y=player_pos.y+1.35,z=player_pos.z}, pos)
                end
            end
            self.last_pos = pos
            core.add_particlespawner({
                amount=4, time=0.08, minpos=pos, maxpos=pos,
                minvel={x=-0.08,y=0,z=-0.08}, maxvel={x=0.08,y=0.18,z=0.08},
                minacc={x=0,y=0,z=0}, maxacc={x=0,y=0,z=0},
                minexptime=0.25, maxexptime=0.45, minsize=1, maxsize=2,
                texture="cool_rope_web_projectile.png",
            })
        end,
    })
end
