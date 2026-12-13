extends CanvasLayer


var names = {"social": "SOCIAL", "battery": "SOCIAL BATTERY", "intoxication": "INTOXICATION", "cash": "$"}
var last_values = {} 
var popups = [] 


func _ready() -> void:
	layer = 9 
	remember_values()
	Global.stat_changed.connect(_on_stat_changed)
	Global.new_night.connect(remember_values)


func remember_values() -> void:
	last_values["social"] = Global.social
	last_values["battery"] = Global.battery
	last_values["intoxication"] = Global.intoxication
	last_values["cash"] = Global.cash


func _on_stat_changed(stat: String, value: int) -> void:
	if not names.has(stat):
		return
	var change = value - last_values[stat]
	last_values[stat] = value
	if change != 0:
		show_popup(stat, change)


func show_popup(stat: String, change: int) -> void:
	var label = Label.new()

	
	if stat == "cash":
		if change > 0:
			label.text = "+$" + str(change)
		else:
			label.text = "-$" + str(-change)
	elif change > 0:
		label.text = "+" + str(change) + " " + names[stat]
	else:
		label.text = str(change) + " " + names[stat]

	
	if abs(change) >= 3:
		label.text += "!!!"
		label.add_theme_font_size_override("font_size", 44)
	else:
		label.add_theme_font_size_override("font_size", 26)

	
	if change > 0:
		label.modulate = Color(0.4, 1.0, 0.5)
	else:
		label.modulate = Color(1.0, 0.35, 0.35)

	label.add_theme_constant_override("outline_size", 8)
	label.add_theme_color_override("font_outline_color", Color.BLACK)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.size.x = 700
	var screen_width = get_viewport().get_visible_rect().size.x
	label.position = Vector2(screen_width / 2 - 350, 110 + popups.size() * 48)
	add_child(label)
	popups.append(label)

	
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 40, 1.8)
	tween.tween_property(label, "modulate:a", 0.0, 1.0).set_delay(0.8)
	await tween.finished
	popups.erase(label)
	label.queue_free()
