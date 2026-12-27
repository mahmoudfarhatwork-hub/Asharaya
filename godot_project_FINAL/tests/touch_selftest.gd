extends SceneTree
# اختبارات مناطق اللمس: الحركة والهجوم والكاميرا لا تتداخل.

var passed := 0
var failed := 0
const SIZES := [Vector2(1280, 720), Vector2(1560, 720), Vector2(800, 480), Vector2(2340, 1080), Vector2(1920, 1080), Vector2(1080, 2340)]


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await process_frame
	_test_layout()
	_test_hit_test()
	_test_controls_logic()
	await _test_camera_relative_movement()
	print("TOUCH SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("  FAIL: ", label)


func _all_controls(layout: Dictionary) -> Array:
	var items: Array = [{"name": "joystick", "c": layout["joystick"]["center"], "r": layout["joystick"]["radius"]}]
	for key in ["attack", "jump", "run", "interact"]:
		items.append({"name": key, "c": layout["buttons"][key]["center"], "r": layout["buttons"][key]["radius"]})
	return items


func _test_layout() -> void:
	for size in SIZES:
		var layout: Dictionary = TouchLayout.compute(size)
		var items := _all_controls(layout)
		for item in items:
			var center: Vector2 = item["c"]
			var radius: float = item["r"]
			check(center.x - radius >= 8.0 and center.y - radius >= 8.0 and center.x + radius <= size.x - 8.0 and center.y + radius <= size.y - 8.0, "%s: %s inside screen" % [str(size), item["name"]])
			check(radius * 2.0 >= 0.11 * minf(size.x, size.y), "%s: %s touch target large enough" % [str(size), item["name"]])
		var overlap := false
		for i in items.size():
			for j in range(i + 1, items.size()):
				if (items[i]["c"] as Vector2).distance_to(items[j]["c"]) < float(items[i]["r"]) + float(items[j]["r"]):
					overlap = true
		check(not overlap, "%s: gameplay controls do not overlap" % str(size))
		check((layout["joystick"]["center"] as Vector2).x < size.x * 0.4, "%s: joystick left" % str(size))
		check((layout["buttons"]["attack"]["center"] as Vector2).x > size.x * 0.55, "%s: attack right" % str(size))


func _test_hit_test() -> void:
	var layout: Dictionary = TouchLayout.compute(Vector2(1560, 720))
	check(TouchLayout.hit_test(layout, layout["buttons"]["attack"]["center"]) == "attack", "attack button hit target")
	check(TouchLayout.hit_test(layout, layout["buttons"]["jump"]["center"]) == "jump", "jump button hit target")
	check(TouchLayout.hit_test(layout, layout["buttons"]["run"]["center"]) == "run", "run button hit target")
	check(TouchLayout.hit_test(layout, layout["buttons"]["interact"]["center"]) == "interact", "interact button hit target")
	check(TouchLayout.hit_test(layout, layout["joystick"]["center"]) == "joystick", "joystick hit target")
	check(TouchLayout.hit_test(layout, Vector2(1200, 330)) == "camera", "right empty area is camera zone")
	check(TouchLayout.hit_test(layout, Vector2(600, 100)) == "", "left empty area does not trigger an action")


func _test_controls_logic() -> void:
	var controls = load("res://scripts/MobileControls.gd").new()
	controls.enabled = true
	controls.set_gameplay_active(true)
	controls.configure(Vector2(1560, 720))
	var layout: Dictionary = controls.layout
	var joystick: Vector2 = layout["joystick"]["center"]
	var joystick_radius: float = layout["joystick"]["radius"]

	controls.handle_touch(0, joystick, true)
	controls.handle_drag(0, joystick + Vector2(joystick_radius * 0.5, 0))
	check(absf(controls.movement_vector.x - 0.5) < 0.05 and absf(controls.movement_vector.y) < 0.05, "half joystick drag gives about 0.5 on x")
	controls.handle_drag(0, joystick + Vector2(joystick_radius * 5.0, 0))
	check(controls.movement_vector.length() <= 1.001, "movement vector clamped")
	controls.handle_drag(0, joystick + Vector2(joystick_radius * 0.05, 0))
	check(controls.movement_vector == Vector2.ZERO, "joystick dead zone")
	controls.handle_drag(0, joystick + Vector2(joystick_radius * 0.9, 0))
	controls.handle_touch(1, layout["buttons"]["attack"]["center"], true)
	check(controls.attack_just_pressed, "attack button registers while joystick is held")
	check(controls.movement_vector.length() > 0.5, "joystick persists during attack")
	controls.consume_one_shot_inputs()
	check(not controls.attack_just_pressed, "attack press is one-shot")
	controls.handle_touch(0, joystick, false)
	check(controls.movement_vector == Vector2.ZERO, "joystick release stops movement")

	var run_center: Vector2 = layout["buttons"]["run"]["center"]
	controls.handle_touch(2, run_center, true)
	check(controls.run_held, "run held on press")
	controls.handle_drag(2, run_center + Vector2(500, -300))
	check(controls.run_held, "run stays held while finger moves")
	controls.handle_touch(2, run_center + Vector2(500, -300), false)
	check(not controls.run_held, "run stops on release")

	controls.handle_touch(3, layout["buttons"]["jump"]["center"], true)
	check(controls.jump_just_pressed, "jump registers")
	controls.handle_touch(4, layout["buttons"]["interact"]["center"], true)
	check(controls.interact_just_pressed, "interact registers")
	controls.consume_one_shot_inputs()

	var camera_deltas: Array = []
	controls.camera_dragged.connect(func(delta: Vector2): camera_deltas.append(delta))
	controls.handle_touch(5, Vector2(1200, 330), true)
	controls.handle_drag(5, Vector2(1235, 310))
	check(camera_deltas.size() == 1, "camera gesture emits one drag update")
	if camera_deltas.size() == 1:
		check((camera_deltas[0] as Vector2).is_equal_approx(Vector2(35, -20)), "camera receives pointer delta")
	check(not controls.attack_just_pressed, "camera gesture never triggers attack")
	controls.handle_touch(5, Vector2(1235, 310), false)

	controls.handle_touch(6, Vector2(780, 60), true)
	controls.handle_drag(6, Vector2(900, 60))
	check(controls.movement_vector == Vector2.ZERO, "camera zone never moves the joystick")
	controls.handle_touch(6, Vector2(900, 60), false)

	var desktop_controls = load("res://scripts/MobileControls.gd").new()
	desktop_controls.configure(Vector2(1560, 720))
	desktop_controls.handle_touch(0, desktop_controls.layout["buttons"]["attack"]["center"], true)
	check(not desktop_controls.attack_just_pressed, "disabled controls ignore input")
	controls.free()
	desktop_controls.free()


func _test_camera_relative_movement() -> void:
	var player = load("res://scripts/Player.gd").new()
	player.set_physics_process(false)
	var pivot := Node3D.new()
	pivot.name = "CameraPivot"
	player.add_child(pivot)
	root.add_child(player)
	await process_frame

	var forward: Vector3 = player._camera_relative_direction(Vector2(0, -1))
	check(forward.z < -0.99 and absf(forward.x) < 0.01, "forward movement follows camera at default yaw")

	pivot.global_rotation.y = PI / 2.0
	var rotated_forward: Vector3 = player._camera_relative_direction(Vector2(0, -1))
	check(rotated_forward.x < -0.99 and absf(rotated_forward.z) < 0.01, "forward movement rotates with camera yaw")

	var rotated_right: Vector3 = player._camera_relative_direction(Vector2(1, 0))
	check(rotated_right.z < -0.99 and absf(rotated_right.x) < 0.01, "right movement uses camera right vector")

	player.queue_free()
	await process_frame
