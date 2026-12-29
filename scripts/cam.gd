class_name Cam extends Camera3D
var mode: = "orbit"; var pf: = 0; var w: Weapon; var foc: = Vector3.ZERO; var az: = 0.6; var el: = 0.35; var dist: = 120.0; var look: = Vector2.ZERO; var shake: = 0.0; var t: = 0.0; var expo: = 1.0; var spot: = Vector3.ZERO; var zoom: = 1.0; var track: = true; var imp: = Vector3.ZERO; var mv: = Vector2.ZERO; var mapc: = Vector2.ZERO; var mapz: = 420.0; var pos_s: = Vector3.ZERO; var bas: = Basis(); var clean: = false; var up_v: = 0.0; var lastp: = Vector3.ZERO; var nz: = FastNoiseLite.new(); var sway: = Vector2.ZERO
func punch(k: float) -> void : shake = minf(shake + k, 2.2)
var gu: = Vector3.ZERO; var guv: = Vector3.ZERO
func gust(from: Vector3, k: float) -> void :
	guv += (global_position - from).normalized() * k * 5.0;punch(k * 1.1)
func set_mode(m: String) -> void :
	mode = m
	if not m in ["cctv", "dash"]: look = Vector2.ZERO
	zoom = 1.0;projection = PROJECTION_PERSPECTIVE;near = 0.12;far = 5200 if G.city == null or G.city.big == null else 12000;cull_mask = 1048575
	match m:
		"map": projection = PROJECTION_ORTHOGONAL;near = 1;far = 1200;pf = 5
		"phone": pf = 0
		"cctv": pf = 1
		"dash": pf = 0
		"nose": pf = (2 if w.k == "fpv" and not w.d.has("fiber") else (3 if w.k in ["fpv", "drop", "loiter"] else 4)) if w and is_instance_valid(w) else 3
		"chase": pf = 3; if w and is_instance_valid(w): pos_s = - w.dir * w.d.len * 3 + Vector3(0, w.d.len * 0.7, 0)
		"impact": pf = 0
		_: pf = 5 if clean else 0
func cut_to() -> void :
	expo = 0.02;shake = 0; if w and is_instance_valid(w): pos_s = - w.dir * maxf(w.d.len * 1.9, 1.3) * 1.5 + Vector3(0, w.d.len * 0.6, 0)
func drag(r: Vector2) -> void :
	var s: float = G.main.cfg.sens * 0.0032 / zoom; if G.main.cfg.invert: r.y = - r.y
	if mode == "map":
		mapc -= r * mapz / get_viewport().get_visible_rect().size.y; if G.city.big: mapc = mapc.clamp(Vector2(-9216, -6912), Vector2(9216, 6912))
	elif mode in ["orbit", "impact"]: az -= r.x * s * 1.3;el = clampf(el + r.y * s, - 0.15, 1.5)
	else: look += Vector2( - r.x, - r.y) * s;look.y = clampf(look.y, -1.2, 1.3);track = false
func pinch(k: float) -> void :
	if mode == "map": mapz = clampf(mapz / k, 90, 15000 if G.city.big else 1560)
	elif mode in ["orbit", "impact"]: dist = clampf(dist / k, 12, 900)
	else: zoom = clampf(zoom * k, 1, 7)
