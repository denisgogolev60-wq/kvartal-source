class_name Fx extends Node3D
var mm: MultiMesh; var mi: MultiMeshInstance3D; var ptr: = 0; var mat: ShaderMaterial; var lights: Array = []; var flash: = 0.0; var flash_pos: = Vector3.ZERO; var fl: OmniLight3D; var fire_mm: MultiMesh; var fire_mi; var fire_n: = 0
const BOOM: = 0.0;const PUFF: = 0.25;const FIRE: = 0.5;const GLOW: = 0.75;const BURST: = 1.0
func build() -> void :
	mi = MultiMeshInstance3D.new();fire_mi = MultiMeshInstance3D.new();add_child(mi);add_child(fire_mi)
	fl = OmniLight3D.new();fl.omni_range = 160;fl.omni_attenuation = 1.2;fl.light_color = Color(1, 0.72, 0.42);fl.light_energy = 0;fl.shadow_enabled = false;add_child(fl)
	for i in 3: var l: = OmniLight3D.new();l.omni_range = 15;l.light_color = Color(1, 0.55, 0.24);l.light_energy = 0;add_child(l);lights.append(l)
	lamps(false);requality()
var lamp_on: = false
func lamps(_on: bool) -> void :
	var on: = false
	lamp_on = on;fl.visible = on
	for l in lights: l.visible = on
func sprite_test(on: bool) -> void :
	for q in sm_:
		q.multimesh.visible_instance_count = 1 if on else 0
		if on: q.multimesh.set_instance_transform(0, Transform3D(Basis(), G.cam.global_position - G.cam.global_transform.basis.z * 8));q.multimesh.set_instance_color(0, Color.WHITE);q.multimesh.set_instance_custom_data(0, Color(0, 0.2, 0.2, 0))
var tried: = false
func requality() -> void :
	mat = ShaderMaterial.new(); var s: = Shader.new(); var c: String = load("res://shaders/puff.gdshader").code
	if G.q("soft"): c = c.replace("shader_type spatial;", "shader_type spatial;\n#define SOFT")
	s.code = c;mat.shader = s
	for t in ["boom", "puff", "fire", "burst"]: mat.set_shader_parameter(t + "_t", load("res://assets/vfx/%s.png" % t))
	mat.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"))
	mm = _mm(G.q("puffs"));mi.multimesh = mm;fire_mm = _mm(96);fire_mi.multimesh = fire_mm;fire_mm.visible_instance_count = 0;ptr = 0
	for m in [mi, fire_mi]: m.material_override = mat;m.custom_aabb = AABB(Vector3(-9500, -50, -9500), Vector3(19000, 9500, 19000));m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.sorting_offset = 5
	if smi == null: smi = MultiMeshInstance3D.new();add_child(smi);smi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;smi.custom_aabb = mi.custom_aabb;smi.sorting_offset = 4
	var sm: = ShaderMaterial.new();sm.shader = load("res://shaders/streak.gdshader");sm.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"));smi.material_override = sm
	smm = MultiMesh.new();smm.transform_format = MultiMesh.TRANSFORM_3D;smm.use_colors = true;smm.use_custom_data = true;smm.mesh = _strip(14);smm.instance_count = [90, 150, 240][G.ql];smi.multimesh = smm;sptr = 0
	for i in smm.instance_count: smm.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3.ZERO, Vector3(-1000000.0, -1000000.0, 0.1)), Vector3.ZERO))
	if kmi == null: kmi = MultiMeshInstance3D.new();add_child(kmi);kmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;kmi.custom_aabb = mi.custom_aabb;kmi.sorting_offset = 6
	var km: = ShaderMaterial.new();km.shader = load("res://shaders/spark.gdshader");kmi.material_override = km
	kmm = _mm([260, 520, 900][G.ql]);kmi.multimesh = kmm;kptr = 0;drips.clear();jobs.clear()
	_build_blast();_build_safe();set_safe(safe)
var kmi: MultiMeshInstance3D; var kmm: MultiMesh; var kptr: = 0; var drips: = []; var jobs: = []
func sparks(p: Vector3, v: Vector3, n: int, spread: float, life: float, w: float, kind: = 0, drag: = 0.9) -> void :
	if safe: return
	var gy: float = G.rubble.height(p.x, p.z) + 0.05;n = maxi(1, int(n * [0.5, 0.8, 1.0][G.ql]))
	for i in n:
		var d: = rv(1.0).normalized() * spread * G.rng.randf_range(0.25, 1.0); if p.y < gy + 2.0: d.y = absf(d.y)
		kmm.set_instance_transform(kptr, Transform3D(Basis(v * G.rng.randf_range(0.5, 1.2) + d, Vector3(G.time, gy, life * G.rng.randf_range(0.35, 1.0)), Vector3(w * G.rng.randf_range(0.6, 1.3), kind, drag)), p + rv(0.25)));kmm.set_instance_custom_data(kptr, Color(G.rng.randf(), G.rng.randf(), 0, 0));kptr = (kptr + 1) % kmm.instance_count
func drip(p: Vector3, sec: float) -> void :
	if drips.size() > 22: drips.pop_front()
	drips.append({"p": p, "e": G.time + sec, "n": G.rng.randf_range(0.2, 0.9), "d": sec})
func jet(p: Vector3, o: Vector3, s: float) -> void :
	puff(PUFF, p, o * G.rng.randf_range(11, 20) * s + Vector3(0, G.rng.randf_range(-1.5, 1.0), 0), 1.0 * s, 6.5 * s, G.rng.randf_range(3.5, 7.5), DUST * G.rng.randf_range(0.8, 1.08), 0.9, 0, 2.3, -0.15)
	puff(PUFF, p + o * 1.5, o * G.rng.randf_range(4, 9) * s, 1.8 * s, 9.0 * s, G.rng.randf_range(6, 12), DUST * G.rng.randf_range(0.78, 1.0), 0.6, 0, 1.3, -0.25, 0.08)
