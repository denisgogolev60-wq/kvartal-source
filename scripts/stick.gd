class_name Stick extends Control
var v: = Vector2.ZERO; var idx: = -1; var o: = Vector2.ZERO; var lab: = ""
func _input(e: InputEvent) -> void :
	if not is_visible_in_tree(): return
	if e is InputEventScreenTouch:
		var p: Vector2 = get_global_transform_with_canvas().affine_inverse() * e.position
		if e.pressed and idx < 0 and Rect2(Vector2.ZERO, size).has_point(p): idx = e.index;_mv(p);get_viewport().set_input_as_handled()
		elif not e.pressed and e.index == idx: idx = -1;v = Vector2.ZERO;queue_redraw();get_viewport().set_input_as_handled()
	elif e is InputEventScreenDrag and e.index == idx: _mv(get_global_transform_with_canvas().affine_inverse() * e.position);get_viewport().set_input_as_handled()
func _mv(p: Vector2) -> void :
	v = ((p - size * 0.5) / (size.x * 0.4)).limit_length(1);v.y = - v.y; var m: = v.length(); if m < 0.06: v = Vector2.ZERO
	queue_redraw()
func _draw() -> void :
	var c: = size * 0.5;draw_circle(c, size.x * 0.44, Color(0, 0, 0, 0.2));draw_arc(c, size.x * 0.44, 0, TAU, 48, Color(1, 1, 1, 0.3), 1.5, true);draw_circle(c + Vector2(v.x, - v.y) * size.x * 0.34, size.x * 0.145, Color(1, 1, 1, 0.42));draw_string(get_theme_default_font(), Vector2(0, size.y + 4), lab, HORIZONTAL_ALIGNMENT_CENTER, size.x, 14, Color(1, 1, 1, 0.5))
