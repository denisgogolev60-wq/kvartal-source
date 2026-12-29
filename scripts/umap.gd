class_name UMap extends Node3D

const MI = preload("res://scripts/mapimp.gd")
const CS: = 3.2;const CW: = 482;const WW: = 482 * 482;const HALF: = 768.0;const TN: = 16
var path: = ""; var gh: PackedFloat32Array; var y0: = 0.0; var ck: PackedInt64Array; var ct: PackedInt32Array; var ctop: PackedFloat32Array; var d0: PackedByteArray
var ix: = {}; var alive: = PackedByteArray(); var hp: = PackedFloat32Array(); var cols: = {}; var top: = {}; var tiles: = []; var T: = []; var mat: ShaderMaterial; var cmat: ShaderMaterial; var info: = {}
var falls: = []; var solve: = []; var q: = []; var mtx: = Mutex.new(); var tasks: = []; var lodt: = 0.0; var alt0: = 0.0; var maxy: = 0.0; var cr: Dictionary; var crt: = {}; var body: StaticBody3D; var nm: = ""

class Tile:
	var i: = 0; var d: Dictionary; var big: MeshInstance3D; var sm: MeshInstance3D; var A: = [null, null]; var dirty: = [false, false]; var want: = false; var busy: = false; var hurt: = false; var c: = Vector3.ZERO; var bb: = AABB()

static func read(p: String) -> Dictionary:
	var f: = FileAccess.open(p, FileAccess.READ); if f == null or f.get_length() < 24: return {}
	if f.get_32() != 1346456913 or f.get_32() != 1: return {}
	f.seek(f.get_64()); var n: = f.get_64(); var z: = f.get_64()
	if n <= 0 or z <= 0 or f.get_position() + z > f.get_length(): return {}
	var v = bytes_to_var(f.get_buffer(z).decompress(n, FileAccess.COMPRESSION_ZSTD));return v if v is Dictionary else {}
func _blob(f: FileAccess, a: Array) -> Array: f.seek(a[0]);return bytes_to_var(f.get_buffer(a[1]).decompress(a[2], FileAccess.COMPRESSION_ZSTD))

func build(p: String, prog: Callable) -> bool:
	path = p; var h: = {}; var th: = Thread.new();th.start(read.bind(p))
	while th.is_alive(): await get_tree().process_frame
	h = th.wait_to_finish(); if h.is_empty(): return false
	gh = h.gh;y0 = h.y0;ck = h.ck;ct = h.ct;ctop = h.ctop;d0 = h.d0;tiles = h.tiles;info = h.info;cr = h.crowns;nm = h.name
	alive.resize(ck.size());hp.resize(ck.size());alive.fill(1);hp.fill(0.7)
	for i in ck.size():
		var k: = ck[i];ix[k] = i; var c: = k % WW; if not cols.has(c): cols[c] = PackedInt32Array()
		cols[c].append(i); if ctop[i] > top.get(c, - INF): top[c] = ctop[i]
		maxy = maxf(maxy, ctop[i])
		if i % 60000 == 59999: prog.call(0.1); await get_tree().process_frame
	for v in gh: alt0 = maxf(alt0, v)
	_material(h.tex);prog.call(0.25); await get_tree().process_frame
	var gl: float = h.gcol.dot(Vector3(0.21, 0.72, 0.07));mat.set_shader_parameter("dim", clampf(0.15 / maxf(gl, 0.01), 0.5, 1.0))
	_ground(h.gcol); var f: = FileAccess.open(p, FileAccess.READ)
	for i in TN * TN:
		var t: = Tile.new();t.i = i;T.append(t); var d = tiles[i]; if d == null: continue
		t.d = d;t.bb = d.bb;t.c = (d.bb as AABB).get_center()
		if d.b != null: t.big = _mi(_mesh(_blob(f, d.b), false));t.big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
		if i % 6 == 0: prog.call(0.3 + 0.65 * i / (TN * TN)); await get_tree().process_frame
	_trees();prog.call(1.0);return true
