extends Area2D

const SPOTS = [Vector2(-25, -30), Vector2(20, -60), Vector2(40, 20), Vector2(90, 40), Vector2(-105, 50), Vector2(-60, 90), Vector2(60, 100)]

var home: Vector2
var target: Vector2


func _ready() -> void:
	if Global.flags.get("raver"):
		queue_free()
	position = SPOTS.pick_random()
	home = position
	target = position


func _process(delta: float) -> void:
	if Dialogue.visible:
		return
	position = position.move_toward(target, 20 * delta)
	if position == target and randf() < delta:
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
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
