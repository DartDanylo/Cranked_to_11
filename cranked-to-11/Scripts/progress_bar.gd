extends VBoxContainer



@onready var bars = {
	"social": $SocialBar,
	"battery": $BatteryBar,
	"intoxication": $IntoxicationBar,
}


func _ready() -> void:
	Global.stat_changed.connect(update_bar)
	update_bar()


func get_stat(stat: String) -> int:
	if stat == "social":
		return Global.social
	elif stat == "battery":
		return Global.battery
	else:
		return Global.intoxication


func update_bar(_stat_name: String = "", _value: int = 0) -> void:
	for stat in bars:
		var bar = bars[stat]
		bar.value = get_stat(stat)
		bar.pivot_offset = Vector2(bar.size.x, bar.size.y / 2) # so it grows to the left
		if get_stat(stat) > Global.FULL:
			bar.scale = Vector2(1.25, 1.6)
			bar.modulate = Color(1.965, 0.0, 0.186, 1.0)
		else:
			bar.scale = Vector2.ONE
			bar.modulate = Color.WHITE


func _process(_delta: float) -> void:
	for stat in bars:
		if get_stat(stat) > Global.FULL:
			bars[stat].rotation = sin(Time.get_ticks_msec() * 0.03) * 0.05
		else:
			bars[stat].rotation = 0.0