func _mi(m: Mesh) -> MeshInstance3D: var x: = MeshInstance3D.new();x.mesh = m;x.material_override = mat;x.lod_bias = 100;add_child(x);return x
func _mesh(a: Array, dead: bool) -> ArrayMesh:
	var I: PackedInt32Array = a[4]
	if dead:
		I = PackedInt32Array(); var ce: PackedInt64Array = a[5]; var rg: PackedInt32Array = a[6]; var s: = 0
		for i in ce.size():
			if ce[i] != 0 and not _al(ce[i]):
				if rg[i * 2] > s: I.append_array((a[4] as PackedInt32Array).slice(s, rg[i * 2]))
				s = rg[i * 2 + 2]
		if s < a[4].size(): I.append_array((a[4] as PackedInt32Array).slice(s))
	if I.is_empty(): return null
	var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = a[0];A[1] = a[1];A[Mesh.ARRAY_TEX_UV] = a[2];A[Mesh.ARRAY_COLOR] = a[3];A[Mesh.ARRAY_INDEX] = I
	var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);return m
func _al(k: int) -> bool: var i: int = ix.get(k, -1);return i < 0 or alive[i] == 1
func _material(tx: Dictionary) -> void :
	mat = ShaderMaterial.new(); var sh: = load("res://shaders/umap.gdshader") as Shader
	if tx.get("a", false): var s2: = Shader.new();s2.code = sh.code.replace("//CUT", "");sh = s2
	mat.shader = sh;mat.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"));mat.set_shader_parameter("scorch_t", G.city.sc_tex)
	if tx.is_empty(): return
	var L: Array[Image] = []; var R: = PackedVector4Array(); var S: int = tx.s
	if G.ql == 0 and S > 512: S = 512
	for i in mini(tx.l.size(), 64):
		var e: int = tx.s if tx.l[i].size() == tx.s * tx.s * 4 else 4; var im: = Image.create_from_data(e, e, false, Image.FORMAT_RGBA8, tx.l[i]); if e != S: im.resize(S, S)
		im.generate_mipmaps();L.append(im);R.append(tx.rc[i])
	R.resize(64); var ta: = Texture2DArray.new();ta.create_from_images(L);mat.set_shader_parameter("tex", ta);mat.set_shader_parameter("rc", R);mat.set_shader_parameter("has_tex", 1.0)
func _ground(col: Vector3) -> void :
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var c: = Color(sqrt(col.x), sqrt(col.y), sqrt(col.z), 0); var R: = [-45000.0, -9000.0, -2500.0, - HALF, HALF, 2500.0, 9000.0, 45000.0]
	for i in 7: for k in 7:
		if i == 3 and k == 3: continue
		_qd(s, R[i], R[k], R[i + 1], R[k + 1], -0.12, c)

	for i in range(0, 384, 8): for k in range(0, 384, 8):
		var z: = true
		for a in 9: for b in 9: if gh[i + a + (k + b) * 385] != 0.0: z = false
		if z: _qd(s, i * 4 - HALF, k * 4 - HALF, i * 4 + 32 - HALF, k * 4 + 32 - HALF, -0.12, c)
	var m: = _mi(s.commit());m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	body = StaticBody3D.new();body.collision_mask = 0;add_child(body); var cs: = CollisionShape3D.new(); var hm: = HeightMapShape3D.new();hm.map_width = 385;hm.map_depth = 385; var H: = gh.duplicate();for i in H.size(): H[i] /= 4.0
	hm.map_data = H;cs.shape = hm;body.add_child(cs);body.scale = Vector3(4, 4, 4)
	cs = CollisionShape3D.new(); var bx: = BoxShape3D.new();bx.size = Vector3(4000, 20, 4000);cs.shape = bx;cs.position.y = -10.2 - maxf(0.0, - y0); var b2: = StaticBody3D.new();b2.collision_mask = 0;b2.add_child(cs);add_child(b2)