func surge(c: Vector3, r: float, k: float) -> void :
	var n: = int([9, 14, 20][G.ql] * clampf(k, 0.35, 1.2)); var ph: = G.rng.randf() * TAU
	for w in 2: for i in n:
		var a: = ph + TAU * (i + G.rng.randf() * 0.8) / n; var d: = Vector3(cos(a), 0, sin(a)); var q: = c + d * r * G.rng.randf_range(0.7, 1.1);q.y = G.rubble.height(q.x, q.z) + 1.2 + w * 2.5; var z: = G.rng.randf_range(0.75, 1.3) * (0.7 + 0.5 * k)
		puff(PUFF, q, d * G.rng.randf_range(13, 24) * (0.65 + 0.4 * k) * (1.0 - w * 0.35) + Vector3(0, G.rng.randf_range(0.2, 1.6 + w * 3.0), 0), 3.0 * z, (15.0 + w * 5.0) * z, G.rng.randf_range(12, 24), DUST * G.rng.randf_range(0.8, 1.06), 0.88, 0, 0.75, 0.12 + w * 0.3, w * 0.35 + G.rng.randf() * 0.2)
func _drip_step(dt: float) -> void :
	for q in drips.duplicate():
		if G.time > q.e: drips.erase(q);continue
		q.n -= dt; if q.n > 0: continue
		var f: float = (q.e - G.time) / q.d;q.n = G.rng.randf_range(0.12, 0.5) / maxf(f, 0.25); var p: Vector3 = q.p + rv(0.8)
		G.debris.shard_burst(p, Vector3(0, -1.0, 0), 2 + int(3 * f), Color(0.36, 0.345, 0.32, 0), 0.14 + 0.1 * f, 1.0); if G.rng.randf() < 0.6: puff(PUFF, p, Vector3(0, -3.0, 0), 0.5, 2.6, 2.8, DUST * 0.95, 0.42 * f + 0.12, 0, 0.6, -1.2)
		if G.rng.randf() < 0.07: sparks(p, Vector3(0, -1, 0), 14, 5.0, 0.9, 0.018, 2, 0.6);puff(GLOW, p, Vector3.ZERO, 1.2, 2.4, 0.09, Color(0.6, 0.8, 1.0), 1, 1.8)
	for j in jobs.duplicate(): if G.time >= j[0]: jobs.erase(j);j[1].call()
var smi: MultiMeshInstance3D; var smm: MultiMesh; var sptr: = 0
func _strip(n: int) -> ArrayMesh:
	var v: = PackedVector3Array(); var u: = PackedVector2Array(); var ix: = PackedInt32Array()
	for i in n + 1: for j in 2: v.append(Vector3(i, j, 0));u.append(Vector2(float(i) / n, j))
	for i in n: var a: = i * 2;ix.append_array([a, a + 1, a + 3, a, a + 3, a + 2])
	var A: = [];A.resize(Mesh.ARRAY_MAX);A[Mesh.ARRAY_VERTEX] = v;A[Mesh.ARRAY_TEX_UV] = u;A[Mesh.ARRAY_INDEX] = ix; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);return m

func streak(d: Dictionary, p: Vector3, w: float, col: Color, life: float, seg: = 70.0) -> void :
	if d.is_empty() or d.mm != smm: d.merge({"a": p, "t": G.time, "d": 0.0, "i": sptr, "s": G.rng.randf(), "mm": smm}, true);sptr = (sptr + 1) % smm.instance_count
	var L: float = p.distance_to(d.a)
	smm.set_instance_transform(d.i, Transform3D(Basis(d.a, p, Vector3(d.t, G.time, life)), Vector3(d.d, w, 0)));smm.set_instance_color(d.i, col);smm.set_instance_custom_data(d.i, Color(d.s, 0, 0, 0))
	if L > seg: d.a = p;d.t = G.time;d.d += L;d.i = sptr;sptr = (sptr + 1) % smm.instance_count
func _mm(n: int) -> MultiMesh:
	var m: = MultiMesh.new();m.transform_format = MultiMesh.TRANSFORM_3D;m.use_colors = true;m.use_custom_data = true; var q: = QuadMesh.new();q.size = Vector2.ONE;m.mesh = q;m.instance_count = n
	for i in n: m.set_instance_transform(i, Transform3D(Basis(Vector3.ZERO, Vector3(0, 0, 0.01), Vector3(-1000000.0, 1, 0)), Vector3.ZERO))
	return m
func puff(type: float, p: Vector3, v: Vector3, s0: float, s1: float, life: float, col: Color, dens: = 1.0, heat: = 0.0, drag: = 1.0, buoy: = 0.0, delay: = 0.0) -> void :
	mm.set_instance_transform(ptr, Transform3D(Basis(v, Vector3(s0, s1, life), Vector3(G.time + delay, drag, buoy)), p));col.a = type;mm.set_instance_color(ptr, col);mm.set_instance_custom_data(ptr, Color(G.rng.randf(), dens, heat, lean if type == BURST else G.rubble.height(p.x, p.z)));ptr = (ptr + 1) % mm.instance_count
	if safe: rec[rp] = [type, p, v, s0, s1, life, col, dens, heat, drag, buoy, G.time + delay, G.rng.randf() * TAU];rp = (rp + 1) % rec.size()
var lean: = 0.0
func rv(s: float) -> Vector3: return Vector3(G.rng.randfn(0, 1), G.rng.randfn(0, 1), G.rng.randfn(0, 1)) * s
const DUST: = Color(0.6, 0.565, 0.51);const SMOKE: = Color(0.085, 0.08, 0.077)
func dust(p: Vector3, n: int, size: float, sp: float) -> void :
	for i in n: puff(PUFF, p + rv(size * 0.25), rv(sp) * Vector3(1, 0.4, 1) + Vector3(0, 0.4, 0), size * 0.5, size * 1.9, G.rng.randf_range(3, 6.5), DUST * G.rng.randf_range(0.8, 1.1), 0.55, 0, 1.1, - 0.05)
