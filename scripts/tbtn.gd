class_name TBtn extends Control

signal tap
var text: = "":
	set(v): text = v;queue_redraw()
var sub: = "":
	set(v): sub = v;queue_redraw()
var on: = false:
	set(v): on = v;queue_redraw()
var accent: = false; var fs: = 22; var idx: = -1
var disabled: = false:
	set(v): disabled = v;queue_redraw()
var hole: = 0.0; var left: = false; var scroll: = false; var pp: = Vector2.ZERO; var moved: = false; var s0: = 0
static func mk(t: String, sz: Vector2, f: Callable, acc: = false) -> TBtn: var b: = TBtn.new();b.text = t;b.custom_minimum_size = sz;b.size = sz;b.accent = acc;b.tap.connect(f);b.mouse_filter = Control.MOUSE_FILTER_IGNORE;return b
func _input(e: InputEvent) -> void :
	if scroll and idx >= 0 and e is InputEventScreenDrag and e.index == idx:
		if absf(e.position.y - pp.y) > 14: moved = true
		if moved: var c: = get_parent().get_parent() as ScrollContainer;c.scroll_vertical = s0 - int((e.position.y - pp.y) / get_global_transform_with_canvas().get_scale().y)
		return
	if not is_visible_in_tree() or not e is InputEventScreenTouch: return
	var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position; var ins: = Rect2(Vector2.ZERO, size).grow(3).has_point(p)
	if hole > 0 and p.x > size.x - hole: ins = false
	var par: = get_parent()
	while par:
		if par is Control and par.clip_contents and not par.get_global_rect().has_point(e.position): ins = false
		par = par.get_parent()
	if e.pressed and ins and idx < 0: idx = e.index;pp = e.position;moved = false;s0 = get_parent().get_parent().scroll_vertical if scroll else 0;get_viewport().set_input_as_handled();queue_redraw()
	elif not e.pressed and e.index == idx:
		idx = -1;get_viewport().set_input_as_handled();queue_redraw()
		if ins and not disabled and not moved:
			if G.snd: G.snd.ui()
			tap.emit()
func _draw() -> void :
	var r: = Rect2(Vector2.ZERO, size); var sb: = StyleBoxFlat.new();sb.set_corner_radius_all(7);sb.anti_aliasing = true
	sb.bg_color = Color(0.055, 0.06, 0.065, 0.74) if not accent else Color(0.62, 0.16, 0.1, 0.95)
	if on: sb.bg_color = Color(0.8, 0.8, 0.78, 0.94)
	if idx >= 0: sb.bg_color = sb.bg_color.lightened(0.22)
	if disabled: sb.bg_color.a *= 0.45
	sb.border_color = Color(1, 1, 1, 0.13);sb.set_border_width_all(1);draw_style_box(sb, r)
	var f: = get_theme_default_font(); var c: = Color(0.93, 0.93, 0.91) if not on else Color(0.06, 0.06, 0.06); if disabled: c.a = 0.4
	var s: = int(fs * size.y / custom_minimum_size.y) if custom_minimum_size.y > 0 else fs; var w: = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	while w > size.x - 12 - hole - (14.0 if left else 0.0) and s > 10: s -= 1;w = f.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x
	var y: = size.y * 0.5 + s * 0.36 - (s * 0.42 if sub != "" else 0.0);draw_string(f, Vector2(14.0 if left else (size.x - w) * 0.5, y), text, HORIZONTAL_ALIGNMENT_LEFT, -1, s, c)
	if sub != "": var s2: = int(s * 0.68); var w2: = f.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, s2).x;c.a *= 0.62;draw_string(f, Vector2(14.0 if left else (size.x - w2) * 0.5, y + s * 0.95), sub, HORIZONTAL_ALIGNMENT_LEFT, -1, s2, c)
