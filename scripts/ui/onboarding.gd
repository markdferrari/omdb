extends Label
## A death is often progress. Only offer extra guidance after repeated attempts.
var _room: RoomController
var _prompts: InputPrompts
var _snapshot: Dictionary = {}

func _ready() -> void:
	_bind.call_deferred()

func _bind() -> void:
	_room = get_parent().get_parent() as RoomController
	_prompts = get_parent()._prompts
	_room.room_snapshot_changed.connect(_refresh)
	_prompts.method_changed.connect(func(_method: String): _refresh(_snapshot))
	_refresh(_room.state.snapshot())

func _refresh(snapshot: Dictionary) -> void:
	_snapshot = snapshot.duplicate(true)
	var definition := _room.definition
	visible = not definition.onboarding_cues.is_empty()
	if not visible:
		return
	var controller := _prompts.method == "controller"
	var jump := "South" if controller else "Space"
	var use := "West" if controller else "E"
	var deaths: int = snapshot.subject_id - 1
	var tip := definition.teaching_goal
	match definition.room_id:
		"room_01":
			tip = "Too far to jump? A little sacrifice goes a long way."
			if snapshot.body_count > 0:
				tip = "Your body remains. Press %s to jump onto it, then leap to the far bank." % jump
			if deaths >= 4:
				tip += " Release movement to brake in midair."
		"room_02":
			tip = "%s picks up and places a body. Each resting body weighs one unit." % use
			if deaths >= 3:
				tip = "Leave the weight on the exit plate. The practice plate only counts while you stand on it."
		"room_03":
			tip = "A body jams a blade. Pick it up and the blade starts again."
			if deaths >= 3:
				tip = "Leave the first blade jammed. Jump over the body and turn toward the second opening."
		"room_04":
			tip = "Watch for the anvil warning. At five bodies, your next death removes the gold skull."
			if deaths >= 7:
				tip = "Spend the oldest body on the shelf. Keep the supports you still need newer."
		"room_05":
			if deaths > 5:
				tip = "Keep the saw jammed while you carry weight through the passage. Save bodies for the crossing."
		"room_06":
			if deaths > 5:
				tip = "Build a bridge you can cross both ways. You can jump while carrying a body."
	text = tip
