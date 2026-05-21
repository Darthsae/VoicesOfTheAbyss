class_name Player extends CharacterBody3D


enum MovementMode {
	CRAWL,
	CROUCH,
	WALK,
	JOG,
	SPRINT,
}

@export var inWater: bool = false

@export var speedCrawl: float = 2.0
@export var speedCrouch: float = 3.0
@export var speedWalk: float = 5.0
@export var speedJog: float = 7.5
@export var speedSprint: float = 12.0
@export var jumpVelocity: float = 4.5
@export var mouseSensitivity: float = 3.0

var moving: bool = false
var movementMode: MovementMode = MovementMode.WALK

@export var camera: Camera3D

enum GrabMode {
	NONE,
	MANIPULATE,
	DRAGGING,
}

@export var grabPoint: Node3D
@export var minGrabDistance: float = 0.5
@export var maxGrabDistance: float = 2.5
@export var grabStrength: float = 5

var grabMode: GrabMode = GrabMode.NONE
var grabTarget: RigidBody3D
var grabPosition: Vector3

@export var viewcast: RayCast3D
@export var viewedObject: CollisionObject3D = null
@export var viewedSection: Control
@export var viewedName: RichTextLabel
@export var viewedDescription: RichTextLabel

@export var throwRange: Range
@export var throwForce: float = 5


@export var eyecast: RayCast3D
@export var mantlecast: RayCast3D

var mantling: bool = false
var mantleTarget: Vector3
var mantleProgress: float = 0.0


@export var screen: TextureRect
@export var screenShader: ShaderMaterial

@export var curHP: int = 16
@export var maxHP: int = 16
@export var hpPercent: float = 1.0
@export var iFrames: float = 0

@export var inventory: Inventory
@export var firePoint: Node3D
@export var itemNode: Node3D = null

@export var speedLabel: RichTextLabel

func ChangeHP(a_val: int) -> void:
	curHP = clampi(curHP + a_val, 0, maxHP)
	hpPercent = float(curHP) / maxHP
	screenShader.set_shader_parameter("lev", 2 + hpPercent * 14)
	screenShader.set_shader_parameter("life", hpPercent)
	#print("%d/%d (%f)" % [curHP, maxHP, hpPercent])
	if curHP == 0:
		print("Dead")

func Hurt(a_damage: int) -> bool:
	if iFrames > 0:
		return false
	else:
		iFrames = 0.5
		ChangeHP(-a_damage)
		return true

func _enter_tree() -> void:
	Input.mouse_mode = Input.MouseMode.MOUSE_MODE_CAPTURED
	screenShader = screen.material as ShaderMaterial

