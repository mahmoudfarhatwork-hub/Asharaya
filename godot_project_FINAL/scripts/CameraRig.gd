extends Node3D
# كاميرا منظور ثالث: السحب في مساحة اليمين يدوّر الكاميرا فقط ولا يهاجم.

const TOUCH_SENSITIVITY := 0.0048
const MOUSE_SENSITIVITY := 0.0032
const MIN_PITCH := deg_to_rad(-48.0)
const MAX_PITCH := deg_to_rad(24.0)


func _ready() -> void:
	rotation.x = deg_to_rad(-13.0)
	if MobileControls.is_mobile():
		MobileControls.camera_dragged.connect(_on_camera_dragged)
	set_process_input(true)


func _input(event: InputEvent) -> void:
	if MobileControls.is_mobile():
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apply_look(event.relative, MOUSE_SENSITIVITY)


func _on_camera_dragged(delta: Vector2) -> void:
	_apply_look(delta, TOUCH_SENSITIVITY)


func _apply_look(delta: Vector2, sensitivity: float) -> void:
	rotation.y -= delta.x * sensitivity
	rotation.x = clampf(rotation.x - delta.y * sensitivity, MIN_PITCH, MAX_PITCH)
