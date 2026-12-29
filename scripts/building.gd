class_name Building extends Node3D

const BW: = 3.2
const FH: = 2.8
var id: = 0; var kind: = "panel5"; var nx: = 1; var ny: = 1; var nz: = 1; var bd: = 5.6; var tint: = 0; var ox: = 0; var oy: = 0
var A: = PackedByteArray(); var WL: = PackedByteArray(); var hp: = PackedFloat32Array(); var n: = 0; var nf: = 0
var intact: = true; var active: = false; var quiet: = 0.0; var tick: = 0.0
var near: Array = []; var secs: = 1; var near_ready: = false; var near_wanted: = false; var building_near: = false
var far_mi: MeshInstance3D; var body: StaticBody3D; var center: = Vector3.ZERO; var radius: = 20.0; var inv: Transform3D
var gen: = 0; var dirty_secs: = {}; var dirty_far: = false; var col_dirty: = false; var col_t: = 0.0
var fires: = {}
var load_: = PackedFloat32Array(); var span: = 1; var sf: = 1.9
var ac_mm: MultiMeshInstance3D; var ac_cell: PackedInt32Array
var far_t: = 0.0; var dead_cells: = 0
func setup(d: Dictionary, i: int, tex: Vector2i) -> void :
	id = i;kind = d.kind;nx = d.nx;ny = d.ny;nz = d.nz;bd = d.bd;tint = d.get("tint", 0);ox = tex.x;oy = tex.y
	nf = nx * nz;n = nf * ny;secs = ceili(nx / 6.0)
	A.resize(n);WL.resize(n);hp.resize(n);load_.resize(n)
	var L: = nx * BW; var D: = nz * bd; var b: = Basis(Vector3.UP, - d.rot * PI / 2)
	transform = Transform3D(b, Vector3(d.x, G.BASE, d.z) - b * Vector3(L / 2, 0, D / 2));inv = transform.affine_inverse()
	center = transform * Vector3(L / 2, ny * FH / 2, D / 2);radius = Vector3(L / 2, ny * FH / 2, D / 2).length()
	span = 2 if kind == "tower" else 1;sf = {"tower": 2.7, "panel16": 2.2, "panel9": 1.95, "panel5": 1.9, "brick5": 1.55, "shop": 1.6, "school": 1.6, "old": 1.5, "house": 1.4, "plant": 2.0, "admin": 2.0}.get(kind, 1.9)
	far_mi = MeshInstance3D.new();add_child(far_mi);far_mi.lod_bias = 100
	body = StaticBody3D.new();body.collision_layer = 1;body.collision_mask = 0;add_child(body)
	reset(true)
func reset(first: = false) -> void :
	A.fill(1);WL.fill(0);hp.fill(1.0);intact = true;active = false;fires.clear();gen += 1;dead_cells = 0;dirty_secs.clear()
	for c in n: G.city.set_state(self, c, 0, 0, 255, 0)
	far_mi.mesh = null
	for m in near: if is_instance_valid(m): m.queue_free()
	near.clear();near_ready = false;building_near = false
	if ac_mm: ac_mm.queue_free();ac_mm = null
	_colliders();_vis()
func cidx(i: int, j: int, k: int) -> int: return i + nx * (k + nz * j)
func cpos(c: int) -> Vector3:

	var j: = c / nf; var r: = c % nf;return Vector3((r % nx + 0.5) * BW, (j + 0.5) * FH, (r / nx + 0.5) * bd)
func _far_now() -> void :
	var o: = Mesher.Buf.new(); var f: = Mesher.Buf.new();Mesher.build_far(self, A, WL, o, f, intact)
	var m: = Mesher.to_mesh(o, G.city.m_fac, G.city.m_glass)
	if f.v.size() > 0:
		var a: = [];a.resize(Mesh.ARRAY_MAX);a[0] = f.v;a[1] = f.n;a[Mesh.ARRAY_TEX_UV] = f.uv;a[Mesh.ARRAY_TEX_UV2] = f.u2;a[Mesh.ARRAY_COLOR] = f.c;a[Mesh.ARRAY_INDEX] = Mesher.idx.slice(0, f.v.size() / 4 * 6)
		m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);m.surface_set_material(m.get_surface_count() - 1, G.city.m_far)
	far_mi.mesh = m

func want_near(w: bool) -> void :
	near_wanted = w
	if w and not near_ready and not building_near:
		building_near = true
		for s in secs: _queue(s)
	_vis()
