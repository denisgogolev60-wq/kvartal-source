class_name MapImport extends RefCounted

const BF = preload("res://scripts/blend.gd")
const CS: = 3.2;const CW: = 482;const HALF: = 768.0;const TC: = 30;const TN: = 16;const TS: = 96.0
const GN: = 385;const GS: = 4.0
const SMALL: = 0.6
const MAXF: = 2600000
var pct: = 0.0; var stage: = ""; var cancel: = false; var err: = ""; var info: = {}; var done: = false; var ok: = false
var B: BlendFile; var mats: = {}; var imgs: = []; var imgk: = {}; var inst: = []; var crowns: = []; var mtx: = Mutex.new(); var nxt: = 0
var ox: = 0.0; var oz: = 0.0; var chunks: = []; var gh: = PackedFloat32Array(); var base: = 0.0; var y0: = 0.0; var bins: = []; var outf: FileAccess; var tiles: = []; var ck: = PackedInt64Array(); var ct: = PackedInt32Array(); var ctop: = PackedFloat32Array(); var lost: = 0; var nfaces: = 0; var iuv: = []; var skipped: = 0; var gcol: = Vector3.ZERO; var gcn: = 0.0

class Bin:
	var p: = PackedVector3Array(); var u: = PackedVector2Array(); var c: = PackedColorArray(); var k: = PackedInt64Array(); var s: = PackedInt32Array()
class Chunk:
	var p: = PackedVector3Array(); var u: = PackedVector2Array(); var c: = PackedColorArray(); var s: = PackedInt32Array()

func say(s: String, p: float) -> void : stage = s;pct = p
func run(src: String, dst: String, name: String) -> void :
	ok = _run(src, dst, name)
	if outf: outf.close();outf = null
	if not ok:
		if err == "": err = "Загрузка отменена" if cancel else "Не удалось прочитать карту"
		if FileAccess.file_exists(dst): DirAccess.remove_absolute(dst)
	chunks.clear();bins.clear();inst.clear();B = null;imgs.clear();done = true
func _thr() -> int: return clampi(OS.get_processor_count() - 2, 1, 4)
func _par(n: int, f: Callable, a: float, b: float) -> void :
	nxt = 0
	var g: = WorkerThreadPool.add_group_task( func(t: int):
		var st = f.call(-1, t, null)
		while not cancel:
			mtx.lock(); var i: = nxt;nxt += 1;mtx.unlock()
			if i >= n: break
			f.call(i, t, st), _thr(), _thr(), true)
	while not WorkerThreadPool.is_group_task_completed(g): pct = lerpf(a, b, clampf(float(nxt) / maxi(n, 1), 0, 1));OS.delay_msec(30)
	WorkerThreadPool.wait_for_group_task_completion(g)

func _run(src: String, dst: String, name: String) -> bool:
	say("Открываю файл", 0.0);B = BF.new()
	if not B.open(src): err = B.err;return false
	say("Читаю сцену", 0.02)
	if not _scene(): return false
	if cancel: return false
	say("Выбираю участок", 0.04); if not _region(): return false
	if cancel: return false
	say("Читаю модели", 0.08);_par(inst.size(), _mesh_job, 0.08, 0.42)
	if cancel: return false
	if nfaces > MAXF: err = "Карта слишком подробная: %.1f млн граней на участке 1,5×1,5 км. Упростите её в Blender" % (nfaces / 1000000.0);return false
	if nfaces == 0: err = "В файле не нашлось видимых моделей";return false
	say("Ищу землю", 0.42);_ground()
	if cancel: return false
	outf = FileAccess.open(dst, FileAccess.WRITE)
	if outf == null: err = "Не хватает места в памяти телефона";return false
	outf.store_32(1346456913);outf.store_32(1);outf.store_64(0)
	say("Режу здания на части", 0.46);for t in _thr(): bins.append({})
	_par(chunks.size(), _split_job, 0.46, 0.76);chunks.clear()
	if cancel: return false
	say("Собираю кварталы", 0.76);tiles.resize(TN * TN);_par(TN * TN, _tile_job, 0.76, 0.9);bins.clear()
	if cancel: return false
	say("Готовлю текстуры", 0.9); var tx: = _textures()
	say("Считаю опоры", 0.95); var d0: = _support()
	if cancel: return false
	var g: = gcol / maxf(gcn, 1)
	var hd: = {"ver": 1, "name": name, "tiles": tiles, "gh": gh, "y0": y0, "ck": ck, "ct": ct, "ctop": ctop, "d0": d0, "tex": tx, "crowns": _crowns(), "gcol": g if gcn > 0 else Vector3(0.12, 0.13, 0.1), "info": info}
	var blob: = var_to_bytes(hd); var z: = blob.compress(FileAccess.COMPRESSION_ZSTD); var at: = outf.get_position()
	outf.store_64(blob.size());outf.store_64(z.size());outf.store_buffer(z);outf.seek(8);outf.store_64(at);outf.flush()
	if outf.get_error() != OK: err = "Не хватает места в памяти телефона";return false
	info.lost_tex = lost;pct = 1.0;return true


func _basis(o: BlendFile.Rec) -> Basis:
	var m: = o.i("rotmode"); var r: = Basis.IDENTITY; var e: = o.v("rot", 3, [0, 0, 0]); var de: = o.v("drot", 3, [0, 0, 0])
	if m == 0 and o.has("quat"): r = _q(o.v("dquat", 4, [1, 0, 0, 0])) * _q(o.v("quat", 4))
	elif m == -1 and o.has("rotAxis"):
		var ax: = o.v("rotAxis", 3); var A: = Vector3(ax[0], ax[1], ax[2])
		if A.length() > 1e-06: r = Basis(A.normalized(), o.buf.decode_float(o.o + o.st.f.rotAngle[0]))
	else:
		var X: = Basis(Vector3.RIGHT, e[0] + de[0]); var Y: = Basis(Vector3.UP, e[1] + de[1]); var Z: = Basis(Vector3.BACK, e[2] + de[2])
		match m:
			2: r = Y * Z * X
			3: r = Z * X * Y
			4: r = X * Z * Y
			5: r = Y * X * Z
			6: r = X * Y * Z
			_: r = Z * Y * X
	return r
func _q(a: Array) -> Basis:
	var q: = Quaternion(a[1], a[2], a[3], a[0]);return Basis(q.normalized()) if q.length() > 1e-06 else Basis.IDENTITY
