@tool
extends Node3D

@export_range(-10, 10, 0.1, "suffix:revolution/minute")
var orbit_revolution: float = 1:
	set = _set_orbit_revolution

@export var orbit_radius: float = 1:
	set = _set_orbit_radius

@export var planet_rotation := Vector3.ZERO:
	set = _set_planet_rotation

var _planet: Node3D

var _revolution: float = 0:
	set(value):
		_revolution = fposmod(value, TAU)

func _process(delta: float) -> void:
	_revolution += TAU * orbit_revolution / 60 * delta
	if _planet:
		_planet.position = Vector3(cos(_revolution), 0, sin(_revolution)) * orbit_radius
		_planet.rotation += planet_rotation / 60 * delta

func _set_orbit_revolution(value: float) -> void:
	orbit_revolution = value

func _set_orbit_radius(value: float) -> void:
	orbit_radius = value
	if _planet:
		_planet.position.z = orbit_radius

func _set_planet_rotation(value: Vector3) -> void:
	planet_rotation = value

func _on_child_order_changed() -> void:
	_planet = get_child(0) as Node3D
