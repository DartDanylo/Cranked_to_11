extends Area2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]

var leaving := false
var exit: Vector2

@onready var player = get_tree().get_first_node_in_group("Player")


func _ready() -> void:
	hide()


func arrive() -> void:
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
	if player.position.x > 215 and not leaving:
		return
	var target = exit if leaving else player.position
	position = position.move_toward(target, 35 * delta)
	if leaving and position == exit:
		hide()
	elif not leaving and position.distance_to(player.position) < 16:
		leaving = true
		_ask()


func _ask() -> void:
	if not Global.inventory.has_item(Global.WINE):
		await Dialogue.start(["oh you dont have any wine left. nvm"])
		return
	var answer = await Dialogue.ask("a stranger walks up and asks if they can have your wine", ["*give it*", "no"])
	match answer:
		0:
			Global.inventory.remove_item(Global.WINE)
			Global.update_stat("social", 2)
			await Dialogue.start(["mannn youre the goat"])
		1:
			Global.update_stat("social", -1)
			await Dialogue.start(["whatever meanie"])
