extends Node


const MIN_DELAY := 15.0
const MAX_DELAY := 30.0

@export var player: CharacterBody2D

var _timer := Timer.new()

@onready var dance_floor = $"../Dance_zone"
@onready var cop = $"../Cop"
@onready var loan_shark_guy = $"../LoanShark"
@onready var stranger = $"../Stranger"
@onready var moth = $"../Moth"
@onready var other_you = $"../OtherYou"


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
		"you cant get friends irl, so why dont we reedeem ourselves in a videogame",
		"use various ways and climb to the top of the social hierarchy",
		"WASD or arrows to move, e to interact, tab for inventory",
		"go to the toilet and be a social outcast to regain social battery",
		"endings found: %d/%d" % [Global.endings_found.size(), Global.ENDINGS.size()],
	])


func _next_delay() -> float:
	return randf_range(MIN_DELAY, MAX_DELAY)



func _events() -> Array:
	var has_wine: bool = Global.inventory.has_item(Global.WINE)
	var has_powder: bool = Global.inventory.has_item(Global.POWDER)
	var at_bar := false
	for zone in player.zones:
		if zone.name == "Bar_zone":
			at_bar = true
	return [
		{"run": spilled_drink, "when": at_bar or Global.dancing},
		{"run": your_song, "when": Global.dancing},
		{"run": stranger_wants_wine, "when": has_wine and not stranger.visible},
		{"run": loan_shark, "when": Global.debt > 0 and not loan_shark_guy.visible},
		{"run": cops, "when": has_powder and not cop.visible},
		{"run": too_drunk, "when": Global.intoxication >= 7},
		# hallucinations
		{"run": talking_wall, "when": Global.is_high()},
		{"run": send_moth, "when": Global.is_high() and not moth.visible},
		{"run": send_other_you, "when": Global.is_high() and not other_you.visible},
		{"run": last_call, "when": Global.hour >= Global.DAWN - 1 and not Global.flags.get("last_call")},
	]


func _on_timer_timeout() -> void:
	if Dialogue.visible or player.ended or player.inv_open or dance_floor.busy:
		_timer.start(3.0)
		return
	_timer.start(_next_delay())
	var possible = []
	for event in _events():
		if event.when:
			possible.append(event)
	if possible.is_empty():
		return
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
			var hits = await dance_floor.dance(8, 0.6)
			if hits >= 6:
				Global.update_stat("social", 2)
				await Dialogue.start(["%d/8 - *you lowk bust out the nicest moves*" % hits])
			else:
				Global.update_stat("social", -1)
				await Dialogue.start(["%d/8 - *you fall in front of everybody*" % hits])
		1:
			await Dialogue.start(["*you watch everyone else have fun*"])


func stranger_wants_wine() -> void:
	stranger.arrive()


func loan_shark() -> void:
	loan_shark_guy.arrive()


func cops() -> void:
	await Dialogue.start(["police walk in and start checking people"])
	cop.arrive()


func too_drunk() -> void:
	Global.update_stat("battery", -1)
	await Dialogue.start(["the room starts spinning", "you have to hold onto something"])


func last_call() -> void:
	Global.flags.last_call = true
	await Dialogue.start(["last call people", "the night is almost over"])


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


func send_moth() -> void:
	moth.arrive(giant_moth)


func send_other_you() -> void:
	other_you.arrive(another_you)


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
