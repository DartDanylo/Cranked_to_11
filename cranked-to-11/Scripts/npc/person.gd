extends Sprite2D

var last: Vector2

@onready var anim: AnimationPlayer = $Player_anim


func _ready() -> void:
	last = global_position


func _process(_delta: float) -> void:
	var move := global_position - last
	last = global_position
	if move.length() < 0.01:
		anim.play("Idle_front")
	elif abs(move.x) > abs(move.y):
		anim.play("Walk_Side")
		flip_h = move.x < 0
	elif move.y > 0:
		anim.play("Walk_Front")
	else:
		anim.play("Walk_Back")
