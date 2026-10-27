--[[    NOT NEEDED ANYMORE
local function build_silo_force_launch_button(player)
    local anchor = {gui=defines.relative_gui_type.rocket_silo_gui, position=defines.relative_gui_position.top}
    --if player.gui.relative.frame then player.gui.relative.frame.destroy() end
    local frame = player.gui.relative.add{type="frame", anchor=anchor, name = "silo_button_frame"}
    frame.style.horizontal_align = "right"
    frame.style.width = 1320
    local filler = frame.add{type = "frame", style = "footer_filler"}
    filler.style.horizontally_stretchable = true
    filler.style.vertically_stretchable = true
    local force_launch_button = frame.add{type = "button", name = "force_launch_button", style = "red_back_button", caption = {"space-warfare-gui.launch_shipkiller"}}
    force_launch_button.style.width = 250
end]]

--BLOCKADE DETECTION
local function get_blockaded(platform, do_notification)
    if platform.space_location and platform.state == 7 or platform.state == 6 then
        local enemynum = 0
        --game.print("platform detected")
        for _, force in pairs(game.forces) do
            for _, enemy_platform in pairs(force.platforms) do
                if enemy_platform.space_location then
                    if enemy_platform.space_location.name == platform.space_location.name and enemy_platform.force.name ~= platform.force.name then
                        enemynum = enemynum + 1
                        if enemynum == 3 then
                            if do_notification == true then
                                force.add_custom_alert(enemy_platform.hub, { type = "space-location", name = platform.space_location.name}, {"", {"space-warfare-gui.enemy_detected_blockade"}, " ", platform.space_location.localised_name}, true)
                                force.play_sound({path = "blockade-incursion", volume_modifier = 1})
                            end
                            return true
                        end
                    end
                end
            end
        end
    end
end

--HELPER FUNCTION FOR CAMERA
local function ship_view_cam(platform, element)
    if platform.valid and element.parent.parent.name == platform.name then
        --game.print("platform ID found")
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
        if zoom < .1 then
            zoom = zoom * 64
            camera = camera_box.add{type = "minimap", force = force.name, position = position, zoom = zoom, style = "my_minimap_style", surface_index = platform.surface.index}
        else
            camera = camera_box.add{type = "camera", position = position, zoom = zoom, style = "my_camera_style", surface_index = platform.surface.index}
        end
    end
end

local function build_combat_buttons(player)
    local list_table = player.gui.relative.frame.list_frame
    if list_table == nil then
        game.print("vro")
        return true 
    end
    local camera_open_list = {open = false}
    if player.gui.relative.frame then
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
    local is_blockaded = false
    if player.physical_surface.platform then
        --game.print(player.surface.platform.name)
        is_blockaded = get_blockaded(player.surface.platform, false)
    end
    if is_blockaded == true then
        local is_blockaded_label = scroll_pane.add{type = "label", name = "is_blockaded_label", caption={"space-warfare-gui.ship_is_blockaded"}, style = "bold_label"}
    end
    for _, force in pairs(game.forces) do
        if force.platforms and force ~= player.force then
            for _, platform in pairs(force.platforms) do
                if platform.valid and platform.space_location == platformlocation then
                    local platform_controls_flow = scroll_pane.add{type = "flow", direction="horizontal", name = platform.name}
                    local map_add_flow = platform_controls_flow.add{type = "flow", direction="vertical", name = "map_add_flow"}
                    local platform_button = map_add_flow.add{type = "button", name = "platform_button", caption = platform.name, style = "list_box_item"}
                    platform_button.tags = {height = 200}
                    platform_button.style.width = 200
                    local attack_button = platform_controls_flow.add{
                        type = "sprite-button",
                        name = "attack_button",
                        --style = "compact_slot_sized_button",
                        --style = "red_button",
                        style = "attack_button",
                        auto_toggle = true,
                        sprite = "targeting-reticle",
                    }
                    local player_view = player.surface.name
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
    if detected_platforms_counter == 0 then
        local no_platforms_label = scroll_pane.add{type = "label", name = "no_platforms_label", caption={"space-warfare-gui.no_platforms_detected"}, style = "bold_label"}
    end
end

local function build_combat_interface(player)
    local anchor = {gui=defines.relative_gui_type.space_platform_hub_gui, position=defines.relative_gui_position.left}

    --if player.gui.relative.frame then player.gui.relative.frame.destroy() end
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
    --build_silo_force_launch_button(player)
end)

local function replace_turret(old_turret, new_turret_name, push_or_pull_filters)
    local health = old_turret.health
    local surface = old_turret.surface
    local position = old_turret.position
    local force = old_turret.force
    local direction = old_turret.direction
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
        raise_built = true,
        ignore_unprioritised = true,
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
            new_turret.ignore_unprioritised_targets = storage.turret_ignore[surface.index][position.x][position.y].ignore
        end
    end
    return new_turret
