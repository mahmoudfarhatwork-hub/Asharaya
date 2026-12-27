extends CanvasLayer
class_name ConnectionMenu
# شاشة اختيار نمط اللعب بعرض الشاشة، مع تمرير رأسي للشاشات القصيرة.

signal mode_selected

var _ip_field: LineEdit
var _port_field: LineEdit
var _status_label: Label
var _lan_name_field: LineEdit
var _lan_ip_field: LineEdit
var _lan_status_label: Label
var _lan_hosts_box: VBoxContainer


func _ready() -> void:
	layer = 100
	_build_ui()
	NetworkManager.lan_hosts_updated.connect(_on_lan_hosts_updated)
	NetworkManager.start_lan_discovery()


func _exit_tree() -> void:
	NetworkManager.stop_lan_discovery()


func _build_ui() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var panel_width := minf(viewport_size.x * 0.92, 820.0)
	var panel_height := minf(viewport_size.y * 0.90, 860.0)

	var background := ColorRect.new()
	background.color = Color(0.025, 0.03, 0.055, 1.0)
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(center)

	var panel := PanelContainer.new()
	panel.custom_minimum_size = Vector2(panel_width, panel_height)
	center.add_child(panel)

	var scroll := ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	panel.add_child(scroll)

	var margin := MarginContainer.new()
	margin.add_theme_constant_override("margin_left", 24)
	margin.add_theme_constant_override("margin_right", 24)
	margin.add_theme_constant_override("margin_top", 22)
	margin.add_theme_constant_override("margin_bottom", 22)
	scroll.add_child(margin)

	var content := VBoxContainer.new()
	content.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_theme_constant_override("separation", 14)
	margin.add_child(content)

	var title := Label.new()
	title.text = "ASHARAYA"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 38)
	content.add_child(title)

	var subtitle := Label.new()
	subtitle.text = "اختر طريقة دخول عالم أشرايا"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.add_theme_font_size_override("font_size", 24)
	content.add_child(subtitle)
	content.add_child(HSeparator.new())

	var offline_btn := Button.new()
	offline_btn.text = "اللعب الفردي — Offline"
	offline_btn.custom_minimum_size = Vector2(0, 64)
	offline_btn.add_theme_font_size_override("font_size", 22)
	offline_btn.pressed.connect(_on_offline_pressed)
	content.add_child(offline_btn)

	var offline_note := Label.new()
	offline_note.text = "العب وحدك واحفظ تقدمك على هذا الجهاز."
	offline_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	offline_note.modulate = Color(0.78, 0.78, 0.82)
	content.add_child(offline_note)

	content.add_child(HSeparator.new())

	var lan_title := Label.new()
	lan_title.text = "اللعب مع الأصدقاء — شبكة LAN"
	lan_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lan_title.add_theme_font_size_override("font_size", 23)
	content.add_child(lan_title)

	_lan_name_field = LineEdit.new()
	_lan_name_field.placeholder_text = "اسمك داخل اللعبة"
	_lan_name_field.custom_minimum_size = Vector2(0, 52)
	_lan_name_field.add_theme_font_size_override("font_size", 18)
	content.add_child(_lan_name_field)

	var host_btn := Button.new()
	host_btn.text = "استضافة لعبة على الشبكة"
	host_btn.custom_minimum_size = Vector2(0, 58)
	host_btn.add_theme_font_size_override("font_size", 20)
	host_btn.pressed.connect(_on_lan_host_pressed)
	content.add_child(host_btn)

	var host_note := Label.new()
	host_note.text = "تأكد أن جميع اللاعبين متصلون بنفس شبكة Wi-Fi."
	host_note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	host_note.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	host_note.modulate = Color(0.72, 0.72, 0.76)
	content.add_child(host_note)

	var join_title := Label.new()
	join_title.text = "ألعاب LAN المتاحة"
	join_title.add_theme_font_size_override("font_size", 18)
	content.add_child(join_title)

	_lan_hosts_box = VBoxContainer.new()
	_lan_hosts_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	content.add_child(_lan_hosts_box)
	_render_lan_hosts([])

	var manual_row := HBoxContainer.new()
	manual_row.add_theme_constant_override("separation", 8)
	content.add_child(manual_row)

	_lan_ip_field = LineEdit.new()
	_lan_ip_field.placeholder_text = "عنوان IP للمضيف"
	_lan_ip_field.custom_minimum_size = Vector2(0, 50)
	_lan_ip_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	manual_row.add_child(_lan_ip_field)

	var join_btn := Button.new()
	join_btn.text = "انضم"
	join_btn.custom_minimum_size = Vector2(100, 50)
	join_btn.pressed.connect(_on_lan_join_pressed)
	manual_row.add_child(join_btn)

	_lan_status_label = Label.new()
	_lan_status_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_lan_status_label.modulate = Color(1.0, 0.62, 0.42)
	content.add_child(_lan_status_label)

	if GameConfig.ONLINE_ENABLED:
		content.add_child(HSeparator.new())
		var online_title := Label.new()
		online_title.text = "اتصال بخادم إنترنت"
		content.add_child(online_title)

		var ip_row := HBoxContainer.new()
		content.add_child(ip_row)
		_ip_field = LineEdit.new()
		_ip_field.placeholder_text = "IP الخادم"
		_ip_field.text = GameConfig.server_host if GameConfig.server_host != "127.0.0.1" else ""
		_ip_field.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		ip_row.add_child(_ip_field)
		_port_field = LineEdit.new()
		_port_field.placeholder_text = "Port"
		_port_field.text = str(GameConfig.server_port)
		_port_field.custom_minimum_size = Vector2(100, 50)
		ip_row.add_child(_port_field)

		var online_btn := Button.new()
		online_btn.text = "الاتصال بالخادم"
		online_btn.custom_minimum_size = Vector2(0, 54)
		online_btn.pressed.connect(_on_online_pressed)
		content.add_child(online_btn)
		_status_label = Label.new()
		content.add_child(_status_label)