func _local(o: BlendFile.Rec) -> Transform3D:
	var l: = o.v("loc", 3); var dl: = o.v("dloc", 3, [0, 0, 0]); var s: = o.v("size", 3); var ds: = o.v("dscale", 3, [1, 1, 1])
	if not o.has("dscale"): ds = [1, 1, 1]
	if ds[0] == 0 and ds[1] == 0 and ds[2] == 0: ds = [1, 1, 1]
	var b: = _basis(o) * Basis.from_scale(Vector3(s[0] * ds[0], s[1] * ds[1], s[2] * ds[2]))
	return Transform3D(b, Vector3(l[0] + dl[0], l[1] + dl[1], l[2] + dl[2]))
func _m4(a: Array) -> Transform3D: return Transform3D(Basis(Vector3(a[0], a[1], a[2]), Vector3(a[4], a[5], a[6]), Vector3(a[8], a[9], a[10])), Vector3(a[12], a[13], a[14]))
var wc: = {}; var orec: = {}
func _obj(p: int) -> BlendFile.Rec:
	if not orec.has(p): orec[p] = B.rec(p, "Object")
	return orec[p]
func _world(p: int, dep: = 0) -> Transform3D:
	if wc.has(p): return wc[p]
	var o: = _obj(p); var t: = _local(o); var par: = o.i("parent")
	if par != 0 and dep < 60 and _obj(par) != null: t = _world(par, dep + 1) * _m4(o.v("parentinv", 16)) * t
	wc[p] = t;return t
func _hidden(o: BlendFile.Rec) -> bool: return (o.i("restrictflag") & 4) != 0
func _coll_objs(c: int, out: Dictionary, dep: = 0) -> void :
	var r: = B.rec(c, "Collection")
	if r == null: r = B.rec(c, "Group")
	if r == null or dep > 40: return
	if r.has("flag") and r.st.name == "Collection" and B.version >= 280 and dep > 0 and (r.i("flag") & 8) != 0: return
	for q in B.list(r, "gobject"): if q[1].i("ob") != 0: out[q[1].i("ob")] = true
	for q in B.list(r, "children"): _coll_objs(q[1].i("collection"), out, dep + 1)
func _add(p: int, pre: Transform3D, dep: int) -> void :
	var o: = _obj(p)
	if o == null or _hidden(o) or cancel: return
	var w: = pre * _world(p); var ty: = o.i("type")
	if ty == 1 and B.has_ptr(o.i("data")):
		inst.append([o.i("data"), w, _slots(o)])
		if o.has("modifiers"):
			for q in B.list(o, "modifiers", "ModifierData"): if q[1].has("type"): _modif(q, inst[-1])
	elif ty in [2, 3, 4, 5, 26]: info.curves = info.get("curves", 0) + 1
	var g: = o.i("dup_group") if o.has("dup_group") else o.i("instance_collection")
	if g != 0 and (o.i("transflag") & 256) != 0 and dep < 5:
		var s: = {};_coll_objs(g, s); var c: = B.rec(g); var of: = c.v("dupli_ofs", 3, [0, 0, 0]) if c else [0, 0, 0]
		for q in s: _add(q, w * Transform3D(Basis.IDENTITY, - Vector3(of[0], of[1], of[2])), dep + 1)
func _modif(q: Array, it: Array) -> void :
	var nd: = B.rec(q[0], "NodesModifierData", q[1].own) if B.sname.has("NodesModifierData") else null
	if q[1].i("type") == 57 and nd and nd.has("node_group"):
		var t: = B.rec(nd.i("node_group"), "bNodeTree"); if t == null: return
		var pts: = false; var m: = 0
		for n in B.list(t, "nodes", "bNode"):
			var id: String = n[1].s("idname")
			if id == "GeometryNodeInstanceOnPoints": pts = true
			if id == "GeometryNodeSetMaterial": for s in B.list(n[1], "inputs", "bNodeSocket"): if s[1].s("name") == "Material" and s[1].i("default_value") != 0: m = _p0(s[1].i("default_value"), s[1].own)
		if pts: it.append(m)
	else: info.mods = info.get("mods", 0) + 1
func _p0(p: int, own: int) -> int: var b: = B.data(p, own);return B.gp(b, 0) if b.size() >= B.psz else 0
func _slots(o: BlendFile.Rec) -> PackedInt64Array:
	var me: = B.rec(o.i("data"), "Mesh"); var r: = PackedInt64Array()
	if me == null: return r
	var n: = maxi(me.i("totcol"), o.i("totcol")); var a: = B.ptrs(me.i("mat"), n, me.own); var b: = B.ptrs(o.i("mat"), n, o.own); var bits: = B.data(o.i("matbits"), o.own)
	for i in n: r.append(b[i] if i < bits.size() and bits[i] != 0 and i < b.size() and b[i] != 0 else (a[i] if i < a.size() else 0))
	for m in r: if m != 0: _mat(m)
	return r
func _scene() -> bool:
	var gl: = B.of("GLOB"); var sc: BlendFile.Rec = null; var sp: = 0
	if gl.size() > 0: var g: = B.rec(gl[0], "FileGlobal"); if g: sp = g.i("curscene")
	if not B.has_ptr(sp): var a: = B.of("SC");sp = a[0] if a.size() > 0 else 0
	sc = B.rec(sp, "Scene"); var k: = 1.0; var set_: = {}
	if sc:
		var u: = sc.sub("unit"); if u and u.has("scale_length"): var q: float = u.v("scale_length", 1)[0]; if q > 0.0 and u.i("system") != 0: k = q
		if sc.has("master_collection") and sc.i("master_collection") != 0: _coll_objs(sc.i("master_collection"), set_)
		if set_.is_empty(): for q in B.list(sc, "base", "Base"): set_[q[1].i("object")] = true
	if set_.is_empty(): for p in B.of("OB"): set_[p] = true
	var C: = Transform3D(Basis(Vector3(k, 0, 0), Vector3(0, 0, - k), Vector3(0, k, 0)), Vector3.ZERO)
	for p in set_: _add(p, C, 0)
	info.objects = inst.size();info.version = B.version;orec.clear();wc.clear()
	if inst.is_empty(): err = "В файле нет моделей (мешей). Кривые и текст преобразуйте в меши";return false
	return true