func _qd(s: SurfaceTool, x0: float, z0: float, x1: float, z1: float, y: float, c: Color) -> void :
	for p in [Vector3(x0, y, z0), Vector3(x1, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z0), Vector3(x1, y, z1), Vector3(x0, y, z1)]: s.set_normal(Vector3.UP);s.set_color(c);s.add_vertex(p)
func _trees() -> void :
	if cr.p.is_empty(): return
	var sp: = SphereMesh.new();sp.radius = 1.0;sp.height = 2.0;sp.radial_segments = 8;sp.rings = 4; var a: = sp.get_mesh_arrays(); var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in a[Mesh.ARRAY_INDEX]: var v: Vector3 = a[0][i]; var g: = 0.7 + 0.3 * v.y + 0.25 * G.h(int(v.x * 50), int(v.y * 50), int(v.z * 50));s.set_color(Color(g, g, g, 0));s.set_normal(a[1][i]);s.add_vertex(v * (0.9 + 0.2 * G.h(int(v.x * 40), int(v.z * 40), int(v.y * 40))))
	var ms: = s.commit(); var B: = {}
	for i in cr.p.size(): var k: = int((cr.p[i].x + HALF) / 192) + 8 * int((cr.p[i].z + HALF) / 192); if not B.has(k): B[k] = []
	for i in cr.p.size(): B[int((cr.p[i].x + HALF) / 192) + 8 * int((cr.p[i].z + HALF) / 192)].append(i)
	for k in B:
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.mesh = ms;mm.instance_count = B[k].size(); var j: = 0
		for i in B[k]: mm.set_instance_transform(j, _ctr(i));mm.set_instance_color(j, cr.c[i]);j += 1
		var mi: = MultiMeshInstance3D.new();mi.multimesh = mm;mi.material_override = G.city.m_plain;add_child(mi);crt[k] = {"mm": mm, "l": B[k], "down": {}}
func _ctr(i: int) -> Transform3D: return Transform3D(Basis(Vector3.UP, G.h(i, 3) * 6.28).scaled(Vector3.ONE * cr.r[i]), cr.p[i])


func home() -> Array:
	var s: float = maxf(info.size.x, info.size.y);return [Vector3(0, h(0, 0) + clampf(s * 0.08, 1.0, 16.0), 0), clampf(s * 0.6, 14.0, 230.0)]
func h(x: float, z: float) -> float:
	if absf(x) >= HALF or absf(z) >= HALF: return 0.0
	return MI.hgt(gh, x, z)
func _cc(x: float, z: float) -> int: return 1 + int((x + HALF) / CS) + CW * (1 + int((z + HALF) / CS))
func top_h(x: float, z: float) -> float:
	if absf(x) >= HALF or absf(z) >= HALF: return 0.0
	return top.get(_cc(x, z), - INF)
func cell(p: Vector3) -> int:
	if absf(p.x) >= HALF or absf(p.z) >= HALF or p.y < y0: return -1
	var i: int = ix.get(_cc(p.x, p.z) + WW * int((p.y - y0) / CS), -1);return i if i >= 0 and alive[i] == 1 else -1
func trace(a: Vector3, c: Vector3, r: float, coarse: bool) -> Dictionary:
	var d: = c - a; var L: = d.length(); var st: = 0.8 if not coarse else 1.6; var n: = maxi(1, ceili(L / st)); var last: = -1
	for i in range(0, n + 1):
		var p: = a + d * (float(i) / n)
		if p.y > maxy + 2.0 and d.y >= 0: return {}
		if p.y < G.rubble.height(p.x, p.z) + r * 0.5: return {"p": p, "b": null, "c": -1}
		var k: = cell(p); if k < 0 or k == last: continue
		last = k; if coarse:
			if i > 0 and d0[k] < 255: return {"p": p, "b": null, "c": -1}
			continue
		var e: = _hit(k, a, c)
		if e.x < INF: return {"p": e, "b": null, "c": -1, "u": true}
	return {}
