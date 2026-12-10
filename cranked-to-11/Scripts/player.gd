extends CharacterBody2D

var interactive = false
var zone_name = ""
const SPEED = 150.0

func _physics_process(delta: float) -> void:
	if Dialogue.visible:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	

func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if Input.is_action_just_pressed("interact") and interactive == true:
		if zone_name == "Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		else:
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")




func _on_interactive_zone_area_entered(area: Area2D):
	interactive = true
	zone_name = area.name
	Dialogue.start(["Yo.", "Rough night?"])
	Dialogue.ask("huh??", ["what", "idk"])
	var pick = await Dialogue.choice_made
	print(pick)
	await Dialogue.finished


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	interactive = false
