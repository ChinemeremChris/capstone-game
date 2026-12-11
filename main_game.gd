extends Node2D
@onready var viewport = $CameraViewport
@onready var camera_feed = $SecurityUI/Control/Monitor/CameraFeed
@onready var cameras: Array = $CameraViewport/Environment/Cameras.get_children().map(
	func (child): return child.get_node("Camera2D")
)
@onready var doors: Array = $CameraViewport/Environment/Doors.get_children()
@onready var enemies: Array = $CameraViewport/Environment/Enemies.get_children()

const ROUND_DURATION = 60.0
const MAX_POWER = 100.0
const BASE_POWER_DRAIN = 0.5
const POWER_DRAINED_PER_CLOSED_DOOR = 0.1
var time_remaining: float
var game_over = false
var current_power: float
var power_depleted = false


func _ready():
	time_remaining = ROUND_DURATION
	current_power = MAX_POWER
	camera_feed.texture = viewport.get_texture()
	$SecurityUI.camera_selected.connect(_on_camera_selected)
	$SecurityUI.door_control_requested.connect(_on_door_control_requested)
	for i in range(doors.size()):
		doors[i].door_state_changed.connect(
			func(is_open): $SecurityUI._update_door_status(i+1, is_open)
		)
	for i in range(enemies.size()):
		enemies[i].enemy_escaped.connect(_on_enemy_escaped)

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

func _on_door_control_requested(door_number: int):
	doors[door_number-1].toggle_door()
	
func _on_enemy_escaped():
	if game_over:
		return
	game_over = true
	print("An enemy escaped. Game Over!")
	
func win_game():
	game_over = true
	print("You Win!")
	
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
		if not door.is_open():
			door.open_door()
