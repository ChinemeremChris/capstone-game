extends CanvasLayer
@onready var camLabel = $Control/Header/CamLabel
@onready var buttons = $Control/Monitor/CamBtns.get_children()
signal camera_selected(camera_number: int)

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	for i in range(buttons.size()):
		buttons[i].pressed.connect(_on_camera_button_pressed.bind(i+1))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func _on_camera_button_pressed(camera_number: int):
	if camera_number < 10:
		camLabel.text = "CAM 0" + str(camera_number)
	else:
		camLabel.text = "CAM " + str(camera_number)
	camera_selected.emit(camera_number)
