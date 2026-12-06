extends ProgressBar

@onready var p3: ProgressBar = $"../ProgressBar3"
@onready var p2: ProgressBar = $"../ProgressBar2"
@onready var p1: ProgressBar = $"../ProgressBar"
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	p3.value = Global.social
	p2.value = Global.intoxication
	p1.value = Global.battery
