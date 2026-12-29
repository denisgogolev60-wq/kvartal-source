class_name Rubble extends Node3D

const N: = 1536;const T: = 32
var hgt: = PackedFloat32Array(); var tiles: = {}; var dirty: = {}; var last: = {}; var spr: = {}; var noise: = FastNoiseLite.new(); var drops: = []
func _init() -> void : hgt.resize(N * N);noise.frequency = 0.23;noise.fractal_octaves = 3
var ox: = 0; var oz: = 0; var keep: = {}
func recentre(x: int, z: int) -> void :
	if x == ox and z == oz: return
	for k: Vector2i in tiles.keys() + dirty.keys():
		if k.x < 0 or k.y < 0 or k.x >= N / T or k.y >= N / T: continue
		var a: = PackedFloat32Array();for r in T: var o: = k.x * T + (k.y * T + r) * N;a.append_array(hgt.slice(o, o + T))
		keep[k + Vector2i(ox / T, oz / T)] = a
	var d: = Vector2i((ox - x) / T, (oz - z) / T);ox = x;oz = z;hgt.fill(0.0)
	var mv: = func(D: Dictionary) -> Dictionary:
		var e: = {}
		for k in D: e[k + d] = D[k]
		return e
	tiles = mv.call(tiles);dirty = mv.call(dirty);last = mv.call(last);spr = mv.call(spr)
	for ka: Vector2i in keep:
		var k: = ka - Vector2i(ox / T, oz / T); if k.x < 0 or k.y < 0 or k.x >= N / T or k.y >= N / T: continue
		var a: PackedFloat32Array = keep[ka];for r in T: var o: = k.x * T + (k.y * T + r) * N;for i in T: hgt[o + i] = a[r * T + i]
func clear() -> void :
	keep.clear()
	hgt.fill(0.0)
	for t in tiles.values(): t.node.queue_free()
	tiles.clear();dirty.clear();last.clear();spr.clear();drops.clear()
func height(x: float, z: float) -> float:
	var fx: = x - ox + N / 2; var fz: = z - oz + N / 2; if fx < 1 or fz < 1 or fx >= N - 2 or fz >= N - 2: return G.city.ghw(x, z)
	var i: = int(fx); var k: = int(fz); var u: = fx - i; var v: = fz - k; var o: = i + k * N
	return G.city.ghw(x, z) + lerpf(lerpf(hgt[o], hgt[o + 1], u), lerpf(hgt[o + N], hgt[o + N + 1], u), v)
func add(p: Vector3, vol: float) -> void :
	var ix: = floori(p.x) - ox + N / 2; var iz: = floori(p.z) - oz + N / 2; if ix < 8 or iz < 8 or ix > N - 8 or iz > N - 8: return
	if G.city.is_water(p.x, p.z): return
	var r: = 3; var s: = 0.0; var w: = []
	for dz in range( - r, r + 1): for dx in range( - r, r + 1):
		var q: = exp( - (dx * dx + dz * dz) / 4.5) / (1.0 + hgt[ix + dx + (iz + dz) * N] * 0.35);w.append(q);s += q
	var t: = 0
	for dz in range( - r, r + 1): for dx in range( - r, r + 1):
		hgt[ix + dx + (iz + dz) * N] += vol * w[t] / s;t += 1
	for dz in [ - r, r]: for dx in [ - r, r]:
		var k: = Vector2i((ix + dx) / T, (iz + dz) / T);dirty[k] = true;last[k] = G.time
	var kk: = Vector2i(ix / T, iz / T); if not spr.has(kk): spr[kk] = []
	if spr[kk].size() < 260 and G.rng.randf() < vol * 0.27: spr[kk].append(Vector3(p.x + G.rng.randf_range(-3, 3), 0, p.z + G.rng.randf_range(-3, 3)))
func drop(p: Vector3, v: Vector3, vol: float) -> void :

	var t: = sqrt(maxf(p.y - (G.city.gy(p.x, p.z) if G.city.big else 0.0), 0.1) * 2 / 9.8);drops.append([G.time + t, p + Vector3(v.x, 0, v.z) * t * 0.6, vol])
var acc: = 0.0; var mr: ShaderMaterial
func _mat() -> ShaderMaterial:
	if mr == null: mr = G.city._sm("rubble");mr.set_shader_parameter("noise_t", G.city.m_fac.get_shader_parameter("noise_t"))
	return mr
