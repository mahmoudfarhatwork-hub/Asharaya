extends Node3D
class_name GameManager
# نقطة تجميع اللعبة وإدارة الدخول وتحميل الشخصية.

@onready var player: Node = $Player

const STARTING_GEAR := {
	"warrior": [{"id": "rusty_sword", "name": "سيف صدئ", "type": "weapon"}, {"id": "cloth_armor", "name": "درع قماش", "type": "armor"}],
	"mage": [{"id": "wooden_staff", "name": "عصا خشبية", "type": "weapon"}, {"id": "apprentice_robe", "name": "رداء متدرب", "type": "armor"}],
	"sorcerer": [{"id": "cracked_wand", "name": "عصا سحرية متصدعة", "type": "weapon"}, {"id": "tattered_cloak", "name": "عباءة ممزقة", "type": "armor"}],
	"priest": [{"id": "wooden_mace", "name": "صولجان خشبي", "type": "weapon"}, {"id": "novice_vestment", "name": "ثوب كهنوتي", "type": "armor"}],
	"healer": [{"id": "healing_wand", "name": "عصا شفاء بسيطة", "type": "weapon"}, {"id": "healer_robe", "name": "رداء معالج", "type": "armor"}],
	"blacksmith": [{"id": "old_hammer", "name": "مطرقة قديمة", "type": "weapon"}, {"id": "leather_apron", "name": "مريلة جلدية", "type": "armor"}],
	"trader": [{"id": "small_dagger", "name": "خنجر صغير", "type": "weapon"}, {"id": "merchant_coat", "name": "معطف تاجر", "type": "armor"}],
	"farmer": [{"id": "wooden_hoe", "name": "فأس خشبي", "type": "weapon"}, {"id": "farmer_clothes", "name": "ملابس مزارع", "type": "armor"}],
	"beast_tamer": [{"id": "taming_whip", "name": "سوط ترويض", "type": "weapon"}, {"id": "tamer_vest", "name": "صدرية مروض", "type": "armor"}],
}


func _ready() -> void:
	player.add_to_group("players")
	NetworkManager.login_failed.connect(_on_login_failed)
	NetworkManager.connected_to_server.connect(_on_connected)

	var title := TitleScreen.new()
	get_tree().root.add_child.call_deferred(title)
	await title.login_confirmed

	var menu := ConnectionMenu.new()
	get_tree().root.add_child(menu)
	await menu.mode_selected

	await NetworkManager.login_and_join_world()


func _on_connected() -> void:
	print("🎮 اللعبة جاهزة، اللاعب متصل بالسيرفر")
	var character_data: Dictionary = await NetworkManager.load_player_data("player_progress", "character", {})

	if character_data.is_empty():
		CharacterCreationUI.show_creation_screen()
		var result: Array = await CharacterCreationUI.character_created
		_apply_character(result[0], result[1], result[2], result[3])
	else:
		_apply_character(
			character_data.get("race", "human"),
			character_data.get("gender", "male"),
			character_data.get("profession", "warrior"),
			character_data.get("appearance_seed", 0)
		)

	var stats: PlayerStats = player.get_node_or_null("PlayerStats")
	if stats:
		HUD.bind_to_stats(stats)

	var save_timer := Timer.new()
	save_timer.wait_time = 30.0
	save_timer.autostart = true
	save_timer.timeout.connect(_periodic_save)
	add_child(save_timer)

	# لا تظهر أزرار اللعب فوق شاشات البداية أو اختيار الشخصية.
	MobileControls.set_gameplay_active(true)


func _apply_character(race_id: String, gender: String, profession_id: String, appearance_seed: int) -> void:
	var stats: PlayerStats = player.get_node_or_null("PlayerStats")
	if stats:
		stats.apply_character_data(race_id, profession_id)
	CharacterAssembly.assemble(player, race_id, gender, profession_id, appearance_seed)

	var brain := get_node_or_null("/root/Dialogue")
	if brain and brain.has_method("set_player_info"):
		brain.set_player_info("", gender, race_id)
	_give_starting_gear_if_new(profession_id)


func _give_starting_gear_if_new(profession_id: String) -> void:
	var inventory: Inventory = player.get_node_or_null("Inventory")
	if inventory == null:
		return
	if not inventory.is_node_ready():
		await inventory.ready
	var gear: Array = STARTING_GEAR.get(profession_id, STARTING_GEAR["warrior"])
	for item in gear:
		if not inventory.has_item(item["id"]):
			inventory.add_item(item["id"], item["name"], item["type"], 1)


func _periodic_save() -> void:
	var stats: PlayerStats = player.get_node_or_null("PlayerStats")
	var inventory: Inventory = player.get_node_or_null("Inventory")
	var quests: QuestSystem = player.get_node_or_null("QuestSystem")
	if stats:
		stats.save_data()
	if inventory:
		inventory.save_inventory()
	if quests:
		quests.save_quests()


func _on_login_failed(reason: String) -> void:
	push_error("❌ فشل الاتصال بالسيرفر: %s — تأكد من إعداد الاتصال" % reason)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		_periodic_save()
