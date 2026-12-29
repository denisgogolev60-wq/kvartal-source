class_name Debris extends Node3D

var meshes: Array[ArrayMesh] = []; var shapes: Array = []; var pool: Array = []; var live: Array = []; var stat: Array = []; var statn: Array = []; var statp: Array = []; var smm: MultiMesh; var gmm: MultiMesh; var sp: = 0; var gp: = 0; var smi; var gmi
const KINDS: = 9
func _bb() -> AABB: return AABB(Vector3(-800, -200, -800), Vector3(1600, 700, 1600)) if G.city.big == null else AABB(Vector3(-9300, -200, -7000), Vector3(18600, 900, 14000))
func build() -> void :
	for i in KINDS: var t: = _frag(i); var b: = Mesher.Buf.new();b.put(t, Transform3D.IDENTITY, Vector2(510.25, 511.25));meshes.append(Mesher.to_mesh(b, G.city.m_fac, G.city.m_glass));shapes.append(_shape(t))
	for i in KINDS:
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.mesh = meshes[i]; var mi: = MultiMeshInstance3D.new();mi.multimesh = mm;add_child(mi);mi.custom_aabb = _bb();mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;stat.append(mm);statn.append(0);statp.append(PackedVector3Array())
	smi = MultiMeshInstance3D.new();gmi = MultiMeshInstance3D.new();add_child(smi);add_child(gmi)
	requality()
func requality() -> void :
	for i in KINDS: if stat[i].instance_count == 0: stat[i].instance_count = int(G.q("settled") / KINDS);stat[i].visible_instance_count = 0
	for d in [[smi, _chip(), 1.0], [gmi, _gl(), 0.5]]:
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.use_custom_data = true;mm.mesh = d[1];mm.instance_count = int(G.q("shards") * d[2])
		for i in mm.instance_count: mm.set_instance_color(i, Color.WHITE);mm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3(1000000000.0, 0, 0), Vector3.ZERO), Vector3(0, -100, 0)))
		d[0].multimesh = mm;d[0].custom_aabb = _bb();d[0].material_override = G.city.m_shard;d[0].cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	smm = smi.multimesh;gmm = gmi.multimesh;sp = 0;gp = 0
func clear() -> void :
	for l in live: l.b.queue_free()
	live.clear();requality()
	for i in KINDS: statn[i] = 0;statp[i] = PackedVector3Array();stat[i].visible_instance_count = 0
func _chip() -> ArrayMesh:
	var v: = PackedVector3Array([Vector3( - 0.5, - 0.3, - 0.4), Vector3(0.55, - 0.25, - 0.3), Vector3(0.35, - 0.3, 0.5), Vector3( - 0.45, - 0.2, 0.35), Vector3( - 0.3, 0.3, - 0.25), Vector3(0.3, 0.35, - 0.35), Vector3(0.25, 0.2, 0.3)]); var f: = [0, 1, 2, 0, 2, 3, 4, 6, 5, 4, 3, 6, 3, 2, 6, 2, 1, 5, 2, 5, 6, 1, 0, 4, 1, 4, 5, 0, 3, 4]
	var st: = SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);for i in range(0, f.size(), 3):
		var n: = (v[f[i + 1]] - v[f[i]]).cross(v[f[i + 2]] - v[f[i]]).normalized(); if n.dot(v[f[i]] + v[f[i + 1]] + v[f[i + 2]]) < 0: n = - n
		for q in 3: st.set_normal(n);st.add_vertex(v[f[i + q]])
	return st.commit()
func _gl() -> ArrayMesh:
	var st: = SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES);for p in [Vector3( - 0.5, 0, - 0.3), Vector3(0.5, 0, - 0.2), Vector3( - 0.1, 0, 0.5)]: st.set_normal(Vector3.UP);st.add_vertex(p)
	return st.commit()

