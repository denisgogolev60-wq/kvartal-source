class_name Ui extends CanvasLayer
var root: = Control.new(); var post: ColorRect; var pm: ShaderMaterial; var pages: = {}; var page: = ""; var over: Control; var ov_on: = true; var hidden_: = false; var b: = {}; var toast: Label; var toast_t: = 0.0; var info: Label; var st1: Stick; var st2: Stick; var load_l: Label; var loadr: ColorRect; var card: Label; var sc_w: ScrollContainer
func S() -> float: return G.main.cfg.btn
func build() -> void :
	var pl: = CanvasLayer.new();pl.layer = 0;add_child(pl);post = ColorRect.new();pm = ShaderMaterial.new();pm.shader = load("res://shaders/post.gdshader");pm.set_shader_parameter("noise_t", load("res://assets/tex/noise.png"));post.material = pm;post.set_anchors_preset(Control.PRESET_FULL_RECT);post.mouse_filter = Control.MOUSE_FILTER_IGNORE;pl.add_child(post)
	layer = 2;root.set_anchors_preset(Control.PRESET_FULL_RECT);root.mouse_filter = Control.MOUSE_FILTER_IGNORE;add_child(root)
	over = Overlay.new();over.set_anchors_preset(Control.PRESET_FULL_RECT);over.mouse_filter = Control.MOUSE_FILTER_IGNORE;root.add_child(over)
	loadr = ColorRect.new();loadr.color = Color(0.03, 0.032, 0.035);loadr.set_anchors_preset(Control.PRESET_FULL_RECT);root.add_child(loadr);load_l = _lab("Загрузка города…", 22);load_l.set_anchors_preset(Control.PRESET_CENTER);loadr.add_child(load_l)
	toast = _lab("", 20);root.add_child(toast);toast.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.7));toast.add_theme_constant_override("outline_size", 5)
	rebuild()
func _lab(t: String, s: int, a: = 0.92) -> Label: var l: = Label.new();l.text = t;l.add_theme_font_size_override("font_size", s);l.add_theme_color_override("font_color", Color(0.93, 0.93, 0.91, a));l.mouse_filter = Control.MOUSE_FILTER_IGNORE;return l
func _pg(n: String) -> Control: var c: = Control.new();c.set_anchors_preset(Control.PRESET_FULL_RECT);c.mouse_filter = Control.MOUSE_FILTER_IGNORE;root.add_child(c);root.move_child(c, 1);pages[n] = c;c.visible = false;return c
func _bt(par: Control, k: String, t: String, x: float, y: float, w: float, h: float, f: Callable, anchor: = 0, acc: = false) -> TBtn:

	var s: = S(); var q: = TBtn.mk(t, Vector2(w, h) * s, f, acc);q.fs = int(21 * s);par.add_child(q); var v: = root.get_viewport_rect().size; var m: = safe; var px: = x * s + m.x if not anchor & 1 else v.x - m.z - (x + w) * s; var py: = y * s + m.y if not anchor & 2 else v.y - m.w - (y + h) * s
	if anchor & 4: px = v.x / 2 + x * s
	q.position = Vector2(px, py); if k != "": b[k] = q
	return q
var imp_l: Label; var imp_b: ColorRect
var imp_k: = 0.0:
	set(x): imp_k = x; if imp_b: imp_b.size.x = maxf(1, 600 * x)