func _vis() -> void :
	var v: = near_wanted and near_ready
	for m in near: if m: m.visible = v
	G.city.hide_far(id, v or not intact);far_mi.visible = ( not intact) if not v else not G.q("bshadow")
	if far_mi.visible and far_mi.mesh == null: _far_now()
	far_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if v else GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	if ac_mm: ac_mm.visible = v
func _queue(s: int) -> void :
	var g: = gen; var a: = A.duplicate(); var w: = WL.duplicate()
	G.city.tasks.append(WorkerThreadPool.add_task( func():
		var o: = Mesher.Buf.new();Mesher.build(self, a, w, s * 6, mini(nx, s * 6 + 6), 0, ny, o)
		G.city.post_mesh([self, g, s, o])))
func got_mesh(g: int, s: int, o) -> void :
	if g != gen: return
	while near.size() < secs: near.append(null)
	var mi: MeshInstance3D = near[s]
	if mi == null: mi = MeshInstance3D.new();add_child(mi);near[s] = mi;mi.lod_bias = 100
	mi.mesh = Mesher.to_mesh(o, G.city.m_fac, G.city.m_glass);mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.q("bshadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visible = near_ready and near_wanted
	if not near_ready:
		for m in near: if m == null or m.mesh == null: return
		near_ready = true;building_near = false;_acs();_vis()
func _acs() -> void :
	if ac_mm: return
	var X: = [];ac_cell = PackedInt32Array()
	for j in ny: for i in nx: for sd in 2:
		var k: = nz - 1 if sd == 0 else 0; var c: = cidx(i, j, k); var h: = G.h(id * 7 + i, j * 3 + sd, 5)
		if h > 0.17 or not A[c] or kind in ["shop", "house", "plant"]: continue
		if Mesher.col_type(kind, i, sd, j, nx) not in ["W", "K"]: continue
		var y: = j * FH + 0.45; var x: = i * BW + (0.5 if h < 0.08 else 2.75)
		X.append(Transform3D(Basis.IDENTITY, Vector3(x, y, nz * bd)) if sd == 0 else Transform3D(Basis(Vector3.UP, PI), Vector3(x, y, 0)));ac_cell.append(c)
	if X.is_empty(): return
	var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.use_custom_data = true;mm.mesh = G.city.meshes["ac"];mm.instance_count = X.size()
	for i in X.size(): mm.set_instance_transform(i, X[i]);mm.set_instance_custom_data(i, Color(1, 1, 1, 0));mm.set_instance_color(i, Color.WHITE)
	ac_mm = MultiMeshInstance3D.new();ac_mm.multimesh = mm;ac_mm.material_override = G.city.m_prop;add_child(ac_mm);ac_mm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func _ac_update() -> void :
	if not ac_mm: return
	for q in ac_cell.size():
		var c: = ac_cell[q]
		if c >= 0 and ( not A[c] or WL[c] & 3):
			var x: = ac_mm.multimesh.get_instance_transform(q);G.debris.shard_burst(transform * x.origin, Vector3.ZERO, 3, Color(0.6, 0.6, 0.58, 0.1), 0.25, 3.0);ac_cell[q] = -1;ac_mm.multimesh.set_instance_transform(q, Transform3D(Basis().scaled(Vector3.ONE * 0.001), Vector3(0, -50, 0)))

func cell_at(l: Vector3) -> int:
	var i: = floori(l.x / BW); var j: = floori(l.y / FH); var k: = floori(l.z / bd)
	if i < 0 or j < 0 or k < 0 or i >= nx or j >= ny or k >= nz: return -1
	return cidx(i, j, k)

func solid(l: Vector3, r: float) -> bool:
	var c: = cell_at(l); if c < 0 or not A[c]: return false
	var fx: = fposmod(l.x, BW); var fy: = fposmod(l.y, FH); var fz: = fposmod(l.z, bd); var i: = (c % nf) % nx; var k: = (c % nf) / nx; var j: = c / nf
	if fy < 0.12 + r or fy > FH - 0.12 - r: return true
	var w: = WL[c]
	for q in [[1, bd - fz, k == nz - 1, c + nx], [2, fz, k == 0, c - nx], [4, fx, i == 0, c - 1], [8, BW - fx, i == nx - 1, c + 1]]:
		if q[1] < 0.12 + r:
			if q[2]:
				if w & q[0]: continue
				if q[0] <= 2:
					var ty: = Mesher.col_type(kind, i, 0 if q[0] == 1 else 1, j, nx); var hw: = 0.72 if ty == "W" else (1.2 if ty in ["B", "L", "V"] else 0.0)
					if kind == "tower" and ty == "W": hw = 0.92
					if absf(fx - BW / 2) < hw - r * 0.6 and fy > 0.75 + r * 0.5 and fy < 2.35 - r * 0.5: continue
				return true
			elif A[q[3]]: return true
	return false

func blast(wp: Vector3, r0: float, dirv: Vector3) -> Array:

	var weak: float = {"house": 1.9, "old": 1.35, "plant": 1.15, "shop": 1.3}.get(kind, 1.0);r0 *= weak
	var p: = inv * wp; var killed: = []; var R: = r0 * 2.6
	var i0: = maxi(0, floori((p.x - R) / BW)); var i1: = mini(nx - 1, floori((p.x + R) / BW)); var j0: = maxi(0, floori((p.y - R) / FH)); var j1: = mini(ny - 1, floori((p.y + R) / FH)); var k0: = maxi(0, floori((p.z - R) / bd)); var k1: = mini(nz - 1, floori((p.z + R) / bd))
	for j in range(j0, j1 + 1): for k in range(k0, k1 + 1): for i in range(i0, i1 + 1):
		var c: = cidx(i, j, k); if not A[c]: continue
		var q: = cpos(c); var d: = Vector3(maxf(absf(p.x - q.x) - BW * 0.3, 0), maxf(absf(p.y - q.y) - FH * 0.3, 0), maxf(absf(p.z - q.z) - bd * 0.3, 0)).length()
		var nz_: = 0.72 + 0.56 * G.h(id + i * 3, j * 5 + k, int(G.time * 10)); var x: = d / (r0 * nz_)
		var dm: = 1.25 * exp( - x * x * 0.95)
		if x < 2.4:
			for q2 in [[1, k == nz - 1], [2, k == 0], [4, i == 0], [8, i == nx - 1]]:
				if q2[1] and not WL[c] & q2[0]:
					var fpv: = Vector3(q.x, q.y, (k + 1) * bd) if q2[0] == 1 else (Vector3(q.x, q.y, k * bd) if q2[0] == 2 else Vector3(0 if q2[0] == 4 else nx * BW, q.y, q.z))
					var dd: = fpv.distance_to(p) / (r0 * (0.75 + 0.5 * G.h(i, j * 7 + k, id + q2[0])))
					if dd < 1.75: WL[c] |= q2[0];_wall_debris(fpv, q2[0], p)
		hp[c] -= dm * (1.0 if kind != "tower" else 0.8)
		var st: = clampf(1.5 - x * 0.55, 0, 1);G.city.add_state(self, c, 255, int(clampf(1.95 - x * 0.62, 0, 1) * 255 * (0.45 + 0.55 * G.h(i, j, k + 9))), int(clampf(1.7 - x * 0.5, 0, 1) * 110))
		if hp[c] <= 0.0:
			A[c] = 0;killed.append(c);dead_cells += 1
			if weak > 1.0: var gw: Vector3 = transform * Vector3(q.x, 0, q.z);G.rubble.add(gw + Vector3(G.rng.randfn(0, 1.2), 0, G.rng.randfn(0, 1.2)), 7.0)
		dirty_secs[i / 6] = true
	if dirty_secs.size() > 0:
		intact = false;dirty_far = true;col_dirty = true;active = true;quiet = 0.0;tick = 0.12

		for s in dirty_secs.keys(): if s > 0: dirty_secs[s - 1] = true
		for s in dirty_secs.keys(): if s < secs - 1: dirty_secs[s + 1] = true
	for c in killed: _cell_debris(c, p, r0)
	for q in mini(killed.size() / 6 + 1, 8): if killed.size() > 0: G.fx.drip(transform * cpos(killed[G.rng.randi() % killed.size()]), G.rng.randf_range(4.0, 11.0))
	return killed
func _wall_debris(l: Vector3, side: int, p: Vector3) -> void :
	var o: = Vector3(0, 0, 1) if side == 1 else (Vector3(0, 0, -1) if side == 2 else (Vector3(-1, 0, 0) if side == 4 else Vector3(1, 0, 0)))
	var d: = l.distance_to(p); var sp: = 22.0 / (1.0 + d * 0.35); var v: = (o * 1.3 + (l - p).normalized() * 0.7 + Vector3(0, 0.35, 0)) * sp * G.rng.randf_range(0.5, 1.1)
	G.debris.spawn(transform * (l + o * 0.4), transform.basis * v, 1, self, 0)
	G.debris.shard_burst(transform * (l + o * 0.3), transform.basis * v, 10, _wcol(), 0.16, sp * 0.5)
func _wcol() -> Color: var w: = Mesher.wallc(kind, tint);return Color(w.r * 0.42, w.g * 0.4, w.b * 0.38, 0) if kind != "brick5" or tint % 4 in [1, 2] else Color(0.3, 0.13, 0.09, 0)
func _cell_debris(c: int, p: Vector3, r0: float) -> void :
	var l: = cpos(c); var d: = l - p; var v: = d.normalized() * (16.0 / (1.0 + d.length() * 0.25)) * G.rng.randf_range(0.4, 1.0) + Vector3(0, 2.5, 0)
	G.debris.spawn(transform * l, transform.basis * v, 2, self, 0);G.debris.shard_burst(transform * l, transform.basis * v, 14, Color(0.36, 0.345, 0.32, 0), 0.22, 6.0)
	G.rubble.drop(transform * l, transform.basis * v, 4.5)
	fires.erase(c)

func step(dt: float) -> void :
	if dirty_secs.size() > 0 and near_wanted:
		for s in dirty_secs: _queue(s)
		dirty_secs.clear();_ac_update()
	elif dirty_secs.size() > 0 and not near_wanted: near_ready = false;building_near = false;dirty_secs.clear();gen += 1
	far_t -= dt
	if dirty_far and far_t <= 0.0: dirty_far = false;far_t = 0.3;_far_now();_vis()
	col_t -= dt
	if col_dirty and col_t <= 0.0: col_dirty = false;col_t = 0.35;_colliders()
	if not active: return
	tick -= dt; if tick > 0.0: return
	tick = 0.13;_solve(0.13)
func _solve(dt: float) -> void :
	var d: = PackedByteArray();d.resize(n);d.fill(9)
	var changed: = false; var loose: = PackedInt32Array()
	for j in ny:
		var b: = j * nf; var unsup: = false
		for r in nf:
			var c: = b + r
			if A[c]:
				if j == 0 or (A[c - nf] and d[c - nf] < 9): d[c] = 0
				else: unsup = true
		if unsup:
			for it in span:
				for r in nf:
					var c: = b + r
					if A[c] and d[c] == 9:
						var i: = r % nx; var k: = r / nx
						if (i > 0 and A[c - 1] and d[c - 1] == it) or (i < nx - 1 and A[c + 1] and d[c + 1] == it) or (nz > 2 and ((k > 0 and A[c - nx] and d[c - nx] == it) or (k < nz - 1 and A[c + nx] and d[c + nx] == it))) or (nz == 2 and it == 0 and A[c - nx if k == 1 else c + nx] and d[c - nx if k == 1 else c + nx] == 0 and hp[c] > 0.55): d[c] = it + 1
			for r in nf: if A[b + r] and d[b + r] == 9: loose.append(b + r)

	load_.fill(0.0); var crack: = 0; var failed: = PackedInt32Array()
	for j in range(ny - 1, -1, -1):
		var b: = j * nf
		for r in nf: if A[b + r] and d[b + r] < 9: load_[b + r] += 1.0
		for lv in range(span, 0, -1):
			for r in nf:
				var c: = b + r
				if A[c] and d[c] == lv:
					var i: = r % nx; var k: = r / nx; var t: = []
					if i > 0 and A[c - 1] and d[c - 1] < lv: t.append(c - 1)
					if i < nx - 1 and A[c + 1] and d[c + 1] < lv: t.append(c + 1)
					if k > 0 and A[c - nx] and d[c - nx] < lv: t.append(c - nx)
					if k < nz - 1 and A[c + nx] and d[c + nx] < lv: t.append(c + nx)
					for q in t: load_[q] += load_[c] / t.size()
					if t.is_empty(): loose.append(c);d[c] = 9
					else:
						var m: = load_[c] * lv / (2.3 if span == 1 else 8.0)
						if m > hp[c]: hp[c] -= (m - hp[c]) * dt * 1.6 + 0.03;crack += 1
						if hp[c] <= 0: loose.append(c);d[c] = 9
		if j > 0: for r in nf:
			var c: = b + r
			if A[c] and d[c] == 0: load_[c - nf] += load_[c]
		var cap: = float(ny - j) * sf + 1.2
		for r in nf:
			var c: = b + r
			if A[c] and d[c] == 0:
				var q: = load_[c] / (cap * maxf(hp[c], 0.02))
				if q > 1.0:
					hp[c] -= minf((q - 1.0) * dt * 1.5 + 0.02, 0.45);crack += 1
					if hp[c] <= 0.0: failed.append(c)
	for r in nf:
		var i: = r % nx; var k: = r / nx; var run: = 0; var tall: = PackedInt32Array()
		for j in ny:
			var c: = r + j * nf
			if A[c] and not ((i > 0 and A[c - 1]) or (i < nx - 1 and A[c + 1]) or (k > 0 and A[c - nx]) or (k < nz - 1 and A[c + nx])): tall.append(c)
			elif tall.size() < 4: tall.clear()
			else: break
		if tall.size() >= 4:
			var c: int = tall[1];hp[c] -= dt * (0.25 + 0.12 * tall.size());crack += 1
			if hp[c] <= 0.0: failed.append(c)
	for c in failed:
		if A[c]:
			A[c] = 0;dead_cells += 1;changed = true;dirty_secs[(c % nf) % nx / 6] = true;_cell_debris(c, cpos(c) + Vector3(0, 1, 0), 2.0)
			G.fx.dust(transform * cpos(c), 2, 5.0, 3.5)
	if crack > 0 and G.rng.randf() < 0.55:
		var cc: = failed[0] if failed.size() > 0 else G.rng.randi() % n
		if A[cc] or failed.size() > 0: G.snd.at("creak", transform * cpos(cc), 0.0, G.rng.randf_range(0.7, 1.2));G.fx.dust(transform * cpos(cc), 1, 3.0, 2.0);G.debris.shard_burst(transform * cpos(cc), Vector3(0, -1, 0), 6, Color(0.4, 0.39, 0.36, 0), 0.12, 3.0)
	var top: = _topple(d)
	if top.size() > 0: _release(top[0], top[1], top[2]);changed = true
	elif loose.size() > 0: _groups(loose);changed = true
	if changed:
		intact = false;dirty_far = true;col_dirty = true;quiet = 0.0
		for s in dirty_secs.keys():
			if s > 0: dirty_secs[s - 1] = true
			if s < secs - 1: dirty_secs[s + 1] = true
	elif crack == 0:
		quiet += dt
		if quiet > 2.0: active = false

func _topple(d: PackedByteArray) -> Array:
	if ny < 9 or nx > 14: return []
	for j in ny - 3:
		var b: = j * nf; var al: = 0; var mn: = 1000000000.0; var mx: = -1000000000.0; var mnz: = 1000000000.0; var mxz: = -1000000000.0; var sx: = 0.0; var sz: = 0.0; var sw: = 0.0
		for r in nf:
			if A[b + r] and d[b + r] == 0 and hp[b + r] > 0.15:
				al += 1; var x: = (r % nx + 0.5) * BW; var z: = (r / nx + 0.5) * bd;mn = minf(mn, x - 1.6);mx = maxf(mx, x + 1.6);mnz = minf(mnz, z - bd / 2);mxz = maxf(mxz, z + bd / 2);sx += x * hp[b + r];sz += z * hp[b + r];sw += hp[b + r]
		if al == 0 or al > nf * 0.72: continue
		var cx: = 0.0; var cz: = 0.0; var m: = 0; var cells: = PackedInt32Array()
		for c in range(b + nf, n): if A[c]: m += 1;cx += ((c % nf) % nx + 0.5) * BW;cz += ((c % nf) / nx + 0.5) * bd;cells.append(c)
		if m < nf * 2: return []
		cx /= m;cz /= m;sx /= sw;sz /= sw
		var exx: = (cx - sx) / (nx * BW); var ezz: = (cz - sz) / (nz * bd)
		if cx < mn + 0.8 or cx > mx - 0.8 or absf(exx) > 0.21: return [cells, Vector3(signf(cx - sx), 0, 0), Vector3(mx if cx > sx else mn, (j + 1) * FH, cz)]
		if cz < mnz + 0.8 or cz > mxz - 0.8 or absf(ezz) > 0.21: return [cells, Vector3(0, 0, signf(cz - sz)), Vector3(cx, (j + 1) * FH, mxz if cz > sz else mnz)]
	return []
func _groups(loose: PackedInt32Array) -> void :
	var S: = {};for c in loose: S[c] = true
	while S.size() > 0:
		var st: = [S.keys()[0]];S.erase(st[0]); var g: = PackedInt32Array(); var tl: = Vector3.ZERO
		while st.size() > 0:
			var c: int = st.pop_back();g.append(c); var i: = (c % nf) % nx; var k: = (c % nf) / nx
			for q in [[c - 1, i > 0], [c + 1, i < nx - 1], [c - nx, k > 0], [c + nx, k < nz - 1], [c - nf, c >= nf], [c + nf, c + nf < n]]:
				if q[1]:
					if S.has(q[0]): S.erase(q[0]);st.append(q[0])
					elif A[q[0]] and absi(q[0] - c) < nf: tl += cpos(c) - cpos(q[0])
		tl.y = 0;_release(g, tl.normalized() * clampf(tl.length() / g.size() * 0.12, 0, 0.5) if tl.length() > 0.1 else Vector3.ZERO, Vector3.INF)
func _release(g: PackedInt32Array, lean: Vector3, hinge: Vector3) -> void :
	for c in g: A[c] = 0;dead_cells += 1;dirty_secs[(c % nf) % nx / 6] = true;fires.erase(c)
	if g.size() <= 2:
		for c in g: _cell_debris(c, cpos(c) + Vector3(0, 0.5, 0), 1.5)
		return
	var f: = FallBlock.new();G.city.add_child(f);f.start(self, g, lean, hinge);G.city.falling.append(f)
	G.city.stat_collapsed += g.size()

func hammer(c: int, e: float) -> bool:
	hp[c] -= e;active = true;quiet = 0.0;intact = false
	if hp[c] <= 0.0 and A[c]:
		A[c] = 0;dead_cells += 1;dirty_secs[(c % nf) % nx / 6] = true;dirty_far = true;col_dirty = true;_cell_debris(c, cpos(c) + Vector3(0, 1.5, 0), 1.5);return true
	return false
func top_y(i: int, k: int, below: float) -> float:
	for j in range(mini(ny - 1, floori(below / FH)), -1, -1): if A[cidx(i, j, k)]: return (j + 1) * FH
	return -1.0
func _colliders() -> void :
	if not intact: G.debris.recheck(self)
	for ch in body.get_children(): ch.queue_free()
	if intact: _box(0, nx, 0, ny, 0, nz);return
	var top: = PackedInt32Array();top.resize(nx * nz)
	for k in nz: for i in nx:
		var h: = 0
		for j in ny: if A[cidx(i, j, k)]: h = j + 1
		top[i + nx * k] = h
	for k in nz:
		var i: = 0
		while i < nx:
			var h: = top[i + nx * k]; var e: = i + 1
			while e < nx and top[e + nx * k] == h: e += 1
			if h > 0: _box(i, e, 0, h, k, k + 1)
			i = e
func _box(i0: int, i1: int, j0: int, j1: int, k0: int, k1: int) -> void :
	var s: = CollisionShape3D.new(); var b: = BoxShape3D.new();b.size = Vector3((i1 - i0) * BW, (j1 - j0) * FH + (0.6 if j0 == 0 else 0.0), (k1 - k0) * bd);s.shape = b
	s.position = Vector3((i0 + i1) * 0.5 * BW, (j0 + j1) * 0.5 * FH - (0.3 if j0 == 0 else 0.0), (k0 + k1) * 0.5 * bd);body.add_child(s)

func ignite(c: int) -> void :
	if c >= 0 and c < n and A[c] and not fires.has(c) and fires.size() < 14: fires[c] = 0.0;G.city.set_power(self, c, 64)
func fire_step(dt: float) -> void :
	for c in fires.keys():
		if not A[c]: fires.erase(c);continue
		fires[c] += dt; var a: float = fires[c]
		G.city.add_state(self, c, 255 if a > 4 else 0, int(minf(10 * dt * 60 / 12.0, 255)), 0)
		if c + nf < n and A[c + nf]: G.city.add_state(self, c + nf, 0, int(3.0 * dt * 5), 0)
		if a > 12.0 and G.rng.randf() < dt * 0.018:
			var i: int = (c % nf) % nx; var r: = G.rng.randf()
			if r < 0.5: ignite(c + nf)
			elif r < 0.7 and i < nx - 1: ignite(c + 1)
			elif r < 0.9 and i > 0: ignite(c - 1)
		if a > 150.0 + 100.0 * G.h(c, id): fires.erase(c);G.city.set_power(self, c, 0)
