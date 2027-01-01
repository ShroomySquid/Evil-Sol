extends Node3D

@export var controller: CharacterBody3D
@export var turn_speed: float = 12.0
var dir := Vector3.ZERO  # last facing direction, in world space
@onready var animation_player: AnimationPlayer = $AnimationPlayer

func _physics_process(delta: float) -> void:
	_update_rotation(delta)
	_update_animation()

func _update_rotation(delta: float) -> void:
	var move_dir := _get_move_dir()
	var moving := move_dir.length() > 0.1

	if moving:
		var target_angle := atan2(move_dir.x, move_dir.y)
		rotation.y = lerp_angle(rotation.y, target_angle, 1.0 - exp(-turn_speed * delta))
	elif controller.is_on_floor() and dir != Vector3.ZERO:
		var local_facing := dir * controller.global_basis
		rotation.y = atan2(local_facing.x, local_facing.z)

	dir = global_basis.z

func _update_animation() -> void:
	if not controller.is_on_floor():
		_play("idle/jump_air")
	elif Input.is_action_pressed("jump"):
		_play("jump_shake")
	elif _get_move_dir().length() > 0.1:
		_play("Movement")
	else:
		_play("idle/idle")

func _get_move_dir() -> Vector2:
	var local_velocity := controller.velocity * controller.global_basis
	return Vector2(local_velocity.x, local_velocity.z)

func _play(anim: StringName) -> void:
	if animation_player.assigned_animation != anim:
		animation_player.play(anim, 0.1)  
		