func _lin(c: float) -> float: return c / 12.92 if c <= 0.04045 else pow((c + 0.055) / 1.055, 2.4)
func _mat(p: int) -> void :
	if mats.has(p): return
	var r: = {"c": Vector3(0.5, 0.5, 0.5), "img": -1, "vc": "", "hasv": false};mats[p] = r; var m: = B.rec(p, "Material"); if m == null: return
	r.c = Vector3(m.v("r", 1, [0.8])[0], m.v("g", 1, [0.8])[0], m.v("b", 1, [0.8])[0])
	var nt: = m.i("nodetree"); if nt == 0 or (m.has("use_nodes") and m.i("use_nodes") == 0 and B.version < 500): return
	var N: = _tree(nt, m.own); if N.is_empty(): return
	for n in N.n.values():
		if n.id in ["ShaderNodeBsdfPrincipled", "ShaderNodeBsdfDiffuse", "ShaderNodeEmission", "ShaderNodeBsdfGlossy", "ShaderNodeBsdfGlass"]:
			for s in n.i: if s[1] in ["Base Color", "Color"]: var e: = _eval(N, s, 0);r.c = e.c;r.img = e.img;r.vc = e.vc;r.hasv = e.v;return
	for n in N.n.values(): if n.id == "ShaderNodeTexImage": r.img = _img(n.d);r.c = Vector3.ONE; if r.img >= 0: return
func _tree(p: int, own: int) -> Dictionary:
	var t: = B.rec(p, "bNodeTree", own); if t == null: return {}
	var N: = {}; var L: = {}
	for q in B.list(t, "nodes", "bNode"):
		var n: BlendFile.Rec = q[1]; var ins: = [];for s in B.list(n, "inputs", "bNodeSocket"): ins.append([s[0], s[1].s("name"), s[1].i("default_value"), s[1].i("type")])
		N[q[0]] = {"id": n.s("idname") if n.has("idname") else "", "i": ins, "d": n.i("id"), "st": n.i("storage"), "c1": n.i("custom1")}
	for q in B.list(t, "links", "bNodeLink"): L[q[1].i("tosock")] = q[1].i("fromnode")
	return {"n": N, "l": L, "own": t.own}
func _sock(s: Array, own: int) -> Vector3:
	var b: = B.data(s[2], own); if b.size() >= 16 and s[3] == 2: return Vector3(b.decode_float(0), b.decode_float(4), b.decode_float(8))
	if s[3] == 0:
		var r: = B.rec(s[2], "bNodeSocketValueFloat", own); if r and r.has("value"): var x: float = r.v("value", 1)[0];return Vector3(x, x, x)
	return Vector3(0.6, 0.6, 0.6)
func _eval(N: Dictionary, s: Array, dep: int) -> Dictionary:
	var o: = {"c": _sock(s, N.own), "img": -1, "vc": "", "v": false}; var fp: int = N.l.get(s[0], 0)
	if fp == 0 or dep > 12 or not N.n.has(fp): return o
	var n: Dictionary = N.n[fp];o.c = Vector3(0.45, 0.45, 0.43)
	match n.id:
		"ShaderNodeTexImage": o.img = _img(n.d);o.c = Vector3.ONE if o.img >= 0 else Vector3(0.4, 0.39, 0.36);return o
		"ShaderNodeVertexColor": var r: = B.rec(n.st, "NodeShaderVertexColor", N.own);o.vc = r.s("layer_name") if r else "";o.v = true;o.c = Vector3.ONE;return o
		"ShaderNodeAttribute": var r: = B.rec(n.st, "NodeShaderAttribute", N.own);o.vc = r.s("name") if r else "";o.v = true;o.c = Vector3.ONE;return o
		"ShaderNodeRGB":
			var q: = B.rec(fp, "bNode", N.own);for t in B.list(q, "outputs", "bNodeSocket"): o.c = _sock([0, "", t[1].i("default_value"), 2], N.own)
			return o
		"ShaderNodeValToRGB":
			var cb: = B.rec(n.st, "ColorBand", N.own)
			if cb:
				var tot: = clampi(cb.i("tot"), 1, 32); var a: = cb.st.f.data[0] as int; var z: int = B.sname.CBData.size; var sum: = Vector3.ZERO
				for i in tot: sum += Vector3(cb.buf.decode_float(a + i * z), cb.buf.decode_float(a + i * z + 4), cb.buf.decode_float(a + i * z + 8))
				o.c = sum / tot
			return o
	var cs: = []; var fac: = 0.5
	for t in n.i:
		if t[3] == 2: cs.append(t)
		elif t[1] in ["Fac", "Factor"] and t[3] == 0 and not N.l.has(t[0]): fac = _sock(t, N.own).x
	if cs.is_empty(): return o
	if n.id in ["ShaderNodeMixRGB", "ShaderNodeMix"] and cs.size() >= 2:
		var bt: int = n.c1
		if n.id == "ShaderNodeMix": var ms: = B.rec(n.st, "NodeShaderMix", N.own);bt = ms.i("blend_type") if ms else 0
		var a: = _eval(N, cs[0], dep + 1); var b: = _eval(N, cs[1], dep + 1)
		if bt in [1, 8, 9] or bt == 9:
			o.c = a.c * b.c if bt == 1 else a.c;o.img = a.img if a.img >= 0 else b.img;o.v = a.v or b.v;o.vc = a.vc if a.v else b.vc
			return o
		var w: Dictionary = a if (a.img >= 0 or a.v) and not (b.img >= 0 and fac > 0.6) else b
		if a.img < 0 and b.img < 0 and not a.v and not b.v: o.c = a.c.lerp(b.c, fac);return o
		return w
	return _eval(N, cs[0], dep + 1)
func _img(p: int) -> int:
	if p == 0: return -1
	if imgk.has(p): return imgk[p]
	imgk[p] = -1; var r: = B.rec(p, "Image"); if r == null: return -1
	var pf: = r.i("packedfile"); var l: = B.list(r, "packedfiles", "ImagePackedFile"); if l.size() > 0: pf = l[0][1].i("packedfile")
	var k: = B.rec(pf, "PackedFile", r.own)
	if k == null or imgs.size() >= 200: lost += 1;return -1
	var d: = B.data(k.i("data"), r.own).slice(0, k.i("size")); var im: = Image.new(); var e: = ERR_INVALID_DATA
	if d.size() > 16:
		if d[0] == 137 and d[1] == 80: e = im.load_png_from_buffer(d)
		elif d[0] == 255 and d[1] == 216: e = im.load_jpg_from_buffer(d)
		elif d[0] == 82 and d[1] == 73 and d[8] == 87: e = im.load_webp_from_buffer(d)
		elif d[0] == 66 and d[1] == 77: e = im.load_bmp_from_buffer(d)
		elif d[2] in [2, 10]: e = im.load_tga_from_buffer(d)
	if e != OK or im.is_empty(): lost += 1;return -1
	if im.is_compressed(): im.decompress()
	im.convert(Image.FORMAT_RGBA8 if im.detect_alpha() != Image.ALPHA_NONE else Image.FORMAT_RGB8)
	imgk[p] = imgs.size();imgs.append(im);iuv.append([INF, INF, - INF, - INF]);return imgk[p]


