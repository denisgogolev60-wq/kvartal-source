class_name Weapon extends Node3D

const T: = Arsenal.T

const TEL: = {"iskander": "t_isk", "iskanderk": "t_isk", "iskk": "t_isk", "kn23": "t_isk", "tochka": "t_toch", "s300": "t_s300", "oniks": "t_bast", "zircon": "t_bast", "kalibr": "t_bast", "oreshnik": "t_bast"}
const TG: = {"t_isk": [Vector3(0, 1.55, 6.0), Vector2(0, 0.62), 0.0, 1.5], "t_toch": [Vector3(0, 1.45, 4.5), Vector2(0, 0.42), 0.0, 1.38], "t_bast": [Vector3(0, 1.36, 5.65), Vector2(-0.62, 0.39), 4.2, 1.53], "t_s300": [Vector3(0, 1.36, 5.65), Vector2(-0.45, 1.2), 3.85, 1.55]}
const MLR: = {"grad": "t_grad", "uragan": "t_urag", "smerch": "t_smer", "smerchk": "t_smer", "tornado": "t_smer", "tos": "t_tos"}

const MG: = {"t_grad": [Vector3(0, 2.05, 2.1), Vector3(0, 0.42, -0.55), 0.82, [10, 10, 10, 10], 0.148, 0.15], "t_urag": [Vector3(0, 2.25, 2.9), Vector3(0, 0.68, -1.25), 0.82, [6, 6, 4], 0.33, 0.33], "t_smer": [Vector3(0, 2.35, 3.8), Vector3(0, 0.85, -2.2), 0.82, [4, 4, 4], 0.47, 0.46], "t_tos": [Vector3(0, 2.25, 0.95), Vector3(0, 0.55, -0.75), 0.6, [8, 8, 8], 0.3, 0.32]}

const NZ: = {"kh101": Vector3(-0.52, 2.78, 0.1), "kh555": Vector3(-0.45, 2.15, 0.09), "kh59": Vector3(-0.43, 2.43, 0.1), "kh69": Vector3(0.03, 2.14, 0.09), "geran3": Vector3(0.3, 1.56, 0.08), "geran4": Vector3(-0.27, 1.56, 0.08), "geran5": Vector3(0.06, 3.1, 0.11), "kalibr": Vector3(0, 3.2, 0.14), "iskk": Vector3(0, 3.2, 0.14), "kh35": Vector3(0, 2.03, 0.1), "banderol": Vector3(0, 2.6, 0.07), "oniks": Vector3(0, 4.1, 0.24), "zircon": Vector3(0, 4.25, 0.26), "kh31": Vector3(0, 2.42, 0.14), "iskander": Vector3(0, 3.72, 0.32), "kinzhal": Vector3(0, 4.05, 0.34), "kn23": Vector3(0, 3.85, 0.34), "tochka": Vector3(0, 3.2, 0.24), "s300": Vector3(0, 3.78, 0.18), "kh22": Vector3(0.1, 5.75, 0.2), "grad": Vector3(0, 1.45, 0.05), "uragan": Vector3(0, 2.43, 0.09), "smerch": Vector3(0, 3.8, 0.12), "tornado": Vector3(0, 3.8, 0.12), "tos": Vector3(0, 1.86, 0.09)}
const PYL: = {"p_su34": 0.8, "p_mig31": 1.12, "p_tu22": 1.05, "p_tu95": 1.5}
static var rigs: Array = [];static var junk: Array = []
class Rig extends Node3D:
	var n: = ""; var m: MeshInstance3D; var P: = {}; var t: = -1.0; var rx: = 0.0; var vx: = 0.0; var ry: = 0.0; var vy: = 0.0; var el: = 0.0; var soot: = 0.0; var mat: ShaderMaterial; var adir_: = Vector3.BACK; var gb_: = 0.0; var slide: = -1.0; var ty: = ""; var used: = 0
	func setup(n_: String) -> void :
		n = n_;mat = G.city.craft(n).duplicate();mat.set_shader_parameter("lamp_on", 0.35 + G.night);m = G.city.model(n, mat);add_child(m)
		for c in m.get_children(): P[str(c.name)] = c;c.set_meta("p0", c.position)
		m.visibility_range_end = 1800.0;for c in m.get_children(): c.visibility_range_end = 1800.0
	func kick(k: float) -> void : vx += k;vy -= k * 0.7
	func tilt() -> float:
		return el * smoothstep(0.0, 1.0, clampf((t - (1.0 if n.begins_with("t_") and not Weapon.MG.has(n) else 0.2)) / (2.1 if not Weapon.MG.has(n) else 1.5), 0.0, 1.0))
	func arm() -> Transform3D:
		var c: Node3D = P.get("er", P.get("pk"));return m.global_transform * Transform3D(Basis(Vector3.RIGHT, tilt()), c.get_meta("p0"))
	func upd() -> void :
		var j: = smoothstep(0.0, 1.0, clampf(t / 0.8, 0.0, 1.0)); var tr: = n.begins_with("t_")
		for k: String in P:
			var c: Node3D = P[k]
			if k.begins_with("j"): c.position = c.get_meta("p0") + Vector3(0, float(c.get_meta("an")) * j * -1.0 + 0.0, 0) if float(c.get_meta("an")) < 0.0 else c.get_meta("p0") - Vector3(0, float(c.get_meta("an")) * j, 0)
			elif k == "dl" or k == "dr": c.basis = Basis(c.get_meta("ax"), float(c.get_meta("an")) * smoothstep(0.0, 1.0, clampf((t - 0.35) / 1.1, 0.0, 1.0)))
			elif k == "er" or k == "pk": c.basis = Basis(Vector3.RIGHT, tilt())
			elif k == "ca" and slide >= 0.0: c.position = c.get_meta("p0") + c.get_meta("ax") * minf(slide, 2.35)
		m.position.y = ry + (0.05 * j if tr else 0.0);m.rotation.x = rx
	func step(dt: float) -> void :
		if t < 0.0: return
		t += dt;vx += ( - 95.0 * rx - 6.5 * vx) * dt;rx += vx * dt;vy += ( - 130.0 * ry - 8.0 * vy) * dt;ry += vy * dt;upd()
	func burn(p: Vector3, k: float) -> void : soot = minf(soot + k, 1.0);mat.set_shader_parameter("soot", soot);mat.set_shader_parameter("soot_p", p)
static func step_all(dt: float) -> void :
	for r in rigs.duplicate():
		if not is_instance_valid(r) or r.is_queued_for_deletion(): rigs.erase(r)
		else: r.step(dt)
	for q in junk.duplicate():
		if not is_instance_valid(q.n): junk.erase(q);continue
		q.t += dt; if q.t > 22.0: q.n.queue_free();junk.erase(q);continue
		if q.on:
			q.v.y -= 9.8 * dt;q.v *= 1.0 - dt * 0.12;q.n.global_position += q.v * dt;q.n.global_basis = Basis(q.w.normalized(), q.w.length() * dt) * q.n.global_basis; var gy: float = G.city.top_height(q.n.global_position.x, q.n.global_position.z) if G.city.big else 0.0
			if q.n.global_position.y < gy + q.r:
				q.n.global_position.y = gy + q.r; if q.v.length() > 5.0: G.fx.dust(q.n.global_position, 2, 0.6, 1.2)
				q.v = Vector3(q.v.x * 0.4, - q.v.y * 0.28, q.v.z * 0.4);q.w *= 0.45; if q.v.length() < 1.2: q.on = false
static func toss(nd: Node3D, v: Vector3, w: Vector3, r: float) -> void : junk.append({"n": nd, "v": v, "w": w, "r": r, "t": 0.0, "on": true})
var rig: Rig; var fl2: MeshInstance3D; var fm: ShaderMaterial; var gm: ShaderMaterial; var discs: = []; var fold: = []; var fins: = []; var unf: = 1.0; var unw: = 1.0; var boost: MeshInstance3D; var pr_: = 0.0; var yr_: = 0.0; var od_: = Vector3.ZERO; var lm: = ""; var lbody: MeshInstance3D; var cold: = false; var lit: = false; var tx: = Vector2.ZERO; var cv: = Vector3.ZERO; var rpm: = 0.0; var ln: = 0.0
static var _dc: = {}
static func spec(t: String) -> Dictionary:
	if not _dc.has(t):
		var q: Dictionary = T[t].duplicate();q["r0"] = Arsenal.r0(q)
		if not q.has("mesh"): q["mesh"] = t
		_dc[t] = q
	return _dc[t]
