class_name BigCity extends UMap

const HX: = 9216.0;const HZ: = 6912.0;const SEC: = 576.0;const NSX: = 32;const NSZ: = 24;const CHS: = 192.0;const NCX: = 96;const NCZ: = 72;const GC: = 64.0;const NGX: = 288;const NGZ: = 216;const BN: = 13
const TK: = ["linden", "maple", "poplar", "birch", "spruce"];const CK: = ["sedan", "hatch", "suv", "van"]
var gz: = PackedFloat32Array(); var bx: PackedFloat32Array; var bi: PackedInt32Array; var gs: PackedInt32Array; var gl: PackedInt32Array; var wm: PackedByteArray; var isec: PackedInt64Array; var ifar: PackedInt64Array; var ichk: PackedInt64Array
var secs: = []; var blks: = []; var chs: = {}; var act: = {}; var ons: = {}; var onc: = {}; var kept: = {}; var cache: = {}; var clru: = []; var cmx: = Mutex.new(); var out: = []; var nbusy: = 0; var strt: = 0.0; var win: = Vector2.ZERO; var m_grd: ShaderMaterial; var m_tr: ShaderMaterial; var m_trf: ShaderMaterial; var cube: ArrayMesh; var tq: ArrayMesh; var hotp: = []; var idle_: = false; var hometown: = Vector3(900, 0, -250); var hmtex: ImageTexture; var prept: = 0.0
var ignd: PackedInt64Array; var m_rd: ShaderMaterial; var m_fn: ShaderMaterial; var m_nt: ShaderMaterial; var m_pr: ShaderMaterial; var m_wi: ShaderMaterial; var m_li: ShaderMaterial
var pn: = []; var pm: = []; var plib: = []; var prng: = PackedFloat32Array(); var pdirt: = true; var pkept: = {}; var holes: = {}; var pool: ArrayMesh; var lampm: MultiMeshInstance3D

class Sec:
	var i: = 0; var c: = Vector2.ZERO; var lo: = Vector2.ZERO; var bh: = 0.0; var want: = 0; var near: MeshInstance3D; var far: MeshInstance3D; var tr: MultiMeshInstance3D; var gf: MeshInstance3D; var gc: MeshInstance3D; var rd: MeshInstance3D; var rf: MeshInstance3D; var wi: MeshInstance3D; var br: = false; var bn: = false; var bf: = false; var bg: = false; var d: = 0.0
class Chk:
	var i: = 0; var lo: = Vector2.ZERO; var P: = []; var tr: MultiMeshInstance3D; var bx: MultiMeshInstance3D; var qd: MeshInstance3D; var fn: MeshInstance3D; var pr: = {}; var cr: = []; var hot = null; var busy: = false; var d: = 0.0
class Bd:
	var id: = 0; var x: = Transform3D(); var inv: = Transform3D(); var nx: = 1; var ny: = 1; var nz: = 1; var s: = Vector3.ONE; var n: = 0; var ex: = PackedByteArray(); var al: = PackedByteArray(); var inn: = PackedByteArray(); var hp: = PackedFloat32Array(); var d0: = PackedByteArray(); var gr: = PackedByteArray(); var A: = []; var rg: = PackedInt32Array(); var mi: MeshInstance3D; var rim: MeshInstance3D; var th: MeshInstance3D; var tv: = 0; var ready: = false; var on: = false; var dirty: = false; var q: = []; var solve: = -1.0; var bb: = AABB()


func _raw(a: int, l: int, n: int) -> PackedByteArray: var f: = FileAccess.open(path, FileAccess.READ);f.seek(a);return f.get_buffer(l).decompress(n, FileAccess.COMPRESSION_ZSTD)
static func _parts(r: PackedByteArray) -> Array:
	var n: = r.decode_s32(0); var o: = 4 + n * 4; var p: = []
	for i in n: var l: = r.decode_s32(4 + i * 4);p.append(r.slice(o, o + l));o += l
	return p
static func _arrs(p: Array, o: int) -> Array: return [p[o].to_vector3_array(), p[o + 1].to_vector3_array(), p[o + 2].to_vector2_array(), p[o + 3].to_color_array(), p[o + 4].to_int32_array()]
func _sraw(i: int, far: bool) -> Array: var t: = ifar if far else isec;return _parts(_raw(t[i * 3], t[i * 3 + 1], t[i * 3 + 2]))
func _craw(i: int) -> Array: return _parts(_raw(ichk[i * 3], ichk[i * 3 + 1], ichk[i * 3 + 2]))
func _sdat(i: int) -> Array:
	cmx.lock(); var a = cache.get(i);cmx.unlock(); if a != null: return a
	a = _arrs(_sraw(i, false), 0);cmx.lock();cache[i] = a;clru.append(i); if clru.size() > 12: cache.erase(clru.pop_front())
	cmx.unlock();return a

func build(p: String, prog: Callable) -> bool:
	path = p;nm = "Большой город"; var f: = FileAccess.open(p, FileAccess.READ); if f == null or f.get_length() < 24 or f.get_buffer(8).slice(0, 5).get_string_from_ascii() != "KVBIG": return false
	var a: = f.get_64(); var l: = f.get_64();f.seek(a); var hd = JSON.parse_string(f.get_buffer(l).get_string_from_utf8());f = null; if not hd is Dictionary: return false
	var g: = func(k: String) -> PackedByteArray: var q_: Array = hd[k];return _raw(int(q_[0]), int(q_[1]), int(q_[2]))
	gz = g.call("H").to_float32_array();bx = g.call("box").to_float32_array();bi = g.call("bi").to_int32_array();gs = g.call("gs").to_int32_array();gl = g.call("gl").to_int32_array();wm = g.call("wm");prog.call(0.1); await get_tree().process_frame
	isec = g.call("sec").to_int64_array();ifar = g.call("far").to_int64_array();ichk = g.call("chk").to_int64_array();ignd = g.call("gnd").to_int64_array();info = {"size": Vector3(HX * 2, 160, HZ * 2)};maxy = 175.0
	mat = _smt("big");m_grd = _smt("bigground");m_rd = _smt("bigroad");m_fn = _smt("bigfence");m_nt = _smt("bignet");m_pr = _smt("bigprop");m_wi = _smt("bigwire");m_li = _smt("biglight");m_li.render_priority = 1
	var tx: = {}; var n_: = 0
	for e in [["win", 2048, Image.FORMAT_ETC2_RGBA8], ["surf", 1024, Image.FORMAT_ETC2_RGB8], ["nor", 512, Image.FORMAT_ETC2_RGB8], ["soil", 2048, Image.FORMAT_ETC2_RGB8], ["splat", 2048, Image.FORMAT_ETC2_RGB8]]:
		var so: = g.call(e[0]).to_int64_array() as PackedInt64Array; var th: = Thread.new();th.start(_limgs.bind(so, e[1], e[2]));while th.is_alive(): await get_tree().process_frame
		var ta: = Texture2DArray.new();ta.create_from_images(th.wait_to_finish());tx[e[0]] = ta;n_ += 1;prog.call(0.1 + 0.07 * n_); await get_tree().process_frame
	mat.set_shader_parameter("win_a", tx.win);m_grd.set_shader_parameter("soil", tx.soil);m_grd.set_shader_parameter("splat", tx.splat)
	for m: ShaderMaterial in [mat, m_grd, m_rd, m_fn]: m.set_shader_parameter("surf", tx.surf);m.set_shader_parameter("nor", tx.nor)
	for m: ShaderMaterial in [m_grd, m_rd]: m.set_shader_parameter("tex_a", load("res://assets/tex/gnd_a.png"))
	_plib(g.call("lib").to_int64_array(), hd.props)
	hmtex = ImageTexture.create_from_image(Image.create_from_data(1025, 769, false, Image.FORMAT_RF, gz.to_byte_array()));m_tr = ShaderMaterial.new();m_tr.shader = load("res://shaders/bigtree.gdshader");m_trf = m_tr.duplicate()
	for m: ShaderMaterial in [m_tr, m_trf]: m.set_shader_parameter("tex", load("res://assets/tex/tree_i.png"));m.set_shader_parameter("tex_n", load("res://assets/tex/tree_in.png")); var sz: = PackedVector4Array();for t in TK: var c: Color = G.city.meshes["tree_" + t + "_x"].surface_get_arrays(0)[Mesh.ARRAY_COLOR][0];sz.append(Vector4(c.r, c.g, c.b, 0));m.set_shader_parameter("sp", sz)
	for m: ShaderMaterial in [mat, m_grd, m_rd, m_fn, m_pr]: m.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"))
	for m: ShaderMaterial in [mat, m_grd, m_rd]: m.set_shader_parameter("scorch_t", G.city.sc_tex)
	_prims();_water(g.call("wp").to_vector3_array(), g.call("wu").to_vector2_array(), g.call("wi").to_int32_array());_groundbody()
	for i in NSX * NSZ: var s: = Sec.new();s.i = i;s.lo = Vector2((i % NSX) * SEC - HX, (i / NSX) * SEC - HZ);s.c = s.lo + Vector2(SEC, SEC) / 2;secs.append(s)
	for i in 48: var m: = MeshInstance3D.new();m.mesh = _terrain((i % 8) * 128, (i / 8) * 128, 128, 4);m.material_override = m_grd;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);blks.append(m)
	_rimland();prog.call(0.5); await get_tree().process_frame
	hometown.y = h(hometown.x, hometown.z);alt0 = _amax(hometown);G.city.alt0 = alt0;focus(hometown);_grp();G.cam.global_position = hometown + Vector3(120, 60, 120); var t0: = Time.get_ticks_msec(); var n0: = 0
	while Time.get_ticks_msec() - t0 < 25000:
		_stream();n0 = maxi(n0, _left());prog.call(0.5 + 0.5 * (1.0 - float(_left()) / maxi(n0, 1))); if _left() == 0 and out.is_empty(): break
		_take(6); await get_tree().process_frame;strt = 0
	return true
func _smt(n: String) -> ShaderMaterial: var m: = ShaderMaterial.new();m.shader = load("res://shaders/%s.gdshader" % n);return m
func _limgs(t: PackedInt64Array, S: int, fmt: int) -> Array[Image]:
	var L: Array[Image] = [];for i in t.size() / 3: L.append(Image.create_from_data(S, S, true, fmt, _raw(t[i * 3], t[i * 3 + 1], t[i * 3 + 2])))
	return L

const PR: = {"Улица": 330.0, "Двор": 170.0, "Фасад": 190.0, "Участки": 230.0, "Спорт": 260.0, "Сиденья": 230.0, "Прожекторы": 1500.0, "Шпалы": 110.0, "Кусты": 150.0, "Растения": 45.0, "Машины": 420.0, "Кустарник": 200.0}
func _plib(t: PackedInt64Array, names: Array) -> void :
	pn = names
	for i in names.size():
		var p: = _parts(_raw(t[i * 3], t[i * 3 + 1], t[i * 3 + 2])); var bush: bool = p[0].size() == 0; var m: ArrayMesh;plib.append(bush)
		if bush: m = G.city.meshes["bush"]
		else: var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = p[0].to_vector3_array();A[1] = p[1].to_vector3_array();A[Mesh.ARRAY_COLOR] = p[2].to_color_array();A[Mesh.ARRAY_INDEX] = p[3].to_int32_array();m = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A)
		var r: = 100.0;for k in PR: if String(names[i]).begins_with(k): r = PR[k]
		if String(names[i]) in ["Улица 09", "Улица 11"]: r = 2500.0
		prng.append(r);pm.append(_pmm(m, G.city.m_tree if bush else m_pr))
	var a: = [];a.resize(Mesh.ARRAY_MAX);a[0] = PackedVector3Array([Vector3(-12, 0.3, -12), Vector3(12, 0.3, -12), Vector3(12, 0.3, 12), Vector3(-12, 0.3, 12)]);a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 0), Vector2(1, 0), Vector2(1, 1), Vector2(0, 1)]);a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3]);pool = ArrayMesh.new();pool.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);lampm = _pmm(pool, m_li)
