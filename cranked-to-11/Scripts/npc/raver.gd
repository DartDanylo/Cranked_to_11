extends Area2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]
const SPOTS = [Vector2(-25, -30), Vector2(20, -60), Vector2(40, 20), Vector2(90, 40), Vector2(-105, 50), Vector2(-60, 90), Vector2(60, 100)]

var wait := randf_range(10, 40)
var stay := 40.0
var target: Vector2
var exit: Vector2


func _ready() -> void:
	hide()
	monitorable = false
	if Global.flags.get("raver"):
		queue_free()


func _process(delta: float) -> void:
	if Dialogue.visible:
		return
	wait -= delta
	if wait > 0:
		return
	if not visible:
		var player = get_tree().get_first_node_in_group("Player")
		exit = ENTRANCES[0]
		for spot in ENTRANCES:
			if spot.distance_to(player.position) > exit.distance_to(player.position):
				exit = spot
		position = exit
		target = SPOTS.pick_random()
		show()
		set_deferred("monitorable", true)
	stay -= delta
	if stay <= 0:
		target = exit
		if position == exit:
			queue_free()
	elif position == target and randf() < delta * 0.3:
		target = SPOTS.pick_random()
	position = position.move_toward(target, 30 * delta)


func interact(player) -> void:
	Global.flags.raver = true
	stay = 0.0
	var answer = await Dialogue.ask("a weird guy offers you a pill", ["*swallow it*", "*pocket it*", "no thanks"])
	match answer:
		0:
			player._on_item_consumed(Global.PILL)
			await Dialogue.start(["the walls start breathing"])
		1:
			Global.inventory.add_item(Global.PILL)
			await Dialogue.start(["they wink and disappear into the crowd"])
		2:
			Global.update_stat("social", -1)
			await Dialogue.start(["they look at you like you're a cop"])