end

local function shoot_on(shooter_platform, target_platform)
    if #shooter_platform.surface.find_entities_filtered{name = "pvp-target-dummy"} > 0 then
        for _, dummy in pairs(shooter_platform.surface.find_entities_filtered{name = "pvp-target-dummy"}) do
            if dummy.valid then
                dummy.destroy()
            end
        end
    end
    shooter_platform.surface.create_entity{name = "pvp-target-dummy", position = {0, -500}, force = "enemy"}
    storage.platform_dummies[shooter_platform.surface.name] = {source_surface = shooter_platform, target_surface = target_platform, target_surface_ID = target_platform.surface.name}

    local gun_turrets = shooter_platform.surface.find_entities_filtered{name = "gun-turret"}
    local EDCL_turrets = shooter_platform.surface.find_entities_filtered{name = "energy-discharge-capsule-launcher"}
    --game.print("attacking turrets found: " .. #attacking_turrets)

    for _, turret in pairs(gun_turrets) do
        local new_turret = replace_turret(turret, "pvp-gun-turret", "push").set_priority_target(1, "pvp-target-dummy")
    end
    for _, turret in pairs(EDCL_turrets) do
        local new_turret = replace_turret(turret, "pvp-energy-discharge-capsule-launcher", "push").set_priority_target(1, "pvp-target-dummy")
    end
end

local function shoot_off(shooter_platform)
    for _, dummy in pairs(shooter_platform.surface.find_entities_filtered{name = "pvp-target-dummy"}) do
        if dummy.valid then
            dummy.destroy()
        end
    end

    local attacking_turrets = shooter_platform.surface.find_entities_filtered{name = "pvp-gun-turret"}
    local EDCL_turrets = shooter_platform.surface.find_entities_filtered{name = "pvp-energy-discharge-capsule-launcher"}
    --game.print("attacking turrets found: " .. #attacking_turrets)
    storage.platform_dummies[shooter_platform.surface.name] = nil

    for _, turret in pairs(attacking_turrets) do
        local new_turret = replace_turret(turret, "gun-turret", "pull")
    end
    for _, turret in pairs(EDCL_turrets) do
        local new_turret = replace_turret(turret, "energy-discharge-capsule-launcher", "pull")
    end
    storage.turret_filters[shooter_platform.surface.index] = nil
    storage.turret_ignore[shooter_platform.surface.index] = nil
end

script.on_event(defines.events.on_space_platform_changed_state, function(event)

    --DETECT A BLOCKADE
    local is_blockaded = get_blockaded(event.platform, true)
    if is_blockaded == true then
        event.platform.paused = true
    end

    if event.old_state == defines.space_platform_state.waiting_for_starter_pack or event.old_state == defines.space_platform_state.starter_pack_on_the_way then
        storage.platform_dimensions[event.platform.index] = {left = -4, right = 4, top = -4, bottom = 4}
        storage.spore_timer[event.platform.index] = {ticks_remaining = 600}
        storage.radar_timer[event.platform.index] = {ticks_remaining = 0}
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
    for num in pairs(storage.platform_dummies) do
        if storage.platform_dummies[num].target_surface_ID == event.platform.surface.name and is_blockaded == false then
            shoot_off(storage.platform_dummies[num].source_surface)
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
        if dummies.target_surface_ID == surface.name then
            shoot_off(dummies.source_surface)
        end
    end
end)

script.on_event(defines.events.on_gui_click, function(event)
    if event.element.type == "frame" then return end
    if event.element.parent.camera_box == nil then
        if event.element.name == "platform_button" then
            local platform_ID
            for _, force in pairs(game.forces) do
                if force.platforms then
                    --game.print("force found")
                    for _, platform in pairs(force.platforms) do
                        ship_view_cam(platform, event.element)
                    end
                end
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
                    if platform.valid and event.element.parent.name == platform.name then
                        platformtargetID = platform
                        platformshooterID = player.surface.platform
                        shoot_on(platformshooterID, platformtargetID)
                    end
                end
            end
        end

        for _, flow in pairs(event.element.parent.parent.children_names) do
            if flow ~= event.element.parent.name and event.element.parent.parent[flow].type == "flow" then
                event.element.parent.parent[flow].attack_button.enabled = false
            end
        end
    elseif event.element.name == "attack_button" and event.element.toggled == false then
        local player = game.get_player(event.player_index)
        platformshooterID = player.surface.platform
        --game.print(platformshooterID.name .. " no longer attacking")
        shoot_off(platformshooterID)

        for _, flow in pairs(event.element.parent.parent.children_names) do
            if event.element.parent.parent[flow].attack_button then
                event.element.parent.parent[flow].attack_button.enabled = true
            end
        end
    end
end)

--KILL SPACE PLATFORMS UNDER BUILDINGS THAT ARE DESTROYED IN COMBAT
script.on_event(defines.events.on_entity_died, function(event)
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
                end
            end
        end
    end
    --[[ NOT NEEDED ANYMORE
    if event.entity.name == "pvp-gun-turret" then
        replace_turret(event.entity, "gun-turret", 1)
    elseif event.entity.name == "pvp-energy-discharge-capsule-launcher" then
        replace_turret(event.entity, "energy-discharge-capsule-launcher", 1)
    end
    ]]
end)

--REPLACE TURRETS WITH PVP VERSIONS WHEN THEY ARE BUILT ON A PLATFORM THAT IS ATTACKING ANOTHER PLATFORM
script.on_event(defines.events.on_space_platform_built_entity, function(event)
    if event.entity.name == "gun-turret" and #event.entity.surface.find_entities_filtered{name = "pvp-gun-turret"} > 0 then
        replace_turret(event.entity, "pvp-gun-turret", "push").set_priority_target(1, "pvp-target-dummy")
    elseif event.entity.name == "energy-discharge-capsule-launcher" and #event.entity.surface.find_entities_filtered{name = "pvp-energy-discharge-capsule-launcher"} > 0 then
        replace_turret(event.entity, "pvp-energy-discharge-capsule-launcher", "push").set_priority_target(1, "pvp-target-dummy")
    end
end)

script.on_event(defines.events.on_entity_damaged, function(event)
    if event.entity.name == "pvp-target-dummy" and storage.platform_dummies[event.entity.surface.name].target_surface.valid and event.cause ~= nil then
        local shooter_platform = event.entity.surface
        local turret = event.cause
        local target_platform = storage.platform_dummies[shooter_platform.name].target_surface.surface
        local min_x = storage.platform_dimensions[storage.platform_dummies[shooter_platform.name].target_surface.index].left
        local max_x = storage.platform_dimensions[storage.platform_dummies[shooter_platform.name].target_surface.index].right
        local spawnx = math.random(min_x -5, max_x + 5) + (math.random(-100, 100) / 100)
        if turret.name == "pvp-gun-turret" and turret.valid then
            turret.surface.create_entity{
                name = "fake_bullet",
                position = turret.position,
                force = turret.force,
                source = turret,
                target = {math.random(-5, 5), -500},
                speed = 3,
                base_damage_modifiers = {damage_modifier = 1, damage_addition = event.original_damage_amount, radius_modifier = 1}
            }
            target_platform.create_entity{
                name = "real_bullet",
                position = {spawnx,-300},
                force = turret.force,
                target = {spawnx,-299},
                base_damage_modifiers = {damage_modifier = 1, damage_addition = event.original_damage_amount, radius_modifier = 1},
                snap_to_grid = false,
                speed = 3,
                max_range = storage.platform_dimensions[target_platform.platform.index].bottom + 400
            }
        elseif turret.name == "pvp-energy-discharge-capsule-launcher" and turret.valid then
            target_platform.create_entity{
                name = "attack-discharge-capsule",
                position = {spawnx,-300},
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
    if event.launched_by_rocket == true and event.cargo_pod.get_inventory(defines.inventory.cargo_unit).get_item_count_filtered("ship-killer-impactor") == 1 then
        game.print("S.K.I. Launched.")
        local platforms_list = {}
        local platforms_num = 0
        for _, force in pairs(game.forces) do
            --if force ~= event.cargo_pod.force then  FILTERING REMOVED FOR INDESCRIMINATE TARGETING
                for _, platform in pairs(event.cargo_pod.surface.planet.get_space_platforms(force)) do
                    table.insert(platforms_list, platform)
                    platforms_num = platforms_num + 1
                end
            --end
        end
        if platforms_num ~= 0 then
            local rand = math.random(1, platforms_num)
            platforms_list[rand].surface.create_entity{
                name = "ship_killer",
                position = {0.5,-300},
                force = event.cargo_pod.force,
                target = {0.5,0.5},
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


script.on_init(function()
    if not storage.platform_dummies then storage.platform_dummies = {source_surface = nil, target_surface = nil, target_surface_ID = nil, target_width = nil} end
    --if not storage.blockade then storage.blockade = {platforms = {}} end
    if not storage.space_mines then storage.space_mines = {amount = nil} end
    if not storage.platform_dimensions then storage.platform_dimensions = {top = -1, bottom = 1, left = -1, right = 1} end
    if not storage.spore_timer then storage.spore_timer = {ticks_remaining = 0} end
    if not storage.turret_filters then storage.turret_filters = {filter = nil} end
    if not storage.turret_ignore then storage.turret_ignore = {ignore = nil} end
    if not storage.radar_timer then storage.radar_timer = {ticks_remaining = 0} end
end)

script.on_event(defines.events.on_player_changed_surface, function(event)
    local player = game.get_player(event.player_index)
    build_combat_buttons(player)
end)

script.on_event(defines.events.on_sector_scanned, function(event)
    if event.radar.name == "low-orbit-scanner" then
        for _, force in pairs(game.forces) do
            if force.platforms and force ~= event.radar.force then
                for _, platform in pairs(force.platforms) do
                    --game.print("platform" .. platform.space_location.name)
                    --game.print("planet" .. event.radar.surface.name)
                    if platform.valid and platform.space_location.name == event.radar.surface.name then
                        force.add_custom_alert(event.radar, { type = "space-location", name = platform.space_location.name}, {"space-warfare-gui.enemy_detected_radar"}, true)
                        force.play_sound({path = "orbital-incursion"})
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
        local position = tile.position
        local size = storage.platform_dimensions[event.platform.index]
        --game.print("top = " .. size.top)
        --game.print("bottom = " .. size.bottom)
        --game.print("left = " .. size.left)
        --game.print("right = " .. size.right)
        if #event.platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.x, size.top},{position.x, size.bottom}}} == 0 and position.x == size.right then size.right = position.x - 1
        elseif #event.platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.x, size.top},{position.x, size.bottom}}} == 0 and position.x == size.left then size.left = position.x + 1 end
        if #event.platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.y, size.left},{position.y, size.right}}} == 0 and position.y == size.bottom then size.bottom = position.y - 1
        elseif #event.platform.surface.find_tiles_filtered{name = "space-platform-foundation", area = {{position.y, size.left},{position.y, size.right}}} == 0 and position.y == size.top then size.top = position.y + 1 end
        storage.platform_dimensions[event.platform.index] = {top = size.top, bottom = size.bottom, left = size.left, right = size.right}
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
    if player.surface.platform.space_location then
        local location_or_connection = player.surface.platform.space_location
        table.insert(adjecent_list, {location_or_connection.name, location_or_connection.localised_name})
        for name, connection in pairs(prototypes.space_connection) do
            if connection.to == location_or_connection then
                table.insert(adjecent_list, {connection.name, connection.localised_name})
                table.insert(adjecent_list, {connection.from.name, connection.from.localised_name})
            elseif connection.from == location_or_connection then
                table.insert(adjecent_list, {connection.name, connection.localised_name})
                table.insert(adjecent_list, {connection.to.name, connection.to.localised_name})
            end
        end
    else
        local location_or_connection = player.surface.platform.space_connection
        table.insert(adjecent_list, {location_or_connection.name, location_or_connection.localised_name})
        table.insert(adjecent_list, {location_or_connection.to.name, location_or_connection.to.localised_name})
        table.insert(adjecent_list, {location_or_connection.from.name, location_or_connection.from.localised_name})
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
                    local place_name
                    local distance
                    if platform.space_connection then
                        place_name = platform.space_connection.name
                    elseif platform.space_location then
                        place_name = platform.space_location.name
                    end
                    if place_name == adjecent_location_or_connection[1] and platform.index ~= player.surface.platform.index then
                        --DUMMY_FLOW IS TO MAKE THIS WORK WITH THE CAMERA CODE OF THE ATTACK GUI
                        local dummy_flow = location_connection_frame.add{type = "flow", direction = "horizontal", name = platform.name}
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
    for _, player in pairs(game.forces[event.entity.force.name].players) do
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

--ADD EJECTED SPACE MINES TO STORAGE
script.on_nth_tick(30, function(event)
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
                    if not storage.space_mines[platform.space_connection.name] then storage.space_mines[platform.space_connection.name] = {} end
                    if storage.space_mines[platform.space_connection.name].amount == nil then
                        storage.space_mines[platform.space_connection.name].amount = counter
                    elseif storage.space_mines[platform.space_connection.name].amount ~= nil then
                        storage.space_mines[platform.space_connection.name].amount = storage.space_mines[platform.space_connection.name].amount + counter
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
                    if platform.space_location then location = platform.space_location
                    elseif platform.space_connection then location = platform.space_connection
                    end

                    if storage.space_mines[location.name] and storage.space_mines[location.name].amount > 0 then
                        --game.print(storage.space_mines[location.name].amount)
                        local num = math.floor((storage.space_mines[location.name].amount / 100) + 1)
                        storage.space_mines[location.name].amount = storage.space_mines[location.name].amount - num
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

commands.add_command("build_combat_interface", "Rebuilds the combat interface of the player.", function(command)
    local player = game.get_player(command.player_index)
    --build_silo_force_launch_button(player)
    build_combat_interface(player)
end)