var type: = "geran2"; var d: Dictionary; var k: = "fly"; var target: = Vector3.ZERO; var way: Array = []; var dir: = Vector3.FORWARD; var speed: = 0.0; var state: = "wait"; var age: = 0.0; var delay: = 0.0; var manual: = false; var stick: = Vector2.ZERO; var stick2: = Vector2.ZERO
var eng: AudioStreamPlayer3D; var prop: MeshInstance3D; var body: MeshInstance3D; var flame: MeshInstance3D; var start: = Vector3.ZERO; var vel: = Vector3.ZERO; var yaw: = 0.0; var pitch: = 0.0; var roll: = 0.0; var bat: = 100.0; var trail_t: = 0.0; var rail: Node3D; var legs: = []; var app: = Vector3.ZERO; var adir: = Vector3.FORWARD; var side: = Vector3.ZERO; var gb: = 0.0; var lcam: = Vector3.INF; var lead: = true; var salvo: = false
var px: = 0.0; var x0: = 1.0; var tn: = 1.0; var vx: = 1.0; var seed_: = 0.0; var att: = false; var ammo: = 0; var drop_t: = 0.0; var car: MeshInstance3D; var flr_t: = 0.0; var tl: = 0.0
signal hit(w, p)
var off_: = Vector3.ZERO; var old_: = false; var P0: = Vector3.ZERO; var P1: = Vector3.ZERO; var P2: = Vector3.ZERO; var P3: = Vector3.ZERO; var tab: = PackedFloat32Array(); var pl: = false; var Hd: = 0.0; var Xd: = 1.0; var tg_: = 1.0; var gs_: = 0.0; var Lc: = 1.0; var y0_: = 0.0; var sig: = Vector3.INF
func supersonic() -> bool: return k == "path" or d.v > 340.0
func init_(t: String, tg: Vector3, wp: Array, from_dir: float, off: Vector3, lead_: = true) -> void :
	type = t;d = spec(t);k = d.k;target = tg;lead = lead_;seed_ = G.rng.randf() * 100;ammo = d.get("ammo", 0); if k != "path": way = wp.duplicate()
	var a: = Vector3(sin(from_dir), 0, cos(from_dir));adir = a;side = Vector3(a.z, 0, - a.x); var first: Vector3 = way[0] if way.size() > 0 else tg;first.y = 0
	lm = d.mesh;ln = d.len;body = G.city.model(lm);add_child(body)
	for c in body.get_children():
		var nm: = str(c.name); if nm.begins_with("w"): fold.append(c)
		elif nm.begins_with("f") or nm.begins_with("c") or nm.begins_with("g"): fins.append(c)
	if d.has("prop"): prop = MeshInstance3D.new();prop.mesh = G.city.mdl("prop");prop.material_override = G.city.craft("prop");prop.position = Vector3(0, 0, d.prop);prop.scale = Vector3.ONE * (d.len / 3.5);body.add_child(prop);_disc(body, prop.position, prop.scale.x * 0.37, Basis(), 2.0)
	if k == "fpv" or k == "drop":
		var A: = [45, 135, 225, 315] if k == "fpv" else [30, 90, 150, 210, 270, 330]; var R: = 0.19 if k == "fpv" else 0.85
		for q in A: var p: = MeshInstance3D.new();p.mesh = G.city.mdl("prop");p.material_override = G.city.craft("prop");p.scale = Vector3.ONE * (0.36 if k == "fpv" else 1.05);p.rotation.x = PI / 2;p.position = Vector3(cos(deg_to_rad(q)) * R, 0.03 if k == "fpv" else 0.22, - sin(deg_to_rad(q)) * R);body.add_child(p);p.set_meta("r", true);_disc(body, p.position + Vector3(0, 0.01, 0), p.scale.x * 0.37, Basis(Vector3.RIGHT, PI / 2), 2.0)
	if d.has("glow") or d.has("burn") or d.snd == "jet" or d.from in ["tel", "mlrs", "rail"] or (k == "path" and d.from == "air"): _mkflame()

	match k:
		"fly", "cruise", "glide", "loiter":
			pass
		"path":
			tn = tan(deg_to_rad(d.ang));vx = d.v * cos(deg_to_rad(d.ang));x0 = vx * (6.5 if d.v < 2000 else 2.6)
			app = _pp(x0)
	off_ = off;old_ = d.has("grp"); var o2: = Vector3(off.x, 0, off.z)
	match d.from:
		"rail": start = _site(first, a, o2 * 0.8);a = adir;dir = ( - a + Vector3(0, 0.3, 0)).normalized();start.y = gb;_mkrig("l_rail", start, a);start += Vector3(0, 1.35, 0) + dir.cross(side).normalized() * absf(1.0) * (0.36 + 0.2 * d.len / 3.5) * signf(dir.cross(side).y);_booster()
		"air":
			start = (first + a * maxf(_edge(first, a) + 150.0, 4500.0) if G.city.big else a * 3400.0) + off * 0.8 * {"p_tu95": 2.4, "p_tu22": 1.8, "p_mig31": 1.3}.get(d.carrier, 1.0);a = Vector3(start.x - first.x, 0, start.z - first.z).normalized();adir = a;side = Vector3(a.z, 0, - a.x);dir = - a
			var rr: = Vector2(start.x - first.x, start.z - first.z).length()
			for i in way.size(): var q: Vector3 = way[i + 1] if i + 1 < way.size() else tg;rr += Vector2(q.x - way[i].x, q.z - way[i].z).length()
			match k:
				"glide": _shape(420.0, 0.16);start.y = tg.y + Hd + (rr - Xd) * gs_ - 90.0 + off.y
				"path": start.y = tg.y + (1500.0 if d.ang < 45 else 2600.0) + off.y
				"fly": start.y = d.alt + G.city.alt0 + 140.0 + off.y
				_: start.y = G.city.alt0 + 620.0 + off.y
			_carrier()
		"tel":
			var o: = _site(first, a, o2 * 1.4);a = adir; var tn_: String = TEL[type];_mkrig(tn_, o, a);rig.el = TG[tn_][3];cold = tn_ != "t_isk" and tn_ != "t_toch";unf = 0.0;unw = 0.0
			if type == "oreshnik": body.visible = false;lm = "kn23";lbody = G.city.model("kn23");add_child(lbody);lbody.scale = Vector3(0.8, 0.8, 0.95);ln = 7.1
			start = _onarm(rig.el).origin;dir = - _onarm(rig.el).basis.z
		"mlrs":
			var tn_: String = MLR[type]
			if lead or not _mlr(tn_): var o: = _site(first, a, o2 * 1.0);a = adir;_mkrig(tn_, o, a);rig.el = MG[tn_][2]
			else: rig = _mlr(tn_);a = rig.adir_;adir = a;side = Vector3(a.z, 0, - a.x);gb = rig.gb_
			var g: Array = MG[tn_]; var i: int = rig.used; var rw: = 0;rig.used += 1; var tot: = 0;for c in g[3]: tot += c
			i = i % tot
			while i >= g[3][rw]: i -= g[3][rw];rw += 1
			tx = Vector2((i - (g[3][rw] - 1) / 2.0) * g[4], (rw - (g[3].size() - 1) / 2.0) * g[5]);unf = 0.0
			start = _onarm(rig.el).origin;dir = - _onarm(rig.el).basis.z
		"cat": start = _site(first, a, o2 * 0.8);a = adir;dir = ( - a + Vector3(0, 0.25, 0)).normalized();_mkrig("l_cat", start, a);start += Vector3(0, 1.0, 0) + Vector3(0, 0.97, 0) * {"italmas": 0.43, "lancet3": 0.37, "izd51": 0.37, "kub": 0.39, "molniya": 0.45, "v2u": 0.44}.get(type, 0.4) + dir * 0.25
		"none": start = tg
		"hand": start = _site(first, a, o2 * 0.8);a = adir;_mkrig("l_pad", start, a);start.y = gb + 0.435 + (0.082 * d.get("scale", 1.0) if k == "fpv" else 0.345) + (0.05 if type == "fpvo" else 0.0);dir = - a;yaw = atan2( - dir.x, - dir.z)
	var sd_: Vector3 = G.city.TOD[G.city.tod].dir; var sl_: = 1.0 if sd_.dot(side) >= 0.0 else -1.0
	if d.from == "cat": lcam = start + a * 1.6 + side * sl_ * 4.2;lcam.y = 1.7 + (G.city.top_height(lcam.x, lcam.z) if G.city.big else 0.0)
	if d.from in ["rail", "tel", "mlrs"]: lcam = Vector3(start.x, 0, start.z) + (a * (4.5 + d.len * 0.7) + side * sl_ * (5.5 + d.len * 1.0) if d.from == "rail" else (a * -13.0 + side * sl_ * 15.0 if d.from == "tel" else a * -8.0 + side * sl_ * (11.0 + d.len * 0.8)));lcam.y = 1.9 + (G.city.top_height(lcam.x, lcam.z) if G.city.big else 0.0)
	elif d.from == "air": lcam = Vector3.INF
	position = start;_orient();visible = false
func _site(t: Vector3, a: Vector3, o2: Vector3) -> Vector3:
	var o: Vector3 = (G.city.big.brink(t, a, 3200.0) if G.city.big else a * 3150.0) + o2;gb = G.city.big.h(o.x, o.z) if G.city.big else 0.0;o.y = gb
	adir = Vector3(o.x - t.x, 0, o.z - t.z).normalized();side = Vector3(adir.z, 0, - adir.x);return o
func _edge(t: Vector3, a: Vector3) -> float:
	var r: = 1000000000.0; if absf(a.x) > 0.001: r = minf(r, (signf(a.x) * 9216.0 - t.x) / a.x)
	if absf(a.z) > 0.001: r = minf(r, (signf(a.z) * 6912.0 - t.z) / a.z)
	return maxf(r, 0.0)
func _shape(hh: float, g_: float) -> void :
	tg_ = tan(deg_to_rad(d.dive));gs_ = g_;Hd = hh;Xd = 2.0 * Hd / (tg_ + g_); var mn: float = d.v * (1.7 if d.v > 100 else 3.0)
	if Xd < mn: Xd = mn;Hd = Xd * (tg_ + g_) * 0.5
func _prof(x: float) -> float:
	if x < Xd: return tg_ * x - (tg_ - gs_) * x * x / (2.0 * Xd)
	if k == "glide": return Hd + gs_ * (x - Xd)
	return lerpf(Hd, y0_, smoothstep(0.0, 1.0, (x - Xd) / Lc))
