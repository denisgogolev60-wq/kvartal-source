extends RigidBody3D
## Lightweight cosmetic debris. No secondary explosive payload.
signal landed(point: Vector3)
var ground_height: Callable
var life := 7.0
var smoke_timer := 0.0
var finished := false
var part_mesh: MeshInstance3D
var on_smoke: Callable

func setup(at: Vector3, impulse: Vector3, shape: Vector3, ground: Callable, smoke: Callable) -> void:
	ground_height = ground
	on_smoke = smoke
	collision_layer = 0
	collision_mask = 0
	gravity_scale = 1.8
	linear_damp = 0.18
	angular_velocity = Vector3(2.7, 1.2, 3.3)
	global_position = at
	linear_velocity = impulse.limit_length(28.0)
	part_mesh = MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = shape
	part_mesh.mesh = box
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.24, 0.27, 0.30)
	mat.roughness = 0.9
	part_mesh.material_override = mat
	part_mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(part_mesh)
	# The original map can use streamed meshes without physics bodies.
	# A ground-height callback supports this case without editing map geometry.
	var col := CollisionShape3D.new()
	var sphere := SphereShape3D.new()
	sphere.radius = maxf(0.12, shape.length() * 0.3)
	col.shape = sphere
	add_child(col)

func _physics_process(delta: float) -> void:
	if finished:
		return
	life -= delta
	smoke_timer -= delta
	if smoke_timer <= 0.0 and on_smoke.is_valid():
		smoke_timer = 0.32
		on_smoke.call(global_position)
	var floor_y: float = ground_height.call(global_position) if ground_height.is_valid() else 0.0
	if global_position.y <= floor_y + 0.15:
		finished = true
		landed.emit(Vector3(global_position.x, floor_y, global_position.z))
		queue_free()
	elif life <= 0.0:
		# A timed-out fragment is not a ground impact.
		queue_free()
