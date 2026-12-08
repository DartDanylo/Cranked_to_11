extends CharacterBody2D

var interactive = false
var zone_name = ""
const SPEED = 300.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and interactive == true:
		if zone_name == "Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		else:
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")




func _on_interactive_zone_area_entered(area: Area2D):
	interactive = true
	zone_name = area.name


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	interactive = false