func _pmm(m: ArrayMesh, mt: Material) -> MultiMeshInstance3D: var x: = MultiMeshInstance3D.new();x.material_override = mt;x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;x.multimesh = MultiMesh.new();x.multimesh.transform_format = MultiMesh.TRANSFORM_3D;x.multimesh.use_colors = true;x.multimesh.use_custom_data = true;x.multimesh.mesh = m;x.custom_aabb = AABB(Vector3(-9300, -60, -7000), Vector3(18600, 320, 14000));add_child(x);return x
func _pset(c: Chk) -> void :
	c.pr.clear(); var K: PackedInt32Array = c.P[13].to_int32_array(); var F: PackedFloat32Array = pkept[c.i] if pkept.has(c.i) else c.P[14].to_float32_array(); var o: = 0
	for i in K.size() / 2: var n: = K[i * 2 + 1] * 20;c.pr[K[i * 2]] = F.slice(o, o + n);o += n
	pdirt = true
func _pbuild() -> void :
	pdirt = false; var k: = [0.55, 1.0, 1.5][G.ql] as float; var B: = [];B.resize(pn.size());for i in B.size(): B[i] = PackedFloat32Array()
	for c: Chk in chs.values(): for t: int in c.pr: if c.d < prng[t] * k: B[t].append_array(c.pr[t])
	for i in B.size(): _pfill(pm[i], B[i])
	var L: = PackedFloat32Array(); if G.night > 0.02: for i in 2: L.append_array(B[i])
	_pfill(lampm, L)
func _pfill(x: MultiMeshInstance3D, b: PackedFloat32Array) -> void :
	var n: = b.size() / 20; if n == 0: x.visible = false;return
	x.visible = true; var m: = x.multimesh; if m.instance_count != n: m.instance_count = n
	m.buffer = b
func _phit(c: Chk, p: Vector3, r0: float) -> void :
	if c.P.is_empty() or c.P[14].size() == 0: return
	var F: PackedFloat32Array = pkept[c.i] if pkept.has(c.i) else c.P[14].to_float32_array(); var ch: = false; var R: = r0 * 2.4 + 3.0; var K: PackedInt32Array = c.P[13].to_int32_array(); var o: = 0
	for i in K.size() / 2:
		var big_: bool = String(pn[K[i * 2]]).begins_with("Улица") or String(pn[K[i * 2]]).begins_with("Двор"); var fc: bool = String(pn[K[i * 2]]).begins_with("Фасад")
		for j in K[i * 2 + 1]:
			var q_: = (o + j) * 20; var v: = Vector3(F[q_ + 3] - p.x, F[q_ + 7] - p.y, F[q_ + 11] - p.z); var d: = v.length(); if d > R or F[q_ + 5] == 0.0: continue
			ch = true
			if d < r0 * 0.9 or (fc and d < r0 * 1.3):
				for u in [0, 1, 2, 4, 5, 6, 8, 9, 10]: F[q_ + u] = 0.0
			else:
				var a: = clampf(1.0 - (d - r0 * 0.9) / (R - r0 * 0.9), 0.0, 1.0);F[q_ + 19] = maxf(F[q_ + 19], a * 0.8); if fc or not big_: a *= 0.5
				v.y = 0; if v.length_squared() < 0.01: v = Vector3.RIGHT
				var ax: = Vector3.UP.cross(v.normalized()); var b: = Basis(Vector3(F[q_], F[q_ + 4], F[q_ + 8]), Vector3(F[q_ + 1], F[q_ + 5], F[q_ + 9]), Vector3(F[q_ + 2], F[q_ + 6], F[q_ + 10]));b = Basis(ax, a * 1.45 * (0.6 + 0.4 * G.h(j, i))) * b
				F[q_] = b.x.x;F[q_ + 1] = b.y.x;F[q_ + 2] = b.z.x;F[q_ + 4] = b.x.y;F[q_ + 5] = b.y.y;F[q_ + 6] = b.z.y;F[q_ + 8] = b.x.z;F[q_ + 9] = b.y.z;F[q_ + 10] = b.z.z
		o += K[i * 2 + 1]
	if ch: pkept[c.i] = F; if not c.pr.is_empty(): _pset(c)
func _pwall(B: Bd) -> void :
	var c: Chk = chs.get(bi[B.id * BN + 8]); if c == null or c.P.is_empty(): return
	var W: PackedInt32Array = c.P[15].to_int32_array(); if W.find(B.id) < 0: return
	var F: PackedFloat32Array = pkept[c.i] if pkept.has(c.i) else c.P[14].to_float32_array(); var ch: = false; var i: = W.find(B.id)
	while i >= 0:
		var q_: = i * 20; if F[q_ + 5] != 0.0 or F[q_ + 1] != 0.0:
			var l: = B.inv * Vector3(F[q_ + 3], F[q_ + 7] + 0.3, F[q_ + 11]); var j: = _cl(B, l); var up: = j - B.nx * B.nz; if B.al[j] == 0 and (up < 0 or B.al[up] == 0 or B.ex[j] == 1): ch = true;for u in [0, 1, 2, 4, 5, 6, 8, 9, 10]: F[q_ + u] = 0.0
		i = W.find(B.id, i + 1)
	if ch: pkept[c.i] = F;_pset(c)
func _punch(c: Chk, a: Array) -> PackedInt32Array:
	var I: PackedInt32Array = a[4]; if not holes.has(c.i): return I
	var P: PackedVector3Array = a[0]
	for t in range(0, I.size(), 3):
		var m: = (P[I[t]] + P[I[t + 1]] + P[I[t + 2]]) / 3.0
		for h_ in holes[c.i]: if m.distance_squared_to(h_[0]) < h_[1] * h_[1] * (0.7 + 0.6 * G.h(t / 6, c.i)): I[t + 1] = I[t];I[t + 2] = I[t];break
	return I
func _cfence(c: Chk) -> void :
	c.fn = _free([c.fn]); if c.P[12].size() == 0: return
	var a: = _arrs(c.P, 8); var m: = MeshInstance3D.new(); var I: = _punch(c, a); var n: int = c.P[16].decode_s32(0);m.mesh = ArrayMesh.new()
	for q_ in [[I.slice(0, n), m_fn], [I.slice(n), m_nt]]: if q_[0].size() > 0: var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = a[0];A[1] = a[1];A[Mesh.ARRAY_TEX_UV] = a[2];A[Mesh.ARRAY_COLOR] = a[3];A[Mesh.ARRAY_INDEX] = q_[0];m.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);m.mesh.surface_set_material(m.mesh.get_surface_count() - 1, q_[1])
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.ql == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);c.fn = m
static func _rmesh(p: Array, o: int) -> ArrayMesh:
	if p[o + 3].size() == 0: return null
	var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = p[o].to_vector3_array();A[1] = p[o + 1].to_vector3_array();A[Mesh.ARRAY_COLOR] = p[o + 2].to_color_array();A[Mesh.ARRAY_INDEX] = p[o + 3].to_int32_array(); var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);return m
static func _road(p: Array) -> Array:
	var w: PackedVector3Array = p[8].to_vector3_array(); var m: ArrayMesh = null; if w.size() > 0: var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = w;m = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_LINES, A)
	return [_rmesh(p, 0), _rmesh(p, 4), m]
func _prims() -> void :
	var b: = BoxMesh.new(); var a: = b.get_mesh_arrays(); var C: = PackedColorArray();C.resize(a[0].size());C.fill(Color.WHITE);a[Mesh.ARRAY_COLOR] = C;a[Mesh.ARRAY_TANGENT] = null;cube = ArrayMesh.new();cube.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
	a = [];a.resize(Mesh.ARRAY_MAX);a[0] = PackedVector3Array([Vector3(-0.5, 0, 0), Vector3(0.5, 0, 0), Vector3(0.5, 1, 0), Vector3(-0.5, 1, 0)]);a[1] = PackedVector3Array([Vector3.BACK, Vector3.BACK, Vector3.BACK, Vector3.BACK]);a[Mesh.ARRAY_TEX_UV] = PackedVector2Array([Vector2(0, 1), Vector2(1, 1), Vector2(1, 0), Vector2(0, 0)]);a[Mesh.ARRAY_COLOR] = PackedColorArray([Color.WHITE, Color.WHITE, Color.WHITE, Color.WHITE]);a[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 2, 1, 0, 3, 2]);tq = ArrayMesh.new();tq.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
static func _mk(a: Array, I: PackedInt32Array) -> ArrayMesh:
	if I.is_empty(): return null
	var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = a[0];A[1] = a[1];A[Mesh.ARRAY_TEX_UV] = a[2];A[Mesh.ARRAY_COLOR] = a[3];A[Mesh.ARRAY_INDEX] = I; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);return m
func _water(P: PackedVector3Array, U: PackedVector2Array, I: PackedInt32Array) -> void :

	var N: = PackedVector3Array();N.resize(P.size());N.fill(Vector3.UP); var B: = {}
	for t in range(0, I.size(), 3): var k: = Vector2i(floori(P[I[t]].x / 2304), floori(P[I[t]].z / 2304)); if not B.has(k): B[k] = PackedInt32Array()
	for t in range(0, I.size(), 3): var k: = Vector2i(floori(P[I[t]].x / 2304), floori(P[I[t]].z / 2304));B[k].append(I[t]);B[k].append(I[t + 1]);B[k].append(I[t + 2])
	for k in B:
		var mp: = {}; var p: = PackedVector3Array(); var u: = PackedVector2Array(); var ii: = PackedInt32Array();
		for i in B[k]:
			if not mp.has(i): mp[i] = p.size();p.append(P[i]);u.append(U[i])
			ii.append(mp[i])
		var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = p;A[1] = N.slice(0, p.size());A[Mesh.ARRAY_TEX_UV] = u;A[Mesh.ARRAY_INDEX] = ii; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var x: = MeshInstance3D.new();x.mesh = m;x.material_override = G.city.m_water;x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(x)
func _groundbody() -> void :
	body = StaticBody3D.new();body.collision_mask = 0;add_child(body); var cs: = CollisionShape3D.new(); var hm: = HeightMapShape3D.new();hm.map_width = 1025;hm.map_depth = 769; var H: = gz.duplicate();for i in H.size(): H[i] /= 18.0
	hm.map_data = H;cs.shape = hm;body.add_child(cs);body.scale = Vector3(18, 18, 18)
func _terrain(i0: int, k0: int, n: int, st: int) -> ArrayMesh:
	var w: = n / st + 1; var P: = PackedVector3Array(); var N: = PackedVector3Array(); var C: = PackedColorArray(); var I: = PackedInt32Array(); var ly: = (i0 / 256) + 4 * (k0 / 256); var col: = Color(ly / 16.0, 0, 0)
	P.resize(w * w);N.resize(w * w); var o: = 0
	for k in w: for i in w:
		var x: = i0 + i * st; var z: = k0 + k * st; var c: = x + z * 1025;P[o] = Vector3(x * 18.0 - HX, gz[c], z * 18.0 - HZ);N[o] = Vector3(gz[c - (1 if x > 0 else 0)] - gz[c + (1 if x < 1024 else 0)], 36.0, gz[c - (1025 if z > 0 else 0)] - gz[c + (1025 if z < 768 else 0)]).normalized();o += 1
	for k in w - 1: for i in w - 1: var a: = i + k * w;I.append_array([a, a + 1, a + w, a + 1, a + w + 1, a + w])
	for sd in 4:
		for q_ in w - 1:
			var a: int = [q_, w * (w - 1) + q_, q_ * w, q_ * w + w - 1][sd]; var b: int = [q_ + 1, w * (w - 1) + q_ + 1, (q_ + 1) * w, (q_ + 1) * w + w - 1][sd]; var s: = P.size();P.append(P[a] - Vector3(0, 9, 0));P.append(P[b] - Vector3(0, 9, 0));N.append(N[a]);N.append(N[b]);I.append_array([a, s, b, b, s, s + 1] if sd in [0, 3] else [a, b, s, b, s + 1, s]); if sd in [0, 3]: I.append_array([a, b, s, b, s + 1, s])
	C.resize(P.size());C.fill(col); var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = P;A[1] = N;A[Mesh.ARRAY_COLOR] = C;A[Mesh.ARRAY_INDEX] = I; var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);return m