func _unhandled_input(event: InputEvent) -> void:
	if Input.mouse_mode == Input.MouseMode.MOUSE_MODE_CAPTURED:
		if event is InputEventMouseMotion:
			rotation.y -= event.screen_relative.x * mouseSensitivity * 0.002
			camera.rotation.x = clampf(camera.rotation.x - event.screen_relative.y * mouseSensitivity * 0.002, -1, 1.5)
		elif event is InputEventKey:
			if mantling:
				return
			if event.pressed:
				match event.keycode:
					KEY_SHIFT:
						if moving:
							match movementMode:
								MovementMode.CRAWL:
									movementMode = MovementMode.CROUCH
									speedLabel.text = "Crouch"
								MovementMode.CROUCH:
									movementMode = MovementMode.WALK
									speedLabel.text = "Walk"
								MovementMode.WALK:
									movementMode = MovementMode.JOG
									speedLabel.text = "Jog"
								MovementMode.JOG:
									movementMode = MovementMode.SPRINT
									speedLabel.text = "Sprint"
					KEY_CTRL:
						if moving:
							match movementMode:
								MovementMode.SPRINT:
									movementMode = MovementMode.JOG
									speedLabel.text = "Jog"
								MovementMode.JOG:
									movementMode = MovementMode.WALK
									speedLabel.text = "Walk"
								MovementMode.WALK:
									movementMode = MovementMode.CROUCH
									speedLabel.text = "Crouch"
								MovementMode.CROUCH:
									movementMode = MovementMode.CRAWL
									speedLabel.text = "Crawl"
					KEY_E:
						if grabMode == GrabMode.NONE && viewedObject != null && viewedObject is RigidBody3D:
							if event.get_modifiers_mask() & KEY_MASK_SHIFT:
								grabTarget = viewedObject
								grabMode = GrabMode.DRAGGING
								grabPosition =  viewcast.get_collision_point() - grabTarget.global_position
								print(grabPosition)
							else:
								grabTarget = viewedObject
								grabMode = GrabMode.MANIPULATE
						elif grabMode == GrabMode.MANIPULATE:
							grabTarget = null
							grabMode = GrabMode.NONE
						elif grabMode == GrabMode.DRAGGING:
							grabTarget = null
							grabMode = GrabMode.NONE
					KEY_O:
						ChangeHP(-1)
					KEY_P:
						ChangeHP(1)
					KEY_1:
						inventory.SwapSelect(0)
					KEY_2:
						inventory.SwapSelect(1)
					KEY_3:
						inventory.SwapSelect(2)
					KEY_4:
						inventory.SwapSelect(3)
					KEY_5:
						inventory.SwapSelect(4)
		elif event is InputEventMouseButton:
			if mantling:
				return
			if event.button_index == MOUSE_BUTTON_LEFT:
				if event.pressed:
					match grabMode:
						GrabMode.NONE:
							print(inventory.item)
							if inventory.item != -1:
								var item: ItemSlot = inventory.items[inventory.item]
								if item.itemType is Weapon && item.useTime <= 0:
									item.useTime = item.itemType.useTime
									var spawned: RigidBody3D = item.itemType.spawn.instantiate()
									get_tree().root.add_child(spawned)
									spawned.global_position = firePoint.global_position
									spawned.global_rotation = firePoint.global_rotation
									spawned.linear_velocity = firePoint.global_basis * item.itemType.velocity
									if item.itemType.consume:
										item.Decriment(1)
									elif item.itemType.uses > 0:
										if item.uses >= item.itemType.uses:
											item.Decriment(1)
										else:
											item.uses += 1
								elif item.itemType is Igniter && item.useTime <= 0 && viewedObject != null && viewedObject.has_method("Ignite"):
									viewedObject.Ignite()
									item.useTime = item.itemType.useTime
									if item.itemType.consume:
										item.Decriment(1)
									elif item.itemType.uses > 0:
										if item.uses >= item.itemType.uses:
											item.Decriment(1)
										else:
											item.uses += 1
								elif item.itemType is Extinguisher && item.useTime <= 0 && viewedObject != null && viewedObject.has_method("Extinguish"):
									viewedObject.Extinguish()
									item.useTime = item.itemType.useTime
									if item.itemType.consume:
										item.Decriment(1)
									elif item.itemType.uses > 0:
										if item.uses >= item.itemType.uses:
											item.Decriment(1)
										else:
											item.uses += 1
						GrabMode.MANIPULATE:
							if grabTarget != null:
								throwRange.visible = true
								throwRange.value = 0
				else:
					match grabMode:
						GrabMode.MANIPULATE:
							if throwRange.visible && grabTarget != null:
								grabTarget.apply_central_impulse(camera.global_transform.basis * throwRange.value * Vector3.FORWARD * throwForce)
								grabTarget = null
								grabMode = GrabMode.NONE
								throwRange.visible = false
			elif event.button_index == MOUSE_BUTTON_WHEEL_UP:
				if event.pressed:
					match grabMode:
						GrabMode.MANIPULATE:
							grabPoint.position.z = clampf(grabPoint.position.z - 0.1, -5.0, -0.5)
			elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
				if event.pressed:
					match grabMode:
						GrabMode.MANIPULATE:
							grabPoint.position.z = clampf(grabPoint.position.z + 0.1, -5.0, -0.5)

