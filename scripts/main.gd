extends Node3D
var cfg: = {"ver": "", "q": 1, "sens": 1.0, "vol": 0.9, "btn": 1.0, "invert": false, "fx": 1.0, "fps": false, "bad": {}, "good": {}, "fails": 0, "map": BIG}
var plan: = []; var sel: = "geran2"; var target = null; var way: = []; var num: = 1; var dly: = 1.0; var dir: = 0; var tool: = "t"; var weapons: = []; var cur: Weapon; var speed_i: = 0; var slow: = 0.0; var set_from: = "menu"; var touches: = {}; var tapt: = {}; var last_tap: = -1.0; var ready_: = false; var ulog: = false; var test: Node; var last_imp: = Vector3.ZERO; var auto_cam: = true; var idle: = 0.0
const PVO_PATH = "res://scripts/pvo/pvo_manager.gd"
var pvo: Node
const BIG: = "@city"
const DN: = ["Ю", "В", "С", "З"]
func _ready() -> void :
	G.main = self;G.rng.randomize();G.time = 0.0;_load();G.ql = cfg.q
	for a in OS.get_cmdline_user_args():
		if a == "--mouse": Input.emulate_touch_from_mouse = true
		if a == "--ulog": ulog = true
		if a.begins_with("--q="): cfg.q = int(a.substr(4));G.ql = cfg.q
		if a.begins_with("--seed="): G.rng.seed = int(a.substr(7))
		if a.begins_with("--map="): cfg.map = a.substr(6)
	var vn: String = ProjectSettings.get_setting("application/config/version")
	var old: bool = cfg.ver != vn and cfg.ver in ["0.1.0", "0.1.1", "0.2.0", "0.3.0", "0.4.0"]; if cfg.ver != vn and cfg.ver in ["", "0.1.0", "0.1.1", "0.2.0", "0.3.0", "0.4.0", "0.5.0", "0.6.0", "0.7.0"] and not "--map=" in " ".join(OS.get_cmdline_user_args()): cfg.map = BIG
	cfg.ver = vn
	_boot_check(old);_save();for s in STAGES: G.off[s[0]] = true
	mark("city" if cfg.map == "" else "mapl");get_viewport().disable_3d = true
	G.cam = Cam.new();add_child(G.cam);G.cam.current = true;G.cam.position = Vector3(150, 60, 150)
	var al: = AudioListener3D.new();G.cam.add_child(al);al.make_current()
	G.ui = Ui.new();add_child(G.ui);G.ui.build(); await get_tree().process_frame
	G.city = City.new();add_child(G.city);G.rubble = Rubble.new();add_child(G.rubble);G.snd = Snd.new();add_child(G.snd);G.snd.build()
	if cfg.map != "": G.ui.load_l.text = "Загрузка карты…"
	await G.city.build( func(k: float): G.ui.load_l.text = "Загрузка города… %d%%" % int(k * 100))
	G.debris = Debris.new();add_child(G.debris);G.debris.build();G.fx = Fx.new();add_child(G.fx);G.fx.build();apply_cfg()
	G.debris.visible = false;G.fx.visible = false;G.ui.post.visible = false;G.city.set_tod(0);G.city.quality()
	G.cam.set_mode("orbit");_home();G.cam.el = 0.26;G.cam.az = 0.75;G.cam.step(0.01, 0.01)
	await stage("base", "город"); await bring_up()
	ready_ = true;G.ui.loadr.visible = false
	if map_note != "": G.ui.rebuild()
	go_menu();mark_play("menu");_map_note();get_viewport().size_changed.connect(_resized)
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--test="): test = load("res://tests/runner.gd").new();test.scn = a.substr(7);add_child(test)
func _resized() -> void : G.ui.rebuild()
func _process(dt: float) -> void :
	_imp_step(dt)
	if not ready_: return
	if mark_t > 0:
		mark_t -= dt
		if mark_t <= 0: mark("ok")
	var rdt: float = dt / maxf(Engine.time_scale, 0.01);dt = minf(dt, 0.05);rdt = minf(rdt, 0.05);G.time += dt
	var R: = RenderingServer;R.global_shader_parameter_set("g_time", G.time)
	if slow > 0:
		slow -= rdt
		if slow <= 0: _speed()
	if cur and is_instance_valid(cur) and cur.k == "path" and not cur.salvo and cur.state == "cruise" and cur.tl < 0.45 and cur.px > 0 and slow <= 0 and speed_i == 0 and G.cam.mode != "nose": slow = 0.6;Engine.time_scale = 0.22
	for w in weapons.duplicate():
		if w.state == "wait":
			w.delay -= dt
			if w.delay <= 0: w.go()
		else:
			var n: = maxi(1, ceili(w.speed * dt / 4.0)) if w.k != "fpv" else 1
			if w == cur and w.k in ["fpv", "drop"]: w.stick = G.ui.st2.v;w.stick2 = G.ui.st1.v
			elif w == cur and w.manual: w.stick = G.ui.st2.v
			for i in n: w.step(dt / n)
	if pvo: pvo.tick(dt)
	Weapon.step_all(dt)
	_adapt(rdt)
	G.city.step(dt);G.rubble.step(dt);G.debris.step(dt);G.fx.step(dt)
	G.cam.step(dt, rdt);G.snd.step(dt);G.ui.step(rdt)
	var nf: = 0.0
	for b in G.city.burning: nf = maxf(nf, clampf(1.0 - b.center.distance_to(G.cam.global_position) / 110.0, 0, 1) * minf(1, b.fires.size() * 0.25))
	G.snd.ambience(nf, (1.0 - cur.signal_q()) * 0.5 if cur and is_instance_valid(cur) and G.cam.mode == "nose" and cur.k == "fpv" else 0.0, 0)
	if G.ui.page == "menu": G.cam.az += rdt * 0.018
