extends Node3D
## Authored rooms only. Bind the existing cosmetic sockets before their owners enter ready.
const CHAMBER := preload("res://scenes/art/gothic_chamber.tscn")
const ENVIRONMENT := preload("res://resources/art/chamber_environment.tres")
const ACCENTS := ["779af4", "efb051", "e44c74", "ff702e", "42ddb2", "be4269"]
const RELICS := ["Halloween/candle_triple", "sword_shield", "Fantasy/axe_A", "Fantasy/hammer_A", "Halloween/coffin_decorated", "Skeleton/Skeleton_Shield_Large_A"]
const SLATES := ["747d96", "9a805d", "78555f", "705455", "446a71", "635579"]
var _labels: Array[Label3D] = []
var _lights: Array[OmniLight3D] = []
var _time := 0.0

func _enter_tree() -> void:
	var room := get_parent() as RoomController
	for node in room.get_children():
		if node is SpikeBed:
			node.cosmetic_scene = preload("res://scenes/art/hazards/spikes_visual.tscn")
		elif node is Buzzsaw:
			node.cosmetic_scene = preload("res://scenes/art/hazards/saw_visual.tscn")
		elif node is FallingAnvil:
			node.cosmetic_scene = preload("res://scenes/art/hazards/anvil_visual.tscn")
		elif node is PressurePlate:
			node.cosmetic_scene = preload("res://scenes/art/props/plate_skin.tscn")
		elif node is ExitDoor:
			node.cosmetic_scene = preload("res://scenes/art/props/exit_skin.tscn")
	room.ready.connect(_dress, CONNECT_ONE_SHOT)

func _dress() -> void:
	var room := get_parent() as RoomController
	var number := clampi(room.scene_file_path.get_file().get_basename().right(2).to_int(), 1, 6)
	var accent := Color(ACCENTS[number - 1])
	var width: float = room.get_node("Floor/Shape").shape.size.x
	var chamber := CHAMBER.instantiate()
	add_child(chamber)
	chamber.configure(room, Vector2(width, 12))
	var floor_tiles: MultiMeshInstance3D = chamber.get_node("FloorTiles").get_child(0)
	var slate := Color(SLATES[number-1])
	floor_tiles.material_override.albedo_color = slate
	floor_tiles.material_override.roughness = .93
	floor_tiles.material_override.metallic = 0.0
	var camera := room.camera_views.camera
	var environment: Environment = ENVIRONMENT.duplicate()
	environment.ambient_light_color = Color("919aca").lerp(accent, .18)
	environment.ambient_light_energy = .66
	camera.environment = environment
	var abyss := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2(90, 50)
	abyss.mesh = plane
	abyss.position.z = -65
	abyss.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var fog := ShaderMaterial.new()
	fog.shader = preload("res://resources/art/abyss.gdshader")
	fog.set_shader_parameter("accent", accent)
	abyss.material_override = fog
	camera.add_child(abyss)
	var key: DirectionalLight3D = room.get_node("KeyLight")
	key.light_color = Color("ffe2c1")
	key.light_energy = .85
	key.shadow_opacity = .68
	room.get_node("Floor/Mesh").material_override = _stone(slate.darkened(.31))
	for side in chamber.side_roots:
		var props: Node3D = chamber.get_node("Props/" + side + "Props")
		var span := width if side in ["North","South"] else 12.0
		var relic_size := Vector3(.94, 1.38, .36)
		if number == 1:
			relic_size = Vector3(.65, .72, .48)
		chamber.piece(RELICS[number - 1], props, relic_size, Vector3(-span*.22,.42,.4))
		if number >= 5:
			chamber.piece("Halloween/skull", props, Vector3(.56,.6,.55), Vector3(-span/2+1.7,1.24,.58))
		if number == 6:
			chamber.piece("banner_patternA_red", props, Vector3(1.3,1.92,.11), Vector3(-span*.22,.05,.24))
		if number == 3:
			for offset in [-1,1]:
				chamber.piece("Fantasy/axe_A",props,Vector3(.75,1.32,.34),Vector3(span*.2+offset*.36,.35,.37))
		if number == 4:
			chamber.piece("wall_gated",props,Vector3(2,1.8,.26),Vector3(span*.2,0,.25))
			var coals := _stone(Color("ff6626"))
			coals.emission_enabled = true
			coals.emission = Color("ff4a12")
			_block(props,Vector3(1.45,.74,.1),Vector3(span*.2,.41,.22),coals)
		var fire := OmniLight3D.new()
		fire.position = Vector3(0,1.8,1)
		fire.omni_range = 5.4
		fire.light_color = accent if number in [4,5] else Color("ff9538")
		fire.light_energy = 2.8
		props.add_child(fire)
		_lights.append(fire)
		_embers(props, Vector3(0,1.9,.5), fire.light_color)
	for node in room.get_children():
		if node is PressurePlate or node is ExitDoor or node is Buzzsaw or node is FallingAnvil:
			var label: Label3D = node.get_node("Label" if node is PressurePlate or node is ExitDoor else "Cosmetic/State")
			label.pixel_size = .013 if width > 16 else .010
			label.font_size = 34
			label.outline_size = 9
			label.no_depth_test = true
			label.modulate = Color("fff0ba")
			if node is FallingAnvil:
				label.position.y = .63
			if node is PressurePlate:
				label.position.y = 1.95
			if node is ExitDoor:
				label.position.y = 3.12
			label.set_meta("home_y",label.position.y)
			_labels.append(label)
		if node.name == "ObservationShelf":
			node.get_node("Mesh").material_override = _stone(Color("443446"))
			chamber.piece("floor_tile_large", node, Vector3(2,.14,2),Vector3(0,.52,0))
			node.get_node("Label").pixel_size = .016
		if node.has_method("dress_partition"):
			node.dress_partition()
		elif node is Buzzsaw:
			var sparks := _embers(node, Vector3(0,.18,0), Color("ffad42"))
			node.get_node("Cosmetic").sparks = sparks
		elif node is SpikeBed:
			var bed: Vector3 = node.get_node("Bed/Shape").shape.size
			_block(node, Vector3(bed.x,.008,bed.z), Vector3(0,.005,0), _stone(Color("491b37")))
	# Two courses of masonry give the cutaway floor a visible foundation.
	for row in range(2):
		var stone := _stone(Color("323048") if row == 0 else Color("212138"))
		var batch := MultiMesh.new()
		batch.transform_format = MultiMesh.TRANSFORM_3D
		var block := BoxMesh.new()
		block.size = Vector3(1.96,.53,.54)
		batch.mesh = block
		batch.instance_count = int(width)+12
		var index := 0
		for sign_value in [-1,1]:
			for axis in [0,1]:
				var span := width if axis == 0 else 12.0
				for i in range(int(span/2)):
					var along := -span/2+1+i*2
					var pos := Vector3(along,-.29-row*.56,6.03*sign_value)
					if axis == 1:
						pos = Vector3((width/2+.03)*sign_value,pos.y,along)
					batch.set_instance_transform(index,Transform3D(Basis(Vector3.UP,axis*PI/2),pos))
					index += 1
		var course := MultiMeshInstance3D.new()
		course.multimesh = batch
		course.material_override = stone
		add_child(course)

