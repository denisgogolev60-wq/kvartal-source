class_name City extends Node3D
var m_fac: ShaderMaterial; var m_glass: ShaderMaterial; var m_far: ShaderMaterial; var m_ground: ShaderMaterial; var m_prop: ShaderMaterial; var m_tree: ShaderMaterial; var m_treef: ShaderMaterial; var m_car: ShaderMaterial; var m_craft: ShaderMaterial; var crafts: = {}; var m_grass: ShaderMaterial; var grass: MultiMeshInstance3D; var m_shard: ShaderMaterial; var m_plain: ShaderMaterial
var meshes: = {}; var blds: Array[Building] = []; var falling: Array = []; var wrecks: Array = []; var burning: Array = []; var layout: = {}
const ST: = 512
var st: = PackedByteArray(); var st_img: Image; var st_tex: ImageTexture; var st_dirty: = false
var sc: = PackedByteArray(); var sc_img: Image; var sc_tex: ImageTexture; var sc_dirty: = false
var tasks: = []; var inbox: = []; var mtx: = Mutex.new(); var waves: = []; var blast_n: = 0
var cars: = []; var trees: = []; var stat_collapsed: = 0; var stat_glass: = 0; var stat_hits: = 0; var lodt: = 0.0
var sun: DirectionalLight3D; var env: WorldEnvironment; var tod: = 0
const CARC: = [[0.62, 0.62, 0.61], [0.1, 0.1, 0.11], [0.34, 0.35, 0.36], [0.7, 0.7, 0.68], [0.28, 0.045, 0.04], [0.06, 0.1, 0.2], [0.2, 0.24, 0.2], [0.42, 0.38, 0.3], [0.12, 0.19, 0.16], [0.3, 0.32, 0.36], [0.38, 0.26, 0.1], [0.16, 0.05, 0.06]]
const TOD: = [
	{"n": "День", "sky": "day", "dir": Vector3( - 0.4, 0.74, 0.55), "sun": Color(1, 0.945, 0.85), "se": 1.45, "amb": 1.0, "sky_e": 1.4, "fog": Color(0.5, 0.55, 0.63), "fd": 0.00055, "gs": Vector3(1.05, 0.98, 0.86), "ga": Vector3(0.46, 0.52, 0.6), "night": 0.0}, 
	{"n": "Пасмурно", "sky": "overcast", "dir": Vector3(0.18, 0.8, 0.57), "sun": Color(0.92, 0.95, 1), "se": 0.42, "amb": 1.15, "sky_e": 0.75, "fog": Color(0.575, 0.575, 0.57), "fd": 0.0011, "gs": Vector3(0.34, 0.35, 0.36), "ga": Vector3(0.62, 0.63, 0.64), "night": 0.0}, 
	{"n": "Закат", "sky": "sunset", "dir": Vector3( - 0.6, 0.17, 0.78), "sun": Color(1, 0.62, 0.34), "se": 1.35, "amb": 0.72, "sky_e": 0.8, "fog": Color(0.6, 0.5, 0.5), "fd": 0.00085, "gs": Vector3(1.05, 0.6, 0.34), "ga": Vector3(0.36, 0.34, 0.42), "night": 0.25}, 
	{"n": "Утро", "sky": "dawn", "dir": Vector3( - 0.56, 0.42, 0.72), "sun": Color(1, 0.9, 0.78), "se": 0.85, "amb": 1, "sky_e": 0.8, "fog": Color(0.66, 0.675, 0.7), "fd": 0.0021, "gs": Vector3(0.62, 0.56, 0.48), "ga": Vector3(0.52, 0.55, 0.6), "night": 0.0}, 
	{"n": "Ночь", "sky": "overcast", "dir": Vector3(0.3, 0.6, -0.5), "sun": Color(0.55, 0.65, 0.95), "se": 0.12, "amb": 0.22, "sky_e": 0.04, "fog": Color(0.03, 0.04, 0.07), "fd": 0.0008, "gs": Vector3(0.07, 0.09, 0.15), "ga": Vector3(0.07, 0.08, 0.12), "night": 1.0}]
func _sm(p: String) -> ShaderMaterial: var m: = ShaderMaterial.new();m.shader = load("res://shaders/%s.gdshader" % p);return m
func build(progress: Callable) -> void :
	Mesher.init_cache()
	st.resize(ST * ST * 4);sc.resize(1024 * 1024 * 2);st_img = Image.create_from_data(ST, ST, false, Image.FORMAT_RGBA8, st);st_tex = ImageTexture.create_from_image(st_img);sc_img = Image.create_from_data(1024, 1024, false, Image.FORMAT_RG8, sc);sc_tex = ImageTexture.create_from_image(sc_img)
	var fa = load("res://assets/tex/fac_a.png"); var fn = load("res://assets/tex/fac_n.png"); var nz = load("res://assets/tex/noise.png")
	m_fac = _sm("facade");m_glass = _sm("glass");m_far = _sm("far");m_ground = _sm("ground");m_prop = _sm("prop");m_tree = _sm("tree");m_shard = _sm("shard");m_plain = _sm("prop");m_plain.set_shader_parameter("use_custom", false);m_plain.set_shader_parameter("dirt", 0.2);m_craft = _sm("craft")
	for m in [m_fac, m_glass, m_far]: m.set_shader_parameter("tex_a", fa);m.set_shader_parameter("tex_n", fn);m.set_shader_parameter("noise_t", nz);m.set_shader_parameter("state_t", st_tex);m.set_shader_parameter("state_l", st_tex)
	m_ground.set_shader_parameter("tex_a", load("res://assets/tex/gnd_a.png"));m_ground.set_shader_parameter("tex_n", load("res://assets/tex/gnd_n.png"));m_ground.set_shader_parameter("noise_t", nz);m_ground.set_shader_parameter("sdf_t", load("res://assets/tex/ground_sdf.png"));m_ground.set_shader_parameter("scorch_t", sc_tex)
	m_prop.set_shader_parameter("noise_t", nz);m_plain.set_shader_parameter("noise_t", nz);m_craft.set_shader_parameter("noise_t", nz);m_tree.set_shader_parameter("tex", load("res://assets/tex/tree.png"));m_tree.set_shader_parameter("tex_n", load("res://assets/tex/tree_n.png"));m_treef = _sm("tree_far");m_treef.set_shader_parameter("tex", load("res://assets/tex/tree_i.png"));m_treef.set_shader_parameter("tex_n", load("res://assets/tex/tree_in.png"))
	for f in ["ac", "dish", "lamp", "pole", "swing", "slide", "bench", "dumpster", "busstop", "garage", "fence", "stall", "wagon", "tram", "s_cooling", "s_tank", "s_trafo", "s_clock", "s_wtower", "s_fountain", "s_gas"]: meshes[f] = G.load_msh("res://assets/models/%s.msh" % f)
	for f in ["linden", "maple", "poplar", "birch", "spruce"]: meshes["tree_" + f] = G.load_msh("res://assets/models/tree_%s.mshuv" % f);meshes["tree_" + f + "_l"] = G.load_msh("res://assets/models/tree_%s_l.mshuv" % f);meshes["tree_" + f + "_x"] = G.load_msh("res://assets/models/tree_%s_x.mshuv" % f);meshes["tree_" + f + "_s"] = G.load_msh("res://assets/models/tree_%s_s.mshuv" % f)
	for f in ["sedan", "hatch", "suv", "van"]: for l in ["", "_l", "_x"]: meshes["car_" + f + l] = G.load_msh("res://assets/models/car_%s%s.mshuv" % [f, l])
	m_car = _sm("car");m_car.set_shader_parameter("tex", load("res://assets/tex/cars.png"));m_car.set_shader_parameter("noise_t", nz)
	meshes["bush"] = G.load_msh("res://assets/models/bush.mshuv")
	layout = JSON.parse_string(FileAccess.get_file_as_string("res://assets/city.json"))
	m_water = _sm("water");m_water.set_shader_parameter("noise_t", nz)
	for m in [m_ground, m_grass]: if m: m.set_shader_parameter("city_size", HALF * 2)
	if G.main.cfg.map != "":
		big = BigCity.new() if G.main.cfg.map == G.main.BIG else null;umap = big if big else UMap.new();add_child(umap)
		if await umap.build(G.main.map_path(G.main.cfg.map), progress): layout = {"props": [], "buildings": [], "structs": [], "bridges": [], "wires": [], "strips": [], "roads": [], "rails": []};alt0 = umap.alt0
		else: umap.queue_free();umap = null;big = null;G.main.map_failed()
	var br_n: Array = [4, 5, 4, 6, 3];for i in layout.bridges.size(): for k in int({"beam": 4, "arch": 5, "cable": 6, "truss": 3}[layout.bridges[i].t]): var bn: = "br%d_%d" % [i, k];meshes[bn] = G.load_msh("res://assets/models/%s.msh" % bn)
	for i in layout.bridges.size(): meshes["br%d_p" % i] = G.load_msh("res://assets/models/br%d_p.msh" % i)
	if big: pass
	elif umap: _horizon()
	else: _ground();_roads();_props();progress.call(0.4)
	_grass(); await get_tree().process_frame
	var cx: = 0; var cy: = 0; var rh: = 0; var i: = 0
	for d in layout.buildings:
		var w: int = int(d.nx) * int(d.nz); var h: int = d.ny
		if cx + w > ST: cx = 0;cy += rh;rh = 0
		for k in ["nx", "ny", "nz", "tint"]: if d.has(k): d[k] = int(d[k])
		var b: = Building.new();add_child(b);b.setup(d, i, Vector2i(cx, cy));blds.append(b);cx += w;rh = maxi(rh, h);i += 1
		if i % 12 == 0: progress.call(0.4 + 0.6 * i / layout.buildings.size()); await get_tree().process_frame
	if cy + rh >= ST - 1: push_error("state map is full")
	_batches();for d in layout.structs: var x: = Struct.new();add_child(x);x.setup(d);structs.append(x)
	for k in layout.bridges.size(): var x: = Struct.new();add_child(x);x.setup_bridge(layout.bridges[k], k);structs.append(x)
	var o: = ((ST - 1) * ST + 510) * 4;for q in 8: st[o + q] = 0
	st[o + 3] = 95;st_dirty = true
	sun = DirectionalLight3D.new();add_child(sun);env = WorldEnvironment.new();env.environment = Environment.new();add_child(env);sun.visible = false