var ad_t: = 0.0; var ad_n: = 0; var ad_up: = 0.0
func _adapt(rdt: float) -> void :
	ad_t += rdt;ad_n += 1;ad_up += rdt
	if ad_t < 2.5: return
	var f: = ad_n / ad_t;ad_t = 0;ad_n = 0; if DisplayServer.get_name() == "headless" or test or G.off.has("scale"): return
	var vp: = get_viewport(); var s: float = vp.scaling_3d_scale; var hi: float = G.q("scale")
	if f < 27 and s > 0.5: vp.scaling_3d_scale = maxf(0.5, s - 0.12);ad_up = 0
	elif f > 48 and s < hi and ad_up > 20: vp.scaling_3d_scale = minf(hi, s + 0.08);ad_up = 8
func _speed() -> void : Engine.time_scale = [1.0, 2.0, 4.0, 0.3][speed_i]

func go_menu() -> void :
	_abort();G.snd.siren(false); var c: = G.cam as Cam;c.w = null;c.set_mode("orbit");c.pf = 0;_home();c.el = 0.26;c.az = 0.75;goto("menu")
func goto(p: String) -> void : G.ui.show_page(p)
func go_map() -> void :
	_abort();plan.clear();target = null;way.clear();num = 1;tool = "t";G.cam.w = null;G.cam.set_mode("map");G.cam.mapz = 420 if G.city.big == null else 800; if G.city.big: G.cam.mapc = Vector2(G.cam.foc.x, G.cam.foc.z)
	goto("map")
	if pvo == null:
		var defense_script = load(PVO_PATH)
		if defense_script != null and defense_script.can_instantiate():
			pvo = defense_script.new();add_child(pvo);pvo.attach(self)
		else:
			push_error("Kvartal: optional defense panel could not load")
			G.ui.say("Панель ПВО недоступна")
	if G.city.stat_hits == 0: G.ui.say("Коснитесь карты, чтобы поставить цель", 3.5)
func _abort() -> void :
	if pvo: pvo.stop_raid()
	for w in weapons: if is_instance_valid(w): w.queue_free()
	weapons.clear();cur = null;speed_i = 0;slow = 0;_speed()
func pick(k: String) -> void :
	sel = k
	num = clampi(num, 1, maxnum());sync_ui()
var cat: = "sh"
func pick_cat(c: String) -> void :
	G.ui.sc_w.scroll_vertical = 0
	cat = c
	if Weapon.T[sel].c != c:
		for t in Weapon.T: if Weapon.T[t].c == c: sel = t;break
	num = clampi(num, 1, maxnum());sync_ui()
func maxnum() -> int: var q: Dictionary = Weapon.T[sel];return 1 if q.k in ["fpv", "drop"] else int(q.get("max", 12))
func set_tool(t: String) -> void : tool = t;sync_ui()
func count(d: int) -> void : num = clampi(num + d, 1, maxnum());sync_ui()
func cyc_delay() -> void : dly = fmod(dly + 1.0, 6.0);sync_ui()
func cyc_dir() -> void : dir = (dir + 1) % 4;sync_ui()
func cyc_tod() -> void : G.city.set_tod((G.city.tod + 1) % G.city.TOD.size());sync_ui()
func clear_plan() -> void : plan.clear();target = null;way.clear();sync_ui()
func add_wave() -> void :
	if target == null: G.ui.say("Сначала поставьте цель на карте");return
	plan.append({"type": sel, "tg": target, "way": way.duplicate(), "n": num, "dir": dir, "dly": dly});target = null;way.clear();G.ui.say("Добавлено в налёт. Поставьте следующую цель");sync_ui()
