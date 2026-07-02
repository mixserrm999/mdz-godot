extends CharacterBody2D

class_name DrivableCar


@export var acceleration := 520.0
@export var reverse_acceleration := 360.0
@export var max_speed := 190.0
@export var friction := 420.0
@export var turn_speed := 8.0
@export var exit_offset := Vector2(0.0, 42.0)

@onready var interaction_area := $InteractionArea as InteractionArea
@onready var camera := $Camera2D as Camera2D
@onready var engine_idle := $EngineIdle as AudioStreamPlayer2D
@onready var door_open := $DoorOpen as AudioStreamPlayer2D
@onready var door_close := $DoorClose as AudioStreamPlayer2D

var driver: Player
var exit_cooldown := 0.0
var player_camera: Camera2D
var player_collision_shape: CollisionShape2D


func _ready() -> void:
	interaction_area.interaction_inputted.connect(_try_enter)
	camera.enabled = false


func _physics_process(delta: float) -> void:
	if exit_cooldown > 0.0:
		exit_cooldown -= delta

	if not is_instance_valid(driver):
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
		move_and_slide()
		return

	if Input.is_action_just_pressed("interact") and exit_cooldown <= 0.0:
		exit_car()
		return

	_drive(delta)
	driver.global_position = global_position


func _drive(delta: float) -> void:
	var input_vector := Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if input_vector == Vector2.ZERO:
		velocity = velocity.move_toward(Vector2.ZERO, friction * delta)
	else:
		var accel := acceleration if input_vector.y <= 0.0 else reverse_acceleration
		velocity = velocity.move_toward(input_vector.normalized() * max_speed, accel * delta)
		rotation = lerp_angle(rotation, velocity.angle(), minf(turn_speed * delta, 1.0))

	move_and_slide()


func _try_enter() -> void:
	if is_instance_valid(driver):
		return

	var player := get_tree().get_first_node_in_group("player") as Player
	if not is_instance_valid(player):
		return

	enter_car(player)


func enter_car(player: Player) -> void:
	driver = player
	exit_cooldown = 0.25
	player.global_position = global_position
	player.visible = false
	player.set_physics_process(false)
	player.set_process_input(false)
	player.set_process_unhandled_input(false)

	player_collision_shape = player.get_node_or_null("CollisionShape2D") as CollisionShape2D
	if player_collision_shape:
		player_collision_shape.disabled = true

	player_camera = player.get_node_or_null("Camera2D") as Camera2D
	if player_camera:
		player_camera.enabled = false
	camera.enabled = true

	interaction_area.enabled = false
	door_open.play()
	engine_idle.play()


func exit_car() -> void:
	var exiting_player := driver
	driver = null
	exit_cooldown = 0.25

	if is_instance_valid(exiting_player):
		exiting_player.global_position = global_position + exit_offset.rotated(rotation)
		exiting_player.visible = true
		exiting_player.set_physics_process(true)
		exiting_player.set_process_input(true)
		exiting_player.set_process_unhandled_input(true)

	if player_collision_shape:
		player_collision_shape.disabled = false
	if player_camera:
		player_camera.enabled = true
	camera.enabled = false

	interaction_area.enabled = true
	engine_idle.stop()
	door_close.play()