func _gl(p: Vector3, l: float) -> float:
	return clampf( - gs_ + (target.y + Hd + maxf(l - Xd, 0.0) * gs_ - p.y) / (d.v * 4.0), -0.3, 0.06)
func _plan(p: Vector3, hd: float) -> void :
	var u: = Vector3(p.x - target.x, 0, p.z - target.z) / maxf(hd, 1.0); var th: float = d.dive; var d0: = th; var lim: = 70.0 if k == "loiter" else 62.0; var fb: = false; var dd: = d;pl = true;y0_ = p.y - target.y; if k == "cruise": y0_ = minf(y0_, d.alt + 45.0)
	for i in 16:
		d = dd.duplicate();d.dive = minf(th, lim)
		if k == "glide": _shape(420.0, 0.16)
		elif k == "cruise": _shape(maxf(d.get("pop", 0.0), 30.0) if d.has("pop") else maxf(minf(y0_, 90.0), 22.0), 0.0)
		if k == "cruise" and th > d0: _shape(maxf(Hd, 110.0 * tg_), 0.0)
		else: _shape(maxf(y0_, 40.0), 0.0)
		if k == "cruise" and Hd > y0_ + 25.0 and th == d0 and hd < Xd + (Hd - y0_) * 2.0: _shape(maxf(y0_, 22.0), 0.0)
		var ok: = hd > Xd - 5.0 or k == "loiter"; var x: = 10.0
		while ok and x < Xd:
			var q: = target + u * x; if G.city.top_height(q.x, q.z) + minf(11.0, x * 0.35) > target.y + _prof(x): ok = false
			x += 6.0 if x < 80.0 else 14.0
		if ok or fb: break
		th += 4.0; if th > lim: th = d0;fb = true
	d = dd;Lc = maxf(absf(Hd - y0_) * 3.2, d.v * 1.5)
func _clr(th: float, u: Vector3) -> bool:
	var x: = 10.0
	while x < 260.0:
		var q: = target + u * x; if G.city.top_height(q.x, q.z) + minf(11.0, x * 0.35) > target.y + x * tan(deg_to_rad(th)): return false
		x += 6.0
	return true
func _free(a0: float, u: Vector3) -> float:
	var th: = a0
	while th < 72.0:
		if _clr(th, u): return th
		th += 4.0
	return a0
func _near() -> float: return maxf(1700.0, d.v * 9.0)
func _bez(u: float) -> Vector3: var v: = 1.0 - u;return P0 * v * v * v + P1 * 3.0 * v * v * u + P2 * 3.0 * v * u * u + P3 * u * u * u
func _join() -> void :
	if old_: _cut();return
	state = "cruise";age = 0;lcam = Vector3.INF;unf = 1.0;unw = maxf(unw, 0.0 if d.from == "tel" else 1.0);_drop_parts()
	if k == "path":
		var h: = Vector3(position.x - target.x, 0, position.z - target.z); var r: = h.length();adir = h / maxf(r, 1.0);side = Vector3(adir.z, 0, - adir.x); var an: = deg_to_rad(_free(d.ang, adir))
		P0 = position;P1 = position + dir * r * 0.46;P3 = target;P2 = target + (adir * cos(an) + Vector3(0, sin(an), 0)) * r * 0.5;tab.resize(97);tab[0] = 0.0; var o: = P0
		for i in range(1, 97): var q: = _bez(i / 96.0);tab[i] = tab[i - 1] + q.distance_to(o);o = q
		x0 = tab[96];px = x0
		return
	_flame(0, 0)
	if eng: eng.volume_db = {"moped": 2.0, "jet": 3.0, "quad": -4.0, "wind": -2.0}[d.snd]
	var c: = _skip(); if c == Vector3.INF: return
	global_position = c;speed = d.v; var f: Vector3 = way[0] if way.size() > 0 else target;dir = Vector3(f.x - c.x, 0, f.z - c.z).normalized();_orient();reset_physics_interpolation(); if G.city.big: G.city.big.pre = Vector2.INF
	if G.cam.w == self: G.cam.cut_to()
func _skip() -> Vector3:
	var f: Vector3 = way[0] if way.size() > 0 else target; var h: = Vector3(start.x - f.x, 0, start.z - f.z); var r: = h.length(); var u: = h / maxf(r, 1.0)
	var keep: float = d.v * 12.0 if way.size() > 0 else 2.0 * d.alt / tan(deg_to_rad(d.dive)) + d.v * 17.0; if k == "loiter": keep = 800.0
	if r / d.v < 48.0 or r < keep + 600.0: return Vector3.INF
	if k == "loiter" and way.is_empty():
		var bn: = 0; var bu: = u
		for i in 16:
			var v: = u.rotated(Vector3.UP, ((i + 1) / 2) * 0.39 * (1 if i % 2 else -1)); var n: = 0
			for o in [0.9, 1.15, 1.4]: if _clr(d.dive - 1.0, v.rotated(Vector3.UP, o)): n += 1
			if n > bn: bn = n;bu = v
			if n == 3: break
		u = bu
	var c: = f + u * keep + off_ * 0.8;c.y = d.alt + G.city.alt0 + off_.y; if d.alt < 200.0: c.y = maxf(c.y, _top(c, - u) + 35.0)
	return c
func _top(p: Vector3, f: Vector3) -> float:
	var m: = 0.0; var kk: = maxf(1.0, d.v / 250.0)
	for s in [0, 30, 90, 170, 260, 360, 480]: var q: Vector3 = p + f * float(s) * kk; if G.city.big or (absf(q.x) < 768 and absf(q.z) < 768): m = maxf(m, G.city.top_height(q.x, q.z))
	return m
func _onarm(th: float) -> Transform3D:
	var X: = rig.m.global_transform
	if TG.has(rig.n): var g: Array = TG[rig.n]; var c: float = g[2] if g[2] > 0.0 else ln * 0.5 + 0.2;return X * Transform3D(Basis(Vector3.RIGHT, th), g[0]) * Transform3D(Basis(), Vector3(g[1].x, g[1].y, - c))
	var g2: Array = MG[rig.n];return X * Transform3D(Basis(Vector3.RIGHT, th), g2[0]) * Transform3D(Basis(), g2[1] + Vector3(tx.x, tx.y, 0.0))
func _mlr(n: String) -> Rig:
	for i in range(rigs.size() - 1, -1, -1): if is_instance_valid(rigs[i]) and rigs[i].n == n and rigs[i].ty == type and rigs[i].t < 0.0: return rigs[i]
	return null
func _mkrig(n: String, o: Vector3, a: Vector3) -> void :
	rig = Rig.new();get_parent().add_child(rig);rail = rig;rig.setup(n);rig.global_position = Vector3(o.x, gb, o.z);rig.rotation.y = atan2(a.x, a.z);rig.adir_ = a;rig.gb_ = gb;rig.ty = type;rig.visible = lead or d.from != "tel";rigs.append(rig)
func _booster() -> void : boost = G.city.model("rato");body.add_child(boost);boost.position = Vector3(0, -0.4 * d.len / 3.5, d.len * 0.18)
static var dm_: = {}
func _disc(par: Node3D, p: Vector3, r: float, b: Basis, bl: float) -> void :
	if not dm_.has(bl): var m: = ShaderMaterial.new();m.shader = load("res://shaders/disc.gdshader");m.set_shader_parameter("blades", bl);dm_[bl] = m
	var q: = MeshInstance3D.new(); var qm: = QuadMesh.new();qm.size = Vector2.ONE * r * 2.0;q.mesh = qm;q.material_override = dm_[bl];q.position = p;q.basis = b;q.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;q.visible = false;par.add_child(q);discs.append(q)
static var fsh: Shader;static var fcy: ArrayMesh
static func flame_node() -> MeshInstance3D:
	if fsh == null:
		fsh = Shader.new(); var c: String = load("res://shaders/flame.gdshader").code
		if not G.q("soft"): c = c.replace("uniform sampler2D depth_t : hint_depth_texture, filter_nearest, repeat_disable;", "").replace("float dz=textureLod", "//").replace("cull_front", "cull_back").replace("depth_test_disabled, ", "")
		fsh.code = c; var st: = SurfaceTool.new();st.begin(Mesh.PRIMITIVE_TRIANGLES)
		for i in 14:
			var u: = Vector3(cos(TAU * i / 14.0), sin(TAU * i / 14.0), 0) * 1.03; var v: = Vector3(cos(TAU * (i + 1) / 14.0), sin(TAU * (i + 1) / 14.0), 0) * 1.03; var z: = Vector3(0, 0, 1)
			for q in [u, v, v + z, u, v + z, u + z, Vector3.ZERO, v, u, z, u + z, v + z]: st.add_vertex(q)
		fcy = st.commit()
	var f: = MeshInstance3D.new();f.mesh = fcy;f.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;f.sorting_offset = 6; var m: = ShaderMaterial.new();m.shader = fsh;m.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"));m.set_shader_parameter("seed", G.rng.randf() * 9.0);f.material_override = m;return f