func launch() -> void :
	if target != null: plan.append({"type": sel, "tg": target, "way": way.duplicate(), "n": num, "dir": dir, "dly": dly})
	if plan.is_empty(): G.ui.say("Коснитесь карты, чтобы поставить цель");return
	if G.city.big: G.city.big.aim(plan.map( func(e): return [e.tg, maxf(Weapon.spec(e.type).r0, 3.0)]))
	var t0: = 0.0;weapons.clear();auto_cam = true; var first: = true; var L0: = 0.0
	for e in plan:
		var d: = Weapon.spec(e.type); var a: float = e.dir * PI / 2; var sal: int = d.get("salvo", 1); var mlrs: bool = d.from == "mlrs"
		for i in e.n:
			for j in sal:
				if weapons.size() >= 130: break
				var w: = Weapon.new();add_child(w); var tg: Vector3 = e.tg; var er: float = d.get("err", 0.0)
				if i > 0 and sal == 1: tg += Vector3(G.rng.randfn(0, 5), G.rng.randfn(0, 2.5), G.rng.randfn(0, 5))
				if er > 0: tg += Vector3(G.rng.randfn(0, er * 0.5), 0, G.rng.randfn(0, er * 0.5))
				if sal > 1:
					tg.y = 1.0
					if d.has("grp"): var gi: = j / int(d.grp);tg = Vector3(e.tg.x, 1, e.tg.z) + Vector3(G.h(gi, 3) - 0.5, 0, G.h(gi, 8) - 0.5) * er * 2.6 + Vector3(G.rng.randfn(0, 4), 0, G.rng.randfn(0, 4))
				tg.y = maxf(tg.y, G.city.ghw(tg.x, tg.z) + 1)
				var row: int = i if sal == 1 or mlrs else 0;w.salvo = sal > 1 and sal != 2
				w.init_(e.type, tg, e.way, a + G.rng.randf_range( - 0.06, 0.06) * (1 if i > 0 or j > 0 else 0), Vector3(cos(a), 0, - sin(a)) * ((row + 1) / 2 * (1 if row % 2 else -1)) * (9.0 + d.len * 2.5) + Vector3(0, (row % 3) * 6.0, 0), first or sal == 1 or (mlrs and j == 0));w.hit.connect(_on_hit);w.delay = t0 if first or mlrs else t0 + L0;weapons.append(w)
				if first: L0 = 0.0 if mlrs or sal == 1 else {"cat": 3.3, "rail": 7.0, "air": 5.2, "tel": 5.8, "none": 0.0}[d.from];first = false
				if sal > 1: t0 += d.gap + (d.get("ggap", 0.0) if d.has("grp") and j % int(d.grp) == int(d.grp) - 1 else 0.0)
			if sal == 1: t0 += maxf(e.dly, 0.12)
			else: t0 += 1.0
	target = null;way.clear();plan.clear();cur = weapons[0];G.cam.w = cur;G.cam.pick_spots(cur.target);last_imp = cur.target;seq = 0
	if pvo: pvo.start_raid()
	G.cam.set_mode("nose" if cur.k in ["fpv", "drop"] else "chase");goto("fly");G.snd.siren(true);cur.go();cur.delay = 0
	if cur.k == "fpv": G.ui.say("Левый стик — высота и поворот, правый — наклон. Без касаний дрон летит к цели сам", 5)
	elif cur.k == "drop": G.ui.say("Стики двигают дрон, кнопка «Сброс» отпускает мину. Без касаний он всё сделает сам", 5)
	elif cur.k == "loiter": G.ui.say("Дрон встанет в круг над целью. Кнопка «Атака» — удар", 4)
var seq: = 0
func drop_bomb(o: Weapon) -> void :
	var w: = Weapon.new();add_child(w);w.init_("bomblet", o.global_position, [], 0, Vector3.ZERO, false);w.go();w.global_position = o.global_position - Vector3(0, 0.5, 0);w.vel = o.vel;w.hit.connect(_on_hit);weapons.append(w)
func _on_hit(w: Weapon, p: Vector3) -> void :
	if w.has_meta("pvo_intercepted"):
		_pvo_end(w, p)
		return
	if pvo: pvo.note_normal_end(w)
	weapons.erase(w);last_imp = p; var was: = w == cur;G.cam.imp = p;seq += 1
	if w.type == "bomblet": sync_ui()
	elif was and w.salvo:
		if G.cam.mode in ["nose", "chase"]: var c: = G.cam as Cam;c.foc = Vector3(p.x, 8 + G.city.ghw(p.x, p.z), p.z);c.az = atan2(w.adir.x, w.adir.z) + 0.8;c.el = 0.3;c.dist = 150;c.w = null;c.set_mode("impact")
		cur = null
		for q in weapons: if q.state != "wait": cur = q;break
	elif was:
		if G.cam.mode in ["nose", "chase"]:
			var d: = w.dir;d.y = 0;d = d.normalized() if d.length() > 0.1 else Vector3.FORWARD; var c: = G.cam as Cam;c.foc = p + Vector3(0, 3, 0);c.az = atan2( - d.x, - d.z) + 0.55;c.el = 0.24;c.dist = (28 + w.d.r0 * 7.6) if not w.d.has("cluster") else 170.0;c.w = null
			var a0: float = c.az
			var bs: = -1000000000.0; var ba: = a0; var be: = 0.24
			for q in 24:
				var az_: float = a0 + [0.0, 0.4, - 0.5, 0.9, -1.1, 1.5, -1.7, 2.3][q % 8]; var el_: float = [0.16, 0.32, 0.6][q / 8]
				var dd: = Vector3(sin(az_) * cos(el_), sin(el_), cos(az_) * cos(el_)); var cp: Vector3 = c.foc + dd * c.dist; var tq: Vector3 = c.foc + dd * w.d.r0 * 2.2; var sc: = - 0.3 * (q / 8) - 0.05 * (q % 8)
				if G.city.occupied(cp): sc -= 10
				if not G.city.trace(cp, tq, 0.1, true).is_empty(): sc -= 5
				if not G.city.trace(cp, tq + Vector3(0, -8, 0), 0.1, true).is_empty(): sc -= 1.5
				var side: = dd.cross(Vector3.UP).normalized()
				for z in [Vector2( - 0.35, - 0.24), Vector2(0, - 0.26), Vector2(0.35, - 0.24), Vector2( - 0.35, 0), Vector2(0.35, 0)]:
					if not G.city.trace(cp, cp + ( - dd + side * z.x + Vector3(0, z.y, 0)).normalized() * c.dist * 0.55, 0.1, true).is_empty(): sc -= 0.8
				if c.leafy(cp, tq): sc -= 1.0
				if sc > bs: bs = sc;ba = az_;be = el_
			c.az = ba;c.el = be
			c.set_mode("impact")
		slow = 1.7 if w.d.r0 > 2.5 else 0.9;Engine.time_scale = 0.22
		cur = null
		for q in weapons:
			if q.state != "wait": cur = q;break
		if cur and G.cam.mode in ["phone"]: G.cam.w = cur
	get_tree().create_timer(6, true, false, true).timeout.connect( func(): if is_instance_valid(w): w.queue_free())
	if weapons.is_empty(): get_tree().create_timer(9, true, false, true).timeout.connect( func(): if weapons.is_empty(): G.snd.siren(false))
	sync_ui()
