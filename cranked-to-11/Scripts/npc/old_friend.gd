extends Area2D

const SPOTS = [Vector2(-25, -30), Vector2(20, -60), Vector2(40, 20), Vector2(90, 40), Vector2(-105, 50), Vector2(-60, 90), Vector2(60, 100)]

var home: Vector2
var target: Vector2


func _ready() -> void:
	if Global.flags.get("old_friend"):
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
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