func _hit(k: int, a: Vector3, c: Vector3) -> Vector3:
	var t: Tile = T[ct[k]]; var best: = Vector3(INF, 0, 0); var bd: = INF; var s: = (c - a).normalized() * 0.05
	for sm in 2:
		var A: = _arr(t, sm); if A.is_empty(): continue
		var j: int = (A[5] as PackedInt64Array).bsearch(ck[k]); if j >= A[5].size() or A[5][j] != ck[k]: continue
		var I: PackedInt32Array = A[4]; var P: PackedVector3Array = A[0]
		for q_ in range(A[6][j * 2], A[6][j * 2 + 2], 3):
			var w = Geometry3D.segment_intersects_triangle(a - s, c + s, P[I[q_]], P[I[q_ + 1]], P[I[q_ + 2]])
			if w != null and a.distance_squared_to(w) < bd: bd = a.distance_squared_to(w);best = w
	return best
func _arr(t: Tile, sm: int) -> Array:
	if t.A[sm] != null: return t.A[sm]
	var a = t.d.get("s" if sm else "b"); if a == null: t.A[sm] = [];return []
	var f: = FileAccess.open(path, FileAccess.READ);t.A[sm] = _blob(f, a);return t.A[sm]
func view(tgt: Vector3, r0: float, r1: float, hh: float) -> Vector3:
	var bs: = - INF; var b: = tgt + Vector3(70, 14, 70)
	for i in 72:
		var a: = i * 2.4; var r: = lerpf(r0, r1, fmod(i * 0.618, 1.0)); var p: = Vector3(tgt.x + sin(a) * r, 0, tgt.z + cos(a) * r); var tp: = top_h(p.x, p.z); var g: = h(p.x, p.z)
		p.y = g + hh; if tp > p.y - 1.0: p.y = tp + 1.7
		var s: = - absf(p.y - g - hh) * 0.02 - absf(r - (r0 + r1) / 2) * 0.004; if not trace(p, tgt + (p - tgt).normalized() * 14 + Vector3(0, 3, 0), 0.1, true).is_empty(): s -= 2.0
		if s > bs: bs = s;b = p
	return b


func blast(p: Vector3, r0: float, dirv: Vector3) -> int:
	var R: = r0 * 1.9 + CS; var kill: = []; var tint: = []; var i0: = int((p.x - R + HALF) / CS); var i1: = int((p.x + R + HALF) / CS); var k0: = int((p.z - R + HALF) / CS); var k1: = int((p.z + R + HALF) / CS)
	for k in range(maxi(k0, 0), mini(k1, 479) + 1): for i in range(maxi(i0, 0), mini(i1, 479) + 1):
		for j in cols.get(1 + i + CW * (1 + k), []):
			if alive[j] == 0: continue
			var c: = _pos(j); var q_: = c - p; var d: = Vector3(maxf(absf(q_.x) - CS * 0.35, 0), maxf(absf(q_.y) - CS * 0.35, 0), maxf(absf(q_.z) - CS * 0.35, 0)).length(); var x: = d / (r0 * (0.72 + 0.56 * G.h(i * 3 + j, k)))
			if x > 2.3: continue
			hp[j] -= 1.25 * exp( - x * x * 0.95)
			if hp[j] <= 0.0: kill.append(j)
			else: tint.append([j, clampf(1.0 - x * 0.42, 0.05, 0.85)])
	for t in tint: _dark(t[0], t[1])
	var n: = 0
	for j in kill:
		_kill(j);n += 1; var c: = _pos(j); var v: = (c - p).normalized() * (16.0 / (1.0 + c.distance_to(p) * 0.25)) * G.rng.randf_range(0.4, 1.0) + Vector3(0, 2.5, 0) + dirv * 2.0
		if n < 26: G.debris.spawn(c, v, 1, null, 0)
		if n < 40: G.debris.shard_burst(c, v, 8, Color(0.36, 0.345, 0.32, 0), 0.24, 6.0)
		G.rubble.drop(c, v, 2.4)
	if kill.size() > 0 and r0 > 1.2:
		for i in mini(int(1 + r0 * 0.5), 6): if tint.size() > 0: G.fx.emitter(_pos(tint[G.rng.randi() % tint.size()][0]), G.rng.randf_range(40, 110), clampf(r0 * 0.28, 0.6, 2.0), true)
	for k in crt:
		var g: Dictionary = crt[k]
		for j in g.l.size(): if not g.down.has(j) and cr.p[g.l[j]].distance_to(p) < r0 * 1.5 + 2.0: g.down[j] = true;g.mm.set_instance_transform(j, Transform3D(Basis.from_scale(Vector3.ONE * 0.001), Vector3(0, -90, 0)));G.debris.shard_burst(cr.p[g.l[j]], Vector3(0, 2, 0), 10, Color(0.1, 0.15, 0.045, 0), 0.2, 6.0)
	if n > 0: _want(AABB(p, Vector3.ZERO).grow(R), 0.18)
	return n
