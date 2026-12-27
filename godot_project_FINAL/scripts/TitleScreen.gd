extends CanvasLayer
class_name TitleScreen
# شاشة افتتاحية كاملة بهوية Asharaya وتخطيط متجاوب.

signal login_confirmed

const VFX_PATH := "res://assets/vfx/particles/"
const SOUND_PATH := "res://assets/sounds/"
const CREST_PATH := "res://assets/ui/asharaya_crest.webp"

var _login_label: Button
var _pulse_time := 0.0
var _particles: Array = []


func _ready() -> void:
	layer = 100
	_build_background()
	_build_particles()
	_build_center_login()
	_play_theme_music()
	set_process(true)


func _process(delta: float) -> void:
	_pulse_time += delta
	if _login_label:
		var pulse := 1.0 + sin(_pulse_time * 1.8) * 0.025
		_login_label.scale = Vector2(pulse, pulse)
	for particle in _particles:
		if is_instance_valid(particle):
			particle.rotation += delta * 0.12


func _build_background() -> void:
	var background := ColorRect.new()
	background.color = Color(0.035, 0.035, 0.055, 1.0)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var image_path := "res://assets/ui/title_bg.png"
	if ResourceLoader.exists(image_path):
		var image := TextureRect.new()
		image.texture = load(image_path)
		image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		image.set_anchors_preset(Control.PRESET_FULL_RECT)
		image.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(image)

	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.0, 0.42)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(overlay)


func _build_particles() -> void:
	var screen_size := get_viewport().get_visible_rect().size
	var center := screen_size * 0.5
	var radius := minf(screen_size.x, screen_size.y) * 0.30
	var particle_files: Array[String] = ["magic_01.png", "magic_03.png", "flame_02.png", "flare_01.png", "light_02.png"]
	for index in particle_files.size():
		var path := VFX_PATH + particle_files[index]
		if not ResourceLoader.exists(path):
			continue
		var texture := TextureRect.new()
		texture.texture = load(path)
		texture.custom_minimum_size = Vector2(76, 76)
		texture.size = Vector2(76, 76)
		var angle := (TAU / particle_files.size()) * index
		texture.position = center + Vector2(cos(angle), sin(angle)) * radius - Vector2(38, 38)
		texture.modulate = Color(1.0, 0.72, 0.45, 0.42)
		texture.pivot_offset = Vector2(38, 38)
		texture.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(texture)
		_particles.append(texture)


func _build_center_login() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var content := VBoxContainer.new()
	content.alignment = BoxContainer.ALIGNMENT_CENTER
	content.add_theme_constant_override("separation", 14)
	center.add_child(content)

	if ResourceLoader.exists(CREST_PATH):
		var crest := TextureRect.new()
		crest.texture = load(CREST_PATH)
		crest.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		crest.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var crest_size := minf(minf(viewport_size.x * 0.44, viewport_size.y * 0.32), 190.0)
		crest.custom_minimum_size = Vector2(crest_size, crest_size)
		content.add_child(crest)

	var game_title := Label.new()
	game_title.text = "ASHARAYA"
	game_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	game_title.add_theme_font_size_override("font_size", 46)
	game_title.modulate = Color(0.92, 0.72, 0.46)
	content.add_child(game_title)

	var subtitle := Label.new()
	subtitle.text = "اصنع أسطورتك في عالم الظلال"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 20)
	content.add_child(subtitle)

	_login_label = Button.new()
	_login_label.text = "ابدأ المغامرة"
	_login_label.custom_minimum_size = Vector2(minf(340.0, viewport_size.x * 0.84), 64)
	_login_label.add_theme_font_size_override("font_size", 23)
	_login_label.pressed.connect(_on_login_pressed)
	_login_label.mouse_entered.connect(_on_login_hover)
	content.add_child(_login_label)


func _play_theme_music() -> void:
	var directory := DirAccess.open(SOUND_PATH)
	if directory == null:
		return
	directory.list_dir_begin()
	var file_name := directory.get_next()
	var track_path := ""
	while file_name != "":
		var lower := file_name.to_lower()
		if (lower.contains("theme") or lower.contains("menu") or lower.contains("title")) and (lower.ends_with(".ogg") or lower.ends_with(".wav")):
			track_path = SOUND_PATH + file_name
			break
		file_name = directory.get_next()
	directory.list_dir_end()
	if track_path != "" and ResourceLoader.exists(track_path):
		var audio := AudioStreamPlayer.new()
		audio.stream = load(track_path)
		audio.volume_db = -8.0
		add_child(audio)
		audio.play()


func _on_login_hover() -> void:
	var sound_path := SOUND_PATH + "ui/select_001.ogg"
	if ResourceLoader.exists(sound_path):
		var audio := AudioStreamPlayer.new()
		audio.stream = load(sound_path)
		audio.volume_db = -12.0
		add_child(audio)
		audio.play()
		audio.finished.connect(audio.queue_free)


func _on_login_pressed() -> void:
	login_confirmed.emit()
	queue_free()