func _rimland() -> void :
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var E: = []
	for i in range(0, 1024, 16): E.append(Vector2i(i, 0))
	for k in range(0, 768, 16): E.append(Vector2i(1024, k))
	for i in range(1024, 0, -16): E.append(Vector2i(i, 768))
	for k in range(768, 0, -16): E.append(Vector2i(0, k))
	var p: = func(e: Vector2i, d: float) -> Vector3: var q_: = Vector3(e.x * 18.0 - HX, gz[e.x + e.y * 1025], e.y * 18.0 - HZ);return q_ * Vector3(1.0 + d / HX, 0, 1.0 + d / HZ) + Vector3(0, lerpf(q_.y, 60.0, clampf(d / 6000.0, 0, 1)), 0)
	for i in E.size():
		var a: Vector2i = E[i]; var b: Vector2i = E[(i + 1) % E.size()]; var D: = [0.0, 1500.0, 6000.0, 40000.0]
		for j in 3: for v: Vector3 in [p.call(a, D[j]), p.call(a, D[j + 1]), p.call(b, D[j + 1]), p.call(a, D[j]), p.call(b, D[j + 1]), p.call(b, D[j])]: s.set_normal(Vector3.UP);s.set_color(Color(1, 0, 0));s.add_vertex(v)
	var m: = MeshInstance3D.new();m.mesh = s.commit();m.material_override = m_grd;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m)
func _grp() -> void :
	for t in TK: G.city.groups["tree_" + t] = {"dirt": true, "cp": Vector3.INF, "fw": Vector3.ZERO, "it": [], "lv": [], "car": false};G.city._group_make("tree_" + t, 1400)
	for t in CK: G.city.groups["car_" + t] = {"dirt": true, "cp": Vector3.INF, "fw": Vector3.ZERO, "it": [], "lv": [], "car": true};G.city._group_make("car_" + t, 700)
	for t in G.city.groups: for l in G.city.groups[t].lv: l[1].custom_aabb = AABB(Vector3(-9300, -60, -7000), Vector3(18600, 320, 14000))


func home() -> Array: return [Vector3(hometown.x, h(hometown.x, hometown.z) + 16, hometown.z), 230.0]
func _amax(p: Vector3) -> float:
	var m: = 0.0;for a in 16: for r in 9: m = maxf(m, h(p.x + sin(a * PI / 8) * r * 420, p.z + cos(a * PI / 8) * r * 420))
	return m
func inside(x: float, z: float, m: = 12.0) -> bool: return absf(x) < HX - m and absf(z) < HZ - m
func _th(x: float, z: float) -> float:
	var fx: = clampf((x + HX) / 18.0, 0, 1023.999); var fz: = clampf((z + HZ) / 18.0, 0, 767.999); var i: = int(fx); var k: = int(fz);fx -= i;fz -= k; var o: = i + k * 1025; var a: = gz[o]; var b: = gz[o + 1]; var c: = gz[o + 1025]
	if fx + fz <= 1.0: return a + (b - a) * fx + (c - a) * fz
	var e: = gz[o + 1026];return e + (c - e) * (1 - fx) + (b - e) * (1 - fz)
func h(x: float, z: float) -> float: return _th(x, z)
func _wv(x: float, z: float) -> int: return wm[clampi(int((x + HX) / 6), 0, 3071) + 3072 * clampi(int((z + HZ) / 6), 0, 2303)]
func water(x: float, z: float) -> bool: return _wv(x, z) > 1
func ghw(x: float, z: float) -> float: var w: = _wv(x, z);return _th(x, z) + (maxf(w - 1, 0) / 16.0 if w > 1 else 0.0)
func _cands(x0: float, z0: float, x1: float, z1: float) -> Array:
	var o: = {};for k in range(clampi(floori((z0 + HZ) / GC), 0, NGZ - 1), clampi(floori((z1 + HZ) / GC), 0, NGZ - 1) + 1): for i in range(clampi(floori((x0 + HX) / GC), 0, NGX - 1), clampi(floori((x1 + HX) / GC), 0, NGX - 1) + 1):
		var g: = i + k * NGX;for j in range(gs[g], gs[g + 1]): var b: = gl[j]; if bx[b * 6] <= x1 and bx[b * 6 + 3] >= x0 and bx[b * 6 + 2] <= z1 and bx[b * 6 + 5] >= z0: o[b] = true
	return o.keys()
func _bbox(b: int) -> AABB: var p: = Vector3(bx[b * 6], bx[b * 6 + 1], bx[b * 6 + 2]);return AABB(p, Vector3(bx[b * 6 + 3], bx[b * 6 + 4], bx[b * 6 + 5]) - p)
func _tri(b: int, a: Vector3, c: Vector3) -> Variant:
	var D: = _sdat(bi[b * BN + 7]); var P: PackedVector3Array = D[0]; var I: PackedInt32Array = D[4]; var o: = bi[b * BN] * 3; var best = null; var bd: = INF
	for t in range(o, o + bi[b * BN + 1] * 3, 3):
		var w = Geometry3D.segment_intersects_triangle(a, c, P[I[t]], P[I[t + 1]], P[I[t + 2]]); if w == null: w = Geometry3D.segment_intersects_triangle(c, a, P[I[t]], P[I[t + 1]], P[I[t + 2]])
		if w != null and a.distance_squared_to(w) < bd: bd = a.distance_squared_to(w);best = w
	return best
func top_h(x: float, z: float) -> float:
	var m: = - INF
	for b in _cands(x, z, x, z):
		if bx[b * 6 + 4] <= m: continue
		var B: Bd = act.get(b)
		if B and B.on:
			var l: = B.inv * Vector3(x, 0, z); var i: = floori(l.x / B.s.x); var k: = floori(l.z / B.s.z); if i < 0 or k < 0 or i >= B.nx or k >= B.nz: continue
			for j in range(B.ny - 1, -1, -1): if B.al[i + B.nx * (k + B.nz * j)]: m = maxf(m, B.x.origin.y + (j + 1) * B.s.y);break
			continue
		var w = _tri(b, Vector3(x, bx[b * 6 + 4] + 1, z), Vector3(x, bx[b * 6 + 1] - 1, z)); if w != null: m = maxf(m, w.y)
	return m
func occ(p: Vector3) -> bool: return top_h(p.x, p.z) > p.y
func trace(a: Vector3, c: Vector3, r: float, coarse: bool) -> Dictionary:
	var d: = c - a; var L: = d.length(); var n: = maxi(1, ceili(L / (5.0 if coarse else 0.8))); var tg: = INF
	for i in range(0, n + 1):
		var p: = a + d * (float(i) / n); if p.y > maxy and d.y >= 0: break
		if p.y < G.rubble.height(p.x, p.z) + r * 0.5: tg = float(i) / n;break
	var e: = a + d * minf(tg, 1.0); var bh = null; var bd: = INF; var un: = 1; var sn: = maxi(1, ceili(L / 90.0)); var seen: = {}
	if minf(a.y, e.y) < maxy: for q_ in sn:
		var u: = a + (e - a) * (float(q_) / sn); var v: = a + (e - a) * (float(q_ + 1) / sn)
		for b in _cands(minf(u.x, v.x), minf(u.z, v.z), maxf(u.x, v.x), maxf(u.z, v.z)):
			if seen.has(b): continue
			seen[b] = true; var bb: = _bbox(b).grow(0.05); if not bb.has_point(a) and bb.intersects_segment(a, e) == null: continue
			var B: Bd = act.get(b); var w = null
			if B and B.on:
				var la: = B.inv * a; var ld: = B.inv.basis * (e - a); var m: = maxi(1, ceili(ld.length() / 0.7))
				for i in m + 1:
					var l: = la + ld * (float(i) / m); var x: = floori(l.x / B.s.x); var y: = floori(l.y / B.s.y); var z: = floori(l.z / B.s.z)
					if x >= 0 and y >= 0 and z >= 0 and x < B.nx and y < B.ny and z < B.nz and B.al[x + B.nx * (z + B.nz * y)]: w = B.x * l;break
			else: w = _tri(b, a, e)
			if w != null and a.distance_squared_to(w) < bd: bd = a.distance_squared_to(w);bh = w
		if bh != null: break
	if bh != null: return {"p": bh, "b": null, "c": -1} if coarse else {"p": bh, "b": null, "c": -1, "u": true}
	return {"p": e, "b": null, "c": -1} if tg < INF else {}


func focus(p: Vector3) -> void :
	var w: = Vector2(roundf(p.x / 96.0) * 96.0, roundf(p.z / 96.0) * 96.0); if w == win and prept > 0: return
	prept = 1.0;win = w;G.rubble.recentre(int(w.x), int(w.y));G.city.sc_move(int(w.x), int(w.y))
	for m: ShaderMaterial in [mat, m_grd, m_rd, G.city.m_grass]: if m: m.set_shader_parameter("win", w)
func prep(p: Vector3, r0: float) -> void :
	for b in _cands(p.x - r0 * 1.9 - 4, p.z - r0 * 1.9 - 4, p.x + r0 * 1.9 + 4, p.z + r0 * 1.9 + 4): _act(b)
	hotp.append([p, G.time + 60.0])
func aim(L: Array) -> void :
	if L.is_empty(): return
	hotp.clear();focus(L[0][0]);alt0 = 0.0;for q_ in L: prep(q_[0], q_[1]);alt0 = maxf(alt0, _amax(q_[0]))
	G.city.alt0 = alt0
func _hotat(x0: float, z0: float, x1: float, z1: float) -> Array:
	var o: = [];for i in range(clampi(floori((x0 + HX) / CHS), 0, NCX - 1), clampi(floori((x1 + HX) / CHS), 0, NCX - 1) + 1): for k in range(clampi(floori((z0 + HZ) / CHS), 0, NCZ - 1), clampi(floori((z1 + HZ) / CHS), 0, NCZ - 1) + 1):
		var c: Chk = chs.get(i + k * NCX); if c == null: c = Chk.new();c.i = i + k * NCX;c.lo = Vector2(i * CHS - HX, k * CHS - HZ);chs[c.i] = c
		if c.busy: c.busy = false;c.P = []
		if c.P.is_empty(): _cset(c, _craw(c.i))
		if c.hot == null: _heat(c)
		o.append(c)
	return o
func _clear(p: Vector3, d: Vector3) -> void :
	hotp.append([p, G.time + 60.0]); var s: = Vector3(d.z, 0, - d.x)
	for c: Chk in _hotat(p.x - 40, p.z - 40, p.x + 40, p.z + 40): for it in c.hot.tr.it:
		var q_: Vector3 = it.p - p;q_.y = 0; var f: = q_.dot(d); if q_.length() < 34.0 or (f > 0 and f < 110 and absf(q_.dot(s)) < 9.0): it.x.basis = it.x.basis.orthonormalized().scaled(Vector3.ONE * 0.001);it.x0 = it.x;G.city._enc(it, it.x, it.q)