var mparts: = {}
func mdl(n: String) -> ArrayMesh:
	if mparts.has(n): return meshes[n]
	var m: ArrayMesh = load("res://assets/models/%s.res" % n);meshes[n] = m;mparts[n] = m.get_meta("parts", []);return m
func craft(n: String) -> ShaderMaterial:
	if not crafts.has(n): var m: ShaderMaterial = m_craft.duplicate();m.set_shader_parameter("span", maxf(mdl(n).get_aabb().size.z, 0.3));m.set_shader_parameter("dust", 1.0 if n.begins_with("t_") or n.begins_with("l_") else 0.0);crafts[n] = m
	return crafts[n]
func model(n: String, mat: ShaderMaterial = null) -> MeshInstance3D:
	var b: = MeshInstance3D.new();b.mesh = mdl(n); if mat == null: mat = craft(n)
	b.material_override = mat
	for q in mparts[n]: var c: = MeshInstance3D.new();c.mesh = q[1];c.material_override = mat;c.position = q[2];c.name = q[0];c.set_meta("ax", q[3].normalized());c.set_meta("an", q[4]);b.add_child(c)
	return b
func quality() -> void :
	sun.visible = not G.off.has("sun");sun.shadow_enabled = not G.off.has("shadow");sun.directional_shadow_max_distance = G.q("shadow");sun.directional_shadow_mode = DirectionalLight3D.SHADOW_ORTHOGONAL if G.q("splits") == 0 else DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS;sun.directional_shadow_split_1 = 0.22;sun.shadow_bias = 0.04;sun.shadow_normal_bias = 0.9;sun.shadow_blur = 1.2
	get_viewport().scaling_3d_scale = G.q("scale")
	if big: big.quality()
	if umap: for t in umap.T: if t.big: t.big.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.q("bshadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for b in blds: for m in b.near: if m: m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if G.q("bshadow") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for b in blds: b._vis()
	_grass_q()
	if G.cam: lod_all()
func set_tod(i: int) -> void :
	tod = i; var t: Dictionary = TOD[i]; var e: = env.environment; var sk: = Sky.new(); var pm: = PanoramaSkyMaterial.new();pm.panorama = load("res://assets/sky/%s.hdr" % t.sky);pm.energy_multiplier = t.sky_e;sk.sky_material = pm;sk.radiance_size = Sky.RADIANCE_SIZE_128;e.background_mode = Environment.BG_SKY;e.sky = sk
	if G.off.has("sky"): e.sky = null;e.background_mode = Environment.BG_COLOR;e.background_color = t.fog
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR;e.ambient_light_color = Color(t.ga.x, t.ga.y, t.ga.z).lerp(Color(0.58, 0.56, 0.52), 0.6);e.ambient_light_energy = t.amb;e.ambient_light_sky_contribution = 0.0 if G.off.has("sky") else 0.5;e.reflected_light_source = Environment.REFLECTION_SOURCE_DISABLED if G.off.has("sky") else Environment.REFLECTION_SOURCE_SKY;e.tonemap_mode = Environment.TONE_MAPPER_FILMIC;e.tonemap_white = 3.2;e.tonemap_exposure = 1.12
	e.fog_enabled = true;e.fog_light_color = t.fog;e.fog_light_energy = 1.0;e.fog_density = t.fd * (0.62 if big else 1.0);e.fog_aerial_perspective = 0.8;e.fog_sky_affect = 0.12;e.fog_sun_scatter = 0.08
	var d: Vector3 = t.dir.normalized();sun.look_at_from_position(d, Vector3.ZERO, Vector3.UP);sun.light_color = t.sun;sun.light_energy = t.se;G.night = t.night
	var R: = RenderingServer;R.global_shader_parameter_set("g_sun_dir", d);R.global_shader_parameter_set("g_sun_col", t.gs);R.global_shader_parameter_set("g_amb", t.ga);R.global_shader_parameter_set("g_fog", Vector4(t.fog.r, t.fog.g, t.fog.b, t.fd));R.global_shader_parameter_set("g_night", t.night)
var hor: = []
var big: BigCity = null; var umap: UMap = null; var alt0: = 0.0
var m_water: ShaderMaterial; var structs: Array = []; var hide_img: Image; var hide_tex: ImageTexture; var hide_dirty: = false; var batches: = []

func rdist(x: float, z: float) -> float:
	var v: Dictionary = layout.river; var f: = clampf((x - v.x0) / v.dx, 0, v.c.size() - 1.001); var i: = int(f);f -= i
	return lerpf(v.h[i], v.h[i + 1], f) - absf(z - lerpf(v.c[i], v.c[i + 1], f))
func gy(x: float, z: float) -> float:
	if umap: return umap.h(x, z)
	if z < 395 or z > 565: return 0.0
	var d: = rdist(x, z); if d <= 0: return 0.0
	var y: = -7.0 * smoothstep(0.0, 17.0, d); var I: Array = layout.river.isl; var q: = Vector2((x - I[0]) / I[2], (z - I[1]) / I[3]).length()
	return maxf(y, -7.0 + 4.6 * smoothstep(1.35, 0.8, q))
func is_water(x: float, z: float) -> bool: return big.water(x, z) if big else umap == null and z > 395 and z < 565 and gy(x, z) < WATER - 0.05
func ghw(x: float, z: float) -> float: return big.ghw(x, z) if big else umap.h(x, z) if umap else maxf(gy(x, z), WATER) if z > 395 and z < 565 else 0.0
func _ground() -> void :
	var X: = [-45000.0, -9000.0, -3200.0]; var x: = -1600.0
	while x <= 1600: X.append(x);x += 8.0
	X += [3200.0, 9000.0, 45000.0]; var F: = [0.0, 1.5, 3.0, 5.0, 7.0, 9.0, 11.0, 13.0, 15.0, 17.0]; var NZ: = [-45000.0, -9000.0, -2500.0, -1000.0, -300.0, 100.0, 360.0]
	var v: = PackedVector3Array(); var n: = PackedVector3Array(); var wv: = PackedVector3Array(); var wu: = PackedVector2Array(); var rows: = 0; var riv: Dictionary = layout.river
	for px in X:
		var f: = clampf((px - riv.x0) / riv.dx, 0, riv.c.size() - 1.001); var i: = int(f);f -= i; var c: float = lerpf(riv.c[i], riv.c[i + 1], f); var hw: float = lerpf(riv.h[i], riv.h[i + 1], f); var Z: = NZ.duplicate()
		for q in F: Z.append(c - hw + q)
		for q in range(1, 12): Z.append(lerpf(c - hw + 17, c + hw - 17, q / 12.0))
		for q in range(F.size() - 1, -1, -1): Z.append(c + hw - F[q])
		Z += [600.0, 900.0, 1600.0, 5000.0, 45000.0];rows = Z.size()
		for z in Z: v.append(Vector3(px, gy(px, z) if absf(px) <= 1600 else (-7.0 * smoothstep(0.0, 17.0, hw - absf(z - c))), z));n.append(Vector3(gy(px - 0.5, z) - gy(px + 0.5, z), 1, gy(px, z - 0.5) - gy(px, z + 0.5)).normalized())
		for q in 7: var t: = q / 6.0;wv.append(Vector3(px, WATER, lerpf(c - hw + 10.5, c + hw - 10.5, t)));wu.append(Vector2(minf(t, 1 - t) * (2 * hw - 21), px))
	var ix: = PackedInt32Array(); var wi: = PackedInt32Array(); var cv: = PackedVector3Array()
	for i in X.size() - 1:
		for j in rows - 1:
			var a: = i * rows + j;ix.append_array([a, a + rows, a + rows + 1, a, a + rows + 1, a + 1])
			if absf(X[i]) < 1000 and absf(X[i + 1]) < 1000 and j >= NZ.size() - 1 and j <= rows - 6: for q in [a, a + rows, a + rows + 1, a, a + rows + 1, a + 1]: cv.append(v[q])
		for j in 6: var a: = i * 7 + j;wi.append_array([a, a + 7, a + 8, a, a + 8, a + 1])
	for q in [[v, n, null, ix, m_ground], [wv, null, wu, wi, m_water]]:
		var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = q[0];A[Mesh.ARRAY_INDEX] = q[3]
		if q[1] != null: A[1] = q[1]
		else: var un: = PackedVector3Array();un.resize(q[0].size());un.fill(Vector3.UP);A[1] = un;A[Mesh.ARRAY_TEX_UV] = q[2]
		var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A); var g: = MeshInstance3D.new();g.mesh = m;g.material_override = q[4];g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(g)
	var b: = StaticBody3D.new();b.collision_mask = 0;add_child(b)
	for q in [[Vector3(0, -10, -800), Vector3(3200, 20, 2310)], [Vector3(0, -10, 1160), Vector3(3200, 20, 1190)], [Vector3(0, -17.5, 460), Vector3(3200, 20, 400)]]: var cs: = CollisionShape3D.new(); var bx: = BoxShape3D.new();bx.size = q[1];cs.shape = bx;cs.position = q[0];b.add_child(cs)
	var tc: = CollisionShape3D.new(); var tm: = ConcavePolygonShape3D.new();tm.backface_collision = true;tm.set_faces(cv);tc.shape = tm;b.add_child(tc)
	_horizon()
