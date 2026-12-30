extends CharacterBody3D
class_name PelagicPlayer

signal oxygen_changed(current: float, maximum: float)
signal resource_collected(resource_type: String)
signal inventory_requested
signal craft_requested(recipe: String)

@export var swim_acceleration := 8.0
@export var max_swim_speed := 5.2
@export var water_drag := 2.0
@export var vertical_speed := 2.8
@export var oxygen_max := 45.0
@export var oxygen_drain := 1.0
@export var oxygen_refill := 12.0
@export var surface_y := 0.0
@export var floor_y := -18.0

var oxygen := 45.0
var vertical_input := 0.0
var dead := false
var mouse_sensitivity := 0.0022
var pitch := 0.0
var swim_time := 0.0

@onready var camera: Camera3D = $Camera3D
@onready var ray: RayCast3D = $Camera3D/InteractionRay

func _ready() -> void:
	oxygen = oxygen_max
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	ray.target_position = Vector3(0, 0, -3.2)
	ray.collide_with_areas = true
	ray.collide_with_bodies = true

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		pitch = clampf(pitch - event.relative.y * mouse_sensitivity, -1.35, 1.35)
		camera.rotation.x = pitch
	elif event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_ESCAPE:
				Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
			KEY_E:
				_try_collect()
			KEY_TAB:
				inventory_requested.emit()
			KEY_1:
				craft_requested.emit("tank")
			KEY_2:
				craft_requested.emit("beacon")
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _physics_process(delta: float) -> void:
	if dead:
		return

	var input_2d := Vector2(
		float(Input.is_key_pressed(KEY_D)) - float(Input.is_key_pressed(KEY_A)),
		float(Input.is_key_pressed(KEY_W)) - float(Input.is_key_pressed(KEY_S))
	).normalized()
	var forward := -global_transform.basis.z
	var right := global_transform.basis.x
	var wish_dir := (right * input_2d.x + forward * input_2d.y).normalized()

	vertical_input = float(Input.is_key_pressed(KEY_SPACE)) - float(Input.is_key_pressed(KEY_SHIFT))
	var target_velocity := wish_dir * max_swim_speed
	velocity.x = move_toward(velocity.x, target_velocity.x, swim_acceleration * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, swim_acceleration * delta)
	if wish_dir.length_squared() < 0.01:
		velocity.x = move_toward(velocity.x, 0.0, water_drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, water_drag * delta)

	velocity.y = move_toward(velocity.y, vertical_input * vertical_speed, swim_acceleration * delta)
	if vertical_input == 0.0:
		velocity.y = move_toward(velocity.y, 0.0, water_drag * 0.45 * delta)
	velocity.y += 0.12 * delta

	move_and_slide()
	global_position.y = clampf(global_position.y, floor_y + 1.0, surface_y + 1.5)
	if global_position.y >= surface_y - 0.35:
		oxygen = minf(oxygen_max, oxygen + oxygen_refill * delta)
	else:
		oxygen = maxf(0.0, oxygen - oxygen_drain * delta)
	oxygen_changed.emit(oxygen, oxygen_max)
	if oxygen <= 0.0:
		dead = true
		velocity = Vector3.ZERO

	swim_time += delta
	var moving := wish_dir.length() > 0.1 or absf(vertical_input) > 0.1
	camera.position.y = 1.35 + (sin(swim_time * 3.2) * 0.025 if moving else 0.0)
	camera.rotation.z = lerpf(camera.rotation.z, -input_2d.x * 0.035, delta * 3.0)

func _try_collect() -> void:
	ray.force_raycast_update()
	if not ray.is_colliding():
		return
	var target := ray.get_collider()
	if target is Area3D and target.has_meta("resource_type"):
		resource_collected.emit(str(target.get_meta("resource_type")))
		target.queue_free()
	elif target is Node3D and target.has_meta("resource_type"):
		resource_collected.emit(str(target.get_meta("resource_type")))
		target.queue_free()

func increase_oxygen_capacity(amount: float) -> void:
	oxygen_max += amount
	oxygen = minf(oxygen + amount, oxygen_max)
	oxygen_changed.emit(oxygen, oxygen_max)
