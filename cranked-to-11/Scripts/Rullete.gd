extends CanvasLayer

@onready var text: RichTextLabel = $Text
@onready var spin_anim: AnimationPlayer = $TextureRect/AnimationPlayer

@onready var chips_spawner: Node2D = $Chips_spawner


var is_spinning := false
var bet := 0
var bet_color := ""
var roll_color := ""

signal spawn(type: int)

func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not is_spinning:
		get_tree().change_scene_to_file("res://Scenes/game.tscn")


func _on_button_pressed() -> void:
	if is_spinning:
		return
	if bet_color == "":
		text.text = "Pick a colour"
		return
	if bet <= 0:
		text.text = "Bad bet"
		return
	if Global.cash < bet:
		text.text = "No money"
		return

	is_spinning = true
	roll_color = ""
	Global.update_stat("cash", -bet)

	var anim := spin_anim.get_animation("spin")
	anim.track_set_key_value(0, 0, spin_anim.get_parent().rotation)
	anim.track_set_key_value(0, 1, spin_anim.get_parent().rotation + randf_range(30.0 ,500.0))
	spin_anim.play("spin")


func _on_area_2d_area_entered(area: Area2D):
	var number = String(area.name).trim_prefix("Red").trim_prefix("Black").trim_prefix("Green")
	text.text = number
	if "Red" in area.name:
		roll_color = "Red"
		text.add_theme_color_override("font_outline_color", Color(1.0, 0.314, 0.251, 1.0))
	elif "Black" in area.name:
		roll_color = "Black"
		text.add_theme_color_override("font_outline_color", Color(0.077, 0.065, 0.059, 1.0))
	else:
		roll_color = "Green"
		text.add_theme_color_override("font_outline_color", Color(0.114, 0.631, 0.088, 1.0))


func _on_animation_player_animation_finished(_anim_name: StringName) -> void:
	is_spinning = false
	var number := text.text
	if roll_color == bet_color:
		var winnings := bet * (23 if roll_color == "Green" else 2)
		Global.update_stat("cash", winnings)
		text.text = "%s - you win $%d" % [number, winnings]
	else:
		text.text = "%s - you lose" % number
	bet = 0
	for child in chips_spawner.get_children():
		child.queue_free()


func _select_color(color: String) -> void:
	if is_spinning:
		return
	bet_color = color
	text.text = "Bet on %s" % color
	match color:
		"Green":
			text.add_theme_color_override("font_outline_color", Color(0.114, 0.631, 0.088, 1.0))
		"Black":
			text.add_theme_color_override("font_outline_color", Color(0.077, 0.065, 0.059, 1.0))
		"Red":
			text.add_theme_color_override("font_outline_color", Color(1.0, 0.314, 0.251, 1.0))


func _on_button_green_pressed() -> void:
	_select_color("Green")


func _on_button_black_pressed() -> void:
	_select_color("Black")


func _on_button_red_pressed() -> void:
	_select_color("Red")


func _on__chip_pressed() -> void:
	if is_spinning or bet >= Global.cash:
		return
	spawn.emit(0)
	bet += 1


func _on_reset_bet_pressed() -> void:
	bet = 0
	for child in chips_spawner.get_children():
		child.queue_free()


func _on__chip5_pressed() -> void:
	if is_spinning or bet+4 >= Global.cash:
		return
	spawn.emit(1)
	bet += 5


func _on__chip10_pressed() -> void:
	if is_spinning or bet+9 >= Global.cash:
		return
	spawn.emit(2)
	bet += 10


func _on__chip20_pressed() -> void:
	if is_spinning or bet+19 >= Global.cash:
		return
	spawn.emit(3)
	bet += 20


func _on__chip50_pressed() -> void:
	if is_spinning or bet+49 >= Global.cash:
		return
	spawn.emit(4)
	bet += 50


func _on__chip100_pressed() -> void:
	if is_spinning or bet+99 >= Global.cash:
		return
	spawn.emit(5)
	bet += 100
