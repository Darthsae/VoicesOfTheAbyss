class_name EnemyController extends RigidBody3D

enum Version {
	V0,
	V1,
	V2,
}

enum State {
	IDLE,
	SEARCH,
	ROAM,
	ROAR,
	CHASE,
	BITE
}

@export var roarAudio: AudioStreamPlayer3D
@export var roarTimer: Timer

@export var biteAudio: AudioStreamPlayer3D
@export var biteTimer: Timer
@export var biteArea: Area3D

@export var searchTimer: Timer

@export var player: CharacterBody3D
@export var navAgent: NavigationAgent3D

@export var movementSpeed: float = 3.0

@export var animations: AnimationPlayer
@export var state: State = State.IDLE

var ticks: int = 0
var ticksRoar: int = 0
var damage: int = 6

@export var curHP: int = 16
@export var maxHP: int = 16
@export var hpPercent: float = 1.0
@export var iFrames: float = 0

@export var version: Version = Version.V0

@export var leftEye: ShapeCast3D
@export var rightEye: ShapeCast3D

@export var deathSpawn: PackedScene = preload("res://Prefabs/NPCs/Brawnkiteusasoaris/BrawnkiteusasoarisRagdoll.tscn")

func ChangeHP(a_val: int) -> void:
	curHP = clampi(curHP + a_val, 0, maxHP)
	hpPercent = float(curHP) / maxHP
	if curHP == 0:
		var ragdoll: Node3D = deathSpawn.instantiate()
		get_tree().root.add_child(ragdoll)
		ragdoll.global_position = global_position
		ragdoll.global_rotation = global_rotation
		queue_free()
		print("Dead")

func Hurt(a_damage: int) -> bool:
	if iFrames > 0:
		return false
	else:
		iFrames = 0.5
		ChangeHP(-a_damage)
		return true
		
func _ready():
	print(navAgent)
	navAgent.path_desired_distance = 0.5
	navAgent.target_desired_distance = 0.5

	actor_setup.call_deferred()

func actor_setup():
	await get_tree().physics_frame

	match version:
		Version.V1, Version.V2:
			animations.play("Idle")
	#set_movement_target(player.position)

func set_movement_target(movement_target: Vector3) -> void:
	navAgent.set_target_position(movement_target)

func _physics_process(delta) -> void:
	if iFrames > 0:
		iFrames -= delta
	
	match state:
		State.IDLE:
			match version:
				Version.V2:
					ticks += 1
					if ticks >= 100:
						ticks = 0
						if randf() > 0.3:
							SetState(State.SEARCH)
			if leftEye.is_colliding():
				for i: int in range(leftEye.get_collision_count()):
					if leftEye.get_collider(i) is Player:
						player = leftEye.get_collider(i)
						roarAudio.play()
						SetState(State.CHASE)
						break
			if rightEye.is_colliding():
				for i: int in range(rightEye.get_collision_count()):
					if rightEye.get_collider(i) is Player:
						player = rightEye.get_collider(i)
						roarAudio.play()
						SetState(State.CHASE)
						break
		State.SEARCH:
			if leftEye.is_colliding():
				for i: int in range(leftEye.get_collision_count()):
					if leftEye.get_collider(i) is Player:
						player = leftEye.get_collider(i)
						roarAudio.play()
						animations.stop()
						searchTimer.stop()
						SetState(State.CHASE)
						break
			if rightEye.is_colliding():
				for i: int in range(rightEye.get_collision_count()):
					if rightEye.get_collider(i) is Player:
						player = rightEye.get_collider(i)
						roarAudio.play()
						animations.stop()
						searchTimer.stop()
						SetState(State.CHASE)
						break
		State.CHASE:
			ticks += 1
			if navAgent.is_navigation_finished() || ticks > 20:
				ticksRoar += 1
				if ticksRoar > 100:
					SetState(State.ROAR)
					ticksRoar = 0
				set_movement_target(player.position)
				ticks = 0
			linear_velocity = linear_velocity.slerp(global_position.direction_to(navAgent.get_next_path_position()) * movementSpeed, 0.5)
			rotation.y = Vector2(-linear_velocity.z, -linear_velocity.x).angle()
		State.ROAR:
			linear_velocity = linear_velocity.slerp(Vector3.ZERO, 0.5)
	
	rotation.x = 0
	rotation.z = 0

func SetState(a_state: State) -> void:
	match a_state:
		State.IDLE:
			match version:
				Version.V1, Version.V2:
					animations.play("Idle")
		State.SEARCH:
			animations.stop()
			match version:
				Version.V2:
					animations.play("Searching")
			searchTimer.start()
		State.ROAR:
			roarAudio.play()
			animations.stop()
			match version:
				Version.V0, Version.V1:
					animations.play("test")
				Version.V2:
					animations.play("Roar")
			roarTimer.start()
		State.CHASE:
			match version:
				Version.V0:
					animations.play("animation_wAlK")
				Version.V1, Version.V2:
					animations.play("Walk")
			navAgent.set_target_position(player.position)
		State.BITE:
			biteArea.visible = true
			match version:
				Version.V0, Version.V1:
					animations.play("animation_UTaCk")
				Version.V2:
					animations.play("Bite")
			biteTimer.start()
	state = a_state

func m_OnRoarTimerTimeout() -> void:
	SetState(State.CHASE)

func m_OnBiteTimerTimeout() -> void:
	biteArea.visible = false
	SetState(State.CHASE)

func m_OnSearchTimerTimeout() -> void:
	SetState(State.IDLE)

func m_OnAttackZoneBodyEntered(body: Node3D) -> void:
	if body is Player:
		SetState(State.BITE)

func m_OnBiteBodyEntered(body: Node3D) -> void:
	if body is Player && player.Hurt(damage):
		biteAudio.play()
