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
		_search()


func _search() -> void:
	if not Global.inventory.has_item(Global.POWDER):
		await Dialogue.start(["the cop pats you down and finds nothing"])
		return
	var answer = await Dialogue.ask("the cop stops in front of you", ["*flush it*", "*hide it*", "*act natural*"])
	match answer:
		0:
			while Global.inventory.remove_item(Global.POWDER):
				pass
			await Dialogue.start(["goodbye powder"])
		1: 
			if randf() < 0.6 - Global.drunkness() * 0.4:
				Global.update_stat("battery", 1)
				await Dialogue.start(["they walk right past you"])
			else:
				while Global.inventory.remove_item(Global.POWDER):
					pass
				Global.update_stat("cash", -Global.cash)
				Global.update_stat("social", -2)
				await Dialogue.start(["what do we got here...", "oh yeah were also taking money as a punishment"])
		2: 
			if randf() < 0.6 - Global.drunkness() * 0.4:
				Global.update_stat("social", 2)
				await Dialogue.start(["*you're acting REAL natural"])
			else:
				player.end_night("ARRESTED", ["they smelled your breath", "back of the police car"])
