extends SceneTree

func _initialize() -> void:
	call_deferred("_run")

func _run() -> void:
	change_scene_to_file("res://main.tscn")
	var waited := 0
	while not is_instance_valid(G.main) or not G.main.ready_:
		await create_timer(0.1).timeout
		waited += 1
		if waited >= 600:
			push_error("Main initialization did not finish")
			quit(2)
			return
	print("FULL SCENE INITIALIZED")
	var m: Node = G.main
	m.go_map()
	await process_frame
	var pvo: Node = m.pvo
	if not is_instance_valid(pvo) or not is_instance_valid(pvo.panel):
		push_error("PVO missing in actual scene")
		quit(3)
		return
	pvo.select_kind(0)
	if not pvo.place(Vector3.ZERO):
		push_error("Could not place on real scene")
		quit(4)
		return
	pvo.rotate_selected()
	pvo.remove_selected()
	m.go_menu()
	print("FULL SCENE UI SMOKE PASS")
	quit()
