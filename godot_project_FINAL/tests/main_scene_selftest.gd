extends SceneTree
# Verifies that the configured launch scene is the playable starter settlement.

var passed := 0
var failed := 0

func _initialize() -> void:
	var main_scene_path := str(ProjectSettings.get_setting("application/run/main_scene", ""))
	check(main_scene_path == "res://scenes/StarterTown.tscn", "StarterTown is the configured launch scene (got %s)" % main_scene_path)

	var packed: PackedScene = null
	if main_scene_path != "":
		packed = load(main_scene_path) as PackedScene
	check(packed != null, "configured launch scene loads as PackedScene")

	if packed != null:
		var instance := packed.instantiate()
		check(instance != null, "configured launch scene instantiates")
		if instance != null:
			check(instance.get_node_or_null("TownBuilder") != null, "starter settlement has TownBuilder")
			check(instance.get_node_or_null("Player") != null, "starter settlement has Player")
			instance.free()

	print("MAIN SCENE SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("MAIN SCENE SELFTEST FAIL: " + label)
