class_name Mesher

const BW: = 3.2
const FH: = 2.8
static var idx: = PackedInt32Array()
static var cache: = {}
static var mutex: = Mutex.new()
class Buf:
	var v: = PackedVector3Array(); var n: = PackedVector3Array(); var uv: = PackedVector2Array(); var c: = PackedColorArray(); var u2: = PackedVector2Array()
	var gv: = PackedVector3Array(); var gn: = PackedVector3Array(); var guv: = PackedVector2Array(); var gc: = PackedColorArray(); var gu2: = PackedVector2Array()
	func put(t: Tpl, x: Transform3D, tex: Vector2, uo: = Vector2.ZERO) -> void :
		if t.v.size() > 0:
			v.append_array(x * t.v);n.append_array(x * t.n if x.origin == Vector3.ZERO else Transform3D(x.basis, Vector3.ZERO) * t.n)
			uv.append_array(Transform2D(0, uo) * t.uv);c.append_array(t.c)
			var a: = PackedVector2Array();a.resize(t.v.size());a.fill(tex);u2.append_array(a)
		if t.gv.size() > 0:
			gv.append_array(x * t.gv);gn.append_array(Transform3D(x.basis, Vector3.ZERO) * t.gn);guv.append_array(t.guv);gc.append_array(t.gc)
			var a: = PackedVector2Array();a.resize(t.gv.size());a.fill(tex);gu2.append_array(a)
static func init_cache() -> void :
	if idx.size() > 0: return
	var nq: = 60000;idx.resize(nq * 6)
	for i in nq:
		var o: = i * 4; var k: = i * 6
		idx[k] = o;idx[k + 1] = o + 2;idx[k + 2] = o + 1;idx[k + 3] = o;idx[k + 4] = o + 3;idx[k + 5] = o + 2
static func to_mesh(b: Buf, m_op: Material, m_gl: Material) -> ArrayMesh:
	var m: = ArrayMesh.new()
	if b.v.size() > 0:
		var a: = [];a.resize(Mesh.ARRAY_MAX);a[0] = b.v;a[1] = b.n;a[Mesh.ARRAY_TEX_UV] = b.uv;a[Mesh.ARRAY_TEX_UV2] = b.u2;a[Mesh.ARRAY_COLOR] = b.c;a[Mesh.ARRAY_INDEX] = idx.slice(0, b.v.size() / 4 * 6)
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);m.surface_set_material(0, m_op)
	if b.gv.size() > 0:
		var a: = [];a.resize(Mesh.ARRAY_MAX);a[0] = b.gv;a[1] = b.gn;a[Mesh.ARRAY_TEX_UV] = b.guv;a[Mesh.ARRAY_TEX_UV2] = b.gu2;a[Mesh.ARRAY_COLOR] = b.gc;a[Mesh.ARRAY_INDEX] = idx.slice(0, b.gv.size() / 4 * 6)
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);m.surface_set_material(m.get_surface_count() - 1, m_gl)
	return m
static func T(key: String, f: Callable) -> Tpl:
	mutex.lock(); var t = cache.get(key)
	if t == null: t = f.call();cache[key] = t
	mutex.unlock();return t

const WALLT: = {"panel5": [[0.86, 0.83, 0.76, 0], [0.8, 0.8, 0.79, 0], [0.88, 0.8, 0.7, 0], [0.78, 0.82, 0.8, 0]], "panel9": [[0.92, 0.91, 0.88, 1], [0.8, 0.86, 0.9, 1], [0.95, 0.9, 0.8, 1], [0.84, 0.84, 0.82, 0]], 
	"panel16": [[0.86, 0.86, 0.84, 0], [0.9, 0.86, 0.78, 1], [0.8, 0.83, 0.86, 0], [0.88, 0.88, 0.86, 1]], "brick5": [[0.95, 0.92, 0.88, 3], [1.0, 0.98, 0.92, 4], [0.95, 0.93, 0.88, 4], [0.9, 0.86, 0.82, 3]], 
	"tower": [[1.0, 0.98, 0.92, 2], [0.98, 0.9, 0.76, 2], [0.9, 0.94, 0.96, 2], [1.0, 0.95, 0.88, 2]], "shop": [[0.86, 0.85, 0.8, 2], [0.75, 0.78, 0.8, 12], [0.9, 0.86, 0.76, 2], [0.8, 0.8, 0.8, 2]], "school": [[1.0, 0.94, 0.8, 2], [1, 0.94, 0.8, 2], [1, 0.94, 0.8, 2], [1, 0.94, 0.8, 2]], 
	"old": [[0.92, 0.78, 0.5, 2], [0.88, 0.72, 0.62, 2], [0.8, 0.84, 0.72, 2], [0.95, 0.91, 0.82, 2], [0.82, 0.48, 0.36, 3], [0.78, 0.8, 0.82, 2], [0.93, 0.86, 0.66, 2], [1.0, 0.95, 0.9, 3]], "house": [[0.95, 0.94, 0.9, 4], [0.92, 0.86, 0.7, 2], [1.0, 0.92, 0.86, 3], [0.9, 0.9, 0.88, 2], [0.8, 0.86, 0.88, 2], [0.95, 0.93, 0.88, 4], [0.86, 0.8, 0.7, 2], [0.8, 0.5, 0.38, 3]], 
	"plant": [[0.72, 0.72, 0.7, 0], [0.8, 0.78, 0.72, 0], [0.9, 0.84, 0.8, 3], [0.62, 0.68, 0.72, 12]], "admin": [[0.96, 0.9, 0.74, 2]]}
