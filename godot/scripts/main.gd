extends Node3D

const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const OCEAN_SCRIPT = preload("res://scripts/ocean_world.gd")
const HUD_SCRIPT = preload("res://scripts/hud.gd")

var player: PelagicPlayer
var hud: PelagicHUD

func _ready() -> void:
	var ocean := Node3D.new()
	ocean.set_script(OCEAN_SCRIPT)
	ocean.name = "OceanWorld"
	add_child(ocean)

	player = CharacterBody3D.new()
	player.set_script(PLAYER_SCRIPT)
	player.name = "Diver"
	var capsule := CollisionShape3D.new()
	var capsule_shape := CapsuleShape3D.new()
	capsule_shape.radius = 0.38
	capsule_shape.height = 1.8
	capsule.shape = capsule_shape
	capsule.position.y = 0.9
	player.add_child(capsule)

	var camera := Camera3D.new()
	camera.name = "Camera3D"
	camera.position.y = 1.35
	camera.current = true
	player.add_child(camera)
	var ray := RayCast3D.new()
	ray.name = "InteractionRay"
	ray.position = Vector3(0, -0.05, 0)
	ray.target_position = Vector3(0, 0, -3.2)
	ray.collide_with_areas = true
	ray.collide_with_bodies = true
	camera.add_child(ray)
	add_child(player)
	player.global_position = Vector3(0, -1.0, 8)

	hud = CanvasLayer.new()
	hud.set_script(HUD_SCRIPT)
	hud.name = "HUD"
	add_child(hud)

	player.oxygen_changed.connect(_on_oxygen_changed)
	player.resource_collected.connect(_on_resource_collected)
	player.inventory_requested.connect(hud.toggle_inventory)
	player.craft_requested.connect(_on_craft_requested)

func _process(_delta: float) -> void:
	if is_instance_valid(player) and is_instance_valid(hud):
		hud.update_status(player.oxygen, player.oxygen_max, maxf(0.0, -player.global_position.y))

func _on_oxygen_changed(_current: float, _maximum: float) -> void:
	if player.oxygen <= 0.0:
		hud.message_label.text = "OXYGEN DEPLETED — prototype run ended. Restart the scene to retry."

func _on_resource_collected(kind: String) -> void:
	hud.add_resource(kind)

func _on_craft_requested(recipe: String) -> void:
	hud.craft(recipe, player)
