extends CanvasLayer


@onready var text: RichTextLabel = $Text
@onready var spin_anim: AnimationPlayer = $TextureRect/AnimationPlayer
@onready var line_edit: LineEdit = $LineEdit
@onready var option_button: OptionButton = $OptionButton


var is_spinning := false
var bet_color := ""
var roll_color := ""


func _on_button_pressed() -> void:
	var bet = int(line_edit.text)
	if is_spinning:
		return
	if Global.cash < bet:
		text.text = "No money"
		return

	is_spinning = true
	roll_color = ""
	if option_button.selected == -1:
		option_button.text = "Select colour please"
	
			
	bet_color = option_button.get_item_text(option_button.selected)
	Global.update_stat("cash", -bet)

	var anim := spin_anim.get_animation("spin")
	anim.track_set_key_value(0, 0, spin_anim.get_parent().rotation)
	anim.track_set_key_value(0, 1, spin_anim.get_parent().rotation + randi_range(30, 50))
	spin_anim.play("spin")


func spin_start() -> void:
	pass 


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


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	var bet = int(line_edit.text)
	is_spinning = false
	if roll_color == bet_color:
		Global.update_stat("cash", bet * (23 if roll_color == "Green" else 2))