func _attrs(b: BlendFile, M: BlendFile.Rec) -> Array:
	var o: = []
	for q in [["vdata", 0], ["pdata", 2], ["ldata", 3]]:
		var cd: = M.sub(q[0]); if cd == null: continue
		for l in b.recs(cd.i("layers"), "CustomDataLayer", cd.i("totlayer"), M.own): o.append([l.s("name"), {48: "f3", 49: "f2", 10: "f1", 11: "i1", 17: "bc", 47: "fc", 16: "luv", 0: "mvert", 25: "mpoly", 26: "mloop"}.get(l.i("type"), ""), q[1], l.i("data"), false])
	var s: = M.sub("attribute_storage")
	if s:
		for a in b.recs(s.i("dna_attributes"), "Attribute", s.i("dna_attributes_num"), M.own):
			var one: bool = a.i("storage_type") == 1; var ar: = b.rec(a.i("data"), "AttributeSingle" if one else "AttributeArray", M.own); if ar == null: continue
			o.append([BlendFile.cstr(b.data(a.i("name"), M.own), 0, 200), {3: "i1", 5: "f1", 6: "f2", 7: "f3", 9: "bc", 10: "fc"}.get(a.i("data_type"), ""), a.i("domain"), ar.i("data"), one or (ar.has("is_single") and ar.i("is_single") != 0)])
	return o
func _positions(b: BlendFile, M: BlendFile.Rec, A: Array) -> PackedVector3Array:
	var n: = M.i("totvert")
	for a in A: if a[2] == 0 and a[0] == "position" and a[1] == "f3": return b.data(a[3], M.own).slice(0, n * 12).to_vector3_array()
	var p: = M.i("mvert");for a in A: if a[1] == "mvert": p = a[3]
	var o: = PackedVector3Array(); var d: = b.data(p, M.own); if d.is_empty() or not b.sname.has("MVert"): return o
	var z: int = b.sname.MVert.size;n = mini(n, d.size() / z);o.resize(n)
	for i in n: o[i] = Vector3(d.decode_float(i * z), d.decode_float(i * z + 4), d.decode_float(i * z + 8))
	return o
func _region() -> bool:
	var smp: = {}; var H: = {}; var lo: = Vector3(INF, INF, INF); var hi: = - lo; var boxes: = []; var res: = {}
	for it in inst: smp[it[0]] = null
	var keys: = smp.keys()
	_par(keys.size(), func(i: int, _t: int, st):
		if i < 0: return B.dup()
		var M: BlendFile.Rec = st.rec(keys[i], "Mesh"); if M == null: return
		var P: = _positions(st, M, _attrs(st, M)); if P.is_empty(): return
		var k: = maxi(1, P.size() / 3000); var o: = PackedVector3Array()
		for j in range(0, P.size(), k): if P[j].is_finite(): o.append(P[j])
		mtx.lock();res[keys[i]] = [o, k];mtx.unlock(), 0.04, 0.08)
	if cancel: return false
	for it in inst:
		var r = res.get(it[0])
		if r == null: boxes.append(null);continue
		var Q: PackedVector3Array = (it[1] as Transform3D) * (r[0] as PackedVector3Array); var a: = Vector3(INF, INF, INF); var b: = - a; var w: int = r[1]
		for v in Q: a = a.min(v);b = b.max(v); var k: = Vector2i(floori(v.x / 128), floori(v.z / 128));H[k] = H.get(k, 0) + w
		if a.x > b.x: boxes.append(null);continue
		lo = lo.min(a);hi = hi.max(b);boxes.append([a, b, w > 1])
	if lo.x > hi.x: err = "В файле нет видимых моделей";return false
	var ex: = hi - lo;info.size = Vector2(ex.x, ex.z);info.crop = maxf(ex.x, ex.z) > 1540.0
	ox = (lo.x + hi.x) / 2;oz = (lo.z + hi.z) / 2
	if info.crop:
		var best: = -1.0; var bk: = Vector2i.ZERO; var S: = {}
		for k in H: for i in 12: var q: = Vector2i(k.x - i, k.y);S[q] = S.get(q, 0) + H[k]
		var S2: = {}
		for k in S: for i in 12: var q: = Vector2i(k.x, k.y - i);S2[q] = S2.get(q, 0) + S[k]
		for k in S2:
			var c: = Vector2(k.x * 128 + HALF - ox, k.y * 128 + HALF - oz).length(); var sc: float = S2[k] * (1.0 - 0.15 * minf(c / 8000.0, 1.0)) - c * 0.0001
			if sc > best: best = sc;bk = k
		var mx: = bk.x * 128 + HALF; var mz: = bk.y * 128 + HALF
		ox = clampf(mx, lo.x + minf(HALF, ex.x / 2), hi.x - minf(HALF, ex.x / 2));oz = clampf(mz, lo.z + minf(HALF, ex.z / 2), hi.z - minf(HALF, ex.z / 2))
	var keep: = []
	for i in inst.size():
		var b = boxes[i]; if b == null: continue
		var m: Vector3 = (b[1] - b[0]) * (0.25 if b[2] else 0.0) + Vector3(1, 1, 1)
		if b[0].x - m.x > ox + HALF or b[1].x + m.x < ox - HALF or b[0].z - m.z > oz + HALF or b[1].z + m.z < oz - HALF: continue
		inst[i][1] = Transform3D(Basis.IDENTITY, Vector3( - ox, 0, - oz)) * (inst[i][1] as Transform3D);keep.append(inst[i])
	inst = keep;return true


