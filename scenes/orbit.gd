@tool
extends Node3D

@export_range(-10, 10, 0.1, "suffix:revolution/minute")
var orbit_revolution: float = 1:
	set = _set_speed

@export var orbit_radius: float = 1:
	set = _set_radius

@export var planet_rotation := Vector3.ZERO:
	set = _set_planet_rotation

@export var planet_scene: PackedScene:
	set = _set_planet_scene

var _planet: Node3D

var _revolution: float = 0:
	set(value):
		_revolution = fposmod(value, TAU)

func _ready() -> void:
	_instantiate_planet()

func _process(delta: float) -> void:
	_revolution += TAU * orbit_revolution / 60 * delta
	if _planet:
		_planet.position = Vector3(cos(_revolution), 0, sin(_revolution)) * orbit_radius
		_planet.rotation += planet_rotation / 60 * delta

func _set_speed(value: float) -> void:
	orbit_revolution = value

func _set_radius(value: float) -> void:
	orbit_radius = value
	if _planet:
		_planet.position.z = orbit_radius

func _set_planet_rotation(value: Vector3) -> void:
	planet_rotation = value

func _set_planet_scene(value: PackedScene) -> void:
	planet_scene = value
	_instantiate_planet()

func _instantiate_planet() -> void:
	if _planet:
		_planet.queue_free()
		_planet = null
	if is_inside_tree() and planet_scene:
		_planet = planet_scene.instantiate()
		_planet.position.z = orbit_radius
		add_child(_planet)