func hand(a: float, f: float) -> Vector3: return Vector3(nz.get_noise_2d(t * f * 60, 0), nz.get_noise_2d(0, t * f * 60 + 50), nz.get_noise_2d(t * f * 50 + 9, 33)) * a
func step(dt: float, rdt: float) -> void :
	t += rdt;shake = maxf(0, shake - rdt * (1.1 + shake * 1.2)); var p: = global_position; var b: = global_basis; var fv: = 62.0; var sh: = 1.0
	match mode:
		"map":
			p = Vector3(mapc.x, 600, mapc.y);b = Basis(Vector3.RIGHT, - PI / 2);size = mapz;global_transform = Transform3D(b, p);expo = 1.0;return
		"orbit", "impact":
			foc += Basis(Vector3.UP, az) * Vector3(mv.x, 0, - mv.y) * dist * 0.7 * rdt;foc.x = clampf(foc.x, -9200 if G.city.big else -800, 9200 if G.city.big else 800);foc.z = clampf(foc.z, -6900 if G.city.big else -800, 6900 if G.city.big else 800); if G.city.big: foc.y = maxf(foc.y, G.city.big.h(foc.x, foc.z) + 2.0)
			var d: = Vector3(sin(az) * cos(el), sin(el), cos(az) * cos(el));p = foc + d * dist; var g: float = G.city.top_height(p.x, p.z) + 1.6 if G.city.blds.size() > 0 or G.city.umap else 1.6;p.y = maxf(p.y, g);b = Basis.looking_at(foc - p + Vector3(0, 0.01, 0));fv = 50;sh = 0.55
		"chase":
			if w and is_instance_valid(w) and w.lcam != Vector3.INF and w.state in ["prep", "launch"]:
				p = w.lcam; var pd: Vector3 = w.start; if w.rig and is_instance_valid(w.rig): pd = w.rig.global_position + Vector3(0, 1.6, 0) + (w.rig.adir_ * 2.5 if w.d.from in ["tel", "mlrs"] else Vector3.ZERO)
				var wp: Vector3 = w.global_position; var kk: = 0.62 if w.state == "prep" else 0.55 * (1.0 - smoothstep(0.9, 2.3, w.age)); if w.d.from == "mlrs" and w.state == "launch": kk = 1.0 - smoothstep(0.25, 1.1, w.age)
				var aim: = wp.lerp(pd, kk); var ld: Vector3 = aim - p; var lb: = Basis.looking_at(ld.normalized());b = Basis(b.get_rotation_quaternion().slerp(lb.get_rotation_quaternion(), 1 - exp( - rdt * 7))) if b.z.dot(lb.z) > 0.2 else lb
				var need: = rad_to_deg(ld.normalized().angle_to((wp - p).normalized())) * 2.3 + rad_to_deg(w.d.len / maxf((wp - p).length(), 4.0)) * 1.1;fv = clampf(maxf(need, (900.0 if w.d.from != "rail" else 430.0) / maxf(ld.length(), 8)), 24, 74) if w.d.from in ["tel", "mlrs", "rail"] else clampf(420.0 / maxf(ld.length(), 6), 24, 60);sh = 0.9
			elif w and is_instance_valid(w) and w.d.from == "air" and w.car and is_instance_valid(w.car) and w.state in ["prep", "launch"]:
				var S: float = {"p_tu95": 30.0, "p_tu22": 25.0}.get(w.d.carrier, 14.0); var u: = smoothstep(0.4, 3.4, w.age) if w.state == "launch" else 0.0; var sg: = 1.0 if G.city.TOD[G.city.tod].dir.dot(w.side) >= 0.0 else -1.0
				p = w.global_position + w.side * sg * lerpf(S, S * 0.45, u) - w.adir * lerpf(S * 0.35, - S * 0.35, u) + Vector3(0, lerpf( - S * 0.16, S * 0.1, u), 0);b = Basis.looking_at(w.global_position.lerp(w.car.global_position, 0.45 * (1.0 - smoothstep(0.1, 1.3, w.age) if w.state == "launch" else 1.0)) - p) * Basis.from_euler(Vector3(look.y, look.x, 0));pos_s = p - w.global_position;fv = 56;sh = 0.35
			elif w and is_instance_valid(w) and w.state != "dead":
				var L: float = maxf(w.d.len * 1.9, 1.3); var h: = w.dir;h.y *= 0.6; var want: = - h.normalized() * L * 1.5 + Vector3(0, L * 0.36, 0);pos_s = want if pos_s.length() > L * 4 else pos_s.lerp(want, 1 - exp( - dt * 3.2));p = w.global_position + pos_s;p.y = maxf(p.y, 0.5 + (G.city.big.h(p.x, p.z) if G.city.big else 0.0));b = Basis.looking_at(w.global_position + w.dir * L * 1.2 - p) * Basis.from_euler(Vector3(look.y, look.x, 0));fv = 64;sh = 0.35
		"nose":
			if w and is_instance_valid(w) and w.state != "dead": p = w.nose();b = w.body.global_basis; if w.k == "fpv": b = b.orthonormalized() * Basis(Vector3.RIGHT, 0.42);p = w.global_position + b * Vector3(0, 0.05, - 0.14 * w.d.get("scale", 1.0) - 0.02)
			if w and is_instance_valid(w) and w.k == "drop": b = Basis(Vector3.UP, w.yaw) * Basis(Vector3.RIGHT, -1.45 + look.y * 0.6);p = w.global_position + Vector3(0, - 0.55, 0)
			fv = 98.0 if w and w.k == "fpv" else 46.0;sh = 0.5
		"phone", "dash", "cctv":
			p = spot; var tgt: = imp; if w and is_instance_valid(w) and w.state in ["cruise", "term", "launch", "fly"]: tgt = w.global_position
			if track and mode != "cctv" and mode != "dash":
				var dv: = (tgt - p).normalized(); var ya: = atan2( - dv.x, - dv.z); var pi_: = asin(clampf(dv.y, -1, 1));sway.x = lerp_angle(sway.x, ya, 1 - exp( - rdt * 2.6));sway.y = lerpf(sway.y, pi_, 1 - exp( - rdt * 2.6));look = sway
			else: sway = look
			b = Basis.from_euler(Vector3(look.y, look.x, 0)); if mode == "cctv": b = Basis.from_euler(Vector3(look.y, look.x + 0.05 * sin(t * 0.12), 0));fv = {"phone": 60.0, "dash": 78.0, "cctv": 74.0}[mode];sh = {"phone": 1.25, "dash": 0.5, "cctv": 0.35}[mode]
			if mode == "cctv": p += Vector3(0, 0, 0)
	var a: = 0.0
	if mode == "phone" or mode == "impact": a = 0.03
	elif mode == "nose": a = 0.012 if w and w.k != "fpv" else 0.02
	elif mode == "chase": a = 0.008
	elif mode == "orbit" and not clean: a = 0.01
	var e: = hand(a / sqrt(zoom), 0.32) + hand(a * 0.22, 2.2);e += hand(shake * 0.085 * sh, 7.5);b = b * Basis.from_euler(Vector3(e.x, e.y, e.z * 0.8));p += hand(shake * 0.16 * sh, 5.0);guv += ( - gu * 60.0 - guv * 7.0) * rdt;gu += guv * rdt; if mode != "nose": p += gu * sh;b = b * Basis(Vector3.RIGHT, clampf(gu.length(), 0, 0.8) * 0.09)
	var hi: = p.y > (420.0 if G.city.big else 220.0);far = (5200.0 if G.city.big == null else 12000.0) if not hi else 42000.0;near = 0.12 if not hi else 0.6
	for h in G.city.hor: h.visible = p.y < 150.0 and Vector2(p.x, p.z).length() < 1300.0
	fov = lerpf(fov, fv / zoom if mode in ["phone", "dash", "cctv"] else fv, 1 - exp( - rdt * 7));global_transform = Transform3D(b.orthonormalized(), p)

	var fw: = - global_basis.z; var tt: Dictionary = G.city.TOD[G.city.tod]; var sund: float = maxf(0, fw.dot(tt.dir.normalized())); var want: = 1.06 - 0.13 * clampf(fw.y * 1.6, - 0.6, 1) - 0.2 * pow(sund, 6)
	var fd: float = G.fx.flash_pos.distance_to(p); var fa: = maxf(0, fw.dot((G.fx.flash_pos - p).normalized()));want -= G.fx.flash * clampf(220 / (fd + 60), 0, 1.2) * 0.55 * (0.35 + 0.65 * fa);want = clampf(want, 0.33, 1.35)
	expo = lerpf(expo, want, 1 - exp( - rdt * (14.0 if want < expo else 1.7)))