func _frag(k: int) -> Tpl:
	var t: = Tpl.new(); var r: = Mesher.rnd(k * 17 + 3); var br: = Tpl.lc(0.78, 0.76, 0.72, 5)
	if k < 6:
		var m: = r.randi_range(5, 7); var P: = []; var sx: float = [1.5, 1.05, 1.3, 0.75, 0.42, 0.55][k]; var sy: float = [1.1, 0.8, 0.6, 0.7, 0.36, 0.4][k]; var th: float = [0.11, 0.11, 0.09, 0.11, 0.2, 0.24][k]
		for i in m: var a: = TAU * i / m + r.randf_range( - 0.25, 0.25);P.append(Vector3(cos(a) * sx * r.randf_range(0.7, 1.1), 0, sin(a) * sy * r.randf_range(0.7, 1.1)))
		var top: = Tpl.lc([0.84, 0.8, 0.85, 0.8, 0.78, 0.78][k], [0.82, 0.78, 0.82, 0.78, 0.76, 0.76][k], [0.78, 0.75, 0.75, 0.74, 0.72, 0.72][k], [0, 5, 6, 2, 5, 5][k]); var up: = Vector3(0, th, 0)
		for i in range(1, m - 1): t.quad(P[0] + up, P[i + 1] + up, P[i] + up, P[i] + up, top);t.quad(P[0] - up, P[i] - up, P[i + 1] - up, P[i + 1] - up, br)
		for i in m: var a: Vector3 = P[i]; var b: Vector3 = P[(i + 1) % m];t.quad(b - up * 1.0, a - up * 1.0, a + up, b + up, br)
		for i in (5 if k < 4 else 2):
			var a: Vector3 = P[r.randi() % m]; var d: = Vector3(a.x, 0, a.z).normalized() * r.randf_range(0.25, 0.8) + Vector3(0, r.randf_range( - 0.25, 0.35), 0); var w: = Vector3(0, 0.013, 0); var s: = Vector3( - d.z, 0, d.x).normalized() * 0.013; var o: = a * 0.8
			for q in [w, s]: t.quad(o - q, a + d - q, a + d + q, o + q, Tpl.lc(0.42, 0.3, 0.24, 11));t.quad(o + q, a + d + q, a + d - q, o - q, Tpl.lc(0.42, 0.3, 0.24, 11))
	elif k == 6:
		for i in 5: var p: = Vector3(r.randf_range( - 0.35, 0.35), r.randf_range( - 0.12, 0.12), r.randf_range( - 0.25, 0.25)); var s: = Vector3(r.randf_range(0.15, 0.35), r.randf_range(0.08, 0.16), r.randf_range(0.12, 0.25));t.box(p - s, p + s, Tpl.lc(0.95, 0.93, 0.9, 3))
	elif k == 7: t.box(Vector3(-1.4, - 0.1, - 0.09), Vector3(1.4, 0.1, 0.09), br)
	else: t.box(Vector3( - 0.45, - 0.03, -1.0), Vector3(0.45, 0.03, 1.0), Tpl.lc(0.75, 0.7, 0.66, 14));t.box(Vector3( - 0.4, 0.03, - 0.3), Vector3(0.1, 0.35, 0.3), Tpl.lc(0.5, 0.4, 0.33, 14))
	return t
func _shape(t: Tpl) -> Shape3D:
	var a: = AABB(t.v[0], Vector3.ZERO)
	for i in t.v.size(): if t.c[i].a * 31.0 < 10.5 or t.c[i].a * 31.0 > 11.5: a = a.expand(t.v[i])
	var b: = BoxShape3D.new();b.size = a.size * 0.9;return b