func spot(t: Vector3, a: Vector3, r: float) -> Vector3:
	for q_ in 60:
		var g: = a.rotated(Vector3.UP, (q_ % 6) * 0.05 * (1 if q_ % 2 else -1)); var d: = r + (q_ / 6) * 45.0; var p: = Vector3(t.x, 0, t.z) + g * d; var ok: = not water(p.x, p.z)
		for o: float in [0.0, 12.0, 26.0, 50.0, 90.0]: var e: = p - g * o; if ok and top_h(e.x, e.z) > h(e.x, e.z) + 1.0 + o * 0.12: ok = false
		if ok: p.y = h(p.x, p.z);_clear(p, - g);return p
	var z: = Vector3(t.x, 0, t.z) + a * r;z.y = maxf(h(z.x, z.z), top_h(z.x, z.z));return z

var br_: = []
func brink(t: Vector3, a: Vector3, dmin: float) -> Vector3:
	if br_.size() == 3 and br_[0] == Engine.get_process_frames() and br_[1].distance_to(t) < 250.0: return br_[2]
	var W: = HX - 90.0; var H: = HZ - 90.0; var L: = []
	for q_ in 670:
		var s: = q_ * 96.0; var p: = Vector3.ZERO
		if s < W * 2: p = Vector3( - W + s, 0, - H)
		elif s < W * 4: p = Vector3( - W + s - W * 2, 0, H)
		elif s < W * 4 + H * 2: p = Vector3( - W, 0, - H + s - W * 4)
		else: p = Vector3(W, 0, minf( - H + s - W * 4 - H * 2, H))
		var v: = Vector3(p.x - t.x, 0, p.z - t.z); var d: = v.length();L.append([v.angle_to(a) + maxf(0.0, dmin - d) / dmin * 4.0, p])
	L.sort_custom( func(x, y): return x[0] < y[0]); var best: Vector3 = L[0][1]; var bs: = INF
	for i in mini(L.size(), 260):
		var p: Vector3 = L[i][1]; if bs < L[i][0]: break
		if water(p.x, p.z): continue
		var g: = Vector3(t.x - p.x, 0, t.z - p.z).normalized(); var n: = _cands(p.x - 130, p.z - 130, p.x + 130, p.z + 130).size(); var ok: = true
		for o: float in [0.0, 12.0, 26.0, 50.0, 90.0, 140.0]: var e: = p + g * o; if top_h(e.x, e.z) > h(e.x, e.z) + 1.0 + o * 0.12: ok = false
		var sc: float = L[i][0] + n * 0.12 + (0.0 if ok else 5.0); if sc < bs: bs = sc;best = p
	best.y = h(best.x, best.z);_clear(best, Vector3(t.x - best.x, 0, t.z - best.z).normalized());br_ = [Engine.get_process_frames(), t, best];return best


var pre: = Vector2.INF
func _task(k: String, o, f: Callable) -> void : nbusy += 1;tasks.append(WorkerThreadPool.add_task( func(): var t_: = Time.get_ticks_usec(); var r = f.call();mtx.lock();out.append([k, o, r]); var e_: Array = tk_.get_or_add(k, [0, 0]);e_[0] += 1;e_[1] += (Time.get_ticks_usec() - t_) / 1000;mtx.unlock()))
var tk_: = {}
func _left() -> int:
	var n: = nbusy;for s: Sec in secs: if s.want == 2 and not s.near and not s.bn and isec[s.i * 3 + 2] > 40: n += 1
	return n
func _stream() -> void :
	var cp: Vector3 = G.cam.global_position; var mp: bool = G.cam.mode == "map"; var mz: float = G.cam.mapz; var ql: = G.ql; var zf: = clampf(62.0 / G.cam.fov, 1.0, 1.6); var gy: = h(cp.x, cp.z); var al: = maxf(cp.y - gy - 60.0, 0.0)
	var Rn: float = [380.0, 620.0, 1000.0][ql] * zf; var Rf: float = [2100.0, 3600.0, 5600.0][ql]; var Rd: float = [150.0, 260.0, 400.0][ql] * zf; var Rt: float = [450.0, 750.0, 1100.0][ql]; var Rh: float = [30.0, 45.0, 60.0][ql]; var Rc: float = [220.0, 360.0, 550.0][ql] * zf
	if mp: al = 0.0;Rn = mz * 0.75 if mz < 700 else -1.0;Rf = mz * 1.15 if mz < 2800 else -1.0;Rd = mz * 0.8 if mz < 420 else -1.0;Rt = minf(mz * 1.1, 1100) if mz < 1100 else -1.0;Rh = -1.0;Rc = Rd
	m_tr.set_shader_parameter("lod", Vector2(0, 1000000.0 if mp else Rt));m_trf.set_shader_parameter("lod", Vector2(Rt if not mp or Rt > 0 else 0.0, 10000000.0) if not mp else Vector2(0, 10000000.0));m_grd.set_shader_parameter("flat_", 1.0 if mp and mz > 900 else 0.0)
	var c2: = Vector2(cp.x, cp.z); var Q: = []; var fine: = PackedByteArray();fine.resize(48)
	for s: Sec in secs:
		var q_: = c2 - c2.clamp(s.lo, s.lo + Vector2(SEC, SEC));s.d = sqrt(q_.length_squared() + al * al); if pre.x < 100000000.0 and not mp: s.d = minf(s.d, (pre - pre.clamp(s.lo, s.lo + Vector2(SEC, SEC))).length() + 60.0)
		var hy: = 1.12 if s.want > 0 else 1.0; var w: = 0
		if s.d < Rn * (1.12 if s.want == 2 else 1.0): w = 2
		elif s.d < Rf * hy: w = 1
		if w == 0 and s.want > 0: _free([s.near, s.far, s.tr]);s.near = null;s.far = null;s.tr = null
		s.want = w; if w == 2 and not s.near and not s.bn: Q.append([s.d, "n", s])
		if w >= 1 and not s.far and not s.bf and s.tr == null: Q.append([s.d + (300.0 if w == 2 else 0.0), "f", s])
		if w < 2 and s.near and s.far: _free([s.near]);s.near = null
		if s.far: s.far.visible = s.near == null
		if s.tr and s.tr.multimesh: s.tr.visible = not mp or Rt < 0
		var wr: = s.d < Rn * (1.25 if s.rd else 1.15) and ( not mp or mz < 700)
		if wr and s.rd == null and not s.br: Q.append([s.d + 60.0, "r", s])
		if not wr and s.rd: _free([s.rd, s.rf, s.wi]);s.rd = null;s.rf = null;s.wi = null
		if s.rf: s.rf.visible = s.d < Rn * 0.62
		if s.wi: s.wi.visible = s.d < 420.0 and not mp
		if s.d < maxf(Rn * 1.4, 0): fine[(s.i % NSX) / 4 + 8 * ((s.i / NSX) / 4)] = 1
	for s: Sec in secs:
		var bk: int = (s.i % NSX) / 4 + 8 * ((s.i / NSX) / 4)
		if fine[bk] == 0: s.gf = _free([s.gf]);s.gc = _free([s.gc]);continue
		var f: = s.d < Rn * 1.4
		if f and s.gf == null and not s.bg: Q.append([s.d - 200, "g", s, 1])
		if not f and s.gc == null and not s.bg: Q.append([s.d - 100, "g", s, 4])
		if not f and s.gc and s.gf: s.gf = _free([s.gf])
		if f and s.gf and s.gc: s.gc = _free([s.gc])
	for i in 48:
		var rd: = fine[i] == 1; if rd: for q_ in 16: var s: Sec = secs[(i % 8) * 4 + q_ % 4 + NSX * ((i / 8) * 4 + q_ / 4)]; if s.gf == null and s.gc == null: rd = false;break
		blks[i].visible = not rd; if fine[i] == 1: for q_ in 16: var s: Sec = secs[(i % 8) * 4 + q_ % 4 + NSX * ((i / 8) * 4 + q_ / 4)];for m in [s.gf, s.gc]: if m: m.visible = rd
	var Rm: = maxf(Rt, maxf(Rd, 0)); var seen: = {}
	if al < Rm: for k in range(maxi(0, floori((cp.z - Rm + HZ) / CHS)), mini(NCZ - 1, floori((cp.z + Rm + HZ) / CHS)) + 1): for i in range(maxi(0, floori((cp.x - Rm + HX) / CHS)), mini(NCX - 1, floori((cp.x + Rm + HX) / CHS)) + 1): _wantc(i + k * NCX, c2, al, Rm, seen, Q)
	for q_ in hotp: if q_[1] > G.time and not mp: _wantc(_cof(q_[0].x, q_[0].z), c2, 0.0, 1000000000.0, seen, Q)
	for i in chs.keys():
		var c: Chk = chs[i]
		if not seen.has(i):
			if not c.busy: _cfree(c);chs.erase(i)
		else:
			if c.busy: continue
			if c.P.is_empty(): continue
			var hw: = (c.d < Rh * (1.4 if c.hot else 1.0) and al < 80.0) or _ishot(c)
			if hw and c.hot == null: Q.append([-50.0, "h", c])
			elif not hw and c.hot != null: _cold(c)
			if c.d < Rd * (1.1 if c.bx or c.qd else 1.0):
				if c.bx == null and c.qd == null: _cbox(c)
			elif c.bx or c.qd: c.bx = _free([c.bx]);c.qd = _free([c.qd])
			var ff: = c.d < Rd * (0.95 if c.fn else 0.85)
			if ff and c.fn == null and c.P[12].size() > 0: _cfence(c)
			elif not ff and c.fn: c.fn = _free([c.fn])
			for m in c.cr: m.visible = c.d < Rc and c.hot == null
			if c.tr: c.tr.visible = c.hot == null and ( not mp or Rt > 0)
	Q.sort_custom( func(a, b): return a[0] < b[0]); var hn: = 0
	for q_ in Q:
		if q_[1] == "h":
			if hn < 1: hn += 1;_heat(q_[2])
	Qp = Q.filter( func(q_): return q_[1] != "h");_pump()
	pt_ -= 1; if pdirt or pcp.distance_squared_to(cp) > 400.0 or pt_ < 0: pt_ = 25;pcp = cp;_pbuild()
	for x in pm: if mp: x.visible = false
	if mp: lampm.visible = false;pdirt = true
	idle_ = Q.is_empty() and nbusy == 0; if G.city.env: G.city.env.environment.fog_enabled = not mp
var pt_: = 0; var pcp: = Vector3.INF; var Qp: = []; var nw_: = clampi(OS.get_processor_count() - 2, 3, 6)
func _pump() -> void :
	while nbusy < nw_ and not Qp.is_empty():
		var q_: Array = Qp.pop_front()
		match q_[1]:
			"n":
				var s: Sec = q_[2]
				if s.bn or s.near: continue
				s.bn = true;_task("n", s, func(): return _sdat(s.i))
			"f":
				var s: Sec = q_[2]
				if s.bf or s.far: continue
				s.bf = true;_task("f", s, func(): var p: = _sraw(s.i, true);return _arrs(p, 0) + [p[5].to_float32_array()])
			"r":
				var s: Sec = q_[2]
				if s.br or s.rd: continue
				s.br = true;_task("r", s, func(): return _road(_parts(_raw(ignd[s.i * 3], ignd[s.i * 3 + 1], ignd[s.i * 3 + 2]))))
			"c":
				var c: Chk = q_[2]
				if c.busy or chs.get(c.i) != c or not c.P.is_empty(): continue
				c.busy = true;_task("c", c, func(): return _craw(c.i))
			"g":
				var s: Sec = q_[2]
				if s.bg: continue
				s.bg = true; var st: int = q_[3];_task("g", s, func(): return [st, _terrain((s.i % NSX) * 32, (s.i / NSX) * 32, 32, st)])
func _free(a: Array) -> Variant:
	for m in a: if m: m.queue_free()
	return null
