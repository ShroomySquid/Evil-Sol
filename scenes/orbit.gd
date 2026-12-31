@tool
extends Node3D

@export_range(0, 10, 0.1, "suffix:revolution/minute")
var speed: float = 1:
    set = _set_speed

@export var radius: float = 10:
    set = _set_radius

@export var planet_scene: PackedScene:
    set = _set_planet_scene

var _pivot := Node3D.new()
var _planet: Node3D

func _init() -> void:
    add_child(_pivot)

func _ready() -> void:
    _instantiate_planet()

func _process(delta: float) -> void:
    _pivot.rotate_y(TAU * speed / 60 * delta)

func _set_speed(value: float) -> void:
    speed = value

func _set_radius(value: float) -> void:
    radius = value
    if _planet:
        _planet.position.z = radius

func _set_planet_scene(value: PackedScene) -> void:
    planet_scene = value
    _instantiate_planet()

func _instantiate_planet() -> void:
    if _planet:
        _planet.queue_free()
        _planet = null
    if is_inside_tree() and planet_scene:
        _planet = planet_scene.instantiate()
        _planet.position.z = radius
        _pivot.add_child(_planet)