const GAB: = ["old", "house"]
const ROOF: = [[0.46, 0.2, 0.14, 12], [0.42, 0.43, 0.44, 12], [0.36, 0.18, 0.13, 12], [0.28, 0.36, 0.31, 12], [0.5, 0.5, 0.48, 12], [0.52, 0.27, 0.18, 12], [0.33, 0.34, 0.36, 12], [0.44, 0.42, 0.38, 12]]

static func gable(kind: String, tint: int, bd: float, nz: int, k: int, ends: int) -> Tpl:
	return T("gb%s%d_%d_%d_%d_%d" % [kind, tint % 8, int(bd * 10), nz, k, ends], func() -> Tpl:
		var t: = Tpl.new(); var D: = nz * bd; var rh: = D * (0.27 if kind == "old" else 0.36); var q = ROOF[tint % 8]; var rc: = Tpl.lc(q[0], q[1], q[2], q[3]); var wc: = wallc(kind, tint); var ov: = 0.45
		var hy: = func(z: float) -> float: return rh * (1.0 - absf(2.0 * z / D - 1.0))
		var z0: = k * bd; var z1: = (k + 1) * bd; var a: = z0 - (ov if k == 0 else 0.0); var b: = z1 + (ov if k == nz - 1 else 0.0); var xl: = - ov if ends & 1 else 0.0; var xr: = BW + (ov if ends & 2 else 0.0); var P: = [a]
		if a < D / 2 - 0.01 and b > D / 2 + 0.01: P.append(D / 2)
		P.append(b)
		for i in P.size() - 1:
			var p: float = P[i]; var r: float = P[i + 1]; var yp: float = hy.call(p) + 0.05; var yr: float = hy.call(r) + 0.05
			t.quad(Vector3(xl, yr, r - z0), Vector3(xr, yr, r - z0), Vector3(xr, yp, p - z0), Vector3(xl, yp, p - z0), rc);t.quad(Vector3(xl, yp - 0.12, p - z0), Vector3(xr, yp - 0.12, p - z0), Vector3(xr, yr - 0.12, r - z0), Vector3(xl, yr - 0.12, r - z0), Tpl.lc(0.3, 0.24, 0.18, 14))
			var cp: = clampf(p, 0, D); var cr: = clampf(r, 0, D); var u: float = hy.call(cp); var v: float = hy.call(cr)
			if ends & 1: t.quad(Vector3(0, 0, cp - z0), Vector3(0, 0, cr - z0), Vector3(0, v, cr - z0), Vector3(0, u, cp - z0), wc);t.quad(Vector3(xl, yp - 0.14, p - z0), Vector3(xl, yr - 0.14, r - z0), Vector3(xl, yr + 0.04, r - z0), Vector3(xl, yp + 0.04, p - z0), Tpl.lc(0.55, 0.52, 0.46, 15))
			if ends & 2: t.quad(Vector3(BW, 0, cr - z0), Vector3(BW, 0, cp - z0), Vector3(BW, u, cp - z0), Vector3(BW, v, cr - z0), wc);t.quad(Vector3(xr, yr - 0.14, r - z0), Vector3(xr, yp - 0.14, p - z0), Vector3(xr, yp + 0.04, p - z0), Vector3(xr, yr + 0.04, r - z0), Tpl.lc(0.55, 0.52, 0.46, 15))
		if k == 0: t.box(Vector3(xl, hy.call( - ov) - 0.05, - ov - 0.1), Vector3(xr, hy.call( - ov) + 0.07, - ov + 0.02), Tpl.lc(0.48, 0.48, 0.47, 12))
		if k == nz - 1: t.box(Vector3(xl, hy.call( - ov) - 0.05, b - z0 - 0.02), Vector3(xr, hy.call( - ov) + 0.07, b - z0 + 0.1), Tpl.lc(0.48, 0.48, 0.47, 12))
		return t)
static func flue(rh: float) -> Tpl:
	return T("fl%d" % int(rh * 10), func() -> Tpl: var t: = Tpl.new();t.box(Vector3(1.2, - 0.2, - 0.35), Vector3(1.85, rh + 0.9, 0.35), Tpl.lc(0.92, 0.86, 0.8, 3));t.box(Vector3(1.12, rh + 0.9, - 0.43), Vector3(1.93, rh + 1.02, 0.43), Tpl.lc(0.45, 0.45, 0.43, 5));return t)
const ACC: = [[0.52, 0.28, 0.16], [0.22, 0.34, 0.42], [0.34, 0.4, 0.26], [0.6, 0.46, 0.22]]
const BALC: = [[0.4, 0.5, 0.56], [0.6, 0.57, 0.48], [0.46, 0.52, 0.42], [0.62, 0.6, 0.58], [0.5, 0.36, 0.28], [0.66, 0.66, 0.64], [0.36, 0.42, 0.5], [0.55, 0.48, 0.36]]
static func wallc(kind: String, tint: int) -> Color: var w = WALLT[kind][tint % WALLT[kind].size()];return Color(w[0], w[1], w[2], w[3] / 31.0)
static func panel(kind: String, tint: int, type: String, vr: int, w: float) -> Tpl:
	return T("%s%d%s%d_%d" % [kind, tint % 8, type, vr, int(w * 10)], func() -> Tpl: return _panel(kind, tint, type, vr, w))
