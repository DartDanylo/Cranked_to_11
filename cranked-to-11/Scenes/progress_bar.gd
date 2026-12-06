extends VBoxContainer

@onready var intoxication_bar: ProgressBar = $IntoxicationBar
@onready var battery_bar: ProgressBar = $BatteryBar
@onready var social_bar: ProgressBar = $SocialBar
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.stat_changed.connect(update_bar)


# Called every frame. 'delta' is the elapsed time since the previous frame.
func update_bar(_stat_name: String= "", _value: float = 0.0) -> void:
	social_bar.value = Global.social
	intoxication_bar.value = Global.intoxication
	battery_bar.value = Global.battery
