class_name CharacterVisual
extends Node3D
## Imported animation changes only the visual subtree, never the solid actor shape.
@export var presentation: Resource = preload("res://assets/characters/cow/presentation.tres")
@export var corpse_pose: bool = false
var _animation: AnimationPlayer
var _last_clip: String = ""
var _base_scale: float = 0.72

static var _uniforms: Dictionary = {}
var _just_airborne := false
var _age := 0.0
var _landing := 0.0
var _death_age := 0.0

func _ready() -> void:
	_base_scale = float(presentation.get_meta("corpse_scale" if corpse_pose else "visual_scale", 0.72))
	scale = Vector3.ONE * _base_scale
	_animation = _find_animation(self)
	_dye_prison_uniform()
	if corpse_pose:
		rotation_degrees.z = 90
		position = Vector3(.74,.05,0) # The cow rig pivots at its hooves.
		_play("KnockedOut")
		if _animation != null and not _last_clip.is_empty():
			_animation.advance(0)
			_animation.seek(minf(0.4, _animation.current_animation_length), true)
			_animation.pause()

func _dye_prison_uniform() -> void:
	for part: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		if corpse_pose:
			part.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		for i in part.mesh.get_surface_count():
			var source := part.mesh.surface_get_material(i) as StandardMaterial3D
			if source == null:
				continue
			var key := source.resource_name + ("_fallen" if corpse_pose else "_live")
			if _uniforms.has(key):
				part.set_surface_override_material(i,_uniforms[key])
				continue
			var material := source.duplicate() as StandardMaterial3D
			match source.resource_name.get_slice(".", 2):
				"Jacket": material.albedo_color = Color("884969") if corpse_pose else Color("ff6c24")
				"LeatherEdge": material.albedo_color = Color("502b45") if corpse_pose else Color("ffe498")
				"Horn": material.albedo_color = Color("ffce83")
				"Eye": material.albedo_color = Color("190e20")
				"Muzzle": material.albedo_color = Color("fa8491")
				_:
					if corpse_pose:
						material.albedo_color = material.albedo_color.lerp(Color("674b82"), .4)
			material.rim_enabled = true
			material.rim = .23 if corpse_pose else .52
			_uniforms[key] = material
			part.set_surface_override_material(i,material)

func _process(delta: float) -> void:
	if corpse_pose:
		return
	var actor := get_parent() as PlayerController
	if actor == null:
		return
	_age += delta
	if not actor.alive:
		_play("Hurt")
		_death_age += delta
		rotation.z += delta * 9
		scale = Vector3(1.25,.58,1.25) * _base_scale * maxf(.001,1.0-_death_age/.24)
		visible = _death_age < .24
		return
	var stretch := 1.0
	if not actor.is_on_floor():
		_play("Idle")
		_just_airborne = true
		stretch += clampf(absf(actor.velocity.y)*.025,0,.16)
	else:
		if _just_airborne:
			_landing = .16
			_just_airborne = false
		_landing = maxf(0,_landing-delta)
		stretch -= .2*sin(_landing*PI/.16)
		_play("Move" if Vector2(actor.velocity.x, actor.velocity.z).length() > 0.1 else "Idle")
	if _age < .32:
		stretch += .24*sin(_age*TAU/.32)*(1.0-_age/.32)
	var width := 1.0/sqrt(stretch)
	scale = Vector3(width, stretch, width) * _base_scale
	rotation.z = -.12 if actor.is_carrying_visual else 0.0
	if actor.facing.length_squared() > 0:
		rotation.y = atan2(actor.facing.x, actor.facing.z)

func _play(clip: String) -> void:
	if _animation == null:
		return
	var key: String = {"Idle": "idle_clip", "Move": "move_clip", "Hurt": "death_clip", "KnockedOut": "corpse_clip"}.get(clip, "")
	var imported_name: String = presentation.get_meta(key, clip)
	for name in _animation.get_animation_list():
		if name == imported_name or name.ends_with("/" + imported_name):
			if _last_clip != name:
				if clip in ["Idle", "Move"]:
					_animation.get_animation(name).loop_mode = Animation.LOOP_LINEAR
				_animation.play(name)
				_last_clip = name
			return

func _find_animation(node: Node) -> AnimationPlayer:
	if node is AnimationPlayer:
		return node
	for child in node.get_children():
		var found := _find_animation(child)
		if found != null:
			return found
	return null
