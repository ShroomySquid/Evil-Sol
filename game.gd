extends Node3D

@export var steffy_scene: PackedScene

@onready var start: Node3D = %Start
@onready var music_player := %MusicPlayer

func _ready() -> void:
	music_player.play()
	if steffy_scene:
		_spawn_steffy_deferred()

func _spawn_steffy_deferred() -> void:
	await get_tree().physics_frame
	await get_tree().physics_frame
	_spawn_steffy()

func _spawn_steffy() -> void:
	var steffy: CharacterBody3D = steffy_scene.instantiate()
	get_tree().root.add_child(steffy)
	steffy.transform = Transform3D(start.global_basis.orthonormalized(), start.global_position)
	steffy.up_direction = steffy.basis.y.normalized()