func spawn(p: Vector3, v: Vector3, cnt: int, b, mode: int) -> void :
	for i in cnt:
		if live.size() >= G.q("bodies"):
			var o = live.pop_front()
			if held(o.b.global_position): _freeze(o)
			else: o.b.queue_free()
		var k: = G.rng.randi() % KINDS
		if b and b.kind != "brick5" and k == 6: k = 0
		if b and b.kind == "brick5" and k == 0 and G.rng.randf() < 0.7: k = 6
		if mode == 0 and k == 0 and G.rng.randf() < 0.5: k = 3
		var rb: = RigidBody3D.new();rb.collision_layer = 2;rb.collision_mask = 1;rb.mass = 300;rb.angular_damp = 0.4;rb.linear_damp = 0.05;rb.gravity_scale = 1.0
		var pm: = PhysicsMaterial.new();pm.friction = 0.85;pm.bounce = 0.08;rb.physics_material_override = pm
		var cs: = CollisionShape3D.new();cs.shape = shapes[k];rb.add_child(cs); var mi: = MeshInstance3D.new();mi.mesh = meshes[k];rb.add_child(mi);mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.ql == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(rb);rb.global_transform = Transform3D(Basis.from_euler(Vector3(G.rng.randf() * 6, G.rng.randf() * 6, G.rng.randf() * 6)), p + Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range( - 0.6, 0.6), G.rng.randf_range(-1, 1)))
		rb.linear_velocity = v * G.rng.randf_range(0.6, 1.2) + Vector3(G.rng.randf_range(-1.5, 1.5), G.rng.randf_range(-1, 2), G.rng.randf_range(-1.5, 1.5));rb.angular_velocity = Vector3(G.rng.randf_range(-5, 5), G.rng.randf_range(-5, 5), G.rng.randf_range(-5, 5))
		live.append({"b": rb, "k": k, "t": G.time, "s": 0.0, "hit": false})
func held(p: Vector3) -> bool:
	if p.y < G.rubble.height(p.x, p.z) + 1.5: return true
	for q in [Vector3.ZERO, Vector3(1, 0, 0), Vector3(-1, 0, 0), Vector3(0, 0, 1), Vector3(0, 0, -1)]:
		var b = G.city.building_at(Vector3(p.x + q.x, 1.0, p.z + q.z))
		if b:
			var l: Vector3 = b.inv * (p + q)
			for dy in [0.2, 1.0]: var c: int = b.cell_at(l - Vector3(0, dy, 0)); if c >= 0 and b.A[c]: return true
	return false
func _freeze(o) -> void :
	var t: Transform3D = o.b.global_transform
	if t.origin.y > G.city.ghw(t.origin.x, t.origin.z) - 3: _put(o.k, t)
	o.b.queue_free()
func _put(k: int, t: Transform3D) -> void :
	var mm: MultiMesh = stat[k]; var i: int = statn[k] %mm.instance_count;mm.set_instance_transform(i, t);statn[k] += 1
	if statp[k].size() <= i: statp[k].resize(i + 1)
	statp[k][i] = t.origin;mm.visible_instance_count = mini(statn[k], mm.instance_count)
func recheck(b: Building) -> void :
	var n: = 0
	for o in live: o.b.sleeping = false
	for k in KINDS:
		for i in statp[k].size():
			var p: Vector3 = statp[k][i]
			if p.y < -50 or p.distance_squared_to(b.center) > b.radius * b.radius * 1.2 or p.y < G.rubble.height(p.x, p.z) + 1.3: continue
			var l: = b.inv * p; if l.x < -1 or l.z < -1 or l.x > b.nx * 3.2 + 1 or l.z > b.nz * b.bd + 1: continue
			var ok: = false
			for dy in [0.2, 0.9]: var c: = b.cell_at(l - Vector3(0, dy, 0)); if c >= 0 and b.A[c]: ok = true
			if ok: continue
			stat[k].set_instance_transform(i, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -90, 0)));statp[k][i] = Vector3(0, -99, 0);n += 1
			if n < 14: spawn(p, Vector3.ZERO, 1, b, 1)
func place_static(p: Vector3) -> void :
	var k: = G.rng.randi() % KINDS; var b: = Basis(Vector3.UP, G.rng.randf() * TAU) * Basis(Vector3(G.rng.randf_range(-1, 1), 0, G.rng.randf_range(-1, 1)).normalized(), G.rng.randf_range(0, 0.75));_put(k, Transform3D(b.scaled(Vector3.ONE * G.rng.randf_range(0.6, 1.5)), p))
