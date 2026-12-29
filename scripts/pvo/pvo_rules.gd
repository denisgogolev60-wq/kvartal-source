extends RefCounted
## Arcade balancing only: no correspondence to real equipment or measured ranges.
const MAX_UNITS := 24
const MAX_PARTS := 24
const MAX_MARKERS := 80
# Игровой баланс. range — метры карты, reload — секунды, speed — скорость выстрела.
# chance — по классам целей: [дрон, крылатая ракета, баллистика, РСЗО, бомба]. 0 = не стреляет.
const CATALOG := [
	{"name":"Огневая группа", "charge":20, "style":"tracer", "range":500.0, "reload":1.2, "speed":500.0, "chance":[0.35, 0.08, 0.0, 0.0, 0.0]},
	{"name":"Переносной комплекс", "charge":3, "style":"pulse", "range":1000.0, "reload":6.0, "speed":450.0, "chance":[0.55, 0.30, 0.0, 0.0, 0.0]},
	{"name":"Зенитная установка", "charge":30, "style":"tracer", "range":800.0, "reload":0.8, "speed":600.0, "chance":[0.60, 0.35, 0.0, 0.05, 0.0]},
	{"name":"Ракетный комплекс", "charge":8, "style":"pulse", "range":2500.0, "reload":4.0, "speed":800.0, "chance":[0.65, 0.70, 0.25, 0.30, 0.25]},
	{"name":"Щит дальнего действия", "charge":6, "style":"pulse", "range":5000.0, "reload":8.0, "speed":1200.0, "chance":[0.45, 0.70, 0.55, 0.15, 0.35]},
	{"name":"РЭБ", "charge":8, "style":"jam", "range":900.0, "reload":5.0, "speed":2000.0, "chance":[0.40, 0.15, 0.0, 0.0, 0.0]},
	{"name":"Дрон-перехватчик", "charge":2, "style":"pulse", "range":1500.0, "reload":10.0, "speed":120.0, "chance":[0.65, 0.0, 0.0, 0.0, 0.0]},
]
const FAR_FACTOR := 0.5 # во сколько раз падает шанс на краю дальности
const NIGHT_FACTOR := 0.6 # ночью хуже стреляют только трассерные и переносной
const MAX_SHOTS_PER_TARGET := 2
const ZONES := ["Крыло", "Двигатель", "Корпус", "Нос", "Вспышка"]
static func target_class(kind: String, from: String) -> int:
	match kind:
		"cruise": return 1
		"path": return 3 if from == "mlrs" else 2
		"glide", "fall": return 4
	return 0

static func chance(unit_kind: int, cls: int, distance: float, night: bool) -> float:
	var item: Dictionary = CATALOG[unit_kind]
	if distance > item.range:
		return 0.0
	var value: float = item.chance[cls] * lerpf(1.0, FAR_FACTOR, distance / item.range)
	if night and unit_kind <= 2:
		value *= NIGHT_FACTOR
	return value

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