func _want(b: AABB, dt: float) -> void :
	for s in solve: if s[1].intersects(b) and s[1].merge(b).size.x < 60: s[1] = s[1].merge(b);return
	solve.append([G.time + dt, b])
func _pos(j: int) -> Vector3: var k: = ck[j];return Vector3(((k % CW) - 0.5) * CS - HALF, y0 + (k / WW + 0.5) * CS, ((k / CW) % CW - 0.5) * CS - HALF)
func _kill(j: int) -> void :
	alive[j] = 0; var c: = ck[j] %WW; var t: Tile = T[ct[j]];t.dirty = [true, true];t.hurt = true
	if ctop[j] >= top.get(c, - INF) - 0.01:
		var m: = - INF;for i in cols[c]: if alive[i] == 1: m = maxf(m, ctop[i])
		top[c] = m
func _dark(j: int, k: float) -> void :
	var t: Tile = T[ct[j]]
	for sm in 2:
		if sm == 1 and t.A[1] == null and not t.want: continue
		var A: = _arr(t, sm); if A.is_empty(): continue
		var q_: int = (A[5] as PackedInt64Array).bsearch(ck[j]); if q_ >= A[5].size() or A[5][q_] != ck[j]: continue
		var C: PackedColorArray = A[3];A[3] = null
		for i in range(A[6][q_ * 2 + 1], A[6][q_ * 2 + 3]): var c: = C[i]; var g: = 1.0 - k * G.rng.randf_range(0.6, 1.0);C[i] = Color(c.r * g, c.g * g, c.b * g, c.a)
		A[3] = C;t.dirty[sm] = true;t.hurt = true
func _solve(b: AABB) -> void :
	var M: = 13; var i0: = clampi(int((b.position.x + HALF) / CS) - M, 0, 479); var i1: = clampi(int((b.end.x + HALF) / CS) + M, 0, 479); var k0: = clampi(int((b.position.z + HALF) / CS) - M, 0, 479); var k1: = clampi(int((b.end.z + HALF) / CS) + M, 0, 479)
	var D: = {}; var bk: = [];for i in 256: bk.append(PackedInt32Array())
	for k in range(k0, k1 + 1): for i in range(i0, i1 + 1):
		var e: = i == i0 or i == i1 or k == k0 or k == k1
		for j in cols.get(1 + i + CW * (1 + k), []):
			if alive[j] == 0: continue
			D[j] = 999; var v: = d0[j]
			if v == 0 and _grounded(j): D[j] = 0;bk[0].append(j)
			elif v == 255: D[j] = 0;bk[0].append(j)
			elif e: D[j] = v;bk[v].append(j)
	for d in 254:
		var cur: PackedInt32Array = bk[d]; var h_: = 0
		while h_ < cur.size():
			var j: = cur[h_];h_ += 1; if D[j] != d: continue
			var k: = ck[j]; var u: int = ix.get(k + WW, -1)
			if D.get(u, -1) > d: D[u] = d;cur.append(u)
			for q_ in [k - 1, k + 1, k - CW, k + CW, k - WW]: u = ix.get(q_, -1); if D.get(u, -1) > d + 1: D[u] = d + 1;bk[d + 1].append(u)
	var S: = {}
	for j in D: if D[j] > d0[j] + 2 and d0[j] < 255: S[j] = true
	while S.size() > 0:
		var st: = [S.keys()[0]];S.erase(st[0]); var g: = PackedInt32Array()
		while st.size() > 0:
			var j: int = st.pop_back();g.append(j); var k: = ck[j]
			for q_ in [k - 1, k + 1, k - CW, k + CW, k - WW, k + WW]: var u: int = ix.get(q_, -1); if S.has(u): S.erase(u);st.append(u)
		_drop(g)