func _horizon() -> void :
	for q in [[1420.0, 70.0, 0.5, 3.0], [2300.0, 105.0, 0.74, 17.0]]:
		var cy: = CylinderMesh.new();cy.top_radius = q[0];cy.bottom_radius = q[0];cy.height = q[1];cy.cap_top = false;cy.cap_bottom = false;cy.radial_segments = 64;cy.rings = 1; var h: = MeshInstance3D.new();h.mesh = cy;h.position.y = q[1] / 2 - 1; var m: = _sm("horizon");m.set_shader_parameter("haze", q[2]);m.set_shader_parameter("seed", q[3]);m.set_shader_parameter("hh", q[1]);h.material_override = m;hor.append(h);h.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(h)
func _roads() -> void :
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var y: = 0.035
	var strip: = func(x0: float, z0: float, x1: float, z1: float, w: float, h: float, c: Color):
		var d: = Vector3(x1 - x0, 0, z1 - z0).normalized(); var n: = Vector3( - d.z, 0, d.x) * w * 0.5; var a: = Vector3(x0, h, z0); var b: = Vector3(x1, h, z1)
		for p in [a - n, b - n, b + n, a - n, b + n, a + n]: s.set_normal(Vector3.UP);s.set_color(c);s.add_vertex(p)
	for q in layout.strips: strip.call(q[0], q[1], q[2], q[3], q[4], y, Color(0.52, 0.52, 0.5, 0.05))
	for a in [-3.3, -1.8, 1.2, 2.7]: strip.call( - EDGE, -130 + a, EDGE, -130 + a, 0.075, y + 0.012, Color(0.3, 0.29, 0.28, 0.7))
	for q in layout.rails:
		for sg in [[q[1], 444.0 - 26 * 0.0], [444.0, q[2]]]:
			var z0: float = sg[0]; var z1: float = sg[1]; var rb: Dictionary = layout.bridges[4]; if z1 == 444.0: z1 = rb.z0
			else: z0 = rb.z1
			for e in [ - 0.76, 0.76]: for w in [[0.07, 0.2, Color(0.34, 0.25, 0.2, 0.5)], [0.16, 0.06, Color(0.2, 0.14, 0.11, 0.1)]]: strip.call(q[0] + e, z0, q[0] + e, z1, w[0], w[1], w[2])
			var z: = z0;while z < z1: strip.call(q[0] - 1.3, z, q[0] + 1.3, z, 0.25, 0.05, Color(0.22, 0.21, 0.19, 0.03));z += 0.62
	var mi: = MeshInstance3D.new();mi.mesh = s.commit();mi.material_override = m_plain;mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(mi)

	var ws: = SurfaceTool.new();ws.begin(Mesh.PRIMITIVE_LINES)
	for q in layout.wires:
		for x in [ - 0.75, - 0.35, 0.35, 0.75]:
			var a: = Vector3(q[0] + x, 8.72, q[1]); var b: = Vector3(q[2] + x, 8.72, q[3])
			for i in 8: for t in [i / 8.0, (i + 1) / 8.0]: ws.set_normal(Vector3.UP);ws.set_color(Color(0.03, 0.03, 0.03, 0.1));ws.add_vertex(a.lerp(b, t) - Vector3(0, 3.2 * t * (1 - t), 0))
	var wm: = MeshInstance3D.new();wm.mesh = ws.commit();wm.material_override = m_plain;wm.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(wm)
