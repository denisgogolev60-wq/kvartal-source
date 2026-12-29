extends Node3D
## Только картинка: трассеры, дымные следы, пламя падающих целей.
const MAX_ROUNDS := 220
const BURST := 7
var rounds: Array = []
var tracer_mesh: BoxMesh
var missile_mesh: CylinderMesh
var glow_mesh: SphereMesh

func _init() -> void:
	tracer_mesh = BoxMesh.new()
	tracer_mesh.size = Vector3(0.22, 0.22, 6.0)
	tracer_mesh.material = _unshaded(Color(1.0, 0.62, 0.2))
	missile_mesh = CylinderMesh.new()
	missile_mesh.top_radius = 0.18
	missile_mesh.bottom_radius = 0.18
	missile_mesh.height = 2.6
	missile_mesh.material = _unshaded(Color(0.82, 0.84, 0.86))
	glow_mesh = SphereMesh.new()
	glow_mesh.radius = 0.45
	glow_mesh.height = 0.9
	glow_mesh.material = _unshaded(Color(1.0, 0.8, 0.45))

func _unshaded(color: Color) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = color
	return mat

func _instance(mesh: Mesh) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	node.mesh = mesh
	node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return node

## Ракета или дрон-перехватчик: корпус с огнём в сопле. Нос смотрит по -Z.
func missile() -> Node3D:
	var root := Node3D.new()
	var body := _instance(missile_mesh)
	body.rotation.x = -PI / 2.0
	root.add_child(body)
	var glow := _instance(glow_mesh)
	glow.position.z = 1.5
	root.add_child(glow)
	return root

## Очередь трассеров в упреждённую точку.
func burst(from: Vector3, aim: Vector3, speed: float) -> void:
	var distance := maxf(1.0, from.distance_to(aim))
	for i in BURST:
		if rounds.size() >= MAX_ROUNDS:
			return
		var spread := distance * 0.012
		var point := aim + Vector3(randf_range(-spread, spread), randf_range(-spread, spread), randf_range(-spread, spread))
		var node := _instance(tracer_mesh)
		node.visible = false
		add_child(node)
		node.position = from
		var vel := (point - from).normalized() * speed
		rounds.append({"node":node, "vel":vel, "delay":i * 0.07, "life":distance / speed * 1.5 + 0.2})

func launch_flash(at: Vector3, big: bool) -> void:
	if G.fx:
		G.fx.pop(at, 0.9 if big else 0.35)
	if G.cam and G.cam.has_method("punch"):
		G.cam.punch(clampf((6.0 if big else 2.0) / (G.cam.global_position.distance_to(at) + 8.0), 0.0, 0.4))

func air_burst(at: Vector3) -> void:
	if G.fx:
		G.fx.pop(at, 1.1)
		G.fx.sparks(at, Vector3.ZERO, 14, 30.0, 0.9, 0.15)

func trail(data: Dictionary, at: Vector3) -> void:
	if G.fx:
		G.fx.streak(data, at, 0.8, Color(0.85, 0.86, 0.9, 0.75), 7.0, 14.0)

## Горящий обломок: чёрный шлейф, искры и огонь.
func burning(data: Dictionary, at: Vector3, vel: Vector3, dt: float) -> void:
	if not G.fx:
		return
	G.fx.streak(data.stk, at, 1.8, Color(0.09, 0.08, 0.08, 0.85), 10.0, 16.0)
	G.fx.torch(at, 2.0)
	data.t -= dt
	if data.t <= 0.0:
		data.t = 0.08
		G.fx.sparks(at, vel * 0.35, 5, 5.0, 0.7, 0.14)

func step(dt: float) -> void:
	for r in rounds.duplicate():
		if r.delay > 0.0:
			r.delay -= dt
			continue
		r.life -= dt
		if r.life <= 0.0:
			r.node.queue_free()
			rounds.erase(r)
			continue
		r.node.visible = true
		r.vel.y -= 9.8 * dt
		r.node.position += r.vel * dt
		r.node.look_at(r.node.position + r.vel)

func clear() -> void:
	for r in rounds:
		r.node.queue_free()
	rounds.clear()