func _physics_process(delta: float) -> void:
	if iFrames > 0:
		iFrames -= delta
	
	if !is_on_floor() && !mantling:
		velocity += get_gravity() * delta * (0.5 if inWater else 1.0)
	
	if viewcast.get_collider() is CollisionObject3D:
		if viewcast.get_collider() != viewedObject:
			viewedSection.visible = true
			viewedObject = viewcast.get_collider()
			viewedName.text = viewedObject.get_meta("ObjectName", "None")
			viewedDescription.text = viewedObject.get_meta("ObjectDescription", "None")
		else:
			viewedObject = viewcast.get_collider()
	else:
		viewedSection.visible = false
		viewedObject = null
	
	if throwRange.visible:
		throwRange.value = minf(throwRange.value + delta, throwRange.max_value)

	if !mantling && Input.is_action_just_pressed("move_jump"):
		if eyecast.is_colliding() && mantlecast.is_colliding():
			mantleProgress = 0
			mantling = true
			mantleTarget = mantlecast.get_collision_point() + Vector3(0, 1, 0)
		elif is_on_floor() || inWater:
			match movementMode:
				MovementMode.WALK, MovementMode.JOG, MovementMode.SPRINT:
					velocity.y = jumpVelocity
	
	match grabMode:
		GrabMode.MANIPULATE:
			if grabTarget != null:
				PhysicsServer3D.body_set_state(grabTarget.get_rid(), PhysicsServer3D.BODY_STATE_LINEAR_VELOCITY, (grabTarget.global_position + grabTarget.center_of_mass).direction_to(grabPoint.global_position) * grabStrength * (grabTarget.global_position + grabTarget.center_of_mass).distance_to(grabPoint.global_position) / grabTarget.mass)
				PhysicsServer3D.body_set_state(grabTarget.get_rid(), PhysicsServer3D.BODY_STATE_ANGULAR_VELOCITY, Vector3(
					angle_difference(grabTarget.rotation.x, 0),
					grabTarget.angular_velocity.y,
					angle_difference(grabTarget.rotation.z, 0)
				))
			else:
				grabMode = GrabMode.NONE
		GrabMode.DRAGGING:
			if grabTarget != null:
				grabTarget.apply_force((grabTarget.global_position + grabPosition).direction_to(grabPoint.global_position) * grabStrength, grabPosition)
			else:
				grabMode = GrabMode.NONE
	
	if mantling:
		mantleProgress = clampf(mantleProgress + delta, 0, 1.0)
		position = position.slerp(mantleTarget, mantleProgress)
		
		if mantleProgress >= 1.0:
			mantling = false
	else:
		var input_dir: Vector2 = Input.get_vector("move_left", "move_right", "move_forward", "move_backward")
		if input_dir.length_squared() > 0:
			if !moving:
				movementMode = MovementMode.WALK
				speedLabel.text = "Walk"
			moving = true
		else:
			moving = false
		var direction: Vector3 = (transform.basis * Vector3(input_dir.x, 0, input_dir.y)).normalized()
		var speed: float = speedWalk
		
		match movementMode:
			MovementMode.CRAWL:
				speed = speedCrawl
			MovementMode.CROUCH:
				speed = speedCrouch
			MovementMode.WALK:
				speed = speedWalk
			MovementMode.JOG:
				speed = speedJog
			MovementMode.SPRINT:
				speed = speedSprint
		
		if direction:
			velocity.x = direction.x * speed
			velocity.z = direction.z * speed
		else:
			velocity.x = move_toward(velocity.x, 0, speed)
			velocity.z = move_toward(velocity.z, 0, speed)

	move_and_slide()


func m_OnInventorySwapped(a_index: int, a_slot: ItemSlot) -> void:
	if itemNode:
		itemNode.queue_free()
	if a_index != -1 && a_slot.stack > 0:
		itemNode = a_slot.itemType.handModel.instantiate()
		add_child(itemNode)
