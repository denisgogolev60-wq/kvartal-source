extends Node
const Rules = preload("res://scripts/pvo/pvo_rules.gd")
const Part = preload("res://scripts/pvo/pvo_debris.gd")
const PvoPanel = preload("res://scripts/pvo/pvo_panel.gd")
const SAVE_PATH := "user://pvo_plans.json"
var main: Node
var panel: Control
var units: Array = []
var markers: Array[Vector3] = []
var selected := -1
var armed := -1
var expanded := false
var active := false
var has_results := false
var intercepted := 0
var passed := 0
var decoys := 0
var diverted := 0
var missed := 0
var last_zone := ""
var impact_watch := 0.0
var parts: Array = []
var shots: Array = []
var building_before: Dictionary = {}
var buildings_changed: Dictionary = {}
var building_count_available := true
var rng := RandomNumberGenerator.new()

func attach(game: Node) -> void:
	main = game
	rng.randomize()
	load_layout()
	var layer := CanvasLayer.new()
	layer.layer = 3
	add_child(layer)
	panel = PvoPanel.new()
	panel.manager = self
	layer.add_child(panel)
	panel.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func load_layout() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH)) if FileAccess.file_exists(SAVE_PATH) else {}
	units = Rules.unpack(data.get(str(main.cfg.map), [])) if data is Dictionary else []
	selected = -1
	armed = -1

func save_layout() -> void:
	var data = JSON.parse_string(FileAccess.get_file_as_string(SAVE_PATH)) if FileAccess.file_exists(SAVE_PATH) else {}
	if not data is Dictionary:
		data = {}
	data[str(main.cfg.map)] = Rules.pack(units)
	var file := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(data))

func select_kind(kind: int) -> void:
	armed = kind
	selected = -1
	expanded = true
	panel.refresh()

func place(point: Vector3) -> bool:
	if armed < 0 or units.size() >= Rules.MAX_UNITS:
		return false
	units.append(Rules.unit(armed, point))
	selected = units.size() - 1
	armed = -1
	save_layout()
	panel.refresh()
	return true

func map_tap(screen: Vector2, world: Vector3) -> bool:
	if not expanded:
		return false
	if armed >= 0:
		if not place(world):
			G.ui.say("Лимит игровых установок")
		return true
	for i in range(units.size() - 1, -1, -1):
		if G.cam.unproject_position(units[i].at).distance_to(screen) < 24.0:
			selected = i
			panel.refresh()
			return true
	selected = -1
	panel.refresh()
	return false

func rotate_selected() -> void:
	if selected >= 0 and selected < units.size():
		units[selected].angle = fposmod(units[selected].angle + PI / 4.0, TAU)
		save_layout()
		panel.refresh()

func remove_selected() -> void:
	if selected >= 0 and selected < units.size():
		units.remove_at(selected)
		selected = -1
		save_layout()
		panel.refresh()

func clear_layout() -> void:
	units.clear()
	selected = -1
	armed = -1
	save_layout()
	panel.refresh()

func cancel_placement() -> void:
	armed = -1
	selected = -1
	panel.refresh()

func start_raid() -> void:
	stop_raid(false)
	active = true
	has_results = false
	intercepted = 0
	passed = 0
	decoys = 0
	diverted = 0
	last_zone = ""
	markers.clear()
	missed = 0
	expanded = false
	selected = -1
	armed = -1
	for unit in units:
		unit.ammo = Rules.CATALOG[unit.kind].charge
		# Разброс, чтобы установки не стреляли хором.
		unit.cooldown = rng.randf_range(0.0, 1.0)
	building_before.clear()
	buildings_changed.clear()
	building_count_available = G.city.umap == null
	_track_buildings(true)
	panel.refresh()

func stop_raid(keep_result: bool = true) -> void:
	if active and keep_result:
		has_results = true
	active = false
	for p in parts:
		if is_instance_valid(p):
			p.queue_free()
	parts.clear()
	for s in shots:
		if is_instance_valid(s.mesh):
			s.mesh.queue_free()
	shots.clear()
	if panel:
		panel.refresh()

func note_normal_end(w: Node) -> void:
	if not active:
		return
	if w.type == "gerbera":
		decoys += 1
	else:
		passed += 1
	impact_watch = 2.0
	panel.refresh()

func _track_buildings(baseline: bool = false) -> void:
	# Use existing local building IDs/state only, without estimating damage.
	if not building_count_available:
		return
	if G.city.big:
		for b in G.city.big.act.values():
			if not b.ready or not b.on:
				continue
			var stamp := hash([b.al, b.hp])
			var key: String = "big:%d" % b.id
			if baseline:
				building_before[key] = stamp
			elif not building_before.has(key) or building_before[key] != stamp:
				buildings_changed[key] = true
	for b in G.city.blds:
		var stamp := hash([b.intact, b.dead_cells, b.WL, b.hp])
		if baseline:
			building_before[b.id] = stamp
		elif building_before.has(b.id) and building_before[b.id] != stamp:
			buildings_changed[b.id] = true

func tick(dt: float) -> void:
	if not active:
		return
	_update_shots(dt)
	if impact_watch > 0.0:
		impact_watch -= dt
		if impact_watch <= 0.0:
			_track_buildings()
			panel.refresh()
	if main.weapons.is_empty():
		if shots.is_empty() and parts.all(func(p): return not is_instance_valid(p)) and impact_watch <= 0.0:
			_track_buildings()
			active = false
			has_results = true
			panel.refresh()
		return
	for unit in units:
		_try_fire(unit, dt)

