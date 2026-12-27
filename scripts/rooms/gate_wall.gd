extends Node3D
## Root authoring properties survive source and compiled scene export equally.
@export var passage_offset: float = 0.0

func _ready() -> void:
	if is_zero_approx(passage_offset):
		return
	var ranges := [Vector2(-6, passage_offset - 1.1), Vector2(passage_offset + 1.1, 6)]
	for index in range(2):
		var wall: StaticBody3D = get_node("North" if index == 0 else "South")
		var span: Vector2 = ranges[index]
		wall.position.z = (span.x + span.y) * 0.5
		var shape: BoxShape3D = wall.get_node("Shape").shape.duplicate()
		shape.size.z = span.y - span.x
		wall.get_node("Shape").shape = shape
		var mesh: BoxMesh = wall.get_node("Mesh").mesh.duplicate()
		mesh.size.z = span.y - span.x
		wall.get_node("Mesh").mesh = mesh
	$Lintel.position.z = passage_offset

func dress_partition() -> void:
	# Show the full collision plane through a translucent grille with a solid sill.
	for wall in [$North, $South]:
		var panel: MeshInstance3D = wall.get_node("Mesh")
		var iron := StandardMaterial3D.new()
		iron.albedo_color = Color("242139")
		var grille := iron.duplicate() as StandardMaterial3D
		grille.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		grille.albedo_color.a = .18
		panel.material_override = grille
		panel.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var length: float = panel.mesh.size.z
		var count := ceili(length/.45)
		var bars := MultiMesh.new()
		bars.transform_format = MultiMesh.TRANSFORM_3D
		var cube := BoxMesh.new()
		cube.size = Vector3.ONE
		bars.mesh = cube
		bars.instance_count = count + 2
		for i in count:
			var z := length*((i+.5)/count-.5)
			bars.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3(.09,.84,.08)),Vector3(0,-1.18,z)))
		for i in 2:
			bars.set_instance_transform(count+i, Transform3D(Basis.from_scale(Vector3(.39,.15,length)),Vector3(0,-1.51+i*.68,0)))
		var fence := MultiMeshInstance3D.new()
		fence.multimesh = bars
		fence.material_override = iron
		wall.add_child(fence)
