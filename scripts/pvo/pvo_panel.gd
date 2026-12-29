extends Control
const Rules = preload("res://scripts/pvo/pvo_rules.gd")
const TEAL := Color(0.24, 0.92, 0.83)
const BACK := Color(0.055, 0.08, 0.10, 0.96)
const WHITE := Color(0.95, 0.97, 0.98)
var manager: Node
var panel_rect := Rect2()
var toggle_rect := Rect2()
var content_rect := Rect2()
var buttons: Array = []
var card_rects: Array = []
var drag_id := -2
var drag_kind := -1
var press_at := Vector2.ZERO
var pointer := Vector2.ZERO
var press_action := ""
var scroll := 0.0
var scroll_at := 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func refresh() -> void:
	queue_redraw()

func _process(_delta: float) -> void:
	if not G.ui:
		return
	visible = G.ui.page in ["map", "fly"] and not G.ui.hidden_
	if G.ui.card and is_instance_valid(G.ui.card):
		G.ui.card.visible = G.ui.page == "map" and not manager.expanded
	if visible:
		queue_redraw()
	else:
		drag_id = -2
		drag_kind = -1
		press_action = ""

func _box(rect: Rect2, fill: Color, stroke: Color = Color.TRANSPARENT) -> void:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = stroke
	style.set_border_width_all(1)
	style.set_corner_radius_all(7)
	draw_style_box(style, rect)

func _text(pos: Vector2, value: String, font_size: int = 17, color: Color = WHITE, width: float = -1.0, align: HorizontalAlignment = HORIZONTAL_ALIGNMENT_LEFT) -> void:
	draw_string(get_theme_default_font(), pos, value, align, width, font_size, color)

func _button(rect: Rect2, label: String, id: String, current: bool = false) -> void:
	_box(rect, Color(0.12, 0.23, 0.25, 0.98) if current else Color(0.105, 0.13, 0.15, 0.97), TEAL if current else Color(0.24, 0.31, 0.34))
	_text(rect.position + Vector2(3, rect.size.y * 0.5 + 6), label, 16, TEAL if current else WHITE, rect.size.x - 6, HORIZONTAL_ALIGNMENT_CENTER)
	buttons.append({"rect":rect, "id":id})

func _draw() -> void:
	buttons.clear()
	card_rects.clear()
	if not manager or not G.ui or not G.cam:
		return
	if G.ui.page == "map":
		_draw_map()
	elif G.ui.page == "fly":
		_draw_status()

func _draw_map() -> void:
	var safe: Vector4 = G.ui.safe
	var right := size.x - safe.z
	var scale: float = maxf(1.0, float(G.main.cfg.btn))
	var w := 300.0
	var top: float = safe.y + 124.0 * scale
	var bottom: float = size.y - safe.w - 88.0 * scale
	toggle_rect = Rect2(right - 150.0 * scale - 182, safe.y + 66.0 * scale, 174, 48)
	_button(toggle_rect, "ПВО · %d     %s" % [manager.units.size(), "▾" if manager.expanded else "▸"], "toggle", manager.expanded)
	for i in manager.units.size():
		var u: Dictionary = manager.units[i]
		var pos: Vector2 = G.cam.unproject_position(u.at)
		# Кольцо показывает настоящую дальность в масштабе карты.
		var edge: Vector2 = G.cam.unproject_position(u.at + Vector3(Rules.CATALOG[u.kind].range, 0, 0))
		var radius: float = maxf(14.0, pos.distance_to(edge))
		if i == manager.selected or manager.expanded:
			draw_circle(pos, radius, Color(0.12, 0.85, 0.72, 0.10))
			draw_arc(pos, radius, 0, TAU, 96, Color(TEAL, 0.7), 2.0, true)
			var ray := Vector2.from_angle(u.angle - PI / 2.0) * radius
			draw_line(pos, pos + ray, TEAL, 2.0, true)
		draw_circle(pos, 11, Color(0.02, 0.12, 0.15, 0.96))
		draw_arc(pos, 10, 0, TAU, 24, TEAL, 2.0, true)
		_text(pos + Vector2(-9, 5), str(u.kind + 1), 13, WHITE, 18, HORIZONTAL_ALIGNMENT_CENTER)
	for p in manager.markers:
		var pos: Vector2 = G.cam.unproject_position(p)
		draw_circle(pos, 6, Color(1.0, 0.65, 0.22, 0.85))
		draw_line(pos - Vector2(9, 0), pos + Vector2(9, 0), Color(1, 0.75, 0.3), 1.5)
		draw_line(pos - Vector2(0, 9), pos + Vector2(0, 9), Color(1, 0.75, 0.3), 1.5)
	if not manager.expanded:
		panel_rect = Rect2()
		return
	panel_rect = Rect2(right - w, top, w, maxf(100.0, bottom - top))
	_box(panel_rect, BACK, Color(0.24, 0.42, 0.43))
	var header := "Перетащи карточку или выбери её"
	if manager.armed >= 0:
		header = "Коснись карты для установки"
	elif manager.selected >= 0:
		header = Rules.CATALOG[manager.units[manager.selected].kind].name
	_text(panel_rect.position + Vector2(10, 22), header, 14, TEAL)
	content_rect = Rect2(panel_rect.position + Vector2(8, 32), Vector2(w - 16, maxf(48, panel_rect.size.y - 92)))
	var max_scroll := maxf(0.0, Rules.CATALOG.size() * 51.0 - content_rect.size.y)
	scroll = clampf(scroll, 0, max_scroll)
	for i in Rules.CATALOG.size():
		var r := Rect2(content_rect.position + Vector2(0, i * 51.0 - scroll), Vector2(content_rect.size.x, 48))
		if r.position.y < content_rect.position.y - 0.1 or r.end.y > content_rect.end.y + 0.1:
			continue
		var item: Dictionary = Rules.CATALOG[i]
		var count := 0
		for u in manager.units:
			if u.kind == i:
				count += 1
		_box(r, Color(0.11, 0.23, 0.25) if manager.armed == i else Color(0.10, 0.14, 0.17), TEAL if manager.armed == i else Color(0.20, 0.28, 0.30))
		_text(r.position + Vector2(9, 19), item.name, 16)
		_text(r.position + Vector2(9, 37), "%d м  ·  заряды %d  ·  стоит %d" % [int(item.range), item.charge, count], 13, Color(0.64, 0.78, 0.79))
		card_rects.append({"rect":r, "kind":i})
	var y: float = panel_rect.end.y - 54
	var bw := (w - 22.0) / 2.0
	if manager.selected >= 0:
		_button(Rect2(panel_rect.position.x + 8, y, bw, 48), "Повернуть", "rotate")
		_button(Rect2(panel_rect.position.x + 14 + bw, y, bw, 48), "Удалить", "remove")
	else:
		_button(Rect2(panel_rect.position.x + 8, y, bw, 48), "Отмена", "cancel")
		_button(Rect2(panel_rect.position.x + 14 + bw, y, bw, 48), "Очистить ПВО", "clear")
	if drag_kind >= 0 and not panel_rect.has_point(pointer) and pointer.distance_to(press_at) > 14.0:
		draw_circle(pointer, 18, Color(TEAL, 0.2))
		draw_arc(pointer, 18, 0, TAU, 24, TEAL, 2)

