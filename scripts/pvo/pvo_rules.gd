extends RefCounted
## Arcade balancing only: no correspondence to real equipment or measured ranges.
const MAX_UNITS := 24
const MAX_PARTS := 24
const MAX_MARKERS := 80
const CATALOG := [
	{"name":"Огневая группа", "charge":6, "style":"tracer", "ring":32.0},
	{"name":"Переносной комплекс", "charge":3, "style":"pulse", "ring":40.0},
	{"name":"Зенитная установка", "charge":8, "style":"tracer", "ring":48.0},
	{"name":"Ракетный комплекс", "charge":5, "style":"pulse", "ring":56.0},
	{"name":"Щит дальнего действия", "charge":4, "style":"pulse", "ring":64.0},
	{"name":"РЭБ", "charge":4, "style":"jam", "ring":52.0},
	{"name":"Дрон-перехватчик", "charge":1, "style":"pulse", "ring":44.0},
]
const HIT_CHANCE := 0.55
const ATTEMPT_INTERVAL := 1.6
const ZONES := ["Крыло", "Двигатель", "Корпус", "Нос", "Вспышка"]
static func unit(kind: int, at: Vector3) -> Dictionary:
	return {"kind":kind, "at":at, "angle":0.0, "ammo":CATALOG[kind].charge}

static func pack(units: Array) -> Array:
	var out: Array = []
	for item in units:
		var p: Vector3 = item.at
		out.append({"kind":item.kind, "x":p.x, "y":p.y, "z":p.z, "angle":item.angle})
	return out

static func unpack(data: Variant) -> Array:
	var out: Array = []
	if not data is Array:
		return out
	for item in data:
		if out.size() >= MAX_UNITS:
			break
		if not item is Dictionary:
			continue
		var kind: int = int(item.get("kind", -1))
		if kind < 0 or kind >= CATALOG.size():
			continue
		var p := Vector3(float(item.get("x", 0)), float(item.get("y", 0)), float(item.get("z", 0)))
		if not p.is_finite():
			continue
		var entry := unit(kind, p)
		var angle: float = float(item.get("angle", 0))
		entry.angle = fposmod(angle, TAU) if is_finite(angle) else 0.0
		out.append(entry)
	return out
