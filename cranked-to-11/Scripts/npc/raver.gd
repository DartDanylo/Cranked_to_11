extends Area2D

const ENTRANCES = [Vector2(-140, -85), Vector2(-140, 120), Vector2(130, 120), Vector2(130, -35)]
const SPOTS = [Vector2(-25, -30), Vector2(20, -60), Vector2(40, 20), Vector2(90, 40), Vector2(-105, 50), Vector2(-60, 90), Vector2(60, 100)]

var player
var wait := randf_range(10, 40)
var stay := 0.0
var home: Vector2
var target: Vector2
var exit: Vector2


func _ready() -> void:
	if Global.flags.get("raver"):
		queue_free()
		return
	player = get_tree().get_first_node_in_group("Player")
	hide()
	$CollisionShape2D.set_deferred("disabled", true)


func _process(delta: float) -> void:
	if Dialogue.visible:
		return
	if wait > 0:
		wait -= delta
		if wait <= 0:
			home = SPOTS.pick_random()
			target = home
			exit = ENTRANCES[0]
			for spot in ENTRANCES:
				if spot.distance_to(player.position) > exit.distance_to(player.position):
					exit = spot
			position = exit
			stay = 30.0
			show()
			$CollisionShape2D.set_deferred("disabled", false)
		return
	stay -= delta
	if stay <= 0:
		target = exit
	position = position.move_toward(target, 30 * delta)
	if stay <= 0 and position == exit:
		if Global.flags.get("raver"):
			queue_free()
		hide()
		$CollisionShape2D.set_deferred("disabled", true)
		wait = randf_range(20, 40)
	elif stay > 0 and position == target and randf() < delta:
		target = home + Vector2(randf_range(-40, 40), randf_range(-30, 30))


func interact(player) -> void:
	Global.flags.raver = true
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
	stay = 0.0
