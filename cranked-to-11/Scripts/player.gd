extends CharacterBody2D

var interactive = false
const SPEED = 300.0

func _physics_process(delta: float) -> void:
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	

func _input(event: InputEvent) -> void:
	if Input.is_action_just_pressed("interact") and interactive == true:
		get_tree().change_scene_to_file("res://Scenes/roullete.tscn")




func _on_interactive_zone_area_entered(area: Area2D):
	interactive = true


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	interactive = false
