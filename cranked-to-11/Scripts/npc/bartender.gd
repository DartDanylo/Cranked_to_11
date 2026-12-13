extends Area2D


func interact(_player) -> void:
	if Global.hour >= 1 and not Global.flags.get("free_shots"):
		await _free_shots()
		return
	await Dialogue.start([_greeting()])
	if not Global.flags.get("showed_id"):
		if not await _id_check():
			return
	await _shop()



func _greeting() -> String:
	if Global.flags.get("insulted_bartender"):
		return "oh. you again"
	if Global.intoxication >= 7:
		return "careful dont fall over mate"
	if Global.is_high():
		return "umm, having fun i see..."
	if Global.debt > 0:
		return "just so you know dice guy hits hard"
	if Global.cash == 0:
		return "i see the casinos working well"
	if Global.hour >= Global.DAWN - 1:
		return "were closing soon..."
	if Global.flags.get("showed_id"):
		return "i hope this is a real id"
	return "ughh how can i help you"


func _id_check() -> bool:
	var options = ["do i look that young?", "oops, i forgot it home", "fuck off"]
	if Global.inventory.has_item(Global.ID):
		options[1] = "*show id*"
	if Global.intoxication >= 5:
		options.append("*try to climb over the bar*")
	elif Global.social >= 8:
		options.append("*charm your way in*")
	var answer = await Dialogue.pick("if you want a drink i'll need to see some ID", options)
	match answer:
		"do i look that young?":
			Global.update_stat("social", -1)
			await Dialogue.start(["yes"])
		"oops, i forgot it home":
			Global.update_stat("battery", -1)
			await Dialogue.start(["well go and get it fuckwit", "hint that the dice guy sells IDs"])
		"fuck off":
			Global.flags.insulted_bartender = true
			Global.update_stat("social", -1)
			await Dialogue.start(["likewise"])
		"*try to climb over the bar*":
			Global.update_stat("social", -1)
			Global.update_stat("battery", -1)
			await Dialogue.start(["*you fell off the bar*", "oh wow"])
		"*charm your way in*":
			Global.flags.showed_id = true
			await Dialogue.start(["oh you know what? sure, you're pretty cool"])
			return true
		"*show id*":
			Global.flags.showed_id = true
			await Dialogue.start(["oh well, alright"])
			return true
	return false


func _shop() -> void:
	var options := ["*buy wine - $4*", "on the tab pretty please?"]
	# one extra option, depending on the situation
	if Global.intoxication >= 5 and not Global.flags.get("speech"):
		options.append("*jump on the bar and give a speech* !!!")
	elif Global.intoxication >= 6:
		options.append("*order something that doesn't exist*")
	elif Global.hour >= 3 and not Global.flags.get("asked_night"):
		options.append("how's the night?")
	options.append("leave")

	var answer = await Dialogue.pick("what do you need?", options)
	match answer:
		"*buy wine - $4*":
			if Global.buy(Global.WINE, 4):
				await Dialogue.start(["wow a paying customer", "don't go to sleep on our floor"])
			else:
				await Dialogue.start(["go gamble or something"])
		"on the tab pretty please?":
			if Global.flags.get("tab"):
				await Dialogue.start(["you already have a tab. pay it. (you can't)"])
			elif Global.social < 7:
				Global.update_stat("social", -2)
				await Dialogue.start(["real funny bum"])
			else:
				Global.flags.tab = true
				Global.inventory.add_item(Global.WINE)
				await Dialogue.start(["you know what? whatever"])
		"*jump on the bar and give a speech* !!!":
			Global.flags.speech = true
			if randf() < 0.7:
				Global.crank("social", 4)
				Global.update_stat("battery", -2)
				await Dialogue.start(["you give the speech of your life", "everybodys hyped up, the bartender is furious"])
			else:
				Global.update_stat("social", -2)
				await Dialogue.start(["ummm...uhh....","you forget every word silence. someone coughs"])
		"*order something that doesn't exist*":
			Global.update_stat("social", -1)
			await Dialogue.start(["give me a pina on the beach", "huh..."])
		"how's the night?":
			Global.flags.asked_night = true
			Global.update_stat("social", 1)
			await Dialogue.start(["surprised anybody asked", "pretty awful"])
		"leave":
			await Dialogue.start(["bye"])


func _free_shots() -> void:
	Global.flags.free_shots = true
	var answer = await Dialogue.ask("*FREE SHOTS EVERYBODY*", ["*take one*", "*take two*", "*pass*"])
	match answer:
		0:
			Global.update_stat("intoxication", 1)
			Global.update_stat("battery", 1)
			Global.start_high(Global.SHOT)
			await Dialogue.start(["nice one"])
		1:
			Global.update_stat("intoxication", 2)
			Global.update_stat("battery", 2)
			Global.update_stat("social", 1)
			Global.start_high(Global.SHOT)
			await Dialogue.start(["YEAHHHHH"])
		2:
			await Dialogue.start(["*borinnggg*"])
