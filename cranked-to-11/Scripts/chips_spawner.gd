extends Node2D

@export var chips : PackedScene



func spawn(type: int):
	Global.chip_type = type
	var chip = chips.instantiate()
	add_child(chip)
