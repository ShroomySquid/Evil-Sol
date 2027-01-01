extends CharacterBody3D

@export var speed: float = 5.0
@export var acceleration: float = 10.0
@export var jump_velocity: float = 10.0
@export var mouse_sensitivity: float = 0.002

@onready var camera := %Camera3D
@onready var pivot_camera: Node3D = %PivotCamera

var _planet: Node3D

var is_gravity := false
#var is_on_planet_surface := false
var gravity_str: float
var planet_position: Vector3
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
	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)
	if _planet:
		var new_y = _planet.global_position.direction_to(global_position)
		var new_x = new_y.cross(global_basis.z.normalized()).normalized()
		var new_z = new_x.cross(new_y).normalized()
		target_basis = Basis(new_x, new_y, new_z)

	# global_basis = global_basis.slerp(temp_global_basis, 0.1).orthonormalized()
	global_basis = target_basis
	up_direction = global_basis.y

	if not mouselook.is_zero_approx():
		rotate_object_local(Vector3.DOWN, mouselook.x * mouse_sensitivity)
		pivot_camera.rotation.x = clampf(pivot_camera.rotation.x - mouselook.y * mouse_sensitivity, -PI / 2, PI / 2)
		mouselook = Vector2.ZERO

	# Convert input to world direction
	var direction = Vector3(input_dir.x, 0, input_dir.y).normalized()
	var local_velocity := get_real_velocity() * global_basis

	if is_on_floor():
		# Movement with acceleration
		if direction:
			local_velocity.x = move_toward(local_velocity.x, direction.x * speed, acceleration * delta)
			local_velocity.z = move_toward(local_velocity.z, direction.z * speed, acceleration * delta)
		else:
			local_velocity.x = move_toward(local_velocity.x, 0, acceleration * delta)
			local_velocity.z = move_toward(local_velocity.z, 0, acceleration * delta)

	velocity = global_basis * local_velocity

	if _planet:
		velocity -= target_basis.y.normalized() * 9.8 * delta

	# Jump
	if Input.is_action_just_pressed("jump") && is_on_floor():
		velocity += target_basis.y * jump_velocity

	move_and_slide()

func follow_planet(planet: Node3D) -> void:
	_planet = planet

func apply_gravity(new_gravity_str, new_planet_position):
	is_gravity = true
	# velocity = Vector3.ZERO
	# move_and_slide()
	gravity_str = new_gravity_str
	planet_position = new_planet_position

func remove_gravity():
	pass
	# is_gravity = false

func planet_surface_reached():
	pass
	#is_on_planet_surface = true

func planet_surface_exited():
	pass
	#is_on_planet_surface = false