func pick_spots(tgt: Vector3) -> void :

	imp = tgt; var best: Building = null; var bs: = -1000000000.0; var bp: = Vector3.ZERO
	for b in G.city.blds:
		if b.ny < 5 or b.ny > 16: continue
		for sd in 2:
			var fl: = mini(b.ny - 1, 6 if b.ny > 6 else 4);
			for i in range(4, b.nx, 6):
				var l: = Vector3(i * 3.2 + 1.6, fl * 2.8 + 1.62, (b.nz * b.bd + 1.25) if sd == 0 else -1.25); var p: Vector3 = b.transform * l; var to: Vector3 = tgt - p; var d: float = to.length()
				if d < 55 or d > 230: continue
				var n: Vector3 = b.transform.basis * Vector3(0, 0, 1 if sd == 0 else -1); var s: float = n.dot(to.normalized()) * 2 - absf(d - 105) / 90
				if s < bs - 0.05 or n.dot(to.normalized()) < 0.45: continue
				if not G.city.trace(p + n * 0.5, tgt + Vector3(0, 3, 0) - to.normalized() * 14, 0.1, true).is_empty(): s -= 1.6
				if s > bs: bs = s;best = b;bp = p
	spot = bp if best else (G.city.umap.view(tgt, 60, 150, 14.0) if G.city.umap else tgt + Vector3(70, 14, 70))
	var dv: = (tgt - spot).normalized();sway = Vector2(atan2( - dv.x, - dv.z), asin(dv.y));look = sway;track = true