func _mkflame() -> void :
	if G.fx.safe:
		flame = MeshInstance3D.new(); var c: = CylinderMesh.new();c.top_radius = 0.5;c.bottom_radius = 0.02;c.height = 1.0;c.radial_segments = 10;c.rings = 1;c.cap_top = false;c.cap_bottom = false;flame.mesh = c
		var m: = StandardMaterial3D.new();m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED;m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD;m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA;m.albedo_color = Color(1, 0.62, 0.25, 0.9);m.cull_mode = BaseMaterial3D.CULL_DISABLED;m.disable_fog = true;flame.material_override = m;flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;flame.rotation.x = - PI / 2;body.add_child(flame);flame.visible = false;return
	flame = flame_node();fm = flame.material_override;body.add_child(flame);flame.visible = false
	fl2 = MeshInstance3D.new(); var q: = QuadMesh.new();q.size = Vector2.ONE;fl2.mesh = q;gm = ShaderMaterial.new();gm.shader = load("res://shaders/glare.gdshader");fl2.material_override = gm;fl2.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;fl2.custom_aabb = AABB(Vector3(-60, -60, -60), Vector3(120, 120, 120));fl2.sorting_offset = 7;add_child(fl2);fl2.visible = false
var fk_: = -1
func _flame(w: float, l: float, c: = Color(1, 0.62, 0.25, 0.9), front: = false) -> void :
	if not flame: return
	var on: = l > 0.01;flame.visible = on
	if fl2 == null:
		if on: var f0: = 1.0 + 0.18 * sin(age * 61 + seed_);flame.scale = Vector3(w, l * f0, w);flame.position = Vector3(0, 0, ( - d.len * 0.5 if front else d.len * 0.5) + l * f0 * 0.5);flame.material_override.albedo_color = c
		return
	var jet: bool = not on and d.snd == "jet" and state in ["cruise", "pop", "term", "launch"] and unf > 0.5; var hm: ShaderMaterial = body.material_override
	if not on and not jet: fl2.visible = false; if fk_ != -1: fk_ = -1;hm.set_shader_parameter("heat", 0.0);hm.set_shader_parameter("nose", 0.0)
	if not on and not jet: return
	var z: Vector3 = NZ.get(lm, Vector3(0, ln * 0.5, 0.1)); var srb: = not front and not jet and not d.has("burn") or (state == "launch"); var ki: = 3 if front else (0 if srb else (1 if d.has("burn") and not jet else 2))
	if boost: z = Vector3(boost.position.y, boost.position.z + 0.6, 0.055)
	if ki != fk_:
		fk_ = ki;fm.set_shader_parameter("kind", [0.0, 1.0, 1.0, 2.0][ki]);fm.set_shader_parameter("flow", [3.4, 5.0, 6.0, 4.5][ki])
		fm.set_shader_parameter("hot", [Vector3(3.6, 3.0, 2.2), Vector3(3.0, 2.7, 2.6), Vector3(1.7, 1.5, 1.6), Vector3(3.4, 2.9, 2.5)][ki]);fm.set_shader_parameter("mid", [Vector3(3.2, 1.45, 0.36), Vector3(2.6, 1.15, 0.45), Vector3(0.9, 0.55, 0.6), Vector3(3.0, 1.05, 0.36)][ki]);fm.set_shader_parameter("cold", [Vector3(0.95, 0.24, 0.04), Vector3(0.75, 0.22, 0.12), Vector3(0.16, 0.1, 0.22), Vector3(0.75, 0.14, 0.09)][ki])
		fm.set_shader_parameter("dens", [1.35, 1.0, 0.55, 0.8][ki]);hm.set_shader_parameter("heat", [1.0, 1.0, 0.5, 0.15][ki]);hm.set_shader_parameter("nose", 1.0 if front else 0.0)
	flame.visible = true; var fl: = 1.0 + 0.07 * sin(age * 61 + seed_) * sin(age * 37.0); var r: = z.z * (3.5 if srb else 3.0); var L: = l * fl
	if front: r = d.len * 0.16;L = d.len * 1.75; if type == "oreshnik": r = 0.75;L = 26.0
	elif jet: L = z.z * 9.0 * fl
	elif srb: L = z.z * (30.0 if ln > 3.5 and not boost else 38.0) * fl * clampf(l / 6.0, 0.55, 1.2)
	else: L = z.z * 22.0 * fl
	flame.scale = Vector3(r, r, L);flame.position = Vector3(0, z.x, z.y - z.z * 0.3) if not front else Vector3(0, 0, - d.len * 0.52)
	fm.set_shader_parameter("asp", L / r);fm.set_shader_parameter("power", 1.0 if not jet else 0.55 + G.night * 0.4)
	fl2.visible = not jet or G.night > 0.4;fl2.global_position = body.global_transform * (flame.position + Vector3(0, 0, L * (0.22 if not front else 0.03)));gm.set_shader_parameter("size", r * (5.5 if srb else 3.2));gm.set_shader_parameter("power", (0.9 if srb else 0.5) * (1.0 if not jet else 0.25));gm.set_shader_parameter("col", Vector3(1.0, 0.6, 0.27) if ki < 2 else (Vector3(0.6, 0.45, 0.45) if ki == 2 else Vector3(1.0, 0.48, 0.24)))
	if not jet: G.fx.torch(fl2.global_position + body.global_basis.z * L * 0.2, (1.1 + minf(z.z * 9.0, 3.0)) * (0.34 + G.night * 1.8) * (1.0 if srb else 0.5) * fl)
func _anim(dt: float) -> void :
	var bt: = body.global_basis; if od_ != Vector3.ZERO and dt > 0.0: var tr: = (dir - od_) / dt;pr_ = lerpf(pr_, clampf(tr.dot(bt.y.normalized()), -1.5, 1.5), minf(1.0, dt * 9.0));yr_ = lerpf(yr_, clampf( - tr.dot(bt.x.normalized()), -1.5, 1.5), minf(1.0, dt * 9.0))
	od_ = dir; var fly: = state in ["cruise", "pop", "term", "run", "fly"]; if fly or (state == "launch" and age > (0.9 if d.from != "air" else 0.7)): unf = minf(1.0, unf + dt * 2.2)
	if fly or (state == "launch" and age > (2.2 if d.from != "air" else 1.0)): unw = minf(1.0, unw + dt * 1.5)
	if d.from == "cat": unw = 1.0
	var w: = smoothstep(0.0, 1.0, unw);w += 0.06 * sin(unw * PI * 3.0) * (1.0 - unw)
	for c in fold: c.basis = Basis(c.get_meta("ax"), float(c.get_meta("an")) * (1.0 - w))
	var s0: = lerpf(0.35, 1.0, unf)
	for c in fins: var ax: Vector3 = c.get_meta("ax"); var a: = clampf((pr_ * ax.x + yr_ * ax.y) * 0.55 + 0.02 * sin(age * 9.0 + ax.x * 5.0 + seed_), -0.38, 0.38) * (1.0 if state != "prep" else (1.0 if age > 0.8 and age < 1.6 else 0.0) * 0.9 + 0.1) + (0.3 * sin((age - 0.8) * 7.85) if state == "prep" and age > 0.8 and age < 1.6 and not cold else 0.0);c.basis = Basis(ax, a if not str(c.name).begins_with("c") else - a).scaled(Vector3(s0, s0, 1.0) if unf < 1.0 else Vector3.ONE)
	if discs.size() > 0:
		rpm = move_toward(rpm, 1.0 if state != "prep" else clampf(age / 1.4, 0.0, 0.8), dt * 1.2)
		for q in discs: if is_instance_valid(q): q.visible = rpm > 0.35
func _pose() -> void :
	if rig and d.from == "tel" and state == "prep": var X: = _onarm(rig.tilt());global_position = X.origin;dir = - X.basis.z.normalized()
	elif rig and d.from == "mlrs" and state == "prep": var X: = _onarm(rig.el);global_position = X.origin;dir = - X.basis.z.normalized()
func _carrier() -> void :
	car = G.city.model(d.carrier);car.material_override.set_shader_parameter("lamp_on", 1.0);car.material_override.set_shader_parameter("heat", 0.4 if d.carrier != "p_tu95" else 0.0);get_parent().add_child(car);car.visible = false;car.rotation.y = atan2(adir.x, adir.z)
func _exit_tree() -> void : _unrail()
func skip() -> void :
	lead = false
func go() -> void :
	state = "prep";age = 0;visible = true; if rig and rig.t < 0.0: rig.t = 0.0;rig.visible = true
	if cold or d.from == "mlrs": body.visible = false
	if d.snd != "":
		eng = G.snd.engine_player(d.snd, {"moped": 30.0, "jet": 46.0, "quad": 5.0 if k == "fpv" else 11.0, "wind": 26.0}[d.snd], {"moped": 2.0, "jet": 3.0, "quad": -4.0, "wind": -2.0}[d.snd]);add_child(eng); if d.from == "air": eng.volume_db -= 30
	if G.city.big and G.cam.w == self: G.city.big.pre = Vector2.INF
	if d.from == "none": state = "cruise"
	elif old_ and not lead: _cut()
func _cut() -> void :
	if d.from == "hand": state = "cruise";return
	global_position = app;dir = - adir;speed = d.v;state = "cruise";age = 0;px = x0;lcam = Vector3.INF;unf = 1.0;unw = 1.0;_drop_parts(); if k == "path": dir = (_pp(x0 - 2.0) - _pp(x0)).normalized()
	if eng: eng.volume_db = {"moped": 2.0, "jet": 3.0, "quad": -4.0, "wind": -2.0}[d.snd]
	_flame(0, 0);_orient();reset_physics_interpolation()
	if G.cam.w == self: G.cam.cut_to()
func _drop_parts() -> void :
	if car: car.queue_free();car = null;discs.clear()
	if boost: boost.queue_free();boost = null
	if lbody: lbody.queue_free();lbody = null;lm = d.mesh;ln = d.len
	body.visible = true