func _mesh_job(ii: int, _t: int, st) -> Variant:
	if ii < 0: return B.dup()
	var b: BlendFile = st; var it: Array = inst[ii]; var M: = b.rec(it[0], "Mesh"); if M == null: return null
	var A: = _attrs(b, M); var W: Transform3D = it[1]; var P: PackedVector3Array = W * _positions(b, M, A); var nv: = P.size(); if nv == 0: return null
	var np: = M.i("totpoly"); var flip: = W.basis.determinant() < 0
	if np == 0 and M.i("totface") == 0:
		if it.size() > 3: _points(b, M, A, P, it[3], W.basis.get_scale().x)
		return null
	var oc: = PackedByteArray();oc.resize(nv)
	for i in nv:
		var v: = P[i]; var q: = 0
		if v.x < - HALF: q = 1
		elif v.x > HALF: q = 2
		if v.z < - HALF: q |= 4
		elif v.z > HALF: q |= 8
		oc[i] = q
	var off: = PackedInt32Array(); var cv: = PackedInt32Array(); var mi: = PackedInt32Array(); var uv: = PackedVector2Array(); var vcol: = {}; var one: = false
	if np > 0:
		var nl: = M.i("totloop"); var x: = b.data(M.i("poly_offset_indices") if M.has("poly_offset_indices") else 0, M.own)
		if x.size() >= (np + 1) * 4: off = x.slice(0, (np + 1) * 4).to_int32_array()
		else:
			var pp: = M.i("mpoly");for a in A: if a[1] == "mpoly": pp = a[3]
			var d: = b.data(pp, M.own); if d.is_empty() or not b.sname.has("MPoly"): return null
			var z: int = b.sname.MPoly.size;np = mini(np, d.size() / z);off.resize(np + 1);mi.resize(np)
			var mo: int = b.sname.MPoly.f.mat_nr[0] if b.sname.MPoly.f.has("mat_nr") else (b.sname.MPoly.f.mat_nr_legacy[0] if b.sname.MPoly.f.has("mat_nr_legacy") else 8)
			for i in np: off[i] = d.decode_s32(i * z);mi[i] = d.decode_s16(i * z + mo)
			off[np] = nl
		for a in A: if a[0] == ".corner_vert" and a[1] == "i1": cv = b.data(a[3], M.own).slice(0, nl * 4).to_int32_array()
		if cv.is_empty():
			var pl: = M.i("mloop");for a in A: if a[1] == "mloop": pl = a[3]
			var d: = b.data(pl, M.own).to_int32_array();cv.resize(mini(nl, d.size() / 2));for i in cv.size(): cv[i] = d[i * 2]
		for a in A:
			if a[0] == "material_index" and a[1] == "i1" and a[2] == 2:
				mi = b.data(a[3], M.own).to_int32_array();one = a[4]
				if one and mi.size() > 0: var q: = mi[0];mi.resize(np);mi.fill(q)
			if uv.is_empty() and a[2] == 3 and not (a[0] as String).begins_with("."):
				if a[1] == "f2" and not a[4]: uv = b.data(a[3], M.own).to_vector2_array()
				elif a[1] == "luv":
					var d: = b.data(a[3], M.own); var z: int = b.sname.MLoopUV.size;uv.resize(d.size() / z);for i in uv.size(): uv[i] = Vector2(d.decode_float(i * z), d.decode_float(i * z + 4))
	else:
		var d: = b.data(M.i("mface"), M.own); if d.is_empty() or not b.sname.has("MFace"): return null
		var F: Dictionary = b.sname.MFace; var z: int = F.size;np = mini(M.i("totface"), d.size() / z); var sh: bool = F.f.v1[1] == "short"; var w: = 2 if sh else 4; var a0: int = F.f.v1[0]; var mo: int = F.f.mat_nr[0]; var t: = b.data(M.i("mtface"), M.own); var tz: int = b.sname.MTFace.size if b.sname.has("MTFace") else 0
		for i in np:
			off.append(cv.size());mi.append(d.decode_u8(i * z + mo) if F.f.mat_nr[1] == "char" else d.decode_s16(i * z + mo))
			for q in 4:
				var a: = i * z + a0 + q * w; var id: = d.decode_u16(a) if sh else d.decode_s32(a); if q == 3 and id == 0: break
				cv.append(id); if tz > 0 and t.size() >= (i + 1) * tz: uv.append(Vector2(t.decode_float(i * tz + q * 8), t.decode_float(i * tz + q * 8 + 4)))
		off.append(cv.size())
	var nl2: = cv.size(); var C: = Chunk.new(); var sl: PackedInt64Array = it[2]; var ms: = []; var cnt: = 0
	for m in sl:
		var r: Dictionary = mats.get(m, {"c": Vector3(0.5, 0.5, 0.5), "img": -1, "vc": "", "hasv": false}); var vc = null
		if r.hasv:
			if not vcol.has(r.vc): vcol[r.vc] = _colors(b, M, A, r.vc)
			vc = vcol[r.vc]
		ms.append([r.c, r.img, vc, r.hasv])
	if ms.is_empty(): ms.append([Vector3(0.5, 0.5, 0.5), -1, null, false])
	var ub: = [];for r in imgs: ub.append([INF, INF, - INF, - INF])
	var huv: = uv.size() >= nl2; var hm: = mi.size() >= np; var pv: = PackedVector3Array(); var pu: = PackedVector2Array(); var pc: = PackedColorArray()
	for f in np:
		var a: = off[f]; var e: = off[f + 1]; if mi.size() >= np and off[np] != nl2: e = mini(e, nl2)
		var n: = e - a; if n < 3 or a < 0 or e > nl2: continue
		var ad: = 15; var or_: = 0; var bad: = false
		for l in range(a, e):
			var vi: = cv[l]; if vi < 0 or vi >= nv: bad = true;break
			var q: = oc[vi];ad &= q;or_ |= q
		if ad != 0 or bad: continue
		var m: Array = ms[clampi(mi[f] if hm else 0, 0, ms.size() - 1)]; var col: Vector3 = m[0]; var la: int = m[1]; var al: = (la + 1) / 255.0; var vc = m[2]
		pv.clear();pu.clear();pc.clear()
		for l0 in n:
			var l: = a + l0 if flip else e - 1 - l0; var vi: = cv[l];pv.append(P[vi]);pu.append(uv[l] if huv else Vector2.ZERO)
			var c: = col
			if vc != null: var k: Color = vc[0][l if vc[1] == 3 else (vi if vc[1] == 0 else f)];c = Vector3(col.x * k.r, col.y * k.g, col.z * k.b)
			pc.append(Color(sqrt(maxf(c.x, 0)), sqrt(maxf(c.y, 0)), sqrt(maxf(c.z, 0)), al))
		if la >= 0:
			var x: Array = ub[la]
			for q in pu: x[0] = minf(x[0], q.x);x[1] = minf(x[1], q.y);x[2] = maxf(x[2], q.x);x[3] = maxf(x[3], q.y)
		if n > 4:
			var nn: = _nrm(pv); if nn == Vector3.ZERO: continue
			var ax: = nn.cross(Vector3.UP if absf(nn.y) < 0.9 else Vector3.RIGHT).normalized(); var ay: = nn.cross(ax); var pl: = PackedVector2Array();for q in pv: pl.append(Vector2(q.dot(ax), q.dot(ay)))
			var ix: = Geometry2D.triangulate_polygon(pl); var fan: = ix.is_empty(); if fan: for q in range(1, n - 1): ix.append_array([0, q, q + 1])
			for q in range(0, ix.size(), 3):
				var tv: = PackedVector3Array([pv[ix[q]], pv[ix[q + 1]], pv[ix[q + 2]]]); var i1: = ix[q + 1]; var i2: = ix[q + 2]
				if _nrm(tv).dot(nn) < 0: i1 = ix[q + 2];i2 = ix[q + 1];tv = PackedVector3Array([pv[ix[q]], pv[i1], pv[i2]])
				_emit(C, tv, PackedVector2Array([pu[ix[q]], pu[i1], pu[i2]]), PackedColorArray([pc[ix[q]], pc[i1], pc[i2]]), or_)
		else: _emit(C, pv, pu, pc, or_)
		cnt += 1
		if cnt % 20000 == 0 and cancel: return null
	C.s.append(C.p.size());mtx.lock(); if C.s.size() > 1: chunks.append(C);nfaces += C.s.size() - 1
	for i in imgs.size(): var x: Array = iuv[i]; var y: Array = ub[i];iuv[i] = [minf(x[0], y[0]), minf(x[1], y[1]), maxf(x[2], y[2]), maxf(x[3], y[3])]
	mtx.unlock();return null