func _pvo_end(w: Weapon, point: Vector3) -> void:
	weapons.erase(w)
	if pvo: pvo.note_wreck_end(point)
	var followed: bool = G.cam.w == w
	if cur == w:
		cur = null
		for q in weapons:
			if q.state != "wait" and q.state != "dead":
				cur = q
				break
	# Камера остаётся на месте падения, чтобы было видно удар.
	if followed:
		G.cam.w = null
		if G.cam.mode in ["nose", "chase"]:
			var away: Vector3 = w.dir
			away.y = 0
			away = away.normalized() if away.length() > 0.1 else Vector3.FORWARD
			G.cam.foc = point + Vector3(0, 3, 0)
			G.cam.az = atan2(-away.x, -away.z) + 0.55
			G.cam.el = 0.3
			G.cam.dist = 55.0
			G.cam.set_mode("impact")
	w.queue_free()
	if weapons.is_empty():
		G.snd.siren(false)
	sync_ui()

func pvo_drop(p: Vector2) -> void:
	if not pvo or G.ui.page != "map" or G.ui.hidden_:
		return
	for button in G.ui.b.values():
		if button.is_visible_in_tree() and button.get_global_rect().has_point(p):
			return
	if G.ui.sc_w.get_global_rect().has_point(p):
		return
	var w: Vector3 = G.cam.project_ray_origin(p)
	if (not G.city.big.inside(w.x, w.z) if G.city.big else absf(w.x) > 756 or absf(w.z) > 756):
		G.ui.say("За границей карты")
		return
	pvo.place(Vector3(w.x, G.city.ghw(w.x, w.z), w.z))

func cam_btn(m: String) -> void :
	var c: = G.cam as Cam; if cur == null or not is_instance_valid(cur): cur = weapons[0] if weapons.size() > 0 else null
	if m in ["nose", "chase"] and cur == null: return
	c.w = cur; var tg: Vector3 = cur.target if cur else last_imp
	match m:
		"phone": c.pick_spots(tg)
		"cctv": c.cctv_spot(tg)
		"dash": c.dash_spot(tg)
		"orbit": c.foc = tg + Vector3(0, 6, 0);c.dist = 95;c.el = 0.35
	c.set_mode(m);sync_ui()
func toggle_manual() -> void :
	if cur and is_instance_valid(cur) and cur.k == "drop": cur.release();sync_ui();return
	if cur and is_instance_valid(cur) and cur.k == "loiter" and not cur.state in ["term", "run"]: cur.attack();sync_ui();return
	if cur and is_instance_valid(cur):
		cur.manual = not cur.manual
		if cur.manual and G.cam.mode != "nose": cam_btn("nose")
	if cur and is_instance_valid(cur) and cur.manual: G.ui.say("Стик управляет аппаратом: вниз — пикировать", 3)
	sync_ui()
func cyc_speed() -> void : speed_i = (speed_i + 1) % 4;slow = 0;_speed();sync_ui()
func hide_ui() -> void :
	G.ui.hidden_ = true
	for p in G.ui.pages.values(): p.visible = false
	G.ui.say("Двойное касание вернёт интерфейс", 1.8)
func restore() -> void : _abort();G.city.restore();G.snd.siren(false);G.ui.say("Город восстановлен");sync_ui()
func quit() -> void : mark("ok");get_tree().quit()
func open_set(f: String) -> void : set_from = f;goto("set")
func close_set() -> void : _save();goto(set_from)
func set_cfg(k: String, d: int) -> void :
	match k:
		"s_q": cfg.q = clampi(cfg.q + d, 0, 2);G.ql = cfg.q;requality()
		"s_sens": cfg.sens = clampf(cfg.sens + d * 0.1, 0.3, 2.5)
		"s_vol": cfg.vol = clampf(cfg.vol + d * 0.1, 0, 1)
		"s_btn": cfg.btn = clampf(cfg.btn + d * 0.1, 0.8, 1.1);G.ui.rebuild.call_deferred()
		"s_inv": cfg.invert = not cfg.invert
		"s_fx": cfg.fx = clampf(cfg.fx + d * 0.25, 0, 1.5)
		"s_fps": cfg.fps = not cfg.fps
	apply_cfg();sync_ui()
func apply_cfg() -> void : AudioServer.set_bus_volume_db(0, linear_to_db(maxf(cfg.vol, 0.0001)))


