extends Node3D

const WORLD_SIZE := 160.0
const GRID_STEPS := 64
const WALK_SPEED := 4.5
const RUN_SPEED := 7.0
const GRAVITY := 19.0

var player: CharacterBody3D
var camera_pivot: Node3D
var camera: Camera3D
var hud_label: Label
var noise := FastNoiseLite.new()
var health := 100.0
var stamina := 100.0

func _ready() -> void:
    _configure_input()
    _create_environment()
    _create_world()
    _create_player()
    _create_hud()

func _process(delta: float) -> void:
    if player != null:
        hud_label.text = "ASHES OF THE SILENT WORLD     |     HP %d     ST %d" % [roundi(health), roundi(stamina)]

func _physics_process(delta: float) -> void:
    if player == null:
        return
    var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
    var forward := -camera_pivot.global_basis.z
    forward.y = 0.0
    forward = forward.normalized()
    var right := camera_pivot.global_basis.x
    right.y = 0.0
    right = right.normalized()
    var direction := (right * input_vector.x - forward * input_vector.y).normalized()
    var speed := RUN_SPEED if Input.is_action_pressed("run") and stamina > 0.0 else WALK_SPEED
    if Input.is_action_pressed("run") and input_vector.length() > 0.1:
        stamina = maxf(0.0, stamina - 18.0 * delta)
    else:
        stamina = minf(100.0, stamina + 12.0 * delta)
    player.velocity.x = move_toward(player.velocity.x, direction.x * speed, 18.0 * delta)
    player.velocity.z = move_toward(player.velocity.z, direction.z * speed, 18.0 * delta)
    if not player.is_on_floor():
        player.velocity.y -= GRAVITY * delta
    elif Input.is_action_just_pressed("jump"):
        player.velocity.y = 6.5
    player.move_and_slide()
    if direction.length() > 0.1:
        player.rotation.y = lerp_angle(player.rotation.y, atan2(direction.x, direction.z), 10.0 * delta)

func _create_environment() -> void:
    var env := Environment.new()
    env.background_mode = Environment.BG_COLOR
    env.background_color = Color(0.018, 0.021, 0.026)
    env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    env.ambient_light_color = Color(0.55, 0.57, 0.60)
    env.ambient_light_energy = 0.55
    env.fog_enabled = true
    env.fog_density = 0.012
    var world_env := WorldEnvironment.new()
    world_env.environment = env
    add_child(world_env)
    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 0.65
    sun.shadow_enabled = true
    add_child(sun)

func _create_world() -> void:
    noise.seed = 17021
    noise.frequency = 0.012
    noise.fractal_octaves = 4
    var st := SurfaceTool.new()
    st.begin(Mesh.PRIMITIVE_TRIANGLES)
    for z in range(GRID_STEPS):
        for x in range(GRID_STEPS):
            var x0 := (float(x) / GRID_STEPS - 0.5) * WORLD_SIZE
            var x1 := (float(x + 1) / GRID_STEPS - 0.5) * WORLD_SIZE
            var z0 := (float(z) / GRID_STEPS - 0.5) * WORLD_SIZE
            var z1 := (float(z + 1) / GRID_STEPS - 0.5) * WORLD_SIZE
            var a := _terrain_point(x0, z0)
            var b := _terrain_point(x1, z0)
            var c := _terrain_point(x0, z1)
            var d := _terrain_point(x1, z1)
            st.add_vertex(a); st.add_vertex(c); st.add_vertex(b)
            st.add_vertex(b); st.add_vertex(c); st.add_vertex(d)
    st.generate_normals()
    var mesh := st.commit()
    var material := StandardMaterial3D.new()
    material.albedo_color = Color(0.24, 0.25, 0.26)
    material.roughness = 1.0
    mesh.surface_set_material(0, material)
    var terrain := MeshInstance3D.new()
    terrain.mesh = mesh
    add_child(terrain)
    var body := StaticBody3D.new()
    var collider := CollisionShape3D.new()
    collider.shape = mesh.create_trimesh_shape()
    body.add_child(collider)
    add_child(body)

func _terrain_point(x: float, z: float) -> Vector3:
    var h := noise.get_noise_2d(x, z) * 5.0 + 1.0
    return Vector3(x, h, z)

func _create_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Asir"
    player.position = Vector3(0, 12, 0)
    var collision := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.38
    capsule.height = 1.8
    collision.shape = capsule
    collision.position.y = 0.9
    player.add_child(collision)
    var body := MeshInstance3D.new()
    var body_mesh := CapsuleMesh.new()
    body_mesh.radius = 0.38
    body_mesh.height = 1.8
    body.mesh = body_mesh
    body.position.y = 0.9
    var dark := StandardMaterial3D.new()
    dark.albedo_color = Color(0.035, 0.04, 0.045)
    dark.roughness = 0.95
    body.material_override = dark
    player.add_child(body)
    add_child(player)
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 1.25, 0)
    player.add_child(camera_pivot)
    var arm := SpringArm3D.new()
    arm.spring_length = 5.0
    arm.position = Vector3(0, 0.2, 0)
    camera_pivot.add_child(arm)
    camera = Camera3D.new()
    camera.position = Vector3(0, 0, 0)
    camera.current = true
    arm.add_child(camera)

func _create_hud() -> void:
    var layer := CanvasLayer.new()
    add_child(layer)
    hud_label = Label.new()
    hud_label.position = Vector2(22, 18)
    hud_label.add_theme_font_size_override("font_size", 18)
    hud_label.add_theme_color_override("font_color", Color(0.88, 0.89, 0.90))
    layer.add_child(hud_label)
    var help := Label.new()
    help.text = "WASD: Move    SHIFT: Run    SPACE: Jump"
    help.position = Vector2(22, 48)
    help.add_theme_color_override("font_color", Color(0.70, 0.72, 0.75))
    layer.add_child(help)

func _configure_input() -> void:
    _bind_key("move_left", KEY_A)
    _bind_key("move_left", KEY_LEFT)
    _bind_key("move_right", KEY_D)
    _bind_key("move_right", KEY_RIGHT)
    _bind_key("move_forward", KEY_W)
    _bind_key("move_forward", KEY_UP)
    _bind_key("move_back", KEY_S)
    _bind_key("move_back", KEY_DOWN)
    _bind_key("run", KEY_SHIFT)
    _bind_key("jump", KEY_SPACE)

func _bind_key(action: String, keycode: Key) -> void:
    if not InputMap.has_action(action):
        InputMap.add_action(action)
    var event := InputEventKey.new()
    event.physical_keycode = keycode
    if not InputMap.action_has_event(action, event):
        InputMap.action_add_event(action, event)