func leafy(p: Vector3, tgt: Vector3) -> bool:
	var d: = (tgt - p);d.y = 0;d = d.normalized()
	for t in G.city.trees:
		if absf(t.c.x - p.x) > 110 or absf(t.c.z - p.z) > 110: continue
		for q in t.L:
			var r: = Vector3(q[1] - p.x, 0, q[2] - p.z); var f: = r.dot(d); var pd: = (r - d * f).length()
			if f > -5 and f < 26 and pd < (4.8 + maxf(f, 0) * 0.55 if f < 13 else 4.0 + f * 0.12): return true
	return false
func cctv_spot(tgt: Vector3) -> void :
	if G.city.umap: _uspot(tgt, 45, 95, 6.5);return
	imp = tgt; var best: = Vector3(1000000.0, 0, 0)
	for p in G.city.layout.props: if p[0] == "lamp": var q: = Vector3(p[1], 7.2, p[2]); var d: = q.distance_to(tgt); if d > 38 and absf(d - 65) < absf(best.distance_to(tgt) - 65) and not leafy(q, tgt) and G.city.trace(q, tgt + (q - tgt).normalized() * 16 + Vector3(0, 2, 0), 0.1, true).is_empty(): best = q
	for a in (96 if best.distance_to(tgt) > 110 else 0):
		var rr: = [62.0, 48.0, 78.0, 95.0][a / 24] as float; var q: = Vector3(tgt.x + sin(a * TAU / 24) * rr, 6.5, tgt.z + cos(a * TAU / 24) * rr); if leafy(q, tgt): continue
		if G.city.building_at(q) == null and G.city.trace(q, tgt + (q - tgt).normalized() * 16 + Vector3(0, 2, 0), 0.1, true).is_empty(): best = q;break
	spot = best; var dv: = (tgt - spot).normalized();look = Vector2(atan2( - dv.x, - dv.z), asin(dv.y) * 0.8)
func _uspot(tgt: Vector3, a: float, b: float, hh: float) -> void :
	imp = tgt;spot = G.city.umap.view(tgt, a, b, hh); var dv: = (tgt - spot).normalized();look = Vector2(atan2( - dv.x, - dv.z), asin(dv.y) * 0.8)
func dash_spot(tgt: Vector3) -> void :
	if G.city.umap: _uspot(tgt, 70, 115, 1.4);return
	imp = tgt; var bd: = 1000000000.0
	for c in G.city.cars: var d: float = absf(c.p.distance_to(tgt) - 85); if d < bd and not leafy(c.p, tgt) and G.city.trace(c.p + Vector3(0, 1.3, 0), tgt + Vector3(0, 8, 0) + (c.p - tgt).normalized() * 18, 0.1, true).is_empty(): bd = d;spot = c.p + Vector3(0, 1.35, 0)
	var dv: = (tgt + Vector3(0, 6, 0) - spot).normalized();spot += dv * 0.9;look = Vector2(atan2( - dv.x, - dv.z), clampf(asin(dv.y), - 0.1, 0.2))