func _sandbox() -> ArrayMesh:
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bx: = func(c: Vector3, z: Vector3, col: Color):
		var bm: = BoxMesh.new();bm.size = z; var a: = bm.get_mesh_arrays();for i in a[Mesh.ARRAY_INDEX]: s.set_color(col);s.set_normal(a[1][i]);s.add_vertex(a[0][i] + c)
	bx.call(Vector3(0, 0.05, 0), Vector3(2.8, 0.1, 2.8), Color(0.42, 0.35, 0.24, 0));for q in [[Vector3(0, 0.15, 1.45), Vector3(3, 0.3, 0.12)], [Vector3(0, 0.15, -1.45), Vector3(3, 0.3, 0.12)], [Vector3(1.45, 0.15, 0), Vector3(0.12, 0.3, 2.8)], [Vector3(-1.45, 0.15, 0), Vector3(0.12, 0.3, 2.8)]]: bx.call(q[0], q[1], Color(0.16, 0.28, 0.33, 0.2))
	return s.commit()
const CH: = 128.0;const HALF: = 768.0;const EDGE: = 756.0;const WATER: = -5.2
func _grass() -> void :
	m_grass = _sm("biggrass" if big else "grass");m_grass.set_shader_parameter("tex", load("res://assets/tex/grass.png"))
	for k in ["noise_t", "sdf_t", "scorch_t"]: m_grass.set_shader_parameter(k, m_ground.get_shader_parameter(k))
	grass = MultiMeshInstance3D.new();grass.material_override = m_grass;grass.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;grass.custom_aabb = AABB(Vector3(-800, -9, -800), Vector3(1600, 12, 1600)) if not big else AABB(Vector3(-9300, -60, -7000), Vector3(18600, 320, 14000));add_child(grass)
	if big: m_grass.set_shader_parameter("soil", big.m_grd.get_shader_parameter("soil"));m_grass.set_shader_parameter("hm", big.hmtex);m_grass.set_shader_parameter("win", big.win)
func _grass_q() -> void :
	var n: int = 0 if (umap and not big) or G.off.has("grass") else G.q("grass");grass.visible = n > 0; if n == 0: grass.multimesh = null;return
	var S: float = G.q("grass_r");m_grass.set_shader_parameter("span", S); var r: = RandomNumberGenerator.new();r.seed = 5
	var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES)
	for a in [0.0, 1.75]:
		var d: = Vector3(cos(a), 0, sin(a)) * 0.27; var o: = Vector3( - d.z, 0, d.x) * 0.12
		for q in [[-1, 0], [1, 0], [1, 1], [-1, 0], [1, 1], [-1, 1]]: s.set_uv(Vector2(q[0] * 0.5 + 0.5, 1 - q[1]));s.set_normal(Vector3.UP);s.add_vertex(d * q[0] + o + Vector3(0, q[1] * 0.56, 0))
	var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_custom_data = true;mm.mesh = s.commit();mm.instance_count = n
	for i in n: mm.set_instance_transform(i, Transform3D(Basis(Vector3.UP, r.randf() * TAU), Vector3(r.randf() * S, 0, r.randf() * S)));mm.set_instance_custom_data(i, Color(r.randf(), r.randf(), r.randf(), r.randf()))
	grass.multimesh = mm
func _props() -> void :
	meshes["sandbox"] = _sandbox(); var B: = {}
	for p in layout.props: var k: = [p[0], int(floor(p[1] / CH)), int(floor(p[2] / CH))]; if not B.has(k): B[k] = []
	for p in layout.props: B[[p[0], int(floor(p[1] / CH)), int(floor(p[2] / CH))]].append(p)
	for k in B:
		var L: Array = B[k]; var t: String = k[0]
		if t.begins_with("tree") or t.begins_with("car"): _group_add(t, L, k);continue
		_chunk(t, L, k)
	for t in groups: _group_make(t)

var groups: = {}; var gkeys: = []; var gi: = 0
func _group_add(t: String, L: Array, k: Array) -> void :
	if not groups.has(t): groups[t] = {"dirt": true, "cp": Vector3.INF, "fw": Vector3.ZERO, "it": [], "lv": [], "car": t.begins_with("car")}
	var g: Dictionary = groups[t]; var its: = []
	for p in L:
		var x: = Transform3D(Basis(Vector3.UP, p[3]).scaled(Vector3.ONE * p[4]), Vector3(p[1], gy(p[1], p[2]), p[2])); var q: = Color(0, 0, 0, 0)
		if g.car: var cc = CARC[int(p[5]) % 12];q = Color(cc[0], cc[1], cc[2], 0)
		var it: = {"p": Vector3(p[1], 0, p[2]), "x": x, "x0": x, "b": PackedFloat32Array()}
		if g.car: it.merge({"c": q, "d": 0.0, "al": -1.0});cars.append(it)
		_enc(it, x, q);it.g = g;its.append(it);g.it.append(it)
	if not g.car: trees.append({"c": Vector3((k[1] + 0.5) * CH, 0, (k[2] + 0.5) * CH), "L": L, "it": its})
func _enc(it: Dictionary, x: Transform3D, q: Color) -> void :
	if it.has("g"): it.g.dirt = true
	var b: = x.basis;it.q = q;it.b = PackedFloat32Array([b.x.x, b.y.x, b.z.x, x.origin.x, b.x.y, b.y.y, b.z.y, x.origin.y, b.x.z, b.y.z, b.z.z, x.origin.z, 1, 1, 1, 1, q.r, q.g, q.b, q.a])
var iid: = 0
func mk_item(x: Transform3D, q: Color, t: String) -> Dictionary:
	iid += 1; var g: Dictionary = groups[t]; var it: = {"id": iid, "p": x.origin, "x": x, "x0": x, "b": PackedFloat32Array()}
	if g.car: it.merge({"c": q, "d": 0.0, "al": -1.0})
	_enc(it, x, q);it.g = g;return it
func _group_make(t: String, cap: = 0) -> void :
	var g: Dictionary = groups[t];gkeys.append(t)
	for e in (["", "_l", "_x", "_x!"] if g.car else ["", "_l", "_x", "_s!"]):
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.use_custom_data = true;mm.mesh = meshes[t + e.trim_suffix("!")];mm.instance_count = maxi(cap, g.it.size());mm.visible_instance_count = 0
		var mi: = MultiMeshInstance3D.new();mi.multimesh = mm;mi.material_override = m_car if g.car else (m_treef if e == "_x" else m_tree);mi.custom_aabb = AABB(Vector3(-800, -8, -800), Vector3(1600, 36, 1600));mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY if e.ends_with("!") else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;add_child(mi);g.lv.append([mm, mi, PackedFloat32Array()])
func _group_sort(t: String) -> void :
	var g: Dictionary = groups[t]; var cp: Vector3 = G.cam.global_position; var fw: Vector3 = - G.cam.global_basis.z; var ap: bool = G.cam.mode == "map"
	if not g.dirt and cp.distance_squared_to(g.cp) < 1.0 and fw.dot(g.fw) > 0.997 and g.get("fv", 0.0) == snappedf(G.cam.fov, 4.0) and g.get("ap", false) == ap: return
	g.dirt = false;g.cp = cp;g.fw = fw;g.fv = snappedf(G.cam.fov, 4.0);g.ap = ap
	var zf: = clampf(60.0 / G.cam.fov, 1.0, 3.0); var n0: float = G.q("tree_near") * zf * (0.75 if g.car else 1.0); var n1: float = n0 * 1.9; var sh: float = G.q("shadow") + 12.0; if ap: n0 = -1.0;n1 = -1.0
	n0 *= n0;n1 *= n1 if n1 > 0 else -1.0;sh *= sh
	var A: = PackedFloat32Array(); var B: = PackedFloat32Array(); var C: = PackedFloat32Array(); var S: = PackedFloat32Array(); var hasS: bool = not G.off.has("shadow")
	for it in g.it:
		var v: Vector3 = it.x.origin - cp; var d: = v.length_squared()
		if hasS and d < sh: S.append_array(it.b)
		if not ap and d > 324.0 and v.dot(fw) < -9.0: continue
		if d < n0: A.append_array(it.b)
		elif d < n1: B.append_array(it.b)
		else: C.append_array(it.b)
	var i: = 0
	for a in [A, B, C, S]:
		var l: Array = g.lv[i];i += 1
		if a == l[2]: continue
		l[2] = a; var n: int = mini(a.size() / 20, l[0].instance_count);l[1].visible = n > 0
		if n > 0: var f: PackedFloat32Array = a.duplicate();f.resize(l[0].instance_count * 20);l[0].buffer = f;l[0].visible_instance_count = n
