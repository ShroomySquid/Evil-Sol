@tool
extends Node3D
class_name Orbit3D

const DEFAULT_PLANET_FIELD = 0.2
const PLANET_FIELD_FEEDBACK = &"planet_field_feedback"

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

func _init() -> void:
	child_order_changed.connect(_on_child_order_changed)
	_field_query.collide_with_areas = false
	_field_query.collide_with_bodies = true
	_field_query.collision_mask = 0b1000
	_field_query.motion = Vector3.ZERO
	_field_query.shape = SphereShape3D.new()
	_field_query.shape.radius = DEFAULT_PLANET_FIELD

func _ready() -> void:
	_planet = get_child(0) as Node3D

func _physics_process(delta: float) -> void:
	_revolution += TAU * orbit_revolution / 60 * delta
	if _planet:
		_planet.position = Vector3(cos(_revolution), 0, sin(_revolution)) * orbit_radius
		_planet.rotation += planet_rotation / 60 * delta
		_planet.scale = Vector3.ONE * planet_scale

		# if _planet is AnimatableBody3D:
		# 	_planet.constant_linear_velocity = (global_basis.y.normalized() * (orbit_revolution * TAU / 60.0)).cross(_planet.position)

		if Engine.is_editor_hint():
			return

		_field_query.transform = Transform3D(Basis(), _planet.global_position)

		var hit := get_world_3d().direct_space_state.intersect_shape_into(_field_query, _field_result)
		if not hit:
			return

		for i in _field_result.get_intersection_count():
			var collider := _field_result.get_collider(i) as Node3D
			if not collider:
				continue

			var direction := global_basis.y.cross(_planet.position).normalized() * signf(orbit_revolution)
			var diff := collider.global_position - _planet.global_position
			var dot := direction.dot(diff.normalized())
			var d := _planet.global_position.distance_to(collider.global_position)
			var f := clampf(remap(d, planet_field * 0.5, planet_field * 0.9, 1, 0), 0, 1)
			if not is_zero_approx(f):
				_revolution += 0.8 * dot * f * TAU * orbit_revolution / 60 * delta
			if collider.has_method(PLANET_FIELD_FEEDBACK):
				collider.call(PLANET_FIELD_FEEDBACK, _planet.global_position, f)

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_EDITOR_PRE_SAVE:
			if _planet:
				_planet.transform = Transform3D.IDENTITY

func _set_orbit_revolution(value: float) -> void:
	orbit_revolution = value

func _set_orbit_radius(value: float) -> void:
	orbit_radius = value
	if _planet:
		_planet.position.z = orbit_radius

func _set_planet_rotation(value: Vector3) -> void:
	planet_rotation = value

func _set_planet_scale(value: float) -> void:
	planet_scale = value
	if _planet:
		_planet.scale = Vector3.ONE * planet_scale

func _get_planet_field() -> float:
	return _field_query.shape.radius

func _set_planet_field(value: float) -> void:
	_field_query.shape.radius = value

func _on_child_order_changed() -> void:
	_planet = get_child(0) as Node3D
