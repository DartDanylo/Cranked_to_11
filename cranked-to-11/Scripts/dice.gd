extends CanvasLayer



@onready var text: RichTextLabel = $Text
@onready var player_dice: Sprite2D = $You/PlayerDice
@onready var opponent_dice: Sprite2D = $House/HouseDice
@onready var line_edit: LineEdit = $LineEdit
@onready var you_label: Label = $You
@onready var roll_button: Button = $Button
@onready var cash_out_button: Button = $CashOut

var is_rolling := false
var pot := 0
var streak := 0


func _ready() -> void:
	line_edit.text = "1"


func _process(_delta: float) -> void:
	offset = Global.drunk_sway()


func _input(event: InputEvent) -> void:
	if is_rolling:
		return
	if event.is_action_pressed("ui_cancel"):
		cash_out()
		get_tree().change_scene_to_file("res://Scenes/game.tscn")
	elif event.is_action_pressed("ui_up"):
		line_edit.text = str(int(line_edit.text) + 1)
	elif event.is_action_pressed("ui_down"):
		line_edit.text = str(max(int(line_edit.text) - 1, 1))
	elif event.is_action_pressed("interact") and !is_rolling:
		_on_button_pressed()


func _on_button_pressed() -> void:
	if is_rolling:
		return

	var bet = pot
	if pot == 0:
		# a new bet from your own cash
		bet = int(line_edit.text)
		if bet <= 0:
			text.text = "Bad bet"
			return
		if Global.cash < bet:
			text.text = "No money"
			return
		if Global.drunk_bet(bet) != bet:
			bet = Global.cash
			text.text = "oops... ALL IN $" + str(bet)
		Global.update_stat("cash", -bet)

	is_rolling = true
	you_label.text = "You"
	for i in 10:
		player_dice.frame = randi_range(0, 5)
		opponent_dice.frame = randi_range(0, 5)
		await get_tree().create_timer(0.08).timeout

	var player_roll = randi_range(1, 6)
	var opponent_roll = randi_range(1, 6)
	player_dice.frame = player_roll - 1
	opponent_dice.frame = opponent_roll - 1

	
	var wild = Global.intoxication / 2
	var luck = randi_range(-wild, wild)
	player_roll += luck
	if luck > 0:
		you_label.text = "You +" + str(luck) + " (drunk)"
	elif luck < 0:
		you_label.text = "You " + str(luck) + " (drunk)"

	if player_roll > opponent_roll:
		pot = bet * 2
		streak += 1
		if bet >= 5:
			Global.update_stat("social", 1)
		text.text = "You win! $" + str(pot) + " on the table"
		if streak >= 3:
			Global.update_stat("social", 1)
			text.text = str(streak) + " IN A ROW! THE CROWD GOES WILD"
	elif player_roll == opponent_roll:
		pot = bet
		text.text = "Draw. $" + str(pot) + " still on the table"
	else:
		pot = 0
		streak = 0
		if bet >= 5:
			Global.update_stat("social", -1)
		text.text = "You lose"

	update_buttons()
	is_rolling = false


func _on_all_in_pressed() -> void:
	if is_rolling or pot > 0:
		return
	line_edit.text = str(Global.cash)
	_on_button_pressed()


func _on_cash_out_pressed() -> void:
	cash_out()


func cash_out() -> void:
	if pot > 0:
		Global.update_stat("cash", pot)
		text.text = "You take $" + str(pot)
	pot = 0
	streak = 0
	update_buttons()


func update_buttons() -> void:
	if pot > 0:
		roll_button.text = "LET IT RIDE ($" + str(pot) + ")"
		cash_out_button.show()
	else:
		roll_button.text = "Roll"
		cash_out_button.hide()
