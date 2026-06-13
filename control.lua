local barrage_queue = {}
script.on_event("give-salvo-tool", function(event)
    local player = game.get_player(event.player_index)
    if not player then return end

    player.clear_cursor()

    player.cursor_stack.set_stack{
        name = "salvo-artillery-tool",
        count = 1
    }

    player.print("Drag a box.")
end)
 

local function get_angle(from, to)
    return math.atan2(to.y - from.y, to.x - from.x)
end

local function angle_diff(a, b)
    local diff = (b - a + math.pi) % (2 * math.pi) - math.pi
    return math.abs(diff)
end

local ROT_SPEED = math.pi / 90

script.on_event(defines.events.on_player_selected_area, function(event)
    if event.item ~= "salvo-artillery-tool" then return end

    local targets = {}

    local player = game.get_player(event.player_index)
    local surface = player.surface
    local force = player.force
    for _, entity in pairs(event.entities) do
        if entity.force.name == "enemy" then
            if entity.type == "unit-spawner" or entity.type == "turret" then
                targets[#targets + 1] = entity.position
            end
        end
    end
    if #targets == 0 then
        player.print("No targets selected.")
        return
    end 

    local artillery = surface.find_entities_filtered{
        force = force,
        type = {"artillery-turret", "artillery-wagon"}
    }
    if #artillery == 0 then
        player.print("No artillery found.")
        return
    end 
    local shots = {}
    local longest = 0
 
    local force = game.players[event.player_index].force
    -- Vanilla artillery time: Research bonus
    --local base_cooldown = prototypes.entity["artillery-turret"].guns[1].attack_parameters.cooldown
    --local cooldown = math.ceil(base_cooldown / (1 + force.artillery_turret_speed_modifier))
    -- Vanilla artillery range : Research bonus
    local base_range = 560 
    local max_range = base_range * (1 + force.artillery_range_modifier)   

    local count = math.min(#targets, #artillery)

    for i = 1, count do
        local target = targets[i]
        local gun = artillery[i]         
        local dx = target.x - gun.position.x    
        local dy = target.y - gun.position.y      
        local distance = math.sqrt(dx * dx + dy * dy)  
        if distance >= max_range  then     
        	goto continue 
        end
        -- tune experimentally       
        local flight = distance / 3 
        local current_angle =            (gun.orientation or 0) * 2 * math.pi 
        local desired_angle =            get_angle(gun.position, target)       
        local rot_delay =            angle_diff(current_angle, desired_angle)            / ROT_SPEED       
        local total_ready_time =            flight + rot_delay       
        if total_ready_time > longest 
        then            longest = total_ready_time        
        end
        shots[#shots + 1] = { gun = gun, 
                target = target,
                flight = flight,
                rot_delay = rot_delay,
                total_ready_time = total_ready_time
                } 
 
    	::continue::
    end
    
    
    
    local base_tick = game.tick + 60

    for _, shot in pairs(shots) do

        local delay = longest - shot.total_ready_time

        barrage_queue[#barrage_queue + 1] = {
            fire_tick = base_tick + math.floor(delay),
            gun = shot.gun,
            target = shot.target
        }
    end
end)


script.on_event(defines.events.on_tick, function(event)
    for i = #barrage_queue, 1, -1 do
        local shot = barrage_queue[i]

        if event.tick >= shot.fire_tick then
            if shot.gun.valid then
              -- consume one shell
		local removed = shot.gun.remove_item{
		    name = "artillery-shell",
		    count = 1
		}
		if removed == 1 then
		        shot.gun.surface.create_entity{
		            name = "artillery-projectile",
		            position = shot.gun.position,
		            target = shot.target,
		            force = shot.gun.force
		        }
		end
 
            end

            table.remove(barrage_queue, i)
        end
    end
end)