static func _panel(kind: String, tint: int, type: String, vr: int, w: float) -> Tpl:
	var t: = Tpl.new(); var col: = wallc(kind, tint); var wh: = 0.0 if vr % 4 == 0 else (1.0 if vr % 4 < 3 else 0.6)
	if kind == "tower": wh = 0.85
	var sh: = 3 if vr % 3 == 0 else 2
	match type:
		"X": t.rz(0, 0, w, FH, 0, col)
		"W":
			var hw: = 0.72 if kind != "tower" else 0.92
			t.wall_hole(w, FH, w / 2 - hw, 0.85 if kind != "tower" else 0.6, w / 2 + hw, 2.32, col, sh, wh)
			if vr == 5:
				t.box(Vector3(0.12, 0.1, 0), Vector3(w - 0.12, 0.8, 0.06), Tpl.lc(0.7, 0.62, 0.5, 2), 16)
		"K": t.wall_hole(w, FH, w / 2 - 0.5, 0.95, w / 2 + 0.5, 2.32, col, 2, wh)
		"S": t.wall_hole(w, FH, w / 2 - 0.62, 1.75, w / 2 + 0.62, 2.55, col, 2, 0.2)
		"V":
			t.wall_hole(w, FH, 0.15, 0.35, w - 0.15, 2.35, col, 2, 0.5)
			var a = ACC[vr % 4];t.box(Vector3(0, 2.38, 0), Vector3(w, 2.95, 0.18), Tpl.lc(a[0] * 1.1, a[1] * 1.1, a[2] * 1.1, 15), 16)
		"E":
			t.rz(0, 0, w, FH, 0, col)
			t.box(Vector3(w / 2 - 0.62, -0.45, 0.0), Vector3(w / 2 + 0.62, 1.72, 0.05), Tpl.lc(0.22, 0.2, 0.18, 15), 16)
			t.box(Vector3(w / 2 - 0.52, -0.42, 0.05), Vector3(w / 2 + 0.52, 1.62, 0.09), Tpl.lc(0.3, 0.19, 0.13, 11), 16)
			t.box(Vector3(w / 2 - 1.25, 1.95, 0), Vector3(w / 2 + 1.25, 2.12, 1.7), Tpl.lc(0.72, 0.7, 0.66, 0), 16)
			t.box(Vector3(w / 2 - 1.2, -0.6, 0), Vector3(w / 2 + 1.2, -0.45, 1.7), Tpl.lc(0.62, 0.61, 0.58, 0), 16)
			for sx in [-1.1, 1.0]: t.box(Vector3(w / 2 + sx, -0.5, 1.5), Vector3(w / 2 + sx + 0.1, 1.95, 1.6), Tpl.lc(0.35, 0.37, 0.38, 15))
		"B", "L":
			var glz: = vr >= 3; var dep: = 1.05; var x0: = 0.12; var x1: = w - 0.12; var bk: = Tpl.tn(col, 0.62 if glz else 0.82)

			t.rz(0, 0, 0.45, FH, 0, bk);t.rz(w - 0.45, 0, w, FH, 0, bk);t.rz(0.45, 2.3, w - 0.45, FH, 0, Tpl.tn(bk, 0.75));t.rz(1.25, 0, w - 0.45, 0.85, 0, bk)
			t.glass(Vector3(0.45, 0.08, -0.06), Vector3(1.25, 0.08, -0.06), Vector3(1.25, 2.3, -0.06), Vector3(0.45, 2.3, -0.06), 0.8, 2.2, 1, wh)
			t.glass(Vector3(1.25, 0.85, -0.06), Vector3(w - 0.45, 0.85, -0.06), Vector3(w - 0.45, 2.3, -0.06), Vector3(1.25, 2.3, -0.06), w - 1.7, 1.45, 2, wh)
			var sl: = Tpl.lc(0.66, 0.64, 0.6, 5)
			t.box(Vector3(x0, -0.1, 0), Vector3(x1, 0.05, dep), sl, 16)
			var b = BALC[vr % 8]; if kind == "tower": b = ACC[tint % 4] if vr % 2 else [0.62, 0.62, 0.6]
			var pc: = Tpl.lc(b[0] * 1.25, b[1] * 1.25, b[2] * 1.25, 12 if vr % 2 == 0 else (15 if vr % 4 == 1 else 0))
			var ph: = 1.05
			t.box(Vector3(x0, 0.05, dep - 0.05), Vector3(x1, ph, dep), pc);t.box(Vector3(x0, 0.05, 0), Vector3(x0 + 0.05, ph, dep - 0.05), Tpl.tn(pc, 0.9), 16);t.box(Vector3(x1 - 0.05, 0.05, 0), Vector3(x1, ph, dep - 0.05), Tpl.tn(pc, 0.9), 16)
			t.box(Vector3(x0 - 0.02, ph, dep - 0.07), Vector3(x1 + 0.02, ph + 0.05, dep + 0.02), Tpl.lc(0.42, 0.42, 0.42, 15))
			if glz:
				var fw: = 1.0 if vr % 3 else 0.1
				t.glass(Vector3(x0, ph + 0.05, dep - 0.02), Vector3(x1, ph + 0.05, dep - 0.02), Vector3(x1, 2.55, dep - 0.02), Vector3(x0, 2.55, dep - 0.02), x1 - x0, 1.45, 4, fw)
				t.glass(Vector3(x0, ph, 0), Vector3(x0, ph, dep - 0.02), Vector3(x0, 2.55, dep - 0.02), Vector3(x0, 2.55, 0), dep, 1.45, 1, fw)
				t.glass(Vector3(x1, ph, dep - 0.02), Vector3(x1, ph, 0), Vector3(x1, 2.55, 0), Vector3(x1, 2.55, dep - 0.02), dep, 1.45, 1, fw)
				t.box(Vector3(x0 - 0.04, 2.52, 0), Vector3(x1 + 0.04, 2.7, dep + 0.02), Tpl.lc(0.5, 0.5, 0.5, 12), 16)
			else:

				if vr != 1: t.box(Vector3(x1 - 0.8, 0.05, 0.1), Vector3(x1 - 0.15, 0.8 + 0.3 * vr, 0.5), Tpl.lc(0.45, 0.33, 0.22, 14), 16)
				if vr != 0:
					var cl: = [[0.72, 0.72, 0.7], [0.34, 0.4, 0.52], [0.55, 0.25, 0.22], [0.7, 0.66, 0.55]]
					for q in 4:
						var c2 = cl[(q + vr) % 4]; var xx: = x0 + 0.2 + q * 0.62
						t.quad(Vector3(xx, 1.25 + 0.1 * q, dep - 0.15), Vector3(xx + 0.5, 1.25 + 0.1 * q, dep - 0.13), Vector3(xx + 0.5, 2.05, dep - 0.15), Vector3(xx, 2.05, dep - 0.15), Tpl.lc(c2[0], c2[1], c2[2], 15))
						t.quad(Vector3(xx + 0.5, 1.25 + 0.1 * q, dep - 0.16), Vector3(xx, 1.25 + 0.1 * q, dep - 0.16), Vector3(xx, 2.05, dep - 0.16), Vector3(xx + 0.5, 2.05, dep - 0.16), Tpl.lc(c2[0] * 0.7, c2[1] * 0.7, c2[2] * 0.7, 15))
	return t