func _try_fire(unit: Dictionary, dt: float) -> void:
	unit.cooldown = maxf(0.0, unit.get("cooldown", 0.0) - dt)
	if unit.cooldown > 0.0 or unit.ammo <= 0:
		return
	var best: Node3D = null
	var best_chance := 0.0
	var best_distance := INF
	for w in main.weapons:
		if not is_instance_valid(w) or w.state in ["wait", "prep", "launch", "dead"]:
			continue
		if int(w.get_meta("pvo_pending", 0)) >= Rules.MAX_SHOTS_PER_TARGET:
			continue
		var distance: float = unit.at.distance_to(w.global_position)
		var value: float = Rules.chance(unit.kind, _class_of(w), distance, G.night > 0.5)
		if value > 0.0 and distance < best_distance:
			best = w
			best_chance = value
			best_distance = distance
	if best == null:
		return
	unit.ammo -= 1
	unit.cooldown = Rules.CATALOG[unit.kind].reload
	best.set_meta("pvo_pending", int(best.get_meta("pvo_pending", 0)) + 1)
	_spawn_shot(unit, best, rng.randf() < best_chance)
	panel.refresh()

func _class_of(w: Node3D) -> int:
	var k = w.get("k")
	var d = w.get("d")
	return Rules.target_class(k if k is String else "fly", str(d.get("from", "")) if d is Dictionary else "")

func _spawn_shot(unit: Dictionary, target: Node3D, success: bool) -> void:
	var mesh := MeshInstance3D.new()
	var style: String = Rules.CATALOG[unit.kind].style
	if style == "tracer":
		var tracer := BoxMesh.new()
		tracer.size = Vector3(0.18, 0.18, 3.0)
		mesh.mesh = tracer
	else:
		var orb := SphereMesh.new()
		orb.radius = 0.45
		orb.height = 0.9
		mesh.mesh = orb
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.76, 0.3) if style == "tracer" else Color(0.3, 0.9, 1.0)
	mesh.material_override = mat
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	main.add_child(mesh)
	var p: Vector3 = unit.at + Vector3.UP * 2.0
	mesh.global_position = p
	shots.append({"mesh":mesh, "from":p, "target":weakref(target), "elapsed":0.0, "duration":clampf(p.distance_to(target.global_position) / Rules.CATALOG[unit.kind].speed, 0.15, 12.0), "style":Rules.CATALOG[unit.kind].style, "success":success, "trail":0.0})

func _update_shots(dt: float) -> void:
	for s in shots.duplicate():
		var target = s.target.get_ref()
		if not is_instance_valid(target) or target.state == "dead":
			if is_instance_valid(s.mesh):
				s.mesh.queue_free()
			shots.erase(s)
			continue
		s.elapsed += dt
		var t := clampf(s.elapsed / s.duration, 0.0, 1.0)
		var pos: Vector3 = s.from.lerp(target.global_position, t)
		pos.y += sin(t * PI) * 6.0
		s.mesh.global_position = pos
		if s.style == "tracer" and pos.distance_to(target.global_position) > 0.1:
			s.mesh.look_at(target.global_position)
		s.trail += dt
		if s.trail > 0.12 and s.style == "pulse":
			s.trail = 0.0
			_smoke(pos)
		if t >= 1.0:
			target.set_meta("pvo_pending", maxi(0, int(target.get_meta("pvo_pending", 0)) - 1))
			s.mesh.queue_free()
			shots.erase(s)
			if s.success:
				_intercept(target, s.style == "jam")
			else:
				missed += 1
				last_zone = "Промах"
				panel.refresh()

func _intercept(w: Node3D, jam: bool) -> void:
	var at: Vector3 = w.global_position
	if w.type == "gerbera":
		decoys += 1
		last_zone = "Ложная цель"
	elif jam:
		diverted += 1
		last_zone = "Помеха"
	else:
		intercepted += 1
		last_zone = Rules.ZONES[rng.randi_range(0, Rules.ZONES.size() - 1)]
	if not jam:
		_flash(at)
		_spawn_fragments(w)
	w.set_meta("pvo_intercepted", true)
	# Reuse the existing cleanup and hit signal; Main separates defense from ground hits.
	w._end(at)
	panel.refresh()

func _spawn_fragments(w: Node3D) -> void:
	parts = parts.filter(func(p): return is_instance_valid(p) and not p.is_queued_for_deletion())
	var count := 3 if last_zone == "Корпус" else 2
	for i in mini(count, Rules.MAX_PARTS - parts.size()):
		var piece := Part.new()
		main.add_child(piece)
		var shape := Vector3(0.9, 0.22, 0.40) if last_zone == "Крыло" and i == 0 else Vector3(0.45, 0.35, 0.7)
		var drift: Vector3 = w.dir.normalized() * 18.0 + Vector3(rng.randf_range(-3, 3), -2, rng.randf_range(-3, 3))
		piece.setup(w.global_position + Vector3(i * 0.3, 0, 0), drift, shape, _floor, _smoke)
		piece.landed.connect(_landed)
		parts.append(piece)

func _floor(p: Vector3) -> float:
	# Respect existing surface geometry without changing it.
	return G.city.top_height(p.x, p.z)

func _landed(p: Vector3) -> void:
	if markers.size() < Rules.MAX_MARKERS:
		markers.append(p)
	# Cosmetic impact, not a secondary blast or warhead model.
	_smoke(p)
	panel.refresh()

func _smoke(p: Vector3) -> void:
	if G.fx:
		G.fx.puff(Fx.PUFF, p, Vector3(0, 0.5, 0), 0.3, 1.8, 1.0, Color(0.65, 0.7, 0.74, 0.5))

func _flash(p: Vector3) -> void:
	if G.fx:
		G.fx.pop(p, 0.8)