const STAGES: = [["sun", "свет"], ["sky", "небо"], ["shadow", "тени"], ["scale", "масштаб кадра"], ["post", "эффект съёмки"], ["shards", "осколки"], ["sprites", "простые взрывы"], ["fx", "полные взрывы"], ["near", "ближние дома"], ["grass", "трава"], ["soft", "мягкий дым"], ["lamps", "вспышки света"]]
var mark_s: = "ok"; var mark_t: = 0.0; var last_bad: = ""
func _wmark(s: String) -> void :
	var f: = FileAccess.open("user://boot.txt", FileAccess.WRITE)
	if f: f.store_string(s);f.flush();f.close()
func mark(s: String) -> void :
	mark_s = s;_wmark(s)
	if s in die: OS.kill(OS.get_process_id())
	if s == "ok" and cfg.fails > 0: cfg.fails = 0;_save()
func mark_play(s: String, t: = 8.0) -> void :
	if mark_t <= 0 or mark_s == s: mark(s);mark_t = t
var die: = []
func _boot_check(old: bool) -> void :
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--die="): die = a.substr(6).split(",")
		if a.begins_with("--test="): cfg.bad = {};cfg.fails = 0;return
	if not FileAccess.file_exists("user://cfg.json"):
		var mem: int = OS.get_memory_info().get("physical", 0)
		if OS.has_feature("mobile") and mem > 0 and mem < 4500000000: cfg.q = 0;G.ql = 0
	var s: = "ok"
	if FileAccess.file_exists("user://boot.txt"): s = FileAccess.get_file_as_string("user://boot.txt")
	if s in ["map", "mapl"]:
		if s == "mapl": cfg.map = ""
		map_note = "Прошлая загрузка карты прервалась: телефону не хватило памяти. Попробуйте карту попроще" if s == "map" else "Карта не открылась, включён «Квартал»";_wipe_in();return
	var failed: = s != "" and s != "ok"
	if old:

		if failed or not cfg.bad.is_empty():
			last_bad = s if failed else "";cfg.q = 0;G.ql = 0
			for k in ["fx", "grass", "soft"]: cfg.bad[k] = true
			if failed and _known(s): cfg.bad[s] = true
		_save();return
	if not failed: return
	last_bad = s;cfg.fails = int(cfg.fails) + 1
	if _known(s): cfg.bad[s] = true
	elif s == "boom": cfg.bad["fx" if not cfg.bad.has("fx") else "sprites"] = true
	elif cfg.q > 0: cfg.q -= 1;G.ql = cfg.q
	if cfg.fails >= 2:
		cfg.q = 0;G.ql = 0
		for q in STAGES: if not cfg.good.has(q[0]) and not q[0] in ["sun", "scale", "sprites"]: cfg.bad[q[0]] = true
	if cfg.fails >= 3: for q in STAGES: cfg.bad[q[0]] = true
	_save()
func _known(s: String) -> bool:
	for q in STAGES: if q[0] == s: return true
	return false
func _drawn() -> void :
	if DisplayServer.get_name() == "headless": await get_tree().process_frame
	else: await RenderingServer.frame_post_draw
func stage(k: String, n: String) -> void :
	G.ui.load_l.text = "Подготовка графики: %s…" % n
	for i in 2: await _drawn()
	mark(k)
	if k == "base": get_viewport().disable_3d = false
	else: G.off.erase(k);_apply(k)
	for i in 5: await _drawn()
	if k == "sprites": G.fx.sprite_test(false)
	if k == "fx" and not await G.fx.self_test(): cfg.bad["fx"] = true;G.fx.set_safe(true);_save()
	if k == "near":
		for i in 240:
			G.city.step(0.016); await get_tree().process_frame
			var w: = false
			for b in G.city.blds: if b.near_wanted and not b.near_ready: w = true
			if not w: break
		for i in 4: await _drawn()
	if k != "base" and not cfg.good.has(k): cfg.good[k] = true;_save()
func _apply(k: String) -> void :
	match k:
		"sun", "shadow", "scale", "near", "grass": G.city.quality()
		"sky": G.city.set_tod(G.city.tod)
		"post": G.ui.post.visible = true
		"shards": G.debris.visible = true
		"sprites": G.fx.visible = true;G.fx.set_safe(true);G.fx.sprite_test(true)
		"fx": G.fx.visible = true;G.fx.set_safe(false)
		"lamps": G.fx.lamps(true)
		"soft": G.fx.requality()
func _skip(k: String) -> bool:
	return cfg.bad.has(k) or (k == "soft" and not G.Q[G.ql].soft) or (k == "lamps" and OS.has_feature("mobile"))
func bring_up() -> void :
	for s in STAGES: if not _skip(s[0]): await stage(s[0], s[1])
func requality() -> void :
	ready_ = false;G.ui.loadr.visible = true;G.city.quality();G.debris.requality();G.fx.requality()
	for s in STAGES: if G.off.has(s[0]) and not _skip(s[0]): await stage(s[0], s[1])
	G.ui.loadr.visible = false;ready_ = true;mark_play("menu");sync_ui()
func retry_all() -> void :
	if not ready_: return
	cfg.bad = {};cfg.fails = 0;last_bad = "";_save(); await requality();G.ui.rebuild()
func off_list() -> String:
	var o: = [];for s in STAGES: if cfg.bad.has(s[0]) and not (s[0] == "soft" and not G.Q[G.ql].soft): o.append(s[1])
	return ", ".join(o)
