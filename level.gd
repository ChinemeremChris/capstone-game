extends Node2D
var doors: Array = []
var passage_waypoints = {}
var connections = {}


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	doors = $Doors.get_children()	
	for path in $PassageMarkers.get_children():
		var waypoints = []
		for marker in path.get_children():
			waypoints.append(marker.global_position)
		passage_waypoints[path.name] = waypoints
		
	connections = {
		"Cafeteria": [
			{"room": "Weapons", "doors": null, "waypoints": passage_waypoints["CafeteriaToWeapons"]},
			{"room": "Storage", "doors": null, "waypoints": passage_waypoints["CafeteriaToStorage"]},
			{"room": "Admin", "doors": [14], "waypoints": passage_waypoints["CafeteriaToAdmin"]},
			{"room": "Medbay", "doors": [6], "waypoints": passage_waypoints["CafeteriaToMedbay"]},
			{"room": "Upper Engine", "doors": [15], "waypoints": passage_waypoints["CafeteriaToUpperEngine"]}
		],
		"Weapons": [
			{"room": "Cafeteria", "doors": null, "waypoints": passage_waypoints["WeaponsToCafeteria"]},
			{"room": "O2", "doors": [1, 13], "waypoints": passage_waypoints["WeaponsToO2"]},
			{"room": "Navigation", "doors": [1, 12], "waypoints": passage_waypoints["WeaponsToNavigation"]},
			{"room": "Shields", "doors": [1, 2], "waypoints": passage_waypoints["WeaponsToShields"]}
		],
		"O2": [
			{"room": "Weapons", "doors": [1, 13], "waypoints": passage_waypoints["O2ToWeapons"]},
			{"room": "Navigation", "doors": [12, 13], "waypoints": passage_waypoints["O2ToNavigation"]},
			{"room": "Shields", "doors": [2, 13], "waypoints": passage_waypoints["O2ToShields"]}
		],
		"Navigation": [
			{"room": "Weapons", "doors": [1, 12], "waypoints": passage_waypoints["NavigationToWeapons"]},
			{"room": "Shields", "doors": [2, 12], "waypoints": passage_waypoints["NavigationToShields"]},
			{"room": "O2", "doors": [12, 13], "waypoints": passage_waypoints["NavigationToO2"]}
		],
		"Shields": [
			{"room": "Navigation", "doors": [2, 12], "waypoints": passage_waypoints["ShieldsToNavigation"]},
			{"room": "Weapons", "doors": [1, 2], "waypoints": passage_waypoints["ShieldsToWeapons"]},
			{"room": "O2", "doors": [2, 13], "waypoints": passage_waypoints["ShieldsToO2"]},
			{"room": "Communications", "doors": [3], "waypoints": passage_waypoints["ShieldsToCommunications"]},
			{"room": "Storage", "doors": [11], "waypoints": passage_waypoints["ShieldsToStorage"]}
		],
		"Communications": [
			{"room": "Shields", "doors": [3], "waypoints": passage_waypoints["CommunicationsToShields"]},
			{"room": "Storage", "doors": [3, 11], "waypoints": passage_waypoints["CommunicationsToStorage"]}
		],
		"Storage": [
			{"room": "Shields", "doors": [11], "waypoints": passage_waypoints["StorageToShields"]},
			{"room": "Communications", "doors": [3, 11], "waypoints": passage_waypoints["StorageToCommunications"]},
			{"room": "Cafeteria", "doors": null, "waypoints": passage_waypoints["StorageToCafeteria"]},
			{"room": "Admin", "doors": [14], "waypoints": passage_waypoints["StorageToAdmin"]},
			{"room": "Electrical", "doors": [4, 10], "waypoints": passage_waypoints["StorageToElectrical"]},
			{"room": "Lower Engine", "doors": [9, 10], "waypoints": passage_waypoints["StorageToLowerEngine"]}
		],
		"Admin": [
			{"room": "Cafeteria", "doors": [14], "waypoints": passage_waypoints["AdminToCafeteria"]},
			{"room": "Storage", "doors": [14], "waypoints": passage_waypoints["AdminToStorage"]}
		],
		"Electrical": [
			{"room": "Storage", "doors": [4, 10], "waypoints": passage_waypoints["ElectricalToStorage"]},
			{"room": "Lower Engine", "doors": [4, 9], "waypoints": passage_waypoints["ElectricalToLowerEngine"]},
		],
		"Lower Engine": [
			{"room": "Electrical", "doors": [4, 9], "waypoints": passage_waypoints["LowerEngineToElectrical"]},
			{"room": "Reactor", "doors": [8], "waypoints": passage_waypoints["LowerEngineToReactor"]},
			{"room": "Security", "doors": [7], "waypoints": passage_waypoints["LowerEngineToSecurity"]},
			{"room": "Upper Engine", "doors": [5], "waypoints": passage_waypoints["LowerEngineToUpperEngine"]}
		],
		"Reactor": [
			{"room": "Lower Engine", "doors": [8], "waypoints": passage_waypoints["ReactorToLowerEngine"]},
			{"room": "Security", "doors": [7, 8], "waypoints": passage_waypoints["ReactorToSecurity"]},
			{"room": "Upper Engine", "doors": [5, 8], "waypoints": passage_waypoints["ReactorToUpperEngine"]}
		],
		"Security": [
			{"room": "Reactor", "doors": [7, 8], "waypoints": passage_waypoints["SecurityToReactor"]},
			{"room": "Lower Engine", "doors": [7], "waypoints": passage_waypoints["SecurityToLowerEngine"]},
			{"room": "Upper Engine", "doors": [5, 7], "waypoints": passage_waypoints["SecurityToUpperEngine"]}
		],
		"Upper Engine": [
			{"room": "Lower Engine", "doors": [5], "waypoints": passage_waypoints["UpperEngineToLowerEngine"]},
			{"room": "Reactor", "doors": [5, 8], "waypoints": passage_waypoints["UpperEngineToReactor"]},
			{"room": "Security", "doors": [5, 7], "waypoints": passage_waypoints["UpperEngineToSecurity"]},
			{"room": "Medbay", "doors": [6, 15], "waypoints": passage_waypoints["UpperEngineToMedbay"]},
			{"room": "Cafeteria", "doors": [15], "waypoints": passage_waypoints["UpperEngineToCafeteria"]}
		],
		"Medbay": [
			{"room": "Upper Engine", "doors": [6, 15], "waypoints": passage_waypoints["MedbayToUpperEngine"]},
			{"room": "Cafeteria", "doors": [6], "waypoints": passage_waypoints["MedbayToCafeteria"]}
		]
	}
	print("CONNECTIONS INITIALIZED: ", connections.keys())
	#print(connections.keys())
	#print(find_path("Cafeteria", "Shields"))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func find_path(start: String, target: String) -> Array:
	var current_queue = [start]
	var visited = {start: true}
	var previous = {}
	var previous_connections = {}
	while not current_queue.is_empty():
		var current_node = current_queue.pop_front()
		if current_node == target:
			break
		#print(connections.keys())
		#print(current_node)
		for neighbor in connections[current_node]:
			var neighbor_room = neighbor["room"]
			if not visited.has(neighbor_room):
				var can_pass = true
				if neighbor["doors"] != null:
					for door_num in neighbor["doors"]:
						if not doors[door_num - 1].is_open:
							can_pass = false
							break
				if can_pass:
					visited[neighbor_room] = true
					previous[neighbor_room] = current_node
					previous_connections[neighbor_room] = neighbor
					current_queue.append(neighbor_room)
	if not visited.has(target):
		return []
	var path = []
	var current = target
	while current != start:
		path.push_front(previous_connections[current])
		current = previous[current]
	return path
