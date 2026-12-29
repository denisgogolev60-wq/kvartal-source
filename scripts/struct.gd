class_name Struct extends Node3D

var t: = ""; var h: = 5.0; var r: = 3.0; var parts: = []; var hp: = 1.0; var box: = Vector3.ZERO; var lamp_off: = false; var body: StaticBody3D; var state: = 0; var busy: = false; var br: Dictionary = {}
const HP: = {"chimney": 3.2, "cooling": 7.5, "tank": 1.5, "trafo": 1.3, "clock": 3.6, "wtower": 2.0, "fountain": 1.4, "gas": 1.5, "beam": 4.6, "arch": 5.4, "cable": 3.0, "truss": 4.4}
func _mi(m: Mesh, p: Node3D, sh: = true) -> MeshInstance3D:
	var x: = MeshInstance3D.new();x.mesh = m;x.material_override = G.city.m_plain;x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if sh else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;p.add_child(x);return x
func setup(d: Dictionary) -> void :
	t = d.t;hp = HP[t];position = Vector3(d.x, 0, d.z);h = d.h;r = d.r
	if t == "chimney":
		var n: = int(h / 8);for i in n: var nd: = Node3D.new();add_child(nd);nd.position.y = h * i / n;_mi(_ring(lerpf(r, r * 0.62, float(i) / n), lerpf(r, r * 0.62, float(i + 1) / n), h / n, i, n), nd);parts.append({"n": nd, "y": h * i / n});nd.visible = false
		var st: = SurfaceTool.new()
		for q in parts: st.append_from(q.n.get_child(0).mesh, 0, Transform3D(Basis.IDENTITY, Vector3(0, q.y, 0)))
		whole = _mi(st.commit(), self)
	else:
		var m: = _mi(G.city.meshes["s_" + t], self); if t == "tank": m.scale = Vector3(r / 7.5, h / 11.0, r / 7.5)
		parts.append({"n": m, "y": 0.0})
	_col()
func setup_bridge(d: Dictionary, i: int) -> void :
	br = d;t = d.t;hp = HP[t]; var L: float = d.z1 - d.z0;h = 1.0;r = L / 2;position = Vector3(d.x, 0, (d.z0 + d.z1) / 2); var n: int = {"beam": 4, "arch": 5, "cable": 6, "truss": 3}[t]; var sl: = L / n
	for k in n: var nd: = Node3D.new();add_child(nd);nd.position = Vector3(0, 0, L / 2 - (k + 0.5) * sl);_mi(G.city.meshes["br%d_%d" % [i, k]], nd);parts.append({"n": nd, "p0": nd.position, "hp": HP[t], "L": sl, "v": 0.0, "st": 0})
	_mi(G.city.meshes["br%d_p" % i], self);_col()
func _ring(a: float, b: float, H: float, i: int, n: int) -> ArrayMesh:
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var N: = 28; var brick: = n < 10
	for e in 4:
		var y0: = H * e / 4; var y1: = H * (e + 1) / 4; var r0: = lerpf(a, b, e / 4.0); var r1: = lerpf(a, b, (e + 1) / 4.0); var red: = (n - 1 - i) < 3 and (n - 1 - i) % 2 == 0
		for j in N:
			var c: = Color(0.36, 0.085, 0.06, 0.05) if red else (Color(0.33, 0.17, 0.115, 0.03) if brick else Color(0.47, 0.46, 0.43, 0.03)); if (n - 1 - i) < 3 and not red: c = Color(0.62, 0.61, 0.58, 0.05)
			if i == n - 1 and e == 3: c = Color(0.1, 0.09, 0.085, 0)
			var A: = TAU * j / N; var B: = TAU * (j + 1) / N; var P: = [Vector3(cos(A) * r0, y0, sin(A) * r0), Vector3(cos(B) * r0, y0, sin(B) * r0), Vector3(cos(B) * r1, y1, sin(B) * r1), Vector3(cos(A) * r1, y1, sin(A) * r1)]; var Nn: = [Vector3(cos(A), 0, sin(A)), Vector3(cos(B), 0, sin(B))]
			for q in [0, 1, 2, 0, 2, 3]: var gg: = 0.8 + 0.2 * sin((j + (1 if q in [1, 2] else 0)) % N * 2.399 + 1.0) * 0.5 + 0.16 * G.h((j + (1 if q in [1, 2] else 0)) % N, 0, 3) + 0.1 * G.h((j + (1 if q in [1, 2] else 0)) % N, i * 4 + e + (1 if q > 1 else 0), 5);s.set_color(Color(c.r * gg, c.g * gg, c.b * gg, c.a));s.set_normal(Nn[0] if q in [0, 3] else Nn[1]);s.add_vertex(P[q])
			for q in [0, 2, 1, 0, 3, 2]: s.set_color(Color(0.05, 0.045, 0.04, 0));s.set_normal( - Nn[0]);s.add_vertex(P[q] * Vector3(0.9, 1, 0.9))
	return s.commit()