func _orient() -> void :
	if dir.length() < 0.01: return
	var sc: float = d.get("scale", 1.0)
	if k == "fpv" or k == "drop": body.basis = (Basis(Vector3.UP, yaw) * Basis(Vector3.RIGHT, pitch) * Basis(Vector3.BACK, roll)).scaled(Vector3.ONE * sc)
	else:
		var up: = Vector3.UP if absf(dir.y) < 0.985 else (adir if dir.y > 0.0 else - adir)
		body.basis = Basis.looking_at(dir, up) * Basis(Vector3.BACK, roll); var wb: float = d.get("wob", 0.0)
		if wb > 0: var t: = age + seed_;body.basis *= Basis.from_euler(Vector3(sin(t * 1.9) + 0.6 * sin(t * 4.3), sin(t * 1.3 + 1) + 0.5 * sin(t * 3.7), 2.2 * sin(t * 1.1 + 2) + sin(t * 2.9)) * wb)
func nose() -> Vector3: return global_position + dir * (d.len * 0.52)
func step(dt: float) -> void :
	if state == "wait" or state == "dead": return
	age += dt; if prop: prop.rotation.z += dt * 95.0 * maxf(rpm, 0.15)
	for c in body.get_children(): if c.has_meta("r"): c.rotate_object_local(Vector3.BACK, dt * 95 * maxf(rpm, 0.1))
	_anim(dt)
	var old: = global_position
	if state == "prep" or state == "launch": _launch(dt)
	else:
		match k:
			"fpv": _fpv(dt)
			"drop": _drop(dt)
			"fall": vel.y -= 9.8 * dt;position += vel * dt;dir = vel.normalized();speed = vel.length();_orient()
			"path": _path(dt)
			_: _cruise(dt)
	if hop_: hop_ = false;return
	if state in ["dead", "prep", "launch"]: return
	if d.has("cluster") and position.y < target.y + 210.0 and px < x0 * 0.5: _open();return
	if global_position.y < 130.0 or (G.city.umap and global_position.y < G.city.umap.maxy + 5.0):
		var h: Dictionary = G.city.trace(old, global_position, 0.18 if k == "fpv" else 0.5, k != "fpv")
		if not h.is_empty(): _boom(h);return
	if (Vector2(position.x - target.x, position.z - target.z).length() > 26000 if G.city.big else absf(position.x) > 9000 or absf(position.z) > 9000) or age > 300: _boom({"p": global_position, "b": null})

func _ignite() -> void :
	lit = true; var q: = position - dir * ln * 0.55; var cp: float = G.cam.global_position.distance_to(q);G.cam.punch(clampf(16.0 / (cp + 8.0), 0.0, 0.7) * clampf(ln / 5.0, 0.4, 1.4))
	G.fx.ignite(q, - dir, clampf(ln * 0.17, 0.35, 1.5), gb)
	if rig: rig.kick((0.5 if d.from == "mlrs" else 0.25) * clampf(ln / 5.0, 0.35, 1.3) * (1.0 if rig.n != "t_tos" else 0.5))
func _carfly(dt: float) -> void :
	if not car: return
	var t: = maxf(age - 0.5, 0.0) if state == "launch" else 0.0; var hv: = car.get_meta("m", 1.0) as float; var bk: = smoothstep(0.0, 1.6, t) * 0.85 * hv; if cv == Vector3.ZERO: cv = - adir * 205.0
	var f: = cv.normalized(); var rt: = f.cross(Vector3.UP).normalized();cv += (rt * 9.8 * tan(bk) + Vector3(0, 7.0 * smoothstep(0.0, 1.0, t), 0)) * dt;cv = cv.normalized() * 205.0;car.position += cv * dt;car.basis = Basis.looking_at(cv.normalized(), Vector3.UP) * Basis(Vector3.BACK, - bk) * Basis(Vector3.RIGHT, 0.02)
	for c in car.get_children():
		var n: = str(c.name)
		if n.begins_with("p"): c.rotate_object_local(Vector3.BACK, dt * 71.0 * float(c.get_meta("an")))
		elif n.begins_with("bd"): var o: = smoothstep(0.0, 1.0, clampf(age / 1.2, 0, 1)) if state == "prep" else 1.0 - smoothstep(1.2, 2.6, age);c.basis = Basis(c.get_meta("ax"), float(c.get_meta("an")) * o)
	if not wk.is_empty(): for q in wk: G.fx.streak(q.k, car.global_transform * q.p, q.w, Color(0.86, 0.88, 0.92, 0.16), 5.0, 90.0)
var wk: = []; var pad_t: = 0.0; var pn: = 0
func _launch(dt: float) -> void :
	if state == "prep":
		var pt: float = {"rail": 2.4, "air": 2.0, "hand": 1.3, "cat": 1.3, "tel": 3.6, "mlrs": 0.02 if not lead else 1.9}[d.from]
		if d.from == "air":
			position += dir * 205 * dt
			if car: car.visible = true;car.position = position + Vector3(0, PYL.get(d.carrier, 1.0) + minf(body.mesh.get_aabb().end.y, 0.9), 0); if age < 0.1 and wk.is_empty(): for x in {"p_tu95": [[-24.8, 10], [24.8, 10]], "p_tu22": [[-14.4, 3], [14.4, 3]]}.get(d.carrier, [[-7.2, 2.4], [7.2, 2.4]]): wk.append({"k": {}, "p": Vector3(x[0], 0, x[1]), "w": 0.22}); if discs.is_empty() and d.carrier == "p_tu95": for i in 4: _disc(car, Vector3([-13.2, -6.4, 6.4, 13.2][i], 0.1 if i in [1, 2] else -0.1, [-3.9, -8.6, -8.6, -3.9][i]), 2.8, Basis(), 4.0);discs[-1].visible = true
			var p0: Vector3 = car.position if car else Vector3.ZERO;_carfly(dt); if car: car.position = p0
		elif eng: eng.pitch_scale = lerpf(0.35, 0.95, smoothstep(0.0, 1.0, clampf(age / pt, 0, 1)))
		_pose()
		if d.from == "rail" and trail_t <= 0.0 and prop: trail_t = 0.09;G.fx.trail(position - dir * ln * 0.45, adir * 5.0 + G.fx.rv(0.6), 0.22, Color(0.5, 0.5, 0.52), 1.4)
		trail_t -= dt
		if d.from == "tel" and age - dt < 0.75 and age >= 0.75: G.fx.dust(rig.global_position + adir * 5.0, 3, 1.0, 1.4);G.snd.at("metal", rig.global_position, -6, 0.6, 30)
		if d.from == "tel" and age - dt < 3.1 and age >= 3.1: G.snd.at("metal", rig.global_position, -4, 0.45, 30);rig.kick(0.05)
		if age > pt:
			state = "launch";age = 0;speed = 0;pn = 0;body.visible = lbody == null;reset_physics_interpolation()
			if d.from == "air": speed = 205;G.snd.at("metal", global_position, -4, 0.7, 60)
			if d.from in ["rail", "mlrs"] or (d.from == "tel" and not cold): G.snd.at("launch", global_position, 4.0 if d.from == "tel" else 2.0, 0.75 if d.from == "tel" else G.rng.randf_range(0.95, 1.1), 60);_ignite()
			if cold:
				speed = 27.0;G.snd.at("boom_mid1", global_position, -6, 1.9, 40);rig.kick(0.4); var L: Node3D = rig.P.get("c2" if rig.n == "t_s300" else "c0"); var top: = position + dir * ln * 0.55
				if L: var gt: = L.global_transform;L.reparent(rig.get_parent());L.global_transform = gt;toss(L, dir * 17.0 + side * 5.0 + G.fx.rv(1.2), Vector3(7, 3, 5), 0.12)
				for i in 9: G.fx.puff(G.fx.PUFF, top + G.fx.rv(0.3), dir * G.rng.randf_range(5, 22) + G.fx.rv(2.4), 0.7, G.rng.randf_range(3.0, 5.5), G.rng.randf_range(3, 6), Color(0.72, 0.71, 0.69), 0.8, 0, 1.5, 0.2)
			if d.from == "hand": state = "fly";vel = Vector3(0, 3, 0);fpt = 4.5;G.fx.dust(position - Vector3(0, 0.3, 0), 5, 0.8, 2.2)
			if d.from == "cat": speed = 4.0;G.snd.at("metal", global_position, -8, 1.6, 10);G.snd.at("hiss", global_position, -6, 1.5, 14);for i in 4: G.fx.trail(position - dir * 0.8, adir * 4.0 + G.fx.rv(0.8), 0.25, Color(0.8, 0.8, 0.8), 1.1)
		_orient(); if lbody: lbody.basis = body.basis.orthonormalized() * Basis.from_scale(Vector3(0.8, 0.8, 0.95))
		return
	trail_t -= dt; if age < 0.1 and lead and G.city.big and k != "path" and G.cam.w == self: var c_: = _skip(); if c_ != Vector3.INF: G.city.big.pre = Vector2(c_.x, c_.z)
	match d.from:
		"cat":
			var run: = position.distance_to(start)
			if run < 2.0: speed = minf(d.v * 0.9, speed + dt * d.v * d.v * 0.3)
			else: speed = move_toward(speed, d.v, dt * 6);dir = ( - adir + Vector3(0, 0.16 + 0.05 * minf(age, 3.0), 0)).normalized()
			if rig: rig.slide = run
			if age > 6.0: _join();return
		"rail":
			speed = minf(d.v * 1.1, speed + dt * (46.0 if age < 1.5 else 6.0)); if k == "fly" and speed < 45: speed += dt * 8
			if rig: rig.slide = position.distance_to(start) if rig.slide < 2.35 else 2.4
			if age < 1.5:
				_flame(0.35, 2.4 + minf(age * 6.0, 2.0));_smoke(d.len * 0.3 + 1.2, 0.75, Color(0.72, 0.71, 0.69, 0.9), 11, 14)
				_pad(position - dir * d.len * 0.5, - dir, 0.55, 1.1)
				if age > 0.1 and age < 0.5 and rig: rig.burn(rig.global_position + adir * 2.2 + Vector3(0, 0.7, 0), dt * 1.2)
			else:
				if boost:
					var gt: = boost.global_transform; var b0: = boost;boost = null;b0.reparent(get_parent());b0.global_transform = gt;toss(b0, dir * speed * 0.82 + Vector3(0, -2.5, 0) + G.fx.rv(0.6), side * 2.6 + G.fx.rv(0.8), 0.1);G.fx.trail(gt.origin, dir * speed * 0.6, 0.5, Color(0.6, 0.6, 0.6), 2.5)
				_flame(0, 0);_steer(Vector3(dir.x, 0.24, dir.z), dt)
			if age > 7.5: _join();return
		"air":
			_carfly(dt)
			if age < 1.0: position.y -= 9.8 * age * dt;dir = ( - adir + Vector3(0, - 0.1 * age, 0)).normalized()
			elif k == "path":
				if not lit: _ignite();G.snd.at("launch", global_position, 2.0, 0.85, 60)
				speed += dt * 170;_flame(0.7, 6.0);dir = ( - adir + Vector3(0, minf(0.5, (age - 1) * 0.35), 0)).normalized()
				_smoke(d.len * 0.62, 1.0, Color(0.8, 0.8, 0.8, 0.9), 16)
			else:
				_steer(Vector3(dir.x, - 0.12, dir.z), dt); if d.has("burn") or d.snd == "jet": _flame(0, 0)
				if eng: eng.volume_db = minf(3, eng.volume_db + dt * 30)
			if age > 3.6: _join();return
		"tel":
			var bn: bool = d.r0 > 0.0 and ( not cold or age > 0.62)
			if bn and not lit: _ignite();G.snd.at("launch", global_position, 4.0, 0.8, 60)
			if not bn: speed = maxf(speed - 13.0 * dt, 14.0)
			else:
				speed += dt * (38.0 if k == "path" else 30.0);dir = dir.lerp(( - adir + Vector3(0, 1.6, 0)).normalized() if age > 2.2 else dir, minf(1, dt * 0.5)).normalized();_flame(0.75, 7.0)
				_smoke(ln * 0.62, 1.7, Color(0.8, 0.79, 0.77, 0.95), 24, 30);_pad(position - dir * ln * 0.55, - dir, 1.0 if ln > 5.0 else 0.7, 1.7)
				if rig and position.y - gb < 14.0: rig.burn(Vector3(start.x, gb + 1.3, start.z), dt * 1.6);rig.kick(G.rng.randf_range(-1, 1) * dt * 5.0)
			if age > 4.6: _join();return
		"mlrs":
			speed = minf(d.v, speed + dt * 230);dir.y -= dt * 0.03;dir = dir.normalized();_flame(0.35, 5.2 if age < 1.8 else 0.0)
			if age < 1.8: _smoke(d.len * 0.62, 0.95, Color(0.76, 0.74, 0.71, 0.9), 15, 90)
			if pn < 3 and age > 0.012:
				pn += 1; var bp: Vector3 = start - dir * (d.len * 0.5 + 0.8);G.fx.puff(G.fx.PUFF, bp, - dir * G.rng.randf_range(16, 34) + G.fx.rv(2), 0.8, G.rng.randf_range(5, 8), G.rng.randf_range(5, 9), Color(0.62, 0.59, 0.55), 0.9, 0, 1.7, 0.12)
				if d.len > 3.5 or pn == 1: var gp: = Vector3(start.x, gb + 0.6, start.z) + adir * G.rng.randf_range(4, 9) + side * G.rng.randf_range(-2, 2);G.fx.puff(G.fx.PUFF, gp, adir * G.rng.randf_range(10, 24) + side * G.rng.randf_range(-9, 9) + Vector3(0, 1.5, 0), 1.2, G.rng.randf_range(7, 11), G.rng.randf_range(7, 13), Color(0.52, 0.47, 0.39) * G.rng.randf_range(0.85, 1.1), 0.85, 0, 1.2, 0.1)
				if pn == 1: G.debris.shard_burst(bp, - dir * 22.0, 5, Color(1, 0.55, 0.2, 1.6), 0.05, 6.0); if rig: rig.burn(start - dir * (d.len * 0.5 + 0.6), 0.05)
			if age > (2.6 if lead else 1.8): _join();return
	position += dir * speed * dt;_orient()
	if lbody: lbody.basis = body.basis.orthonormalized() * Basis.from_scale(Vector3(0.8, 0.8, 0.95))
	if eng and d.from != "air": eng.pitch_scale = 1.05
