extends SceneTree
# إعدادات التصدير والعرض الأساسية لمشروع Android.

var passed: int = 0
var failed: int = 0


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await process_frame
	check(bool(ProjectSettings.get_setting("rendering/textures/vram_compression/import_etc2_astc", false)), "ETC2/ASTC texture import is enabled")
	var orientation: Variant = ProjectSettings.get_setting("display/window/handheld/orientation", 1)
	check(typeof(orientation) == TYPE_INT and int(orientation) == 0, "handheld orientation is landscape")
	check(str(ProjectSettings.get_setting("display/window/stretch/mode", "")) == "canvas_items", "UI stretch mode is canvas_items")
	check(str(ProjectSettings.get_setting("display/window/stretch/aspect", "")) == "expand", "stretch aspect is expand")
	check(str(ProjectSettings.get_setting("application/config/name", "")) == "Asharaya", "project name is Asharaya")

	var icon_path := str(ProjectSettings.get_setting("application/config/icon", ""))
	check(icon_path == "res://assets/icons/asharaya_icon.svg", "project icon is configured")
	check(ResourceLoader.exists(icon_path), "project icon asset exists")

	var features: PackedStringArray = ProjectSettings.get_setting("application/config/features", PackedStringArray())
	check("4.7" in features, "project feature tag is 4.7")
	print("PROJECT CONFIG SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		print("  FAIL: ", label)
