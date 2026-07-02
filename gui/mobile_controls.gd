extends Control

class_name MobileControls


const MOVE_ACTIONS := ["move_left", "move_right", "move_up", "move_down"]

@export var joystick_radius := 86.0
@export var joystick_deadzone := 0.18

@onready var joystick_area := $JoystickArea as Control
@onready var joystick_knob := $JoystickArea/Base/Knob as Control
@onready var inventory_button := $ActionButtons/InventoryButton as Button
@onready var interact_button := $ActionButtons/InteractButton as Button
@onready var attack_button := $ActionButtons/AttackButton as Button

var joystick_touch_id := -1
var joystick_mouse_active := false
var joystick_vector := Vector2.ZERO


func _ready() -> void:
	joystick_knob.position = _knob_center()
	inventory_button.pressed.connect(func() -> void:
		_emit_action_tap("toggle_inventory")
	)
	interact_button.button_down.connect(func() -> void:
		_emit_action("interact", true)
	)
	interact_button.button_up.connect(func() -> void:
		_emit_action("interact", false)
	)
	attack_button.button_down.connect(func() -> void:
		_emit_action("attack", true)
	)
	attack_button.button_up.connect(func() -> void:
		_emit_action("attack", false)
	)


func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_handle_touch(event)
	elif event is InputEventScreenDrag:
		_handle_drag(event)
	elif event is InputEventMouseButton:
		_handle_mouse_button(event)
	elif event is InputEventMouseMotion:
		_handle_mouse_motion(event)


func _exit_tree() -> void:
	_release_movement()
	_emit_action("interact", false)
	_emit_action("attack", false)


func _handle_touch(event: InputEventScreenTouch) -> void:
	if event.pressed and joystick_touch_id == -1:
		if not _is_inside_joystick_area(event.position):
			return
		joystick_touch_id = event.index
		_update_joystick(_to_joystick_position(event.position))
		get_viewport().set_input_as_handled()
	elif not event.pressed and event.index == joystick_touch_id:
		joystick_touch_id = -1
		_reset_joystick()
		get_viewport().set_input_as_handled()


func _handle_drag(event: InputEventScreenDrag) -> void:
	if event.index != joystick_touch_id:
		return
	_update_joystick(_to_joystick_position(event.position))
	get_viewport().set_input_as_handled()


func _handle_mouse_button(event: InputEventMouseButton) -> void:
	if event.button_index != MOUSE_BUTTON_LEFT:
		return
	if event.pressed:
		if not _is_inside_joystick_area(event.position):
			return
		joystick_mouse_active = true
		_update_joystick(_to_joystick_position(event.position))
		get_viewport().set_input_as_handled()
	else:
		if not joystick_mouse_active:
			return
		joystick_mouse_active = false
		_reset_joystick()
		get_viewport().set_input_as_handled()


func _handle_mouse_motion(event: InputEventMouseMotion) -> void:
	if not joystick_mouse_active:
		return
	_update_joystick(_to_joystick_position(event.position))
	get_viewport().set_input_as_handled()


func _update_joystick(local_position: Vector2) -> void:
	var center := joystick_area.size * 0.5
	var delta := local_position - center
	var clamped := delta.limit_length(joystick_radius)
	joystick_vector = clamped / joystick_radius
	if joystick_vector.length() < joystick_deadzone:
		joystick_vector = Vector2.ZERO
	joystick_knob.position = _knob_center() + clamped
	_apply_movement(joystick_vector)


func _apply_movement(vector: Vector2) -> void:
	Input.action_release("move_left")
	Input.action_release("move_right")
	Input.action_release("move_up")
	Input.action_release("move_down")

	if vector.x < -joystick_deadzone:
		Input.action_press("move_left", absf(vector.x))
	elif vector.x > joystick_deadzone:
		Input.action_press("move_right", vector.x)

	if vector.y < -joystick_deadzone:
		Input.action_press("move_up", absf(vector.y))
	elif vector.y > joystick_deadzone:
		Input.action_press("move_down", vector.y)


func _release_movement() -> void:
	for action in MOVE_ACTIONS:
		Input.action_release(action)


func _reset_joystick() -> void:
	joystick_vector = Vector2.ZERO
	joystick_knob.position = _knob_center()
	_release_movement()


func _is_inside_joystick_area(local_position: Vector2) -> bool:
	return joystick_area.get_rect().has_point(local_position)


func _to_joystick_position(local_position: Vector2) -> Vector2:
	return local_position - joystick_area.position


func _emit_action_tap(action: StringName) -> void:
	_emit_action(action, true)
	await get_tree().process_frame
	_emit_action(action, false)


func _emit_action(action: StringName, pressed: bool) -> void:
	if pressed:
		Input.action_press(action)
	else:
		Input.action_release(action)

	var event := InputEventAction.new()
	event.action = action
	event.pressed = pressed
	Input.parse_input_event(event)


func _knob_center() -> Vector2:
	return Vector2(32.0, 32.0)
