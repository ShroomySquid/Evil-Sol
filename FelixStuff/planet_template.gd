@tool
extends AnimatableBody3D

@export var attraction_strength: float = 10.0

@export var planet_scale: float = 1:
	set(value):
		planet_scale = value
		if is_node_ready():
			_apply_planet_scale()

@onready var planet_mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var planet_shape: CollisionShape3D = $CollisionShape3D
@onready var planet_field: CollisionShape3D = $GravityArea/CollisionShape3D

func _ready() -> void:
	planet_shape.shape = planet_shape.shape.duplicate()
	planet_field.shape = planet_field.shape.duplicate()
	_apply_planet_scale()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			_reset_planet_scale()
		NOTIFICATION_EDITOR_POST_SAVE:
			_apply_planet_scale()

func _reset_planet_scale() -> void:
	planet_mesh_instance.scale = Vector3.ONE
	planet_shape.shape.radius = 1
	planet_field.shape.radius = 2

func _apply_planet_scale() -> void:
	planet_mesh_instance.scale = Vector3.ONE * planet_scale
	planet_shape.shape.radius = planet_scale
	planet_field.shape.radius = 2 * planet_scale

func _on_area_3d_body_entered(body):
	if body.is_in_group("Player"):
		body.follow_planet(self)