func collapse_dust(p: Vector3, v: Vector3, k: int) -> void :
	var s: = G.rng.randf_range(7, 11);puff(PUFF, p, v + Vector3(0, G.rng.randf_range(0.5, 3.5), 0), s * 0.6, s * 3.4, G.rng.randf_range(13, 24), DUST * G.rng.randf_range(0.82, 1.08), 0.92, 0, 0.55, 0.25)
	if k % 2 == 0: puff(PUFF, p + Vector3(0, 4, 0), Vector3(v.x * 0.3, G.rng.randf_range(3, 7), v.z * 0.3), s, s * 3.8, G.rng.randf_range(18, 30), DUST * 0.95, 0.75, 0, 0.4, 0.5)
var wave_p: = Vector3.ZERO; var wave_t: = -10.0; var wave_r: = 0.0; var emit: = []; var haze: = []; var hz: = 0.0
func emitter(p: Vector3, sec: float, s: float, fire: bool) -> void :
	if emit.size() >= 20: emit.pop_front()
	emit.append({"p": p, "t": G.time, "e": G.time + sec, "s": s, "f": fire, "n": 0.0})

func explosion(p: Vector3, r0: float, ground: bool, dirv: Vector3, th: = false, wall: = Vector3.ZERO, wet: = false) -> void :
	if not tried: tried = true;G.main.mark_play("sprites" if safe else "fx", 4.0)
	var R: = r0; var rg: = G.rng; var lq: float = [0.55, 0.8, 1.0][G.ql]; var gy: float = G.rubble.height(p.x, p.z)
	if R > 1.2 or flash < 0.2: flash = 1.0 if R > 1.2 else 0.5;flash_pos = p;fl.position = p + Vector3(0, 2, 0) - dirv * 2 + wall * 3;fl.omni_range = 70 + R * 34;fl_e = clampf(10 + R * 3.0, 14, 42)
	if R > 1.3: wave_p = p;wave_t = G.time;wave_r = R
	if R < 1.3:
		puff(GLOW, p, Vector3.ZERO, R * 5, R * 9, 0.09, Color(1, 0.8, 0.5), 1, 1.6)
		puff(BOOM, p, Vector3.ZERO, R * 1.4, R * 4.2, 0.9, Color(0.24, 0.22, 0.2), 1, 1.7, 2, 0.6)
		for i in 3: puff(PUFF, p + rv(0.4), rv(R) * 2 + Vector3(0, R * 1.8, 0), R * 0.7, R * 4.0, rg.randf_range(3, 6), Color(0.27, 0.25, 0.22), 0.85, 0, 1.8, 0.2)
		G.debris.shard_burst(p, - dirv * R * 2, 6, Color(0.9, 0.45, 0.15, 2.0), 0.05, R * 10.0);sparks(p, - dirv * R * 5.0 + wall * R * 6.0, 46, R * 24.0, 0.9, 0.022, 0, 1.6);sparks(p, dirv * R * 9.0, 14, R * 5.0, 0.35, 0.05, 0, 2.5);G.debris.shard_burst(p, - dirv * R * 4 + wall * R * 5, 14, Color(0.33, 0.32, 0.3, 0), 0.1, R * 6.0);return
	if wet: fl_e *= 0.25;_water(Vector3(p.x, G.city.WATER, p.z), R);return
	_blast(p, R * (1.25 if th else 1.0), gy, clampf(1.25 - (p.y - gy) / (R * 7.0), 0, 1))

	var dc: = Color(0.3, 0.255, 0.2) if ground else DUST * 0.92
	for i in (3 if ground else 2):
		lean = rg.randf_range( - 0.28, 0.28); var q: = Vector3(p.x, gy - 0.2, p.z) if ground else p + wall * R * 0.5 - Vector3(0, R * 0.8, 0)
		puff(BURST, q + Vector3(rg.randfn(0, 0.4), 0, rg.randfn(0, 0.4)) * R * 0.4, wall * R * 0.8, R * 2.0, R * ([9.5, 7.5, 6.0][i] if ground else [7.0, 5.5][i]), rg.randf_range(3.4, 5.0) + R * 0.25, dc * rg.randf_range(0.85, 1.15), 0.97, 0.35, 1.5, - 0.05, (0.03 if ground else 0.1) + i * 0.04)
	lean = 0.0

	puff(GLOW, p + wall * R * 0.4, Vector3.ZERO, R * 9, R * 16, 0.1, Color(1, 0.93, 0.8), 1, 3.4)
	puff(GLOW, p + wall * R * 0.4, Vector3.ZERO, R * 7, R * 11, 0.75 if not th else 1.8, Color(1, 0.5, 0.16), 1, 0.85)

	var hd: = 0.13 if th else 0.0
	if th: for i in 12: var a: = TAU * i / 12.0; var d: = Vector3(cos(a), rg.randf_range(0.0, 0.5), sin(a));puff(PUFF, p + wall * R * 0.5, d * R * 13.0, R * 0.6, R * 2.6, 0.42, Color(0.72, 0.7, 0.66), 0.8, 0.0, 5.0, 0.0)
	sparks(p + wall * R * 0.5, wall * R * 5.0 - dirv * R * 2.0, int(60 + R * 14), R * 9.0, 1.5 + R * 0.12, 0.03 + R * 0.004, 0, 0.75)
	sparks(p + wall * R * 0.5, wall * R * 3.0, int(26 + R * 5), R * 26.0, 0.28, 0.05 + R * 0.007, 0, 3.0)
	var em_: = int((26 + R * 9) * (1.7 if th else 1.0));jobs.append([G.time + 0.55, func(): sparks(p + Vector3(0, R * 1.2, 0) + wall * R, Vector3(0, R * 0.55, 0), em_, R * 1.9, 8.0, 0.035 + R * 0.002, 1, 0.8)])
	if R > 3.0: for i in int(2 + R * 0.35):
		var a: = rg.randf() * TAU; var d: = Vector3(cos(a), 0, sin(a)) * R * rg.randf_range(1.6, 4.2) + wall * R * 1.5; var e: = Vector3(p.x + d.x, 0, p.z + d.z); var s_: = rg.randf_range(0.35, 0.85); var u_: = rg.randf_range(9, 26)
		jobs.append([G.time + rg.randf_range(0.9, 1.7), func(): e.y = G.rubble.height(e.x, e.z); if not G.city.is_water(e.x, e.z) and G.city.top_height(e.x, e.z) < e.y + 1.5: emitter(e, u_, s_, true)])
	var fs: = 1.35 if th else 1.0; var c0: = p + wall * R * 0.9
	puff(BOOM, c0, wall * R * 2.2, R * 2.2 * fs, R * 6.6 * fs, (1.9 + R * 0.13) * (1.5 if th else 1.0), Color(0.21, 0.19, 0.18), 1, 2.1 if not th else 2.8, 2.4, 0.9, hd)
	for i in int((5 + R * 0.6) * lq * fs) + 2:
		var d: = rv(1.0).normalized();d.y = absf(d.y) * 0.85;d = (d + wall * 0.8 - dirv * 0.3).normalized()
		puff(BOOM, c0 + d * R * 0.7, d * R * rg.randf_range(3.0, 6.5), R * 1.1, R * rg.randf_range(2.8, 4.6) * fs, (rg.randf_range(1.1, 2.0) + R * 0.1) * (1.5 if th else 1.0), Color(0.2, 0.185, 0.175) * rg.randf_range(0.8, 1.2), 1, rg.randf_range(1.3, 2.0) * (1.3 if th else 1.0), 2.8, 1.2, hd + rg.randf_range(0, 0.05))
	for i in int((7 + R * 0.8) * lq):
		var d: = rv(1.0).normalized();d.y = absf(d.y) * 0.7 + 0.1;d = (d + wall * 0.9).normalized(); var z_: = rg.randf_range(4.0, 7.6)
		for j in 3: puff(BOOM, c0 + d * R * (1.0 + j * 0.25), d * R * (z_ + j * 1.9), R * 0.5, R * (1.75 - j * 0.42) * fs, (0.7 - j * 0.12 + R * 0.04), Color(0.17, 0.16, 0.15), 1, 1.7, 3.4, 0.9, hd + j * 0.015)

	if wall != Vector3.ZERO:
		var sd: = wall.cross(Vector3.UP).normalized()
		for i in int((7 + R * 1.6) * lq):
			var d: = (wall * rg.randf_range(0.5, 1.6) + sd * rg.randfn(0, 0.8) + Vector3(0, rg.randfn(0.1, 0.5), 0));puff(PUFF, p + wall * R * 0.6 + sd * rg.randfn(0, R * 0.6) + Vector3(0, rg.randfn(0, R * 0.5), 0), d * R * rg.randf_range(2.5, 6.0), R * 0.55, R * rg.randf_range(3.0, 5.0), rg.randf_range(7, 14), DUST * rg.randf_range(0.72, 1.02), 0.85, 0, 1.6, 0.05)

	for i in int((6 + R * 1.3) * lq): puff(PUFF, c0 + rv(R * 0.6) + Vector3(0, R * 0.6, 0), Vector3(0, R * rg.randf_range(0.5, 1.35), 0) + rv(R * 0.35), R * 1.1, R * rg.randf_range(4.2, 7.0), rg.randf_range(11, 20) + R * 0.8, SMOKE.lerp(DUST if not ground else dc, rg.randf_range(0.05, 0.4) if th else rg.randf_range(0.18, 0.75)), 0.95, 0, 0.55, 1.1, rg.randf_range(0.25, 0.9))
	if R > 4.5:
		for i in int(9 * lq): var a: = TAU * i / 9.0 + rg.randf();puff(PUFF, c0 + Vector3(cos(a) * R * 1.1, R * 2.4, sin(a) * R * 1.1), Vector3(cos(a) * R * 0.4, R * rg.randf_range(1.0, 1.5), sin(a) * R * 0.4), R * 1.5, R * rg.randf_range(5.0, 7.5), rg.randf_range(18, 32), SMOKE.lerp(DUST, rg.randf_range(0.05, 0.3) if th else rg.randf_range(0.15, 0.55)), 0.95, 0.0, 0.35, 1.7, rg.randf_range(0.6, 1.2))

	for i in int(20 + R * 7):
		var d: = (rv(1).normalized() + wall * 0.7);d.y = absf(d.y);G.debris.shard_burst(p + wall * R * 0.5, (d - dirv * 0.5) * R * rg.randf_range(3.0, 9.0), 1, Color(0.16, 0.15, 0.14, 0), 0.11 + R * 0.026, 1.0)
	for i in int((14 + R * 4) * (1.8 if th else 1.0)):
		var d: = (rv(1).normalized() + wall * 0.6);d.y = absf(d.y) * 1.2;G.debris.shard_burst(p + wall * R * 0.5, (d - dirv * 0.4) * R * rg.randf_range(3.5, 11), 1, Color(1, 0.5, 0.18, rg.randf_range(1.9, 3.2)), 0.08 + R * 0.01, 1.5)
	for i in int(clampf(R * 1.3, 3, 10) * lq):
		var d: = rv(1).normalized();d.y = absf(d.y) + 0.35;d = (d + wall * 0.7).normalized(); var k: = {};tr_.append({"p": p + d * R, "v": d * R * rg.randf_range(4.5, 8.0), "t": rg.randf_range(0.5, 1.5), "k": k, "w": R * rg.randf_range(0.03, 0.07), "n": 0.0})
	if R > 4.0: emitter(Vector3(p.x, maxf(p.y, 1), p.z), 35 + R * 5, R * 0.6, false)
	add_haze(p, R * 0.13)

	for i in int((6 + R * 0.7) * lq): var a: = TAU * i / (6.0 + R * 0.7) + rg.randf() * 0.5; var d: = Vector3(cos(a), 0, sin(a));puff(PUFF, Vector3(p.x, gy + R * 0.35, p.z) + d * R * rg.randf_range(1.0, 2.2), d * R * rg.randf_range(1.6, 3.2) + Vector3(0, 0.3, 0), R * 0.8, R * rg.randf_range(3.2, 5.0), rg.randf_range(12, 22), (DUST if not ground else DUST.lerp(dc, 0.4)) * rg.randf_range(0.8, 1.05), 0.62 * clampf(1.4 - (p.y - gy) / (R * 5), 0.15, 1), 0, 0.55, 0.06, rg.randf_range(0.15, 0.5))
	if wall != Vector3.ZERO: G.debris.flutter(p + wall * R * 0.5, wall * R * 2.2 + Vector3(0, R * 1.6, 0), int((16 + R * 5) * lq), R * 2.0, Color(0.72, 0.71, 0.67), 0.17)
	elif ground: G.debris.flutter(p + Vector3(0, R * 0.6, 0), Vector3(0, R * 3.0, 0), int((10 + R * 4) * lq), R * 2.6, Color(0.16, 0.19, 0.07), 0.1)
	for i in int((8 + R * 2.0) * lq): var d: = rv(1).normalized();d.y = absf(d.y) + 0.5;G.debris.shard_burst(p + wall * R * 0.4, d * R * rg.randf_range(1.8, 3.6), 1, Color(1, 0.5, 0.18, 3.3), 0.05 + R * 0.004, R * 0.4)