func lod_all() -> void : for t in gkeys: groups[t].dirt = true;_group_sort(t)
func _chunk(t: String, L: Array, k: Array) -> void :
	var tree: = t.begins_with("tree") or t == "bush"; var c: = Vector3((k[1] + 0.5) * CH, 0, (k[2] + 0.5) * CH)
	var car: = t.begins_with("car"); var set_: = []; var mis: = []
	for lod in 1:
		var mm: = MultiMesh.new();mm.transform_format = MultiMesh.TRANSFORM_3D;mm.use_colors = true;mm.use_custom_data = true;mm.mesh = meshes[t + ["", "_l", "_x"][lod]];mm.instance_count = L.size()
		var mi: = MultiMeshInstance3D.new();mi.multimesh = mm;mi.material_override = m_tree if tree else (m_car if car else m_prop);mi.position = c;add_child(mi)
		for i in L.size():
			var p: Array = L[i]; var y: = gy(p[1], p[2]); var x: = Transform3D(Basis(Vector3.UP, p[3]).scaled(Vector3.ONE * p[4]), Vector3(p[1], y, p[2]) - c);mm.set_instance_transform(i, x); var cc = CARC[int(p[5]) % 12];mm.set_instance_custom_data(i, Color(cc[0], cc[1], cc[2], 0));mm.set_instance_color(i, Color.WHITE)
		mi.visibility_range_begin_margin = 8;mi.visibility_range_end_margin = 8
		set_.append(mm);mis.append(mi)
		if not car and not tree and not t in ["garage", "sandbox", "wagon", "tram"]:
			var X: = [];for i in L.size(): X.append(mm.get_instance_transform(i))
			statics.append({"mm": mm, "c": c, "n": L.size(), "x": X, "down": {}, "tall": t in ["lamp", "pole"]})
		if car or t.begins_with("tree"): mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		elif t in ["wagon", "tram"]: mi.visibility_range_end = 900
		elif t != "garage": mi.visibility_range_end = 150 if t == "fence" else 300
		if t in ["bench", "bush", "dumpster", "pole", "swing", "slide", "sandbox"]: mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON if t in ["swing", "slide", "dumpster"] else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

func hide_far(id: int, on: bool) -> void :
	if hide_img == null: return
	var c: = Color(1 if on else 0, 0, 0); if hide_img.get_pixel(id % 64, id / 64).r != c.r: hide_img.set_pixel(id % 64, id / 64, c);hide_dirty = true
func _batches() -> void :
	hide_img = Image.create(64, 32, false, Image.FORMAT_R8);hide_tex = ImageTexture.create_from_image(hide_img)
	for m in [m_fac, m_far]: m.set_shader_parameter("hide_t", hide_tex)
	var B: = {}
	for b in blds: var k: = Vector2i(floori(b.center.x / 256), floori(b.center.z / 256)); if not B.has(k): B[k] = []
	for b in blds: B[Vector2i(floori(b.center.x / 256), floori(b.center.z / 256))].append(b)
	for k in B:
		var O: = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedVector2Array(), PackedColorArray()]; var F: = [PackedVector3Array(), PackedVector3Array(), PackedVector2Array(), PackedVector2Array(), PackedColorArray()]
		for b in B[k]:
			var o: = Mesher.Buf.new(); var f: = Mesher.Buf.new();Mesher.build_far(b, b.A, b.WL, o, f, true); var rt: = Transform3D(b.transform.basis, Vector3.ZERO)
			for q in [[O, o], [F, f]]:
				q[0][0].append_array(b.transform * q[1].v);q[0][1].append_array(rt * q[1].n);q[0][2].append_array(q[1].uv); var uu: PackedVector2Array = q[1].u2.duplicate();for i in uu.size(): uu[i].x += 1024.0 * (b.id + 1)
				q[0][3].append_array(uu);q[0][4].append_array(q[1].c)
		var m: = ArrayMesh.new()
		for q in [[O, m_fac], [F, m_far]]:
			var A: = [];A.resize(Mesh.ARRAY_MAX);A[0] = q[0][0];A[1] = q[0][1];A[Mesh.ARRAY_TEX_UV] = q[0][2];A[Mesh.ARRAY_TEX_UV2] = q[0][3];A[Mesh.ARRAY_COLOR] = q[0][4];A[Mesh.ARRAY_INDEX] = Mesher.idx.slice(0, q[0][0].size() / 4 * 6)
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, A);m.surface_set_material(m.get_surface_count() - 1, q[1])
		var mi: = MeshInstance3D.new();mi.mesh = m;mi.lod_bias = 100;add_child(mi);batches.append(mi)
func blackout(p: Vector3, r: float) -> void :
	for b in blds: if b.center.distance_to(p) < r: for c in b.n: set_power(b, c, 0 if b.A[c] else 0)

func set_state(b: Building, c: int, r: int, g: int, bl: int, a: int) -> void : var o: = ((b.oy + c / b.nf) * ST + b.ox + c % b.nf) * 4;st[o] = r;st[o + 1] = g;st[o + 2] = bl;st[o + 3] = a;st_dirty = true
func set_power(b: Building, c: int, v: int) -> void : st[((b.oy + c / b.nf) * ST + b.ox + c % b.nf) * 4 + 2] = v;st_dirty = true
func add_state(b: Building, c: int, r: int, g: int, a: int) -> void : var o: = ((b.oy + c / b.nf) * ST + b.ox + c % b.nf) * 4;st[o] = maxi(st[o], r);st[o + 1] = mini(255, st[o + 1] + g);st[o + 3] = mini(255, maxi(st[o + 3], a));st_dirty = true
var sox: = 0; var soz: = 0; var skeep: = {}; var stch: = {}
func sc_move(ox: int, oz: int) -> void :
	if ox == sox and oz == soz: return
	for k: Vector2i in stch:
		var bx: = k.x - sox / 96 + 8; var bz: = k.y - soz / 96 + 8; if bx < 0 or bz < 0 or bx > 15 or bz > 15: continue
		var a: = PackedByteArray();for r in 64: var o: = ((bz * 64 + r) * 1024 + bx * 64) * 2;a.append_array(sc.slice(o, o + 128))
		skeep[k] = a
	sox = ox;soz = oz;stch.clear();sc.fill(0)
	for k: Vector2i in skeep:
		var bx: = k.x - sox / 96 + 8; var bz: = k.y - soz / 96 + 8; if bx < 0 or bz < 0 or bx > 15 or bz > 15: continue
		stch[k] = true; var a: PackedByteArray = skeep[k];for r in 64: var o: = ((bz * 64 + r) * 1024 + bx * 64) * 2;for i in 128: sc[o + i] = a[r * 128 + i]
	sc_dirty = true
func scorch(p: Vector3, r: float, burn: float, dust: float) -> void :
	if big: for i in range(floori((p.x - r) / 96), floori((p.x + r) / 96) + 1): for k in range(floori((p.z - r) / 96), floori((p.z + r) / 96) + 1): stch[Vector2i(i, k)] = true
	var cx: = (p.x - sox + HALF) / 1.5; var cz: = (p.z - soz + HALF) / 1.5;r /= 1.5;r = maxf(r, 1.2); var R: = ceili(r)
	for z in range(maxi(0, int(cz) - R), mini(1023, int(cz) + R) + 1): for x in range(maxi(0, int(cx) - R), mini(1023, int(cx) + R) + 1):
		var d: = Vector2(x + 0.5 - cx, z + 0.5 - cz).length() / r; if d >= 1: continue
		var o: = (z * 1024 + x) * 2; var f: = 1 - d * d;sc[o] = mini(255, sc[o] + int(burn * f * f * 255));sc[o + 1] = mini(255, sc[o + 1] + int(dust * f * 255))
	sc_dirty = true
