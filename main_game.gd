extends Node2D
@onready var viewport = $CameraViewport
@onready var camera_feed = $SecurityUI/Control/Monitor/CameraFeed
@onready var cameras: Array = $CameraViewport/Environment/Cameras.get_children().map(
	func (child): return child.get_node("Camera2D")
)
@onready var doors: Array = $CameraViewport/Environment/Doors.get_children()
@onready var enemy_scene = preload("res://Zombie1.tscn")
const ROUND_DURATION = 300.0
const MAX_POWER = 100.0
const BASE_POWER_DRAIN = 0.08
const POWER_DRAINED_PER_CLOSED_DOOR = 0.9
var time_remaining: float
var game_over = false
var current_power: float
var power_depleted = false


func _ready():
	spawn_enemy("Cafeteria", "Communications", Vector2($CameraViewport/Environment/SpawnPoints/Point1.global_position))
	#spawn_enemy("Upper Engine", "Electrical", Vector2($CameraViewport/Environment/SpawnPoints/Point2.global_position))
	time_remaining = ROUND_DURATION
	current_power = MAX_POWER
	camera_feed.texture = viewport.get_texture()
	$SecurityUI.camera_selected.connect(_on_camera_selected)
	$SecurityUI.door_control_requested.connect(_on_door_control_requested)
	for i in range(doors.size()):
		doors[i].door_state_changed.connect(
			func(is_open): $SecurityUI._update_door_status(i+1, is_open)
		)

func _process(delta: float) -> void:
	if game_over:
		return
	time_remaining -= delta
	$SecurityUI/Control/Header/TimeLabel.text = get_game_time()
	if time_remaining <= 0:
		time_remaining = 0
		win_game()
	
	var closed_doors = 0
	for door in doors:
		if not door.is_open:
			closed_doors += 1
	var total_drain = BASE_POWER_DRAIN + (closed_doors * POWER_DRAINED_PER_CLOSED_DOOR)
	current_power -= (total_drain * delta)
	current_power = maxf(current_power, 0.0)
	$SecurityUI/Control/Monitor/PowerLabel.text = "POWER: %.1f%%" % current_power
	if current_power <= 0:
		deplete_power()

func _on_camera_selected(camera_number: int):
	cameras[camera_number-1].make_current()
	var cameraDoor = {
		1: [],
		2: [1],
		3: [13],
		4: [12],
		5: [2],
		6: [3, 11],
		7: [3],
		8: [11],
		9: [4],
		10: [9],
		11: [7, 8],
		12: [8],
		13: [7],
		14: [5, 15],
		15: [6]
	}
	var cameraLocation = {
		1: "Cafeteria",
		2: "Weapons",
		3: "O2",
		4: "Navigation",
		5: "Shields",
		6: "Bottom Exit Passage",
		7: "Communications",
		8: "Storage",
		9: "Electrical",
		10: "Lower Engine",
		11: "Left Passage",
		12: "Reactor",
		13: "Security",
		14: "Upper Engine",
		15: "Medbay"
	}
	$SecurityUI/Control/Monitor/AssociatedDoorsLabel.text = "ASSOCIATED DOORS " + ", ".join(cameraDoor[camera_number]) 
	$SecurityUI/Control/Header/CamLabel.text = cameraLocation[camera_number]
	
func spawn_enemy(start: String, end:String, location:Vector2):
	var enemy = enemy_scene.instantiate()
	enemy.setup(start, end)
	enemy.enemy_escaped.connect(_on_enemy_escaped)
	$CameraViewport/Environment/Enemies.add_child(enemy)
	enemy.global_position = location
	
func _on_door_control_requested(door_number: int):
	doors[door_number-1].toggle_door()
	
func _on_enemy_escaped():
	if game_over:
		return
	game_over = true
	var time_survived = int(((ROUND_DURATION - time_remaining)/ROUND_DURATION) * 12.0)
	var game_over = preload("res://GameOver.tscn").instantiate()
	game_over.time_survived = time_survived
	get_tree().root.add_child(game_over)
	get_tree().current_scene.queue_free()
	get_tree().current_scene = game_over
	
func win_game():
	game_over = true
	get_tree().change_scene_to_file("res://victory.tscn")
	
func get_game_time():
	var elapsed_ratio = 1.0 - (time_remaining/ROUND_DURATION)
	var elapsed_hours = elapsed_ratio * 12.0
	var hour = (21 + int(elapsed_hours)) % 24
	var period = "AM" if hour < 12 else "PM"
	var display_hour = hour % 12
	if display_hour == 0:
		display_hour = 12
	return "%d %s" % [display_hour, period]

func deplete_power():
	if power_depleted:
		return
	power_depleted = true
	for door in doors:
		if not door.is_open:
			door.open_door()
