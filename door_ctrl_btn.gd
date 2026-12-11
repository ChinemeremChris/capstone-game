extends PanelContainer
@export var door_number: String = "Door 1"
@export var facility_name: String = "Facility Name"
@onready var door_label = $VBoxContainer/DoorNumber
@onready var facility_label = $VBoxContainer/FacilityName

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	door_label.text = door_number
	facility_label.text = facility_name


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