func _cof(x: float, z: float) -> int: return clampi(floori((x + HX) / CHS), 0, NCX - 1) + NCX * clampi(floori((z + HZ) / CHS), 0, NCZ - 1)
func _wantc(i: int, c2: Vector2, al: float, R: float, seen: Dictionary, Q: Array) -> void :
	var lo: = Vector2((i % NCX) * CHS - HX, (i / NCX) * CHS - HZ); var q_: = c2 - c2.clamp(lo, lo + Vector2(CHS, CHS)); var d: = sqrt(q_.length_squared() + al * al); if d > R * (1.1 if chs.has(i) else 1.0) or seen.has(i): return
	seen[i] = true; var c: Chk = chs.get(i); if c == null: c = Chk.new();c.i = i;c.lo = lo;chs[i] = c
	c.d = d; if c.P.is_empty() and not c.busy: Q.append([d * 0.8, "c", c])
func _ishot(c: Chk) -> bool:
	for q_ in hotp: if q_[1] > G.time: var p: = Vector2(q_[0].x, q_[0].z); if p.distance_to(p.clamp(c.lo, c.lo + Vector2(CHS, CHS))) < 35.0: return true
	return false
func _take(n: int) -> void :
	while n > 0:
		mtx.lock(); var r = out.pop_front();mtx.unlock(); if r == null: break
		nbusy -= 1;n -= 1
		match r[0]:
			"n": var s: Sec = r[1];s.bn = false; if s.want == 2 and s.near == null: s.near = _smesh(r[2], s.i, 9, true);s.near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.q("bshadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; if s.far: s.far.visible = false
			"f":
				var s: Sec = r[1];s.bf = false; if s.want == 0: continue
				if s.far == null: s.far = _smesh(r[2], s.i, 11, false);s.far.visible = s.near == null
				var F: PackedFloat32Array = r[2][5]; if s.tr == null: s.tr = _trmm(F, m_trf, null)
			"g":
				var s: Sec = r[1];s.bg = false; var m: = MeshInstance3D.new();m.mesh = r[2][1];m.material_override = m_grd;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.visible = not blks[(s.i % NSX) / 4 + 8 * ((s.i / NSX) / 4)].visible;add_child(m)
				if r[2][0] == 1: _free([s.gf]);s.gf = m
				else: _free([s.gc]);s.gc = m
			"r":
				var s: Sec = r[1];s.br = false; if s.rd: continue
				var L: = [];for j in 3: var m: = MeshInstance3D.new();m.mesh = r[2][j];m.material_override = m_wi if j == 2 else m_rd;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);L.append(m)
				s.rd = L[0];s.rf = L[1];s.wi = L[2]
			"c": var c: Chk = r[1]; if chs.get(c.i) == c and c.busy: c.busy = false;_cset(c, r[2])
			"b": _cutdone(r[1], r[2])
			"w":
				var B: Bd = r[1]
				if act.get(B.id) == B and B.on and r[2][0] == B.tv and B.mi:
					var a: Array = r[2][1]
					if a[0].is_empty(): B.th = _free([B.th])
					else:
						if B.th == null: B.th = MeshInstance3D.new();B.th.material_override = mat;B.th.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;B.mi.add_child(B.th)
						var ix: = PackedInt32Array(range(a[0].size()));B.th.mesh = _mk(a, ix)
func _smesh(a: Array, s: int, col: int, near: bool) -> MeshInstance3D:
	var P: PackedVector3Array = a[0]; if ons.has(s): P = P.duplicate();for b: int in ons[s]: var c: = _bbox(b).get_center();for j in range(bi[b * BN + col], bi[b * BN + col] + bi[b * BN + col + 1]): P[j] = c
	var m: = MeshInstance3D.new();m.mesh = _mk([P, a[1], a[2], a[3]], a[4]);m.material_override = mat;m.lod_bias = 100;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);return m
func _trmm(F: PackedFloat32Array, m: Material, its) -> MultiMeshInstance3D:
	var n: = F.size() / 5; var x: = MultiMeshInstance3D.new();x.material_override = m;x.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(x); if n == 0: return x
	var B: = PackedFloat32Array();B.resize(n * 16); var lo: = Vector3(F[0], F[1], F[2]); var hi: = lo
	for i in n:
		var o: = i * 5; var p: = Vector3(F[o], F[o + 1], F[o + 2]); var s: = F[o + 3]; var q_: = i * 16; var a: = G.h(int(p.x * 3), int(p.z * 3)) * TAU; var ca: = cos(a) * s; var sa: = sin(a) * s;lo = lo.min(p);hi = hi.max(p)
		B[q_] = ca;B[q_ + 2] = sa;B[q_ + 3] = p.x;B[q_ + 5] = s;B[q_ + 7] = p.y;B[q_ + 8] = - sa;B[q_ + 10] = ca;B[q_ + 11] = p.z;B[q_ + 12] = F[o + 4] / 8.0;B[q_ + 13] = 1.0;B[q_ + 14] = 1.0;B[q_ + 15] = 0.0
		if its != null:
			var it: Dictionary = its[i]; if it.has("fell") or it.q.a > 0: var b: Basis = it.x.basis;B[q_] = b.x.x;B[q_ + 1] = b.y.x;B[q_ + 2] = b.z.x;B[q_ + 4] = b.x.y;B[q_ + 5] = b.y.y;B[q_ + 6] = b.z.y;B[q_ + 8] = b.x.z;B[q_ + 9] = b.y.z;B[q_ + 10] = b.z.z;B[q_ + 15] = it.q.a
	var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.mesh = tq;mm.instance_count = n;mm.buffer = B;mm.custom_aabb = AABB(lo, hi - lo).grow(16);x.multimesh = mm;return x
func _cset(c: Chk, P: Array) -> void :
	c.P = P; var K = kept.get(c.i);c.tr = _trmm(P[6].to_float32_array(), m_tr, K.tr.it if K else null);_ccars(c);_pset(c)
func _ccars(c: Chk) -> void :
	for m in c.cr: m.queue_free()
	c.cr.clear(); var F: PackedFloat32Array = c.P[7].to_float32_array(); var K = kept.get(c.i); var T_: = [[], [], [], []];for i in F.size() / 6: T_[int(F[i * 6 + 4])].append(i)
	for t in 4:
		if T_[t].is_empty(): continue
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.use_custom_data = true;mm.mesh = G.city.meshes["car_" + CK[t] + "_x"];mm.instance_count = T_[t].size(); var j: = 0
		for i in T_[t]:
			var cc: Array = City.CARC[int(F[i * 6 + 5]) % 12]; var x: = Transform3D(Basis(Vector3.UP, F[i * 6 + 3]), Vector3(F[i * 6], F[i * 6 + 1], F[i * 6 + 2])); var q_: = Color(cc[0], cc[1], cc[2], 0)
			if K: x = K.cars[i].x;q_.a = K.cars[i].d
			mm.set_instance_transform(j, x);mm.set_instance_custom_data(j, q_);mm.set_instance_color(j, Color.WHITE);j += 1
		var m: = MultiMeshInstance3D.new();m.multimesh = mm;m.material_override = G.city.m_car;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);c.cr.append(m)
func _cbox(c: Chk) -> void :
	var n: int = c.P[0].size() / 64; var N: = MultiMeshInstance3D.new();N.material_override = mat;add_child(N);c.bx = N
	if n > 0:
		var F: PackedFloat32Array = c.P[0].to_float32_array();for b: int in onc.get(c.i, []): for i in range(bi[b * BN + 2] * 16, (bi[b * BN + 2] + bi[b * BN + 3]) * 16): F[i] = 0.0
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.mesh = cube;mm.instance_count = n;mm.buffer = F;mm.custom_aabb = AABB(Vector3(c.lo.x - 40, -20, c.lo.y - 40), Vector3(CHS + 80, 210, CHS + 80));N.multimesh = mm;N.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.ql == 2 else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if c.P[5].size() > 0:
		var a: = _arrs(c.P, 1); var I: PackedInt32Array = _punch(c, a)
		for b: int in onc.get(c.i, []): for i in range(bi[b * BN + 4] * 3, (bi[b * BN + 4] + bi[b * BN + 5]) * 3): I[i] = 0
		var m: = MeshInstance3D.new();m.mesh = _mk(a, I);m.material_override = mat;m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(m);c.qd = m
func _heat(c: Chk) -> void :
	var K = kept.get(c.i); if K == null:
		var F: PackedFloat32Array = c.P[6].to_float32_array(); var E: = {"c": Vector3(c.lo.x + CHS / 2, 0, c.lo.y + CHS / 2), "L": [], "it": []};K = {"tr": E, "cars": []}
		for i in F.size() / 5: var o: = i * 5; var p: = Vector3(F[o], F[o + 1], F[o + 2]); var it: Dictionary = G.city.mk_item(Transform3D(Basis(Vector3.UP, G.h(int(p.x * 3), int(p.z * 3)) * TAU).scaled(Vector3.ONE * F[o + 3]), p), Color(0, 0, 0, 0), "tree_" + TK[int(F[o + 4])]);E.it.append(it);E.L.append(["t", p.x, p.z])
		E.c.y = h(E.c.x, E.c.z);F = c.P[7].to_float32_array()
		for i in F.size() / 6: var o: = i * 6; var cc: Array = City.CARC[int(F[o + 5]) % 12];K.cars.append(G.city.mk_item(Transform3D(Basis(Vector3.UP, F[o + 3]), Vector3(F[o], F[o + 1], F[o + 2])), Color(cc[0], cc[1], cc[2], 0), "car_" + CK[int(F[o + 4])]))
	c.hot = K; if c.tr: c.tr.visible = false
	for m in c.cr: m.visible = false
	for it in K.tr.it: it.g.it.append(it);it.g.dirt = true
	for it in K.cars: it.g.it.append(it);it.g.dirt = true;G.city.cars.append(it)
	G.city.trees.append(K.tr)
func _cold(c: Chk) -> void :
	var K: Dictionary = c.hot;c.hot = null; var ch: = false; var gone: = {};G.city.trees.erase(K.tr)
	for L in [K.tr.it, K.cars]: for it in L: gone[it.id] = true;it.g.dirt = true; if it.has("fell") or it.q.a > 0 or it.get("d", 0.0) > 0: ch = true
	for t in G.city.groups: var g: Dictionary = G.city.groups[t]; if g.it.size() > 0: g.it = g.it.filter( func(q_): return not gone.has(q_.id))
	G.city.cars = G.city.cars.filter( func(q_): return not gone.has(q_.id))
	if ch: kept[c.i] = K;_free([c.tr]);c.tr = _trmm(c.P[6].to_float32_array(), m_tr, K.tr.it);_ccars(c)
func _cfree(c: Chk) -> void :
	if c.hot != null: _cold(c)
	_free([c.tr, c.bx, c.qd, c.fn] + c.cr);c.cr.clear();c.pr.clear();pdirt = true
