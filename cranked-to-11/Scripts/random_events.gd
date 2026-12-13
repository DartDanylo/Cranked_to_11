extends Node


const MIN_DELAY := 15.0
const MAX_DELAY := 30.0

@export var player: CharacterBody2D

var _timer := Timer.new()


func _ready() -> void:
	_timer.one_shot = true
	_timer.timeout.connect(_on_timer_timeout)
	add_child(_timer)
	_timer.start(_next_delay())
	if not Global.flags.get("intro"):
		Global.flags.intro = true
		_intro.call_deferred()


func _intro() -> void:
	await Dialogue.start([
		"You got invited to ts party",
		"Do something untill 6 am",
		"endings found: %d/%d" % [Global.endings_found.size(), Global.ENDINGS.size()],
	])


func _next_delay() -> float:
	return randf_range(MIN_DELAY, MAX_DELAY)



func _events() -> Array:
	var has_wine: bool = Global.inventory.has_item(Global.WINE)
	var has_powder: bool = Global.inventory.has_item(Global.POWDER)
	return [
		{"run": spilled_drink, "when": true},
		{"run": your_song, "when": true},
		{"run": free_shots, "when": Global.hour >= 1},
		{"run": stranger_wants_wine, "when": has_wine},
		{"run": loan_shark, "when": Global.debt > 0},
		{"run": cops, "when": has_powder},
		{"run": old_friend, "when": Global.social >= 7},
		{"run": too_drunk, "when": Global.intoxication >= 7},
		{"run": raver_pill, "when": Global.hour >= 1 and not Global.flags.get("raver")},
		{"run": lost_wallet, "when": not Global.inventory.has_item(Global.ID) and not Global.flags.get("wallet")},
		# hallucinations
		{"run": talking_wall, "when": Global.is_high()},
		{"run": giant_moth, "when": Global.is_high()},
		{"run": another_you, "when": Global.is_high()},
		{"run": last_call, "when": Global.hour >= Global.DAWN - 1 and not Global.flags.get("last_call")},
	]


func _on_timer_timeout() -> void:
	if Dialogue.visible or player.ended or player.inv_open:
		_timer.start(3.0)
		return
	_timer.start(_next_delay())
	var possible = []
	for event in _events():
		if event.when:
			possible.append(event)
	possible.pick_random().run.call()




func spilled_drink() -> void:
	await Dialogue.start(["someone bumps into you and spills their drink all over you"])
	var answer = await Dialogue.ask("they just stand there looking at you", ["laugh it off", "*shove them*", "*say nothing*"])
	match answer:
		0:
			Global.update_stat("social", 1)
			await Dialogue.start(["hahhahaaha"])
		1:
			Global.update_stat("social", -2)
			Global.update_stat("battery", -1)
			await Dialogue.start(["everyone around stares at you", "..." , "..."])
		2:
			Global.update_stat("social", -1)
			await Dialogue.start(["i see..."])


func your_song() -> void:
	var answer = await Dialogue.ask("djs playing some heat", ["*dance*", "be a boring bum*"])
	match answer:
		0:
			Global.update_stat("battery", -1)
			if randf() < Global.drunkness():
				Global.update_stat("social", -1)
				await Dialogue.start(["*you fall in front of everybody*"])
			else:
				Global.update_stat("social", 2)
				await Dialogue.start(["*you lowk bust out the nicest moves*"])
		1:
			await Dialogue.start(["*you watch everyone else have fun*"])


func free_shots() -> void:
	var answer = await Dialogue.ask("*FREE SHOTS EVERYBODY*", ["*take one*", "*take two*", "*pass*"])
	match answer:
		0:
			Global.update_stat("intoxication", 1)
			Global.update_stat("battery", 1)
			Global.start_high(Global.SHOT) # shots hit like a mini high
			await Dialogue.start(["nice one"])
		1:
			Global.update_stat("intoxication", 2)
			Global.update_stat("battery", 2)
			Global.update_stat("social", 1)
			Global.start_high(Global.SHOT)
			await Dialogue.start(["YEAHHHHH"])
		2:
			await Dialogue.start(["*borinnggg*"])


