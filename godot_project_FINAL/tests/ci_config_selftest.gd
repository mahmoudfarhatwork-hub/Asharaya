extends SceneTree
# tests/ci_config_selftest.gd — فحص إعدادات الـ CI والتصدير.

var passed: int = 0
var failed: int = 0
const IMAGE := "barichello/godot-ci:4.7.2"

func _initialize() -> void:
	call_deferred("_run_tests")


func _run_tests() -> void:
	await process_frame
	var wf_path := ProjectSettings.globalize_path("res://").path_join("../.github/workflows/build.yml").simplify_path()
	var wf := FileAccess.get_file_as_string(wf_path)
	check(wf != "", "workflow file is readable")
	var images := 0
	for line in wf.split("\n"):
		var t := line.strip_edges()
		if t.begins_with("image:"):
			images += 1
			check(t == "image: " + IMAGE, "docker image tag is %s (got: %s)" % [IMAGE, t])
	check(images == 3, "all 3 jobs use the same image (found %d)" % images)
\tcheck(wf.find("export_templates/4.7.2.stable") != -1, "export templates path matches Godot 4.7.2")
\tcheck(wf.find("libfontconfig1") != -1, "CI installs the fontconfig runtime dependency")
	check(wf.find("pull_request:") != -1, "pull requests targeting main run CI")
	check(wf.find("actions/checkout@v7.0.1") != -1, "workflow uses the verified checkout v7.0.1 release")
	check(wf.find("actions/upload-artifact@v7.0.2") != -1, "workflow uses the verified upload-artifact v7.0.2 release")
	check(wf.find("export/android/java_sdk_path") != -1, "Android job sets the Java SDK path")
	check(wf.find("export/android/android_sdk_path") != -1, "Android job sets the Android SDK path")
	check(wf.find("main_scene_selftest.gd") != -1, "workflow runs the main-scene smoke test")
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	check(presets.find("gradle_build/use_gradle_build=false") != -1, "Android export does not need the gradle build template")
	check(presets.find("use_gradle_build=true") == -1, "no preset requires the gradle build template")
	check(presets.find('name="Android (Low-End)"') != -1 and wf.find('"Android (Low-End)"') != -1, "workflow exports the preset that exists")
	check(presets.find("architectures/arm64-v8a=true") != -1, "arm64-v8a is enabled (needed for modern phones)")
	print("CI CONFIG SELFTEST: %d passed, %d failed" % [passed, failed])
	quit(1 if failed > 0 else 0)

func check(cond: bool, label: String) -> void:
	if cond:
		passed += 1
	else:
		failed += 1
		push_error("CI CONFIG SELFTEST FAIL: " + label)
