extends Node3D
## Cosmetic fragments: no colliders, registry identity, or gameplay timers.
@export var kind: String = "death"
@export var fragment_count: int = 8
var remaining: float = 0.6

func _ready() -> void:
	add_to_group("cosmetic_feedback")
	for index in range(fragment_count):
		var fragment := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(.12, .22, .12)
		fragment.mesh = mesh
		fragment.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var material := StandardMaterial3D.new()
		material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		material.albedo_color = Color("ff217d" if index % 2 else "ff6cba") if kind == "death" else Color("67ffd5")
		fragment.material_override = material
		var angle := index * TAU / fragment_count
		fragment.set_meta("velocity", Vector3(cos(angle), 1.0 + .25 * (index % 3), sin(angle)) * 2.0)
		add_child(fragment)

func _process(delta: float) -> void:
	remaining -= delta
	for fragment in get_children():
		var velocity: Vector3 = fragment.get_meta("velocity")
		fragment.position += velocity * delta
		if kind == "death":
			velocity.y -= 12 * delta
			if fragment.position.y < -.19:
				fragment.position.y = -.19
				velocity = Vector3.ZERO
		else:
			velocity = velocity.rotated(Vector3.UP, delta*7)
			velocity.y += 3*delta
		fragment.rotate_z(delta * 6)
		fragment.set_meta("velocity", velocity)
		fragment.scale = Vector3.ONE * clampf(remaining / .2,.01,1)
		if velocity == Vector3.ZERO:
			fragment.rotation = Vector3.ZERO
			fragment.scale *= Vector3(2,.12,2)
	if remaining <= 0:
		queue_free()
