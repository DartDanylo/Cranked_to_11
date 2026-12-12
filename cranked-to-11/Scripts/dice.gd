extends CanvasLayer


@onready var text: RichTextLabel = $Text
@onready var player_dice: Sprite2D = $You/PlayerDice
@onready var opponent_dice: Sprite2D = $House/HouseDice
@onready var line_edit: LineEdit = $LineEdit


var is_rolling := false


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel") and not is_rolling:
		get_tree().change_scene_to_file("res://Scenes/game.tscn")


func _on_button_pressed() -> void:
	if is_rolling:
		return
	var bet = int(line_edit.text)
	if bet <= 0:
		text.text = "Bad bet"
		return
	if Global.cash < bet:
		text.text = "No money"
		return

	is_rolling = true
	Global.update_stat("cash", -bet)
	text.text = "..."

	for i in 10:
		player_dice.frame = randi_range(0, 5)
		opponent_dice.frame = randi_range(0, 5)
		await get_tree().create_timer(0.08).timeout

	var player_roll = randi_range(1, 6)
	var opponent_roll = randi_range(1, 6)
	player_dice.frame = player_roll - 1
	opponent_dice.frame = opponent_roll - 1

	if player_roll > opponent_roll:
		text.text = "You win"
		Global.update_stat("cash", bet * 2)
	elif player_roll == opponent_roll:
		text.text = "Draw"
		Global.update_stat("cash", bet)
	else:
		text.text = "You lose"

	is_rolling = false
