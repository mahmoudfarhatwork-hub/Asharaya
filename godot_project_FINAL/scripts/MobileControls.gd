extends Node
# تحكم لمس: عصا يسار، أزرار مخصصة، ومساحة سحب يمين للكاميرا.
# لا يتم تحويل اللمس إلى هجوم عن طريق أحداث الماوس.

signal attack_pressed
signal camera_dragged(delta: Vector2)

const DEAD_ZONE := 0.12

var enabled: bool = false
var gameplay_active: bool = false
var layout: Dictionary = {}
var movement_vector: Vector2 = Vector2.ZERO
var run_held: bool = false
var jump_just_pressed: bool = false
var interact_just_pressed: bool = false
var attack_just_pressed: bool = false

var _joystick_index: int = -1
var _run_index: int = -1
var _camera_index: int = -1
var _camera_last_pos: Vector2 = Vector2.ZERO
var _canvas: CanvasLayer
var _knob: TouchCircle


func is_mobile() -> bool:
	return OS.get_name() == "Android" or OS.get_name() == "iOS"


func _ready() -> void:
	if not is_mobile():
		return
	enabled = true
	set_process_input(true)
	_canvas = CanvasLayer.new()
	_canvas.layer = 100
	_canvas.visible = false
	get_tree().root.call_deferred("add_child", _canvas)
	get_viewport().size_changed.connect(_on_viewport_resized)
	configure(get_viewport().get_visible_rect().size)


func set_gameplay_active(active: bool) -> void:
	gameplay_active = active and enabled
	if _canvas != null:
		_canvas.visible = gameplay_active
	if not gameplay_active:
		_reset_touch_state()


func _reset_touch_state() -> void:
	_joystick_index = -1
	_run_index = -1
	_camera_index = -1
	movement_vector = Vector2.ZERO
	run_held = false
	jump_just_pressed = false
	interact_just_pressed = false
	attack_just_pressed = false


func _on_viewport_resized() -> void:
	configure(get_viewport().get_visible_rect().size)


func configure(view_size: Vector2) -> void:
	layout = TouchLayout.compute(view_size)
	if _canvas != null:
		_rebuild_visuals()


func _rebuild_visuals() -> void:
	for child in _canvas.get_children():
		child.queue_free()

	var joystick: Dictionary = layout["joystick"]
	_add_circle(joystick["center"], joystick["radius"], Color(0.08, 0.09, 0.12, 0.34), "")
	_knob = _add_circle(joystick["center"], float(joystick["radius"]) * 0.46, Color(0.78, 0.78, 0.82, 0.62), "")

	var labels := {"attack": "ATK", "jump": "JUMP", "run": "RUN", "interact": "USE"}
	var colors := {
		"attack": Color(0.78, 0.12, 0.10, 0.72),
		"jump": Color(0.10, 0.34, 0.68, 0.72),
		"run": Color(0.62, 0.32, 0.08, 0.72),
		"interact": Color(0.08, 0.48, 0.22, 0.72),
	}
	for key in labels:
		var button: Dictionary = layout["buttons"][key]
		_add_circle(button["center"], button["radius"], colors[key], labels[key])


func _add_circle(center: Vector2, radius: float, color: Color, text: String) -> TouchCircle:
	var circle := TouchCircle.new()
	circle.position = center - Vector2(radius, radius)
	circle.size = Vector2(radius * 2.0, radius * 2.0)
	circle.mouse_filter = Control.MOUSE_FILTER_IGNORE
	circle.circle_color = color
	circle.label_text = text
	_canvas.add_child(circle)
	return circle


func _input(event: InputEvent) -> void:
	if not enabled or not gameplay_active:
		return

	if event is InputEventScreenTouch:
		if handle_touch(event.index, event.position, event.pressed):
			get_viewport().set_input_as_handled()
	elif event is InputEventScreenDrag:
		if handle_drag(event.index, event.position):
			get_viewport().set_input_as_handled()


func handle_touch(index: int, pos: Vector2, pressed: bool) -> bool:
	if not enabled or not gameplay_active or layout.is_empty():
		return false

	if pressed:
		match TouchLayout.hit_test(layout, pos):
			"joystick":
				if _joystick_index == -1:
					_joystick_index = index
					_update_joystick(pos)
					return true
			"attack":
				attack_just_pressed = true
				attack_pressed.emit()
				return true
			"jump":
				jump_just_pressed = true
				return true
			"interact":
				interact_just_pressed = true
				return true
			"run":
				if _run_index == -1:
					run_held = true
					_run_index = index
					return true
			"camera":
				if _camera_index == -1:
					_camera_index = index
					_camera_last_pos = pos
					return true
		return false

	if index == _joystick_index:
		_joystick_index = -1
		movement_vector = Vector2.ZERO
		_move_knob(layout["joystick"]["center"])
		return true
	if index == _camera_index:
		_camera_index = -1
		return true
	if index == _run_index:
		_run_index = -1
		run_held = false
		return true
	return false


func handle_drag(index: int, pos: Vector2) -> bool:
	if not enabled or not gameplay_active:
		return false
	if index == _joystick_index:
		_update_joystick(pos)
		return true
	if index == _camera_index:
		var drag_delta := pos - _camera_last_pos
		_camera_last_pos = pos
		if drag_delta.length_squared() > 0.0:
			camera_dragged.emit(drag_delta)
		return true
	return false


func _update_joystick(pos: Vector2) -> void:
	var center: Vector2 = layout["joystick"]["center"]
	var radius: float = layout["joystick"]["radius"]
	var offset := (pos - center).limit_length(radius)
	var vector := offset / radius
	movement_vector = vector if vector.length() >= DEAD_ZONE else Vector2.ZERO
	_move_knob(center + offset)


func _move_knob(center: Vector2) -> void:
	if _knob != null and is_instance_valid(_knob):
		_knob.position = center - _knob.size / 2.0


func consume_one_shot_inputs() -> void:
	jump_just_pressed = false
	interact_just_pressed = false
	attack_just_pressed = false
