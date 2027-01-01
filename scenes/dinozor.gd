extends CharacterBody3D

const ACCEL = 0.1

static var RNG = RandomNumberGenerator.new()

var speed := RNG.randf_range(5, 10)
var direction := Vector2.ZERO

@onready var timer: Timer = %Timer

func _ready() -> void:
	_pick_random_direction()

func _physics_process(delta: float) -> void:
	var local_velocity := get_real_velocity() * global_basis

	if is_on_floor():
		local_velocity.x = move_toward(local_velocity.x, direction.x * speed, ACCEL * delta)
		local_velocity.z = move_toward(local_velocity.z, direction.y * speed, ACCEL * delta)
	else:
		local_velocity.x = move_toward(local_velocity.x, 0, ACCEL * delta)
		local_velocity.z = move_toward(local_velocity.z, 0, ACCEL * delta)

	velocity = global_basis * local_velocity

	# gravity
	if not is_on_floor():
		velocity += global_basis * Vector3(0, -9.8, 0) * delta

	var slide := move_and_slide()
	if slide:
		var collision := get_last_slide_collision()
		var y := collision.get_normal().normalized()
		var x := y.cross(global_basis.z).normalized()
		var z := y.cross(x).normalized()
		global_basis = Basis(x, y, z)

	up_direction = global_basis.y

func _pick_random_direction() -> void:
	direction = Vector2(RNG.randf_range(-1, 1), RNG.randf_range(1, 0)).normalized()
	timer.start(RNG.randf_range(0.5, 5))
