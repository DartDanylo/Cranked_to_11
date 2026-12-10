extends CharacterBody2D
@export var inventory: PackedScene
var interactive = false
var zone_name = ""
const SPEED = 300.0
var inv: Control

func _physics_process(delta: float) -> void:
	if Dialogue.visible:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
var id = 0
func _ready() -> void:
	inv = inventory.instantiate()
	inv.hide()
	inv.offset_left = 400
	inv.offset_top = 500
	inv.offset_right = 600	
	inv.offset_bottom = 300	
	
	add_child(inv)
	toggle_inventory()
func toggle_inventory() -> void:
	inv.visible = not inv.visible
func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if Input.is_action_just_pressed("interact") and interactive == true:
		if zone_name == "Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		else:
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")
	elif Input.is_action_just_pressed("inventory"):
		toggle_inventory()
		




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