func _col() -> void :
	if body: body.queue_free()
	body = StaticBody3D.new();body.collision_mask = 0;add_child(body)
	if br.is_empty():
		if state > 0: return
		var c: = CollisionShape3D.new(); var y: = CylinderShape3D.new();y.radius = r * (0.8 if t in ["chimney", "cooling"] else 1.0);y.height = h;c.shape = y;c.position.y = h / 2;body.add_child(c)
	else:
		for p in parts: if p.st == 0: var c: = CollisionShape3D.new(); var x: = BoxShape3D.new();x.size = Vector3(br.w, 1.2, p.L);c.shape = x;c.position = p.p0 - Vector3(0, 0.55, 0);body.add_child(c)
func inside(w: Vector3) -> bool:
	if br.is_empty():
		if state > 0: return false
		var d: = Vector2(w.x - position.x, w.z - position.z).length();return w.y < h and d < _rad(w.y)
	if absf(w.x - position.x) > br.w * 0.5 or absf(w.z - position.z) > r: return false
	var k: = clampi(int((r - (w.z - position.z)) / parts[0].L), 0, parts.size() - 1);return parts[k].st == 0 and w.y < 0.2 and w.y > -1.7
func _rad(y: float) -> float:
	match t:
		"chimney": return lerpf(r, r * 0.62, y / h)
		"cooling": return r * (0.6 + 0.4 * pow(absf(clampf(1 - y / (h * 0.74), 0, 1)), 1.55))
		"fountain", "gas", "trafo": return r * 0.8
	return r
func top(x: float, z: float) -> float:
	if inside(Vector3(x, - 0.5, z)): return 0.2 if not br.is_empty() else h
	return -99.0
func blast(p: Vector3, r0: float) -> void :
	if br.is_empty():
		if state > 0: return
		var y: = clampf(p.y, 0, h); var d: = maxf(Vector2(p.x - position.x, p.z - position.z).length() - _rad(y), 0.0) + absf(p.y - y); var e: = r0 * exp( - d / (r0 * 1.1)); if e < 0.25: return
		hp -= e
		if t == "tank" and e > 0.8: G.fx.emitter(position + Vector3(0, h * 0.6, 0), 140, 2.6, true)
		if hp <= 0: _kill(p, r0)
		return
	for q in parts:
		if q.st > 0: continue
		var l: Vector3 = p - position - q.p0; var d: = Vector3(maxf(absf(l.x) - br.w / 2, 0), maxf(absf(l.y + 0.6) - 0.8, 0), maxf(absf(l.z) - q.L / 2, 0)).length(); var e: = r0 * exp( - d / (r0 * 0.9)); if e < 0.3: continue
		q.hp -= e * G.rng.randf_range(0.85, 1.2)
		if q.hp <= 0: q.st = 1;busy = true;q.t = G.time + G.rng.randf_range(0, 0.35);q.tw = Vector3(G.rng.randf_range( - 0.22, 0.22), 0, G.rng.randf_range( - 0.16, 0.16)) + Vector3(0.12 * signf(l.z), 0, 0);_col();G.snd.at("collapse_near", to_global(q.p0), 0, G.rng.randf_range(0.8, 1));G.city.shake_at(to_global(q.p0), 0.8)
