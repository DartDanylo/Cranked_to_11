extends Area2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]

var wait := randf_range(20, 50)
var leaving := false
var exit: Vector2

@onready var player = get_tree().get_first_node_in_group("Player")


func _ready() -> void:
	hide()
	if Global.flags.get("old_friend"):
		queue_free()


func _process(delta: float) -> void:
	if Dialogue.visible:
		return
	wait -= delta
	if wait > 0 or player.position.x > 215:
		return
	if not visible:
		exit = ENTRANCES[0]
		for spot in ENTRANCES:
			if spot.distance_to(player.position) > exit.distance_to(player.position):
				exit = spot
		position = exit
		show()
	var target = exit if leaving else player.position
	position = position.move_toward(target, 40 * delta)
	if leaving and position == exit:
		queue_free()
	elif not leaving and position.distance_to(player.position) < 16:
		leaving = true
		_talk()


func _talk() -> void:
	Global.flags.old_friend = true
	Global.update_stat("battery", 1)
	await Dialogue.start(["an old friend spots you and comes over"])
	var answer = await Dialogue.ask("im paying today", ["wine please", "just some cash for the tables"])
	if answer == 0:
		Global.inventory.add_item(Global.WINE)
		await Dialogue.start(["they hand you a glass"])
	else:
		Global.update_stat("cash", 4)
		await Dialogue.start(["they slip you $4"])