func _grounded(j: int) -> bool: var p: = _pos(j);return p.y - CS * 0.5 <= MI.hgt(gh, p.x, p.z) + 1.2
func _drop(g: PackedInt32Array) -> void :
	if g.size() < 4:
		for j in g: _kill(j); var p: = _pos(j);G.debris.spawn(p, Vector3(0, -1, 0), 1, null, 0);G.rubble.drop(p, Vector3.ZERO, 2.0)
		return
	var nd: = Node3D.new();add_child(nd); var by: = {}; var lo: = {}; var c: = Vector3.ZERO; var bb: = AABB(_pos(g[0]), Vector3.ZERO)
	for j in g:
		var t: = ct[j]; if not by.has(t): by[t] = []
		by[t].append(j); var p: = _pos(j);c += p;bb = bb.expand(p); var cc: = ck[j] %WW; var y: float = p.y - CS * 0.5; if y < lo.get(cc, INF): lo[cc] = y
	for t in by:
		var A: = _arr(T[t], 0); if A.is_empty(): continue
		var I: = PackedInt32Array(); var K: PackedInt64Array = A[5]; var gr: PackedInt32Array = A[6]; var P: = PackedVector3Array(); var N: = PackedVector3Array(); var U: = PackedVector2Array(); var C: = PackedColorArray()
		for j in by[t]:
			var q_: = K.bsearch(ck[j]); if q_ >= K.size() or K[q_] != ck[j]: continue
			var a: = gr[q_ * 2 + 1]; var e: = gr[q_ * 2 + 3]; var o: = P.size() - a;P.append_array(A[0].slice(a, e));N.append_array(A[1].slice(a, e));U.append_array(A[2].slice(a, e));C.append_array(A[3].slice(a, e))
			for i in range(gr[q_ * 2], gr[q_ * 2 + 2]): I.append(A[4][i] + o)
		if I.is_empty(): continue
		var R: = [];R.resize(Mesh.ARRAY_MAX);R[0] = P;R[1] = N;R[Mesh.ARRAY_TEX_UV] = U;R[Mesh.ARRAY_COLOR] = C;R[Mesh.ARRAY_INDEX] = I; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, R); var x: = MeshInstance3D.new();x.mesh = m;x.material_override = mat;nd.add_child(x)
	for j in g: _kill(j)
	c /= g.size(); var ld: = {}; var land: = INF
	for cc: int in lo: var x: = ((cc % CW) - 0.5) * CS - HALF; var z: = ((cc / CW) - 0.5) * CS - HALF;land = minf(land, lo[cc] - MI.hgt(gh, x, z));ld[cc] = lo[cc]
	falls.append({"n": nd, "c": c, "bb": bb, "lo": ld, "v": 0.0, "y": 0.0, "land": maxf(land, 0), "m": g.size(), "hit": false, "H": bb.size.y + CS, "tl": Vector3(G.rng.randf_range(-1, 1), 0, G.rng.randf_range(-1, 1)) * (0.05 if g.size() > 60 else 0.18), "dt": 0.0});G.city.stat_collapsed += g.size()
	G.snd.at("creak", c, 0.0, G.rng.randf_range(0.7, 1.1));for i in mini(3 + g.size() / 20, 10): G.fx.dust(_pos(g[G.rng.randi() % g.size()]), 1, 5.0, 3.5)