func _emit(C: Chunk, v: PackedVector3Array, u: PackedVector2Array, c: PackedColorArray, or_: int) -> void :
	if or_ != 0:
		var q: = [v, u, c]
		for z in [[1, 0, - HALF, true], [2, 0, HALF, false], [4, 2, - HALF, true], [8, 2, HALF, false]]: if or_ & z[0]: q = _clip(q, z[1], z[2], z[3]); if q[0].size() < 3: return
		v = q[0];u = q[1];c = q[2]
	C.s.append(C.p.size());C.p.append_array(v);C.u.append_array(u);C.c.append_array(c)
static func _clip(q: Array, ax: int, d: float, ge: bool) -> Array:
	var v: PackedVector3Array = q[0]; var u: PackedVector2Array = q[1]; var c: PackedColorArray = q[2]; var ov: = PackedVector3Array(); var ou: = PackedVector2Array(); var oc: = PackedColorArray(); var n: = v.size(); var s: = 1.0 if ge else -1.0
	var j: = n - 1; var dj: = (v[j][ax] - d) * s
	for i in n:
		var di: = (v[i][ax] - d) * s
		if (di >= 0) != (dj >= 0): var t: = dj / (dj - di); var w: = v[j].lerp(v[i], t);w[ax] = d;ov.append(w);ou.append(u[j].lerp(u[i], t));oc.append(c[j].lerp(c[i], t))
		if di >= 0: ov.append(v[i]);ou.append(u[i]);oc.append(c[i])
		j = i;dj = di
	return [ov, ou, oc]
static func _nrm(v: PackedVector3Array) -> Vector3:
	var s: = Vector3.ZERO; var o: = v[0];for i in range(1, v.size() - 1): s += (v[i + 1] - o).cross(v[i] - o)
	return s.normalized() if s.length_squared() > 1e-14 else Vector3.ZERO
func _colors(b: BlendFile, M: BlendFile.Rec, A: Array, n: String) -> Variant:
	var a = null
	for q in A: if q[1] in ["bc", "fc"] and not q[4] and (q[0] == n or (n == "" and a == null)): a = q
	if a == null: return null
	var d: = b.data(a[3], M.own); var o: = PackedColorArray()
	if a[1] == "fc": o = d.to_color_array()
	else:
		var L: = PackedFloat32Array();for i in 256: L.append(_lin(i / 255.0))
		o.resize(d.size() / 4); var sw: bool = b.version < 263
		for i in o.size(): o[i] = Color(L[d[i * 4]], L[d[i * 4 + 1]], L[d[i * 4 + 2]]) if not sw else Color(L[d[i * 4 + 3]], L[d[i * 4 + 2]], L[d[i * 4 + 1]])
	return [o, a[2]]
func _points(b: BlendFile, M: BlendFile.Rec, A: Array, P: PackedVector3Array, m: int, sc: float) -> void :
	var r: = PackedFloat32Array();for a in A: if a[1] == "f1" and a[2] == 0 and (a[0] as String).to_lower() in ["radius", "scale", "size"]: r = b.data(a[3], M.own).to_float32_array()
	mtx.lock();_mat(m); var c: Vector3 = mats[m].c if m != 0 else Vector3(0.1, 0.2, 0.06)
	for i in P.size(): if absf(P[i].x) < HALF and absf(P[i].z) < HALF: crowns.append([P[i], (r[i] if i < r.size() else 1.0) * sc, c])
	mtx.unlock()


