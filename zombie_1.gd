extends CharacterBody2D


const SPEED = 100.0
const JUMP_VELOCITY = -400.0
const ARRIVAL_DISTANCE = 5.0
@onready var level = get_parent().get_parent()
@onready var securityUI = get_parent().get_parent().get_parent().get_parent().find_child("SecurityUI")
var current_room: String
var target_room: String
var path: Array = []
var current_path_index = 0
var current_waypoint_index = 0
var last_direction := "down"
signal enemy_escaped

func _ready() -> void:
	call_deferred("initialize_enemy")

func _physics_process(delta: float) -> void:
	# Add the gravity.
	#if not is_on_floor():
		#velocity += get_gravity() * delta
	print("Position: ", global_position)
	print("Velocity: ", velocity)
	print("Target: ", target_room)
	print("Colliding: ", is_on_wall(), " ", is_on_ceiling(), " ", is_on_floor())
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
	if get_slide_collision_count() > 0:
		var collision = get_slide_collision(0)
		print("Collider: ", collision.get_collider())
		print("Collision normal: ", collision.get_normal())
		print("Collision position: ", collision.get_position())
	
func setup(start_room: String, exit: String):
	current_room = start_room
	target_room = exit
	
func initialize_enemy():
	for door in level.doors:
		door.door_state_changed.connect(_on_door_state_changed)
	calculate_path()
	
func set_collision_direction(direction: Vector2):
	#enable/disable collision based on direction
	if abs(direction.x) > abs(direction.y):
		if direction.x > 0:
			$AnimatedSprite2D.play("walk_right")
			$RightCollision.set_deferred("disabled", false)
			$LeftCollision.set_deferred("disabled", true)
			$TopDownCollision.set_deferred("disabled", true)
		else:
			$AnimatedSprite2D.play("walk_left")
			$RightCollision.set_deferred("disabled", true)
			$LeftCollision.set_deferred("disabled", false)
			$TopDownCollision.set_deferred("disabled", true)
	else:
		if direction.y > 0:
			$AnimatedSprite2D.play("walk_down")
			$RightCollision.set_deferred("disabled", true)
			$LeftCollision.set_deferred("disabled", true)
			$TopDownCollision.set_deferred("disabled", false)
			
		else:
			$AnimatedSprite2D.play("walk_up")
			$RightCollision.set_deferred("disabled", true)
			$LeftCollision.set_deferred("disabled", true)
			$TopDownCollision.set_deferred("disabled", false)
			
	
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
