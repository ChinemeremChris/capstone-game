extends Node2D
@onready var viewport = $CameraViewport
@onready var camera_feed = $SecurityUI/Control/Monitor/CameraFeed
@onready var cameras: Array = $CameraViewport/Environment/Cameras.get_children().map(
	func (child): return child.get_node("Camera2D")
)

func _ready():
	camera_feed.texture = viewport.get_texture()
	$SecurityUI.camera_selected.connect(_on_camera_selected)

func _on_camera_selected(camera_number: int):
	cameras[camera_number-1].make_current()
