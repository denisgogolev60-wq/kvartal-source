class_name FallBlock extends Node3D

const BW: = 3.2
const FH: = 2.8
var b: Building; var floors: = {}
var fm: = {}; var js: Array = []; var vel: = Vector3.ZERO; var ang: = Vector3.ZERO; var com: = Vector3.ZERO; var hinge: = Vector3.INF; var hinge_on: = false; var axis: = Vector3.ZERO; var th: = 0.0; var om: = 0.0
var ready_: = false; var done: = false; var age: = 0.0; var n0: = 0; var left: = 0; var snd_t: = 0.0; var base: Transform3D; var still: = 0.0; var H: = 0.0; var delay: = 0.0; var crushed: = 0
func start(bb: Building, g: PackedInt32Array, lean: Vector3, hg: Vector3) -> void :
	b = bb;base = b.transform;transform = base;n0 = g.size();left = n0; var a: = PackedByteArray();a.resize(b.n); var lo: = 1000000000.0; var hi: = 0.0
	for c in g:
		a[c] = 1; var j: = c / b.nf; if not floors.has(j): floors[j] = PackedInt32Array()
		floors[j].append(c);com += b.cpos(c);lo = minf(lo, j * FH);hi = maxf(hi, (j + 1) * FH)
	com /= n0;H = hi - lo;js = floors.keys();js.sort()
	if hg != Vector3.INF: hinge = hg;hinge_on = true;axis = Vector3.UP.cross(lean).normalized();om = 0.035
	else: ang = Vector3.UP.cross(lean) * 0.35 + Vector3(G.rng.randf_range( - 0.02, 0.02), 0, G.rng.randf_range( - 0.02, 0.02))
	var w: = b.WL.duplicate()
	for j in js:
		var i0: = 99999; var i1: = 0
		for c in floors[j]: i0 = mini(i0, (c % b.nf) % b.nx);i1 = maxi(i1, (c % b.nf) % b.nx)
		G.city.tasks.append(WorkerThreadPool.add_task( func():
			var o: = Mesher.Buf.new();Mesher.build(b, a, w, i0, i1 + 1, j, j + 1, o);G.city.post_mesh([self, 0, j, o])))
	G.snd.at("collapse_near" if n0 > 12 else "debris0", base * com, 2.0 if n0 > 30 else -4.0, G.rng.randf_range(0.85, 1.1))
	G.city.shake_at(base * com, clampf(n0 / 60.0, 0.1, 1.2))
func got_mesh(_g: int, j: int, o) -> void :
	if not floors.has(j): return
	var m: = MeshInstance3D.new();m.mesh = Mesher.to_mesh(o, G.city.m_fac, G.city.m_glass);add_child(m);fm[j] = m
	if fm.size() >= floors.size(): ready_ = true
func step(dt: float) -> void :
	if done: return
	age += dt
	if not ready_ and age < 0.5: return
	if hinge_on:
		var h: = maxf((com - hinge).length(), 2.0); var ph: = th + atan2(absf((com - hinge).dot(axis.cross(Vector3.UP))), maxf(com.y - hinge.y, 0.1))
		om += 9.8 / h * 0.75 * sin(maxf(ph, 0.03)) * dt;th += om * dt
		var R: = Basis(axis, th);transform = base * Transform3D(R, hinge - R * hinge)
		if th > 0.42 + 0.12 * G.h(b.id, n0) or age > 7.0:
			hinge_on = false;ang = axis * om * 0.8;vel = base.basis * ((axis * om).cross(R * (com - hinge))) * 0.8
	else:
		vel.y -= 9.8 * dt;vel *= 1.0 - 0.01 * dt; var cw: = transform * com;cw += vel * dt
		var bs: = transform.basis; if ang.length() > 1e-05: bs = Basis((base.basis * ang).normalized(), ang.length() * dt) * bs
		transform = Transform3D(bs.orthonormalized(), Vector3.ZERO);transform.origin = cw - transform.basis * com
	shed -= dt
	if shed <= 0 and vel.length() + absf(om) * 12 > 4.0 and js.size() > 0:
		shed = 0.16; var cs: PackedInt32Array = floors[js[G.rng.randi() % js.size()]]
		for q in 2: var w: = transform * b.cpos(cs[G.rng.randi() % cs.size()]);G.debris.shard_burst(w, vel * 0.7, 5, b._wcol() if q else Color(0.36, 0.345, 0.32, 0), 0.26, 4.0); if q == 0: G.fx.puff(G.fx.PUFF, w, vel * 0.35, 2.2, 7.5, G.rng.randf_range(4, 8), G.fx.DUST * 0.95, 0.5, 0, 0.9, 0.1)
		if n0 > 24 and G.rng.randf() < 0.5: G.debris.spawn(transform * b.cpos(cs[0]), vel * 0.8, 1, b, 1)
	_contacts(dt)
	if floors.is_empty(): _end();return
	_balance(dt)
	if done: return
	if age > 26.0 and G.time > gt: gt = G.time + 0.25;_rest()
