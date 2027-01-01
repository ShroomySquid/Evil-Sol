extends Node3D
class_name Spiral3D

enum Axis {X, Y, Z}

@export var spiral_axis := Axis.Y

func _init() -> void:
	child_order_changed.connect(_update_children)

func _ready() -> void:
	_update_children()

func _update_children() -> void:
	var count := get_child_count()
	for i in range(count):
		var child := get_child(i) as Node3D
		if child:
			match spiral_axis:
				Axis.X: child.rotation.x = i * TAU / count
				Axis.Y: child.rotation.y = i * TAU / count
				Axis.Z: child.rotation.z = i * TAU / count
