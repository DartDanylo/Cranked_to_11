extends RichTextLabel


func _ready() -> void:
	Global.stat_changed.connect(_refresh)
	_refresh()


func _refresh(_stat_name: String = "", _value: int = 0) -> void:
	text = "Cash: $%d" % Global.cash
