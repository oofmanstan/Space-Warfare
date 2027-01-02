
--HELPER FUNCTION FOR GETTING ENEMY PLATFORMS THAT ARE AT THE SAME SPACE LOCATION AS THE PROVIDED PLATFORM
local function get_enemies(space_location, friendly_force)
    local enemies = {}
    if space_location then
        --game.print("platform detected")
        for _, force in pairs(game.forces) do
            if force.name ~= friendly_force.name then
                local enemy_platforms = force.get_space_platforms(space_location)
                for _, enemy_platform in pairs(enemy_platforms) do
                    if enemy_platform.scheduled_for_deletion == 0 then table.insert(enemies, enemy_platform) end
                end
            end
        end
    end
    return enemies
end

--SPACE CONNECTIONS BY THE NAME PLAYERS KNOW THEM BY
--OTHER MODS CAN HAVE HIDDEN TWINS OF A CONNECTION WITH THE SAME TWO ENDS, FOR EXAMPLE WITH ANOTHER LENGTH, AND MOVE PLATFORMS TO THEM.
--MINES AND THE SPACE TELESCOPE TREAT A HIDDEN TWIN AS THE VISIBLE CONNECTION. PROTOTYPES DO NOT CHANGE, SO THE LIST IS MADE ONCE.
local visible_connections
local function get_place_name(platform)
    if platform.space_location then return platform.space_location.name end
    local connection = platform.space_connection
    if not connection then return nil end
    if not connection.hidden then return connection.name end
    if not visible_connections then
        visible_connections = {}
        for name, other in pairs(prototypes.space_connection) do
            if not other.hidden then
                local from, to = other.from.name, other.to.name
                visible_connections[from .. "/" .. to] = visible_connections[from .. "/" .. to] or name
                visible_connections[to .. "/" .. from] = visible_connections[to .. "/" .. from] or name
            end
        end
    end
    return visible_connections[connection.from.name .. "/" .. connection.to.name] or connection.name
end

--TABLE SHUFFLER
local function shuffle(tbl)
    for i = #tbl, 2, -1 do
        local j = math.random(i)
        tbl[i], tbl[j] = tbl[j], tbl[i]
    end
    return tbl
end

--BLOCKADE DETECTION
local function get_blockaded(platform)
    local blockaded = false
    if platform then
        if not platform.valid then return false end
        local location = platform.space_location or nil

        if platform.space_connection then
            if platform.distance > 0.99 then
                location = platform.space_connection.to
            elseif platform.distance < 0.01 then
                location = platform.space_connection.from
            else
                location = nil
            end
        end

        if platform.state == defines.space_platform_state.on_the_path or platform.state == defines.space_platform_state.waiting_for_departure or platform.state == defines.space_platform_state.waiting_at_station or platform.state == defines.space_platform_state.paused then
            if location then
                for _, force in pairs(game.forces) do
                    local enemynum = #force.get_space_platforms(location)
                    if force.name ~= platform.force.name and enemynum >= 3 then
                        blockaded = true
                        --FORCE PLATFORMS TO WAIT AT SPACE LOCATIONS THAT THEY ARE PASSING THROUGH IF THERE IS A BLOCKADE THERE
                        platform.space_location = location
                    end
                end
            end
        end

        if blockaded == true then
            if platform.paused == false then
                storage.platform_resume_trip[platform.index] = {resume_when_no_blockade = true}
            elseif platform.paused == true and storage.platform_resume_trip[platform.index].resume_when_no_blockade == false then
                storage.platform_resume_trip[platform.index] = {resume_when_no_blockade = false}
            end
            platform.paused = true
        elseif blockaded == false and platform.paused == true and storage.platform_resume_trip[platform.index].resume_when_no_blockade == true then
            storage.platform_resume_trip[platform.index] = {resume_when_no_blockade = false}
            platform.paused = false
        end
    end
    return blockaded
end

--HELPER FUNCTION FOR CAMERA
local function ship_view_cam(platform, element)
    --CHART THE SURFACE
    game.players[element.player_index].force.chart_all(platform.surface)
    if platform.space_connection then
        local captions = {}
        local distance_value
        if platform.last_visited_space_location == platform.space_connection.from then
            captions = {platform.space_connection.from.localised_name, platform.space_connection.to.localised_name}
            distance_value = platform.distance
        else 
            captions = {platform.space_connection.to.localised_name, platform.space_connection.from.localised_name}
            distance_value = 1 - platform.distance
        end
        local distance_flow = element.parent.add{type = "flow", name = "distance_flow", direction = "horizontal"}
        distance_flow.style.left_padding = 8
        distance_flow.style.right_padding = 8
        distance_flow.add{type = "label", name = "from_label", style = "bold_label", caption = captions[1]}
        local distance_bar = distance_flow.add{type = "progressbar", name = "distance_bar", style = "achievement_progressbar"}
        distance_flow.add{type = "label", name = "to_label", style = "bold_label", caption = captions[2]}
        distance_bar.style.horizontally_stretchable = true
        distance_bar.value = distance_value
        distance_bar.caption = math.floor(platform.space_connection.length * distance_value) .. " km"
    end
    element.parent.parent.tags = {open = true}
    local min_x = storage.platform_dimensions[platform.index].left
    local max_x = storage.platform_dimensions[platform.index].right
    local min_y = storage.platform_dimensions[platform.index].top
    local max_y = storage.platform_dimensions[platform.index].bottom
    local force = platform.force.name
    local position = {(min_x + max_x) / 2, (min_y + max_y) / 2}
    --position[1] = position[1] + 0.5
    --position[2] = position[2] + 0.5
    local zoom
    if (max_x - min_x) >= (max_y - min_y) then
        zoom = 3.5 / (max_x - min_x)
    else
        zoom = 3.5 / (max_y - min_y)
    end
    zoom = zoom * (element.tags.height / 200)
    local camera_box = element.parent.add{type = "frame", name = "camera_box"}
    camera_box.style.minimal_width = 200
    camera_box.style.horizontally_stretchable = true
    camera_box.style.minimal_height = element.tags.height
    local camera
    --TODO: FIX THE MINIMAP FORCE
    if zoom < .025 then
        zoom = zoom * 64
        camera = camera_box.add{type = "minimap", force = force, position = position, zoom = zoom, style = "my_minimap_style", surface_index = platform.surface.index}
    else
        camera = camera_box.add{type = "camera", position = position, zoom = zoom, style = "my_camera_style", surface_index = platform.surface.index}
    end
end

