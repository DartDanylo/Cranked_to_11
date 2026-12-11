extends CharacterBody2D

const SPEED = 300.0

@export var inventory: PackedScene

var inv: Control
var inv_open := false
var item = preload("res://item.tres")

# Interaction zones the player is currently standing in, most recent last.
var zones: Array[Area2D] = []


func _ready() -> void:
	if Global.player_position != null:
		position = Global.player_position
		$Camera2D.reset_smoothing()
	inv = inventory.instantiate()
	inv.hide()
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(inv)


func _physics_process(_delta: float) -> void:
	if Dialogue.visible:
		return
	if inv_open:
		# The movement keys drive the inventory selection while it is open.
		velocity = Vector2.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()


func toggle_inventory() -> void:
	inv.visible = not inv.visible
	inv_open = inv.visible


func current_zone() -> String:
	return String(zones.back().name) if not zones.is_empty() else ""


func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if event.is_action_pressed("inventory"):
		toggle_inventory()
	elif event.is_action_pressed("interact"):
		if not zones.is_empty():
			interact(current_zone())
		elif inv_open and OS.is_debug_build():
			# Debug helper: E with the inventory open adds a test item.
			inv.inventory.add_item(item, 1)


func interact(zone_name: String) -> void:
	Global.player_position = position
	match zone_name:
		"Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		"Casino_zone":
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")
		_:
			Dialogue.start(["This is a test dialogue", "i guess"])
			await Dialogue.finished
			Dialogue.ask("Test question?", ["yes", "no", "fuck off"])
			var answer = await Dialogue.choice_made
			print("Dialogue answer: ", answer)


func _on_interactive_zone_area_entered(area: Area2D) -> void:
	if area not in zones:
		zones.append(area)


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	zones.erase(area)
