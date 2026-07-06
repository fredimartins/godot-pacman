extends CanvasLayer

const ACTIONS := ["left", "right", "up", "down"]

@export var stick_radius := 64.0
@export var deadzone := 20.0

@onready var controls: Control = $Controls
@onready var base: Panel = $Controls/Base
@onready var knob: Panel = $Controls/Base/Knob

var touch_index := -1

func _ready() -> void:
	controls.visible = OS.has_feature("web") and DisplayServer.is_touchscreen_available()

	if not controls.visible:
		return

	get_viewport().size_changed.connect(reset_knob)
	call_deferred("reset_knob")

func _exit_tree() -> void:
	release_all_actions()

func _input(event: InputEvent) -> void:
	if not controls.visible:
		return

	if event is InputEventScreenTouch:
		handle_screen_touch(event)
	elif event is InputEventScreenDrag:
		handle_screen_drag(event)

func handle_screen_touch(event: InputEventScreenTouch) -> void:
	if event.pressed:
		if touch_index == -1 and is_in_joystick_area(event.position):
			touch_index = event.index
			update_stick(event.position)
	else:
		if event.index == touch_index:
			reset_stick()

func handle_screen_drag(event: InputEventScreenDrag) -> void:
	if event.index != touch_index:
		return

	update_stick(event.position)

func is_in_joystick_area(position: Vector2) -> bool:
	return position.distance_to(get_base_center()) <= stick_radius * 1.6

func update_stick(screen_position: Vector2) -> void:
	var offset := screen_position - get_base_center()

	if offset.length() > stick_radius:
		offset = offset.normalized() * stick_radius

	knob.position = (base.size - knob.size) * 0.5 + offset
	update_actions(offset)

func update_actions(offset: Vector2) -> void:
	release_all_actions()

	if offset.length() < deadzone:
		return

	if absf(offset.x) > absf(offset.y):
		if offset.x > 0.0:
			Input.action_press("right")
		else:
			Input.action_press("left")
	else:
		if offset.y > 0.0:
			Input.action_press("down")
		else:
			Input.action_press("up")

func reset_stick() -> void:
	touch_index = -1
	reset_knob()
	release_all_actions()

func reset_knob() -> void:
	knob.position = (base.size - knob.size) * 0.5

func get_base_center() -> Vector2:
	return base.get_global_rect().get_center()

func release_all_actions() -> void:
	for action in ACTIONS:
		Input.action_release(action)