func _fall(f: Dictionary, dt: float) -> bool:
	var vm: = 34.0 if not f.hit else 13.0;f.v = minf(f.v + 9.8 * dt, vm) if f.v < vm else lerpf(f.v, vm, dt * 3);f.y += f.v * dt
	var a: = clampf(f.y / 25.0, 0, 1); var b: = Basis.from_euler(f.tl * a);f.n.transform = Transform3D(b, f.c - b * f.c - Vector3(0, f.y, 0))
	if f.m >= 12:
		var hit: = false
		for cc: int in f.lo:
			var y: float = f.lo[cc] - f.y
			for j in cols[cc]: if alive[j] == 1 and ctop[j] > y and ctop[j] <= f.lo[cc] + 0.5: _kill(j);hit = true; var p: = _pos(j);G.rubble.drop(p, Vector3.ZERO, 1.6); if G.rng.randf() < 0.12: G.debris.shard_burst(p, Vector3(0, 2, 0), 6, Color(0.36, 0.35, 0.33, 0), 0.3, 7.0)
		if hit: f.v *= 0.97;f.hurt = true
	f.jt = f.get("jt", 0.0) - dt
	if f.m >= 10 and f.jt <= 0 and f.v > 2.0:
		f.jt = 0.07; var K_: Array = f.lo.keys()
		for i in clampi(K_.size() / 10, 1, 4):
			var k_: int = K_[G.rng.randi() % K_.size()]; var w: = Vector3(((k_ % CW) - 0.5) * CS - HALF, 0, ((k_ / CW) - 0.5) * CS - HALF); var o: = Vector3(w.x - f.c.x, 0, w.z - f.c.z); var y_: float = f.lo[k_] - f.y; var g_: float = h(w.x, w.z)
			if y_ > g_ + 1.0: o = o.normalized();G.fx.jet(Vector3(w.x, y_ + G.rng.randf_range(-1.5, 1.0), w.z) + o * 1.5, o, clampf(0.6 + f.v * 0.03, 0.6, 1.4))
			if G.rng.randf() < 0.35: G.fx.puff(G.fx.PUFF, Vector3(w.x, maxf(y_ + f.H * G.rng.randf(), g_ + 2.0), w.z), Vector3(0, - f.v * 0.35, 0), 2.5, 11.0, G.rng.randf_range(6, 12), G.fx.DUST * G.rng.randf_range(0.8, 1.05), 0.7, 0, 0.8, 0.1)
			if G.rng.randf() < 0.05: G.fx.sparks(Vector3(w.x, maxf(y_, g_ + 1.0), w.z), Vector3.ZERO, 22, 8.0, 0.9, 0.02, 2, 0.8)
	f.dt -= dt
	if f.y >= f.land and f.dt <= 0:
		f.dt = 0.09; var C: Array = f.lo.keys()
		for i in clampi(C.size() / 14, 1, 4):
			var cc: int = C[G.rng.randi() % C.size()]; var x: = ((cc % CW) - 0.5) * CS - HALF; var z: = ((cc / CW) - 0.5) * CS - HALF; var o: = Vector3(x - f.c.x, 0, z - f.c.z).normalized();G.fx.collapse_dust(Vector3(x, h(x, z) + 1.5, z), o * G.rng.randf_range(6, 13), i);G.rubble.add(Vector3(x, 0, z) + o * G.rng.randf_range(0, 4), 5.0)
			if G.rng.randf() < 0.4: G.debris.spawn(Vector3(x, h(x, z) + 3, z), o * 6 + Vector3(0, 3, 0), 1, null, 0)
	if f.y >= f.land and not f.hit:
		f.hit = true; var g: = Vector3(f.c.x, h(f.c.x, f.c.z), f.c.z); var k: = clampf(f.m / 90.0, 0.15, 1.5);G.snd.at("collapse_near", g, clampf(k * 5 - 2, -4, 5), G.rng.randf_range(0.7, 0.95));G.city.shake_at(g, k); if f.m > 60: G.fx.add_haze(g, minf(k, 1.0))
		if f.m >= 12: G.fx.surge(g, sqrt(float(f.lo.size())) * 1.6 + 2.0, k)
	if f.y > f.land + f.H + 1.0:
		f.n.queue_free(); if f.get("hurt", false): _want(f.bb, 0.0)
		return true
	return false

