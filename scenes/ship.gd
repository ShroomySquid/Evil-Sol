extends AnimatableBody3D

@onready var label: Label3D = %Label3D

func _physics_process(_delta: float) -> void:
	var player := get_tree().get_first_node_in_group("Player") as Node3D
	if player:
		label.text = "EXIT (%dm)" % player.global_position.distance_to(global_position)
