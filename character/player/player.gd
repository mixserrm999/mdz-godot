extends CharacterBody2D

class_name Player


var status := PlayerStatus
@onready
var inventory := $Inventory as PlayerInventory
@onready
var state_machine := $StateMachine as PlayerStateMachine
@onready
var animation_tree := $AnimationTree as AnimationTree
@onready
var playback := animation_tree.get('parameters/playback') as AnimationNodeStateMachinePlayback
@onready
var detection_area := $DetectionArea
var last_direction := Vector2.ZERO
var direction :Vector2
var target_position: Vector2
var weapon_state := PlayerStateMachine.WeaponState.MELEE_WEAPON
var punch_damage := 8.0
var punch_range := 18.0
var punch_radius := 12.0


func _ready() -> void:
	last_direction = Vector2.DOWN
	state_machine.set_state('Idle')
	inventory.equipment_changed.connect($Sprites.set_texture)
	detection_area.inventory = inventory

func _physics_process(delta) -> void:
	state_machine.run()
	if direction == Vector2.ZERO and target_position != Vector2.ZERO:
		direction = position.direction_to(target_position)
	else:
		target_position = Vector2.ZERO
	if direction:
		last_direction = direction
		velocity = velocity.move_toward(direction * status.speed, status.speed * 5 * delta)
	else:
		velocity = velocity.move_toward(Vector2.ZERO, status.speed * 4 * delta)
	move_and_slide()

func get_input_direction() -> void:
	direction = Input.get_vector('move_left', 'move_right', 'move_up', 'move_down')

func is_moving() -> bool:
	return velocity != Vector2.ZERO

func direction_to_mouse() -> Vector2:
	last_direction = position.direction_to(get_global_mouse_position())
	return last_direction

func face_attack_direction() -> Vector2:
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
		return direction_to_mouse()
	if direction != Vector2.ZERO:
		last_direction = direction.normalized()
	return last_direction if last_direction != Vector2.ZERO else Vector2.DOWN

func perform_punch_attack() -> void:
	var attack_direction := face_attack_direction()
	var shape := CircleShape2D.new()
	shape.radius = punch_radius

	var query := PhysicsShapeQueryParameters2D.new()
	query.shape = shape
	query.transform = Transform2D(0.0, global_position + attack_direction * punch_range)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	query.collide_with_bodies = true

	for hit in get_world_2d().direct_space_state.intersect_shape(query, 12):
		var collider := hit.get("collider") as Object
		if collider == self or not is_instance_valid(collider):
			continue
		_try_apply_punch_damage(collider)

func _try_apply_punch_damage(target: Object) -> void:
	if target.has_method("take_damage"):
		target.call("take_damage", punch_damage, self)
	elif target.has_method("apply_damage"):
		target.call("apply_damage", punch_damage, self)
	elif target.has_method("damage"):
		target.call("damage", punch_damage)
	elif target.has_method("hit"):
		target.call("hit", punch_damage, self)

func get_inventory() -> Array:
	return $Inventory.equipment_slots
