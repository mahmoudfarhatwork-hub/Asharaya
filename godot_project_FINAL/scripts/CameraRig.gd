extends Node3D
# كاميرا منظور ثالث مستقلة عن دوران اللاعب؛ تظل تتبعه مكانيًا دون أن تدور معه تلقائيًا.

const TOUCH_SENSITIVITY := 0.0048
const MOUSE_SENSITIVITY := 0.0032
const MIN_PITCH := deg_to_rad(-48.0)
const MAX_PITCH := deg_to_rad(24.0)

var _yaw := 0.0
var _pitch := deg_to_rad(-13.0)


func _ready() -> void:
	_yaw = global_rotation.y
	_apply_world_rotation()
	if MobileControls.is_mobile():
		MobileControls.camera_dragged.connect(_on_camera_dragged)
	set_process_input(true)


func _process(_delta: float) -> void:
	# CameraPivot ابن للاعب لكي يتبعه، لكن اتجاهه يظل عالميًا ومستقلًا عن دوران اللاعب.
	_apply_world_rotation()


func _input(event: InputEvent) -> void:
	if MobileControls.is_mobile():
		return
	if event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		_apply_look(event.relative, MOUSE_SENSITIVITY)


func _on_camera_dragged(delta: Vector2) -> void:
	_apply_look(delta, TOUCH_SENSITIVITY)


func _apply_look(delta: Vector2, sensitivity: float) -> void:
	_yaw = wrapf(_yaw - delta.x * sensitivity, -PI, PI)
	_pitch = clampf(_pitch - delta.y * sensitivity, MIN_PITCH, MAX_PITCH)
	_apply_world_rotation()


func _apply_world_rotation() -> void:
	global_rotation = Vector3(_pitch, _yaw, 0.0)
