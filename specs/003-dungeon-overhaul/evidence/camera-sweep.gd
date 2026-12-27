extends SceneTree
## Renderer review only. All five-body arrangements are staged.
const HELPER := preload("res://tests/physics/test_placement.gd")

func _initialize() -> void:
	_run.call_deferred()

func _fill(room: RoomController, number: int) -> void:
	var helper := HELPER.new()
	var poses: Array[Vector3] = []
	for blade in room.saws:
		poses.append(blade.position)
	if room.has_node("ExitPlate"):
		var plate: Node3D = room.get_node("ExitPlate")
		for x in [-.94,.94]:
			poses.append(plate.position + Vector3(x,.12,0))
	if number >= 5:
		poses.append_array([Vector3(-.54,0,0),Vector3(2,0,0)])
	else:
		for x in range(5 - poses.size()):
			poses.append(Vector3(-3+x*2,0,2 if number == 3 else 0))
	for point in poses:
		helper.add_body(room, point + Vector3.UP*.24)
	room._publish_snapshot()

func _run() -> void:
	var catalogue: RoomCatalogue = load("res://resources/room_catalogue.tres")
	var output := OS.get_user_data_dir().path_join("review-%s" % Time.get_ticks_usec())
	DirAccess.make_dir_recursive_absolute(output)
	print("Review output ",output)
	for resolution in [Vector2i(1280,720),Vector2i(1024,768),Vector2i(1920,1200)]:
		root.size = resolution
		for frame in 5:
			await process_frame
		var sheets := {}
		for count in [0,5]:
			sheets[count] = Image.create(4*448,6*252,false,Image.FORMAT_RGB8)
		for number in range(1,7):
			var definition := catalogue.find("room_%02d" % number)
			var room: RoomController = definition.scene.instantiate()
			room.initialize(1,definition)
			root.add_child(room)
			for frame in 4:
				await physics_frame
			for count in [0,5]:
				if count == 5:
					_fill(room,number)
					for frame in 14:
						await physics_frame
				for view in 4:
					room.camera_views.select_view(view)
					for frame in 3:
						await process_frame
					await RenderingServer.frame_post_draw
					var img := root.get_texture().get_image()
					var key := "%s-%s-%s-%s" % [resolution.x,number,count,view]
					print(key," ",img.get_size()," ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," ",Performance.get_monitor(Performance.RENDER_TOTAL_PRIMITIVES_IN_FRAME))
					img.save_png(output.path_join(key+".png"))
					img.resize(448,252,Image.INTERPOLATE_BILINEAR)
					img.convert(Image.FORMAT_RGB8)
					sheets[count].blit_rect(img,Rect2i(0,0,448,252),Vector2i(view*448,(number-1)*252))
			room.queue_free()
			await process_frame
		for count in [0,5]:
			sheets[count].save_png(output.path_join("sheet-%s-%s.png" % [resolution.x,count]))
	quit()
