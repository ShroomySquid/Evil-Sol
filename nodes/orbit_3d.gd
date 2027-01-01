@tool
extends Node3D
class_name Orbit3D

const PATATE = 4.0
const DEFAULT_PLANET_FIELD = 0.2
const PLANET_FIELD_FEEDBACK = &"planet_field_feedback"

@export var preview := true

@export_range(-100, 100, 0.1, "suffix:revolution/minute")
var orbit_revolution: float = 1:
	set = _set_orbit_revolution

@export var orbit_radius: float = 1:
	set = _set_orbit_radius

@export var planet_rotation := Vector3.ZERO:
	set = _set_planet_rotation

@export var planet_scale: float = 1:
	set = _set_planet_scale

@export var planet_field: float = DEFAULT_PLANET_FIELD:
	get = _get_planet_field,
	set = _set_planet_field

var _planet: Node3D
var _field_query := PhysicsShapeQueryParameters3D.new()
var _field_result := PhysicsIntersectShapeResult3D.new()

var _revolution: float = 0:
	set(value):
		_revolution = fposmod(value, TAU)

var _spin := Vector3.ZERO

func _init() -> void:
	child_order_changed.connect(_update_planet_reference)
	_field_query.collide_with_areas = false
	_field_query.collide_with_bodies = true
	_field_query.collision_mask = 0b1000
	_field_query.motion = Vector3.ZERO
	_field_query.shape = SphereShape3D.new()
	_field_query.shape.radius = DEFAULT_PLANET_FIELD

func _ready() -> void:
	_update_planet_reference()
	if _planet:
		_update_planet_transform()

func _physics_process(delta: float) -> void:
	if Engine.is_editor_hint() and not preview:
		return

	_spin += TAU * planet_rotation / 60 * delta
	_revolution += TAU * orbit_revolution / 60 * delta

	if _planet:
		if not Engine.is_editor_hint():
			_orbit_feedback(delta)

		_update_planet_transform()

func _orbit_feedback(delta: float) -> void:
	_field_query.transform = Transform3D(Basis(), _planet.global_position)

	var hit := get_world_3d().direct_space_state.intersect_shape_into(_field_query, _field_result)
	if not hit:
		return

	for i in _field_result.get_intersection_count():
		var collider := _field_result.get_collider(i) as Node3D
		if not collider:
			continue

		var tangent := global_basis * Vector3.UP.cross(_planet.position).normalized()
		var diff := collider.global_position - _planet.global_position
		var push := tangent.dot(diff.normalized())
		var f := clampf(remap(diff.length(), planet_field * 0.5, planet_field * 0.9, 1, 0), 0, 1)

		if not is_zero_approx(f):
			_revolution += PATATE * push * f * TAU * minf(absf(orbit_revolution), 1) / 60 * delta

		if collider.has_method(PLANET_FIELD_FEEDBACK):
			collider.call(PLANET_FIELD_FEEDBACK, _planet.global_position, f)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			if _planet:
				_planet.transform = Transform3D.IDENTITY
		NOTIFICATION_EDITOR_POST_SAVE:
			if _planet:
				_update_planet_transform()

func _set_orbit_revolution(value: float) -> void:
	orbit_revolution = value

func _set_orbit_radius(value: float) -> void:
	orbit_radius = value
	if _planet:
		_update_planet_transform()

func _set_planet_rotation(value: Vector3) -> void:
	planet_rotation = value

func _set_planet_scale(value: float) -> void:
	planet_scale = value
	if _planet:
		_update_planet_transform()

func _get_planet_field() -> float:
	return _field_query.shape.radius

func _set_planet_field(value: float) -> void:
	_field_query.shape.radius = value

func _update_planet_reference() -> void:
	_planet = get_child(0) as Node3D

func _update_planet_transform() -> void:
	_planet.transform = Transform3D(
		Basis.from_euler(_spin).scaled(Vector3.ONE * planet_scale),
		Vector3(cos(_revolution), 0, sin(_revolution)) * orbit_radius,
	)
