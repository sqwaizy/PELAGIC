extends Node3D
class_name PelagicOcean

const RESOURCE_CRYSTAL := "crystal"
const RESOURCE_FIBER := "fiber"

var rng := RandomNumberGenerator.new()
var resource_count := 0

func _ready() -> void:
	rng.seed = 17031
	_build_seabed()
	_build_rocks_and_vegetation()
	_build_resources()
	_build_lighting()

func _material(color: Color, roughness := 0.9, emission := Color.BLACK) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	if emission != Color.BLACK:
		material.emission_enabled = true
		material.emission = emission
	return material

func _build_seabed() -> void:
	var body := StaticBody3D.new()
	body.name = "Seabed"
	add_child(body)
	var mesh_instance := MeshInstance3D.new()
	var plane := PlaneMesh.new()
	plane.size = Vector2(150, 150)
	mesh_instance.mesh = plane
	mesh_instance.position.y = -18.0
	mesh_instance.material_override = _material(Color(0.12, 0.19, 0.17))
	body.add_child(mesh_instance)
	var shape_node := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(150, 1, 150)
	shape_node.shape = shape
	shape_node.position.y = -18.5
	body.add_child(shape_node)

func _build_rocks_and_vegetation() -> void:
	var rock_material := _material(Color(0.24, 0.32, 0.30))
	var kelp_material := _material(Color(0.06, 0.32, 0.24))
	for i in range(90):
		var x := rng.randf_range(-48.0, 48.0)
		var z := rng.randf_range(-48.0, 48.0)
		if Vector2(x, z).length() < 7.0:
			continue
		var size := rng.randf_range(0.45, 2.0)
		var rock_body := StaticBody3D.new()
		rock_body.position = Vector3(x, -17.5 + size * 0.35, z)
		add_child(rock_body)
		var rock_mesh := MeshInstance3D.new()
		var rock_shape_mesh := SphereMesh.new()
		rock_shape_mesh.radius = size
		rock_shape_mesh.height = size * 1.35
		rock_mesh.mesh = rock_shape_mesh
		rock_mesh.scale = Vector3(1.0, 0.65, rng.randf_range(0.8, 1.2))
		rock_mesh.material_override = rock_material
		rock_body.add_child(rock_mesh)
		var collider := CollisionShape3D.new()
		var sphere := SphereShape3D.new()
		sphere.radius = size * 0.9
		collider.shape = sphere
		collider.scale = Vector3(1.0, 0.65, 1.0)
		rock_body.add_child(collider)

		if i % 2 == 0:
			var kelp := MeshInstance3D.new()
			var blade := CylinderMesh.new()
			blade.top_radius = 0.035
			blade.bottom_radius = 0.13
			blade.height = rng.randf_range(1.0, 3.0)
			kelp.mesh = blade
			kelp.position = Vector3(x + rng.randf_range(-1, 1), -17.5 + blade.height * 0.5, z + rng.randf_range(-1, 1))
			kelp.material_override = kelp_material
			add_child(kelp)

func _build_resources() -> void:
	for i in range(12):
		_spawn_resource(RESOURCE_CRYSTAL, Color(0.12, 0.75, 0.85), Color(0.04, 0.35, 0.48))
	for i in range(18):
		_spawn_resource(RESOURCE_FIBER, Color(0.12, 0.52, 0.35), Color(0.02, 0.16, 0.10))

func _spawn_resource(kind: String, color: Color, emission: Color) -> void:
	var x := rng.randf_range(-38.0, 38.0)
	var z := rng.randf_range(-38.0, 38.0)
	var root := Area3D.new()
	root.name = kind.capitalize() + "Resource"
	root.position = Vector3(x, -17.2, z)
	root.set_meta("resource_type", kind)
	root.add_to_group("collectible")
	var collision := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = 0.85
	collision.shape = sphere
	root.add_child(collision)
	var visual := MeshInstance3D.new()
	if kind == RESOURCE_CRYSTAL:
		var crystal := PrismMesh.new()
		crystal.size = Vector3(0.48, 1.15, 0.48)
		visual.mesh = crystal
	else:
		var plant := CylinderMesh.new()
		plant.top_radius = 0.05
		plant.bottom_radius = 0.2
		plant.height = 1.35
		visual.mesh = plant
	visual.material_override = _material(color, 0.35, emission)
	visual.position.y = 0.5
	root.add_child(visual)
	add_child(root)
	resource_count += 1

func _build_lighting() -> void:
	var world_environment := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.015, 0.10, 0.14)
	sky_material.sky_horizon_color = Color(0.08, 0.32, 0.34)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.20, 0.43, 0.46)
	environment.ambient_light_energy = 0.75
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.025, 0.13, 0.17)
	environment.fog_density = 0.018
	world_environment.environment = environment
	add_child(world_environment)

	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-35, -25, 0)
	sun.light_color = Color(0.35, 0.72, 0.75)
	sun.light_energy = 0.75
	add_child(sun)
