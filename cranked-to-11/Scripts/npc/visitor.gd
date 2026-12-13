extends Node2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]

var on_reach: Callable
var leaving := false
var exit: Vector2

@onready var player = get_tree().get_first_node_in_group("Player")


func _ready() -> void:
	hide()


func arrive(reach: Callable) -> void:
	on_reach = reach
	exit = ENTRANCES[0]
	for spot in ENTRANCES:
		if spot.distance_to(player.position) > exit.distance_to(player.position):
			exit = spot
	position = exit
	leaving = false
	show()


func _process(delta: float) -> void:
	if Dialogue.visible or not visible:
		return
	var target = exit if leaving else player.position
	position = position.move_toward(target, 40 * delta)
	if leaving and position == exit:
		hide()
	elif not leaving and position.distance_to(player.position) < 16:
		leaving = true
		on_reach.call()
