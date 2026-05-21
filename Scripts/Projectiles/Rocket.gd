extends RigidBody3D

@export var explosion: PackedScene

func m_OnBodyEntered(body: Node) -> void:
	print(body)
	var prefab: Node3D = explosion.instantiate()
	get_tree().root.add_child(prefab)
	prefab.global_position = global_position
	queue_free()