func stranger_wants_wine() -> void:
	var answer = await Dialogue.ask("a stranger asks if they can have your wine", ["*give it*", "no"])
	match answer:
		0:
			Global.inventory.remove_item(Global.WINE)
			Global.update_stat("social", 2)
			await Dialogue.start(["mannn youre the goat"])
		1:
			Global.update_stat("social", -1)
			await Dialogue.start(["whatever meanie"])


func loan_shark() -> void:
	var options := ["i don't have it", "*run*"]
	if Global.cash >= Global.debt:
		options.push_front("*pay $%d*" % Global.debt)
	var answer = await Dialogue.pick("the dice guy finds you, he wants his $%d back" % Global.debt, options)
	match answer:
		"i don't have it":
			Global.update_stat("battery", -2)
			await Dialogue.start(["youre gonna remember this"])
		"*run*":
			if randf() < 0.5:
				Global.update_stat("battery", -1)
				await Dialogue.start(["*you get away*"])
			else:
				player.end_night("THE DICE GUY'S INTERN", ["yOu'Re TOo sLoW", "now you're his work slave. forever"])
		_: # paid
			Global.update_stat("cash", -Global.debt)
			Global.update_stat("debt", -Global.debt)
			await Dialogue.start(["*pleasure doing business*"])


func cops() -> void:
	await Dialogue.start(["police walk in and start checking people"])
	var answer = await Dialogue.ask("they're getting closer", ["*flush it*", "*hide it*", "*act natural*"])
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




func old_friend() -> void:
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


func too_drunk() -> void:
	Global.update_stat("battery", -1)
	await Dialogue.start(["the room starts spinning", "you have to hold onto something"])


func last_call() -> void:
	Global.flags.last_call = true
	await Dialogue.start(["last call people", "the night is almost over"])


func raver_pill() -> void:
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


func lost_wallet() -> void:
	Global.flags.wallet = true
	await Dialogue.start(["you found a wallet on the floor,  theres an id inside"])
	var answer = await Dialogue.ask("what do you do with it?", ["*keep the ID*", "*hand it to the bartender*", "*leave it*"])
	match answer:
		0:
			Global.inventory.add_item(Global.ID)
			await Dialogue.start(["recognizable picture..."])
		1:
			Global.update_stat("social", 2)
			Global.update_stat("cash", 2)
			await Dialogue.start(["aw man thats my friend, thanks"])
		2:
			pass


func talking_wall() -> void:
	var answer = await Dialogue.ask("the wall asks how you're doing it seems to really care", ["*tell it everything*", "*ignore the wall*", "*kiss the wall*"])
	match answer:
		0:
			Global.update_stat("battery", 3)
			Global.update_stat("social", -1)
			await Dialogue.start(["you feel amazing. people saw you crying at a wall"])
		1:
			await Dialogue.start(["the wall is not satisified, it is hurt"])
		2:
			Global.update_stat("social", 2)
			await Dialogue.start(["people luv this"])


func giant_moth() -> void:
	var answer = await Dialogue.ask("a moth the size of a car offers you a job", ["*accept*", "*negotiate*", "*run*"])
	match answer:
		0:
			player.end_night("MOTH MANAGEMENT", ["you obvsiouly accept", " you are now in moth middle management"])
		1:
			if randf() < 0.5:
				Global.update_stat("cash", 11)
				await Dialogue.start(["the moth respects you. $11"])
			else:
				Global.update_stat("battery", -2)
				await Dialogue.start(["the moth eats your shirt"])
		2:
			Global.update_stat("battery", -1)
			await Dialogue.start(["you run straight into a pillar"])


func another_you() -> void:
	var answer = await Dialogue.ask("you bump into yourself", ["*high five*", "*fight*", "*swap places*"])
	match answer:
		0:
			Global.update_stat("social", 1)
			Global.update_stat("battery", 1)
			await Dialogue.start(["best high five of your life"])
		1:
			Global.update_stat("social", -2)
			await Dialogue.start(["you are losing a fight against yourself"])
		2:
			player.end_night("THE OTHER YOU", ["you swap places", "the other you has a great night. you live in the mirror now"])