func _rest() -> void :
	if supported(): _settle();return
	_crush(js[0], [])
	if floors.is_empty() and not done: _end()
var gt: = 0.0; var slow: = 0.0; var cc: = Vector3.ZERO; var ccn: = 0
func _balance(dt: float) -> void :
	if hinge_on: return
	slow = slow + dt if vel.length() < 1.6 and ccn > 0 else maxf(0.0, slow - dt * 2.0)
	if slow < 0.35: return
	var cw: = transform * com; var lv: = cw - cc / ccn;lv.y = 0; var h: = maxf(cw.y - cc.y / ccn, 1.5); var L: = lv.length()
	if L < 0.8:
		if slow > 1.2: slow = 0.0;_rest()
		return
	var k: = 9.8 / maxf(h + L * 0.5, 3.0) * clampf(L / h, 0.15, 1.0);ang += base.basis.inverse() * (Vector3.UP.cross(lv / L) * k * dt * 1.6);vel += lv / L * k * h * dt * 0.5
func supported() -> bool:
	var n: = 0; var t: = 0; var cw: = transform * com; var c2: = Vector3.ZERO
	for j in js: for q in range(0, floors[j].size(), maxi(1, floors[j].size() / 10)):
		t += 1; var w: = transform * b.cpos(floors[j][q]); var g: float = G.rubble.height(w.x, w.z); var ok: = w.y < g + FH * 1.3
		if not ok: var o: = G.city.building_at(w - Vector3(0, FH * 0.9, 0)) as Building; if o: var c: = o.cell_at(o.inv * (w - Vector3(0, FH * 0.9, 0)));ok = c >= 0 and o.A[c] > 0
		if ok: n += 1;c2 += w
	if n == 0: return false
	c2 /= n;return n * 5 >= t * 2 and Vector2(cw.x - c2.x, cw.z - c2.z).length() < 2.6
func _contacts(dt: float) -> void :
	var hit: = false;cc = Vector3.ZERO;ccn = 0
	for j in js.duplicate():
		if not floors.has(j): continue
		var cells: PackedInt32Array = floors[j]; var cnt: = 0; var below: = []
		var st: = maxi(1, cells.size() / 8)
		var tot: = 0
		for q in range(0, cells.size(), st):
			tot += 1; var l: = b.cpos(cells[q]); var w: = transform * (l - Vector3(0, FH * 0.5, 0)); var w2: = transform * l; if w2.y < w.y: w = w2
			var gy: float = G.rubble.height(w.x, w.z)
			if w.y < gy + 0.15: cnt += 1;cc += w;ccn += 1;continue
			var o: = G.city.building_at(w) as Building
			if o:
				var ol: = o.inv * w; var c: = o.cell_at(ol)
				if c >= 0 and o.A[c]: cnt += 1;cc += w;ccn += 1;below.append([o, c])
		if cnt * 2 >= tot or (cnt > 0 and vel.length() > 14): hit = true;_crush(j, below)
		elif below.size() > 0: _scrape(j, below, dt)
		if not floors.has(j) and vel.length() < 1.0: break
	if hit: still = 0.0
	else: still += dt
var wear: = {}; var shed: = 0.0
func _scrape(j: int, below: Array, dt: float) -> void :
	var a: = axis * om if hinge_on else ang; var sp: = 0.0
	for x in below:
		var w: Vector3 = x[0].transform * x[0].cpos(x[1]); var arm: = w - (base * hinge if hinge_on else transform * com);sp = maxf(sp, ((base.basis * a).cross(arm) + vel).length())
		if x[0].A[x[1]]: x[0].hammer(x[1], dt * (1.2 + sp * 0.55));G.city.add_state(x[0], x[1], 255, 0, 90)
	if G.rng.randf() < dt * 14: var q = below[G.rng.randi() % below.size()]; var w: Vector3 = q[0].transform * q[0].cpos(q[1]);G.fx.dust(w, 1, 5.5, 3.0);G.debris.shard_burst(w, Vector3(0, -2, 0), 8, b._wcol(), 0.22, 5.0);G.debris.spawn(w, Vector3(0, 1, 0), 1, b, 1)
	om *= 1.0 - 0.55 * dt;vel *= 1.0 - 0.8 * dt;ang *= 1.0 - 0.8 * dt;wear[j] = wear.get(j, 0.0) + dt * (0.25 + sp * 0.09)
	if wear[j] > 1.0 and not hinge_on: wear[j] = 0.0;_crush(j, [])