func quality() -> void :
	for s: Sec in secs: if s.near: s.near.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.q("bshadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _act(b: int) -> Bd:
	if act.has(b): return act[b]
	var B: = Bd.new();B.id = b;act[b] = B;_task("b", B, func(): return _cut(b));return B
func _cutdone(B: Bd, r: Bd) -> void :
	if act.get(B.id) != B: return
	for k in ["x", "inv", "nx", "ny", "nz", "s", "n", "ex", "al", "inn", "hp", "d0", "gr", "A", "rg", "bb"]: B.set(k, r.get(k))
	B.ready = true; var q_: = B.q;B.q = []
	for e in q_: _hurt(B, e[0], e[1], e[2])
static func _slab(L: Array, ax: int, s: float, n: int) -> Array:
	if n <= 1: return L
	var o: = []
	for p in L:
		var V: PackedVector3Array = p[0]; var U: PackedVector2Array = p[1]; var mn: = INF; var mx: = - INF;for v in V: mn = minf(mn, v[ax]);mx = maxf(mx, v[ax])
		var i0: = clampi(floori((mn + 0.02) / s), 0, n - 1); var i1: = clampi(floori((mx - 0.02) / s), 0, n - 1)
		for i in range(i0, i1):
			var d: = (i + 1) * s; var a: = PackedVector3Array(); var au: = PackedVector2Array(); var b: = PackedVector3Array(); var bu: = PackedVector2Array(); var m: = V.size()
			for j in m:
				var v: = V[j]; var w: = V[(j + 1) % m]; var e: = v[ax] - d; var f: = w[ax] - d
				if e <= 0: a.append(v);au.append(U[j])
				if e >= 0: b.append(v);bu.append(U[j])
				if (e < 0 and f > 0) or (e > 0 and f < 0): var t: = e / (e - f); var x: = v.lerp(w, t); var ux: = U[j].lerp(U[(j + 1) % m], t);a.append(x);au.append(ux);b.append(x);bu.append(ux)
			if a.size() > 2: o.append([a, au, p[2]])
			V = b;U = bu; if V.size() < 3: break
		if V.size() > 2: o.append([V, U, p[2]])
	return o
const BXV: = [[0, 3, 2, 1], [4, 5, 6, 7], [0, 1, 5, 4], [1, 2, 6, 5], [2, 3, 7, 6], [3, 0, 4, 7]]
func _cut(b: int) -> Bd:
	var B: = Bd.new();B.id = b; var o: = b * BN; var D: = _sdat(bi[o + 7]); var P: PackedVector3Array = D[0]; var N: PackedVector3Array = D[1]; var U: PackedVector2Array = D[2]; var C: PackedColorArray = D[3]; var I: PackedInt32Array = D[4]; var t0: = bi[o] * 3; var t1: = t0 + bi[o + 1] * 3

	var hs: = {};for t in range(t0, t1): var e: = P[I[t]] - P[I[t + 1 if t % 3 < 2 else t - 2]]; if absf(e.y) < 0.05 and e.length_squared() > 0.5: var a: = fposmod(atan2(e.z, e.x), PI / 2); var k: = roundi(rad_to_deg(a)) % 90; var g: Array = hs.get_or_add(k, [0.0, 0.0, 0.0]);g[0] += e.length(); if e.length() > g[1]: g[1] = e.length();g[2] = a
	var ba: = 0.0; var bw: = 0.0;for k in hs: if hs[k][0] > bw: bw = hs[k][0];ba = hs[k][2]
	var R: = Basis(Vector3.UP, - ba); var Ri: = R.inverse(); var lo: = Vector3(INF, INF, INF); var hi: = - lo
	for t in range(t0, t1): var v: = Ri * P[I[t]];lo = lo.min(v);hi = hi.max(v)
	var sz: = hi - lo; var cap: float = [3500.0, 7000.0, 11000.0][G.ql]; var c0: = 3.2; var nn: = (sz.x / c0 + 1) * (sz.y / 3.0 + 1) * (sz.z / c0 + 1); if nn > cap: c0 *= pow(nn / cap, 0.34)
	B.nx = maxi(1, roundi(sz.x / c0));B.nz = maxi(1, roundi(sz.z / c0));B.ny = maxi(1, roundi(sz.y / minf(c0, 5.0) if nn > cap else sz.y / 3.0));B.s = Vector3(maxf(sz.x, 0.5) / B.nx, maxf(sz.y, 0.5) / B.ny, maxf(sz.z, 0.5) / B.nz);B.n = B.nx * B.ny * B.nz;B.x = Transform3D(R, R * lo);B.inv = B.x.affine_inverse();B.bb = _bbox(b)
	var L: = [];for t in range(t0, t1, 3): L.append([PackedVector3Array([B.inv * P[I[t]], B.inv * P[I[t + 1]], B.inv * P[I[t + 2]]]), PackedVector2Array([U[I[t]], U[I[t + 1]], U[I[t + 2]]]), [Ri * N[I[t]], C[I[t]]]])
	L = _slab(_slab(_slab(L, 0, B.s.x, B.nx), 1, B.s.y, B.ny), 2, B.s.z, B.nz); var W: = {}; var ra: = PackedFloat32Array();ra.resize(B.nx * B.nz); var rj: = PackedInt32Array();rj.resize(B.nx * B.nz);rj.fill(-1)
	for p in L:
		var c: = Vector3.ZERO;for v in p[0]: c += v
		c = c / p[0].size() - p[2][0] * 0.06; var i: = _cl(B, c);W.get_or_add(i, []).append(p)
		if p[2][0].y > 0.35: var g: = i % (B.nx * B.nz); var ar: = 0.0;for j in range(1, p[0].size() - 1): ar += (p[0][j] - p[0][0]).cross(p[0][j + 1] - p[0][0]).length() * 0.5;ra[g] += ar * p[2][0].y;rj[g] = maxi(rj[g], i / (B.nx * B.nz))

	if bi[o + 3] + bi[o + 5] > 0:
		var cp: = _craw(bi[o + 8]); var F: PackedFloat32Array = cp[0].slice(bi[o + 2] * 64, (bi[o + 2] + bi[o + 3]) * 64).to_float32_array()
		for q_ in F.size() / 16:
			var f: = q_ * 16; var ex_: = B.inv.basis * Vector3(F[f], F[f + 4], F[f + 8]) / 2; var ey: = B.inv.basis * Vector3(F[f + 1], F[f + 5], F[f + 9]) / 2; var ez: = B.inv.basis * Vector3(F[f + 2], F[f + 6], F[f + 10]) / 2; var c: = B.inv * Vector3(F[f + 3], F[f + 7], F[f + 11]); var col: = Color(F[f + 12], F[f + 13], F[f + 14], 0.0); var v: = [c - ex_ - ey - ez, c + ex_ - ey - ez, c + ex_ - ey + ez, c - ex_ - ey + ez, c - ex_ + ey - ez, c + ex_ + ey - ez, c + ex_ + ey + ez, c - ex_ + ey + ez]; var i: = _cl(B, c); var w: Array = W.get_or_add(i, [])
			for fc in BXV: var m: Vector3 = (v[fc[0]] + v[fc[2]]) / 2 - c;w.append([PackedVector3Array([v[fc[0]], v[fc[1]], v[fc[2]], v[fc[3]]]), PackedVector2Array([Vector2.ZERO, Vector2.ZERO, Vector2.ZERO, Vector2.ZERO]), [m.normalized(), col]])
		if bi[o + 5] > 0:
			var a: = _arrs(cp, 1);for t in range(bi[o + 4] * 3, (bi[o + 4] + bi[o + 5]) * 3, 3): var V: = PackedVector3Array([B.inv * a[0][a[4][t]], B.inv * a[0][a[4][t + 1]], B.inv * a[0][a[4][t + 2]]]);W.get_or_add(_cl(B, (V[0] + V[1] + V[2]) / 3), []).append([V, PackedVector2Array([a[2][a[4][t]], a[2][a[4][t + 1]], a[2][a[4][t + 2]]]), [Ri * a[1][a[4][t]], a[3][a[4][t]]]])
	B.ex.resize(B.n);B.al.resize(B.n);B.inn.resize(B.n);B.hp.resize(B.n);B.hp.fill(0.7);B.d0.resize(B.n);B.gr.resize(B.n); var lay: = B.nx * B.nz;for i in W: B.ex[i] = 1

	if bi[o + 6] == 0:
		for g in lay:
			if ra[g] < B.s.x * B.s.z * 0.88: continue
			var x: = g % B.nx; var z: = g / B.nx
			for j in rj[g] + 1:
				var i: = g + j * lay;B.ex[i] = 1;B.inn[i] = 1; var w: Array = W.get_or_add(i, []); var q0: = Vector3(x, j, z) * B.s; var q1: = q0 + B.s
				if j > 0: var fc: = G.h(b, i, 5) * 0.08 + 0.58;w.append([PackedVector3Array([q0, Vector3(q1.x, q0.y, q0.z), Vector3(q1.x, q0.y, q1.z), Vector3(q0.x, q0.y, q1.z)]), PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), [Vector3.UP, Color(fc, fc * 0.98, fc * 0.94, 11 / 31.0)]])
				if j < rj[g] or rj[g] == 0:
					var hw: = G.h(b * 7 + x / 2, j * 31 + z / 2, 9); var wc: = Color.from_hsv([0.1, 0.14, 0.3, 0.55, 0.06][int(hw * 4.99)], 0.04 + 0.07 * hw, 0.78 + 0.1 * G.h(b, j));wc.a = 12 / 31.0
					if x > 0 and ra[g - 1] >= B.s.x * B.s.z * 0.88 and rj[g - 1] >= j and G.h(b + x, z, j) < 0.42: w.append([PackedVector3Array([q0, Vector3(q0.x, q0.y, q1.z), Vector3(q0.x, q1.y, q1.z), Vector3(q0.x, q1.y, q0.z)]), PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), [Vector3.RIGHT, wc]])
					if z > 0 and ra[g - B.nx] >= B.s.x * B.s.z * 0.88 and rj[g - B.nx] >= j and G.h(b + z, x, j + 40) < 0.42: w.append([PackedVector3Array([q0, Vector3(q1.x, q0.y, q0.z), Vector3(q1.x, q1.y, q0.z), Vector3(q0.x, q1.y, q0.z)]), PackedVector2Array([Vector2.ZERO, Vector2.RIGHT, Vector2.ONE, Vector2.DOWN]), [Vector3.BACK, wc]])
	B.al = B.ex.duplicate(); var OP: = PackedVector3Array(); var ON: = PackedVector3Array(); var OU: = PackedVector2Array(); var OC: = PackedColorArray(); var OI: = PackedInt32Array();B.rg.resize(B.n * 2 + 2)
	for i in B.n:
		B.rg[i * 2] = OI.size();B.rg[i * 2 + 1] = OP.size(); if not W.has(i): continue
		for p in W[i]:
			var s: = OP.size();OP.append_array(p[0]);OU.append_array(p[1]);for j in p[0].size(): ON.append(p[2][0]);OC.append(p[2][1])
			for j in range(1, p[0].size() - 1): OI.append(s);OI.append(s + j);OI.append(s + j + 1)
	B.rg[B.n * 2] = OI.size();B.rg[B.n * 2 + 1] = OP.size();B.A = [OP, ON, OU, OC, OI]
	for g in lay:
		var c: = _pw(B, g); var gh_: = _th(c.x, c.z) + 1.7;for j in B.ny: if B.ex[g + j * lay]: B.gr[g + j * lay] = 1 if c.y + (j - 0.5) * B.s.y <= gh_ else 0
	var dd: = _bfs(B);for i in B.n: B.d0[i] = mini(dd[i], 255)
	return B
static func _cl(B: Bd, c: Vector3) -> int: return clampi(floori(c.x / B.s.x), 0, B.nx - 1) + B.nx * (clampi(floori(c.z / B.s.z), 0, B.nz - 1) + B.nz * clampi(floori(c.y / B.s.y), 0, B.ny - 1))
static func _pw(B: Bd, i: int) -> Vector3: var l: = B.nx * B.nz;return B.x * (Vector3(i % B.nx + 0.5, i / l + 0.5, (i % l) / B.nx + 0.5) * B.s)
static func _nb(B: Bd, i: int) -> PackedInt32Array:
	var x: = i % B.nx; var l: = B.nx * B.nz; var z: = (i % l) / B.nx; var y: = i / l;return PackedInt32Array([i - 1 if x > 0 else -1, i + 1 if x < B.nx - 1 else -1, i - B.nx if z > 0 else -1, i + B.nx if z < B.nz - 1 else -1, i - l if y > 0 else -1, i + l if y < B.ny - 1 else -1])