func _draw_status() -> void:
	if not manager.active and not manager.has_results:
		return
	var right: float = size.x - G.ui.safe.z
	var r := Rect2(right - 295, G.ui.safe.y + 120, 295, 228)
	_box(r, BACK, Color(0.24, 0.42, 0.43))
	_text(r.position + Vector2(12, 25), "Итоги налёта" if manager.has_results else "ПВО · защита", 19, TEAL)
	var remaining := 0
	for unit in manager.units:
		remaining += int(unit.ammo)
	var values := [
		"Сбито: %d   Прорвалось: %d" % [manager.intercepted, manager.passed],
		"Ложные: %d   Отведено РЭБ: %d" % [manager.decoys, manager.diverted],
		"Поражено домов: %s" % (str(manager.buildings_changed.size()) if manager.building_count_available else "нет ID"),
		"Отмечено падений: %d" % manager.markers.size(),
		"Промахов: %d" % manager.missed,
		"Заряды ПВО: %d" % remaining,
		"Последнее: " + (manager.last_zone if manager.last_zone != "" else "—")
	]
	for i in values.size():
		_text(r.position + Vector2(12, 53 + i * 24), values[i], 15)
	var bw := (r.size.x - 6.0) / 2.0
	_button(Rect2(r.position.x, r.end.y + 6, bw, 48), "К сбитой", "wreck")
	_button(Rect2(r.position.x + bw + 6, r.end.y + 6, bw, 48), "К ПВО", "watch")

func _press(p: Vector2, index: int) -> void:
	for c in card_rects:
		if c.rect.has_point(p):
			drag_kind = c.kind
			drag_id = index
			press_at = p
			pointer = p
			scroll_at = scroll
			get_viewport().set_input_as_handled()
			return
	for b in buttons:
		if b.rect.has_point(p):
			press_action = b.id
			drag_id = index
			press_at = p
			get_viewport().set_input_as_handled()
			return
	if manager.expanded and panel_rect.has_point(p):
		drag_id = index
		press_action = "panel"
		press_at = p
		scroll_at = scroll
		get_viewport().set_input_as_handled()

func _move(p: Vector2, index: int) -> void:
	if drag_id != index:
		return
	pointer = p
	if panel_rect.has_point(p) and (drag_kind >= 0 or press_action == "panel"):
		scroll = maxf(0, scroll_at - (p.y - press_at.y))
	get_viewport().set_input_as_handled()

func _release(p: Vector2, index: int) -> void:
	if drag_id != index:
		return
	get_viewport().set_input_as_handled()
	if drag_kind >= 0:
		if not panel_rect.has_point(p) and not toggle_rect.has_point(p):
			manager.select_kind(drag_kind)
			G.main.pvo_drop(p)
		elif p.distance_to(press_at) < 15.0:
			manager.select_kind(drag_kind)
	elif p.distance_to(press_at) < 15.0:
		match press_action:
			"toggle":
				manager.expanded = not manager.expanded
				if not manager.expanded:
					manager.cancel_placement()
			"rotate": manager.rotate_selected()
			"remove": manager.remove_selected()
			"clear": manager.clear_layout()
			"cancel": manager.cancel_placement()
			"wreck": manager.watch_wreck()
			"watch": manager.watch_defense()
	drag_id = -2
	drag_kind = -1
	press_action = ""
	refresh()

func _input(event: InputEvent) -> void:
	if not visible or not manager or not G.ui or G.ui.page not in ["map", "fly"]:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			if drag_id == -2:
				_press(event.position, event.index)
		else:
			_release(event.position, event.index)
	elif event is InputEventScreenDrag:
		_move(event.position, event.index)
	elif not Input.emulate_touch_from_mouse and event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_press(event.position, -1)
			else:
				_release(event.position, -1)
		elif panel_rect.has_point(event.position) and event.pressed and event.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			scroll = maxf(0, scroll + (51 if event.button_index == MOUSE_BUTTON_WHEEL_DOWN else -51))
			get_viewport().set_input_as_handled()
	elif not Input.emulate_touch_from_mouse and event is InputEventMouseMotion:
		_move(event.position, -1)
