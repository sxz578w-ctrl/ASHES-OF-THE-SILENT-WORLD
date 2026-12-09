extends Node3D
class_name WorldGenerator

## Self-contained procedural world generator for ASHES OF THE SILENT WORLD.
## Region definitions are embedded in this file; no ZoneDatabase script is required.

const CHUNK_SIZE: float = 64.0
const VIEW_RADIUS: int = 2
const GRID_STEPS: int = 18
const WORLD_SEED: int = 8421

const REGIONS: Array[Dictionary] = [
	{"id": "forest", "name": "غابة الرماد", "description": "أشجار ميتة ومخيم مهجور وضباب كثيف.", "base": 8.0, "amplitude": 17.0},
	{"id": "marsh", "name": "مستنقع الصمت", "description": "ماء راكد وجذور وجسر مكسور وهواء سام.", "base": 1.2, "amplitude": 3.5},
	{"id": "village", "name": "قرية بلا أسماء", "description": "بيوت مهجورة وورش ومصابيح مكسورة.", "base": 6.0, "amplitude": 8.0},
	{"id": "coast", "name": "ساحل الضباب", "description": "شاطئ رمادي وقوارب متروكة ومنارة صامتة.", "base": 2.0, "amplitude": 8.0},
	{"id": "isle", "name": "جزيرة الرماد", "description": "معابد قديمة وتماثيل بلا وجوه.", "base": 12.0, "amplitude": 22.0},
	{"id": "ice", "name": "جبال الجليد", "description": "قمم قاسية وعواصف وبرد شديد.", "base": 34.0, "amplitude": 54.0},
	{"id": "tunnel", "name": "الأنفاق السفلية", "description": "ممرات معدنية ومصاعد وأبواب ضخمة.", "base": 8.0, "amplitude": 12.0},
	{"id": "heart", "name": "قلب الصمت", "description": "قاعة من الضوء الأبيض والرماد الأسود.", "base": 14.0, "amplitude": 23.0},
	{"id": "tower", "name": "برج الصمت", "description": "طوابق وذكريات وبوابة النهاية.", "base": 23.0, "amplitude": 28.0}
]

const REGION_EDGES: Array[float] = [336.0, 985.0, 1610.0, 2260.0, 2890.0, 3550.0, 4160.0, 4800.0]

var terrain_noise: FastNoiseLite = FastNoiseLite.new()
var detail_noise: FastNoiseLite = FastNoiseLite.new()
var active_chunks: Dictionary = {}
var _last_center: Vector2i = Vector2i(999999, 999999)
var _materials: Dictionary = {}
var _tree_mesh: Mesh
var _rock_mesh: Mesh
var _tree_trunk_material: StandardMaterial3D
var _tree_leaf_material: StandardMaterial3D
var _rock_material: StandardMaterial3D


func _ready() -> void:
	terrain_noise.seed = WORLD_SEED
	terrain_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	terrain_noise.frequency = 0.0048
	terrain_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	terrain_noise.fractal_octaves = 4
	terrain_noise.fractal_gain = 0.48

	detail_noise.seed = WORLD_SEED + 71
	detail_noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	detail_noise.frequency = 0.028
	detail_noise.fractal_type = FastNoiseLite.FRACTAL_FBM
	detail_noise.fractal_octaves = 3

	_create_shared_assets()


## Call this method with the player's world position to stream nearby chunks.
func update_streaming(world_position: Vector3) -> void:
	var center := Vector2i(
		floori(world_position.x / CHUNK_SIZE),
		floori(world_position.z / CHUNK_SIZE)
	)

	if center == _last_center:
		return

	_last_center = center

	for chunk_z in range(center.y - VIEW_RADIUS, center.y + VIEW_RADIUS + 1):
		for chunk_x in range(center.x - VIEW_RADIUS, center.x + VIEW_RADIUS + 1):
			var chunk_key := Vector2i(chunk_x, chunk_z)
			if not active_chunks.has(chunk_key):
				_create_chunk(chunk_x, chunk_z)

	var stale_keys: Array[Vector2i] = []
	for key in active_chunks.keys():
		var chunk_key: Vector2i = key
		if (
			abs(chunk_key.x - center.x) > VIEW_RADIUS + 1
			or abs(chunk_key.y - center.y) > VIEW_RADIUS + 1
		):
			stale_keys.append(chunk_key)

	for stale_key in stale_keys:
		var stale_node: Node = active_chunks[stale_key]
		if is_instance_valid(stale_node):
			stale_node.queue_free()
		active_chunks.erase(stale_key)