static func _bfs(B: Bd) -> PackedInt32Array:
	var D: = PackedInt32Array();D.resize(B.n);D.fill(999); var cur: = PackedInt32Array();for i in B.n: if B.al[i] and B.gr[i]: D[i] = 0;cur.append(i)
	var d: = 0
	while cur.size() > 0 and d < 254:
		var nx_: = PackedInt32Array(); var h_: = 0
		while h_ < cur.size():
			var i: = cur[h_];h_ += 1; var N: = _nb(B, i); var u: = N[5]; if u >= 0 and B.al[u] and D[u] > d: D[u] = d;cur.append(u)
			for k in 5: u = N[k]; if u >= 0 and B.al[u] and D[u] > d + 1: D[u] = d + 1;nx_.append(u)
		cur = PackedInt32Array();d += 1;for i in nx_: if D[i] == d: cur.append(i)
	return D


func blast(p: Vector3, r0: float, dirv: Vector3) -> int:
	if maxf(absf(p.x - win.x), absf(p.z - win.y)) > 560: focus(p)
	hotp.append([p, G.time + 40.0]); if hotp.size() > 24: hotp = hotp.slice(-24)
	for c: Chk in _hotat(p.x - r0 * 2.6, p.z - r0 * 2.6, p.x + r0 * 2.6, p.z + r0 * 2.6):
		_phit(c, p, r0);holes.get_or_add(c.i, []).append([p, r0 * 1.25 + 0.8]); if c.fn: _cfence(c)
		if c.qd: c.bx = _free([c.bx]);c.qd = _free([c.qd]);_cbox(c)
	fxn = 0; var R: = r0 * 1.9 + 3.2; var n: = 0
	for b in _cands(p.x - R, p.z - R, p.x + R, p.z + R):
		var q_: = _bbox(b); if p.distance_to(p.clamp(q_.position, q_.end)) > R: continue
		var B: = _act(b); if B.ready: n += _hurt(B, p, r0, dirv)
		else: B.q.append([p, r0, dirv])
	return n
var fxn: = 0
func _on(B: Bd) -> void :
	B.on = true; var o: = B.id * BN; var s: = bi[o + 7]; var c: = bi[o + 8];ons.get_or_add(s, []).append(B.id);onc.get_or_add(c, []).append(B.id);B.mi = MeshInstance3D.new();B.mi.material_override = mat;B.mi.transform = B.x;B.mi.lod_bias = 100;add_child(B.mi);B.dirty = true;_swap(B, true)
func _swap(B: Bd, off: bool) -> void :
	var o: = B.id * BN; var S: Sec = secs[bi[o + 7]]
	for q_ in [[S.near, 9, false], [S.far, 11, true]]:
		var n: = bi[o + q_[1] + 1]; if q_[0] == null or q_[0].mesh == null or n == 0: continue
		var v: = PackedVector3Array(); if off: v.resize(n);v.fill(B.bb.get_center())
		else: var D: Array = _arrs(_sraw(S.i, true), 0) if q_[2] else _sdat(S.i);v = D[0].slice(bi[o + q_[1]], bi[o + q_[1]] + n)
		q_[0].mesh.surface_update_vertex_region(0, bi[o + q_[1]] * 12, v.to_byte_array())
	var c: Chk = chs.get(bi[o + 8]); if c and (c.bx or c.qd): c.bx = _free([c.bx]);c.qd = _free([c.qd]);_cbox(c)
func _hurt(B: Bd, p: Vector3, r0: float, dirv: Vector3) -> int:
	var l: = B.inv * p; var R: = r0 * 1.9 + 3.2; var a: = ((l - Vector3(R, R, R)) / B.s).floor().max(Vector3.ZERO); var e: = ((l + Vector3(R, R, R)) / B.s).floor().min(Vector3(B.nx - 1, B.ny - 1, B.nz - 1)); var kill: = PackedInt32Array(); var tint: = []; var hb: = B.s * 0.35
	for y in range(int(a.y), int(e.y) + 1): for z in range(int(a.z), int(e.z) + 1): for x in range(int(a.x), int(e.x) + 1):
		var j: = x + B.nx * (z + B.nz * y); if B.al[j] == 0: continue
		var q_: = ((Vector3(x, y, z) + Vector3(0.5, 0.5, 0.5)) * B.s - l).abs() - hb; var d: = q_.max(Vector3.ZERO).length() / (r0 * (0.72 + 0.56 * G.h(j, B.id))); if d > 2.3: continue
		B.hp[j] -= 1.25 * exp( - d * d * 0.95); if B.hp[j] <= 0.0: kill.append(j)
		else: tint.append([j, clampf(1.0 - d * 0.42, 0.05, 0.85)])
	if kill.is_empty() and tint.is_empty(): return 0
	if not B.on: _on(B)
	var C: PackedColorArray = B.A[3];B.A[3] = null
	for t in tint: for i in range(B.rg[t[0] * 2 + 1], B.rg[t[0] * 2 + 3]): var c: = C[i]; var g: float = 1.0 - clampf(1.0 - B.A[0][i].distance_to(l) / (r0 * 1.1) * 0.42, 0.0, 0.85) * 0.92;C[i] = Color(c.r * g, c.g * g, c.b * g, c.a)
	B.A[3] = C;B.dirty = true
	for j in kill:
		B.al[j] = 0;fxn += 1; if fxn > 160 and fxn % 4 != 0: continue
		var c: = _pw(B, j); var v: = (c - p).normalized() * (16.0 / (1.0 + c.distance_to(p) * 0.25)) * G.rng.randf_range(0.4, 1.0) + Vector3(0, 2.5, 0) + dirv * 2.0
		if fxn < 26: G.debris.spawn(c, v, 1, null, 0)
		if fxn < 40: G.debris.shard_burst(c, v, 8, Color(0.36, 0.345, 0.32, 0), 0.24, 6.0)
		G.rubble.drop(c, v, 2.4)
		if fxn % 9 == 1: G.fx.drip(c, G.rng.randf_range(4.0, 11.0))
	if kill.size() > 0:
		if r0 > 1.2 and tint.size() > 0: for i in mini(int(1 + r0 * 0.4), 4): G.fx.emitter(_pw(B, tint[G.rng.randi() % tint.size()][0]), G.rng.randf_range(40, 110), clampf(r0 * 0.28, 0.6, 2.0), true)
		B.solve = G.time + 0.18
	return kill.size()
func _bsolve(B: Bd) -> void :
	B.solve = -1.0; var D: = _bfs(B); var S: = {};for i in B.n: if B.al[i] and D[i] > B.d0[i] + 2 and B.d0[i] < 255: S[i] = true
	while S.size() > 0:
		var st: = PackedInt32Array([S.keys()[0]]);S.erase(st[0]); var g: = PackedInt32Array(); var h_: = 0
		while h_ < st.size():
			var j: = st[h_];h_ += 1;g.append(j);for u in _nb(B, j): if S.has(u): S.erase(u);st.append(u)
		_bdrop(B, g)
func _bdrop(B: Bd, g: PackedInt32Array) -> void :
	B.dirty = true;G.city.stat_collapsed += g.size()
	if g.size() < 3:
		for j in g: B.al[j] = 0; var p: = _pw(B, j);G.debris.spawn(p, Vector3(0, -1, 0), 1, null, 0);G.rubble.drop(p, Vector3.ZERO, 2.0)
		return
	var lay: = B.nx * B.nz; var lo: = {}; var c: = Vector3.ZERO; var mn: = INF; var mx: = - INF; var I: = PackedInt32Array(); var P: = PackedVector3Array(); var N: = PackedVector3Array(); var U: = PackedVector2Array(); var C: = PackedColorArray()
	for j in g:
		B.al[j] = 0; var p: = _pw(B, j);c += p;mn = minf(mn, p.y);mx = maxf(mx, p.y); var y: = p.y - B.s.y / 2; if y < lo.get(j % lay, INF): lo[j % lay] = y
		var a: = B.rg[j * 2 + 1]; var e: = B.rg[j * 2 + 3]; var o: = P.size() - a;P.append_array(B.A[0].slice(a, e));N.append_array(B.A[1].slice(a, e));U.append_array(B.A[2].slice(a, e));C.append_array(B.A[3].slice(a, e));for i in range(B.rg[j * 2], B.rg[j * 2 + 2]): I.append(B.A[4][i] + o)
	c /= g.size(); var nd: = Node3D.new();add_child(nd); if I.size() > 0: var x: = MeshInstance3D.new();x.mesh = _mk([P, N, U, C], I);x.material_override = mat;x.transform = B.x;nd.add_child(x)
	var land: = INF; var co: = {};for q_ in lo: var w: = _pw(B, q_);co[q_] = w;land = minf(land, lo[q_] - _th(w.x, w.z))
	falls.append({"B": B, "n": nd, "c": c, "lo": lo, "co": co, "v": 0.0, "y": 0.0, "land": maxf(land, 0), "m": g.size(), "hit": false, "H": mx - mn + B.s.y, "tl": Vector3(G.rng.randf_range(-1, 1), 0, G.rng.randf_range(-1, 1)) * (0.05 if g.size() > 60 else 0.18), "dt": 0.0})
	G.snd.at("creak", c, 0.0, G.rng.randf_range(0.7, 1.1));for i in mini(3 + g.size() / 20, 10): G.fx.dust(_pw(B, g[G.rng.randi() % g.size()]), 1, 5.0, 3.5)
func _fall(f: Dictionary, dt: float) -> bool:
	var B: Bd = f.B; var lay: = B.nx * B.nz; var vm: = 34.0 if not f.hit else 13.0;f.v = minf(f.v + 9.8 * dt, vm) if f.v < vm else lerpf(f.v, vm, dt * 3);f.y += f.v * dt
	var a: = clampf(f.y / 25.0, 0, 1); var b: = Basis.from_euler(f.tl * a);f.n.transform = Transform3D(b, f.c - b * f.c - Vector3(0, f.y, 0))
	if f.m >= 10:
		var hit: = false
		for g: int in f.lo:
			var y: float = f.lo[g] - f.y; var j1: = clampi(floori((f.lo[g] - B.x.origin.y) / B.s.y), 0, B.ny); var j0: = clampi(floori((y - B.x.origin.y) / B.s.y), 0, B.ny)
			for j in range(j0, j1): var q_: = g + j * lay; if B.al[q_]: B.al[q_] = 0;hit = true; var p: = _pw(B, q_);G.rubble.drop(p, Vector3.ZERO, 1.6); if G.rng.randf() < 0.12: G.debris.shard_burst(p, Vector3(0, 2, 0), 6, Color(0.36, 0.35, 0.33, 0), 0.3, 7.0)
		if hit: f.v *= 0.97;B.dirty = true;f.hurt = true
	f.jt = f.get("jt", 0.0) - dt
	if f.m >= 10 and f.jt <= 0 and f.v > 2.0:
		f.jt = 0.07; var K_: Array = f.lo.keys()
		for i in clampi(K_.size() / 10, 1, 4):
			var k_: int = K_[G.rng.randi() % K_.size()]; var w: Vector3 = f.co[k_]; var o: = Vector3(w.x - f.c.x, 0, w.z - f.c.z); var y_: float = f.lo[k_] - f.y; var g_: float = _th(w.x, w.z)
			if y_ > g_ + 1.0: o = o.normalized();G.fx.jet(Vector3(w.x, y_ + G.rng.randf_range(-1.5, 1.0), w.z) + o * 1.5, o, clampf(0.6 + f.v * 0.03, 0.6, 1.4))
			if G.rng.randf() < 0.35: G.fx.puff(G.fx.PUFF, Vector3(w.x, maxf(y_ + f.H * G.rng.randf(), g_ + 2.0), w.z), Vector3(0, - f.v * 0.35, 0), 2.5, 11.0, G.rng.randf_range(6, 12), G.fx.DUST * G.rng.randf_range(0.8, 1.05), 0.7, 0, 0.8, 0.1)
			if G.rng.randf() < 0.05: G.fx.sparks(Vector3(w.x, maxf(y_, g_ + 1.0), w.z), Vector3.ZERO, 22, 8.0, 0.9, 0.02, 2, 0.8)
	f.dt -= dt
	if f.y >= f.land and f.dt <= 0:
		f.dt = 0.09; var K: Array = f.lo.keys()
		for i in clampi(K.size() / 14, 1, 4):
			var w: Vector3 = f.co[K[G.rng.randi() % K.size()]]; var o: = Vector3(w.x - f.c.x, 0, w.z - f.c.z).normalized(); var g: = _th(w.x, w.z);G.fx.collapse_dust(Vector3(w.x, g + 1.5, w.z), o * G.rng.randf_range(6, 13), i);G.rubble.add(Vector3(w.x, 0, w.z) + o * G.rng.randf_range(0, 4), 5.0); if G.rng.randf() < 0.4: G.debris.spawn(Vector3(w.x, g + 3, w.z), o * 6 + Vector3(0, 3, 0), 1, null, 0)
	if f.y >= f.land and not f.hit:
		f.hit = true; var g: = Vector3(f.c.x, _th(f.c.x, f.c.z), f.c.z); var k: = clampf(f.m / 90.0, 0.15, 1.5);G.snd.at("collapse_near", g, clampf(k * 5 - 2, -4, 5), G.rng.randf_range(0.7, 0.95));G.city.shake_at(g, k); if f.m > 60: G.fx.add_haze(g, minf(k, 1.0))
		if f.m >= 12: G.fx.surge(g, sqrt(float(f.lo.size())) * 1.6 + 2.0, k)
	if f.y > f.land + f.H + 1.0:
		f.n.queue_free(); if f.get("hurt", false): B.solve = G.time
		return true
	return false