func _crush(j: int, below: Array) -> void :
	var cells: PackedInt32Array = floors[j]; var sp: = vel.length(); var mass: = float(left)

	var e: = mass / float(maxi(cells.size(), 1)) * (0.05 + sp * 0.055)
	var died: = 0
	for x in below:
		if x[0].A[x[1]] and x[0].hammer(x[1], e * G.rng.randf_range(0.6, 1.3)): died += 1
	if below.size() > 0 and died * 2 >= below.size() and G.rng.randf() < 0.62: vel *= 0.84;ang *= 0.96;_dust(cells, 0.7);return
	if below.size() > 0 and sp < 3.0 and floors.size() <= 2 and supported(): _settle();return

	var pr: = maxi(1, cells.size() / 6)
	for q in cells.size():
		var w: = transform * b.cpos(cells[q]); var l: = b.cpos(cells[q]) - com;l.y = 0
		var out: = transform.basis * (l.normalized() * G.rng.randf_range(1.0, 6.0) + Vector3(G.rng.randf_range(-2, 2), G.rng.randf_range(0, 3), G.rng.randf_range(-2, 2))) + vel * 0.18
		if q % pr == 0 or cells.size() < 8: G.debris.spawn(w, out, 1, b, 1)
		G.debris.shard_burst(w, out, 5, b._wcol() if q % 2 else Color(0.36, 0.345, 0.32, 0), 0.24, 5.0)
		G.rubble.add(w + out * 0.35, G.rng.randf_range(9.0, 13.0))
	_dust(cells, 1.0);crushed += 1
	for q in clampi(cells.size() / 3, 1, 6): var c_: = cells[G.rng.randi() % cells.size()]; var l_: = b.cpos(c_) - com;l_.y = 0; var o_: = (transform.basis * l_).normalized();o_.y *= 0.2;G.fx.jet(transform * b.cpos(c_) + o_ * 2.0, o_, clampf(0.6 + sp * 0.04, 0.6, 1.4))
	if G.rng.randf() < 0.3: G.fx.sparks(transform * b.cpos(cells[0]), vel * 0.3, 24, 8.0, 0.9, 0.02, 2, 0.8)
	if crushed == 1 and n0 > 14: G.fx.surge(transform * com, sqrt(float(cells.size())) * 1.8 + 2.0, clampf(n0 / 90.0, 0.35, 1.4))
	G.fx.add_haze(transform * com, cells.size() * 0.014)
	if fm.has(j): fm[j].queue_free();fm.erase(j)
	left -= cells.size();floors.erase(j);js.erase(j)
	vel *= 0.7 if floors.size() > 3 else 0.55;ang *= 0.9
	if snd_t < age: snd_t = age + 0.32;G.snd.at("debris%d" % (crushed % 2), transform * com, 2.0, G.rng.randf_range(0.55, 0.8));G.city.shake_at(transform * com, clampf(cells.size() / 40.0, 0.05, 0.5))
	if floors.size() > 0 and floors.size() <= (1 if b.ny < 8 else 2) and vel.length() < 4.5 and supported(): _settle()
func _dust(cells: PackedInt32Array, k: float) -> void :
	var m: = clampi(int(cells.size() / 3.0 * k), 1, 7)
	for q in m:
		var c: = cells[G.rng.randi() % cells.size()]; var w: = transform * b.cpos(c); var l: = transform.basis * (b.cpos(c) - com);l.y = 0;l = l.normalized() if l.length() > 0.1 else Vector3.RIGHT
		w.y = maxf(w.y, 1.5);G.fx.collapse_dust(w + l * 3, l * G.rng.randf_range(5, 13) * k, crushed)
func _settle() -> void :

	var gy: float = 0.0
	for j in js: for c in floors[j]:
		var w: = transform * b.cpos(c);G.rubble.add(w, 2.0)
		if G.rng.randf() < 0.3: G.debris.spawn(w + Vector3(0, 1, 0), Vector3(G.rng.randf_range(-2, 2), 1, G.rng.randf_range(-2, 2)), 1, b, 1)
	_dust(floors[js[0]], 0.8);done = true;G.city.wrecks.append(self);G.city.falling.erase(self)
func _end() -> void : done = true;G.city.falling.erase(self);queue_free()
