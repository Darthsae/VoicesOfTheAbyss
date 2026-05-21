extends Area3D

@export var collider: CollisionShape3D
@export var growth: Vector3
@export var damage: int
@export var force: float

func _physics_process(delta: float) -> void:
	collider.scale += growth * delta

func m_OnBodyEntered(body: Node3D) -> void:
	if body is EnemyController:
		body.Hurt(damage)
		body.apply_central_impulse(global_position.direction_to(body.global_position + body.center_of_mass) * force)
	elif body is Player:
		body.Hurt(damage)
		body.velocity += global_position.direction_to(body.global_position) * force
	elif body is RigidBody3D:
		body.apply_central_impulse(global_position.direction_to(body.global_position + body.center_of_mass) * force)


func m_OnTimerTimeout() -> void:
	queue_free()