var tr_: = []; var fl_e: = 14.0
func _trails(dt: float) -> void :
	for q in tr_.duplicate():
		q.t -= dt;q.v.y -= 9.8 * dt;q.v *= 1.0 - dt * 0.55;q.p += q.v * dt
		if q.t <= 0 or q.p.y < G.rubble.height(q.p.x, q.p.z) + 0.1: tr_.erase(q);continue
		streak(q.k, q.p, q.w, Color(0.3, 0.28, 0.26, 0.5 * clampf(q.t * 1.6, 0, 1)), 3.4, 5.0);q.n -= dt
		if q.n <= 0: q.n = 0.03;sparks(q.p, q.v * 0.85, 2, 1.2, 0.55, 0.05 + q.w * 0.12)

var bmm: MultiMesh; var bmi: MultiMeshInstance3D; var bptr: = 0
func _build_blast() -> void :
	if bmi: bmi.queue_free()
	var v: = PackedVector3Array(); var n: = PackedVector3Array(); var u: = PackedVector2Array(); var u2: = PackedVector2Array(); var ix: = PackedInt32Array(); var N: int = [48, 72, 96][G.ql]; var M: = 5
	for i in N + 1: for j in M + 1: v.append(Vector3.ZERO);n.append(Vector3.UP);u.append(Vector2(float(i) / N, float(j) / M));u2.append(Vector2(0, 0))
	for i in N: for j in M: var a: = i * (M + 1) + j; var b: = a + M + 1;ix.append_array([a, b, b + 1, a, b + 1, a + 1])
	var o: = v.size(); var P: = 44; var Q: = 14
	for i in P + 1: for j in Q + 1: var a: = TAU * i / P; var e: = lerpf( - 0.35, PI / 2, float(j) / Q); var d: = Vector3(cos(a) * cos(e), sin(e), sin(a) * cos(e));v.append(d);n.append(d);u.append(Vector2(float(i) / P, float(j) / Q));u2.append(Vector2(1, 0))
	for i in P: for j in Q: var a: = o + i * (Q + 1) + j; var b: = a + Q + 1;ix.append_array([a, b, b + 1, a, b + 1, a + 1])
	var A: = [];A.resize(Mesh.ARRAY_MAX);A[Mesh.ARRAY_VERTEX] = v;A[Mesh.ARRAY_NORMAL] = n;A[Mesh.ARRAY_TEX_UV] = u;A[Mesh.ARRAY_TEX_UV2] = u2;A[Mesh.ARRAY_INDEX] = ix; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
	bmm = MultiMesh.new();bmm.transform_format = MultiMesh.TRANSFORM_3D;bmm.mesh = m;bmm.instance_count = 6;bptr = 0
	for i in 6: bmm.set_instance_transform(i, Transform3D(Basis(Vector3(-1000000.0, 1, 0), Vector3.ZERO, Vector3.ZERO), Vector3.ZERO))
	bmi = MultiMeshInstance3D.new();bmi.multimesh = bmm;bmi.custom_aabb = mi.custom_aabb;bmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;bmi.sorting_offset = 3
	var sm: = ShaderMaterial.new();sm.shader = load("res://shaders/blast.gdshader");sm.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"));bmi.material_override = sm;bmi.visible = not safe;add_child(bmi)