var safe: = Vector4(16, 12, 16, 12)
func rebuild() -> void :
	for p in pages.values(): p.queue_free()
	pages.clear();b.clear(); var M = G.main; var v: = root.get_viewport_rect().size
	if OS.has_feature("mobile"): var r: = DisplayServer.get_display_safe_area(); var ws: = Vector2(DisplayServer.window_get_size()); var k: = v.x / ws.x;safe = Vector4(maxf(16, r.position.x * k), 12, maxf(16, (ws.x - r.end.x) * k), 12)

	var p: = _pg("menu"); var gr: = TextureRect.new(); var g: = Gradient.new();g.set_color(0, Color(0, 0, 0, 0.8));g.set_color(1, Color(0, 0, 0, 0)); var gt: = GradientTexture2D.new();gt.gradient = g;gr.texture = gt;gr.position = Vector2.ZERO;gr.size = Vector2(v.x * 0.62, v.y);gr.mouse_filter = Control.MOUSE_FILTER_IGNORE;p.add_child(gr)
	var t: = _lab("КВАРТАЛ", 62);t.position = Vector2(safe.x + 36, v.y * 0.11);p.add_child(t); var t2: = _lab("симулятор разрушений · вымышленный эвакуированный город" if M.cfg.map == "" else "симулятор разрушений · большой город, 18 × 14 км" if M.cfg.map == M.BIG else "симулятор разрушений · своя карта", 18, 0.6);t2.position = Vector2(safe.x + 40, v.y * 0.11 + 78);p.add_child(t2)
	var y: = v.y * 0.32 / S()
	for q in [["m_sand", "Песочница", M.go_map, true], ["m_map", "Карта: " + M.map_name(M.cfg.map), show_page.bind("maps"), false], ["m_set", "Настройки", M.open_set.bind("menu"), false], ["m_auth", "Авторы", show_page.bind("auth"), false], ["m_exit", "Выход", M.quit, false]]: var bb: = _bt(p, q[0], q[1], 22, y, 330, 68, q[2], 0, q[3]);bb.left = true;bb.fs = int(25 * S());y += 78
	if M.off_list() != "": var nt: = _lab("Бережный режим: на этом телефоне игра закрывалась%s.\nОтключено: %s. Вернуть можно в настройках." % [" на шаге «%s»" % M.stage_name(M.last_bad) if M.last_bad != "" else "", M.off_list()], 15, 0.75);nt.position = Vector2(safe.x + 36, v.y - 54);p.add_child(nt)

	p = _pg("map");y = 0
	_bt(p, "back", "‹ Меню", 0, 0, 120, 54, M.go_menu)
	y = 66
	for c in Arsenal.CATS: _bt(p, "k_" + c[0], c[1].replace("-\n", "").replace("\n", " "), 0, y, 150, 60, M.pick_cat.bind(c[0])).fs = int(18 * S());y += 66
	sc_w = ScrollContainer.new();sc_w.position = Vector2(safe.x + 158 * S(), safe.y + 62 * S());sc_w.size = Vector2(262 * S(), v.y - safe.y - safe.w - 140 * S());sc_w.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED;sc_w.mouse_filter = Control.MOUSE_FILTER_PASS;p.add_child(sc_w); var vb: = VBoxContainer.new();vb.add_theme_constant_override("separation", 5);sc_w.add_child(vb)
	for k in Weapon.T:
		var d = Weapon.T[k]; if d.c == "": continue
		var bb: = TBtn.mk(d.n, Vector2(250, 58) * S(), M.pick.bind(k));bb.sub = d.s;bb.left = true;bb.scroll = true;bb.fs = int(19 * S());vb.add_child(bb);b["w_" + k] = bb
	card = _lab("", 16, 0.88);card.position = Vector2(v.x - safe.z - 330 * S(), safe.y + 130 * S());card.size = Vector2(330 * S(), 10);card.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;card.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT;card.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.75));card.add_theme_constant_override("outline_size", 6);p.add_child(card)
	_bt(p, "mk_t", "Цель", 0, 0, 130, 54, M.set_tool.bind("t"), 1);b.mk_t.position.x -= 2 * 140 * S();_bt(p, "mk_w", "Маршрут", 0, 0, 130, 54, M.set_tool.bind("w"), 1);b.mk_w.position.x -= 140 * S();_bt(p, "clr", "Очистить", 0, 0, 130, 54, M.clear_plan, 1)
	_bt(p, "n_m", "−", 0, 0, 66, 66, M.count.bind(-1), 2);_bt(p, "n_v", "1 шт", 72, 0, 110, 66, func(): pass, 2);_bt(p, "n_p", "+", 188, 0, 66, 66, M.count.bind(1), 2)
	_bt(p, "dly", "Интервал 1 с", 266, 0, 190, 66, M.cyc_delay, 2);_bt(p, "dirb", "Заход: С", 466, 0, 170, 66, M.cyc_dir, 2);_bt(p, "add", "+ В налёт", 646, 0, 160, 66, M.add_wave, 2)
	_bt(p, "tod", "День", 0, 66, 150, 54, M.cyc_tod, 1);_bt(p, "go", "ПУСК", 0, 0, 220, 84, M.launch, 1 | 2, true);b.go.fs = int(32 * S())
	info = _lab("", 17, 0.85);info.position = Vector2(v.x * 0.5 - 200 * S(), 16);p.add_child(info)

	p = _pg("fly"); var x: = 0.0
	for q in [["c_nose", "Нос"], ["c_chase", "За целью"], ["c_phone", "Балкон"], ["c_cctv", "Камера"], ["c_dash", "Регистр."], ["c_orbit", "Облёт"]]: _bt(p, q[0], q[1], x, 0, 118, 52, M.cam_btn.bind(q[0].substr(2)));x += 124
	_bt(p, "hide", "Скрыть интерфейс", 0, 0, 196, 52, M.hide_ui, 1);_bt(p, "spd", "× 1", 202, 0, 72, 52, M.cyc_speed, 1)
	_bt(p, "man", "Ручное наведение", 0, 62, 196, 52, M.toggle_manual, 1);_bt(p, "restore", "Восстановить город", 0, 0, 220, 58, M.restore, 2);_bt(p, "newl", "Новый пуск", 0, 0, 190, 66, M.go_map, 1 | 2, true);_bt(p, "fmenu", "Меню", 228, 0, 110, 58, M.go_menu, 2)
	st1 = Stick.new();st2 = Stick.new(); var ss: = 210 * S()
	for s in [st1, st2]: s.size = Vector2(ss, ss);s.mouse_filter = Control.MOUSE_FILTER_IGNORE;p.add_child(s)
	st1.position = Vector2(safe.x + 14, v.y - ss - 22 - 66 * S());st2.position = Vector2(v.x - ss - safe.z - 14, v.y - ss - 22 - 70 * S());st1.lab = "высота / поворот";st2.lab = "наклон"

	p = _pg("set");_dim(p); var h: = _lab("Настройки", 34);h.position = Vector2(safe.x + 40, 24);p.add_child(h);y = 96
	for q in [["s_q", "Графика"], ["s_sens", "Чувствительность"], ["s_vol", "Громкость"], ["s_btn", "Размер кнопок"], ["s_inv", "Инверсия по вертикали"], ["s_fx", "Эффект съёмки"], ["s_fps", "Счётчик кадров"]]:
		var l: = _lab(q[1], 22);l.position = Vector2(safe.x + 40, (y + 14) * S());p.add_child(l);_bt(p, q[0] + "_m", "−", 330, y, 66, 58, M.set_cfg.bind(q[0], -1));_bt(p, q[0], "", 402, y, 200, 58, func(): pass);_bt(p, q[0] + "_p", "+", 608, y, 66, 58, M.set_cfg.bind(q[0], 1));y += 70
	_bt(p, "s_back", "Готово", 0, 0, 200, 66, M.close_set, 1 | 2, true)
	var gi: = _lab(M.gpu_info(), 15, 0.6);gi.position = Vector2(safe.x + 40, v.y - 96);p.add_child(gi)
	if M.off_list() != "": _bt(p, "s_all", "Включить отключённое", 0, 76, 300, 66, M.retry_all, 1 | 2)

	p = _pg("auth");_dim(p);h = _lab("Авторы и источники", 34);h.position = Vector2(safe.x + 40, 24);p.add_child(h)
	var sc: = ScrollContainer.new();sc.position = Vector2(safe.x + 40, 84);sc.size = Vector2(v.x - 300 * S() - 60, v.y - 110);p.add_child(sc); var tx: = _lab(FileAccess.get_file_as_string("res://assets/authors.txt"), 17, 0.85);tx.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;tx.custom_minimum_size.x = sc.size.x - 20;sc.add_child(tx)
	_bt(p, "a_back", "Назад", 0, 0, 200, 66, show_page.bind("menu"), 1 | 2, true)

	p = _pg("maps");_dim(p);h = _lab("Выбор карты", 34);h.position = Vector2(safe.x + 40, 24);p.add_child(h)
	var ms: = ScrollContainer.new();ms.position = Vector2(safe.x + 40, 90);ms.size = Vector2(620 * S(), v.y - 90 - safe.w);ms.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED;ms.mouse_filter = Control.MOUSE_FILTER_PASS;p.add_child(ms); var mv: = VBoxContainer.new();mv.add_theme_constant_override("separation", 8);ms.add_child(mv)
	var i: = 0
	for f in M.map_list():
		var bb: = TBtn.mk(M.map_name(f), Vector2(600, 74) * S(), M.use_map.bind(f));bb.left = true;bb.scroll = true;bb.fs = int(24 * S());bb.on = f == M.cfg.map;bb.sub = ("небольшой район" if f == "" else "большой город, 18 × 14 км · © OpenStreetMap contributors" if f == M.BIG else "своя карта") + (" · выбрана" if f == M.cfg.map else "");mv.add_child(bb);b["map_%d" % i] = bb
		if f != "" and f != M.BIG: var db: = TBtn.mk("Удалить" if M.del_ask != f else "Точно?", Vector2(110, 50) * S(), M.del_map.bind(f), M.del_ask == f);db.fs = int(17 * S());db.position = Vector2(478, 12) * S();bb.hole = 120 * S();bb.add_child(db);b["del_%d" % i] = db
		i += 1
	_bt(p, "m_load", "Загрузить .blend", 0, 90, 300, 78, M.pick_blend, 1, true); var tip: = _lab("Карта Blender из памяти телефона.\nДома можно рушить, как в основном городе.\nБольшая карта готовится пару минут, один раз.", 15, 0.65);tip.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART;tip.position = Vector2(v.x - safe.z - 300 * S(), safe.y + 182 * S());tip.size = Vector2(300 * S(), 10);p.add_child(tip)
	_bt(p, "maps_back", "Назад", 0, 0, 200, 66, M.go_menu, 1 | 2)

	p = _pg("imp"); var ib: = ColorRect.new();ib.color = Color(0.03, 0.032, 0.035);ib.set_anchors_preset(Control.PRESET_FULL_RECT);ib.mouse_filter = Control.MOUSE_FILTER_IGNORE;p.add_child(ib);h = _lab("Загрузка карты", 34);h.position = Vector2(safe.x + 40, 24);p.add_child(h)
	imp_l = _lab("Открываю файл…", 24);imp_l.position = Vector2(v.x * 0.5 - 300, v.y * 0.42);imp_l.size = Vector2(600, 30);imp_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;p.add_child(imp_l)
	for q in 2: var br: = ColorRect.new();br.color = Color(1, 1, 1, 0.12) if q == 0 else Color(0.8, 0.25, 0.15);br.position = Vector2(v.x * 0.5 - 300, v.y * 0.42 + 52);br.size = Vector2(600, 8);br.mouse_filter = Control.MOUSE_FILTER_IGNORE;p.add_child(br);imp_b = br
	imp_k = imp_k; var it: = _lab("Не закрывайте игру, пока карта готовится", 16, 0.6);it.position = Vector2(v.x * 0.5 - 300, v.y * 0.42 + 76);it.size = Vector2(600, 20);it.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER;p.add_child(it)
	_bt(p, "imp_x", "Отменить", 0, 0, 200, 66, M.imp_cancel, 1 | 2)
	if page != "": show_page(page)