func _pad(q: Vector3, jet: Vector3, kk: float, tm: float) -> void :
	if age > tm or q.y - gb > 34.0 or trail_t > 0.0: return
	trail_t = [0.05, 0.034, 0.024][G.ql]; var u: = jet; var hh: = clampf(1.0 - (q.y - gb) / 40.0, 0.2, 1.0)
	var g: = q + u * minf((q.y - gb) / maxf( - u.y, 0.25), 9.0);g.y = gb + 0.7
	for i in 3 if G.ql > 0 else 2:
		var an: = G.rng.randf() * TAU; var h: = Vector3(cos(an), 0, sin(an)) + Vector3(u.x, 0, u.z) * 1.6 + adir * (0.7 if d.from == "tel" else 0.0); var ww: = i == 0 or age > 0.6
		G.fx.puff(G.fx.PUFF, g + h * kk, h.normalized() * G.rng.randf_range(4, 30) * kk * hh + Vector3(0, G.rng.randf_range(0.2, 3.0), 0), 2.6 * kk, G.rng.randf_range(10.0, 19.0) * kk, G.rng.randf_range(9, 19), (Color(0.74, 0.725, 0.7) if ww else Color(0.55, 0.49, 0.41)) * G.rng.randf_range(0.86, 1.08), 0.95 * hh, 0, 1.15, 0.22)
	if G.rng.randf() < 0.3: G.debris.shard_burst(g, Vector3(0, 6, 0), 2, Color(0.3, 0.26, 0.2, 0.0), 0.07, 9.0 * kk)
var tpt: = -1.0; var tph: = -1.0; var tpm: = 0.0; var cm_: = Vector3.ZERO; var away: = false; var fn_: = Vector3.FORWARD; var ck: = 0.0; var clr: = false; var fpt: = 0.0; var hop_: = false
func _hop(dt: float) -> bool:
	if fpt <= 0.0: return false
	fpt -= dt; var t_: float = 25.0 if k == "fpv" else 40.0;vel = vel.lerp( - adir * d.v * 0.7 + Vector3(0, 5.0 if position.y < gb + t_ else 0.0, 0), minf(1, dt * 1.4));position += vel * dt;dir = vel.normalized();speed = vel.length();pitch = lerpf(pitch, -0.35, dt * 2);_orient()
	var u: = Vector3(position.x - target.x, 0, position.z - target.z).normalized(); var r: float = d.dist * 2.0
	if G.city.big and fpt > 4.3 and G.cam.w == self: G.city.big.pre = Vector2(target.x + u.x * r, target.z + u.z * r)
	if fpt <= 0.0:
		var b: = target + u * r; var bs: = INF
		for q in 16: var c: = target + u.rotated(Vector3.UP, (q / 2) * 0.3 * (1 if q % 2 else -1)) * r;c.y = _top(c, (target - c).normalized() * 0.4) + 12.0; if c.y - target.y + q * 1.5 < bs: bs = c.y - target.y + q * 1.5;b = c
		hop_ = true;global_position = b;dir = Vector3(target.x - b.x, 0, target.z - b.z).normalized();yaw = atan2( - dir.x, - dir.z);vel = dir * d.v * 0.6;pitch = -0.2;sig = b;_orient();reset_physics_interpolation(); if G.city.big: G.city.big.pre = Vector2.INF
		if G.cam.w == self: G.cam.cut_to()
	return true
var stk: = {}
func _smoke(back: float, w: float, col: Color, life: float, seg: = 70.0) -> void : G.fx.streak(stk, position - dir * back, w, col, life, seg)

func _boom(h: Dictionary) -> void :
	state = "dead"; var p: Vector3 = h.p; var p0: = p; if h.b or h.has("u"): p += dir * minf(d.pen, 100.0 if h.b else 2.5);p.y = maxf(p.y, G.city.ghw(p.x, p.z) + 0.8)
	else: p.y = maxf(p.y, G.city.ghw(p.x, p.z) + 0.9)
	if d.has("thermo") and not h.b: p.y += 2.5
	G.city.explode(p, d.r0, dir, {"thermo": d.has("thermo"), "from": p0, "kin": type == "oreshnik", "v": speed})
	if supersonic(): G.snd.at("boom_mid0", p0 + Vector3(0, 20, 0), -3, 1.55, 70);G.snd.q[-1][5] += 0.22
	_end(p)
func _end(p: Vector3) -> void :
	state = "dead"; if eng: eng.queue_free();eng = null
	visible = false;hit.emit(self, p)
	if rail: get_tree().create_timer(45 if d.from == "mlrs" else 25).timeout.connect(_unrail)
