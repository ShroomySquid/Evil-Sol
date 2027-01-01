extends AnimatableBody3D

@export var controller: XRController3D

func _physics_process(_delta: float) -> void:
	global_transform = controller.global_transform

func planet_field_feedback(delta: float, f: float) -> void:
	if controller:
		controller.trigger_haptic_pulse("haptic", 500, f, delta, 0)
