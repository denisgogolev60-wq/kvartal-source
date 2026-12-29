extends SceneTree
const Manager = preload("res://scripts/pvo/pvo_manager.gd")
const Rules = preload("res://scripts/pvo/pvo_rules.gd")
var failed := 0

class TestGame extends Node3D:
	var cfg := {"map":"test_pvo", "btn":1.0}
	var weapons: Array = []
	var dropped := false
	func pvo_drop(_p: Vector2) -> void: dropped = true

class TestCity extends Node:
	var big = null
	var umap = null
	var blds: Array = []
	func top_height(_x: float, _z: float) -> float: return 0.0

class TestUi extends Node:
	var page := "map"
	var hidden_ := false
	var safe := Vector4(16, 12, 16, 12)
	var card = null
	func say(_t: String) -> void: pass

class TestTarget extends Node3D:
	var type := "test"
	var dir := Vector3.FORWARD
	var state := "cruise"
	var game: TestGame
	func _end(_p: Vector3) -> void:
		state = "dead"
		game.weapons.erase(self)
		queue_free()

func check(value: bool, what: String) -> void:
	if not value:
		failed += 1
		push_error("FAIL: " + what)
	else:
		print("PASS: " + what)

func _initialize() -> void:
	call_deferred("run")

func run() -> void:
	var game := TestGame.new()
	root.add_child(game)
	G.main = game
	G.ui = TestUi.new()
	game.add_child(G.ui)
	G.city = TestCity.new()
	game.add_child(G.city)
	G.cam = Camera3D.new()
	game.add_child(G.cam)
	G.cam.position = Vector3(0, 100, 0)
	G.cam.rotation_degrees.x = -90
	G.cam.current = true
	var pvo := Manager.new()
	game.add_child(pvo)
	pvo.attach(game)
	pvo.clear_layout()
	pvo.select_kind(0)
	check(pvo.place(Vector3(10, 0, 20)), "place")
	pvo.rotate_selected()
	check(is_equal_approx(pvo.units[0].angle, PI / 4), "rotate")
	pvo.load_layout()
	check(pvo.units.size() == 1 and is_equal_approx(pvo.units[0].angle, PI / 4), "save and reload")
	pvo.selected = 0
	pvo.remove_selected()
	check(pvo.units.is_empty(), "remove")
	pvo.select_kind(1)
	pvo.place(Vector3.ZERO)
	pvo.start_raid()
	G.ui.page = "fly"
	await process_frame
	check(pvo.units[0].ammo == Rules.CATALOG[1].charge, "charge reset")
	var target := TestTarget.new()
	target.game = game
	game.add_child(target)
	target.position = Vector3(0, 4, 0)
	game.weapons.append(target)
	pvo.units[0].cooldown = 0.0
	pvo.tick(0.1)
	check(pvo.units[0].ammo == Rules.CATALOG[1].charge - 1 and pvo.shots.size() == 1, "automatic shot consumes a charge")
	pvo.shots[0].success = true
	pvo.tick(0.7)
	check(pvo.intercepted == 1 and game.weapons.is_empty() and not pvo.parts.is_empty(), "intercept removes target and spawns debris")
	for i in 100:
		await physics_frame
		pvo.tick(0.016)
	check(not pvo.markers.is_empty(), "debris lands and marker recorded")
	check(Rules.chance(0, 0, 600.0, false) == 0.0, "no shot out of range")
	check(Rules.chance(0, 2, 100.0, false) == 0.0, "guns ignore ballistic")
	check(Rules.chance(0, 0, 400.0, true) < Rules.chance(0, 0, 400.0, false), "night penalty")
	pvo.start_raid()
	var decoy := TestTarget.new()
	decoy.game = game
	decoy.type = "gerbera"
	game.add_child(decoy)
	decoy.position = Vector3(0, 4, 0)
	game.weapons.append(decoy)
	pvo._intercept(decoy, false)
	check(pvo.decoys == 1 and pvo.intercepted == 0, "decoy has separate count")
	pvo.stop_raid()
	pvo.clear_layout()
	check(Rules.unpack([{"kind":99}]).is_empty(), "invalid save entry ignored")
	game.queue_free()
	await process_frame
	print("PVO TESTS: ", "PASS" if failed == 0 else "FAIL")
	quit(failed)