func _kill(p: Vector3, r0: float) -> void :
	state = 1;_col(); var w: = position
	if whole:
		whole.visible = false;for q in parts: q.n.visible = true
	match t:
		"chimney", "clock", "wtower":
			var dr: = (w - p);dr.y = 0; if dr.length() < 0.5: dr = Vector3(G.rng.randf_range(-1, 1), 0, G.rng.randf_range(-1, 1))
			dr = dr.normalized(); var y0: = 0.0
			if t == "chimney" and p.y > h * 0.3: y0 = floorf(clampf(p.y, 0, h * 0.85) / (h / parts.size())) * (h / parts.size())
			var pv: = Node3D.new();add_child(pv);pv.position.y = y0; var keep: = []
			for q in parts:
				if q.y >= y0 - 0.01: q.n.reparent(pv)
				else: keep.append(q)
			fall = {"pv": pv, "y0": y0, "ax": Vector3.UP.cross(dr).normalized(), "dr": dr, "th": 0.02, "om": 0.03, "H": h - y0};busy = true;G.snd.at("collapse_near", w + Vector3(0, y0, 0), 2, 0.7)
			for i in 6: G.fx.dust(w + Vector3(0, y0 + 2, 0), 2, r * 1.6, 6)
		"cooling": fall = {"sink": 0.0};busy = true;G.snd.at("collapse_near", w, 5, 0.6);G.city.shake_at(w, 1.4)
		"tank":
			var c: = w + Vector3(0, h * 0.5, 0);G.fx.emitter(c, 220, 4.2, true);parts[0].n.scale *= Vector3(1.06, 0.42, 0.97);parts[0].n.rotation = Vector3(0.07, 0, 0.1);parts[0].n.material_override = burnt();G.city.later.append([G.time + 0.35, w + Vector3(1, 0, 1), 5.2])
		"trafo":
			parts[0].n.material_override = burnt();parts[0].n.rotation.z = 0.16;G.fx.emitter(w + Vector3(0, 2, 0), 160, 2.2, true);G.city.blackout(w, 420.0)
			for i in 5: G.debris.shard_burst(w + Vector3(0, 3, 0), Vector3(0, 6, 0), 16, Color(1, 0.8, 0.5, 2.6), 0.06, 14.0)
		"gas": parts[0].n.rotation.z = 0.12;parts[0].n.position.y = -2.2;parts[0].n.material_override = burnt();G.fx.emitter(w + Vector3(0, 1, 0), 200, 3.4, true);G.city.later.append([G.time + 0.5, w + Vector3(3, 0, 0), 4.6])
		"fountain": parts[0].n.scale.y = 0.25;G.rubble.add(w, 9.0)
static var bm: ShaderMaterial
func burnt() -> ShaderMaterial:
	if bm == null: bm = G.city.m_plain.duplicate();bm.set_shader_parameter("tint", Color(0.3, 0.3, 0.3, 0.85))
	return bm
var fall: = {}; var whole: MeshInstance3D
func step(dt: float) -> void :
	if not busy: return
	if not br.is_empty(): _spans(dt);return
	if fall.has("sink"):
		fall.sink += dt * (6 + fall.sink * 1.1); var n: Node3D = parts[0].n;n.position.y = - fall.sink;n.rotation.z = 0.0016 * fall.sink
		if G.rng.randf() < 0.5: G.fx.collapse_dust(position + Vector3(G.rng.randfn(0, r * 0.4), 3, G.rng.randfn(0, r * 0.4)), Vector3(0, 9, 0), 0);G.debris.shard_burst(position + Vector3(0, maxf(h - fall.sink, 4), 0), Vector3(0, 3, 0), 4, Color(0.42, 0.41, 0.38, 0), 0.7, r * 0.9)
		for i in 2: var a: = G.rng.randf() * TAU; var q: = position + Vector3(cos(a) * r, 1, sin(a) * r);G.fx.collapse_dust(q, Vector3(cos(a), 0, sin(a)) * 12, i);G.rubble.add(q - Vector3(cos(a), 0, sin(a)) * G.rng.randf_range(0, 12), 10)
		if fall.sink > h + 4: busy = false;n.visible = false;G.fx.add_haze(position, 1.0)
		return
	var f: = fall;f.om += 9.8 / (f.H * 0.66) * 0.5 * 1.5 * sin(maxf(f.th, 0.02)) * dt;f.th += f.om * dt;f.pv.basis = Basis(f.ax, f.th)
	if G.rng.randf() < dt * 14: G.fx.dust(position + Vector3(0, f.y0, 0), 1, r * 1.5, 4)
	var lim: = PI * 0.5 + asin(clampf(f.y0 / f.H, 0, 0.9)) if f.y0 > 0 else PI * 0.5
	var tip: Vector3 = position + Vector3(0, f.y0, 0) + Basis(f.ax, f.th) * Vector3(0, f.H * 0.72, 0); var bh: = G.city.building_at(Vector3(tip.x, 1, tip.z)) as Building; var gy: float = G.city.top_height(tip.x, tip.z) if bh else G.rubble.height(tip.x, tip.z)
	if not f.has("hit"):
		for s in G.city.structs: if s != self and s.br.is_empty() and s.state == 0 and s.t in ["chimney", "cooling", "tank", "wtower", "clock"]: for q in [0.35, 0.6, 0.85]:
			var w: Vector3 = position + Vector3(0, f.y0, 0) + Basis(f.ax, f.th) * Vector3(0, f.H * q, 0)
			if s.inside(w): f.hit = 1;s.blast(w, 5.0 + f.om * 8.0);G.debris.shard_burst(w, Vector3.ZERO, 40, Color(0.38, 0.36, 0.33, 0), 0.35, 8.0);G.fx.pop(w, 3.0);G.snd.at("debris0", w, 4, 0.6);break
	if f.th >= lim or tip.y < gy + r * 0.6:
		busy = false; var n: = int(f.H / 3.2); var ax: = Basis(f.ax, f.th)
		if t != "chimney": f.pv.visible = false
		else:
			for q in parts: if q.y >= f.y0 - 0.01:
				var hp_: float = h / parts.size(); var c: Vector3 = q.n.global_transform * Vector3(0, hp_ * 0.5, 0);c.y = G.rubble.height(c.x, c.z) + _rad(q.y) * G.rng.randf_range(0.0, 0.45); var bb: = Basis(Vector3.UP, G.rng.randfn(0, 0.1)) * Basis(f.ax, PI / 2 + G.rng.randfn(0, 0.05));q.n.global_transform = Transform3D(bb.scaled_local(Vector3(1.0, 0.86, G.rng.randf_range(0.75, 1))), c - bb.y * hp_ * 0.43);q.n.visible = G.rng.randf() < 0.78
		for i in n:
			var w: Vector3 = position + Vector3(0, f.y0, 0) + ax * Vector3(0, f.H * (i + 0.5) / n, 0); var q: = Vector3(w.x, G.city.top_height(w.x, w.z), w.z); var sp: float = f.om * f.H * (i + 0.5) / n
			for k in 3: G.rubble.add(q + Vector3(G.rng.randfn(0, r * 0.6), 0, G.rng.randfn(0, r * 0.6)), r * (1.1 if t == "chimney" else 2.2))
			G.debris.spawn(q + Vector3(0, 1.4, 0), f.dr * sp * 0.25 + Vector3(0, 2, 0), 2, G.city.blds[0], 1);G.debris.shard_burst(q + Vector3(0, 1, 0), f.dr * sp * 0.3 + Vector3(0, 4, 0), 7, Color(0.33, 0.2, 0.15, 0) if h < 90 else Color(0.38, 0.37, 0.35, 0), 0.3, 6.0)
			G.fx.collapse_dust(q + Vector3(0, 1.5, 0), Vector3(f.ax.x, 0, f.ax.z) * G.rng.randf_range(-13, 13) + f.dr * 3, i)
			var o: = G.city.building_at(q + Vector3(0, 1, 0)) as Building
			if o: for b in o.blast(Vector3(w.x, minf(w.y, q.y), w.z), clampf(sp * 0.12 + r * 0.35, 1.0, 4.0), Vector3.DOWN): pass
			var wt: bool = G.city.is_water(q.x, q.z); if wt and i % 2 == 0: G.fx.splash(q, 3.0)
		G.snd.at("collapse_near", tip, 5, 0.75);G.snd.at("debris0", tip, 3, 0.6);G.city.shake_at(tip, 1.5);G.fx.add_haze(tip, 0.7)