## Returns the terrain height at a world-space X/Z coordinate.
func get_height_at(world_x: float, world_z: float) -> float:
	var region_data := get_region_data(world_x)
	var broad_noise: float = terrain_noise.get_noise_2d(world_x, world_z)
	var detail_value: float = detail_noise.get_noise_2d(world_x, world_z)
	var base_height: float = float(region_data.get("base", 8.0))
	var amplitude: float = float(region_data.get("amplitude", 12.0))
	var height: float = base_height + broad_noise * amplitude + detail_value * 1.8
	var region_id: String = str(region_data.get("id", "forest"))

	match region_id:
		"marsh":
			height = 0.35 + broad_noise * 0.55 + detail_value * 0.18
		"coast":
			height = minf(height, 0.7 + absf(broad_noise) * 1.3)
		"ice":
			height += maxf(0.0, broad_noise + 0.18) * 18.0

	return height


## Returns the complete region dictionary for a world-space X coordinate.
func get_region_data(world_x: float) -> Dictionary:
	return REGIONS[_get_region_index(world_x)].duplicate(true)


## Returns the localized name of the region at a world-space X coordinate.
func get_region_name(world_x: float) -> String:
	return str(REGIONS[_get_region_index(world_x)].get("name", "غابة الرماد"))


## Returns the stable region ID at a world-space X coordinate.
func get_region_id(world_x: float) -> String:
	return str(REGIONS[_get_region_index(world_x)].get("id", "forest"))


func _get_region_index(world_x: float) -> int:
	for index in range(REGION_EDGES.size()):
		if world_x < REGION_EDGES[index]:
			return index
	return REGIONS.size() - 1


func _create_chunk(chunk_x: int, chunk_z: int) -> void:
	var chunk := Node3D.new()
	chunk.name = "Chunk_%d_%d" % [chunk_x, chunk_z]
	chunk.position = Vector3(chunk_x * CHUNK_SIZE, 0.0, chunk_z * CHUNK_SIZE)
	add_child(chunk)
	active_chunks[Vector2i(chunk_x, chunk_z)] = chunk

	var region_id := get_region_id((float(chunk_x) + 0.5) * CHUNK_SIZE)
	var terrain_mesh := _build_terrain_mesh(chunk_x, chunk_z)

	var terrain := MeshInstance3D.new()
	terrain.name = "Terrain"
	terrain.mesh = terrain_mesh
	terrain.material_override = _material_for_region(region_id)
	terrain.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	chunk.add_child(terrain)

	var terrain_body := StaticBody3D.new()
	terrain_body.name = "TerrainCollision"

	var collision := CollisionShape3D.new()
	var collision_shape := ConcavePolygonShape3D.new()
	collision_shape.set_faces(terrain_mesh.get_faces())
	collision.shape = collision_shape
	terrain_body.add_child(collision)
	chunk.add_child(terrain_body)

	_populate_chunk(chunk, chunk_x, chunk_z, region_id)


func _build_terrain_mesh(chunk_x: int, chunk_z: int) -> ArrayMesh:
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	var step_size: float = CHUNK_SIZE / float(GRID_STEPS)

	for z_index in range(GRID_STEPS + 1):
		for x_index in range(GRID_STEPS + 1):
			var local_x: float = float(x_index) * step_size
			var local_z: float = float(z_index) * step_size
			var world_x: float = float(chunk_x) * CHUNK_SIZE + local_x
			var world_z: float = float(chunk_z) * CHUNK_SIZE + local_z
			var height: float = get_height_at(world_x, world_z)

			vertices.append(Vector3(local_x, height, local_z))

			var dx: float = (
				get_height_at(world_x - 0.8, world_z)
				- get_height_at(world_x + 0.8, world_z)
			)
			var dz: float = (
				get_height_at(world_x, world_z - 0.8)
				- get_height_at(world_x, world_z + 0.8)
			)
			normals.append(Vector3(dx, 1.8, dz).normalized())

	for z_index in range(GRID_STEPS):
		for x_index in range(GRID_STEPS):
			var a: int = z_index * (GRID_STEPS + 1) + x_index
			var b: int = a + 1
			var c: int = a + GRID_STEPS + 1
			var d: int = c + 1
			indices.append_array(PackedInt32Array([a, c, b, b, c, d]))

	var arrays: Array = []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices

	var output_mesh := ArrayMesh.new()
	output_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return output_mesh


