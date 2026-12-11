extends Node2D
@onready var doorAnimatedSprite = $AnimatedSprite2D
@onready var doorCollision = $StaticBody2D/CollisionShape2D
@onready var is_open = true
@onready var main_game = get_parent().get_parent().get_parent().get_parent()
signal door_state_changed(is_open: bool)
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func toggle_door():
	if is_open:
		close_door()
	else:
		open_door()

func open_door():
	if not is_open:
		is_open = true
		doorCollision.disabled = true
		doorAnimatedSprite.play("open")
		door_state_changed.emit(is_open)

func close_door():
	if not main_game.power_depleted:
		if is_open:
			is_open = false
			doorCollision.disabled = false
			doorAnimatedSprite.play("close")
			door_state_changed.emit(is_open)
	else:
		return