func _spans(dt: float) -> void :
	busy = false
	for q in parts:
		if q.st != 1: continue
		busy = true; if G.time < q.t: continue
		q.v += 9.8 * dt;q.n.position.y -= q.v * dt;q.n.rotation += q.tw * dt * 0.9; var w: Vector3 = to_global(q.n.position)
		if G.rng.randf() < dt * 18: G.debris.shard_burst(w + Vector3(G.rng.randfn(0, br.w * 0.3), 0, G.rng.randfn(0, q.L * 0.35)), Vector3(0, -2, 0), 6, Color(0.36, 0.35, 0.33, 0), 0.28, 4.0)
		var bed: = -5.6 if t != "truss" else -6.6
		if w.y - 0.9 < G.city.WATER and not q.has("spl"):
			q.spl = true;for i in 5: G.fx.splash(Vector3(w.x + G.rng.randfn(0, br.w * 0.35), G.city.WATER, w.z + (i / 4.0 - 0.5) * q.L), 4.5)
			G.snd.at("debris1", w, 5, 0.55);G.city.shake_at(w, 0.7)
		if q.n.position.y < bed: q.n.position.y = bed;q.st = 2
func restore() -> void :
	state = 0;busy = false;fall = {};hp = HP[t]
	if whole: whole.visible = true
	for q in parts:
		if br.is_empty():
			if q.n.get_parent() != self: q.n.reparent(self)
			q.n.transform = Transform3D(Basis.IDENTITY, Vector3(0, q.y, 0));q.n.visible = whole == null; if t != "chimney": q.n.material_override = G.city.m_plain
			if t == "tank": q.n.scale = Vector3(r / 7.5, h / 11.0, r / 7.5)
		else: q.hp = HP[t];q.st = 0;q.v = 0.0;q.erase("spl");q.n.transform = Transform3D(Basis.IDENTITY, q.p0)
	_col()