func _dim(p: Control) -> void : var c: = ColorRect.new();c.color = Color(0.02, 0.022, 0.025, 0.86);c.set_anchors_preset(Control.PRESET_FULL_RECT);c.mouse_filter = Control.MOUSE_FILTER_IGNORE;p.add_child(c)
var mr: = false
func show_page(n: String) -> void :
	if n != page: toast_t = 0.0; if n == "maps" and not mr: mr = true;rebuild();mr = false
	page = n
	for k in pages: pages[k].visible = (k == n) and not hidden_
	refresh()
func say(t: String, s: = 2.6) -> void : toast.text = t;toast_t = s;toast.reset_size(); var v: = root.get_viewport_rect().size;toast.position = Vector2((v.x - toast.get_minimum_size().x) * 0.5, v.y * 0.68)
func refresh() -> void : if G.main: G.main.sync_ui()
func step(rdt: float) -> void :
	toast_t -= rdt;toast.modulate.a = clampf(toast_t * 2, 0, 1);over.queue_redraw()
	pm.set_shader_parameter("expo", G.cam.expo);pm.set_shader_parameter("t", fmod(G.cam.t, 1000));pm.set_shader_parameter("mode", G.cam.pf if page != "map" else 5);pm.set_shader_parameter("shake", G.cam.shake);pm.set_shader_parameter("res", Vector2(get_viewport().get_visible_rect().size) * float(get_viewport().scaling_3d_scale));pm.set_shader_parameter("amount", G.main.cfg.fx)
	var vs: = root.get_viewport_rect().size; var wv: = Vector4.ZERO; var tw: float = G.time - G.fx.wave_t if G.fx else 9.0
	if tw < 1.2 and not G.cam.is_position_behind(G.fx.wave_p):
		var ds: float = maxf(G.cam.global_position.distance_to(G.fx.wave_p), 1); var R: float = 343.0 * tw + G.fx.wave_r * 1.5; var sp: Vector2 = G.cam.unproject_position(G.fx.wave_p) / vs
		if R < ds * 0.985: wv = Vector4(sp.x, sp.y, tan(asin(R / ds)) / tan(deg_to_rad(G.cam.fov * 0.5)) * 0.5, clampf(G.fx.wave_r * 7.0 / (R + 4.0), 0, 1) * 0.042)
	pm.set_shader_parameter("wave", wv);pm.set_shader_parameter("aspect", vs.x / vs.y)
	var w = G.cam.w;pm.set_shader_parameter("signal", w.signal_q() if w and is_instance_valid(w) and w.k == "fpv" and G.cam.mode == "nose" else 1.0)
