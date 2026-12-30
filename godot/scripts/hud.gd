extends CanvasLayer
class_name PelagicHUD

var oxygen_label: Label
var depth_label: Label
var resource_label: Label
var message_label: Label
var inventory_panel: PanelContainer
var inventory_text: Label
var inventory := {"crystal": 0, "fiber": 0}
var tank_crafted := false
var beacon_crafted := false

func _ready() -> void:
	_build_ui()
	_update_inventory()

func _build_ui() -> void:
	var top := HBoxContainer.new()
	top.position = Vector2(22, 18)
	top.add_theme_constant_override("separation", 18)
	add_child(top)

	var title := Label.new()
	title.text = "PELAGIC  /  FIELD PROTOTYPE"
	title.add_theme_font_size_override("font_size", 18)
	top.add_child(title)

	oxygen_label = Label.new()
	oxygen_label.text = "O₂ 45 s"
	top.add_child(oxygen_label)
	depth_label = Label.new()
	depth_label.text = "DEPTH 0 m"
	top.add_child(depth_label)
	resource_label = Label.new()
	resource_label.text = "◆ 0   ❋ 0"
	top.add_child(resource_label)

	message_label = Label.new()
	message_label.position = Vector2(24, 62)
	message_label.text = "WASD — swim  |  SPACE — rise  |  SHIFT — dive  |  E — collect  |  TAB — inventory"
	add_child(message_label)

	inventory_panel = PanelContainer.new()
	inventory_panel.position = Vector2(24, 110)
	inventory_panel.custom_minimum_size = Vector2(350, 190)
	inventory_panel.visible = false
	add_child(inventory_panel)
	inventory_text = Label.new()
	inventory_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	inventory_panel.add_child(inventory_text)

func update_status(oxygen: float, maximum: float, depth: float) -> void:
	oxygen_label.text = "O₂ %d / %d s" % [roundi(oxygen), roundi(maximum)]
	depth_label.text = "DEPTH %d m" % roundi(depth)

func add_resource(kind: String) -> void:
	if inventory.has(kind):
		inventory[kind] += 1
	_update_inventory()
	message_label.text = "Collected: " + kind

func toggle_inventory() -> void:
	inventory_panel.visible = not inventory_panel.visible

func craft(recipe: String, player: PelagicPlayer) -> void:
	if recipe == "tank":
		if tank_crafted:
			message_label.text = "Tank upgrade already crafted this expedition."
		elif inventory.crystal >= 3 and inventory.fiber >= 2:
			inventory.crystal -= 3
			inventory.fiber -= 2
			tank_crafted = true
			player.increase_oxygen_capacity(15.0)
			message_label.text = "Reinforced oxygen tank crafted: +15 seconds."
		else:
			message_label.text = "Need 3 crystals and 2 biofiber."
	elif recipe == "beacon":
		if beacon_crafted:
			message_label.text = "Beacon already crafted this expedition."
		elif inventory.crystal >= 2 and inventory.fiber >= 3:
			inventory.crystal -= 2
			inventory.fiber -= 3
			beacon_crafted = true
			message_label.text = "Beacon crafted."
		else:
			message_label.text = "Need 2 crystals and 3 biofiber."
	_update_inventory()

func _update_inventory() -> void:
	if resource_label:
		resource_label.text = "◆ %d   ❋ %d" % [inventory.crystal, inventory.fiber]
	if inventory_text:
		inventory_text.text = "EXPEDITION INVENTORY\n\nCrystals: %d\nBiofiber: %d\n\nCRAFTING\n1 — Reinforced tank (+15 s): 3 crystals + 2 biofiber\n2 — Personal beacon: 2 crystals + 3 biofiber\n\nPress TAB to close." % [inventory.crystal, inventory.fiber]
