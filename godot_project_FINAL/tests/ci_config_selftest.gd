extends SceneTree
# فحص إعدادات الـ CI والتصدير.

var passed: int = 0
var failed: int = 0
const IMAGE := "barichello/godot-ci:4.7.2"


func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await process_frame
	var workflow_path := ProjectSettings.globalize_path("res://").path_join("../.github/workflows/build.yml").simplify_path()
	var workflow := FileAccess.get_file_as_string(workflow_path)
	check(workflow != "", "workflow file is readable")

	var image_count := 0
	for line in workflow.split("\n"):
		var trimmed := line.strip_edges()
		if trimmed.begins_with("image:"):
			image_count += 1
			check(trimmed == "image: " + IMAGE, "Docker image tag is %s (got: %s)" % [IMAGE, trimmed])
	check(image_count == 3, "all three jobs use the same image")

	check(workflow.find("export_templates/4.7.2.stable") != -1, "export templates path matches Godot 4.7.2")
	check(workflow.find("libfontconfig1") != -1, "CI installs fontconfig runtime dependency")
	check(workflow.find("pull_request:") != -1, "pull requests targeting main run CI")
	check(workflow.find("actions/checkout@v7.0.1") != -1, "checkout action version is pinned")
	check(workflow.find("actions/upload-artifact@v7.0.2") != -1, "artifact action version is pinned")
	check(workflow.find("export/android/java_sdk_path") != -1, "Android job sets Java SDK path")
	check(workflow.find("export/android/android_sdk_path") != -1, "Android job sets Android SDK path")
	check(workflow.find("main_scene_selftest.gd") != -1, "workflow runs main-scene smoke test")

	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.find("gradle_build/use_gradle_build=false") != -1, "Android export does not require Gradle template build")
	check(presets.find("use_gradle_build=true") == -1, "no preset requires Gradle template build")
	check(presets.find('name="Android (Low-End)"') != -1 and workflow.find('"Android (Low-End)"') != -1, "workflow exports an existing preset")
	check(presets.find("architectures/arm64-v8a=true") != -1, "arm64-v8a is enabled")

	print("CI CONFIG SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)


func check(condition: bool, label: String) -> void:
	if condition:
		passed += 1
	else:
		failed += 1
		push_error("CI CONFIG SELFTEST FAIL: " + label)