static func parapet(kind: String, tint: int, w: float) -> Tpl:
	return T("par%s%d%d" % [kind, tint % 8, int(w * 10)], func() -> Tpl:
		var t: = Tpl.new(); var c: = wallc(kind, tint); var hh: = 0.55 if kind != "tower" else 1.1
		t.rz(0, - 0.05, w, hh, 0.03, c);t.box(Vector3(0, hh, -0.32), Vector3(w, hh + 0.06, 0.09), Tpl.lc(0.42, 0.43, 0.44, 12));t.quad(Vector3(w, 0, -0.25), Vector3(0, 0, -0.25), Vector3(0, hh, -0.25), Vector3(w, hh, -0.25), Tpl.lc(0.6, 0.6, 0.6, 10));return t)
static func plinth(w: float) -> Tpl:
	return T("pl%d" % int(w * 10), func() -> Tpl:
		var t: = Tpl.new();t.box(Vector3(0, -0.6, -0.1), Vector3(w, 0.02, 0.05), Tpl.lc(0.5, 0.49, 0.47, 2), 16 | 1 | 2);t.box(Vector3(w / 2 - 0.3, -0.42, 0.05), Vector3(w / 2 + 0.3, -0.15, 0.055), Tpl.lc(0.04, 0.04, 0.04, 15), 16);return t)
static func roofbox() -> Tpl:
	return T("rb", func() -> Tpl:
		var t: = Tpl.new();t.box(Vector3(0.2, 0, -1.6), Vector3(3.0, 2.3, 1.6), Tpl.lc(0.8, 0.79, 0.75, 0));t.box(Vector3(0.05, 2.3, -1.8), Vector3(3.15, 2.42, 1.8), Tpl.lc(0.5, 0.5, 0.5, 10))
		t.box(Vector3(1.2, 0, 1.6), Vector3(2.0, 1.95, 1.64), Tpl.lc(0.32, 0.22, 0.16, 11));
		for x in [-1.6, 4.4]: t.box(Vector3(x, 0, -0.3), Vector3(x + 0.7, 1.2, 0.4), Tpl.lc(0.95, 0.92, 0.88, 3));t.box(Vector3(x - 0.1, 1.2, -0.4), Vector3(x + 0.8, 1.28, 0.5), Tpl.lc(0.4, 0.4, 0.4, 12))
		t.box(Vector3(1.4, 2.42, 0), Vector3(1.45, 6.2, 0.05), Tpl.lc(0.4, 0.4, 0.4, 12));
		for y in [4.6, 5.1, 5.6, 6.0]: t.box(Vector3(0.8, y, 0.01), Vector3(2.0, y + 0.025, 0.035), Tpl.lc(0.5, 0.5, 0.5, 12))
		return t)

static func rnd(s: int) -> RandomNumberGenerator: var r: = RandomNumberGenerator.new();r.seed = s;return r

static func jag(vr: int, w: float, layer: int) -> Tpl:
	return T("jag%d_%d_%d" % [vr, int(w * 10), layer], func() -> Tpl:
		var t: = Tpl.new(); var r: = rnd(vr * 77 + 5); var N: = 9; var e: = []; var amp: = r.randf_range(0.35, 1.35)
		for i in N + 1: e.append(maxf(0.03, amp * (0.5 + 0.5 * sin(i * r.randf_range(0.5, 1.1) + vr * 2.0)) * r.randf_range(0.35, 1.1)))
		var br: = Tpl.lc(0.78, 0.76, 0.72, 5); var th: = 0.22
		for i in N:
			var x0: = w * i / N; var x1: = w * (i + 1) / N; var a: float = e[i]; var b: float = e[i + 1]; var dp: = -0.05 * a; var dq: = -0.05 * b
			t.quad(Vector3(x0, dp, a), Vector3(x1, dq, b), Vector3(x1, 0, 0), Vector3(x0, 0, 0), Tpl.lc(0.75, 0.72, 0.68, layer))
			t.quad(Vector3(x0, - th, 0), Vector3(x1, - th, 0), Vector3(x1, - th + dq, b * 0.86), Vector3(x0, - th + dp, a * 0.86), Tpl.lc(0.42, 0.41, 0.39, 5))
			t.quad(Vector3(x0, - th + dp, a * 0.86), Vector3(x1, - th + dq, b * 0.86), Vector3(x1, dq, b), Vector3(x0, dp, a), br)
			if r.randf() < 0.75:
				var x: = (x0 + x1) / 2; var z: = minf(a, b); var l: = r.randf_range(0.25, 0.95); var dr: = r.randf_range( - 0.5, 0.12) * l; var sx: = r.randf_range( - 0.2, 0.2); var y: = -0.12
				t.quad(Vector3(x - 0.012, y, z * 0.7), Vector3(x + 0.012, y, z * 0.7), Vector3(x + sx + 0.012, y + dr, z + l), Vector3(x + sx - 0.012, y + dr, z + l), Tpl.lc(0.42, 0.3, 0.24, 11))
				t.quad(Vector3(x, y - 0.012, z * 0.7), Vector3(x + sx, y + dr - 0.012, z + l), Vector3(x + sx, y + dr + 0.012, z + l), Vector3(x, y + 0.012, z * 0.7), Tpl.lc(0.38, 0.27, 0.22, 11))
				t.quad(Vector3(x, y + 0.012, z * 0.7), Vector3(x + sx, y + dr + 0.012, z + l), Vector3(x + sx, y + dr - 0.012, z + l), Vector3(x, y - 0.012, z * 0.7), Tpl.lc(0.38, 0.27, 0.22, 11))
		return t)

