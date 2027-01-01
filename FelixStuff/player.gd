extends CharacterBody3D

@export var speed: float = 5.0
@export var acceleration: float = 200.0
@export var jump_velocity: float = 10.0
@export var mouse_sensitivity: float = 0.002

@onready var camera := %Camera3D
@onready var pivot_camera := %PivotCamera
@onready var walk_sfx := %WalkSFX
@onready var jump_sfx := %JumpSFX
@onready var arrow := %Arrow

var _planet: Node3D
var mouselook := Vector2.ZERO

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	# Mouse look
	if event is InputEventMouseMotion:
		mouselook += event.screen_relative

	# Release mouse with Escape
	if event.is_action_pressed("cancel_camera_control"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	# Get movement input
	var target_basis: Basis
	if _planet:
		var new_y = _planet.global_position.direction_to(global_position)
		var new_x = new_y.cross(global_basis.z.normalized()).normalized()
		var new_z = new_x.cross(new_y).normalized()
		target_basis = Basis(new_x, new_y, new_z)

	global_basis = global_basis.slerp(target_basis, 0.1).orthonormalized()
	up_direction = global_basis.y

	var exit := get_tree().get_first_node_in_group("Exit") as Node3D
	if exit:
		arrow.look_at(exit.global_position, global_basis.y)

	if not mouselook.is_zero_approx():
		rotate_object_local(Vector3.DOWN, mouselook.x * mouse_sensitivity)
		pivot_camera.rotation.x = clampf(pivot_camera.rotation.x - mouselook.y * mouse_sensitivity, -PI / 2, PI / 2)
		mouselook = Vector2.ZERO

	var joylook := Input.get_vector("look_left", "look_right", "look_down", "look_up")
	rotate_object_local(Vector3.DOWN, joylook.x * 0.1)
	pivot_camera.rotation.x = clampf(pivot_camera.rotation.x + joylook.y * 0.1, -PI / 2, PI / 2)

	# Convert input to world direction
	var input_dir = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	var direction = Vector3(input_dir.x, 0, input_dir.y)
	var local_velocity := velocity * global_basis

	if is_on_floor():
		# Movement with acceleration
		if direction:
			if not walk_sfx.is_playing():
				walk_sfx.play()
			local_velocity.x = move_toward(local_velocity.x, direction.x * speed, acceleration * delta)
			local_velocity.z = move_toward(local_velocity.z, direction.z * speed, acceleration * delta)
		else:
			local_velocity.x = move_toward(local_velocity.x, 0, acceleration * delta)
			local_velocity.z = move_toward(local_velocity.z, 0, acceleration * delta)

		if Input.is_action_just_released("jump"): # so that we can power a jump? also it works with the anims
			local_velocity.y = jump_velocity
		else:
			local_velocity.y = -9.8

	velocity = global_basis * local_velocity

	# Gravity
	if _planet and not is_on_floor():
		velocity -= target_basis.y.normalized() * _planet.attraction_strength * delta

	move_and_slide()

func follow_planet(planet: Node3D) -> void:
	_planet = planet
