extends CanvasLayer
var _caption_tween: Tween
var _deaths: int = 0
var _prompts: InputPrompts
var _last_snapshot: Dictionary = {}

func _ready() -> void:
	var room := get_parent() as RoomController
	var ancestor: Node = room
	while ancestor != null and not ancestor is GameSession:
		ancestor = ancestor.get_parent()
	if ancestor is GameSession:
		_prompts = ancestor.prompts
	else:
		_prompts = InputPrompts.new()
		add_child(_prompts)
	if room.definition.is_progression_room():
		$RoomTitle.text = "—   %s   /   %s   —" % [room.definition.room_id.right(2), room.definition.title.to_upper()]
		var title := create_tween()
		title.tween_interval(2.2)
		title.tween_property($RoomTitle, "modulate:a", 0.0, .6)
	_prompts.method_changed.connect(_method_changed)
	_bind_camera.call_deferred()
	room.room_snapshot_changed.connect(_snapshot)
	room.death_committed.connect(_death)
	room.placement_preview_changed.connect(_preview)
	_snapshot(room.state.snapshot())

func _bind_camera() -> void:
	var room := get_parent() as RoomController
	room.camera_views.view_changed.connect(func(_view: String): _snapshot(_last_snapshot))
	_snapshot(room.state.snapshot())

func _method_changed(_method: String) -> void:
	if not _last_snapshot.is_empty():
		_snapshot(_last_snapshot)

func _snapshot(snapshot: Dictionary) -> void:
	_last_snapshot = snapshot.duplicate(true)
	var controller := _prompts.method == "controller"
	var controls := "Stick move   South jump   North restart" if controller else "WASD / arrows move   Space jump   R restart"
	var interact := "West" if controller else "E"
	var room := get_parent() as RoomController
	var view := room.camera_views.view_name() if room.camera_views != null else "Default"
	$CameraView.text = "%s    /    %s rotate\n%s   %s" % [view, "LB  RB" if controller else "Q  C", interact, "Pick up" if snapshot.held_body_id.is_empty() else "Place"]
	var slots := ""
	$Panel/Status.modulate = Color("ffcf74") if snapshot.body_count == 5 else Color.WHITE
	for i in 5:
		slots += ("☠" if i == 0 else "◆") if i < snapshot.body_count else "◇"
		slots += "  "
	$Panel/Status.text = "%s %d/5     Prisoner #%d     Deaths %d\n%s" % [slots, snapshot.body_count, snapshot.subject_id, _deaths, controls]
	if snapshot.held_body_id.is_empty():
		$PlacementState.text = ""


func _death(event: Dictionary) -> void:
	_deaths += 1
	var quip: String = {"spikes": "A pointed argument.", "saw": "A cutting remark.", "anvil": "An uplifting career, briefly."}.get(event.get("hazard_kind", event.hazard_id), "Another valuable contribution.")
	$Caption.text = "Prisoner #%d  •  %s" % [event.subject_id, quip]
	if _caption_tween:
		_caption_tween.kill()
	$Caption.modulate.a = 1
	_caption_tween = create_tween()
	_caption_tween.tween_interval(1.6)
	_caption_tween.tween_property($Caption, "modulate:a", 0.0, .4)
	_snapshot(get_parent().state.snapshot())

func _preview(result: Dictionary) -> void:
	var reasons := {"OUT_OF_REACH": "Too far away", "BLOCKED_PATH": "Move around the obstacle",
		"NO_SUPPORT": "No supporting surface", "UNSTABLE_SUPPORT": "Aim toward the middle of a flat surface",
		"PLAYER_OVERLAP": "Step back to make room", "BODY_OVERLAP": "Aim beside the other body",
		"WORLD_OVERLAP": "Blocked or reserved space", "STALE_REQUEST": "Body no longer available"}
	$PlacementState.text = "✓ %s: PLACE" % ("West" if _prompts.method == "controller" else "E") if result.valid else "✕ KEEP HOLDING — " + reasons.get(result.reason, result.reason)