static func part(vr: int, w: float, layer: int, k: float) -> Tpl:
	return T("pt%d_%d_%d_%d" % [vr, int(w * 10), layer, int(k * 10)], func() -> Tpl:
		var t: = Tpl.new(); var c: = Tpl.lc(k, k, k * 0.98, layer); var y0: = 0.11; var y1: = FH - 0.11
		if vr == 0:
			t.rz(0, y0, w, y1, 0, c)
		else:
			var r: = rnd(vr * 31 + int(w * 10)); var N: = 8
			for i in N:
				var x0: = w * i / N; var x1: = w * (i + 1) / N; var f: = float(i) / N
				var top: = y1 if vr == 1 and (f < 0.35 or f > 0.75) else lerpf(y1, y0 + 0.3, clampf(f * 1.4 + r.randf_range( - 0.15, 0.15), 0, 1)) if vr == 2 else r.randf_range(0.3, 0.9)
				var tp2: = clampf(top + r.randf_range( - 0.25, 0.25), y0 + 0.05, y1)
				if top >= y1 - 0.01: tp2 = y1
				t.quad(Vector3(x0, y0, 0), Vector3(x1, y0, 0), Vector3(x1, tp2, 0), Vector3(x0, minf(top, y1), 0), c)
				if top < y1 - 0.02: t.quad(Vector3(x0, minf(top, y1), 0), Vector3(x1, tp2, 0), Vector3(x1, tp2, -0.14), Vector3(x0, minf(top, y1), -0.14), Tpl.lc(0.8, 0.78, 0.74, 5))
			if vr == 1: t.quad(Vector3(w * 0.35, y1 - 0.4, 0), Vector3(w * 0.75, y1 - 0.25, 0), Vector3(w * 0.75, y1, 0), Vector3(w * 0.35, y1, 0), c)
		return t)
static func innerw(layer: int) -> Tpl:
	return T("iw%d" % layer, func() -> Tpl:
		var t: = Tpl.new(); var c: = Tpl.lc(0.6, 0.6, 0.6, layer);t.rz(0, 0.11, BW, 0.85, 0, c);t.rz(0, 2.32, BW, FH - 0.11, 0, c);t.rz(0, 0.85, 0.88, 2.32, 0, c);t.rz(BW - 0.88, 0.85, BW, 2.32, 0, c);return t)
static func flr(layer: int, w: float, d: float, up: bool, k: float) -> Tpl:
	return T("fl%d_%d_%d_%s_%d" % [layer, int(w * 10), int(d * 10), up, int(k * 10)], func() -> Tpl:
		var t: = Tpl.new(); var c: = Tpl.lc(k, k, k, layer)
		if up: t.quad(Vector3(0, 0, d), Vector3(w, 0, d), Vector3(w, 0, 0), Vector3(0, 0, 0), c)
		else: t.quad(Vector3(0, 0, 0), Vector3(w, 0, 0), Vector3(w, 0, d), Vector3(0, 0, d), c)
		return t)
static func furn(vr: int) -> Tpl:
	return T("fu%d" % vr, func() -> Tpl:
		var t: = Tpl.new(); var r: = rnd(vr * 13 + 1); var wood: = Tpl.lc(0.75, 0.7, 0.66, 14); var fab: = [[0.4, 0.18, 0.14], [0.24, 0.3, 0.24], [0.42, 0.36, 0.26], [0.22, 0.24, 0.34]]; var f = fab[vr % 4]; var fc: = Tpl.lc(f[0], f[1], f[2], 15)
		if vr % 3 != 2:
			t.box(Vector3(0.25, 0.1, 0.6), Vector3(1.05, 0.5, 2.7), fc, 4);t.box(Vector3(0.14, 0.1, 0.6), Vector3(0.38, 0.95, 2.7), Tpl.tn(fc, 0.85), 4)
			t.box(Vector3(2.45, 0.1, 0.3), Vector3(3.05, 2.15, 1.7), wood, 4);t.box(Vector3(2.5, 0.1, 2.4), Vector3(3.05, 0.65, 3.6), wood, 4);t.box(Vector3(2.65, 0.7, 2.6), Vector3(2.75, 1.25, 3.4), Tpl.lc(0.03, 0.03, 0.03, 15), 4)
			t.box(Vector3(1.0, 0.12, 3.2), Vector3(2.0, 0.14, 4.6), Tpl.lc(0.42, 0.18, 0.15, 7), 4)
		else:
			t.box(Vector3(0.14, 0.1, 0.4), Vector3(0.74, 0.95, 2.9), Tpl.lc(0.7, 0.69, 0.64, 15), 4);t.box(Vector3(0.14, 1.5, 0.4), Vector3(0.48, 2.2, 2.6), Tpl.lc(0.6, 0.48, 0.34, 14));t.box(Vector3(0.14, 0.1, 3.1), Vector3(0.78, 1.75, 3.75), Tpl.lc(0.82, 0.82, 0.8, 15), 4)
			t.box(Vector3(1.7, 0.75, 1.6), Vector3(2.7, 0.8, 2.6), wood);t.box(Vector3(2.15, 0.1, 2.05), Vector3(2.25, 0.75, 2.15), wood);t.box(Vector3(1.5, 0.1, 2.8), Vector3(1.95, 0.55, 3.2), wood, 4)
		t.box(Vector3(1.0, 0.2, 0.12), Vector3(2.2, 0.75, 0.24), Tpl.lc(0.72, 0.71, 0.66, 12))
		return t)
