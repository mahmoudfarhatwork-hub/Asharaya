extends CanvasLayer
# إنشاء الشخصية بواجهة متجاوبة، واضحة وقابلة للتمرير على الشاشات القصيرة.

signal character_created(race_id: String, gender: String, profession: String, appearance_seed: int)

var _panel: Control
var _selected_race := "human"
var _selected_gender := "male"
var _selected_profession := "warrior"

const PROFESSIONS := [
	{"id": "warrior", "name_ar": "محارب"},
	{"id": "mage", "name_ar": "ساحر"},
	{"id": "sorcerer", "name_ar": "مشعوذ"},
	{"id": "priest", "name_ar": "كاهن"},
	{"id": "healer", "name_ar": "معالج"},
	{"id": "blacksmith", "name_ar": "حداد"},
	{"id": "trader", "name_ar": "تاجر"},
	{"id": "farmer", "name_ar": "مزارع"},
	{"id": "beast_tamer", "name_ar": "مروض وحوش"},
]


func show_creation_screen() -> void:
	layer = 90
	MobileControls.set_gameplay_active(false)
	_build_ui()


func _build_ui() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_width := minf(viewport_size.x * 0.88, 700.0)
	var panel_height := minf(viewport_size.y * 0.86, 760.0)

	var background := ColorRect.new()
	background.color = Color(0.012, 0.014, 0.025, 0.88)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	_panel = PanelContainer.new()
	_panel.custom_minimum_size = Vector2(panel_width, panel_height)
	center.add_child(_panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_panel.add_child(scroll)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	scroll.add_child(margin)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 12)
	margin.add_child(content)

	var title := Label.new()
	title.text = "اصنع شخصيتك في ASHARAYA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "اختر هويتك ودورك قبل دخول العالم."
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	content.add_child(subtitle)
	content.add_child(HSeparator.new())

	_add_section_label(content, "العرق")
	var race_option := OptionButton.new()
	for race_id in RaceData.RACE_ORDER:
		race_option.add_item(RaceData.get_race(race_id)["name_ar"])
		if race_id == _selected_race:
			race_option.select(race_option.item_count - 1)
	race_option.custom_minimum_size = Vector2(0, 54)
	race_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	race_option.add_theme_font_size_override("font_size", 19)
	race_option.item_selected.connect(func(index: int): _selected_race = RaceData.RACE_ORDER[index])
	content.add_child(race_option)

	_add_section_label(content, "الجنس")
	var gender_option := OptionButton.new()
	gender_option.add_item("ذكر")
	gender_option.add_item("أنثى")
	gender_option.select(0)
	gender_option.custom_minimum_size = Vector2(0, 54)
	gender_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	gender_option.add_theme_font_size_override("font_size", 19)
	gender_option.item_selected.connect(func(index: int): _selected_gender = "male" if index == 0 else "female")
	content.add_child(gender_option)

	_add_section_label(content, "المهنة")
	var profession_option := OptionButton.new()
	for profession in PROFESSIONS:
		profession_option.add_item(profession["name_ar"])
	profession_option.select(0)
	profession_option.custom_minimum_size = Vector2(0, 54)
	profession_option.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	profession_option.add_theme_font_size_override("font_size", 19)
	profession_option.item_selected.connect(func(index: int): _selected_profession = PROFESSIONS[index]["id"])
	content.add_child(profession_option)

	var confirm_button := Button.new()
	confirm_button.text = "ابدأ المغامرة"
	confirm_button.custom_minimum_size = Vector2(0, 62)
	confirm_button.add_theme_font_size_override("font_size", 22)
	confirm_button.pressed.connect(_on_confirm)
	content.add_child(confirm_button)


func _add_section_label(parent: VBoxContainer, text: String) -> void:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", 19)
	parent.add_child(label)


func _on_confirm() -> void:
	var user_id: String = NetworkManager.session.user_id if NetworkManager.session else str(randi())
	var appearance_seed: int = CharacterAssembly.seed_from_user_id(user_id + str(Time.get_unix_time_from_system()))
	var data := {
		"race": _selected_race,
		"gender": _selected_gender,
		"profession": _selected_profession,
		"appearance_seed": appearance_seed,
	}
	NetworkManager.save_player_data("player_progress", "character", data)
	character_created.emit(_selected_race, _selected_gender, _selected_profession, appearance_seed)
	queue_free()
