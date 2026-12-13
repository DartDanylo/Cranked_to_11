extends RichTextLabel


func _ready() -> void:
	Global.stat_changed.connect(refresh)
	refresh()


func refresh(_stat_name: String = "", _value: int = 0) -> void:
	if Global.hour == 0:
		text = "12 AM"
	else:
		text = str(Global.hour) + " AM"