static func rubb(vr: int) -> Tpl:
	return T("rl%d" % vr, func() -> Tpl:
		var t: = Tpl.new(); var r: = rnd(vr * 91 + 3)
		for i in 9:
			var p: = Vector3(r.randf_range(0.2, 3.0), 0, r.randf_range(0.3, 5.0)); var s: = Vector3(r.randf_range(0.1, 0.45), r.randf_range(0.05, 0.22), r.randf_range(0.1, 0.5)); var b: = Tpl.new();b.box( - s, s, Tpl.lc(0.75, 0.73, 0.69, 5 if i % 3 else 3)); var x: = Transform3D(Basis(Vector3(r.randf_range(-1, 1), r.randf_range(-1, 1), 0.2).normalized(), r.randf_range(0, 1.2)), p + Vector3(0, s.y * 0.7, 0))
			b.v = x * b.v;b.n = Transform3D(x.basis, Vector3.ZERO) * b.n;t.add(b)
		return t)
static func col_type(kind: String, i: int, side: int, j: int, nx: int) -> String:
	var s: = i % 6
	match kind:
		"shop": return "V" if side == 0 else ("W" if i % 3 == 0 else "X")
		"old", "admin":
			if side == 0 and j == 0 and i == nx / 2: return "E"
			return "B" if kind == "old" and side == 0 and j > 0 and i % 4 == 2 and nx > 5 else "W"
		"house": return "E" if side == 0 and i == 1 else ("K" if side == 1 and i == 1 else "W")
		"plant": return ("X" if i % 5 == 4 else "V") if j % 2 == 0 else ("X" if i % 5 == 4 else "S")
		"school": return "E" if side == 0 and j == 0 and i == nx / 2 else "W"
		"tower":
			if side == 0 and i == nx / 2 and j == 0: return "E"
			return ["L", "W", "W", "L"][i % 4] if j > 0 else "V"
		"panel16":
			if side == 0 and i == nx / 2: return "E" if j == 0 else "S"
			return ["B", "W", "W", "K", "B"][i % 5]
		_:
			if side == 0 and s == 2: return "E" if j == 0 else "S"
			if s == 0 or s == 4: return "B" if j > 0 else "W"
			return "K" if s == 3 else "W"

