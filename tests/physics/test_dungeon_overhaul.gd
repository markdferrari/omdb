extends RefCounted

func run(h: SceneTree) -> void:
	var catalogue: RoomCatalogue = load("res://resources/room_catalogue.tres")
	var palettes := {}
	for definition in catalogue.rooms:
		var room: RoomController = definition.scene.instantiate()
		room.initialize(1, definition)
		h.root.add_child(room)
		await h.frames(3)
		var dressing := room.get_node("Dressing")
		var floor_tiles: MultiMeshInstance3D = dressing.get_node("GothicChamber/FloorTiles").get_child(0)
		palettes[floor_tiles.material_override.albedo_color] = true
		h.check(room.camera_views.camera.environment != null, "DUNGEON.camera_environment")
		for node in room.get_children():
			if node is SpikeBed or node is Buzzsaw or node is FallingAnvil or node is PressurePlate or node is ExitDoor:
				h.check(node.has_node("Cosmetic"), "DUNGEON.authored_skin.%s.%s" % [definition.room_id,node.name])
		var hud := room.get_node("HUD")
		var hint: Label = hud.get_node("Onboarding")
		if definition.room_id in ["room_05","room_06"]:
			var initial := hint.text
			var snapshot := room.state.snapshot()
			snapshot.subject_id = 7
			hint._refresh(snapshot)
			h.check(initial != hint.text and not initial.contains("Two bodies"), "DUNGEON.contextual_hint")
			var plate := room.get_node("ExitPlate") as PressurePlate
			var spikes := room.get_node("RouteSpikes") as SpikeBed
			var near_bank := spikes.position.x - spikes.bed_size.x/2
			var far_bank := spikes.position.x + spikes.bed_size.x/2
			if definition.room_id == "room_05":
				h.check(plate.position.x > room.saws[0].position.x and plate.position.x < near_bank, "DUNGEON.plate_beyond_blade")
			else:
				h.check(plate.position.x > far_bank and room.has_node("CrossingAnvil"), "DUNGEON.final_ferry")
		if definition.room_id == "room_03":
			h.check(room.saws.size() == 2 and room.saws[0].position.z != room.saws[1].position.z, "DUNGEON.offset_blades")
		room.retire()
		room.queue_free()
		await h.frames(2)
	h.check(palettes.size() == 6, "DUNGEON.distinct_palettes")
