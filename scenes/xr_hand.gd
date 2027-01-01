extends AnimatableBody3D

@export var controller: XRController3D

@onready var particles: GPUParticles3D = %GPUParticles3D
@onready var laser_sfx := %LaserSFX

class Feedback:
	var planet_position: Vector3
	var factor: float

var _feedbacks: Array[Feedback] = []

func _physics_process(delta: float) -> void:
	global_transform = Transform3D(controller.global_basis.scaled(global_basis.get_scale()), controller.global_position)

	if _feedbacks.size() > 0:
		if _feedbacks.size() > 1:
			_feedbacks.sort_custom(func(a: Feedback, b: Feedback):
				return global_position.distance_squared_to(a.planet_position) < global_position.distance_squared_to(b.planet_position)
			)
		var feedback := _feedbacks[0]

		particles.global_basis = Basis.looking_at(global_position.direction_to(feedback.planet_position), Vector3.UP)
		if is_zero_approx(feedback.factor):
			laser_sfx.stop()
			particles.emitting = false
		else:
			laser_sfx.play()
			particles.emitting = true
			particles.amount = roundi(remap(feedback.factor, 0, 1, 200, 500))

		if controller:
			var amplitude := remap(feedback.factor, 0, 1, 0, 0.4)
			controller.trigger_haptic_pulse("haptic", 150, amplitude, delta, 0)

	_feedbacks.clear()

func planet_field_feedback(planet_position: Vector3, factor: float) -> void:
	var feedback := Feedback.new()
	feedback.planet_position = planet_position
	feedback.factor = factor
	_feedbacks.append(feedback)