func _open() -> void :
	var c: = global_position;G.fx.pop(c, 2.2);G.snd.at("boom_mid1", c, -2, 1.7, 45); var R: float = d.cr; var e: = Vector3(target.x, 0, target.z) + Vector3(dir.x, 0, dir.z) * 8.0; var n: int = d.cluster
	for i in n:
		var a: = G.rng.randf() * TAU; var r: = R * sqrt(G.rng.randf()); var g: = e + Vector3(cos(a) * r, 0, sin(a) * r);G.city.later.append([G.time + G.rng.randf_range(1.6, 3.4), g, 0.95])
	_end(e + Vector3(0, 2, 0))
func _unrail() -> void :
	if car and is_instance_valid(car): car.queue_free()
	car = null
	if rail and is_instance_valid(rail) and (d.from != "mlrs" or lead): rail.queue_free()
	rail = null

func _pp(x: float) -> Vector3:
	var y: float = x * tn - 9.8 * x * x / (2.0 * vx * vx); var l: = 0.0
	if d.has("weave"): var u2: = clampf(x / x0, 0, 1);l = d.weave * sin(u2 * TAU * 1.35 + seed_) * smoothstep(0.1, 0.55, u2);y += d.weave * 0.35 * sin(u2 * TAU * 1.9 + seed_ * 2) * smoothstep(0.12, 0.5, u2)
	return target + adir * x + side * l + Vector3(0, y, 0)
func _at(r: float) -> Vector3:
	var l: = clampf(x0 - r, 0.0, x0); var i: = clampi(tab.bsearch(l) - 1, 0, 95); var p: = _bez((i + clampf((l - tab[i]) / maxf(tab[i + 1] - tab[i], 0.01), 0.0, 1.0)) / 96.0)
	if d.has("weave"): var w: float = r / d.v; var m: = smoothstep(0.5, 3.0, w) * (1.0 - smoothstep(6.0, 9.0, w)) * smoothstep(0.02, 0.4, l / maxf(x0, 1.0)); if m > 0.0: p += (side * sin(w * 1.5 + seed_) + Vector3(0, 0.35 * sin(w * 2.1 + seed_ * 2), 0)) * d.weave * m
	return p
func _path(dt: float) -> void :
	if not old_:
		speed = move_toward(speed, d.v, dt * 150.0);px -= speed * dt
		if px > 0:
			var q: = _at(px);dir = (_at(maxf(px - 4.0, 0.0)) - q).normalized() if px > 4.0 else dir;global_position = q;roll = lerpf(roll, sin(age * 1.4 + seed_) * 0.5, dt)
		else: position += dir * speed * dt
		tl = maxf(px, 0) / speed;_orient(); var nr: bool = G.cam.global_position.distance_to(global_position) < 3000
		if age < 5.0 and d.from != "mlrs" and px > speed * 2.5: _flame(0.7, 6.5); if nr: _smoke(d.len * 0.62, 1.5, Color(0.8, 0.79, 0.77, 0.9), 18, 60)
		elif d.has("glow"): _flame(d.len * 0.13, d.len * 1.7, Color(1, 0.55, 0.25, 0.55), true)
		elif d.has("burn"): _flame(0.5, 4.5)
		else: _flame(0, 0)
		return
	speed = d.v; var a: = _pp(px); var dl: = (_pp(px - 1.0) - a).length()
	if px > 0: px -= speed * dt / maxf(dl, 0.05)
	if px > 0: global_position = _pp(px);dir = (_pp(px - 1.0) - global_position).normalized();roll = lerpf(roll, sin(age * 1.4 + seed_) * 0.5, dt)
	else: position += dir * speed * dt
	tl = maxf(px, 0) * dl / speed;_orient()
	if d.has("glow"): _flame(d.len * 0.13, d.len * (1.7 if type != "oreshnik" else 26.0), Color(1, 0.55, 0.25, 0.55) if type != "oreshnik" else Color(1, 0.86, 0.66, 1), true)
	elif d.has("burn"): _flame(0.5, 4.5)
	trail_t -= dt
	if trail_t <= 0 and not salvo and G.cam.global_position.distance_to(global_position) < 1500: trail_t = 0.03;G.fx.trail(global_position - dir * d.len * 0.8, dir * speed * 0.02, 1.0, Color(0.8, 0.8, 0.8), 2.6)

func _steer(want: Vector3, dt: float, kk: = 1.0) -> void :
	want = want.normalized(); var wh: = Vector2(want.x, want.z).length()
	if wh > 0.05 and Vector2(dir.x, dir.z).length() > 0.05:
		var ya: = atan2(dir.x, dir.z); var dy: = wrapf(atan2(want.x, want.z) - ya, - PI, PI); if absf(dy) > 0.6: ya += 0.6 * signf(dy);want = Vector3(sin(ya) * wh, want.y, cos(ya) * wh)
	var a: = dir.angle_to(want); var mx: float = d.turn * kk * dt; var od: = dir
	if a > 0.0001: dir = dir.slerp(want, minf(1.0, mx / a)).normalized() if a < 3.1 else (dir + Vector3(dir.z, 0, - dir.x) * 0.1).normalized()
	var turn: = od.cross(dir).y / maxf(dt, 0.0001);roll = lerpf(roll, clampf(turn * speed / 9.8 * 0.55, -1.15, 1.15), minf(1, dt * 2.5))
func attack() -> void : att = true
func _cruise(dt: float) -> void :
	var p: = global_position; var vmax: float = d.v; var tg: Vector3 = way[0] if way.size() > 0 else target; var flat: = Vector3(tg.x - p.x, 0, tg.z - p.z); var hd: = flat.length(); var fn: = flat.normalized() if hd > 0.5 else Vector3(dir.x, 0, dir.z).normalized()
	if state != "term" and k != "glide": speed = move_toward(speed, vmax * (0.93 if state == "pop" else 1.0), dt * vmax * 0.25)
	if d.has("weave") and hd > 900.0: fn = fn.rotated(Vector3.UP, 0.1 * sin(age * 1.7 + seed_))
	fn_ = fn
	if d.has("burn"): _flame(0.5, 4.5)
	elif d.snd == "jet": _flame(0, 0)
	if manual:
		var rt: = dir.cross(Vector3.UP).normalized(); var up: = rt.cross(dir); if stick.length() > 0.02: _steer(dir + rt * stick.x * 0.9 + up * stick.y * 0.9, dt, 1.6)
		else: roll = lerpf(roll, 0, dt * 2)
	elif way.size() > 0:
		var rl: = hd
		for i in way.size(): var q: Vector3 = way[i + 1] if i + 1 < way.size() else target;rl += Vector2(q.x - way[i].x, q.z - way[i].z).length()
		if hd < maxf(maxf(speed * 1.6, 60), speed / d.turn * 0.9): way.pop_front()
		_steer(fn + Vector3(0, _alt(p) if k != "glide" else _gl(p, rl), 0), dt)
	elif k == "loiter" and not state in ["term", "run"]:
		var c: = Vector3(p.x - target.x, 0, p.z - target.z); var R: float = maxf(190.0 + d.v * 1.6, 2.2 * d.alt / tan(deg_to_rad(d.dive)))
		if c.length() > R * 1.4: _steer(fn + Vector3(0, _alt(p), 0), dt)
		else:
			att_t += dt; var an: = atan2(c.x, c.z) + 0.35; var q: = Vector3(target.x + sin(an) * R, p.y, target.z + cos(an) * R);_steer((q - p).normalized() + Vector3(0, _alt(p), 0), dt, 1.4)
			if att or att_t > 34.0 or (att_t > 17.0 and _clr(d.dive - 1.0, c.normalized())): state = "run"
	elif not pl and k != "glide" and k != "loiter" and hd > _near(): _steer(fn + Vector3(0, _alt(p), 0), dt)
	elif not pl and k != "loiter" and Vector3(dir.x, 0, dir.z).normalized().dot(fn) < 0.985:
		var tr: float = speed / d.turn; var xq: float = 400.0 if k == "cruise" else (450.0 if k == "glide" else maxf(p.y - target.y, 40.0) * 1.15); var f2: = Vector3(dir.x, 0, dir.z).normalized(); var ct_: = f2.dot(fn)
		if away: away = hd < tr * 2.6 + xq
		elif hd * sqrt(maxf(0.0, 1.0 - ct_ * ct_)) + minf(hd * ct_, 0.0) * 0.3 < tr * 1.15 and hd < tr * 2.4 + xq * 0.6: away = ct_ < 0.9
		_steer((f2 if away else fn) + Vector3(0, _alt(p) if k != "glide" else _gl(p, hd), 0), dt)
	elif not pl: _plan(p, hd)
	else:
		if hd < Xd: state = "term"
		elif k == "cruise" and Hd > y0_ + 25.0 and hd < Xd + Lc: state = "pop"
		if state == "term" and (hd < speed * 0.2 + 8.0 or Vector3(dir.x, 0, dir.z).dot(fn) < 0.0):
			if cm_ == Vector3.ZERO or (target - p).length() > minf(speed * 0.2 + 4.0, 15.0): cm_ = (target - p).normalized();_steer(cm_, dt, 5.0)
			else: _steer(cm_ + Vector3(0, -0.06, 0), dt, 5.0)
		elif hd > Xd + Lc and k != "glide": _steer(fn + Vector3(0, _alt(p), 0), dt)
		else:
			var x1: = maxf(hd - speed * 0.05 - 4.0, 0.0); var sl: = (_prof(x1) - _prof(x1 + 8.0)) / 8.0; var er: = target.y + _prof(hd) - p.y
			var co: float = er / (speed * 0.8 + 10.0); if hd > Xd: co = clampf(er / (speed * 4.0), -0.12, 0.12) if k == "glide" else clampf(co, -0.3, 0.45)
			_steer(fn + Vector3(0, clampf(sl + co, -2.4, 0.5), 0), dt, 2.6)
	speed += ( - dir.y * 9.8 * (1.0 if state == "term" else 0.15)) * dt;speed = clampf(speed, vmax * 0.7, vmax * float(d.get("vd", 1.2)))
	position += dir * speed * dt;_orient()
	if eng: eng.pitch_scale = clampf(speed / vmax, 0.75, 1.75) * (1.0 + 0.012 * sin(age * 7)) if d.snd != "wind" else 1.2 + speed / vmax * 0.6
	trail_t -= dt
	if trail_t <= 0:
		trail_t = 0.05 if d.snd == "jet" else 0.22; var near: bool = G.cam.global_position.distance_to(p) < 300
		if near and d.snd == "jet": G.fx.trail(p - dir * d.len * 0.55, Vector3.ZERO, 0.25, Color(0.42, 0.41, 0.4), 0.8)
		elif near and d.snd == "moped": G.fx.trail(p - dir * d.len * 0.6, Vector3.ZERO, 0.1, Color(0.35, 0.35, 0.36), 0.7)
	if d.has("flares") and state != "term" and age > 1.5:
		flr_t -= dt; if flr_t <= 0: flr_t = 0.42;G.fx.flare(p - dir * 3, dir * speed * 0.45 + side * G.rng.randf_range(-22, 22) + Vector3(0, -6, 0))