func step(dt: float) -> void :
	for o in live.duplicate():
		var v: float = o.b.linear_velocity.length(); var age: float = G.time - o.t
		if v > 7.0 and age < 2.2 and G.time > o.get("dn", 0.0): o.dn = G.time + 0.11 + live.size() * 0.004;G.fx.puff(G.fx.PUFF, o.b.global_position, o.b.linear_velocity * 0.12, 0.5, 2.8, G.rng.randf_range(1.6, 3.2), G.fx.DUST * 0.9, 0.42, 0, 1.0, 0.1)
		if v < 0.35: o.s += dt
		else: o.s = 0.0
		if not o.hit and age > 0.3 and v < 6.0 and o.b.global_position.y < 4 + (G.city.ghw(o.b.global_position.x, o.b.global_position.z) if G.city.big else 0.0):
			o.hit = true; if G.rng.randf() < 0.35: G.fx.dust(o.b.global_position, 1, 1.5, 1.2)
		if o.s > 0.8 or age > 12.0 or o.b.global_position.y < G.rubble.height(o.b.global_position.x, o.b.global_position.z) - 5:
			if not held(o.b.global_position):
				if age < 16.0: o.b.sleeping = false;o.b.apply_central_impulse(Vector3(0, -300, 0));o.s = 0.0;continue
				live.erase(o);o.b.queue_free();continue
			live.erase(o);_freeze(o)
func flutter(p: Vector3, v: Vector3, cnt: int, spread: float, col: Color, size: float) -> void :
	for i in cnt:
		var q: = p + Vector3(G.rng.randfn(0, 1), G.rng.randfn(0, 0.6), G.rng.randfn(0, 1)) * spread * 0.25; var w: = v * G.rng.randf_range(0.3, 1.6) + Vector3(G.rng.randfn(0, 1), G.rng.randf_range(0, 1.4), G.rng.randfn(0, 1)) * spread * 1.3; var e: = q + w * 0.5
		var ax: = Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1)) * G.rng.randf_range(4, 12); var g: = G.rng.randf_range(0.55, 1.15)
		smm.set_instance_transform(sp, Transform3D(Basis(w, Vector3(G.time, G.rubble.height(e.x, e.z) + 0.02, size * G.rng.randf_range(0.5, 1.3)), ax), q));smm.set_instance_custom_data(sp, Color(col.r * g, col.g * g, col.b * g, 1.3));sp = (sp + 1) % smm.instance_count
func shard_burst(p: Vector3, v: Vector3, cnt: int, col: Color, size: float, spread: float, glass: = false) -> void :
	var mm: = gmm if glass else smm;cnt = int(cnt * [0.5, 1.0, 1.6][G.ql])
	for i in cnt:
		var q: = p + Vector3(G.rng.randf_range(-1.3, 1.3), G.rng.randf_range(-1, 1), G.rng.randf_range(-1.3, 1.3)); var w: = v * G.rng.randf_range(0.3, 1.15) + Vector3(G.rng.randfn(0, 1), G.rng.randfn(0.2, 0.8), G.rng.randfn(0, 1)) * spread * 0.6
		var tl: = sqrt(maxf(q.y - (G.city.gy(q.x, q.z) if G.city.umap else 0.0), 0.1) * 0.204); var gy: float = G.rubble.height(q.x + w.x * tl, q.z + w.z * tl); var ax: = Vector3(G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1), G.rng.randf_range(-1, 1)) * G.rng.randf_range(3, 16)
		var idx: int; if glass: idx = gp;gp = (gp + 1) % mm.instance_count
		else: idx = sp;sp = (sp + 1) % mm.instance_count
		var s: = size * pow(G.rng.randf_range(0.25, 1.25), 1.6)
		mm.set_instance_transform(idx, Transform3D(Basis(w, Vector3(G.time, gy + s * 0.12, s), ax), q)); var g: = G.rng.randf_range(0.7, 1.2);mm.set_instance_custom_data(idx, Color(col.r * g, col.g * g, col.b * g, col.a))