func _blast(p: Vector3, R: float, gy: float, ks: float) -> void :
	if R < 1.8: ks *= 0.6
	bmm.set_instance_transform(bptr, Transform3D(Basis(Vector3(G.time, R, gy), Vector3(ks, 0, 0), Vector3.ZERO), p));bptr = (bptr + 1) % 6
	if not safe and ks > 0.12 and R > 1.3:
		var wt: = gy < -3.0 and G.city.umap == null; if wt: ks *= 0.55
		var n: int = int([9, 14, 20][G.ql] * clampf(R / 6.0, 0.6, 1.2)); var ph: = G.rng.randf() * TAU
		for i in n: var a: = ph + TAU * (i + G.rng.randf() * 0.7) / n; var d: = Vector3(cos(a), 0, sin(a)); var z: = G.rng.randf_range(0.75, 1.25);puff(PUFF, Vector3(p.x, gy + R * 0.3 * z, p.z) + d * R * 1.4, d * R * 27.0 * ks * G.rng.randf_range(0.86, 1.0), R * 0.55 * z, R * 3.0 * z * sqrt(ks), G.rng.randf_range(4.0, 7.0), (SPRAY if wt else DUST) * G.rng.randf_range(0.85, 1.05), 0.72 * sqrt(ks), 0, 2.1, 0.1)
	if safe: for i in 14: var a: = TAU * (i + G.rng.randf()) / 14; var d: = Vector3(cos(a), 0.02, sin(a));puff(PUFF, Vector3(p.x, gy + 1, p.z) + d * R * 1.6, d * R * 14 * ks, R * 0.4, R * 2.2, 3.5, DUST, 0.6 * ks, 0, 1.9, 0.12)

