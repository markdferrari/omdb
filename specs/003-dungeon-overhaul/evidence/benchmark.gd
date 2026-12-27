extends SceneTree
## Scripted render workload. This bypasses hand placement and never writes progress.
func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var definition: RoomDefinition = load("res://resources/rooms/room_06.tres")
	var helper = load("res://tests/physics/test_placement.gd").new()
	var room: RoomController = definition.scene.instantiate()
	room.initialize(1,definition)
	root.add_child(room)
	for frame in 6:
		await physics_frame
	var poses := [Vector3(-3,0,0),Vector3(-.54,0,0),Vector3(2,0,0),Vector3(5.8,.12,-3.5),Vector3(7.6,.12,-3.5)]
	for point in poses:
		helper.add_body(room, point + Vector3.UP*.24)
	room._publish_snapshot()
	var times: Array[float] = []
	var physics: Array[float] = []
	var start := Time.get_ticks_usec()
	var previous := start
	var period := -1
	var draws := 0.0
	var primitives := 0.0
	while Time.get_ticks_usec()-start < 150000000:
		await process_frame
		var now := Time.get_ticks_usec()
		var seconds := (now-start)*.000001
		if floori(seconds/5) != period:
			period = floori(seconds/5)
			room.camera_views.select_view(period%4)
			room._spawn_feedback("eviction" if period%2 else "death",room.saws[0].global_position)
			print("elapsed ",period*5," count ",room.state.registry.count())
		if seconds > 30:
			times.append((now-previous)*.001)
			physics.append(1000*Performance.get_monitor(Performance.TIME_PHYSICS_PROCESS))
			draws = maxf(draws,Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME))
			primitives = maxf(primitives,Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
		previous = now
	times.sort()
	physics.sort()
	var i := floori(times.size()*.95)
	print("BENCHMARK ",root.get_texture().get_size()," FPS ",times.size()/120.0," p95 ",times[i]," physics ",physics[i]," calls ",draws," primitives ",primitives)
	room.queue_free()
	await process_frame
	quit()
