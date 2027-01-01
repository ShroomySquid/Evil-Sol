extends Node3D

@onready var sub_viewport: SubViewport = %SubViewport
@onready var origin: XROrigin3D = %XROrigin3D
@onready var head: XRCamera3D = %Head
@onready var left: XRController3D = %Left
@onready var right: XRController3D = %Right

func _ready() -> void:
	set_notify_transform(true)
	_update_world_scale()

func _notification(what: int) -> void:
	match what:
		NOTIFICATION_TRANSFORM_CHANGED:
			_update_world_scale()

func _update_world_scale() -> void:
	origin.world_scale = scale.y