var att_t: = 0.0
func _alt(p: Vector3) -> float:
	var a: float = d.alt + G.city.alt0
	if k == "cruise" or d.alt < 200.0:
		if age < tpt or age > tpt + 0.1:
			tpt = age; var st: = 12.0 * maxf(1.0, d.v / 250.0); var ya: = atan2(dir.x, dir.z); var df: = wrapf(atan2(fn_.x, fn_.z) - ya, - PI, PI); var q: = p; var m2: float = G.city.top_height(p.x, p.z)
			for i in 40:
				var s1: float = st * (G.rng.randf() if i == 0 else 1.0); var tn_: = clampf(df, - d.turn * s1 / d.v, d.turn * s1 / d.v);df -= tn_;ya += tn_;q += Vector3(sin(ya), 0, cos(ya)) * s1; if G.city.big or (absf(q.x) < 768 and absf(q.z) < 768): m2 = maxf(m2, G.city.top_height(q.x, q.z))
			if m2 >= tpm or age > tph or age < tph - 1.3: tpm = m2;tph = age + 1.2
		var m: = tpm
		if k == "cruise": a = maxf(d.alt + (G.city.ghw(p.x, p.z) if G.city.big else 0.0), m + 16.0 + d.alt * 0.15) + (26.0 if way.size() > 0 or away else 0.0);return clampf((a - p.y) / (110.0 + d.v * 0.35), - 0.22, 0.5)
		a = maxf(a, m + 35.0)
	return clampf((a - p.y) / 160.0, - 0.25, 0.22)

func _fpv(dt: float) -> void :
	if _hop(dt): return
	bat = maxf(0, bat - dt * 0.55)
	if stick.length() > 0.05 or stick2.length() > 0.05: manual = true
	if not manual:
		var to: = target - global_position; var hz: = Vector3(to.x, 0, to.z); var wy: = atan2( - to.x, - to.z); if clr and cm_ == Vector3.ZERO and to.length() < 12.0: cm_ = to.normalized()
		if cm_ == Vector3.ZERO: yaw = lerp_angle(yaw, wy, dt * 2.5)
		var want: Vector3 = to.normalized() * d.v * 0.75
		ck -= dt; if to.length() > 25.0: cm_ = Vector3.ZERO
		if cm_ != Vector3.ZERO: want = (cm_ + Vector3(0, -0.12, 0)).normalized() * d.v * 0.75
		elif ck <= 0.0: ck = 0.2;clr = hz.length() < 220.0 and G.city.trace(global_position, target - to.normalized() * minf(7.0, to.length() * 0.5), 0.4, true).is_empty()
		if not clr and cm_ == Vector3.ZERO:
			var u: = hz.normalized(); var m: float = target.y + 6.0
			for q in [0.0, 6.0, 14.0, 24.0, 36.0, 50.0]:
				if q < hz.length() - 5.0: for e: float in [-1.6, 0.0, 1.6]: m = maxf(m, G.city.top_height(position.x + u.x * q - u.z * e, position.z + u.z * q + u.x * e) + 6.0)
			var up: float = m - global_position.y;want = u * d.v * 0.75 * clampf(1.0 - (up - 3.0) / 14.0, 0.0, 1.0);want.y = clampf(up * 1.2, -8.0, 13.0)
		var ov: = vel;vel = vel.lerp(want, minf(1, dt * 2.2)); var ac: = (vel - ov) / maxf(dt, 0.001);pitch = lerpf(pitch, - clampf(0.16 + vel.length() * 0.016 + ac.dot(Vector3( - sin(yaw), 0, - cos(yaw))) * 0.03, - 0.3, 0.95), dt * 3)
	else:

		yaw -= stick2.x * dt * 2.3;pitch = lerpf(pitch, - stick.y * 0.85, minf(1, dt * 6));roll = lerpf(roll, - stick.x * 0.75, minf(1, dt * 6));yaw -= stick.x * dt * 0.75
		var f: = Vector3( - sin(yaw), 0, - cos(yaw)); var r: = Vector3(cos(yaw), 0, - sin(yaw)); var acc: Vector3 = (f * ( - sin(pitch)) + r * ( - sin(roll)) * 0.77) * d.v; var hv: = Vector3(vel.x, 0, vel.z);hv += (acc - hv * 0.92 * (1.0 + hv.length() * 0.004)) * dt
		vel = Vector3(hv.x, lerpf(vel.y, stick2.y * 15.0, minf(1, dt * 3.2)), hv.z)
	if vel.length() > 1: dir = vel.normalized()
	var gu: = Vector3(sin(age * 2.3 + seed_) + 0.5 * sin(age * 5.1), 0.5 * sin(age * 3.3), cos(age * 2.7 + seed_)) * 0.35
	position += (vel + gu) * dt;speed = vel.length();_orient()
	if eng: eng.pitch_scale = clampf(0.85 + absf(stick2.y) * 0.35 + absf(pitch) * 0.4 + G.rng.randf() * 0.03, 0.7, 1.9) * (1.0 if type == "fpv" else 0.8)
	if bat <= 0: vel.y -= 20 * dt
func _drop(dt: float) -> void :
	if _hop(dt): return
	drop_t -= dt; if stick.length() > 0.05 or stick2.length() > 0.05: manual = true
	var want: = Vector3.ZERO; var top: float = maxf(d.alt + G.city.ghw(target.x, target.z), G.city.top_height(target.x, target.z) + 30)
	if not manual:
		var to: = Vector3(target.x - position.x, 0, target.z - position.z); var home: = ammo <= 0
		if home: to = - to if to.length() > 0.5 else adir
		want = to.normalized() * minf(d.v, to.length() * 0.6 if not home else d.v);yaw = lerp_angle(yaw, atan2( - to.x, - to.z), dt * 0.8) if to.length() > 8 else yaw
		if position.y < top - 6 and to.length() > 25: want *= 0.12
		if to.length() < 2.5 and drop_t <= 0 and not home: release()
		if home and to.length() > 260: _end(target);return
	else:
		yaw -= stick2.x * dt * 1.3; var f: = Vector3( - sin(yaw), 0, - cos(yaw)); var r: = Vector3(cos(yaw), 0, - sin(yaw));want = (f * stick.y + r * stick.x) * d.v
	var ov: = vel; var hv: = Vector3(vel.x, 0, vel.z).lerp(want, minf(1, dt * 1.1)); var vy: float = (clampf((top - position.y) * 0.6, -5, 7) if not manual else stick2.y * 7.0); if position.y < G.city.top_height(position.x, position.z) + 6 and not manual: vy = 7
	vel = Vector3(hv.x, lerpf(vel.y, vy, dt * 2), hv.z); var ac: = (vel - ov) / maxf(dt, 0.001); var lf: = Basis(Vector3.UP, - yaw) * (ac * 0.05 + hv * 0.012);pitch = lerpf(pitch, clampf(lf.z, - 0.4, 0.4), dt * 4);roll = lerpf(roll, clampf( - lf.x, - 0.4, 0.4), dt * 4)
	position += (vel + Vector3(sin(age * 1.7 + seed_), 0.3 * sin(age * 2.3), cos(age * 1.3)) * 0.25) * dt;speed = vel.length();dir = Vector3( - sin(yaw), 0, - cos(yaw));_orient();bat = maxf(0, bat - dt * 0.3)
	if eng: eng.pitch_scale = 0.62 + 0.03 * sin(age * 3) + absf(vel.y) * 0.012
func release() -> void :
	if ammo <= 0 or drop_t > 0 or k != "drop": return
	ammo -= 1;drop_t = 1.5;G.main.drop_bomb(self)
func signal_q() -> float:
	if d.has("fiber"): return 1.0
	return clampf(1.12 - (global_position.distance_to(sig) if sig != Vector3.INF else 0.0) / 900.0 - (0.35 if G.city.building_at(global_position) != null and global_position.y < G.city.top_height(position.x, position.z) else 0.0), 0.05, 1)