func step(dt: float) -> void :
	mtx.lock(); var tk: = q.slice(0, 1);q = q.slice(1);mtx.unlock()
	for r in tk:
		var t: Tile = r[0];t.busy = false; if not t.want: continue
		if t.A[1] == null: t.A[1] = r[1]
		_small(t)
	while tasks.size() > 0 and WorkerThreadPool.is_task_completed(tasks[0]): WorkerThreadPool.wait_for_task_completion(tasks.pop_front())
	if solve.size() > 0 and G.time >= solve[0][0]: var s: Array = solve.pop_front();_solve(s[1])
	for f in falls.duplicate(): if _fall(f, dt): falls.erase(f)
	var n: = 0
	for t: Tile in T:
		if t.dirty[0] and t.big: t.dirty[0] = false;t.big.mesh = _mesh(_arr(t, 0), true);n += 1
		if t.dirty[1] and t.sm and t.want: t.dirty[1] = false;_arr(t, 1);_small(t);n += 1
		if n >= 2: break
	lodt -= dt; if lodt > 0: return
	lodt = 0.3; var cp: Vector3 = G.cam.global_position; var R: float = [110.0, 170.0, 260.0][G.ql] * clampf(62.0 / G.cam.fov, 1.0, 1.8); var mp: bool = G.cam.mode == "map"
	for t: Tile in T:
		if t.d.is_empty() or t.d.s == null: continue
		var d: = (cp - cp.clamp(t.bb.position, t.bb.end)).length(); var w: = d < (R if not t.want else R * 1.25) and not mp
		if w and not t.want:
			t.want = true
			if t.sm: t.sm.visible = true;continue
			if t.A[1] != null: _small(t);continue
			if not t.busy: t.busy = true;tasks.append(WorkerThreadPool.add_task( func(): var f: = FileAccess.open(path, FileAccess.READ); var a: = _blob(f, t.d.s);mtx.lock();q.append([t, a]);mtx.unlock()))
		elif not w and t.want:
			t.want = false; if t.sm: t.sm.queue_free();t.sm = null
			if not t.hurt: t.A[1] = null
func _small(t: Tile) -> void :
	var m: = _mesh(t.A[1], t.hurt); if t.sm == null: t.sm = _mi(m);t.sm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	else: t.sm.mesh = m
	if not t.hurt: t.A[1] = null
func restore() -> void :
	for f in falls: f.n.queue_free()
	falls.clear();solve.clear();alive.fill(1);hp.fill(0.7);top.clear()
	for c in cols: var m: = - INF;for i in cols[c]: m = maxf(m, ctop[i]);top[c] = m
	for t: Tile in T: if t.hurt: t.hurt = false;t.A = [null, null];t.dirty = [true, t.sm != null]
	for k in crt: var g: Dictionary = crt[k];for j in g.down: g.mm.set_instance_transform(j, _ctr(g.l[j]))
	for k in crt: crt[k].down.clear()
func _exit_tree() -> void :
	for t in tasks: WorkerThreadPool.wait_for_task_completion(t)
	tasks.clear()