--UI THAT IS ADDED ON TO THE SPACE PLATFORM HUB GUI
local function build_combat_buttons(player)
    local is_blockaded = false
    if player.physical_surface.platform then
        --game.print(player.surface.platform.name)
        is_blockaded = get_blockaded(player.surface.platform)
    end
    local list_table = player.gui.relative.frame.list_frame
    if list_table == nil then
        --game.print("vro")
        return
    end
    local camera_open_list = {open = false}
    if list_table.list_scroll_pane then
        local scroll_pane = list_table.list_scroll_pane
        for num, platform_controls_flow in pairs(scroll_pane.children) do
            if platform_controls_flow.tags.open == true then
                camera_open_list[platform_controls_flow.name] = {open = true}
            end
        end
    end
    if list_table ~= nil then list_table.clear() end
    local scroll_pane = list_table.add{type = "scroll-pane", name = "list_scroll_pane", horizontal_scroll_policy = "never", vertical_scroll_policy = "always"}
    scroll_pane.style.minimal_width = 232
    local detected_platforms_counter = 0
    if player.surface.platform == nil then return end
    local platformlocation = player.surface.platform.space_location
    if is_blockaded == true then
        local is_blockaded_label = scroll_pane.add{type = "label", name = "is_blockaded_label", caption={"space-warfare-gui.ship_is_blockaded"}, style = "bold_label"}
    end
    if platformlocation then
        for _, force in pairs(game.forces) do
            if force.platforms and force ~= player.surface.platform.force then
                for _, platform in pairs(force.platforms) do
                    if platform.valid and platform.space_location == platformlocation then
                        local platform_controls_flow = scroll_pane.add{type = "flow", direction="horizontal", name = platform.index}
                        local map_add_flow = platform_controls_flow.add{type = "flow", direction="vertical", name = "map_add_flow"}
                        local platform_button = map_add_flow.add{type = "button", name = "platform_button", caption = platform.name, style = "list_box_item"}
                        platform_button.tags = {height = 200}
                        platform_button.style.width = 200
                        local attack_button = platform_controls_flow.add{
                            type = "sprite-button",
                            name = "attack_button",
                            style = "attack_button",
                            auto_toggle = true,
                            sprite = "targeting-reticle",
                        }
                        local player_view = player.surface.index
                        attack_button.style.maximal_width = 28
                        attack_button.style.maximal_height = 28
                        --SET ATTACK BUTTONS TO PROPER STATE
                        if storage.platform_dummies[player_view] ~= nil then
                            if storage.platform_dummies[player_view].source_surface == player.surface.platform and storage.platform_dummies[player_view].target_surface == platform then
                                attack_button.enabled = true
                                attack_button.toggled = true
                            elseif storage.platform_dummies[player_view].source_surface == player.surface.platform and storage.platform_dummies[player_view].target_surface ~= platform then
                                attack_button.enabled = false
                            end
                        end
                        if camera_open_list[platform_controls_flow.name] then
                            if camera_open_list[platform_controls_flow.name].open == true then
                                ship_view_cam(platform, platform_button)
                            end
                        end
                        detected_platforms_counter = detected_platforms_counter + 1
                    end
                end
            end
        end
    end
    if detected_platforms_counter == 0 then
        local no_platforms_label = scroll_pane.add{type = "label", name = "no_platforms_label", caption={"space-warfare-gui.no_platforms_detected"}, style = "bold_label"}
    end
end

local function build_combat_interface(player)
    local anchor = {gui=defines.relative_gui_type.space_platform_hub_gui, position=defines.relative_gui_position.left}

    if player.gui.relative.frame then player.gui.relative.frame.destroy() end
    local frame = player.gui.relative.add{type="frame", anchor=anchor, name = "frame"}
    frame.style.size = {300, 300}
    frame.style.width = 300
    frame.style.minimal_height = 50
    frame.style.maximal_height = 550
    local list_frame = frame.add{type = "frame",name = "list_frame", direction="vertical", style = "inside_shallow_frame_with_padding"}
    build_combat_buttons(player)
end

script.on_event(defines.events.on_player_created, function(event)
    local player = game.get_player(event.player_index)
    build_combat_interface(player)
end)

--FUNCTION TO REPLACE TURRETS WITH PVP VERSIONS AND BACK
local function replace_turret(old_turret, new_turret_name, push_or_pull_filters)
    
    local health = old_turret.health
    local surface = old_turret.surface
    local position = old_turret.position
    local force = old_turret.force
    local direction = old_turret.direction
    local quality = old_turret.quality
    local old_inventory = old_turret.get_inventory(defines.inventory.turret_ammo)
    local ammo_contents = {}
    if old_inventory then
        ammo_contents = old_inventory.get_contents()
    end

    --FILTERS STORAGE
    if not storage.turret_filters[surface.index] then storage.turret_filters[surface.index] = {} end
    if not storage.turret_filters[surface.index][position.x] then storage.turret_filters[surface.index][position.x] = {} end
    if not storage.turret_filters[surface.index][position.x][position.y] then storage.turret_filters[surface.index][position.x][position.y] = {} end
    --IGNORE STORAGE
    if not storage.turret_ignore[surface.index] then storage.turret_ignore[surface.index] = {} end
    if not storage.turret_ignore[surface.index][position.x] then storage.turret_ignore[surface.index][position.x] = {} end
    if not storage.turret_ignore[surface.index][position.x][position.y] then storage.turret_ignore[surface.index][position.x][position.y] = {} end

    if push_or_pull_filters == "push" and #old_turret.priority_targets then
        for index, filter in pairs(old_turret.priority_targets) do
            storage.turret_filters[surface.index][position.x][position.y][index] = {filter = filter}
        end
        storage.turret_ignore[surface.index][position.x][position.y] = {ignore = old_turret.ignore_unprioritised_targets}
    end
    old_turret.destroy()

    local new_turret = surface.create_entity{
        name = new_turret_name,
        position = position,
        force = force,
        direction = direction,
        quality = quality,
        raise_built = true,
        ignore_unprioritised = true,
        create_build_effect_smoke = false,
    }
    if new_turret then
        new_turret.health = health
        local new_inventory = new_turret.get_inventory(defines.inventory.turret_ammo)
        if new_inventory and ammo_contents then
            for _, item in pairs(ammo_contents) do
                new_inventory.insert{name = item.name, count = item.count}
            end
        end
        if push_or_pull_filters == "pull" then
            local filters = storage.turret_filters[surface.index][position.x][position.y]
            for index, filter in pairs(filters) do
                new_turret.set_priority_target(index, filter.filter)
            end
            if storage.turret_ignore[surface.index][position.x][position.y].ignore then
                new_turret.ignore_unprioritised_targets = storage.turret_ignore[surface.index][position.x][position.y].ignore
            end
        end
    end
    return new_turret
end

--FUNCTION TO REPLACE TURRETS WITH PVP VERSIONS AND ADD DUMMY TARGETS (USED WHEN TURRETS ARE PLACED ON A PLATFORM THAT IS ATTACKING ANOTHER PLATFORM)
local function replace_turret_add_dummy(turret)
    local new_turret
    if turret.name:sub(1, 4) ~= "pvp-" then 
        new_turret = replace_turret(turret, "pvp-" .. turret.name, "push")
        new_turret.set_priority_target(1, "pvp-target-dummy")
    else 
        new_turret = turret
    end
    local dummy = new_turret.surface.create_entity{
        name = "pvp-target-dummy",
        position = {new_turret.position.x, new_turret.position.y - 2},
        force = "enemy",
        snap_to_grid = false,
    }
    new_turret.shooting_target = dummy
end

local function shoot_on(shooter_platform, target_platform)
    if target_platform.surface == nil then return end
    for _, player in pairs(shooter_platform.force.players) do
        if player.surface.platform then
            if player.surface.platform.index == shooter_platform.index then
                if player.gui.relative then
                    local list_scroll_pane = player.gui.relative.frame.list_frame.list_scroll_pane
                    for _, flow in pairs(list_scroll_pane.children_names) do
                        if flow ~= tostring(target_platform.index) and list_scroll_pane[flow].type == "flow" then
                            list_scroll_pane[flow].attack_button.enabled = false
                        elseif flow == tostring(target_platform.index) then
                            list_scroll_pane[flow].attack_button.toggled = true
                        end
                    end
                end
            end
        end
    end
    for _, dummy in pairs(shooter_platform.surface.find_entities_filtered{name = "pvp-target-dummy"}) do
        dummy.destroy()
    end
    storage.platform_dummies[shooter_platform.surface.index] = {source_surface = shooter_platform, target_surface = target_platform, target_surface_ID = target_platform.surface.index}
    local turrets = shooter_platform.surface.find_entities_filtered{type = "ammo-turret"}
    for _, turret in pairs(turrets) do
        if turret.prototype.attack_parameters then
            if turret.prototype.attack_parameters.ammo_categories[1] == "bullet" or turret.prototype.attack_parameters.ammo_categories[1] == "discharge-capsule" then
                replace_turret_add_dummy(turret)
            end
        end
    end
