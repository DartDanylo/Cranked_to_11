extends CharacterBody2D
@export var inventory: PackedScene
var interactive = false
var zone_name = ""
const SPEED = 300.0
var inv: Control
var item = preload("res://item.tres")
var inv_open := false
func _physics_process(delta: float) -> void:
	if Dialogue.visible:
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
var id = 0
func _ready() -> void:
	if Global.player_position != null:
		position = Global.player_position
		$Camera2D.reset_smoothing()
	inv = inventory.instantiate()
	inv.hide()
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(inv)
func toggle_inventory() -> void:
	inv.visible = not inv.visible
	inv_open = inv.visible
	print(inv_open)
	
func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if Input.is_action_just_pressed("interact") and interactive == true:
		Global.player_position = position
		if zone_name == "Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		elif zone_name == "Casino_zone":
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")
		else:
			Dialogue.start(["This is a test dialogue", "i guess"])
			await Dialogue.finished
			Dialogue.ask("Test question?",["yes", "no", "fuck off"])
			
			var answer = await Dialogue.choice_made
			print(answer)
			if answer == 2:
				get_tree().quit()
			
	elif Input.is_action_just_pressed("inventory"):
		toggle_inventory()
	elif Input.is_action_just_pressed("interact") and inv_open:
		inv.inventory.add_item(item, 1)




func _on_interactive_zone_area_entered(area: Area2D):
	interactive = true
	zone_name = area.name
	


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	interactive = false
