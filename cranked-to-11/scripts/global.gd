extends Node
signal stat_changed(stat_name: String, value: float)
@export var social: int = 2
@export var battery: int = 10
@export var intoxication: int = 0
@export var cash: int = 3

func update_stat(stat: String, amount: int):
	if stat == "social":
		social = clamp(social + amount, 0, 10)
		stat_changed.emit("social", social)
	elif stat == "battery":
		battery = clamp(battery + amount, 0, 10)
		stat_changed.emit("battery", battery)
	elif stat == "intoxication":
		intoxication = clamp(intoxication + amount, 0, 10)
		stat_changed.emit("intoxication", intoxication)
	elif stat == "cash":
		cash+=amount
		stat_changed.emit("cash", amount)





# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
