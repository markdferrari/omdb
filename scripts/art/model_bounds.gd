extends RefCounted
## Imported static KayKit props use nested transforms. Never read back mesh buffers at runtime.
static func measure(root: Node3D) -> AABB:
	var boxes: Array[AABB] = []
	_collect(root, Transform3D.IDENTITY, boxes)
	var bounds := boxes[0]
	for box in boxes:
		bounds = bounds.merge(box)
	return bounds

static func _collect(node: Node, pose: Transform3D, boxes: Array[AABB]) -> void:
	if node is Node3D:
		pose *= node.transform
	if node is MeshInstance3D and node.mesh != null:
		boxes.append(pose * node.mesh.get_aabb())
	for child in node.get_children():
		_collect(child, pose, boxes)
