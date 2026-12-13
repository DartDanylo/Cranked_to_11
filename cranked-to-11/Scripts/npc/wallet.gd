extends Area2D


func _ready() -> void:
	if Global.flags.get("wallet"):
		queue_free()
	position.x = randi_range(-150,150)
	position.y = randi_range(-150,150)


func interact(_player) -> void:
	var answer = await Dialogue.ask("someone lost their wallet, theres an id inside", ["*keep the ID*", "*hand it to the bartender*", "*leave it*"])
	match answer:
		0:
			Global.inventory.add_item(Global.ID)
			await Dialogue.start(["recognizable picture..."])
		1:
			Global.update_stat("social", 2)
			Global.update_stat("cash", 2)
			await Dialogue.start(["aw man thats my friend, thanks"])
		2:
			return
	Global.flags.wallet = true
	hide()
	$CollisionShape2D.set_deferred("disabled", true)