func _exit_tree() -> void :
	for t in tasks: WorkerThreadPool.wait_for_task_completion(t)
	tasks.clear()
	for t in groups: for it in groups[t].it: it.erase("g")
func post_mesh(m: Array) -> void : mtx.lock();inbox.append(m);mtx.unlock()

var bgrid: = {}
func _bgrid() -> void :
	for b in blds:
		var a: Vector3 = b.transform * Vector3.ZERO; var c: Vector3 = b.transform * Vector3(b.nx * 3.2, 0, b.nz * b.bd); var e: Vector3 = b.transform * Vector3(b.nx * 3.2, 0, 0); var f: Vector3 = b.transform * Vector3(0, 0, b.nz * b.bd)
		for x in range(floori(minf(minf(a.x, c.x), minf(e.x, f.x)) / 16), floori(maxf(maxf(a.x, c.x), maxf(e.x, f.x)) / 16) + 1): for z in range(floori(minf(minf(a.z, c.z), minf(e.z, f.z)) / 16), floori(maxf(maxf(a.z, c.z), maxf(e.z, f.z)) / 16) + 1):
			var k: = Vector2i(x, z); if not bgrid.has(k): bgrid[k] = []
			bgrid[k].append(b)
func building_at(w: Vector3) -> Building:
	if bgrid.is_empty(): _bgrid()
	for b: Building in bgrid.get(Vector2i(floori(w.x / 16), floori(w.z / 16)), []):
		var l: = b.inv * w; if l.x >= 0 and l.z >= 0 and l.x < b.nx * 3.2 and l.z < b.nz * b.bd: return b
	return null
func trace(a: Vector3, c: Vector3, r: float, coarse: = false) -> Dictionary:
	if umap: return umap.trace(a, c, r, coarse)
	var d: = c - a; var L: = d.length(); var n: = maxi(1, ceili(L / 0.35)); var cand: = []
	for b in blds: if absf(b.center.x - (a.x + c.x) * 0.5) < b.radius + r + absf(d.x) * 0.5 and absf(b.center.z - (a.z + c.z) * 0.5) < b.radius + r + absf(d.z) * 0.5 and Geometry3D.get_closest_point_to_segment(b.center, a, c).distance_to(b.center) < b.radius + r: cand.append(b)
	var sc_: = [];for s in structs: if Geometry3D.get_closest_point_to_segment(s.position + Vector3(0, s.h * 0.5, 0), a, c).distance_to(s.position + Vector3(0, s.h * 0.5, 0)) < s.r + s.h * 0.5 + 2: sc_.append(s)
	for i in range(1, n + 1):
		var p: = a + d * (float(i) / n)
		if p.y < rubble.height(p.x, p.z) + r * 0.5: return {"p": p, "b": null, "c": -1}
		for s in sc_: if s.inside(p): return {"p": p, "b": null, "c": -1}
		for b in cand:
			var l: Vector3 = b.inv * p
			if coarse:
				var q: int = b.cell_at(l)
				if q >= 0 and b.A[q]: return {"p": p, "b": b, "c": q}
			elif b.solid(l, r): return {"p": p, "b": b, "c": b.cell_at(l)}
	return {}
var rubble: Rubble:
	get: return G.rubble
func occupied(p: Vector3) -> bool: return building_at(p) != null or (big.occ(p) if big else false) or (umap != null and umap.top_h(p.x, p.z) > p.y)
func top_height(x: float, z: float) -> float:
	if umap: return maxf(rubble.height(x, z), umap.top_h(x, z))
	var b: = building_at(Vector3(x, 1, z))
	if b == null:
		var q: float = rubble.height(x, z);for s in structs: if absf(s.position.x - x) < s.r + 20 and absf(s.position.z - z) < s.r: q = maxf(q, s.top(x, z))
		return q
	var l: = b.inv * Vector3(x, 1, z);return maxf(0, b.top_y(clampi(int(l.x / 3.2), 0, b.nx - 1), clampi(int(l.z / b.bd), 0, b.nz - 1), 10000.0 if false else b.ny * 2.8 - 0.1)) + G.BASE

var later: = []
func explode(p: Vector3, r0: float, dirv: Vector3, o: = {}) -> void :
	if stat_hits == 0: G.main.mark_play("boom")
	stat_hits += 1; var gy: float = rubble.height(p.x, p.z); var ground: = p.y - gy < r0 * 0.6; var R: = r0 * 2.7
	var th: bool = o.get("thermo", false); var hitb: = 0; var wr: = r0 * (1.45 if th else 1.0)
	if o.has("from") and (r0 > 4.0 or o.get("kin", false)): _pierce(o.from, p, r0, dirv, o.get("kin", false))
	for s in structs: s.blast(p, r0)
	if umap: umap.blast(p, r0, dirv)
	var wet: = ground and is_water(p.x, p.z) and p.y < (ghw(p.x, p.z) if big else WATER) + r0 * 0.9
	for b in blds:
		if b.center.distance_to(p) < b.radius + R:
			var k: = b.blast(p, r0, dirv);hitb += k.size()
			if (k.size() > 0 or r0 < 3) and r0 > 1.2:
				for i in int((8 + r0 * 5) * (2.2 if th else 1.0)):
					if b.fires.size() >= (2 + r0 * 1.1) * (2.0 if th else 1.0): break
					b.ignite(b.cell_at(b.inv * (p + G.fx.rv(r0 * 1.1))))
	if ground and not wet: scorch(p, r0 * 2.4, 0.95, 0.5);G.fx.dust(p + Vector3(0, 1, 0), 3, r0 * 1.5, r0)
	scorch(p, r0 * 6, 0.1, clampf(0.55 - (p.y - gy) / 90, 0, 0.55))
	_props_hit(p, r0, gy);G.fx.explosion(p, r0, ground, dirv, th, _out(p, r0), wet);G.snd.boom(p, wr);
	waves.append({"p": p, "r": wr, "t": G.time, "done": {}})
	RenderingServer.global_shader_parameter_set("g_blast%d" % (blast_n % 2), Vector4(p.x, p.y, p.z, G.time));pw[blast_n % 2] = r0 * 9.0;blast_n += 1;RenderingServer.global_shader_parameter_set("g_blastp", Vector4(pw[0], pw[1], 0, 0))
	for c in cars:
		var d: float = c.p.distance_to(p)
		if d < r0 * 3.2:
			var k: = clampf(1.35 - d / (r0 * 2.4), 0, 1)
			if k > c.d:
				c.d = k; var dr: Vector3 = (c.p - p);dr.y = 0;dr = dr.normalized(); var x: Transform3D = c.x;x.origin += dr * k * r0 * 0.7; if k > 0.55: x.basis = Basis(Vector3.UP.cross(dr).normalized(), k * G.rng.randf_range(0.2, 2.9) if k > 0.8 else k * 0.3) * x.basis; if k > 0.8: x.origin.y += 0.75
				if k > 0.8 and not c.has("burn") and G.rng.randf() < 0.55: c.burn = true;G.fx.emitter(x.origin + _carc_c(c), G.rng.randf_range(60, 130), 1.25, true)
				c.x = x;_cart(c, x); var q: Color = c.c;q.a = clampf(k * 1.1, 0, 1);_carc(c, q)
	var gz: float = big.h(p.x, p.z) if big else 0.0
	for t in trees: if t.c.distance_to(p) < 120 + r0 * 4: for i in t.L.size():
		var it: Dictionary = t.it[i]
		var w: = Vector3(t.L[i][1], gz, t.L[i][2]); var d: float = w.distance_to(p);
		if d < r0 * 2.6 and p.y - gz < 14:
			var x: Transform3D = it.x
			if d < r0 * 1.3 and not it.has("fell"): var dr: = (w - p);dr.y = 0;it.fell = true;x = Transform3D(Basis(Vector3.UP.cross(dr.normalized() + Vector3(0.001, 0, 0)).normalized(), 1.42) * x.basis, x.origin);it.x = x
			_enc(it, x, Color(0, 0, 0, maxf(it.q.a, clampf(1.6 - d / (r0 * 1.8), 0, 0.95))))