func _stone(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material

func _block(parent: Node3D, size: Vector3, point: Vector3, material: Material) -> void:
	var block := MeshInstance3D.new()
	var box := BoxMesh.new()
	box.size = size
	block.mesh = box
	block.material_override = material
	block.position = point
	parent.add_child(block)

func _embers(parent: Node3D, at: Vector3, tint: Color) -> CPUParticles3D:
	var particles := CPUParticles3D.new()
	particles.amount = 4
	particles.lifetime = .8
	particles.position = at
	particles.direction = Vector3.UP
	particles.spread = 40
	particles.gravity = Vector3.DOWN * 2
	particles.initial_velocity_min = 1.2
	particles.initial_velocity_max = 2.6
	var spark := BoxMesh.new()
	spark.size = Vector3(.045,.11,.045)
	var material := _stone(tint)
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	spark.material = material
	particles.mesh = spark
	particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(particles)
	return particles

# Keep labels off the prisoner and out of one another's way as views rotate.
func _space_labels() -> void:
	var room := get_parent() as RoomController
	if not is_instance_valid(room.player) or _labels.is_empty():
		return
	var camera := room.camera_views.camera
	var occupied: Array[Rect2] = []
	var actor := camera.to_local(room.player.global_position + Vector3.UP*.85)
	occupied.append(Rect2(Vector2(actor.x-.58,actor.y-1),Vector2(1.16,2)))
	for label in _labels:
		label.position.y = label.get_meta("home_y")
		var centre := camera.to_local(label.global_position)
		var bounds := Rect2(Vector2(centre.x-1.67,centre.y-.31), Vector2(3.34,.62))
		for attempt in 6:
			var clear := true
			for other in occupied:
				if bounds.intersects(other):
					clear = false
					break
			if clear:
				break
			label.position.y += .85
			bounds.position.y += .85*camera.basis.y.y
		occupied.append(bounds)

func _process(delta: float) -> void:
	_space_labels()
	_time += delta
	for i in _lights.size():
		_lights[i].light_energy = 3.1 + .32*sin(_time*9+i) + .16*sin(_time*19+i*2)
