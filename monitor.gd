extends CanvasLayer
@onready var camLabel = $Control/Header/CamLabel
@onready var buttons = $Control/Monitor/CamBtns.get_children()
@onready var doorBtnContainers = $Control/Monitor/DoorBtns.get_children()
signal camera_selected(camera_number: int)
signal door_control_requested(door_number: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_camera_button_pressed.bind(i+1))
	for j in range(doorBtnContainers.size()):
		doorBtnContainers[j].get_node("VBoxContainer/Button").pressed.connect(_on_door_button_pressed.bind(j+1))
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_camera_button_pressed(camera_number: int):
	if camera_number < 10:
		camLabel.text = "CAM 0" + str(camera_number)
	else:
		camLabel.text = "CAM " + str(camera_number)
	camera_selected.emit(camera_number)
	
func _on_door_button_pressed(door_number: int):
	door_control_requested.emit(door_number)
	
func _set_dot_color(dot: Panel, color: Color):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	dot.add_theme_stylebox_override("panel", style)
	
func _set_button_color(button: Button, color: Color):
	var style = StyleBoxFlat.new()
	style.bg_color = color
	button.add_theme_stylebox_override("normal", style)
	#button.add_theme_stylebox_override("hover", style)
	#button.add_theme_stylebox_override("pressed", style)
	
func _update_door_status(door_number: int, is_open: bool):
	if is_open:
		doorBtnContainers[door_number-1].get_node("VBoxContainer/HBoxContainer/StatusLabel").text = "OPEN"
		_set_dot_color(doorBtnContainers[door_number-1].get_node("VBoxContainer/HBoxContainer/StatusDot"), Color("#17c71699"))
		doorBtnContainers[door_number-1].get_node("VBoxContainer/Button").text = "CLOSE"
		_set_button_color(doorBtnContainers[door_number-1].get_node("VBoxContainer/Button"), Color("#e5003b"))
	else:
		doorBtnContainers[door_number-1].get_node("VBoxContainer/HBoxContainer/StatusLabel").text = "CLOSED"
		_set_dot_color(doorBtnContainers[door_number-1].get_node("VBoxContainer/HBoxContainer/StatusDot"), Color("#da001699"))
		doorBtnContainers[door_number-1].get_node("VBoxContainer/Button").text = "OPEN"
		_set_button_color(doorBtnContainers[door_number-1].get_node("VBoxContainer/Button"), Color("#17c71699"))

func update_enemy_last_seen(room):
	$Control/Monitor/LastSeenLabel.text = "Last Seen-- " + room