class Overlay extends Control:
	func _t(p: Vector2, s: String, z: int, c: Color, al: = HORIZONTAL_ALIGNMENT_LEFT, w: = -1.0) -> void : var f: = get_theme_default_font();draw_string_outline(f, p, s, al, w, z, 4, Color(0, 0, 0, 0.6 * c.a));draw_string(f, p, s, al, w, z, c)
	func _draw() -> void :
		var u: Ui = G.ui; if not G.cam or G.city == null or G.city.sun == null: return
		var v: = size; var wh: = Color(1, 1, 1, 0.85); var cam: Cam = G.cam; var M = G.main
		if u.page == "map":
			var pr: = func(p: Vector3) -> Vector2: return cam.unproject_position(p)
			for e in M.plan + [{"type": M.sel, "tg": M.target, "way": M.way, "n": M.num, "dir": M.dir, "cur": true}]:
				if e.tg == null: continue
				var a: float = e.dir * PI / 2; var pts: = [];pts.append_array(e.way);pts.append(e.tg); var col: = Color(1, 0.33, 0.22) if e.has("cur") else Color(1, 0.75, 0.35, 0.8); var f3: Vector3 = pts[0]; var s: = f3 + Vector3(sin(a), 0, cos(a)) * (130.0 if Weapon.T[e.type].k in ["fpv", "drop"] else 620.0); var last: Vector2 = pr.call(s)
				for q in pts: var n: Vector2 = pr.call(q);draw_dashed_line(last, n, col * Color(1, 1, 1, 0.8), 2.5, 9);last = n
				for q in e.way: draw_circle(pr.call(q), 7, Color(0.1, 0.1, 0.1, 0.8));draw_arc(pr.call(q), 7, 0, TAU, 20, col, 2.5, true)
				var t: Vector2 = pr.call(e.tg);draw_arc(t, 17, 0, TAU, 32, col, 2.5, true);draw_circle(t, 3, col);for q in 4: var dd: = Vector2.from_angle(q * PI / 2);draw_line(t + dd * 12, t + dd * 25, col, 2.5)
				var r: float = maxf(Weapon.spec(e.type).r0 * 2, maxf(Weapon.T[e.type].get("err", 0.0), Weapon.T[e.type].get("cr", 0.0)));draw_arc(t, r * v.y / cam.mapz, 0, TAU, 40, Color(col.r, col.g, col.b, 0.35), 1.5, true);_t(t + Vector2(24, -12), "%s ×%d" % [Weapon.T[e.type].n, e.n], 16, wh)
			return
		if u.page != "fly" and not u.hidden_: return
		if G.main.cfg.fps and not u.hidden_: _t(Vector2(v.x * 0.5 - 30, v.y - 14), "%d к/с" % Engine.get_frames_per_second(), 14, Color(1, 1, 1, 0.6))
		var w = cam.w; var alive: bool = w != null and is_instance_valid(w) and w.state != "dead"
		if cam.mode == "cctv": _t(Vector2(24, v.y - 26), "КАМ 07  ДВОР", 20, wh);_t(Vector2(v.x - 300, v.y - 26), "14-09  16:%02d:%02d" % [int(cam.t / 60) % 60 + 12, int(cam.t) % 60], 20, wh)
		elif cam.mode == "dash": _t(Vector2(24, v.y - 26), "14.09  16:%02d:%02d   0 км/ч" % [int(cam.t / 60) % 60 + 12, int(cam.t) % 60], 18, Color(1, 0.9, 0.55, 0.85))
		elif cam.mode == "nose" and alive:
			var c: = v * 0.5; var al: float = w.global_position.y - (G.city.ghw(w.global_position.x, w.global_position.z) if G.city.big else 0.0); var ds: float = w.global_position.distance_to(w.target)
			if w.k == "fpv":
				draw_line(c - Vector2(14, 0), c + Vector2(14, 0), wh, 2);draw_line(c - Vector2(0, 14), c + Vector2(0, 14), wh, 2)
				_t(Vector2(v.x * 0.29, v.y * 0.8), "%.1fV" % (16.8 * 0.8 + w.bat * 0.0336), 22, wh);_t(Vector2(v.x * 0.29, v.y * 0.85), "%d%%" % int(w.bat), 20, wh);_t(Vector2(v.x * 0.63, v.y * 0.8), "%d км/ч" % int(w.speed * 3.6), 22, wh);_t(Vector2(v.x * 0.63, v.y * 0.85), "ВЫС %d" % int(al), 20, wh);_t(Vector2(c.x - 110, v.y * 0.2), "СИГНАЛ %d%%" % int(w.signal_q() * 100), 18, wh, HORIZONTAL_ALIGNMENT_CENTER, 220)
				var tp: = cam.unproject_position(w.target + Vector3(0, 2, 0)); if not cam.is_position_behind(w.target): draw_arc(tp, 12, 0, TAU, 20, Color(1, 0.4, 0.3, 0.7), 2);_t(tp + Vector2(16, 5), "%d м" % int(ds), 16, Color(1, 0.6, 0.5, 0.85))
			else:
				for q in [Vector2(-1, -1), Vector2(1, -1), Vector2(1, 1), Vector2(-1, 1)]: var o: Vector2 = c + q * Vector2(74, 52);draw_line(o, o - q * Vector2(24, 0), wh, 1.6);draw_line(o, o - q * Vector2(0, 18), wh, 1.6)
				draw_line(c - Vector2(8, 0), c + Vector2(8, 0), wh, 1.4);draw_line(c - Vector2(0, 8), c + Vector2(0, 8), wh, 1.4);_t(Vector2(v.x * 0.22, v.y * 0.5), "V %d" % int(w.speed * 3.6), 18, wh);_t(Vector2(v.x * 0.74, v.y * 0.5), "H %d" % int(al), 18, wh);_t(Vector2(c.x - 60, v.y * 0.72), "D %d" % int(ds), 18, wh, HORIZONTAL_ALIGNMENT_CENTER, 120)
