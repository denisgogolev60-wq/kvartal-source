class_name G

static var main;static var city;static var fx;static var snd;static var rubble;static var debris;static var cam;static var ui
static var time: = 0.0
static var wind: = Vector3(1.6, 0, 0.6)
static var night: = 0.0
static var rng: = RandomNumberGenerator.new()
const BW: = 3.2
const FH: = 2.8
const BASE: = 0.6
const Q: = [
	{"name": "Низкое", "near": 95.0, "scale": 0.72, "puffs": 320, "shards": 1500, "bodies": 36, "settled": 700, "soft": false, "shadow": 70.0, "splits": 0, "bshadow": false, "tree_near": 13.0, "prop": 150.0, "grass": 1800, "grass_r": 18.0}, 
	{"name": "Среднее", "near": 150.0, "scale": 0.92, "puffs": 600, "shards": 3500, "bodies": 70, "settled": 1600, "soft": false, "shadow": 105.0, "splits": 1, "bshadow": false, "tree_near": 25.0, "prop": 230.0, "grass": 5200, "grass_r": 28.0}, 
	{"name": "Высокое", "near": 240.0, "scale": 1.0, "puffs": 1050, "shards": 7000, "bodies": 130, "settled": 3600, "soft": true, "shadow": 190.0, "splits": 1, "bshadow": true, "tree_near": 40.0, "prop": 380.0, "grass": 16000, "grass_r": 44.0}]
static var ql: = 1
static var off: = {}
static func q(k):
	if k == "near" and off.has("near"): return -1000.0
	if k == "scale" and off.has("scale"): return 1.0
	if k == "soft" and off.has("soft"): return false
	return Q[ql][k]
static func h(a: int, b: int, c: int = 0) -> float:
	var x: = (a * 374761393 + b * 668265263 + c * 2147483647 * 31 + 1274126177) & 2147483647
	x = ((x ^ (x >> 13)) * 1274126177) & 2147483647
	return float((x ^ (x >> 16)) & 65535) / 65536.0
static func load_msh(path: String) -> ArrayMesh:
	var f: = FileAccess.open(path, FileAccess.READ); var uv: = path.ends_with("uv")
	var nv: = f.get_32(); var ni: = f.get_32()
	var a: = [];a.resize(Mesh.ARRAY_MAX)
	a[Mesh.ARRAY_VERTEX] = f.get_buffer(nv * 12).to_vector3_array();a[Mesh.ARRAY_NORMAL] = f.get_buffer(nv * 12).to_vector3_array()
	a[Mesh.ARRAY_COLOR] = f.get_buffer(nv * 16).to_color_array()
	if uv: a[Mesh.ARRAY_TEX_UV] = f.get_buffer(nv * 8).to_vector2_array()
	a[Mesh.ARRAY_INDEX] = f.get_buffer(ni * 4).to_int32_array()
	var m: = ArrayMesh.new();m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a);return m
