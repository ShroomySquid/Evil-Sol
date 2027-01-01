extends AnimatableBody3D

@export var controller: XRController3D

@onready var particles: GPUParticles3D = %GPUParticles3D
@onready var laser_sfx := %LaserSFX

class Feedback:
	var planet_position: Vector3
	var factor: float

var _feedbacks: Array[Feedback] = []

func _physics_process(delta: float) -> void:
	global_transform = Transform3D(
		controller.global_basis.orthonormalized().scaled(global_basis.get_scale()),
		controller.global_position,
	)
	if _feedbacks.size() > 0:
		if _feedbacks.size() > 1:
			_feedbacks.sort_custom(func(a: Feedback, b: Feedback):
				return global_position.distance_squared_to(a.planet_position) < global_position.distance_squared_to(b.planet_position)
			)
		var feedback := _feedbacks[0]

		particles.look_at(feedback.planet_position)

		if is_zero_approx(feedback.factor):
			particles.emitting = false
			laser_sfx.stop()
		else:
			particles.emitting = true
			particles.amount_ratio = feedback.factor
			if not laser_sfx.playing:
				laser_sfx.play()

		if controller:
			var amplitude := remap(feedback.factor, 0, 1, 0, 0.4)
			controller.trigger_haptic_pulse("haptic", 1, amplitude, delta, 0)

	_feedbacks.clear()

func planet_field_feedback(planet_position: Vector3, factor: float) -> void:
	var feedback := Feedback.new()
	feedback.planet_position = planet_position
	feedback.factor = factor
	_feedbacks.append(feedback)