var safe: = false; var rec: = []; var rp: = 0; var sm_: = []
func _build_safe() -> void :
	for q in sm_: q.queue_free()
	sm_.clear();rec.clear();rec.resize([110, 150, 190][G.ql]);rp = 0
	for t in ["boom", "puff"]:
		var m: = StandardMaterial3D.new();m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED;m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA;m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES;m.billboard_keep_scale = true;m.particles_anim_h_frames = 8;m.particles_anim_v_frames = 8;m.vertex_color_use_as_albedo = true;m.albedo_texture = load("res://assets/vfx/safe_%s.png" % t);m.cull_mode = BaseMaterial3D.CULL_DISABLED;m.disable_receive_shadows = true
		var x: = MultiMeshInstance3D.new();x.multimesh = _mm(rec.size());x.multimesh.visible_instance_count = 0;x.material_override = m;x.custom_aabb = mi.custom_aabb;x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;x.sorting_offset = 5;add_child(x);sm_.append(x)
func set_safe(on: bool) -> void :
	safe = on;mi.visible = not on;fire_mi.visible = not on;smi.visible = not on;kmi.visible = not on;bmi.visible = not on
	for q in sm_: q.visible = on and not G.main.cfg.bad.has("sprites")
func _safe_step() -> void :
	var n: = [0, 0]; var t: Dictionary = G.city.TOD[G.city.tod]; var lit: Vector3 = (t.gs * 0.55 + t.ga * 0.6) * 1.5
	var L: = []; var cp: Vector3 = G.cam.global_position
	for q in rec:
		if q == null: continue
		var age: float = G.time - q[11]; if age < 0 or age >= q[5]: continue
		var s: float = (1.0 - exp( - q[9] * age)) / q[9]; var k: float = age / q[5]; var p: Vector3 = q[1] + q[2] * s + G.wind * maxf(age - 0.4, 0) * minf(age * 0.15, 1);p.y += q[10] * age * (1 - 0.35 * k);L.append([cp.distance_squared_to(p), q, k, p])
	L.sort_custom( func(a, b): return a[0] > b[0])
	for e in L:
		var q: Array = e[1]; var k: float = e[2]; var i: = 0 if q[0] == BOOM or q[0] == GLOW else 1; var f: = 1.0 - pow(1.0 - k, 5.0 if i == 0 or q[0] == BURST else 2.4); var z: float = lerpf(q[3], q[4], f); var m: MultiMesh = sm_[i].multimesh
		var c: Color = q[6]; if i == 1: c = Color(c.r * lit.x, c.g * lit.y, c.b * lit.z)
		else: c = Color(1, 1, 1)
		c.a = clampf(q[7], 0, 1) * (1.0 - k);m.set_instance_transform(n[i], Transform3D(Basis(Vector3(0, 0, 1), q[12]) * Basis().scaled(Vector3(z, z, z)), e[3]));m.set_instance_color(n[i], c);m.set_instance_custom_data(n[i], Color(0, k * 0.999, pow(k, 0.6) * 0.999, 0));n[i] += 1
	for f in fire_n:
		if n[0] >= rec.size(): break
		var x: = fire_mm.get_instance_transform(f); var z: float = x.basis.y.x; var k: = fmod(G.time * 0.9 + f * 0.37, 1.0);sm_[0].multimesh.set_instance_transform(n[0], Transform3D(Basis().scaled(Vector3(z, z, z)), x.origin + Vector3(0, z * 0.3 + k, 0)));sm_[0].multimesh.set_instance_color(n[0], Color(1, 1, 1, 0.9 * (1 - k)));sm_[0].multimesh.set_instance_custom_data(n[0], Color(0, k, k * 0.35, 0));n[0] += 1
	for i in 2: sm_[i].multimesh.visible_instance_count = n[i]
func self_test() -> bool:
	if DisplayServer.get_name() == "headless": return true
	var sv: = SubViewport.new();sv.size = Vector2i(64, 64);sv.own_world_3d = true;sv.transparent_bg = true;sv.render_target_update_mode = SubViewport.UPDATE_ALWAYS;add_child(sv)
	var c: = Camera3D.new();c.position = Vector3(0, 50, 6);sv.add_child(c);c.current = true
	var x: = MultiMeshInstance3D.new();x.multimesh = _mm(1);x.material_override = mat;x.custom_aabb = AABB(Vector3(-50, -50, -50), Vector3(100, 200, 100));sv.add_child(x)
	x.multimesh.set_instance_transform(0, Transform3D(Basis(Vector3.ZERO, Vector3(9, 10, 2), Vector3(G.time - 0.3, 1, 0)), Vector3(0, 50, 0)));x.multimesh.set_instance_color(0, Color(0.3, 0.3, 0.3, BOOM));x.multimesh.set_instance_custom_data(0, Color(0.4, 1, 2, 0))
	RenderingServer.global_shader_parameter_set("g_time", G.time)
	for i in 4: await RenderingServer.frame_post_draw
	var im: = sv.get_texture().get_image();sv.queue_free(); if im == null or im.is_empty(): return true
	im.convert(Image.FORMAT_RGBA8); if G.main.test: im.save_png("user://st.png")
	var hit: = 0
	for yy in 16: for xx in 16: var q: = im.get_pixel(xx * 4 + 2, yy * 4 + 2); if q.a > 0.25 or q.r + q.g > 0.35: hit += 1
	test_hits = hit;return hit >= 12
var test_hits: = -1
func add_haze(p: Vector3, a: float) -> void :
	if haze.size() > 24: haze.pop_front()
	haze.append([Vector3(p.x, 0, p.z), a, G.time])
func _haze(cp: Vector3) -> void :
	var h: = 0.0
	for q in haze.duplicate():
		var age: float = G.time - q[2]; if age > 70: haze.erase(q);continue
		var c: Vector3 = q[0] + G.wind * age * 0.45; var r: = 22.0 + age * 1.6; var dd: = Vector2(cp.x - c.x, cp.z - c.z).length()
		h += q[1] * smoothstep(0.0, 3.5, age) * exp( - age / 24.0) * exp( - dd * dd / (r * r * 2.0)) * clampf(1.35 - cp.y / 34.0, 0, 1)
	h = minf(h, 1.3);hz = lerpf(hz, h, 0.06); var c2: = G.city as City; if c2.env == null: return
	var ha: = smoothstep(70.0, 800.0, cp.y); var t: Dictionary = c2.TOD[c2.tod]; var e: Environment = c2.env.environment; var fd: float = t.fd * lerpf(1.0, 0.13, ha) + hz * 0.021; if absf(e.fog_density - fd) < fd * 0.01: return
	var col: Color = t.fog;col = col.lerp(col * Color(0.6, 0.63, 0.68), ha);col = col.lerp(Color(0.5, 0.47, 0.43) * (t.gs.x * 0.35 + 0.65), clampf(hz * 1.3, 0, 0.85));e.fog_density = fd;e.fog_light_color = col;e.fog_sky_affect = 0.12 + minf(hz, 0.8) * 0.9;RenderingServer.global_shader_parameter_set("g_fog", Vector4(col.r, col.g, col.b, fd))
