extends CanvasLayer

# Big floating text every time a stat changes ("+2 SOCIAL", "-$5").
# This is an autoload, so it works everywhere: in the club AND in the minigames.

var names = {"social": "SOCIAL", "battery": "SOCIAL BATTERY", "intoxication": "INTOXICATION", "cash": "$"}
var last_values = {} # what each stat was before, so we know how much it changed
var popups = [] # popups on screen right now, new ones go underneath them


func _ready() -> void:
	layer = 9 # above the game, below the dialogue box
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

	# the text, like "+2 SOCIAL" or "-$5"
	if stat == "cash":
		if change > 0:
			label.text = "+$" + str(change)
		else:
			label.text = "-$" + str(-change)
	elif change > 0:
		label.text = "+" + str(change) + " " + names[stat]
	else:
		label.text = str(change) + " " + names[stat]

	# big changes are BIG
	if abs(change) >= 3:
		label.text += "!!!"
		label.add_theme_font_size_override("font_size", 44)
	else:
		label.add_theme_font_size_override("font_size", 26)

	# green when it goes up, red when it goes down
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

	# float up, fade out, then delete it
	var tween = create_tween()
	tween.set_parallel()
	tween.tween_property(label, "position:y", label.position.y - 40, 1.8)
	tween.tween_property(label, "modulate:a", 0.0, 1.0).set_delay(0.8)
	await tween.finished
	popups.erase(label)
	label.queue_free()