static func build(b, A: PackedByteArray, WL: PackedByteArray, i0: int, i1: int, j0: int, j1: int, out: Buf) -> void :
	var nx: int = b.nx; var ny: int = b.ny; var nz: int = b.nz; var bd: float = b.bd; var kind: String = b.kind; var tint: int = b.tint; var ox: int = b.ox; var oy: int = b.oy; var id: int = b.id
	var layerw: int = WALLT[kind][tint % WALLT[kind].size()][3]
	var R180: = Basis(Vector3.UP, PI); var RL: = Basis(Vector3.UP, - PI / 2); var RR: = Basis(Vector3.UP, PI / 2)
	for j in range(j0, j1): for k in nz: for i in range(i0, i1):
		var c: = i + nx * (k + nz * j)
		if not A[c]: continue
		var o: = Vector3(i * BW, j * FH, k * bd); var tex: = Vector2(ox + i + nx * k, oy + j) + Vector2(0.25, 0.25)
		var w: = WL[c]; var ext: = (1 if k == nz - 1 else 0) | (2 if k == 0 else 0) | (4 if i == 0 else 0) | (8 if i == nx - 1 else 0)
		var dead: = 0
		if k < nz - 1 and not A[c + nx]: dead |= 1
		if k > 0 and not A[c - nx]: dead |= 2
		if i > 0 and not A[c - 1]: dead |= 4
		if i < nx - 1 and not A[c + 1]: dead |= 8
		if j < ny - 1 and not A[c + nx * nz]: dead |= 16
		if j > 0 and not A[c - nx * nz]: dead |= 32
		var hh: = int(G.h(i + id * 131, j, k) * 4096.0)

		if ext & 1 and not w & 1:
			var ty: = col_type(kind, i, 0, j, nx);out.put(panel(kind, tint, ty, _vr(ty, hh, kind), BW), Transform3D(Basis.IDENTITY, o + Vector3(0, 0, bd)), tex, Vector2(o.x, o.y))
			if j == 0: out.put(plinth(BW), Transform3D(Basis.IDENTITY, o + Vector3(0, 0, bd)), tex)
		if ext & 2 and not w & 2:
			var ty: = col_type(kind, i, 1, j, nx);out.put(panel(kind, tint, ty, _vr(ty, hh / 3, kind), BW), Transform3D(R180, o + Vector3(BW, 0, 0)), tex, Vector2( - o.x - BW, o.y))
			if j == 0: out.put(plinth(BW), Transform3D(R180, o + Vector3(BW, 0, 0)), tex)
		if ext & 4 and not w & 4:
			var ty: = "W" if (kind == "tower" and k % 2 == 1) else ("K" if kind == "panel16" and k == 1 else "X");out.put(panel(kind, tint, ty, 1, bd), Transform3D(RL, o), tex, Vector2(1024.0, o.y))
			if j == 0: out.put(plinth(bd), Transform3D(RL, o), tex)
		if ext & 8 and not w & 8:
			var ty: = "W" if (kind == "tower" and k % 2 == 0) else ("K" if kind == "panel16" and k == 1 else "X");out.put(panel(kind, tint, ty, 1, bd), Transform3D(RR, o + Vector3(BW, 0, bd)), tex, Vector2(1024.0, o.y))
			if j == 0: out.put(plinth(bd), Transform3D(RR, o + Vector3(BW, 0, bd)), tex)

		if j == ny - 1 and kind in GAB:
			out.put(gable(kind, tint, bd, nz, k, (1 if i == 0 else 0) | (2 if i == nx - 1 else 0)), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, 0)), tex, Vector2(o.x, o.z))
			if k == 0 and (i % 4 == 1): out.put(flue(nz * bd * (0.27 if kind == "old" else 0.36)), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, nz * bd * 0.5)), tex)
		elif j == ny - 1:
			out.put(flr(10, BW, bd, true, 1.0), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, 0)), tex, Vector2(o.x, o.z))
			if ext & 1: out.put(parapet(kind, tint, BW), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, bd)), tex, Vector2(o.x, 0))
			if ext & 2: out.put(parapet(kind, tint, BW), Transform3D(R180, o + Vector3(BW, FH, 0)), tex, Vector2(o.x, 0))
			if ext & 4: out.put(parapet(kind, tint, bd), Transform3D(RL, o + Vector3(0, FH, 0)), tex)
			if ext & 8: out.put(parapet(kind, tint, bd), Transform3D(RR, o + Vector3(BW, FH, bd)), tex)
			if k == 0 and i % 6 == 2 and nz > 1 and kind != "shop": out.put(roofbox(), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, bd)), tex)

		var opn: = dead | w
		if opn == 0: continue
		var wl: = 6 + (hh >> 3) % 2; if hh % 7 == 0: wl = 9
		if hh % 5 == 0: wl = 15
		var fl: = 8 if hh % 3 else 9
		out.put(flr(fl, BW, bd, true, 0.95), Transform3D(Basis.IDENTITY, o + Vector3(0, 0.11, 0)), tex, Vector2(o.x, o.z));out.put(flr(15, BW, bd, false, 0.8), Transform3D(Basis.IDENTITY, o + Vector3(0, FH - 0.11, 0)), tex)
		var tk: = 0.9
		var sides: = [[1, Basis(Vector3.UP, PI), o + Vector3(BW, 0, bd - 0.08), BW, Basis.IDENTITY, o + Vector3(0, 0, bd)], [2, Basis.IDENTITY, o + Vector3(0, 0, 0.08), BW, R180, o + Vector3(BW, 0, 0)], 
			[4, RR, o + Vector3(0.08, 0, bd), bd, RL, o], [8, RL, o + Vector3(BW - 0.08, 0, 0), bd, RR, o + Vector3(BW, 0, bd)]]
		for s in sides:
			var bit: int = s[0]; var ww: float = s[3]
			var lost: = (ext & bit and w & bit); var dn: = dead & bit
			if lost or dn:
				var hv: = (hh >> (bit % 5)) % 10

				out.put(jag((hh >> 1) % 7 + (bit & 3), ww, fl), Transform3D(s[4], s[5] + Vector3(0, 0.11, 0)), tex)
				if dead & 16 or j == ny - 1: out.put(jag((hh >> 2) % 7, ww, 10 if j == ny - 1 else 5), Transform3D(s[4], s[5] + Vector3(0, FH + (0.11 if j < ny - 1 else 0.0), 0)), tex)
				if dn and hv < 6:
					var pv: = 0 if hv < 3 else (1 if hv < 5 else 2); var ol: = 6 + (hh >> 5) % 2
					out.put(part(pv, ww, ol, 0.85), Transform3D(s[4], s[5]), tex);out.put(part(pv, ww, wl, 0.7), Transform3D(s[1], s[2]), tex)
				elif lost and hv < 5:
					var up: = Transform3D(s[4] * Basis(Vector3.RIGHT, - PI / 2), s[5] + Vector3(0, 0.0, 0));out.put(jag((hh >> 4) % 7, ww, layerw), up, tex)
					if hv < 2: out.put(jag((hh >> 6) % 7, ww, layerw), Transform3D(s[4] * Basis(Vector3.RIGHT, - PI / 2) * Basis(Vector3.UP, PI), s[5] + s[4] * Vector3(ww, 0, 0) + Vector3(0, FH, 0)), tex)
			elif not (ext & bit): out.put(part(0, ww, wl, 0.8), Transform3D(s[1], s[2]), tex)
			else:
				if bit > 2: out.put(part(0, ww, wl, 0.8), Transform3D(s[1], s[2]), tex)
				else: out.put(innerw(wl), Transform3D(s[1], s[2]), tex)
		if dead & 16: out.put(flr(fl, BW, bd, true, 0.8), Transform3D(Basis.IDENTITY, o + Vector3(0, FH + 0.11, 0)), tex, Vector2(o.x, o.z));out.put(rubb(hh % 5), Transform3D(Basis.IDENTITY, o + Vector3(0, FH + 0.11, 0)), tex)
		if dead & 32: out.put(flr(5, BW, bd, false, 0.55), Transform3D(Basis.IDENTITY, o + Vector3(0, - 0.11, 0)), tex)
		out.put(furn(hh % 9), Transform3D(Basis.IDENTITY if k * 2 >= nz else R180, o + (Vector3.ZERO if k * 2 >= nz else Vector3(BW, 0, bd))), tex)
		if hh % 2: out.put(rubb((hh >> 2) % 5), Transform3D(Basis.IDENTITY, o + Vector3(0, 0.11, 0)), tex)