end

--HELPER FUNCTION FOR FIRE CONTROL SYSTEM
local function target_enemies(fcs)
    if fcs ~= nil then
        control_behavior = fcs.get_control_behavior()
        if control_behavior.enabled == true then
            local enemies = get_enemies(fcs.surface.platform.space_location, fcs.surface.platform.force)
            if #enemies ~= 0 then
                local num = control_behavior.sections_count
                for _ = 1, num, 1 do
                    control_behavior.remove_section(_)
                end
                section = control_behavior.add_section()
                section.set_slot(1, {value = {type = "virtual", name = "space-warfare-signal", quality = "normal"}, min = #enemies})
                shoot_on(fcs.surface.platform, enemies[#enemies])
            elseif #enemies == 0 then
                local section = control_behavior.get_section(1)
                local slot = section.get_slot(1)
                if slot.value then
                    if slot.value.type == "virtual" and slot.value.name == "space-warfare-signal" and slot.value.quality == "normal" then
                        section.clear_slot(1)
                    end
                end
            end
        end
    end
end

local function shoot_off(shooter_platform, retarget)
    if not (shooter_platform and shooter_platform.valid) then return end
    for _, dummy in pairs(shooter_platform.surface.find_entities_filtered{name = "pvp-target-dummy"}) do
        dummy.destroy()
    end
    local turrets = shooter_platform.surface.find_entities_filtered{type = "ammo-turret"}
    for _, turret in pairs(turrets) do
        if turret.prototype.attack_parameters then
            if turret.prototype.attack_parameters.ammo_categories[1] == "bullet" or turret.prototype.attack_parameters.ammo_categories[1] == "discharge-capsule" then
                if turret.name:sub(1, 4) == "pvp-" then 
                    local new_turret = replace_turret(turret, turret.name:sub(5), "pull")
                end
            end
        end
    end
    storage.platform_dummies[shooter_platform.surface.index] = nil
    storage.turret_filters[shooter_platform.surface.index] = nil
    storage.turret_ignore[shooter_platform.surface.index] = nil
    if retarget == true then target_enemies(shooter_platform.surface.find_entities_filtered{name = "fire-control-system", type = "constant-combinator"}[1]) end
end

--HELPER FUNCTION FOR PLACING SHIP BLUEPRINTS
local function build_ship(platform, faction, ship, variant, bind_variant_attributes)
    --KILL SPACE PLATFORM TILES THAT SPAWN AROUND THE HUB
    local tiles
    tiles = platform.surface.find_tiles_filtered({{-5, -5}, {5, 5}})
    for _, tile in pairs(tiles) do tile.order_deconstruction(game.forces[faction] ) end

    --FORCE GENERATE A BUNCH OF CHUNKS
    if ship.name == "END" then --TEMP
        platform.surface.request_to_generate_chunks({0,0}, 10)
        platform.surface.force_generate_chunk_requests()
    end

    local inventory = game.create_inventory(1)
    local stack = inventory[1]
    stack.set_stack({name = "blueprint"})
    if ship.bp_string ~= "" and ship.bp_string ~= nil then 
        stack.import_stack(ship.bp_string)
        local entities = stack.build_blueprint{
            surface = platform.surface,
            force = faction,
            position = {0,0},
            build_mode = defines.build_mode.forced,
        }
        local top = 0
        local bottom = 0
        local right = 0
        local left = 0

        while #platform.surface.find_entities_filtered{type = "tile-ghost"} ~= 0 do
            for key, ghost in pairs(platform.surface.find_entities_filtered{type = "tile-ghost"}) do
                if ghost.position.y < top    then    top = ghost.position.y end
                if ghost.position.y > bottom then bottom = ghost.position.y end
                if ghost.position.x > right  then  right = ghost.position.x end
                if ghost.position.x < left   then   left = ghost.position.x end
                ghost.silent_revive()
            end
        end

        storage.platform_dimensions[platform.index] = {top = top, bottom = bottom, right = right, left = left}

        for key, ghost in pairs(platform.surface.find_entities_filtered{type = "entity-ghost"}) do
            ghost.silent_revive()
        end

        for _, proxy in pairs(platform.surface.find_entities_filtered{name = "item-request-proxy"}) do
            local target = proxy.proxy_target
            if target and target.valid then
                local mod_inv = target.get_module_inventory()
                if mod_inv then
                    for _, plan in pairs(proxy.insert_plan) do
                        local item_name = plan.id.name
                        local item_quality = plan.id.quality or "normal"
                        local count = #(plan.items.in_inventory or {})
                        if count > 0 then
                            mod_inv.insert{ name = item_name, count = count, quality = item_quality }
                        end
                    end
                    proxy.destroy()
                elseif not mod_inv then
                    for _, plan in pairs(proxy.insert_plan) do
                        local item_name = plan.id.name
                        local quality = plan.id.quality or "normal"
                        if plan.items.in_inventory then
                            for _, slot_info in pairs(plan.items.in_inventory) do
                                local inv = target.get_inventory(slot_info.inventory)
                                if inv then
                                    local stack = inv[slot_info.stack + 1]
                                    if stack and not stack.valid_for_read then
                                        stack.set_stack{name = item_name, count = slot_info.count or 1, quality = quality}
                                    end
                                end
                            end
                        end
                    end
                    proxy.destroy()
                end
            end
        end
    end

    --ADD LOOT AND REPAIR PACKS TO SHIPS INVENTORY
    local cargo = ship.cargo
    if ship.cargo_variants ~= nil then
        if bind_variant_attributes == false or variant > #ship.cargo_variants then variant = math.random(1, #ship.cargo_variants) end
        for _, item in pairs(ship.cargo_variants[variant]) do
            table.insert(cargo, item)
        end
    end
    for _, item in pairs(cargo) do
        platform.hub.get_inventory(defines.inventory.hub_main).insert(item)
    end

    --SET THE SCHEDULE
    local schedule = platform.get_schedule()
    if ship.schedule ~= nil then
        while schedule.get_record({schedule_index = 1}) ~= nil do
            schedule.remove_record({schedule_index = 1})
        end
        if ship.schedule.type == "procedural" then
            local stops = {}
            local destinations = {}
            if ship.schedule.planets_only == true then
                for name, prototype in pairs(prototypes.space_location) do
                    if prototype.type == "planet" then
                        destinations[name] = prototype
                    end
                end
            else
                destinations = prototypes.space_location
            end
            for key, location in pairs(destinations) do
                local can_add = true
                if location.asteroid_spawn_definitions ~= nil then
                    if ship.schedule.exclude_asteroids ~= nil then
                        for _, asteroid in pairs(location.asteroid_spawn_definitions) do
                            for help, size in pairs(ship.schedule.exclude_asteroids) do
                                if string.find(asteroid.asteroid, size) ~= nil then
                                    can_add = false
                                end
                            end
                        end
                    end
                else
                    can_add = false
                end
                if can_add == true then
                    table.insert(stops, key)
                end
            end
            shuffle(stops)
            for _, key in pairs(stops) do
                schedule.add_record({
                    station = prototypes.space_location[key].name,
                    wait_conditions = ship.schedule.wait_conditions,
                })
            end
        elseif ship.schedule.type == "static" then
            if bind_variant_attributes == false or variant > #ship.schedule.variants then variant = math.random(1, #ship.schedule.variants) end
            for _, stop in pairs(ship.schedule.variants[variant]) do
                schedule.add_record(stop)
            end
        end
    end
    --TURN ON AUTOMATIC MODE
    schedule.set_stopped(false)
    inventory.destroy()
end

--HELPER FUNCTION TO GET A RANDOM EMPTY SPACE LOCATION
local function get_free_space(faction)
    local free = {}
    local counter = 1
    for key, location in pairs(prototypes.space_location) do
        if #get_enemies(location, faction) == 0 then
            local num = 0
            --game.print(location.name)
            --game.print(location.asteroid_spawn_definitions[1].asteroid)
            --game.print(prototypes.space_location[location])
            if location.asteroid_spawn_definitions ~= nil then
                for _, asteroid in pairs(location.asteroid_spawn_definitions) do
                    --game.print(asteroid.asteroid)
                    local name = asteroid.asteroid:sub(1, 4)
                    if name == "huge" or name == "big-" then num = 1 end
                end
                if num == 0 then
                    table.insert(free, key)
                    counter = counter + 1
                end
            end
        end
    end
    local num = math.random(counter)
    if num == counter then num = num - 1 end
    --game.print(counter .. " " .. num)
    --game.print(#free)
    return prototypes.space_location[free[num]].name
end

--HELPER FUNCTION FOR SPAWNING SHIPS
local function pve_spawn_ship(space_location, faction, ship, num, variant, bind_variant_attributes)
    --game.print("???")
    --game.print("Location: " .. tostring(space_location))
    --game.print("Ship: " .. tostring(ship))
    --game.print("Num: " .. tostring(num))
    --game.print("Use Multiplier: " .. tostring(use_multiplier))
    if space_location == nil then space_location = get_free_space(game.forces[faction]) end
    if variant == nil and ship.name_variants ~= nil then
        variant = math.random(1, #ship.name_variants)
    end
    if bind_variant_attributes == nil then bind_variant_attributes = false end
    for i = 1, num do
        local new_platform = game.forces[faction].create_space_platform{planet = "nauvis", starter_pack = "space-platform-starter-pack"}
        local name = ship.name
        if ship.name_variants ~= nil then
            name = ship.name_variants[variant]
        end
        if ship.name_only == true then
            new_platform.name = name
        elseif name ~= nil then
            new_platform.name = ship.name .. " " .. new_platform.name
        end
        new_platform.apply_starter_pack()
        new_platform.space_location = space_location
        build_ship(new_platform, faction, ship, variant, bind_variant_attributes)
        game.forces[faction].print("Spawned " .. new_platform.name .. " at " .. space_location)
    end
end

--FUNCTION FOR ADDON MODS TO CALL TO MAKE SPACE PLATFORMS
remote.add_interface("Space_Warfare_api", {
    spawn_ship = function(space_location, faction, ship, num, variant, bind_variant_attributes)
        pve_spawn_ship(space_location, faction, ship, num, variant, bind_variant_attributes)
    end
})

script.on_event(defines.events.on_space_platform_changed_state, function(event)
    --CATCH PLATFORMS THAT DO NOT EXIST
    if not event.platform.surface then return end

    if event.old_state == defines.space_platform_state.waiting_for_starter_pack or event.old_state == defines.space_platform_state.starter_pack_on_the_way then
        storage.platform_dimensions[event.platform.index] = {left = -4, right = 4, top = -4, bottom = 4}
        storage.spore_timer[event.platform.index] = {ticks_remaining = 600}
        storage.radar_timer[event.platform.index] = {ticks_remaining = 0}
        storage.platform_resume_trip[event.platform.index] = {resume_when_no_blockade = false}
    end
    
    --DETECT A BLOCKADE
    local is_blockaded = get_blockaded(event.platform)
    
    if event.platform.state == defines.space_platform_state.on_the_path then
        shoot_off(event.platform, false)
    end

    --SHOW ENEMY SHIPS ON GUI
    for _, force in pairs(game.forces) do
        if force.players then
            for _, player in pairs(force.players) do
                if player.valid then
                    build_combat_buttons(player)
                end
            end
        end
    end

    --STOP SHOOTING AT SHIPS WHEN THEY RUN AWAY
    for _, dummies in pairs(storage.platform_dummies) do
        --game.print("searching target dummy list #" .. _)
        --game.print(dummies.target_surface_ID .. " " .. event.platform.surface.index)
        --game.print(type(dummies.target_surface_ID) .. " " .. type(event.platform.surface.index))
        --game.print(is_blockaded)

        if dummies.target_surface_ID == event.platform.surface.index then
            if is_blockaded == false then
                shoot_off(dummies.source_surface, true)
            end
            get_blockaded(dummies.source_surface)
        end
    end
    
    --IF ARRIVING AT A SPACE LOCATION, START BLASTING
    target_enemies(event.platform.surface.find_entities_filtered{name = "fire-control-system", type = "constant-combinator"}[1])
    
    --IF ANOTHER SHIP IS ARRIVING, START BLASTING
    local enemies = get_enemies(event.platform.space_location, event.platform.force)
    for _, enemy in pairs(enemies) do
        if enemy.valid then
            if enemy.surface then
                target_enemies(enemy.surface.find_entities_filtered{name = "fire-control-system", type = "constant-combinator"}[1])
            end
        end
    end
end)

script.on_event(defines.events.on_surface_deleted, function(event)
    for _, force in pairs(game.forces) do
        if force.players then
            for _, player in pairs(force.players) do
                if player.valid then
                    build_combat_buttons(player)
                end
            end
        end
    end
end)

script.on_event(defines.events.on_pre_surface_deleted, function(event)
    local surface = game.surfaces[event.surface_index]
    --game.print("pre surface deleted event triggered for surface: " .. surface.name)
    for _, dummies in pairs(storage.platform_dummies) do
        --game.print("target surface: " .. dummies.target_surface_ID)
        if dummies.target_surface_ID == surface.index and surface.valid then
            shoot_off(dummies.source_surface, true)
            get_blockaded(dummies.source_surface)
        end
    end
end)

script.on_event(defines.events.on_gui_click, function(event)
    if event.element.type == "frame" then return end
    if event.element.parent.camera_box == nil then
        if event.element.name == "platform_button" then
            for _, force in pairs(game.forces) do
                local platform = force.platforms[tonumber(event.element.parent.parent.name)]
                if platform then ship_view_cam(platform, event.element) end
            end
        end
    else
        event.element.parent.parent.tags = {open = false}
        event.element.parent.camera_box.destroy()
        if event.element.parent.distance_flow then event.element.parent.distance_flow.destroy() end
    end
    if event.element.name == "attack_button" and event.element.toggled == true then
        local player = game.get_player(event.player_index)
        local platformtargetID
        local platformshooterID
        for _, force in pairs(game.forces) do
            if force.platforms then
                for _, platform in pairs(force.platforms) do
                    if platform.valid and tonumber(event.element.parent.name) == platform.index then
                        platformtargetID = platform
                        platformshooterID = player.surface.platform
                        shoot_on(platformshooterID, platformtargetID)
                    end
                end
            end
        end
    elseif event.element.name == "attack_button" and event.element.toggled == false then
        local player = game.get_player(event.player_index)
        platformshooterID = player.surface.platform
        --game.print(platformshooterID.name .. " no longer attacking")
        shoot_off(platformshooterID, false)

        for _, flow in pairs(event.element.parent.parent.children_names) do
            if event.element.parent.parent[flow].attack_button then
                event.element.parent.parent[flow].attack_button.enabled = true
            end
        end
    end
end)

script.on_event(defines.events.on_player_changed_surface, function(event)
    --REFRESH COMBAT GUI
    build_combat_buttons(game.get_player(event.player_index))
end)

--HELPER FUNCTION FOR DECREASING THE STORED SIZE OF SPACE PLATFORMS
local function tile_destruction(tile, platform)
    local position = tile.position
    local size = storage.platform_dimensions[platform.index]
    --game.print("top = " .. size.top)
    --game.print("bottom = " .. size.bottom)
    --game.print("left = " .. size.left)
    --game.print("right = " .. size.right)
    if #platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.x, size.top},{position.x, size.bottom}}} == 0 and position.x == size.right then size.right = position.x - 1
    elseif #platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.x, size.top},{position.x, size.bottom}}} == 0 and position.x == size.left then size.left = position.x + 1 end
    if #platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.y, size.left},{position.y, size.right}}} == 0 and position.y == size.bottom then size.bottom = position.y - 1
    elseif #platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.y, size.left},{position.y, size.right}}} == 0 and position.y == size.top then size.top = position.y + 1 end
    storage.platform_dimensions[platform.index] = {top = size.top, bottom = size.bottom, left = size.left, right = size.right}
end

script.on_event(defines.events.on_entity_died, function(event)
    --KILL SPACE PLATFORMS UNDER BUILDINGS THAT ARE DESTROYED IN COMBAT
    if event.cause == nil then
        local area = event.entity.bounding_box
        area.left_top.x = math.floor(area.left_top.x, clamped)
        area.left_top.y = math.floor(area.left_top.y, clamped)
        area.right_bottom.x = math.floor(area.right_bottom.x, clamped)
        area.right_bottom.y = math.floor(area.right_bottom.y, clamped)
        for height = area.left_top.y, area.right_bottom.y, 1 do
            for width = area.left_top.x, area.right_bottom.x, 1 do
                local position = {y = height, x = width}
                position.x = math.floor(position.x, clamped)
                position.y = math.floor(position.y, clamped)
                --game.print(position.x)
                --game.print(position.y)
                local tile = event.entity.surface.get_tile(position.x, position.y)
                --game.print(tile.name)
                if tile and tile.name == "space-platform-foundation" then
                    --game.print("ligma")
                    event.entity.surface.platform.damage_tile({position = position, damage = 50})
                    tile_destruction(tile, event.entity.surface.platform)
                end
            end
        end
    end
    --MAKE SPACE PLATFORM HUBS DROP LOOT TO THE ENEMIES AND PLANET
    if event.entity.name == "space-platform-hub" and event.entity.surface.platform.space_location ~= nil then
        local loot = event.entity.get_inventory(defines.inventory.hub_main)
        loot.sort_and_merge()
        local loot_count = #loot - loot.count_empty_stacks(true)
        local enemies = get_enemies(event.entity.surface.platform.space_location, event.entity.force)
        local destinations = {}
        local total_free_space = 0
        for _, enemy in pairs(enemies) do
            if enemy.hub then
                local free_space = enemy.hub.get_inventory(defines.inventory.hub_main).count_empty_stacks()
                table.insert(destinations, {platform = enemy, space = free_space})
                total_free_space = total_free_space + free_space
            end
        end
        local ratio = loot_count / total_free_space
        local planet = nil
        if ratio > 1 then
            ratio = 1
            planet = game.planets[event.entity.surface.platform.space_location.name]
        end
        for _, destination in pairs(destinations) do
            local num_to_transfer = math.ceil(destination.space * ratio)
            local pods = math.ceil(num_to_transfer / 10)
            for i = 1, pods do
                local cargo_pod = destination.platform.hub.surface.create_entity{
                    name = "cargo-pod",
                    position = {0, 0},
                    force = "neutral",
                }
                local pod_inventory = cargo_pod.get_inventory(defines.inventory.cargo_unit)
                for j = 1, 10 do
                    if num_to_transfer == 0 or loot_count == 0 then break end
                    local stack = loot[loot_count]
                    if stack.valid_for_read then
                        pod_inventory.transfer_from_stack(stack)
                    end
                    loot_count = loot_count - 1
                    num_to_transfer = num_to_transfer - 1
                end
                if pod_inventory.is_empty() == true then
                    cargo_pod.destroy()
                else
                    cargo_pod.cargo_pod_destination = {type = defines.cargo_destination.station, station = destination.platform.hub}
                    cargo_pod.force_finish_ascending()
                end
            end
        end
        if planet ~= nil then
            if planet.surface then
                while loot.is_empty() == false do
                local cargo_pod = game.planets[event.entity.surface.platform.space_location.name].surface.create_entity{
                    name = "cargo-pod",
                    position = {0, 0},
                    force = "neutral",
                }
                if cargo_pod ~= nil then
                    local pod_inventory = cargo_pod.get_inventory(defines.inventory.cargo_unit)
                    for j = 1, #loot do
                        local stack = loot[j]
                        if stack.valid_for_read then
                            pod_inventory.transfer_from_stack(stack)
                        end
                    end
                    local position = {math.random(-500, 500), math.random(-500, 500)}
                    if pod_inventory.is_empty() == true then
                        cargo_pod.destroy()
                    else
                        cargo_pod.cargo_pod_destination = {type = defines.cargo_destination.surface, surface = game.planets[event.entity.surface.platform.space_location.name].surface, position = position, transform_launch_products = false}
                        cargo_pod.force_finish_ascending()
                    end
                end
            end
        end
    end
end
end)

--REPLACE TURRETS WITH PVP VERSIONS WHEN THEY ARE BUILT ON A PLATFORM THAT IS ATTACKING ANOTHER PLATFORM
script.on_event(defines.events.on_space_platform_built_entity, function(event)
    if event.entity.type == "ammo-turret" and storage.platform_dummies[event.entity.surface.index] ~= nil then
        if event.entity.prototype.attack_parameters.ammo_categories[1] == "bullet" or event.entity.prototype.attack_parameters.ammo_categories[1] == "discharge-capsule" then
            replace_turret_add_dummy(event.entity)
        end
    elseif event.entity.name == "fire-control-system" then
        target_enemies(event.entity)
    end
end)

script.on_event(defines.events.on_entity_damaged, function(event)
    if event.entity.name == "pvp-target-dummy" and storage.platform_dummies[event.entity.surface.index].target_surface.valid and event.cause.prototype.type == "ammo-turret" then
        local shooter_platform = event.entity.surface
        local turret = event.cause
        local target_platform = storage.platform_dummies[shooter_platform.index].target_surface.surface
        local min_x = storage.platform_dimensions[storage.platform_dummies[shooter_platform.index].target_surface.index].left
        local max_x = storage.platform_dimensions[storage.platform_dummies[shooter_platform.index].target_surface.index].right
        local spawnx = math.random(min_x -5, max_x + 5) + (math.random(-100, 100) / 100)
        local spawny
        if storage.performance_mode == false then
            spawny = math.random(-50, 0) - 300
        else
            spawny = -10 + storage.platform_dimensions[storage.platform_dummies[shooter_platform.index].target_surface.index].top
        end
        if turret.prototype.attack_parameters.ammo_categories[1] == "bullet" and turret.valid then
            if storage.performance_mode == false then
                turret.surface.create_entity{
                    name = "fake_bullet",
                    position = {turret.position.x, turret.position.y - 1},
                    snap_to_grid = false,
                    force = turret.force,
                    source = turret,
                    target = {turret.position.x + math.random(-5, 5), -500},
                    speed = 3,
                    base_damage_modifiers = {damage_modifier = 1, damage_addition = event.original_damage_amount, radius_modifier = 1}
                }
            end
            target_platform.create_entity{
                name = "real_bullet",
                position = {spawnx,spawny},
                force = turret.force,
                target = {spawnx,spawny + 1},
                base_damage_modifiers = {damage_modifier = 1, damage_addition = event.original_damage_amount, radius_modifier = 1},
                snap_to_grid = false,
                speed = 3,
                max_range = storage.platform_dimensions[target_platform.platform.index].bottom + 400
            }
        elseif turret.prototype.attack_parameters.ammo_categories[1] == "discharge-capsule" and turret.valid then
            target_platform.create_entity{
                name = "attack-discharge-capsule",
                position = {spawnx,spawny},
                force = turret.force,
                target = {spawnx,300},
                base_damage_modifiers = {damage_modifier = 1, damage_addition = event.original_damage_amount, radius_modifier = 1},
                snap_to_grid = false,
                speed = 2,
                max_range = storage.platform_dimensions[target_platform.platform.index].bottom + 400
            }

        end
    elseif event.cause ~= nil then
        if event.cause.name == "bio-space-mine" then
            event.cause.die(event.cause.surface.platform.force, event.cause.surface.platform.hub) --TODO: ADD A WAY FOR THIS TO TRIGGER WHEN A TILE IS DAMAGED TOO
        end
    end
end)

script.on_event(defines.events.on_cargo_pod_finished_ascending, function(event)
    local is_SKI = false
    local pod_inventory = event.cargo_pod.get_inventory(defines.inventory.cargo_unit).get_contents()
    if not pod_inventory[1] then return end
    local name = pod_inventory[1].name
    if name == "ship-killer-impactor" then is_SKI = true end
    if event.launched_by_rocket == true and is_SKI == true then
        --game.print("S.K.I. Launched.")
        local platforms_list = {}
        local platforms_num = 0
        for _, force in pairs(game.forces) do
            --if force ~= event.cargo_pod.force then  FILTERING REMOVED FOR INDESCRIMINATE TARGETING
                for _, platform in pairs(event.cargo_pod.surface.planet.get_space_platforms(force)) do
                    if platform.surface then
                        table.insert(platforms_list, platform)
                        platforms_num = platforms_num + 1
                    end
                end
            --end
        end
        if platforms_num ~= 0 then
            local rand = math.random(1, platforms_num)
            platforms_list[rand].surface.create_entity{
                name = "ship_killer",
                position = {0.5,-300},
                force = event.cargo_pod.force,
                target = platforms_list[rand].hub,
                snap_to_grid = false,
                speed = 3
            }
        end
    end
end)

script.on_event(defines.events.on_script_trigger_effect, function(event)
    if event.effect_id == "planet_flash" then
        local surface = game.surfaces[event.surface_index]
        --game.print("bang")
        --game.print(surface.platform.space_location.name)
        for _, player in pairs(game.players) do
            if player.surface == game.get_surface(surface.platform.space_location.name) then
                player.physical_surface.create_entity{
                    name = "atomic-flash",
                    position = player.physical_position,
                    target = player.physical_position,
                    speed = 10
                }
            end
        end
    end
end)

script.on_event(defines.events.on_runtime_mod_setting_changed, function(event)
    if event.setting == "Space-Warfare-Performance-Mode" then
        storage.performance_mode = settings.global[event.setting].value
    end
end)

local function initialize_storage()
    --INITIALIZE COMBAT INTERFACE FOR ALL PLAYTERS THAT DON'T HAVE IT
    for _, player in pairs(game.players) do
        if not player.gui.relative.frame then
            build_combat_interface(player)
        end
    end
    --STORAGE FOR SPACE WARFARE STUFF
    if not storage.platform_dummies then storage.platform_dummies = {source_surface = nil, target_surface = nil, target_surface_ID = nil, target_width = nil} end
    if not storage.space_mines then storage.space_mines = {amount = nil} end
    if not storage.platform_dimensions then storage.platform_dimensions = {top = -1, bottom = 1, left = -1, right = 1} end
    if not storage.spore_timer then storage.spore_timer = {ticks_remaining = 0} end
    if not storage.turret_filters then storage.turret_filters = {filter = nil} end
    if not storage.turret_ignore then storage.turret_ignore = {ignore = nil} end
    if not storage.radar_timer then storage.radar_timer = {ticks_remaining = 0} end
    if not storage.platform_resume_trip then storage.platform_resume_trip = {resume_when_no_blockade = false} end
    storage.performance_mode = settings.global["Space-Warfare-Performance-Mode"]
    --INITIALIZE STORAGE FOR ALL PLATFORMS THAT DON'T HAVE IT
    for _, force in pairs(game.forces) do
        if force.platforms then
            for _, platform in pairs(force.platforms) do
                if not storage.platform_dimensions[platform.index] then storage.platform_dimensions[platform.index] = {left = -4, right = 4, top = -4, bottom = 4} end
                if not storage.spore_timer[platform.index] then storage.spore_timer[platform.index] = {ticks_remaining = 600} end
                if not storage.radar_timer[platform.index] then storage.radar_timer[platform.index] = {ticks_remaining = 0} end
                if not storage.platform_resume_trip[platform.index] then storage.platform_resume_trip[platform.index] = {resume_when_no_blockade = false} end
            end
        end
    end
end

script.on_init(function()
    initialize_storage()
end)

script.on_configuration_changed(function()
    initialize_storage()
end)

script.on_event(defines.events.on_player_changed_force, function(event)
    local player = game.get_player(event.player_index)
    --REFRESH COMBAT GUI
    build_combat_buttons(player)
end)

script.on_event(defines.events.on_sector_scanned, function(event)
    if event.radar.name == "low-orbit-scanner" then
        for _, force in pairs(game.forces) do
            if force.platforms and force ~= event.radar.force then
                for _, platform in pairs(force.platforms) do
                    --game.print("platform" .. platform.space_location.name)
                    --game.print("planet" .. event.radar.surface.name)
                    if platform.space_location then
                        if platform.valid and platform.space_location.name == event.radar.surface.name then
                            force.add_custom_alert(event.radar, { type = "space-location", name = platform.space_location.name}, {"space-warfare-gui.enemy_detected_radar"}, true)
                            force.play_sound({path = "orbital-incursion"})
                        end
                    end
                end
            end
        end
    end
end)

--INCREASE THE STORED VALUE OF THE SIZE OF SPACE PLATFORMS
script.on_event(defines.events.on_space_platform_built_tile, function(event)
    for _, tile in pairs(event.tiles) do
        local position = tile.position
        --game.print(position.x)
        --game.print(position.y)
        local size = storage.platform_dimensions[event.platform.index]
        if position.x > size.right then size.right = position.x
        elseif position.x < size.left then size.left = position.x end
        if position.y > size.bottom then size.bottom = position.y
        elseif position.y < size.top then size.top = position.y end
        storage.platform_dimensions[event.platform.index] = size
    end
end)
--DECREASE THE STORED VALUE OF THE SIZE OF SPACE PLATFORMS
script.on_event(defines.events.on_space_platform_mined_tile, function(event)
    for _, tile in pairs(event.tiles) do
        tile_destruction(tile, event.platform)
    end
end)

--BUILD SENSING GUI
local function build_sensing_gui(player, entity)
    local camera_open_list = {open = false}
    local gui_location = {location = nil}
    if player.gui.screen.sensing_frame then
        if not player.gui.screen.sensing_frame.list_table.too_warm_label and not player.gui.screen.sensing_frame.list_table.no_ships_nearby_label then
            gui_location.location = player.gui.screen.sensing_frame.location --THIS LINE COULD BE SWAPPED WITH THE ONE ABOVE IT BUT THAT MAKES THE GUI ALWAYS APPEAR AT THE TOP LEFT
            local scroll_pane = player.gui.screen.sensing_frame.list_table.list_scroll_pane
            for _, location_connection_frame in pairs(scroll_pane.children) do
                if location_connection_frame.visible == true then
                    for num, dummy_flow in pairs(location_connection_frame.children) do
                        if dummy_flow.tags.open == true then
                            camera_open_list[dummy_flow.name] = {open = true}
                        end
                    end
                end
            end
        end
        player.gui.screen.sensing_frame.destroy()
    end
    local sensing_frame = player.gui.screen.add({
        type = "frame",
        name = "sensing_frame",
        direction = "vertical",
        caption = {"space-warfare-gui.sensing_radar_caption"},
    })
    if gui_location.location == nil then sensing_frame.auto_center = true
    else sensing_frame.location = gui_location.location end
    sensing_frame.style.minimal_width = 500
    sensing_frame.style.horizontally_stretchable = false
    sensing_frame.style.height = 800
    --sensing_frame.style.minimal_height = 5
    --sensing_frame.style.maximal_height = 800
    sensing_frame.style.vertically_stretchable = true
    player.opened = sensing_frame
    local list_table = sensing_frame.add{type = "frame",name = "list_table", direction="vertical"}
    list_table.style = "inside_shallow_frame_with_padding"
    list_table.style.vertically_stretchable = true
    local scroll_pane = list_table.add{type = "scroll-pane", name = "list_scroll_pane", horizontal_scroll_policy = "never", vertical_scroll_policy = "always"}
    scroll_pane.style.minimal_width = 232
    scroll_pane.style.vertically_stretchable = true

    --SHOW WARMTH MESSAGE WHEN TOO WARM
    if storage.radar_timer[player.surface.platform.index].ticks_remaining <= 0 then
        player.gui.screen.sensing_frame.list_table.list_scroll_pane.destroy()
        if not player.gui.screen.sensing_frame.list_table.too_warm_label then
            player.gui.screen.sensing_frame.list_table.add{type = "label", name = "too_warm_label", caption={"space-warfare-gui.too_warm"}, style = "bold_label"}
            sensing_frame.style.minimal_height = 1
        end
        return
    end

    --GET ALL RELEVANT CONNECTIONS AND LOCATIONS
    local adjecent_list = {}
    local already_listed = {}
    local function list_once(name, localised_name) --TWO CONNECTIONS CAN HAVE THE SAME ENDS, GUI ELEMENT NAMES MUST BE UNIQUE
        if already_listed[name] then return end
        already_listed[name] = true
        table.insert(adjecent_list, {name, localised_name})
    end
    if player.surface.platform.space_location then
        local location_or_connection = player.surface.platform.space_location
        list_once(location_or_connection.name, location_or_connection.localised_name)
        for name, connection in pairs(prototypes.space_connection) do
            if connection.hidden then
                --NOT ON THE MAP, PLATFORMS ON IT COUNT FOR THE VISIBLE CONNECTION, SEE get_place_name
            elseif connection.to == location_or_connection then
                list_once(connection.name, connection.localised_name)
                list_once(connection.from.name, connection.from.localised_name)
            elseif connection.from == location_or_connection then
                list_once(connection.name, connection.localised_name)
                list_once(connection.to.name, connection.to.localised_name)
            end
        end
    else
        local location_or_connection = player.surface.platform.space_connection
        list_once(get_place_name(player.surface.platform), location_or_connection.localised_name)
        list_once(location_or_connection.to.name, location_or_connection.to.localised_name)
        list_once(location_or_connection.from.name, location_or_connection.from.localised_name)
    end
    for num, adjecent_location_or_connection in pairs(adjecent_list) do
        --game.print(adjecent_location_or_connection)
        local location_connection_frame = scroll_pane.add{type = "frame", name = "location_connection_frame_" .. adjecent_location_or_connection[1], direction = "vertical", caption = adjecent_location_or_connection[2]}
        --location_connection_frame.style = "inside_shallow_frame_with_padding"
        location_connection_frame.style = "inside_deep_frame"
        location_connection_frame.style.left_padding = 8
        location_connection_frame.style.right_padding = 8
        location_connection_frame.style.top_padding = 8
        location_connection_frame.style.bottom_padding = 8

        --SHOW MINES AT SPACE LOCATION OR CONNECTION
        if storage.space_mines[adjecent_location_or_connection[1]] then
            if storage.space_mines[adjecent_location_or_connection[1]].amount > 0 then
                local mines = storage.space_mines[adjecent_location_or_connection[1]].amount
                --AMOUNT OF COLD FLOUROKETONE IN BUFFER DETERMINES PRECISION OF MINE COUNTER
                local fluid
                if not entity.get_fluid(1) then fluid = 1
                else fluid = entity.get_fluid(1).amount end
                local ratio = 40 / fluid
                local modifier = math.random(-ratio, ratio)
                local low = math.floor(((mines + modifier)/ratio) - 1)
                local high = math.floor(((mines + modifier)*ratio) + 1)
                if low < 1 then low = 1 end
                local minefield_label = location_connection_frame.add{
                    type = "label",
                    name = "minefield_label",
                    caption={"", {"space-warfare-gui.minefield"}, " ", low, " - ", high},
                    style = "bold_label"
                }
                minefield_label.style.left_padding = 8
                minefield_label.style.right_padding = 8
                minefield_label.style.top_padding = 2
                minefield_label.style.bottom_padding = 8
            end
        end
        for _, force in pairs(game.forces) do
            if force.platforms then
                for _, platform in pairs(force.platforms) do
                    local place_name = get_place_name(platform)
                    if place_name == adjecent_location_or_connection[1] and platform.index ~= player.surface.platform.index then
                        --DUMMY_FLOW IS TO MAKE THIS WORK WITH THE CAMERA CODE OF THE ATTACK GUI
                        local dummy_flow = location_connection_frame.add{type = "flow", direction = "horizontal", name = platform.index}
                        local platform_flow = dummy_flow.add{
                            type = "flow",
                            name = "platform_flow",
                            direction = "vertical",
                        }
                        local platform_button = platform_flow.add{type = "button", name = "platform_button", caption = platform.name, style = "list_box_item"}
                        platform_button.tags = {height = 400}
                        platform_button.style.horizontally_stretchable = true
                        if camera_open_list[dummy_flow.name] then
                            if camera_open_list[dummy_flow.name].open == true then
                                ship_view_cam(platform, platform_button)
                            end
                        end
                    end
                end
            end
        end
        if #location_connection_frame.children_names == 0 then
            location_connection_frame.visible = false
        end
    end
    local visible = 0
    for _, location_connection_frame in pairs(scroll_pane.children) do
        if location_connection_frame.visible == true then visible = visible + 1 end
    end
    if visible == 0 then
        player.gui.screen.sensing_frame.list_table.list_scroll_pane.destroy()
        if not player.gui.screen.sensing_frame.list_table.no_ships_nearby_label then
            player.gui.screen.sensing_frame.list_table.add{
                type = "label",
                name = "no_ships_nearby_label",
                caption={"space-warfare-gui.no_ships_nearby"},
                style = "bold_label"
            }
            sensing_frame.style.minimal_height = 1
        end
    end
end

--DO REMOTE SENSING
script.on_event(prototypes.recipe["cooling"].on_crafted_event, function(event)
    if not storage.radar_timer[event.entity.surface.platform.index] then storage.radar_timer[event.entity.surface.platform.index] = {ticks_remaining = 60*10}
    else storage.radar_timer[event.entity.surface.platform.index].ticks_remaining = 60*10 end
    for _, player in pairs(game.players) do
        if event.entity.surface == player.surface and player.gui.screen.sensing_frame then
            build_sensing_gui(player, event.entity)
        end
    end
end)

--TOGGLE SENSING GUI
local function toggle_sensing_gui(player, entity)
    local sensing_frame = player.gui.screen.sensing_frame
    if sensing_frame == nil then
        build_sensing_gui(player, entity)
    else
        sensing_frame.destroy()
    end        
end

script.on_event(defines.events.on_gui_opened, function(event)
    if event.gui_type == defines.gui_type.entity then
        if event.entity.name == "sensing-radar" then
            local player = game.get_player(event.player_index)
            toggle_sensing_gui(player, event.entity)
        end
    end
end)

--CLOSE CUSTOM GUI
script.on_event(defines.events.on_gui_closed, function(event)
    if event.element and event.element.name == "sensing_frame" then
        local player = game.get_player(event.player_index)
        toggle_sensing_gui(player)
    end
end)

--DISPERSE SPORES
script.on_event(prototypes.recipe["spore-spreading"].on_crafted_event, function(event)
    storage.spore_timer[event.entity.surface.platform.index].ticks_remaining = 60*60
end)

script.on_nth_tick(30, function(event)
    --ADD EJECTED SPACE MINES TO STORAGE
    local target_item_name = "bio-space-mine"
    for _, force in pairs(game.forces) do
        for _, platform in pairs(force.platforms) do
            if platform.valid and #platform.ejected_items > 0 then
                local counter = 0
                for _, ejected_item in pairs(platform.ejected_items) do
                    if ejected_item.item.name.name == target_item_name then
                        counter = counter + 1
                    end
                end
                
                platform.clear_ejected_items()

                if platform.space_location ~= nil then
                    if not storage.space_mines[platform.space_location.name] then storage.space_mines[platform.space_location.name] = {} end
                    if storage.space_mines[platform.space_location.name].amount == nil then
                        storage.space_mines[platform.space_location.name].amount = counter
                    elseif storage.space_mines[platform.space_location.name].amount ~= nil then
                        storage.space_mines[platform.space_location.name].amount = storage.space_mines[platform.space_location.name].amount + counter
                    end
                    --game.print(target_item_name .. " = " .. storage.space_mines[platform.space_location.name].amount)
                elseif platform.space_connection ~= nil then
                    local place_name = get_place_name(platform)
                    if not storage.space_mines[place_name] then storage.space_mines[place_name] = {} end
                    if storage.space_mines[place_name].amount == nil then
                        storage.space_mines[place_name].amount = counter
                    elseif storage.space_mines[place_name].amount ~= nil then
                        storage.space_mines[place_name].amount = storage.space_mines[place_name].amount + counter
                    end
                    --game.print(target_item_name .. " = " .. storage.space_mines[platform.space_connection.name].amount)
                end
            end

            --SPAWN MINES
            local location
            local platform_size
            if platform.surface then -- DETECTS IF THE PLATFORM ACTUALLY EXISTS
                platform_size = storage.platform_dimensions[platform.index]
                if not storage.radar_timer[platform.index] then storage.radar_timer[platform.index] = {ticks_remaining = 0} end
                if storage.radar_timer[platform.index].ticks_remaining > 0 then
                    storage.radar_timer[platform.index].ticks_remaining = storage.radar_timer[platform.index].ticks_remaining - 30
                elseif storage.radar_timer[platform.index].ticks_remaining == 0 then
                    storage.radar_timer[platform.index].ticks_remaining = -1
                    for _, player in pairs(game.players) do 
                        if player.gui.screen.sensing_frame then
                            build_sensing_gui(player)
                        end
                    end
                end
                if storage.spore_timer[platform.index].ticks_remaining > 0 then
                    storage.spore_timer[platform.index].ticks_remaining = storage.spore_timer[platform.index].ticks_remaining - 30
                else
                    --GETS THE LOCATION OR CONNECTION OF THE SPACE PLATFORM
                    location = get_place_name(platform)

                    if location and storage.space_mines[location] and storage.space_mines[location].amount > 0 then
                        --game.print(storage.space_mines[location].amount)
                        local num = math.floor((storage.space_mines[location].amount / 100) + 1)
                        storage.space_mines[location].amount = storage.space_mines[location].amount - num
                        for _ = 0, num, 1 do
                            local x = math.random(platform_size.left - 25, platform_size.right + 25)
                            local random_orientation = math.random()
                            platform.surface.create_entity{name = "bio-space-mine", position = {x, platform_size.top - 50}, orientation = 0.25}
                        end
                    end
                    for _, mine in pairs(platform.surface.find_entities_filtered{area = {{platform_size.left - 30, platform_size.bottom + 10}, {platform_size.right + 30, platform_size.bottom + 30}}, name = "bio-space-mine"}) do
                        mine.die(platform.force, platform.hub)
                    end
                end
            end
        end
    end
end)

commands.add_command("build_combat_interface", {"space-warfare-command.rebuild-interface"}, function(command)
    local player = game.get_player(command.player_index)
    --build_silo_force_launch_button(player)
    build_combat_interface(player)
end)

commands.add_command("build_ship", {"space-warfare-command.build-ship-desc"}, function(command)
    if not command.parameter then
        game.get_player(command.player_index).print({"space-warfare-command.invalid-ship-and-location"})
        return
    end
    local parameters = {}
    for word in string.gmatch(command.parameter, "%S+") do
        table.insert(parameters, word)
    end
    local faction = parameters[1]
    if prototypes.mod_data[faction] then
        local ship = parameters[2] or nil
        local location = parameters[3] or nil
        local variant = tonumber(parameters[4]) or nil
        local bind_variant_attributes

        if prototypes.mod_data[faction].data[ship] == nil then
            game.get_player(command.player_index).print({"space-warfare-command.invalid-ship"})
            return
        end

        if location ~= nil and not prototypes.space_location[location] then
            game.get_player(command.player_index).print({"space-warfare-command.invalid-location"})
            return
        end

        if parameters[5] == "true" then
            bind_variant_attributes = true
        else
            bind_variant_attributes = false
        end
        pve_spawn_ship(location, faction, prototypes.mod_data[faction].data[ship], 1, variant, bind_variant_attributes)
    end
end)