func gpu_info() -> String:
	var r: = RenderingServer; var t: = "%s · %s · %s · %s · память %.1f ГБ" % [ProjectSettings.get_setting("application/config/version"), OS.get_model_name(), r.get_video_adapter_name(), r.get_video_adapter_api_version(), OS.get_memory_info().get("physical", 0) / 1073741800.0]
	if off_list() != "": t += "\nОтключено: " + off_list()
	t += "\nВзрывы: " + ("упрощённый режим" if G.fx and G.fx.safe else "полный режим")
	if last_bad != "": t += "\nПрошлый запуск прервался на шаге: " + last_bad
	return t
func _save() -> void :
	for a in OS.get_cmdline_user_args(): if a.begins_with("--test=") and a != "--test=flow": return
	var f: = FileAccess.open("user://cfg.json", FileAccess.WRITE);f.store_string(JSON.stringify(cfg))
func _load() -> void :
	if FileAccess.file_exists("user://cfg.json"):
		var d = JSON.parse_string(FileAccess.get_file_as_string("user://cfg.json"))
		if d is Dictionary:
			for k in cfg: if d.has(k): cfg[k] = d[k]
			if d.has("note"): cfg["note"] = str(d.note)
	cfg.q = int(cfg.q)
	for k in ["bad", "good"]: if not cfg[k] is Dictionary: cfg[k] = {}
	cfg.fails = int(cfg.fails);cfg.map = str(cfg.map); if cfg.map != "" and not FileAccess.file_exists(map_path(cfg.map)): cfg.map = ""
func ustate() -> void :
	var o: = []
	for k in G.ui.b: var q: TBtn = G.ui.b[k]; if q.is_visible_in_tree(): o.append([k, roundi(q.global_position.x + q.size.x / 2), roundi(q.global_position.y + q.size.y / 2), q.text, q.on, q.disabled])
	print("UI ", JSON.stringify({"page": G.ui.page, "hid": G.ui.hidden_, "cam": G.cam.mode, "b": o, "sel": sel, "num": num, "dir": dir, "dly": dly, "tod": G.city.tod if G.city else 0, "tool": tool, "tg": target != null, "way": way.size(), "plan": plan.size(), "w": weapons.size(), "st": (cur.state + "/" + cur.type) if cur and is_instance_valid(cur) else "", "man": cur.manual if cur and is_instance_valid(cur) else false, "hits": G.city.stat_hits if G.city else 0, "spd": speed_i, "cfg": cfg, "mapz": G.cam.mapz}))
func sync_ui() -> void :
	_sync()
	if ulog: ustate.call_deferred()
func _sync() -> void :
	var u: = G.ui as Ui; var b: = u.b; if b.is_empty(): return
	for k in Weapon.T: if b.has("w_" + k): b["w_" + k].on = sel == k;b["w_" + k].get_parent().visible = true;b["w_" + k].visible = Weapon.T[k].c == cat
	for c in Arsenal.CATS: b["k_" + c[0]].on = cat == c[0]
	var sd: Dictionary = Weapon.spec(sel);u.card.text = sd.n + "\n" + sd.get("i", "") + ("\nЗалп: %d" % sd.salvo if sd.has("salvo") else "")
	b.mk_t.on = tool == "t";b.mk_w.on = tool == "w";b.n_v.text = "%d шт" % num;b.dly.text = "Интервал %d с" % int(dly) if dly > 0 else "Залпом";b.dirb.text = "Заход: " + DN[dir];b.tod.text = G.city.TOD[G.city.tod].n if G.city else ""
	var c: = 0
	for e in plan: c += e.n
	u.info.text = ("В налёте: %d" % c if c > 0 else "")
	for k in ["nose", "chase", "phone", "cctv", "dash", "orbit"]: b["c_" + k].on = G.cam.mode == k or (k == "orbit" and G.cam.mode == "impact")
	var live: = cur != null and is_instance_valid(cur);b.c_nose.disabled = not live;b.c_chase.disabled = not live;b.man.visible = live and not cur.k in ["fpv", "path", "fall"];b.man.on = live and cur.manual;b.man.text = "Ручное наведение" if not live or not cur.k in ["drop", "loiter"] or (cur.k == "loiter" and cur.state == "term") else ("Сброс (%d)" % cur.ammo if cur.k == "drop" else "Атака");b.man.accent = b.man.text != "Ручное наведение";b.spd.text = ["× 1", "× 2", "× 4", "× 0,3"][speed_i]
	u.st1.visible = live and cur.k in ["fpv", "drop"];u.st2.visible = live and (cur.k in ["fpv", "drop"] or cur.manual);b.restore.visible = not u.st1.visible;b.fmenu.visible = not u.st1.visible;b.newl.visible = not u.st2.visible
	b.s_q.text = G.Q[cfg.q].name;b.s_sens.text = "%d%%" % roundi(cfg.sens * 100);b.s_vol.text = "%d%%" % roundi(cfg.vol * 100);b.s_btn.text = "%d%%" % roundi(cfg.btn * 100);b.s_inv.text = "Вкл" if cfg.invert else "Выкл";b.s_fx.text = "%d%%" % roundi(cfg.fx * 100);b.s_fps.text = "Вкл" if cfg.fps else "Выкл"