var m_cr: ShaderMaterial
func _crm() -> ShaderMaterial:
	if m_cr == null: m_cr = _sm("rubble");m_cr.set_shader_parameter("noise_t", m_fac.get_shader_parameter("noise_t"));m_cr.set_shader_parameter("earth", 1.0)
	return m_cr
var craters: = []; var cr_mesh: ArrayMesh; var statics: = []
func _carc_c(c: Dictionary) -> Vector3: return Vector3(c.p.x - c.x0.origin.x, 0.6, c.p.z - c.x0.origin.z)
func _pierce(a: Vector3, p: Vector3, r0: float, dirv: Vector3, kin: bool) -> void :
	var L: = a.distance_to(p); var n: = int(L / 2.6)
	for i in n:
		var q: = a + dirv * 2.6 * i; var b: = building_at(q); if b == null: continue
		b.blast(q, 1.5 if kin else 1.25, dirv); if i % 2 == 0: G.fx.dust(q, 1, 3.0, 3.0)
func _crater(p: Vector3, r0: float) -> void :
	if building_at(p) or craters.size() >= 60 or (big and umap._cands(p.x - 1, p.z - 1, p.x + 1, p.z + 1).size() > 0): return
	if cr_mesh == null:
		var s: = SurfaceTool.new();s.begin(Mesh.PRIMITIVE_TRIANGLES); var P: = [[0.05, 0.02, 0.03], [0.45, 0.05, 0.045], [0.8, 0.2, 0.085], [1.0, 0.27, 0.13], [1.35, 0.12, 0.16], [2.0, 0.015, 0.15]]; var N: = 20; var g: = []
		for i in P.size(): for j in N: var a: = TAU * j / N; var jt: = 1.0 + 0.16 * sin(j * 2.7 + i) + 0.1 * sin(j * 5.3);g.append([Vector3(cos(a) * P[i][0] * jt, P[i][1] * (1.0 + 0.5 * sin(j * 3.9 + i * 2)), sin(a) * P[i][0] * jt), Color(P[i][2] * 1.25, P[i][2] * 1.05, P[i][2] * 0.82, 0.02)])
		for i in P.size() - 1: for j in N: for q in [[i, j], [i + 1, j], [i + 1, (j + 1) % N], [i, j], [i + 1, (j + 1) % N], [i, (j + 1) % N]]: var e: Array = g[q[0] * N + q[1]];s.set_color(e[1]);s.add_vertex(e[0])
		s.generate_normals();cr_mesh = s.commit()
	var m: = MeshInstance3D.new();m.mesh = cr_mesh;m.material_override = _crm();m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF;m.position = Vector3(p.x, (0.2 if big else 0.02) + ghw(p.x, p.z), p.z);m.scale = Vector3(r0 * 0.75, r0 * 0.55, r0 * 0.75);m.rotation.y = G.rng.randf() * TAU;add_child(m);craters.append(m)
func _props_hit(p: Vector3, r0: float, gy: float) -> void :
	if p.y - gy < r0 * 0.6 and r0 > 1.4 and (umap or (gy < 0.3 and gy > - 0.4)): _crater(p, r0)
	if p.y - (gy if big else 0.0) > r0 * 3.0: return
	for s in statics:
		if s.c.distance_to(p) > CH + r0 * 3: continue
		for i in s.n:
			var x: Transform3D = s.x[i]; var w: Vector3 = x.origin + s.c; var d: = Vector2(w.x - p.x, w.z - p.z).length()
			if d < r0 * 2.3 and not s.down.has(i):
				s.down[i] = true; var dr: = (w - p);dr.y = 0;dr = (dr.normalized() + Vector3(0.001, 0, 0)).normalized(); var kk: = clampf(1.7 - d / (r0 * 1.7), 0.25, 1.0)
				x.basis = Basis(Vector3.UP.cross(dr).normalized(), (1.45 if s.tall else 1.0) * kk) * x.basis; if not s.tall: x.origin += dr * kk * r0 * 0.6
				s.mm.set_instance_transform(i, x)
func _cart(c: Dictionary, x: Transform3D) -> void : _enc(c, x, c.q)
func _carc(c: Dictionary, q: Color) -> void : _enc(c, c.x, q)
var pw: = [0.0, 0.0]
func shake_at(p: Vector3, k: float) -> void : var d: float = p.distance_to(G.cam.global_position);G.cam.punch(k * clampf(50.0 / (d + 12), 0, 1.3))
func _out(p: Vector3, r0: float) -> Vector3:
	var bw: = Vector3.ZERO; var bd_: = r0 * 1.6 + 1.5
	for b in blds:
		if b.center.distance_to(p) > b.radius + 6: continue
		var l: Vector3 = b.inv * p; var W: float = b.nx * 3.2; var H: float = b.ny * 2.8; var D: float = b.nz * b.bd
		if l.x < -3 or l.x > W + 3 or l.y > H + 3 or l.z < -3 or l.z > D + 3: continue
		for q in [[absf(l.z), Vector3(0, 0, -1)], [absf(D - l.z), Vector3(0, 0, 1)], [absf(H - l.y) * 1.15, Vector3(0, 0.8, 0.0)], [absf(l.x), Vector3(-1, 0, 0)], [absf(W - l.x), Vector3(1, 0, 0)]]:
			if q[0] < bd_: bd_ = q[0];bw = (b.transform.basis * q[1]).normalized()
	return bw