func step(dt: float) -> void :
	for d in drops.duplicate(): if d[0] <= G.time: add(d[1], d[2]);drops.erase(d)
	acc += dt; if acc < 0.05: return
	acc = 0.0; var c: = 0
	for k in dirty.keys():
		_relax(k);_tile(k);dirty.erase(k);c += 1
		if c >= 1: break
	for k in spr.keys():
		if G.time - last.get(k, 0.0) > 1.2 and spr[k].size() > 0:
			for i in mini(14, spr[k].size()):
				var p: Vector3 = spr[k].pop_back();p.y = height(p.x, p.z); if p.y - G.city.ghw(p.x, p.z) > 0.25: G.debris.place_static(p + Vector3(0, 0.05, 0))
func _relax(k: Vector2i) -> void :

	if k.x < 0 or k.y < 0 or k.x >= N / T or k.y >= N / T: return
	var x0: = maxi(k.x * T, 1); var z0: = maxi(k.y * T, 1)
	for it in 2: for z in range(z0, mini(z0 + T, N - 1)): for x in range(x0, mini(x0 + T, N - 1)):
		var o: = x + z * N; var h: = hgt[o]; if h < 0.6: continue
		for q in [o + 1, o - 1, o + N, o - N]:
			var d: float = h - hgt[q]; if d > 0.75: var m: = (d - 0.75) * 0.3;hgt[o] -= m;hgt[q] += m;h -= m
func _tile(k: Vector2i) -> void :
	var W: = T + 1; var x0: = k.x * T; var z0: = k.y * T; if x0 < 0 or z0 < 0 or x0 + W > N or z0 + W > N: return
	var v: = PackedVector3Array(); var n: = PackedVector3Array(); var c: = PackedColorArray(); var uv: = PackedVector2Array(); var u2: = PackedVector2Array(); var hs: = PackedFloat32Array(); var any: = false
	v.resize(W * W);n.resize(W * W);c.resize(W * W);uv.resize(W * W);u2.resize(W * W);hs.resize(W * W)
	for z in W: for x in W:
		var o: = x + x0 + (z + z0) * N; var h: = hgt[o]; var i: = x + z * W; var wx: = float(x + x0 - N / 2 + ox); var wz: = float(z + z0 - N / 2 + oz)
		var y: = - 0.18
		if h > 0.04: any = true;y = h - 0.1 + noise.get_noise_2d(wx * 2.7, wz * 2.7) * minf(h, 1.3) * 1.5 + (G.h(x + x0, z + z0, 3) - 0.5) * minf(h, 1.0) * 0.7
		var bg: float = G.city.gy(wx, wz);y += bg;hs[i] = maxf(y, bg - 0.05);v[i] = Vector3(wx, y, wz);uv[i] = Vector2(wx, wz); var g: = 0.52 + 0.4 * noise.get_noise_2d(wx + 90, wz * 1.3) + 0.16 * (G.h(x + x0, z + z0, 8) - 0.5);c[i] = Color(g, g * 0.97, g * 0.92, 13 / 31.0);u2[i] = Vector2(511.5, 511.5)
	if not any: return
	for z in W: for x in W:
		var i: = x + z * W; var l: = v[i - 1 if x > 0 else i].y; var r: = v[i + 1 if x < T else i].y; var u: = v[i - W if z > 0 else i].y; var d: = v[i + W if z < T else i].y;n[i] = Vector3(l - r, 2.0, u - d).normalized()
	var ix: = PackedInt32Array();ix.resize(T * T * 6); var q: = 0
	for z in T: for x in T:
		var i: = x + z * W;ix[q] = i;ix[q + 1] = i + 1;ix[q + 2] = i + W;ix[q + 3] = i + 1;ix[q + 4] = i + W + 1;ix[q + 5] = i + W;q += 6
	var a: = [];a.resize(Mesh.ARRAY_MAX);a[0] = v;a[1] = n;a[Mesh.ARRAY_COLOR] = c;a[Mesh.ARRAY_TEX_UV] = uv;a[Mesh.ARRAY_TEX_UV2] = u2;a[Mesh.ARRAY_INDEX] = ix
	var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);m.surface_set_material(0, _mat())
	if not tiles.has(k):
		var nd: = Node3D.new();add_child(nd); var mi: = MeshInstance3D.new();nd.add_child(mi);mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF; var b: = StaticBody3D.new();b.collision_mask = 0;nd.add_child(b); var cs: = CollisionShape3D.new(); var hm: = HeightMapShape3D.new();hm.map_width = W;hm.map_depth = W;cs.shape = hm;cs.position = Vector3(x0 - N / 2 + ox + T / 2.0, 0, z0 - N / 2 + oz + T / 2.0);b.add_child(cs)
		tiles[k] = {"node": nd, "mi": mi, "hm": hm}
	tiles[k].mi.mesh = m;tiles[k].hm.map_data = hs