func _notification(n: int) -> void :
	if n == NOTIFICATION_APPLICATION_PAUSED: _wmark("ok")
	if n == NOTIFICATION_APPLICATION_RESUMED: _wmark(mark_s)
	if n == NOTIFICATION_WM_GO_BACK_REQUEST and ready_:
		if G.ui.hidden_: _unhide()
		elif G.ui.page == "menu": quit()
		elif G.ui.page == "set": close_set()
		elif G.ui.page in ["map", "auth", "maps"]: go_menu()
		elif G.ui.page == "imp": imp_cancel()
		else: go_map()
func _unhide() -> void : G.ui.hidden_ = false;goto(G.ui.page)
func _unhandled_input(e: InputEvent) -> void :
	if not ready_: return
	if e is InputEventScreenTouch:
		if e.pressed and G.ui.page == "map" and not G.ui.hidden_ and G.ui.sc_w.is_visible_in_tree() and G.ui.sc_w.get_global_rect().has_point(e.position) and (G.ui.sc_w.get_child(0) as Control).get_global_rect().has_point(e.position): return
		if e.pressed: touches[e.index] = e.position;tapt[e.index] = [e.position, Time.get_ticks_msec()]
		else:
			var s = tapt.get(e.index);touches.erase(e.index)
			if s and s[0].distance_to(e.position) < 14 and Time.get_ticks_msec() - s[1] < 450: _tap(e.position)
	elif e is InputEventScreenDrag:
		if touches.size() >= 2:
			var o = null
			for k in touches: if k != e.index: o = touches[k]
			if touches.has(e.index) and o != null:
				var a: float = touches[e.index].distance_to(o); var c: float = e.position.distance_to(o)
				if a > 5: G.cam.pinch(c / a)
				if G.cam.mode in ["orbit", "impact"]: var r: = Basis(Vector3.UP, G.cam.az);G.cam.foc += r * Vector3( - e.relative.x, 0, - e.relative.y) * G.cam.dist * 0.0007
				elif G.cam.mode == "map": G.cam.drag(e.relative * 0.5)
		elif G.ui.page in ["map", "fly", "menu"] and touches.has(e.index): G.cam.drag(e.relative)
		if touches.has(e.index): touches[e.index] = e.position
func _tap(p: Vector2) -> void :
	var now: = Time.get_ticks_msec() / 1000.0
	if G.ui.hidden_ and now - last_tap < 0.45: _unhide()
	last_tap = now
	if G.ui.page == "map" and not G.ui.hidden_:
		var w: Vector3 = G.cam.project_ray_origin(p); var q: = Vector3(w.x, 0, w.z)
		if ( not G.city.big.inside(q.x, q.z) if G.city.big else absf(q.x) > 756 or absf(q.z) > 756): G.ui.say("За границей города");return
		var h: float = G.city.top_height(q.x, q.z); var g0: float = G.city.ghw(q.x, q.z)
		if pvo and pvo.map_tap(p, Vector3(q.x, g0, q.z)): return
		if tool == "w":
			if way.size() < 6: way.append(q + Vector3(0, h, 0))
			else: G.ui.say("Не больше 6 точек")
		else:
			var b = G.city.building_at(Vector3(q.x, 1, q.z));target = Vector3(q.x, maxf(h * 0.62, 1.0) if b else ((g0 + maxf((h - g0) * (0.62 if h - g0 > 4.0 else 1.0), 0.3)) if G.city.umap else maxf(h, 0.3)), q.z);G.snd.ui()
		sync_ui()

func stage_name(k: String) -> String:
	for q in STAGES: if q[0] == k: return q[1]
	return {"boom": "первый взрыв", "fxs": "упрощённые взрывы", "menu": "меню", "city": "загрузка города", "base": "город"}.get(k, k)



var map_note: = ""; var imp: MapImport; var imp_th: Thread; var imp_src: = ""; var imp_dst: = ""; var imp_del: = false; var in_t: = 0.0; var in_last: = ""; var in_stale: = 0.0; var pend: = false; var del_ask: = ""
const IN: = "user://blend_in"
func _droid() -> bool: return OS.has_feature("android") or OS.has_environment("KV_DROID")
func map_path(f: String) -> String: return "res://assets/big/city.big" if f == BIG else "user://maps/" + f
func map_name(f: String) -> String: return "Квартал" if f == "" else "Основная" if f == BIG else f.trim_suffix(".qmap")
func map_list() -> Array:
	var o: = [BIG, ""]
	if DirAccess.dir_exists_absolute("user://maps"):
		for f in DirAccess.get_files_at("user://maps"): if f.ends_with(".qmap"): o.append(f)
	return o
func _home() -> void :
	var h: Array = G.city.umap.home() if G.city.umap else [Vector3(20, 16, 0), 175.0];G.cam.foc = h[0];G.cam.dist = h[1]
func map_failed() -> void : cfg.map = "";map_note = "Карта не открылась, включён «Квартал»";_save()
func _map_note() -> void :
	if cfg.has("note"): map_note = cfg.note;cfg.erase("note");_save()
	if map_note != "": G.ui.say(map_note, 7);map_note = ""
func _reload() -> void :
	ready_ = false;G.ui.loadr.visible = true;G.ui.load_l.text = "Загрузка карты…";Engine.time_scale = 1.0;_wmark("ok");_save()
	await _drawn();get_tree().reload_current_scene()
func use_map(f: String) -> void :
	del_ask = ""
	if f == cfg.map: go_menu();return
	cfg.map = f;_reload()