func _wave(w: Dictionary) -> bool:
	var fr: float = (G.time - w.t) * 343.0; var mx: float = w.r * 30.0
	for b in blds:
		if w.done.has(b.id): continue
		var l: Vector3 = b.inv * w.p; var cl: = Vector3(clampf(l.x, 0, b.nx * 3.2), clampf(l.y, 0, b.ny * 2.8), clampf(l.z, 0, b.nz * b.bd)); var d0: = cl.distance_to(l)
		if d0 > mx: w.done[b.id] = 1;continue
		if fr < d0: continue
		w.done[b.id] = 1; var cnt: = 0; var sh: = 0
		for c in b.n:
			var r: = c % b.nf; var k: int = r / b.nx; var i: int = r % b.nx; if (k > 0 and k < b.nz - 1 and i > 0 and i < b.nx - 1) or not b.A[c]: continue
			var q: = b.cpos(c); var d: float = q.distance_to(l) / w.r; if d > 30: continue
			var face: = 1.0 if (k == 0 and l.z < 0) or (k == b.nz - 1 and l.z > b.nz * b.bd) else 0.38
			var pr: = clampf((1.55 - d / 9.5) * face, 0, 1)
			if d < 4: pr = 1.0
			if G.rng.randf() < pr:
				var o: = ((b.oy + c / b.nf) * ST + b.ox + r) * 4; if st[o] > 100: continue
				st[o] = int(G.rng.randf_range(0.45, 1.0) * 255);cnt += 1
				if sh < 16 and G.rng.randf() < 0.35 and b.center.distance_to(G.cam.global_position) < 320:
					sh += 1; var s: = 1.0 if k == b.nz - 1 else -1.0;G.debris.shard_burst(b.transform * (q + Vector3(0, 0, s * (b.bd * 0.5 + 0.3))), b.transform.basis * Vector3(0, 0.5, s * 3.5), 7, Color(0.55, 0.62, 0.62, 0.95), 0.17, 2.5, true)
		if d0 < w.r * 13 and d0 > w.r * 1.5 and b.center.distance_to(G.cam.global_position) < 420:
			var sd: = 1.0 if l.z > b.nz * b.bd * 0.5 else -1.0; var kk: float = 1.0 - d0 / (w.r * 13)
			for i in int(([3, 5, 8][G.ql]) * (0.4 + kk)):
				var q: = Vector3(clampf(cl.x + G.rng.randfn(0, 9), 0, b.nx * 3.2), clampf(cl.y + G.rng.randf_range(-3, 14), 1, b.ny * 2.8), b.nz * b.bd + 0.4 if sd > 0 else - 0.4);G.fx.puff(G.fx.PUFF, b.transform * q, b.transform.basis * Vector3(G.rng.randfn(0, 1), - 0.6, sd * 2.4), 1.6, 6.5 + 4 * kk, G.rng.randf_range(3, 6), G.fx.DUST, 0.22 + 0.4 * kk, 0, 1.2, - 0.12, G.rng.randf() * 0.15)
		if cnt > 0: st_dirty = true;stat_glass += cnt;G.snd.at("glass_many" if cnt > 25 else "glass_near", b.center if cnt > 25 else w.p.lerp(b.center, 0.6), -1 if cnt > 25 else -3, G.rng.randf_range(0.88, 1.12), 16)
	var cd: float = w.p.distance_to(G.cam.global_position)
	if fr >= cd and not w.has("cam"):
		w.cam = true; var kc: = clampf(w.r * 9.0 / (cd + 10), 0, 1.6);G.cam.gust(w.p, kc)
		if kc > 0.35 and G.cam.global_position.y < 45:
			for i in int(5 * minf(kc, 1)): var dv: Vector3 = (G.cam.global_position - w.p).normalized(); var side: = dv.cross(Vector3.UP);G.fx.puff(G.fx.PUFF, G.cam.global_position - dv * G.rng.randf_range(9, 22) + side * G.rng.randfn(0, 7) + Vector3(0, G.rng.randf_range(-4, 1), 0), dv * 16 * kc, 2.5, 8, G.rng.randf_range(1.4, 2.6), G.fx.DUST, 0.3 * minf(kc, 1), 0, 1.4)
	if not w.has("leaf"):
		w.leaf = true; var nl: = 0
		for t in trees:
			if t.c.distance_to(w.p) > CH * 1.5 + w.r * 8: continue
			for q in t.L:
				var tp: = Vector3(q[1], 4.0 + (t.c.y if big else 0.0), q[2]); var td: float = tp.distance_to(w.p)
				if td < w.r * 7 and nl < [8, 14, 24][G.ql]: nl += 1;G.debris.shard_burst(tp + Vector3(0, 1.5, 0), (tp - w.p).normalized() * w.r * 2.2 * (1 - td / (w.r * 9)), 9, Color(0.1, 0.15, 0.045, 0), 0.13, 5.0)
	if fr > 40 and not w.has("al"):
		w.al = true
		for c in cars: var d: float = c.p.distance_to(w.p); if c.d < 0.3 and d < w.r * 34 and G.rng.randf() < 0.16 and c.al < G.time: c.al = G.time + G.rng.randf_range(14, 30); var q: Color = c.c;q.a = 2.0;_carc(c, q);G.snd.alarm(c.p + Vector3(0, 1, 0))
	return fr > mx + 60
var firet: = 0.0
func step(dt: float) -> void :
	mtx.lock(); var take: = inbox.slice(0, 3);inbox = inbox.slice(3);mtx.unlock()
	for m in take: if is_instance_valid(m[0]): m[0].got_mesh(m[1], m[2], m[3])
	for w in waves.duplicate(): if _wave(w): waves.erase(w)
	for b in blds: if b.active or b.dirty_far or b.col_dirty or b.dirty_secs.size() > 0: b.step(dt)
	for f in falling.duplicate(): f.step(dt)
	for s in structs: if s.busy: s.step(dt)
	if umap: umap.step(dt)
	if hide_dirty: hide_dirty = false;hide_tex.update(hide_img)
	for l in later.duplicate():
		if G.time >= l[0]: later.erase(l); var g: Vector3 = l[1];explode(Vector3(g.x, top_height(g.x, g.z) + 0.6, g.z), l[2], Vector3.DOWN)
	while tasks.size() > 0 and WorkerThreadPool.is_task_completed(tasks[0]): WorkerThreadPool.wait_for_task_completion(tasks.pop_front())
	firet -= dt
	if firet <= 0:
		firet = 0.5;burning.clear()
		for b in blds:
			if b.fires.size() > 0: b.fire_step(0.5);burning.append(b)
		for c in cars: if c.al > 0 and c.al < G.time: c.al = -1.0; var q: Color = c.c;q.a = c.d;_carc(c, q)
	if grass and grass.multimesh: var ge: Vector3 = G.cam.global_position - Vector3(0, big.h(G.cam.global_position.x, G.cam.global_position.z) if big else 0.0, 0);grass.visible = ge.y < G.q("grass_r") * 0.8 and G.cam.mode != "map"; if grass.visible: m_grass.set_shader_parameter("eye", ge - G.cam.global_basis.z * Vector3(1, 0, 1) * float(G.q("grass_r")) * 0.3)
	if not gkeys.is_empty(): _group_sort(gkeys[gi]);gi = (gi + 1) % gkeys.size()
	lodt -= dt
	if lodt <= 0:
		lodt = 0.2; var cp: Vector3 = G.cam.global_position; var nr: float = G.q("near") * clampf(70.0 / G.cam.fov, 1, 3); var tq: Vector3 = G.main.target if G.main and G.main.target is Vector3 and not G.main.weapons.is_empty() else Vector3(1000000.0, 0, 0)
		if G.cam.mode == "map": nr = 0
		for b in blds:
			var d: = b.center.distance_to(cp) - b.radius
			if Vector2(tq.x - b.center.x, tq.z - b.center.z).length() < 75: d = minf(d, nr - 1)
			if d < nr or b.near_wanted != (d < nr + 25): b.want_near(d < nr)
	if st_dirty: st_dirty = false;st_img.set_data(ST, ST, false, Image.FORMAT_RGBA8, st);st_tex.update(st_img)
	if sc_dirty: sc_dirty = false;sc_img.set_data(1024, 1024, false, Image.FORMAT_RG8, sc);sc_tex.update(sc_img)
func restore() -> void :
	for f in falling + wrecks: if is_instance_valid(f): f.queue_free()
	for m in craters: m.queue_free()
	craters.clear();G.fx.emit.clear();G.fx.haze.clear()
	for s in statics:
		for i in s.down: s.mm.set_instance_transform(i, s.x[i])
		s.down.clear()
	for c in cars: c.erase("burn")
	later.clear();falling.clear();wrecks.clear();waves.clear();mtx.lock();inbox.clear();mtx.unlock()
	rubble.clear();G.debris.clear();G.fx.requality();G.snd.clear();skeep.clear();stch.clear();sc.fill(0);sc_dirty = true;stat_collapsed = 0;stat_glass = 0;stat_hits = 0
	for b in blds: b.reset()
	for s in structs: s.restore()
	if umap: umap.restore()
	var o: = ((ST - 1) * ST + 510) * 4;st[o + 3] = 95
	for c in cars: c.x = c.x0;c.d = 0.0;c.al = -1.0;_cart(c, c.x0);_carc(c, c.c)
	for t in trees: for it in t.it: it.erase("fell");it.x = it.x0;_enc(it, it.x0, Color(0, 0, 0, 0))
	lodt = 0