func _ground() -> void :
	gh.resize(GN * GN);gh.fill(INF); var mn: = INF
	for ps in 2:
		var hit: = 0
		for C: Chunk in chunks:
			if cancel: return
			for f in C.s.size() - 1:
				var a: = C.s[f]; var e: = C.s[f + 1]; var o: = C.p[a]; var x0: = o.x; var x1: = o.x; var z0: = o.z; var z1: = o.z
				if ps == 0: mn = minf(mn, o.y)
				for i in range(a + 1, e): var v: = C.p[i];x0 = minf(x0, v.x);x1 = maxf(x1, v.x);z0 = minf(z0, v.z);z1 = maxf(z1, v.z)
				var i0: = ceili((x0 + HALF) / GS); var i1: = floori((x1 + HALF) / GS); var k0: = ceili((z0 + HALF) / GS); var k1: = floori((z1 + HALF) / GS); if i0 > i1 or k0 > k1: continue
				for t in range(a + 1, e - 1):
					var p: = C.p[t]; var q: = C.p[t + 1]; var nn: = (q - o).cross(p - o); var l: = nn.length(); if l < 1e-06: continue
					var ny: = nn.y / l if ps == 0 else absf(nn.y / l); if ny < 0.6: continue
					for k in range(k0, k1 + 1):
						var z: = k * GS - HALF
						for i in range(i0, i1 + 1):
							var x: = i * GS - HALF; var s: = (p.x - o.x) * (z - o.z) - (p.z - o.z) * (x - o.x); var w: = (q.x - p.x) * (z - p.z) - (q.z - p.z) * (x - p.x); var y: = (o.x - q.x) * (z - q.z) - (o.z - q.z) * (x - q.x)
							if (s >= -0.0001 and w >= -0.0001 and y >= -0.0001) or (s <= 0.0001 and w <= 0.0001 and y <= 0.0001):
								var h: = o.y - (nn.x * (x - o.x) + nn.z * (z - o.z)) / nn.y; var g: = i + k * GN
								if gh[g] == INF: hit += 1
								if h < gh[g]: gh[g] = h
		if hit > GN * GN / 50: break

	var E: = PackedFloat32Array(); var all: = PackedFloat32Array(); var full: = 0
	for k in GN: for i in GN:
		var h: = gh[i + k * GN]; if h == INF: continue
		full += 1;all.append(h); if i == 0 or k == 0 or i == GN - 1 or k == GN - 1 or gh[i - 1 + k * GN] == INF or gh[i + 1 + k * GN] == INF or gh[i + (k - 1) * GN] == INF or gh[i + (k + 1) * GN] == INF: E.append(h)
	all.sort();E.sort();base = mn if full < GN * GN / 200 else (E[E.size() / 2] if E.size() > 0 else all[all.size() / 2])
	if full >= GN * GN / 200 and full < GN * GN * 0.35: base = minf(base, all[all.size() / 10])
	for it in 2:
		var g2: = gh.duplicate()
		for k in range(1, GN - 1): for i in range(1, GN - 1):
			var g: = i + k * GN; if gh[g] != INF: continue
			var s: = 0.0; var n: = 0;for q in [g - 1, g + 1, g - GN, g + GN]: if gh[q] != INF: s += gh[q];n += 1
			if n >= 2: g2[g] = s / n
		gh = g2
	var gm: = INF; var gx: = - INF
	for i in gh.size(): gh[i] = (gh[i] - base) if gh[i] != INF else 0.0;gm = minf(gm, gh[i]);gx = maxf(gx, gh[i])
	y0 = floorf(minf(gm, mn - base) / CS) * CS - CS;y0 = maxf(y0, gm - 40.0);info.ground = gx - gm
	for c in crowns: c[0].y -= base
static func hgt(G_: PackedFloat32Array, x: float, z: float) -> float:
	var fx: = clampf((x + HALF) / GS, 0, GN - 1.001); var fz: = clampf((z + HALF) / GS, 0, GN - 1.001); var i: = int(fx); var k: = int(fz);fx -= i;fz -= k; var o: = i + k * GN
	return lerpf(lerpf(G_[o], G_[o + 1], fx), lerpf(G_[o + GN], G_[o + GN + 1], fx), fz)


func _bin(D: Dictionary, x: float, z: float) -> Bin:
	var t: = clampi(int((x + HALF) / TS), 0, TN - 1) + TN * clampi(int((z + HALF) / TS), 0, TN - 1)
	if not D.has(t): D[t] = Bin.new()
	return D[t]
func _split_job(ci: int, t: int, _st) -> Variant:
	if ci < 0: return null
	var C: Chunk = chunks[ci]; var D: Dictionary = bins[t]; var gs: = Vector3.ZERO; var gn: = 0.0
	for f in C.s.size() - 1:
		var a: = C.s[f]; var e: = C.s[f + 1]; var v: = C.p.slice(a, e); var n: = e - a; var cx: = Vector3.ZERO; var lo: = Vector3(INF, INF, INF); var hi: = - lo
		for i in n: v[i].y -= base;cx += v[i];lo = lo.min(v[i]);hi = hi.max(v[i])
		cx /= n; var s: = Vector3.ZERO;for i in range(1, n - 1): s += (v[i + 1] - v[0]).cross(v[i] - v[0])
		var ar: = s.length() * 0.5; if ar < 1e-06: continue
		var nn: = s / (ar * 2); var u: = C.u.slice(a, e); var c: = C.c.slice(a, e)
		if absf(nn.y) > 0.5 and cx.y - hgt(gh, cx.x, cx.z) < 0.6:
			if ar > 1.5 and c[0].a == 0: gs += Vector3(c[0].r * c[0].r, c[0].g * c[0].g, c[0].b * c[0].b) * ar;gn += ar
			_put(D, v, u, c, 0 if ar >= 0.12 else 1 << 40);continue
		if ar < SMALL: var w: = cx - nn * 0.04;_put(D, v, u, c, _key(w) | 1 << 40);continue
		var P: = [[v, u, c]]
		for ax in 3:
			var o0: = - HALF if ax != 1 else y0; var i0: = floori((lo[ax] - o0) / CS + 0.001); var i1: = floori((hi[ax] - o0) / CS - 0.001); if i1 <= i0: continue
			var Q: = []
			for q in P:
				var r: Array = q
				for i in range(i0, i1 + 1):
					var d: = o0 + (i + 1) * CS
					if i == i1:
						if r[0].size() >= 3: Q.append(r)
					else:
						var l: = _clip(r, ax, d, false); if l[0].size() >= 3: Q.append(l)
						r = _clip(r, ax, d, true); if r[0].size() < 3: break
			P = Q
		for q in P:
			var w: = Vector3.ZERO;for z in q[0]: w += z
			_put(D, q[0], q[1], q[2], _key(w / q[0].size() - nn * 0.04))
	mtx.lock();gcol += gs;gcn += gn;mtx.unlock()
	chunks[ci] = null;return null
func _key(w: Vector3) -> int:
	return 1 + clampi(int((w.x + HALF) / CS), 0, 479) + CW * (1 + clampi(int((w.z + HALF) / CS), 0, 479)) + CW * CW * clampi(int((w.y - y0) / CS), 0, 4000)
