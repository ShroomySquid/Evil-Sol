extends AnimatableBody3D

@export var attraction_strength: float = 10.0

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		body.apply_gravity(attraction_strength, self.position)

func _on_area_3d_body_exited(body):
	if body.is_in_group("Player"):
		body.remove_gravity()

func _on_surface_area_body_entered(body):
	if body.is_in_group("Player"):
		body.planet_surface_reached()

func _on_surface_area_body_exited(body):
	if body.is_in_group("Player"):
		body.planet_surface_exited()
