class_name Snd extends Node3D
var S: = {}; var pool: Array = []; var q: Array = []; var amb: = {}; var last_dog: = 0.0; var sir: AudioStreamPlayer3D; var alarms: = []
func build() -> void :
	for f in ["boom_near0", "boom_near1", "boom_mid0", "boom_mid1", "boom_far0", "boom_far1", "glass_near", "glass_many", "debris0", "debris1", "collapse_near", "collapse_far", "creak", "siren", "dog", "caralarm", "fire", "wind", "birds", "moped", "quad", "jet", "launch", "click", "hiss", "metal"]:
		var s: AudioStreamOggVorbis = load("res://assets/snd/%s.ogg" % f);s.loop = f in ["siren", "caralarm", "fire", "wind", "birds", "moped", "quad", "jet", "hiss"];S[f] = s
	for i in 26: var p: = AudioStreamPlayer3D.new();add_child(p);p.attenuation_model = AudioStreamPlayer3D.ATTENUATION_INVERSE_DISTANCE;p.max_db = 6;pool.append(p)
	for n in ["wind", "birds", "fire", "hiss"]:
		var p: = AudioStreamPlayer.new();p.stream = S[n];p.volume_db = -80;add_child(p);p.play();amb[n] = p
	sir = AudioStreamPlayer3D.new();sir.stream = S["siren"];sir.position = Vector3(-180, 30, -120);sir.unit_size = 60;sir.max_db = -6;add_child(sir)
func ui(n: = "click") -> void : var p: = AudioStreamPlayer.new();p.stream = S[n];p.volume_db = -8;add_child(p);p.play();p.finished.connect(p.queue_free)
func _free_player() -> AudioStreamPlayer3D:
	var best = pool[0]; var bv: = 1000000000.0
	for p in pool:
		if not p.playing: return p
		var v: float = p.volume_db - p.position.distance_to(G.cam.global_position) * 0.05 + (20 if p.get_playback_position() < 1 else 0); if v < bv: bv = v;best = p
	return best

func at(n: String, p: Vector3, db: = 0.0, pitch: = 1.0, unit: = 22.0) -> void : if q.size() < 60: q.append([n, p, db, pitch, unit, G.time])
func boom(p: Vector3, r0: float) -> void : q.append(["#boom", p, clampf(r0 * 0.45 - 1, -3, 6), clampf(1.18 - r0 * 0.03, 0.72, 1.2) * G.rng.randf_range(0.95, 1.05), 30.0 + r0 * 16, G.time])
func step(_dt: float) -> void :
	var cp: Vector3 = G.cam.global_position; var ts: = clampf(Engine.time_scale, 0.25, 1.0)
	for e in q.duplicate():
		var d: float = e[1].distance_to(cp)
		if (G.time - e[5]) * 343.0 >= d:
			q.erase(e)
			if e[0] == "#boom":
				var i: = str(G.rng.randi() % 2)
				if d < 190: _play("boom_near" + i, e[1], e[2] + 2, e[3], e[4], 20000);G.cam.punch(clampf(e[4] / (d + 15), 0, 2.5));
				if d > 90 and d < 700: _play("boom_mid" + i, e[1], e[2] + (3 if d > 190 else -4), e[3], e[4] * 1.3, 9000);G.cam.punch(clampf(e[4] * 0.4 / (d + 15), 0, 1))
				if d > 420: _play("boom_far" + i, e[1], e[2] + 6, e[3], e[4] * 2, 5000)
				if d < 700: at("dog", e[1] + Vector3(G.rng.randf_range(-90, 90), 0, G.rng.randf_range(-90, 90)), -6, G.rng.randf_range(0.85, 1.15));q[-1][5] += G.rng.randf_range(1.5, 4)
			else:
				var n: String = e[0]; if n == "collapse_near" and d > 330: n = "collapse_far"
				_play(n, e[1], e[2], e[3], e[4], 20500 if d < 120 else (6000 if d < 350 else 2500))
	for p in pool: if p.playing: p.pitch_scale = p.get_meta("pt", 1.0) * lerpf(0.55, 1.0, ts)
func _play(n: String, p: Vector3, db: float, pitch: float, unit: float, cut: float) -> void :
	var a: = _free_player();a.stream = S[n];a.position = p;a.volume_db = db;a.unit_size = unit;a.set_meta("pt", pitch);a.pitch_scale = pitch;a.attenuation_filter_cutoff_hz = cut;a.play()
func engine_player(n: String, unit: float, db: float) -> AudioStreamPlayer3D:
	var p: = AudioStreamPlayer3D.new();p.stream = S[n];p.unit_size = unit;p.volume_db = db;p.max_db = 3;p.doppler_tracking = AudioStreamPlayer3D.DOPPLER_TRACKING_IDLE_STEP;p.autoplay = true;return p
func alarm(p: Vector3) -> void :
	if alarms.size() >= 5: return
	var a: = AudioStreamPlayer3D.new();a.stream = S["caralarm"];a.position = p;a.unit_size = 9;a.volume_db = -3;a.pitch_scale = G.rng.randf_range(0.8, 1.25);add_child(a);a.play(G.rng.randf() * 3);alarms.append(a)
	get_tree().create_timer(G.rng.randf_range(14, 32)).timeout.connect( func():
		alarms.erase(a)
		if is_instance_valid(a): a.queue_free())
func siren(on: bool) -> void :
	if on and not sir.playing: sir.play()
	elif not on: sir.stop()
func ambience(fire_near: float, hiss: float, indoor: float) -> void :
	amb["wind"].volume_db = lerpf(-18, -7, clampf(G.cam.global_position.y / 140, 0, 1)) - indoor * 10;amb["birds"].volume_db = -20 - G.night * 12;amb["fire"].volume_db = linear_to_db(clampf(fire_near, 0.0001, 1)) - 4;amb["hiss"].volume_db = linear_to_db(clampf(hiss, 0.0001, 1)) - 10
func clear() -> void :
	q.clear()
	for a in alarms: a.queue_free()
	alarms.clear()
	for p in pool: p.stop()