func _material_for_region(region_id: String) -> StandardMaterial3D:
	if _materials.has(region_id):
		return _materials[region_id] as StandardMaterial3D

	var material := StandardMaterial3D.new()
	material.roughness = 1.0
	material.metallic = 0.0

	match region_id:
		"marsh":
			material.albedo_color = Color(0.22, 0.24, 0.24)
		"village":
			material.albedo_color = Color(0.34, 0.35, 0.36)
		"coast":
			material.albedo_color = Color(0.39, 0.40, 0.41)
		"isle":
			material.albedo_color = Color(0.30, 0.31, 0.33)
		"ice":
			material.albedo_color = Color(0.63, 0.65, 0.67)
		"tunnel":
			material.albedo_color = Color(0.18, 0.19, 0.20)
		"heart":
			material.albedo_color = Color(0.42, 0.43, 0.44)
		"tower":
			material.albedo_color = Color(0.25, 0.26, 0.28)
		_:
			material.albedo_color = Color(0.28, 0.29, 0.30)

	_materials[region_id] = material
	return material


func _create_shared_assets() -> void:
	var trunk := CylinderMesh.new()
	trunk.top_radius = 0.10
	trunk.bottom_radius = 0.20
	trunk.height = 2.8
	trunk.radial_segments = 5
	_tree_mesh = trunk

	var rock := SphereMesh.new()
	rock.radius = 0.62
	rock.height = 0.9
	rock.radial_segments = 6
	rock.rings = 3
	_rock_mesh = rock

	_tree_trunk_material = _make_material(Color(0.11, 0.12, 0.13))
	_tree_leaf_material = _make_material(Color(0.075, 0.08, 0.085))
	_rock_material = _make_material(Color(0.20, 0.21, 0.22))


func _populate_chunk(
	chunk: Node3D,
	chunk_x: int,
	chunk_z: int,
	region_id: String
) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = int(WORLD_SEED + chunk_x * 73856093 + chunk_z * 19349663)

	for _index in range(7):
		var local_x: float = rng.randf_range(3.0, CHUNK_SIZE - 3.0)
		var local_z: float = rng.randf_range(3.0, CHUNK_SIZE - 3.0)
		var world_x: float = float(chunk_x) * CHUNK_SIZE + local_x
		var world_z: float = float(chunk_z) * CHUNK_SIZE + local_z

		if absf(world_z) < 5.0:
			continue

		var prop := MeshInstance3D.new()
		var is_tree: bool = (
			region_id in ["forest", "marsh", "village"]
			and rng.randf() > 0.38
		)
		prop.mesh = _tree_mesh if is_tree else _rock_mesh
		prop.position = Vector3(
			local_x,
			get_height_at(world_x, world_z) + (1.3 if is_tree else 0.25),
			local_z
		)
		prop.rotation.y = rng.randf_range(-PI, PI)

		if is_tree:
			prop.scale = Vector3(1.0, rng.randf_range(0.75, 1.5), 1.0)
			prop.material_override = _tree_trunk_material

			var branch := MeshInstance3D.new()
			var cone_mesh := CylinderMesh.new()
			cone_mesh.bottom_radius = 0.58
			cone_mesh.top_radius = 0.0
			cone_mesh.height = 1.35
			cone_mesh.radial_segments = 5
			branch.mesh = cone_mesh
			branch.position = Vector3(0.0, 1.05, 0.0)
			branch.material_override = _tree_leaf_material
			prop.add_child(branch)
		else:
			prop.material_override = _rock_material
			prop.scale = Vector3(
				rng.randf_range(0.7, 1.6),
				rng.randf_range(0.7, 1.3),
				rng.randf_range(0.7, 1.6)
			)

		chunk.add_child(prop)


func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 1.0
	return material
