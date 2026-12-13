extends Area2D


func interact(_player) -> void:
	if Global.intoxication >= 8:
		await Dialogue.start(["god man you're wasted"])
		return
	if Global.cash == 0:
		await Dialogue.start(["were spinning our soul now?"])
		return

	var options := ["*play*"]
	if Global.is_high() and not Global.flags.get("all_on_green"):
		options.append("*bet EVERYTHING on green* !!!")
	elif Global.social >= 6:
		options.append("gimme a trick")
	elif Global.intoxication >= 5:
		options.append("*try to spin the wheel yourself*")
	options.append("not now")

	var answer = await Dialogue.pick("everybody place your bets...", options)
	match answer:
		"*play*":
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")
		"*bet EVERYTHING on green* !!!":
			
			Global.flags.all_on_green = true
			if randf() < 0.25:
				Global.update_stat("cash", Global.cash * 10)
				Global.crank("social", 4)
				await Dialogue.start(["GREEN.", "HOLYSHIT MANE"])
			else:
				Global.update_stat("cash", -Global.cash)
				Global.update_stat("social", 2)
				await Dialogue.start(["well better luck next time", "*somehow everyone loves you for it"])
		"gimme a trick":
			await Dialogue.start(["green is about 23x"])
		"*try to spin the wheel yourself*":
			Global.update_stat("social", -1)
			await Dialogue.start(["put your paws away, you insignificant creature"])
