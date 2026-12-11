extends CharacterBody2D


const SPEED = 300.0
const JUMP_VELOCITY = -400.0
const ARRIVAL_DISTANCE = 5.0
@onready var level = get_parent().get_parent()
@onready var securityUI = get_parent().get_parent().get_parent().get_parent().find_child("SecurityUI")
var current_room = "Cafeteria"
var target_room = "Communications"
var path: Array = []
var current_path_index = 0
var current_waypoint_index = 0
signal enemy_escaped

func _ready() -> void:
	call_deferred("initialize_enemy")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	#if not is_on_floor():
		#velocity += get_gravity() * delta
#
	## Handle jump.
	#if Input.is_action_just_pressed("ui_accept") and is_on_floor():
		#velocity.y = JUMP_VELOCITY
		
	#if at the end of path
	if current_path_index >= path.size():
		velocity = Vector2.ZERO
		if current_room == target_room:
			escape()
		move_and_slide()
		return
	
	var connection = path[current_path_index]
	var waypoints = connection["waypoints"]
	
	#if at the end of waypoint list, go to next room in path
	if current_waypoint_index >= waypoints.size():
		current_room = connection["room"]
		current_waypoint_index = 0
		current_path_index += 1
		securityUI.update_enemy_last_seen(current_room)
		return
	
	var target_position = waypoints[current_waypoint_index]
	if global_position.distance_to(target_position) < ARRIVAL_DISTANCE:
		current_waypoint_index += 1
		return

	# Get the input direction and handle the movement/deceleration.
	# As good practice, you should replace UI actions with custom gameplay actions.
	var direction = global_position.direction_to(target_position)
	velocity = direction * SPEED
	set_collision_direction(direction)

	move_and_slide()
	
func initialize_enemy():
	for door in level.doors:
		door.door_state_changed.connect(_on_door_state_changed)
	calculate_path()
	
func set_collision_direction(direction: Vector2):
	#enable/disable collision based on direction
	if direction.x > 0 and direction.y > 0:
		$AnimatedSprite2D.play("walk_down_right")
		$RightCollision.disabled = false
		$LeftCollision.disabled = true
		$TopDownCollision.disabled = true
	elif direction.x > 0 and direction.y < 0:
		$AnimatedSprite2D.play("walk_up_right")
		$RightCollision.disabled = false
		$LeftCollision.disabled = true
		$TopDownCollision.disabled = true
	elif direction.x < 0 and direction.y > 0:
		$AnimatedSprite2D.play("walk_down_left")
		$RightCollision.disabled = true
		$LeftCollision.disabled = false
		$TopDownCollision.disabled = true
	elif direction.x < 0 and direction.y < 0:
		$AnimatedSprite2D.play("walk_up_left")
		$RightCollision.disabled = true
		$LeftCollision.disabled = false
		$TopDownCollision.disabled = true
	elif direction.x < 0:
		$AnimatedSprite2D.play("walk_left")
		$RightCollision.disabled = true
		$LeftCollision.disabled = false
		$TopDownCollision.disabled = true
	elif direction.x > 0:
		$AnimatedSprite2D.play("walk_right")
		$RightCollision.disabled = false
		$LeftCollision.disabled = true
		$TopDownCollision.disabled = true
	elif direction.y < 0:
		$AnimatedSprite2D.play("walk_up")
		$RightCollision.disabled = true
		$LeftCollision.disabled = true
		$TopDownCollision.disabled = false
	elif direction.y > 0:
		$AnimatedSprite2D.play("walk_down")
		$RightCollision.disabled = true
		$LeftCollision.disabled = true
		$TopDownCollision.disabled = false
	
func calculate_path():
	path = level.find_path(current_room, target_room)
	current_path_index = 0
	current_waypoint_index = 0
	
	if path.is_empty():
		velocity = Vector2.ZERO
		$AnimatedSprite2D.play("idle_down")
	
func _on_door_state_changed(is_open: bool):
	calculate_path()
	print("Door change detected: Is Open: ", is_open)
	
func escape():
	enemy_escaped.emit()
	queue_free()
