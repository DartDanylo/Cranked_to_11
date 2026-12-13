extends Area2D


func _ready() -> void:
	if Global.flags.get("raver"):
		queue_free()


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
