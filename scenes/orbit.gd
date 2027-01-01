@tool
extends Node3D

const DEFAULT_FIELD_SHAPE = preload("res://resources/default_planet_field.tres")
const PLANET_FIELD_FEEDBACK = &"planet_field_feedback"

@export_range(-100, 100, 0.1, "suffix:revolution/minute")
var orbit_revolution: float = 1:
	set = _set_orbit_revolution

@export var orbit_radius: float = 1:
	set = _set_orbit_radius

@export var planet_rotation := Vector3.ZERO:
	set = _set_planet_rotation

@export var planet_field: Shape3D = DEFAULT_FIELD_SHAPE:
	get = _get_planet_field,
	set = _set_planet_field

var _planet: Node3D
var _field_query := PhysicsShapeQueryParameters3D.new()
var _field_result := PhysicsIntersectShapeResult3D.new()

var _revolution: float = 0:
	set(value):
		_revolution = fposmod(value, TAU)

func _init() -> void:
	_field_query.collide_with_areas = false
	_field_query.collide_with_bodies = true
	_field_query.collision_mask = 0b1000
	_field_query.motion = Vector3.ZERO
	_field_query.shape = DEFAULT_FIELD_SHAPE

func _process(delta: float) -> void:
	_revolution += TAU * orbit_revolution / 60 * delta
	if _planet:
		_planet.position = Vector3(cos(_revolution), 0, sin(_revolution)) * orbit_radius
		_planet.rotation += planet_rotation / 60 * delta

func _physics_process(delta: float) -> void:
	if planet_field and _planet:
		_field_query.transform = Transform3D(Basis(), _planet.global_position)
		var hit := get_world_3d().direct_space_state.intersect_shape_into(_field_query, _field_result)
		if hit:
			print("hit?", hit)
			var collider := _field_result.get_collider(0) as Node3D
			print("collider?", collider)
			if collider:
				var s := signf(_planet.global_position.signed_angle_to(collider.global_position, global_basis.y))
				var d := _planet.global_position.distance_to(collider.global_position)
				var f := clampf(remap(d, 0, 0.05, 0, 1), 0, 1)
				_revolution += s * f * TAU * orbit_revolution / 60 * delta

				if collider.has_method(PLANET_FIELD_FEEDBACK):
					collider.call(PLANET_FIELD_FEEDBACK, delta, f)

func _set_orbit_revolution(value: float) -> void:
	orbit_revolution = value

func _set_orbit_radius(value: float) -> void:
	orbit_radius = value
	if _planet:
		_planet.position.z = orbit_radius

func _set_planet_rotation(value: Vector3) -> void:
	planet_rotation = value

func _get_planet_field() -> Shape3D:
	return _field_query.shape

func _set_planet_field(value: Shape3D) -> void:
	_field_query.shape = value

func _on_child_order_changed() -> void:
	_planet = get_child(0) as Node3D
