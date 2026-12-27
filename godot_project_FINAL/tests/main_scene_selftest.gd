extends SceneTree
# Verifies that the configured launch scene is the playable starter settlement.

var passed := 0
var failed := 0

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await process_frame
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
			packed = null

	var tree_dir := "res://assets/environment/trees/common"
	var tree_asset_text := FileAccess.get_file_as_string(tree_dir.path_join("CommonTree_1.gltf"))
	check(tree_asset_text != "", "CommonTree_1 GLTF file is readable")
	var tree_asset: Variant = JSON.parse_string(tree_asset_text)
	check(tree_asset is Dictionary, "CommonTree_1 GLTF is valid JSON")
	if tree_asset is Dictionary:
		var tree_images = tree_asset.get("images", [])
		check(tree_images is Array and tree_images.is_empty(), "CommonTree_1 has no broken external texture references")
		var tree_buffers = tree_asset.get("buffers", [])
		check(tree_buffers is Array and not tree_buffers.is_empty(), "CommonTree_1 defines its mesh buffer")
		if tree_buffers is Array:
			for buffer_data in tree_buffers:
				if buffer_data is Dictionary:
					var uri := str(buffer_data.get("uri", ""))
					check(uri != "" and FileAccess.file_exists(tree_dir.path_join(uri)), "CommonTree_1 mesh buffer exists: " + uri)

	await process_frame
	print("MAIN SCENE SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("MAIN SCENE SELFTEST FAIL: " + label)