var smoke_t: = 0.0; var settle_: = []
func _glow() -> void :
	var w: = fl_e * 0.2 * flash * flash * (1.0 + 0.25 * sin(G.time * 47.0) * sin(G.time * 31.0)); if flash <= 0.35: w = fl_e * 0.3 * flash * (1.0 + 0.3 * sin(G.time * 19.0) * sin(G.time * 13.3)) * 0.5
	var p: = flash_pos + Vector3(0, 2.0 + (1.0 - flash) * wave_r * 1.6, 0)
	if w < 0.05 and fire_n > 0:
		var bd: = 1000000000.0; var cp: Vector3 = G.cam.global_position
		for e in emit: if e.f and e.p.distance_squared_to(cp) < bd: bd = e.p.distance_squared_to(cp);p = e.p + Vector3(0, 2.5, 0)
		for b in G.city.burning: if b.fires.size() > 0 and b.center.distance_squared_to(cp) < bd: bd = b.center.distance_squared_to(cp); var c: int = b.fires.keys()[0]; var l: Vector3 = b.cpos(c);l.z = b.nz * b.bd + 3.0 if (b.inv * cp).z > 0 else -3.0;p = b.transform * l
		if bd < 160000.0: w = (0.35 + G.night * 1.3) * (0.8 + 0.3 * sin(G.time * 13.0) * sin(G.time * 7.7) + 0.12 * sin(G.time * 23.0))
	if tn_ > 0.0 and tw_ > w: w = tw_;p = tq_
	tn_ = 0.0
	RenderingServer.global_shader_parameter_set("g_flash", Vector4(p.x, p.y, p.z, w))
var tq_: = Vector3.ZERO; var tw_: = 0.0; var tn_: = 0.0
func torch(p: Vector3, w: float) -> void :
	var d: float = w / (1.0 + p.distance_squared_to(G.cam.global_position) * 2e-05); if d > tn_: tn_ = d;tq_ = p;tw_ = w
func ignite(p: Vector3, u: Vector3, s: float, gy: float) -> void :
	puff(GLOW, p + u * s, Vector3.ZERO, s * 5.0, s * 11.0, 0.16, Color(1, 0.86, 0.62), 1, 1.9);puff(BOOM, p + u * s, u * 9.0 * s, s * 0.8, s * 2.6, 0.4, Color(0.5, 0.48, 0.45), 0.8, 1.6, 3.0, 0.5)
	for i in 6: puff(PUFF, p + u * s + rv(s * 0.3), u * G.rng.randf_range(3, 13) * s + rv(2.0 * s), s * 0.9, s * G.rng.randf_range(3.5, 5.5), G.rng.randf_range(4, 8), Color(0.7, 0.68, 0.65) * G.rng.randf_range(0.85, 1.05), 0.9, 0, 1.6, 0.25)
	G.debris.shard_burst(p, u * 14.0 * s, 8, Color(1, 0.6, 0.25, 1.4), 0.05, 7.0 * s);sparks(p + u * s, u * 24.0 * s, 26, 9.0 * s, 0.9, 0.022, 0, 1.2)
