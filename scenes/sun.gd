@tool
extends Node3D

signal death()

@export var sun_radius: float = 1
@export var sun_speed: float = 2

@onready var mesh_instance: MeshInstance3D = $MeshInstance3D
@onready var sun_shape: SphereShape3D = $Area3D/CollisionShape3D.shape

func enable() -> void:
	$Area3D.monitoring = true

func _physics_process(delta: float) -> void:
	if not Engine.is_editor_hint():
		sun_radius += sun_speed * delta
		sun_shape.radius = sun_radius
		prints(sun_shape.radius)

	mesh_instance.scale = Vector3.ONE * sun_radius

func _on_area_3d_body_entered(_body: Node3D) -> void:
	death.emit()
