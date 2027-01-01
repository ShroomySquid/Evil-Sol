extends AnimatableBody3D

@export var attraction_strength: float = 10.0

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		body.follow_planet(self)