func step(dt: float) -> void :
	flash = maxf(0, flash - dt * (5.5 if flash > 0.35 else 0.55));_glow();fl.light_energy = fl_e * flash * flash * (1.0 if flash > 0.35 else 2.0) * (1.0 + 0.2 * sin(G.time * 60))

	var F: = []
	for b in G.city.burning:
		for c in b.fires: F.append([b, c, b.fires[c]])
	var cp: Vector3 = G.cam.global_position;fire_n = 0
	for f in F:
		if fire_n >= 90: break
		var b: Building = f[0]; var c: int = f[1]; var l: = b.cpos(c); var k: int = (c % b.nf) / b.nx; var in_: = clampf(f[2] / 14.0, 0.15, 1.0)
		for sd in 2:
			if (sd == 0 and k < b.nz - 1) or (sd == 1 and k > 0): continue
			var w: = b.transform * Vector3(l.x, l.y - 1.0, (b.nz * b.bd + 0.05) if sd == 0 else - 0.05)
			for q in 3:
				if fire_n >= 96: break
				fire_mm.set_instance_transform(fire_n, Transform3D(Basis(Vector3.ZERO, Vector3([3.6, 2.7, 4.4][q] * in_ * (0.8 + 0.4 * G.h(c, q, 7)), 3.4, 100000.0), Vector3(G.time - 20.0, 1, 0)), w + b.transform.basis * Vector3((q - 1) * 0.95, [0, - 0.1, 0.55][q], ( - 0.7 if sd == 0 else 0.7) * (1.0 if q < 2 else - 0.35))));fire_mm.set_instance_color(fire_n, Color(0.1, 0.09, 0.08, FIRE));fire_mm.set_instance_custom_data(fire_n, Color(G.h(c, q, sd), 1, 1.1, 0));fire_n += 1
	for e in emit.duplicate():
		if G.time > e.e: emit.erase(e);continue
		var left: float = clampf((e.e - G.time) / 12.0, 0, 1);e.n -= dt
		if e.f:
			for q in 3:
				if fire_n >= 96: break
				fire_mm.set_instance_transform(fire_n, Transform3D(Basis(Vector3.ZERO, Vector3(e.s * [1.5, 1.1, 1.9][q] * left, 3, 100000.0), Vector3(G.time - 20.0, 1, 0)), e.p + Vector3((q - 1) * 0.7, 0.1, [0.2, - 0.4, 0.0][q])));fire_mm.set_instance_color(fire_n, Color(0.1, 0.09, 0.08, FIRE));fire_mm.set_instance_custom_data(fire_n, Color(G.h(q, int(e.t * 7)), 1, 1.1, 0));fire_n += 1
		if e.n <= 0: e.n = [0.5, 0.34, 0.24][G.ql] * (1.0 + emit.size() * 0.12); var s2: float = e.s * G.rng.randf_range(0.8, 1.2);puff(PUFF, e.p + rv(e.s * 0.35) + Vector3(0, e.s * 0.4, 0), Vector3(0, 2.2 + e.s * 0.5, 0) + rv(0.4), s2, s2 * G.rng.randf_range(4.5, 7.5), G.rng.randf_range(13, 22), SMOKE * G.rng.randf_range(0.8, 1.9), 0.75 * left + 0.1, 0, 0.35, 2.2)
	fire_mm.visible_instance_count = fire_n;_haze(cp);_trails(dt);_drip_step(dt)
	if safe: _safe_step()
	F.sort_custom( func(a, b): return a[0].center.distance_squared_to(cp) < b[0].center.distance_squared_to(cp))
	for i in 3:
		if i < F.size(): var b: Building = F[i * maxi(1, F.size() / 3) % F.size()][0]; var c: int = F[i * maxi(1, F.size() / 3) % F.size()][1]; var l: = b.cpos(c);l.z = b.nz * b.bd + 2.5 if l.z > b.bd else -2.5;lights[i].position = b.transform * l;lights[i].light_energy = (0.8 + G.night * 2.6) * (0.8 + 0.3 * sin(G.time * 13 + i * 4) * sin(G.time * 7.7 + i))
		else: lights[i].light_energy = 0
	smoke_t -= dt
	if smoke_t <= 0 and F.size() > 0:
		smoke_t = maxf([0.26, 0.17, 0.11][G.ql], 0.42 / F.size())
		var f = F[G.rng.randi() % F.size()]; var b: Building = f[0]; var l: = b.cpos(f[1]); var k: int = (f[1] %b.nf) / b.nx; var o: = 1.0 if k == b.nz - 1 else -1.0;l.z += o * (b.bd * 0.5 + 0.6);l.y += 1.0; var s: = G.rng.randf_range(2.4, 3.6)
		puff(PUFF, b.transform * l, b.transform.basis * Vector3(0, 2.6, o * 1.3) + rv(0.45), s, s * G.rng.randf_range(5, 8), G.rng.randf_range(15, 24), SMOKE * G.rng.randf_range(0.8, 1.9), 0.8, 0, 0.35, 2.3)
func pop(p: Vector3, s: float) -> void :
	puff(BOOM, p, Vector3.ZERO, s, s * 3.5, 0.7, Color(0.3, 0.28, 0.26), 0.9, 1.4, 2)
	for i in 4: puff(PUFF, p + rv(s * 0.4), rv(s * 1.5), s * 0.6, s * 2.6, 3.5, Color(0.42, 0.41, 0.4), 0.7, 0, 1.5, 0.1)
const SPRAY: = Color(0.6, 0.605, 0.6)
func splash(p: Vector3, s: float) -> void :
	for i in 2: puff(BURST, p + rv(s * 0.2) * Vector3(1, 0, 1), Vector3.ZERO, s, s * G.rng.randf_range(2.2, 3.2), G.rng.randf_range(1.5, 2.4), SPRAY, 0.8, 0, 1.4, - 0.2)
	puff(PUFF, p + Vector3(0, s * 0.4, 0), Vector3(0, s * 0.7, 0), s * 0.8, s * 2.4, 2.6, SPRAY, 0.4, 0, 1.2, - 0.5)
func _water(p: Vector3, R: float) -> void :
	_blast(p, R * 0.8, p.y, 0.45);puff(GLOW, p + Vector3(0, R * 0.3, 0), Vector3.ZERO, R * 6, R * 10, 0.1, Color(1, 0.9, 0.75), 1, 1.6)
	for i in 4: lean = G.rng.randf_range( - 0.12, 0.12);puff(BURST, p + rv(R * 0.25) * Vector3(1, 0, 1), Vector3.ZERO, R * 2, R * [13.0, 10.5, 8.5, 7.0][i], G.rng.randf_range(3.2, 4.6) + R * 0.2, SPRAY * [1.0, 0.95, 0.9, 0.8][i], 1.9, 0, 1.3, - 0.1, i * 0.05)
	lean = 0.0
	for i in 9: var a: = TAU * i / 9; var d: = Vector3(cos(a), 0, sin(a));puff(PUFF, p + d * R * 1.2 + Vector3(0, R * 0.3, 0), d * R * 5 + Vector3(0, R * 1.5, 0), R * 0.9, R * 3.4, G.rng.randf_range(2.6, 4.0), SPRAY * 0.95, 0.9, 0, 1.7, - 0.6)
	for i in 7: puff(PUFF, p + Vector3(G.rng.randfn(0, R * 1.4), R * G.rng.randf_range(2, 8), G.rng.randfn(0, R * 1.4)), Vector3(0, - R * 0.5, 0), R * 1.6, R * 4.4, G.rng.randf_range(5, 9), SPRAY * 0.9, 0.34, 0, 0.7, - 0.9, 0.9 + i * 0.12)
	G.debris.shard_burst(p + Vector3(0, 0.4, 0), Vector3(0, R * 5, 0), 60, Color(0.75, 0.8, 0.82, 0.9), 0.09, R * 3.2)
func flare(p: Vector3, v: Vector3) -> void : puff(BOOM, p, v, 0.5, 0.9, 1.5, Color(0.9, 0.8, 0.6), 1, 3.2, 0.9, -4);puff(PUFF, p, v, 0.35, 2.2, 2.6, Color(0.8, 0.8, 0.8), 0.45, 0, 0.9, -3, 0.05)
func trail(p: Vector3, v: Vector3, s: float, col: Color, life: = 1.6) -> void : puff(PUFF, p, v, s, s * 5, life, col, 0.5, 0, 1.5, 0.2)
