class_name Tpl

var v: = PackedVector3Array(); var n: = PackedVector3Array(); var uv: = PackedVector2Array(); var c: = PackedColorArray()
var gv: = PackedVector3Array(); var gn: = PackedVector3Array(); var guv: = PackedVector2Array(); var gc: = PackedColorArray()
static func lc(r: float, g: float, b: float, layer: int) -> Color: return Color(r, g, b, layer / 31.0)
static func tn(col: Color, k: float) -> Color: return Color(minf(col.r * k, 1), minf(col.g * k, 1), minf(col.b * k, 1), col.a)
static func ly(col: Color, l: int) -> Color: return Color(col.r, col.g, col.b, l / 31.0)

func quad(a: Vector3, b: Vector3, cc: Vector3, d: Vector3, col: Color, col2 = null) -> void :
	var nn: = (b - a).cross(cc - a);
	if nn.length_squared() < 1e-09: nn = (cc - a).cross(d - a)
	nn = nn.normalized()
	v.append(a);v.append(b);v.append(cc);v.append(d)
	for i in 4: n.append(nn)
	var an: = nn.abs()
	for p in [a, b, cc, d]:
		if an.y > an.x and an.y > an.z: uv.append(Vector2(p.x, p.z))
		elif an.x > an.z: uv.append(Vector2(p.z, p.y))
		else: uv.append(Vector2(p.x, p.y))
	var e: Color = col if col2 == null else col2
	c.append(col);c.append(col);c.append(e);c.append(e)

func rz(x0: float, y0: float, x1: float, y1: float, z: float, col: Color, col2 = null) -> void : quad(Vector3(x0, y0, z), Vector3(x1, y0, z), Vector3(x1, y1, z), Vector3(x0, y1, z), col, col2)
func box(a: Vector3, b: Vector3, col: Color, skip: = 0) -> void :
	if not skip & 32: quad(Vector3(a.x, a.y, b.z), Vector3(b.x, a.y, b.z), Vector3(b.x, b.y, b.z), Vector3(a.x, b.y, b.z), col)
	if not skip & 16: quad(Vector3(b.x, a.y, a.z), Vector3(a.x, a.y, a.z), Vector3(a.x, b.y, a.z), Vector3(b.x, b.y, a.z), col)
	if not skip & 2: quad(Vector3(b.x, a.y, b.z), Vector3(b.x, a.y, a.z), Vector3(b.x, b.y, a.z), Vector3(b.x, b.y, b.z), col)
	if not skip & 1: quad(Vector3(a.x, a.y, a.z), Vector3(a.x, a.y, b.z), Vector3(a.x, b.y, b.z), Vector3(a.x, b.y, a.z), col)
	if not skip & 8: quad(Vector3(a.x, b.y, b.z), Vector3(b.x, b.y, b.z), Vector3(b.x, b.y, a.z), Vector3(a.x, b.y, a.z), col)
	if not skip & 4: quad(Vector3(a.x, a.y, a.z), Vector3(b.x, a.y, a.z), Vector3(b.x, a.y, b.z), Vector3(a.x, a.y, b.z), tn(col, 0.55))
func glass(a: Vector3, b: Vector3, cc: Vector3, d: Vector3, w: float, hh: float, sashes: int, white: float) -> void :
	var nn: = (b - a).cross(cc - a).normalized()
	gv.append(a);gv.append(b);gv.append(cc);gv.append(d)
	for i in 4: gn.append(nn);gc.append(Color(w / 4.0, hh / 4.0, white, sashes / 8.0))
	guv.append(Vector2(0, 0));guv.append(Vector2(1, 0));guv.append(Vector2(1, 1));guv.append(Vector2(0, 1))

func wall_hole(w: float, hh: float, x0: float, y0: float, x1: float, y1: float, col: Color, sash: int, white: float, dep: = 0.17) -> void :
	rz(0, 0, w, y0, 0, col);rz(0, y1, w, hh, 0, col);rz(0, y0, x0, y1, 0, col);rz(x1, y0, w, y1, 0, col)
	var r: = ly(tn(col, 0.8), 15); var dk: = ly(tn(col, 0.42), 15)
	quad(Vector3(x0, y0, 0), Vector3(x0, y0, - dep), Vector3(x0, y1, - dep), Vector3(x0, y1, 0), r)
	quad(Vector3(x1, y0, - dep), Vector3(x1, y0, 0), Vector3(x1, y1, 0), Vector3(x1, y1, - dep), r)
	quad(Vector3(x0, y1, - dep), Vector3(x1, y1, - dep), Vector3(x1, y1, 0), Vector3(x0, y1, 0), dk)
	quad(Vector3(x0 - 0.03, y0, 0.07), Vector3(x1 + 0.03, y0, 0.07), Vector3(x1 + 0.03, y0 + 0.03, - dep), Vector3(x0 - 0.03, y0 + 0.03, - dep), lc(0.55, 0.56, 0.56, 12))
	quad(Vector3(x0 - 0.03, y0 - 0.03, 0.07), Vector3(x1 + 0.03, y0 - 0.03, 0.07), Vector3(x1 + 0.03, y0, 0.07), Vector3(x0 - 0.03, y0, 0.07), lc(0.4, 0.4, 0.4, 12))
	glass(Vector3(x0, y0, - dep), Vector3(x1, y0, - dep), Vector3(x1, y1, - dep), Vector3(x0, y1, - dep), x1 - x0, y1 - y0, sash, white)
func add(t: Tpl) -> void : v.append_array(t.v);n.append_array(t.n);uv.append_array(t.uv);c.append_array(t.c);gv.append_array(t.gv);gn.append_array(t.gn);guv.append_array(t.guv);gc.append_array(t.gc)