func _on_offline_pressed() -> void:
	GameConfig.set_offline_mode(true)
	NetworkManager.stop_lan_discovery()
	mode_selected.emit()
	queue_free()


func _on_online_pressed() -> void:
	var host := _ip_field.text.strip_edges()
	var port_text := _port_field.text.strip_edges()
	if host.is_empty():
		_status_label.text = "اكتب عنوان الخادم أولاً."
		return
	var port := int(port_text) if port_text.is_valid_int() else 7350
	GameConfig.set_server(host, port, false, "defaultkey")
	NetworkManager.stop_lan_discovery()
	mode_selected.emit()
	queue_free()


func _on_lan_host_pressed() -> void:
	var username := _lan_name_field.text.strip_edges()
	NetworkManager.stop_lan_discovery()
	NetworkManager.start_lan_host(username)
	mode_selected.emit()
	queue_free()


func _on_lan_join_pressed() -> void:
	var ip := _lan_ip_field.text.strip_edges()
	if ip.is_empty():
		_lan_status_label.text = "اختر لعبة من القائمة أو اكتب عنوان IP للمضيف."
		return
	_join_lan(ip)


func _join_lan(ip: String) -> void:
	var username := _lan_name_field.text.strip_edges()
	_lan_status_label.text = "جارٍ الاتصال بـ %s..." % ip
	await NetworkManager.start_lan_join(ip, username)
	if NetworkManager.is_lan:
		mode_selected.emit()
		queue_free()
	else:
		_lan_status_label.text = "تعذر الاتصال. تأكدوا أنكم على نفس الشبكة."


func _on_lan_hosts_updated(hosts: Array) -> void:
	_render_lan_hosts(hosts)


func _render_lan_hosts(hosts: Array) -> void:
	for child in _lan_hosts_box.get_children():
		child.queue_free()

	if hosts.is_empty():
		var empty_label := Label.new()
		empty_label.text = "جارٍ البحث عن ألعاب على الشبكة..."
		empty_label.add_theme_font_size_override("font_size", 14)
		empty_label.modulate = Color(0.72, 0.72, 0.76)
		_lan_hosts_box.add_child(empty_label)
		return

	for host in hosts:
		var row_button := Button.new()
		row_button.text = "%s  —  %s" % [host.get("name", "مضيف"), host.get("ip", "")]
		row_button.custom_minimum_size = Vector2(0, 48)
		row_button.pressed.connect(_join_lan.bind(host.get("ip", "")))
		_lan_hosts_box.add_child(row_button)
