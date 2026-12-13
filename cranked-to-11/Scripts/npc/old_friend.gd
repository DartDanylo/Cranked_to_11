extends Area2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]

var player
var wait := randf_range(20, 50)
var leaving := false
var exit: Vector2


func _ready() -> void:
	if Global.flags.get("old_friend"):
		queue_free()
		return
	player = get_tree().get_first_node_in_group("Player")
	hide()


func _process(delta: float) -> void:
	if Dialogue.visible:
		return
	if wait > 0:
		wait -= delta
		return
	if not visible:
		if player.position.x > 215:
			return
		exit = ENTRANCES[0]
		for spot in ENTRANCES:
			if spot.distance_to(player.position) > exit.distance_to(player.position):
				exit = spot
		position = exit
		show()
	if leaving:
		position = position.move_toward(exit, 40 * delta)
		if position == exit:
			queue_free()
		return
	position = position.move_toward(player.position, 40 * delta)
	if position.distance_to(player.position) < 16:
		leaving = true
		interact(player)


func interact(_player) -> void:
	Global.flags.old_friend = true
	Global.update_stat("battery", 1)
	await Dialogue.start(["an old friend spots you and comes over"])
	var answer = await Dialogue.ask("im paying today", ["wine please", "just some cash for the tables"])
	match answer:
		0:
			Global.inventory.add_item(Global.WINE)
			await Dialogue.start(["they hand you a glass"])
		1:
			Global.update_stat("cash", 4)
			await Dialogue.start(["they slip you $4"])