func _remesh(B: Bd) -> void :
	B.dirty = false; var I: PackedInt32Array = B.A[4]; var o: = PackedInt32Array(); var s: = 0
	for i in B.n:
		if B.ex[i] == 0 or B.al[i] == 1: continue
		if B.rg[i * 2] > s: o.append_array(I.slice(s, B.rg[i * 2]))
		s = B.rg[i * 2 + 2]
	if s < I.size(): o.append_array(I.slice(s))
	B.mi.mesh = _mk(B.A, o);_rim(B);_pwall(B);B.tv += 1; var v_: = B.tv; var A: Array = B.A.duplicate(); var al: PackedByteArray = B.al.duplicate()
	_task("w", B, func(): return [v_, _teeth(B, A, al)])
static func _clip(V: PackedVector3Array, U: PackedVector2Array, F: PackedFloat32Array, cut: PackedVector3Array) -> Array:
	var a: = PackedVector3Array(); var b: = PackedVector2Array(); var m: = V.size()
	for j in m:
		var k: = (j + 1) % m; if F[j] >= 0.0: a.append(V[j]);b.append(U[j])
		if (F[j] >= 0.0) != (F[k] >= 0.0): var t: = F[j] / (F[j] - F[k]); var c: = V[j].lerp(V[k], t);a.append(c);b.append(U[j].lerp(U[k], t));cut.append(c)
	return [a, b]
static func _teeth(B: Bd, A: Array, al: PackedByteArray) -> Array:
	const W: = 0.62
	var P: = PackedVector3Array(); var N: = PackedVector3Array(); var U: = PackedVector2Array(); var C: = PackedColorArray(); var lay: = B.nx * B.nz; var no: = PackedVector3Array()
	for i in B.n:
		if al[i] or not B.ex[i]: continue
		var nb: = _nb(B, i); var x: = i % B.nx; var y: = i / lay; var z: = (i % lay) / B.nx; var lo: = Vector3(x, y, z) * B.s; var hi: = lo + B.s
		for k in 6:
			var u: = nb[k]; if u < 0 or not al[u]: continue
			var ax: int = [0, 0, 2, 2, 1, 1][k]; var sg: = 1.0 if k % 2 == 0 else -1.0; var bd: float = lo[ax] if k % 2 == 0 else hi[ax]
			for t in range(B.rg[i * 2], B.rg[i * 2 + 2], 3):
				var a: int = A[4][t]; var n: Vector3 = A[1][a]; var mt: = int(A[3][a].a * 31.0 + 0.5); if absf(n.y) > 0.35 or absf(n[ax]) > 0.7 or mt < 12 or mt > 25: continue
				var b: int = A[4][t + 1]; var c: int = A[4][t + 2]; var V0: = PackedVector3Array([A[0][a], A[0][b], A[0][c]]); var U0: = PackedVector2Array([A[2][a], A[2][b], A[2][c]]); var ta: = 1 if ax != 1 else (0 if absf(n.z) > absf(n.x) else 2)
				var mn: = minf(V0[0][ta], minf(V0[1][ta], V0[2][ta])); var mx: = maxf(V0[0][ta], maxf(V0[1][ta], V0[2][ta])); if mx - mn < 0.3: continue
				var near: = minf(absf(V0[0][ax] - bd), minf(absf(V0[1][ax] - bd), absf(V0[2][ax] - bd))); if near > 1.2: continue
				var col: Color = A[3][a];col = Color(col.r * 0.86, col.g * 0.85, col.b * 0.83, col.a); var ky: = int(bd * 7.0) + k * 91 + int(absf(n.x) * 5.0) * 13
				for s in range(floori(mn / W), floori(mx / W) + 1):
					var d0: = 0.06 + 1.15 * pow(G.h(s, ky, B.id), 1.6); var d1: = 0.06 + 1.15 * pow(G.h(s + 1, ky, B.id), 1.6); var V: = V0; var Q: = U0; var F: = PackedFloat32Array()
					for v in V: F.append(v[ta] - s * W)
					var r: = _clip(V, Q, F, no);V = r[0];Q = r[1]; if V.size() < 3: continue
					F.clear();for v in V: F.append((s + 1) * W - v[ta])
					r = _clip(V, Q, F, no);V = r[0];Q = r[1]; if V.size() < 3: continue
					F.clear();for v in V: F.append(lerpf(d0, d1, (v[ta] - s * W) / W) - (v[ax] - bd) * sg)
					var cut: = PackedVector3Array();r = _clip(V, Q, F, cut);V = r[0];Q = r[1]; if V.size() < 3: continue
					for j in range(1, V.size() - 1): for q_ in [0, j, j + 1]: P.append(V[q_]);N.append(n);U.append(Q[q_]);C.append(col)
					if cut.size() == 2:
						var w: = - n * (0.3 if mt > 12 else 0.12); var en: = Vector3.ZERO;en[ax] = sg; var g: = 0.5 + 0.16 * G.h(s, ky, 5); var gc: = Color(g, g * 0.96, g * 0.9, 11 / 31.0)
						for v in [cut[0], cut[1], cut[1] + w, cut[0], cut[1] + w, cut[0] + w]: P.append(v);N.append(en);U.append(Vector2.ZERO);C.append(gc)
						if mt > 12 and G.h(s, ky, 8) < 0.45:
							var q0: = cut[0].lerp(cut[1], 0.5) + w * 0.5; var e: = en * (0.35 + 0.7 * G.h(s, ky, 6));e[ta] += 0.5 * (G.h(s, ky, 7) - 0.5);e += n * 0.4 * (G.h(s, ky, 9) - 0.4)
							for wd in [n * 0.014, en.cross(n) * 0.014]: for v in [q0 - wd, q0 + e - wd, q0 + e + wd, q0 - wd, q0 + e + wd, q0 + wd]: P.append(v);N.append(n);U.append(Vector2.ZERO);C.append(Color(0.4, 0.31, 0.26, 0))
	return [P, N, U, C]
func _rim(B: Bd) -> void :
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var any: = false; var qd: = func(a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3, col: Color): for v in [a, b, c, a, c, d]: s.set_normal(n);s.set_color(col);s.set_uv(Vector2.ZERO);s.add_vertex(v)
	for i in B.n:
		if B.al[i] or not B.inn[i]: continue
		var N: = _nb(B, i)
		for k in 4:
			var u: = N[k]; if u < 0 or not B.al[u] or not B.inn[u]: continue
			any = true; var lay: = B.nx * B.nz; var o: = Vector3(i % B.nx, i / lay, (i % lay) / B.nx) * B.s; var n: Vector3 = [Vector3.RIGHT, Vector3.LEFT, Vector3.BACK, Vector3.FORWARD][k]; var p: Vector3 = [o, o + Vector3(B.s.x, 0, 0), o, o + Vector3(0, 0, B.s.z)][k]; var t: = Vector3(0, 0, B.s.z) if k < 2 else Vector3(B.s.x, 0, 0); var jt: = n * (0.35 * G.h(i, k)); var up: = Vector3(0, 0.26, 0); var g: = 0.55 + 0.12 * G.h(i, k, 2); var col: = Color(g, g * 0.97, g * 0.92, 11 / 31.0)
			qd.call(p - up + jt, p + t - up - jt * 0.4, p + t - jt * 0.4, p + jt, n, col);qd.call(p, p + t, p + t - jt * 0.4, p + jt, Vector3.UP, col)
			for r in 3: var q_: = p + t * (0.2 + 0.3 * r + 0.1 * G.h(i, r, k)) - up * 0.5; var e: = q_ + n * (0.3 + 0.8 * G.h(i, k, r)) + Vector3(0, 0.3 * G.h(r, i) - 0.25, 0); var w: = Vector3(0, 0.02, 0); var w2: = t.normalized() * 0.02;qd.call(q_ - w, e - w, e + w, q_ + w, n, Color(0.42, 0.33, 0.28, 0));qd.call(q_ - w2, e - w2, e + w2, q_ + w2, n, Color(0.42, 0.33, 0.28, 0))
	if not any: B.rim = _free([B.rim]);return
	if B.rim == null: B.rim = MeshInstance3D.new();B.rim.material_override = mat;B.rim.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;B.mi.add_child(B.rim)
	B.rim.mesh = s.commit()

func step(dt: float) -> void :
	_take(3);_pump();while tasks.size() > 0 and WorkerThreadPool.is_task_completed(tasks[0]): WorkerThreadPool.wait_for_task_completion(tasks.pop_front())
	for f in falls.duplicate(): if _fall(f, dt): falls.erase(f)
	var n: = 0; var sv: = 0
	for b in act:
		var B: Bd = act[b]; if not B.on: continue
		if B.solve >= 0 and G.time >= B.solve and sv < 1: sv += 1;_bsolve(B)
		if B.dirty and n < 3: n += 1;_remesh(B)
	strt -= dt; if strt <= 0: strt = 0.2 if not idle_ else 0.35;_stream()
func restore() -> void :
	for f in falls: f.n.queue_free()
	falls.clear();hotp.clear();ons.clear();onc.clear(); var A: = act;act = {}
	for b in A: if A[b].on: _swap(A[b], false);A[b].mi.queue_free()
	for c: Chk in chs.values():
		if c.hot != null: for it in c.hot.tr.it: it.x = it.x0;it.q = Color(0, 0, 0, 0);it.erase("fell")
		if kept.has(c.i): var K: Dictionary = kept[c.i];kept.erase(c.i); if c.hot == null and not c.busy: for it in K.cars: it.x = it.x0;it.d = 0.0;_free([c.tr]);c.tr = _trmm(c.P[6].to_float32_array(), m_tr, null);_ccars(c)
	kept.clear();pkept.clear();holes.clear();strt = 0.0
	for c: Chk in chs.values(): if not c.P.is_empty(): _pset(c); if c.fn: _cfence(c)
	for c: Chk in chs.values(): if c.qd: c.bx = _free([c.bx]);c.qd = _free([c.qd]);_cbox(c)
