extends CanvasLayer

# Roulette. Pick a colour, bet, spin. Red/black pays x2, green pays x23.
# The croupier comments on everything you do - change his lines below.

var croupier_lines = {
	"hello": ["place your bets guys", "ah you again. how delightful", "the wheel has been expecting you"],
	"spin": ["round and round...", "let's go gambling", "here goes nothing"],
	"win": ["won't you run another", "good for you..."],
	"green": ["*insert ohnepixel but now hes screaming green*", "holy fuck", "i need to sit down"],
	"lose": ["thanks for the donation bum", "bummers, eh", "better luck next time"],
	"all_in": ["EVERYTHING? oh, i LOVE this job", "i'd also put my soul in your place"],
	"wrong_colour": ["not the right one?"],
	"broke": ["well duh bet your sock or something", "go take out a loan and comeback"],
}

@onready var text: RichTextLabel = $Text #
@onready var result_label: Label = $Result
@onready var croupier_label: Label = $Croupier
@onready var wheel: TextureRect = $TextureRect
@onready var spin_anim: AnimationPlayer = $TextureRect/AnimationPlayer
@onready var line_edit: LineEdit = $LineEdit

var is_spinning := false
var bet := 0
var bet_color := ""
var roll_color := ""
var all_in := false
var meant_color := "" 
var shake := 0.0 


func _ready() -> void:
	line_edit.text = "1"
	croupier_says("hello")


func _process(delta: float) -> void:
	offset = Global.drunk_sway() + Vector2(randf_range(-shake, shake), randf_range(-shake, shake))
	shake = move_toward(shake, 0.0, delta * 30.0)


func croupier_says(what: String) -> void:
	croupier_label.text = "CROUPIER: " + croupier_lines[what].pick_random()


func _input(event: InputEvent) -> void:
	if is_spinning:
		return
	if event.is_action_pressed("ui_cancel"):
		get_tree().change_scene_to_file("res://Scenes/game.tscn")
	elif event.is_action_pressed("ui_up"):
		line_edit.text = str(int(line_edit.text) + 1)
	elif event.is_action_pressed("ui_down"):
		line_edit.text = str(max(int(line_edit.text) - 1, 1))


func _on_all_in_pressed() -> void:
	if is_spinning:
		return
	line_edit.text = str(Global.cash)
	_on_button_pressed()
	if is_spinning:
		all_in = true
		croupier_says("all_in")


func _on_button_pressed() -> void:
	if is_spinning:
		return
	if bet_color == "":
		result_label.text = "Pick a colour"
		return
	bet = int(line_edit.text)
	if Global.cash == 0:
		croupier_says("broke")
		return
	if bet <= 0:
		result_label.text = "Bad bet"
		return
	if Global.cash < bet:
		result_label.text = "No money"
		return

	all_in = Global.drunk_bet(bet) != bet
	if all_in:
		bet = Global.cash

	
	meant_color = ""
	if randf() < Global.drunkness() * 0.5:
		meant_color = bet_color
		while bet_color == meant_color:
			bet_color = ["Red", "Black", "Green"].pick_random()

	is_spinning = true
	roll_color = ""
	result_label.text = "$" + str(bet) + " on " + bet_color + "..."
	croupier_says("spin")
	Global.update_stat("cash", -bet)

	var anim := spin_anim.get_animation("spin")
	anim.track_set_key_value(0, 0, spin_anim.get_parent().rotation)
	anim.track_set_key_value(0, 1, spin_anim.get_parent().rotation + randf_range(30, 50))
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
	if roll_color == bet_color:
		var winnings = bet * 2
		if roll_color == "Green":
			winnings = bet * 23
		Global.update_stat("cash", winnings)
		if bet >= 5: 
			Global.update_stat("social", 1)
		result_label.text = "YOU WIN $" + str(winnings) + "!"
		result_label.modulate = Color(0.4, 1.0, 0.5)
		
		var pop = create_tween()
		pop.tween_property(wheel, "scale", Vector2(3.5, 3.5), 0.1)
		pop.tween_property(wheel, "scale", Vector2(3, 3), 0.3)
		if roll_color == "Green":
			shake = 25.0
			croupier_says("green")
		else:
			shake = 8.0
			croupier_says("win")
	else:
		if bet >= 5:
			Global.update_stat("social", -1)
		result_label.text = "you lose $" + str(bet)
		result_label.modulate = Color(1.0, 0.35, 0.35)
		croupier_says("lose")
	if all_in:
		result_label.text += " (ALL IN)"
	if meant_color != "":
		croupier_says("wrong_colour")
		bet_color = meant_color


func _select_color(color: String) -> void:
	if is_spinning:
		return
	bet_color = color
	result_label.text = "Betting on " + color
	result_label.modulate = Color.WHITE


func _on_button_green_pressed() -> void:
	_select_color("Green")


func _on_button_black_pressed() -> void:
	_select_color("Black")


func _on_button_red_pressed() -> void:
	_select_color("Red")