static func _vr(ty: String, hh: int, kind: String) -> int:
	if ty == "B" or ty == "L": return (hh % 8) if kind != "tower" else 3 + hh % 4
	return hh % 7

static func build_far(b, A: PackedByteArray, WL: PackedByteArray, out: Buf, far: Buf, intact: bool) -> void :
	var nx: int = b.nx; var ny: int = b.ny; var nz: int = b.nz; var bd: float = b.bd; var col: = wallc(b.kind, b.tint); var L: = nx * BW; var D: = nz * bd; var H: = ny * FH
	var tx: = Vector2(b.ox, b.oy)
	if intact:
		_fq(far, Vector3(0, 0, D), Vector3(L, 0, D), H, col, 0, nx, 0, ny, tx + Vector2(nx * (nz - 1), 0));_fq(far, Vector3(L, 0, 0), Vector3(0, 0, 0), H, col, nx, 0, 0, ny, tx)
		var t: = Tpl.new();t.quad(Vector3(0, - 0.6, 0), Vector3(0, - 0.6, D), Vector3(0, H, D), Vector3(0, H, 0), col);t.quad(Vector3(L, - 0.6, D), Vector3(L, - 0.6, 0), Vector3(L, H, 0), Vector3(L, H, D), col)
		t.rz(0, - 0.6, L, 0, D, Tpl.lc(0.5, 0.49, 0.47, 2));t.quad(Vector3(L, - 0.6, 0), Vector3(0, - 0.6, 0), Vector3(0, 0, 0), Vector3(L, 0, 0), Tpl.lc(0.5, 0.49, 0.47, 2))
		if b.kind in GAB:
			out.put(t, Transform3D.IDENTITY, tx)
			for k in nz: for i in nx: out.put(gable(b.kind, b.tint, bd, nz, k, (1 if i == 0 else 0) | (2 if i == nx - 1 else 0)), Transform3D(Basis.IDENTITY, Vector3(i * BW, H, k * bd)), tx, Vector2(i * BW, 0))
			return
		t.quad(Vector3(0, H + 0.4, D), Vector3(L, H + 0.4, D), Vector3(L, H + 0.4, 0), Vector3(0, H + 0.4, 0), Tpl.lc(1, 1, 1, 10));t.rz(0, H, L, H + 0.4, D, col);t.quad(Vector3(L, H, 0), Vector3(0, H, 0), Vector3(0, H + 0.4, 0), Vector3(L, H + 0.4, 0), col)
		out.put(t, Transform3D.IDENTITY, tx)
		return
	for j in ny: for k in nz: for i in nx:
		var c: = i + nx * (k + nz * j)
		if not A[c]: continue
		var o: = Vector3(i * BW, j * FH, k * bd); var tc: = tx + Vector2(i + nx * k, j); var w: = WL[c]; var dk: = Tpl.lc(0.3, 0.28, 0.25, 5)
		if k == nz - 1 or not A[c + nx]:
			if k == nz - 1 and not w & 1: _fq(far, o + Vector3(0, 0, bd), o + Vector3(BW, 0, bd), FH, col, i, i + 1, j, j + 1, tx + Vector2(nx * k, 0))
			else: _oq(out, o + Vector3(0, 0, bd - (2.0 if w & 1 else 0.0)), o + Vector3(BW, 0, bd - (2.0 if w & 1 else 0.0)), FH, dk, tc)
		if k == 0 or not A[c - nx]:
			if k == 0 and not w & 2: _fq(far, o + Vector3(BW, 0, 0), o, FH, col, i + 1, i, j, j + 1, tx)
			else: _oq(out, o + Vector3(BW, 0, 2.0 if w & 2 else 0.0), o + Vector3(0, 0, 2.0 if w & 2 else 0.0), FH, dk, tc)
		if i == 0 or not A[c - 1]: _oq(out, o, o + Vector3(0, 0, bd), FH, col if i == 0 else Tpl.lc(0.6, 0.55, 0.45, 6), tc)
		if i == nx - 1 or not A[c + 1]: _oq(out, o + Vector3(BW, 0, bd), o + Vector3(BW, 0, 0), FH, col if i == nx - 1 else Tpl.lc(0.6, 0.55, 0.45, 6), tc)
		if j == ny - 1 or not A[c + nx * nz]: out.put(flr(10 if j == ny - 1 else 5, BW, bd, true, 1.0), Transform3D(Basis.IDENTITY, o + Vector3(0, FH, 0)), tc)
		if j > 0 and not A[c - nx * nz]: out.put(flr(5, BW, bd, false, 0.5), Transform3D(Basis.IDENTITY, o), tc)
static func _oq(out: Buf, a: Vector3, b: Vector3, hh: float, col: Color, tc: Vector2) -> void :
	var t: = Tpl.new();t.quad(a, b, b + Vector3(0, hh, 0), a + Vector3(0, hh, 0), col);out.put(t, Transform3D.IDENTITY, tc)
static func _fq(far: Buf, a: Vector3, b: Vector3, hh: float, col: Color, u0: int, u1: int, v0: int, v1: int, tx: Vector2) -> void :
	var nn: = (b - a).cross(Vector3.UP).normalized();far.v.append(a);far.v.append(b);far.v.append(b + Vector3(0, hh, 0));far.v.append(a + Vector3(0, hh, 0))
	for i in 4: far.n.append(nn);far.c.append(col);far.u2.append(tx + Vector2(0.25, 0.25))
	far.uv.append(Vector2(u0, v0));far.uv.append(Vector2(u1, v0));far.uv.append(Vector2(u1, v1));far.uv.append(Vector2(u0, v1))
