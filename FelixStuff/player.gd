extends CharacterBody3D

@onready var camera := %Camera3D

@export var speed: float = 5.0
@export var acceleration: float = 10.0
@export var jump_velocity: float = 10.0
@export var mouse_sensitivity: float = 0.002

var is_gravity := false
var is_on_planet_surface := false
var gravity_str : float
var planet_position : Vector3
var local_velocity := Vector3.ZERO
var temp_global_basis : Basis

func _ready():
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _unhandled_input(event):
	# Mouse look
	if event is InputEventMouseMotion:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera.rotate_x(-event.relative.y * mouse_sensitivity)

		# Prevent camera from flipping
		camera.rotation.x = clamp(camera.rotation.x, deg_to_rad(-89),deg_to_rad(89))
	# Release mouse with Escape
	if event.is_action_pressed("cancel_camera_control"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

func _physics_process(delta):
	# Get movement input
	var input_dir = Input.get_vector(
		"move_left",
		"move_right",
		"move_up",
        "move_down"
	)
	if is_gravity:
		var new_y = planet_position.direction_to(global_position)
		var new_x = new_y.cross(global_basis.z).normalized()
		var new_z = new_x.cross(new_y).normalized()
		global_basis = Basis(new_x, new_y, new_z)
		
	# Convert input to world direction
	var direction = Vector3(input_dir.x, 0, input_dir.y).normalized()
	
	# Movement with acceleration
	if direction && is_on_planet_surface:
		local_velocity.x = move_toward(local_velocity.x,direction.x * speed,acceleration * delta)
		local_velocity.z = move_toward(local_velocity.z,direction.z * speed,acceleration * delta)
	else:
		local_velocity.x = move_toward(local_velocity.x, 0, acceleration * delta)
		local_velocity.z = move_toward(local_velocity.z, 0, acceleration * delta)

	# Gravity
	if is_gravity:
		local_velocity.y -= gravity_str * delta
	
	# Surface
	if is_on_planet_surface && local_velocity.y < 0.0:
		local_velocity.y = 0.0

	# Jump
	if Input.is_action_just_pressed("jump") && is_on_planet_surface:
		local_velocity.y = jump_velocity
	
	velocity = global_basis * local_velocity
	move_and_slide()

func apply_gravity(new_gravity_str, new_planet_position):
	is_gravity = true
	gravity_str = new_gravity_str
	planet_position = new_planet_position

func remove_gravity():
	is_gravity = false

func planet_surface_reached():
	is_on_planet_surface = true
	
func planet_surface_exited():
	is_on_planet_surface = false