func _put(D: Dictionary, v: PackedVector3Array, u: PackedVector2Array, c: PackedColorArray, k: int) -> void :
	var b: Bin; var q: = k & ((1 << 40) - 1)
	if q == 0: b = _bin(D, v[0].x, v[0].z)
	else: b = _bin(D, ((q % CW) - 0.5) * CS - HALF, ((q / CW) % CW - 0.5) * CS - HALF)
	b.k.append(k);b.s.append(b.p.size());b.p.append_array(v);b.u.append_array(u);b.c.append_array(c)
func _tile_job(ti: int, _t: int, _st) -> Variant:
	if ti < 0: return null
	var L: = [];for D in bins: if D.has(ti): L.append(D[ti])
	if L.is_empty(): return null
	var O: = PackedInt64Array(); var src: = []
	for b: Bin in L: b.s.append(b.p.size());for i in b.k.size(): src.append([b, i])

	var ids: = {};for i in src.size(): ids[(src[i][0] as Bin).k[src[i][1]]] = 0
	var K: = ids.keys();K.sort();for i in K.size(): ids[K[i]] = i
	for i in src.size(): O.append((ids[(src[i][0] as Bin).k[src[i][1]]] << 32) | i)
	O.sort(); var R: = [null, null]; var top: = {}; var bb: = AABB(); var fb: = true
	for sm in 2:
		var P: = PackedVector3Array(); var N: = PackedVector3Array(); var U: = PackedVector2Array(); var C: = PackedColorArray(); var I: = PackedInt32Array(); var ce: = PackedInt64Array(); var rg: = PackedInt32Array(); var last: = -1
		for w in O:
			var q: Array = src[w & 4294967295]; var b: Bin = q[0]; var i: int = q[1]; var k: = b.k[i]; if (k >> 40) != sm: continue
			var a: = b.s[i]; var e: = b.s[i + 1];k &= (1 << 40) - 1; var o: = P.size(); var n: = e - a; var v: = b.p.slice(a, e)
			if k != last: last = k;ce.append(k);rg.append(I.size());rg.append(o)
			var nn: = _nrm(v); if nn == Vector3.ZERO: continue
			P.append_array(v);U.append_array(b.u.slice(a, e));C.append_array(b.c.slice(a, e)); var ty: = - INF
			for j in n: N.append(nn);ty = maxf(ty, v[j].y); if fb: bb = AABB(v[j], Vector3.ZERO);fb = false
			else: bb = bb.expand(v[j])
			for j in range(1, n - 1): I.append(o);I.append(o + j);I.append(o + j + 1)
			if k != 0: top[k] = maxf(top.get(k, - INF), ty)
		if I.is_empty(): continue
		rg.append(I.size());rg.append(P.size()); var by: = var_to_bytes([P, N, U, C, I, ce, rg]); var z: = by.compress(FileAccess.COMPRESSION_ZSTD)
		mtx.lock();R[sm] = [outf.get_position(), z.size(), by.size(), I.size() / 3];outf.store_buffer(z);mtx.unlock()
	mtx.lock();tiles[ti] = {"bb": bb, "b": R[0], "s": R[1]}
	for k in top: ck.append(k);ct.append(ti);ctop.append(top[k])
	mtx.unlock();return null


func _support() -> PackedByteArray:
	var n: = ck.size(); var D: = PackedByteArray();D.resize(n);D.fill(255); var ix: = {};for i in n: ix[ck[i]] = i
	var cur: = PackedInt32Array(); var WW: = CW * CW
	for i in n:
		var k: = ck[i]; var g: = hgt(gh, ((k % CW) - 0.5) * CS - HALF, ((k / CW) % CW - 0.5) * CS - HALF)
		if y0 + (k / WW) * CS <= g + 1.2: D[i] = 0;cur.append(i)
	for d in 250:
		var nx: = PackedInt32Array(); var h: = 0
		while h < cur.size():
			var i: = cur[h];h += 1; if D[i] != d: continue
			var k: = ck[i]; var j: int = ix.get(k + WW, -1)
			if j >= 0 and D[j] > d: D[j] = d;cur.append(j)
			for q in [k - 1, k + 1, k - CW, k + CW, k - WW]: j = ix.get(q, -1); if j >= 0 and D[j] > d + 1: D[j] = d + 1;nx.append(j)
		cur = nx; if cur.is_empty(): break
	info.cells = n;info.faces = nfaces
	return D
func _crowns() -> Dictionary:
	var p: = PackedVector3Array(); var r: = PackedFloat32Array(); var c: = PackedColorArray()
	for q in crowns: p.append(q[0]);r.append(q[1]);c.append(Color(q[2].x, q[2].y, q[2].z, 0))
	return {"p": p, "r": r, "c": c}
func _textures() -> Dictionary:
	if imgs.is_empty(): return {}
	var use: = 0;for x in iuv: if x[0] != INF: use += 1
	var S: = 1024 if use <= 8 else (512 if use <= 40 else 256); var L: = []; var rc: = []; var al: = false
	for i in imgs.size():
		var im: Image = imgs[i]; var x: Array = iuv[i]; var r: = Vector4(1, 1, 0, 0)
		if x[0] == INF: im = Image.create(4, 4, false, Image.FORMAT_RGBA8)
		else:
			var w: = im.get_width(); var h: = im.get_height()
			if x[0] > -0.01 and x[1] > -0.01 and x[2] < 1.01 and x[3] < 1.01 and maxi(w, h) > S:
				var a: = Vector2i(clampi(int(x[0] * w) - 2, 0, w - 1), clampi(int((1 - x[3]) * h) - 2, 0, h - 1)); var e: = Vector2i(clampi(ceili(x[2] * w) + 2, a.x + 1, w), clampi(ceili((1 - x[1]) * h) + 2, a.y + 1, h))
				im = im.get_region(Rect2i(a, e - a));r = Vector4(float(w) / (e.x - a.x), float(h) / (e.y - a.y), - float(a.x) / (e.x - a.x), - float(a.y) / (e.y - a.y))
			if im.detect_alpha() != Image.ALPHA_NONE: al = true
		im.convert(Image.FORMAT_RGBA8);im.resize(S if x[0] != INF else 4, S if x[0] != INF else 4, Image.INTERPOLATE_BILINEAR if maxi(im.get_width(), im.get_height()) < S * 2 else Image.INTERPOLATE_TRILINEAR);L.append(im.get_data());rc.append(r);imgs[i] = null
	return {"s": S, "l": L, "rc": rc, "a": al}