func del_map(f: String) -> void :
	if del_ask != f: del_ask = f;G.ui.rebuild();G.ui.say("Нажмите ещё раз, чтобы удалить карту", 3);return
	del_ask = "";DirAccess.remove_absolute(map_path(f))
	if cfg.map == f: cfg.map = "";_reload()
	else: _save();G.ui.rebuild()
func pick_blend() -> void :
	del_ask = ""
	if imp: goto("imp");return
	if OS.has_feature("android") and OS.get_version().get_slice(".", 0).to_int() < 29: G.ui.say("Загрузка своих карт работает на Android 10 и новее", 4);return
	_wipe_in();pend = true
	if DisplayServer.file_dialog_show("Выберите карту .blend", "", "", false, DisplayServer.FILE_DIALOG_MODE_OPEN_FILE, PackedStringArray(["*.blend"]) if not OS.has_feature("android") else PackedStringArray(), _picked) != OK: pend = false;G.ui.say("Не удалось открыть выбор файла", 3)
func _picked(ok: bool, paths: PackedStringArray, _i: int) -> void :
	if not ok or paths.is_empty():
		pend = false;_wipe_in(); if ok: G.ui.say("Не удалось получить файл. Скопируйте его в «Загрузки» и попробуйте снова", 5)
		return
	if _droid(): in_t = 0.0
	else: pend = false;import_blend(paths[0], false)
func _wipe_in() -> void :
	if DirAccess.dir_exists_absolute(IN): for f in DirAccess.get_files_at(IN): DirAccess.remove_absolute(IN + "/" + f)
func import_blend(p: String, del: bool, nm: = "") -> void :
	if imp: return
	if nm == "": nm = p.get_file()
	if not nm.get_extension().to_lower().begins_with("blend"):
		if del: _wipe_in()
		goto("maps");G.ui.say("Нужен файл .blend, а выбран «%s»" % nm, 5);return
	nm = nm.get_basename().validate_filename().strip_edges().left(48); if nm == "": nm = "Карта"
	var k: = nm; var i: = 2
	while FileAccess.file_exists(map_path(k + ".qmap")): k = "%s (%d)" % [nm, i];i += 1
	DirAccess.make_dir_recursive_absolute("user://maps");imp_dst = k + ".qmap";imp_del = del;imp = MapImport.new();mark_t = 0;mark("map");get_viewport().disable_3d = true;DisplayServer.screen_set_keep_on(true)
	goto("imp");imp_th = Thread.new();imp_th.start(imp.run.bind(p, map_path(imp_dst) + ".tmp", k))
func imp_cancel() -> void :
	if imp: imp.cancel = true;G.ui.imp_l.text = "Отменяю…"
	else: pend = false;_wipe_in();goto("maps")
func _imp_step(dt: float) -> void :
	if imp:
		if not imp.done:
			if G.ui.page == "imp" and not imp.cancel: G.ui.imp_l.text = "%s… %d%%" % [imp.stage, int(imp.pct * 100)];G.ui.imp_k = imp.pct
			return
		imp_th.wait_to_finish(); var m: = imp;imp = null;imp_th = null;mark("ok");DisplayServer.screen_set_keep_on(false); if imp_del: _wipe_in()
		if m.ok:
			DirAccess.rename_absolute(map_path(imp_dst) + ".tmp", map_path(imp_dst));cfg.map = imp_dst;map_note = _imp_text(m.info);cfg["note"] = map_note;_reload()
		else: get_viewport().disable_3d = false;goto("maps");G.ui.say(m.err, 7)
		return
	if not ready_ or not _droid(): return
	in_t -= dt; if in_t > 0: return
	in_t = 0.25 if pend else 1.0; if not FileAccess.file_exists(IN + "/state"): return
	var s: = FileAccess.get_file_as_string(IN + "/state").split("\n"); if s.size() < 2: return
	var a: = s[0].split(" ")
	if a[0] == "ok": pend = false;import_blend(IN + "/map.blend", true, s[1])
	elif a[0] == "err": pend = false;_wipe_in();goto("maps");G.ui.say("Не удалось прочитать файл: не хватает места или доступ закрыт", 5)
	elif a[0] == "copy" and a.size() >= 3:
		if G.ui.page != "imp": goto("imp")
		if s[0] != in_last: in_last = s[0];in_stale = 0
		else: in_stale += 1
		var t: = maxf(a[2].to_float(), 1);G.ui.imp_k = clampf(a[1].to_float() / t, 0, 1);G.ui.imp_l.text = "Копирую файл… %d%%" % int(G.ui.imp_k * 100)
		if in_stale > 80: _wipe_in();pend = false;goto("maps");G.ui.say("Копирование прервалось. Попробуйте ещё раз", 4)
func _imp_text(i: Dictionary) -> String:
	var t: = "Карта загружена"
	if i.get("crop", false): t = "Карта большая (%.1f × %.1f км), взят самый застроенный участок 1,5 × 1,5 км" % [i.size.x / 1000.0, i.size.y / 1000.0]
	if i.get("lost_tex", 0) > 0: t += "\nНет текстур внутри файла: %d. В Blender: Файл → Внешние данные → Упаковать ресурсы" % i.lost_tex
	if i.get("mods", 0) > 0: t += "\nУ части моделей не применены модификаторы: они показаны без них"
	return t
