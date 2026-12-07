extends CanvasLayer

@onready var text: RichTextLabel = $Text
@onready var spin_anim: AnimationPlayer = $TextureRect/AnimationPlayer

var is_spinning = false

func spin_start():
	if is_spinning:
		return
	is_spinning = true
	var anim: Animation = spin_anim.get_animation("spin")
	anim.track_set_key_value(0, 1, randf_range(2500, 3000))
	spin_anim.play("spin")

func _on_area_2d_area_entered(area: Area2D):
	var number = area.name
	text.text = String(number).trim_prefix("Red").trim_prefix("Black").trim_prefix("Green")
	if "Red" in area.name:
		text.add_theme_color_override("font_outline_color", Color(1.0, 0.314, 0.251, 1.0))
	elif "Black" in area.name:
		text.add_theme_color_override("font_outline_color", Color(0.077, 0.065, 0.059, 1.0))
	else:
		text.add_theme_color_override("font_outline_color", Color(0.114, 0.631, 0.088, 1.0))


func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	is_spinning = false
