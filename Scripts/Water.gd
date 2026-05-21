extends Area3D

func _OnArea3DBodyEntered(body: Node3D) -> void:
	if body is Player:
		body.inWater = true

func _OnArea3DBodyExited(body: Node3D) -> void:
	if body is Player:
		body.inWater = false
