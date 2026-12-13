extends Area2D


const POWDER_PRICE := 5 


var finds := {
	Global.MUSHROOMS: ["there are oddly interesting mushrooms growing from the floor, we pick them obviously"],
	Global.ADRENALINE: ["you found some type of weird syringe", "wonder whats in there"],
	Global.ID: ["someones id is in the soap dispencer", "seems oddly familiar"],
}


var dares := [
	["lick the mirror", "social", -3],
	["scream some bulshit", "battery", -3],
	["drink whatever is in the sink", "intoxication", 2],
	["meow for him", "battery", -2],
]

@onready var sign_label: Label = $Label


func _process(_delta: float) -> void:
	if Global.hiding:
		sign_label.text = "recharging...\npress E"
	else:
		sign_label.text = "WC"


func interact(_player) -> void:
	var options := ["*knock on the last stall*", "*stare into the mirror*", "leave"]
	if not Global.flags.get("searched"):
		options.insert(1, "*search the bathroom*")
	var answer = await Dialogue.pick("completely ordinary bathroom...", options)
	match answer:
		"*knock on the last stall*":
			await _dealer()
		"*search the bathroom*":
			await _search()
		"*stare into the mirror*":
			if not Global.flags.get("mirror"):
				Global.flags.mirror = true
				Global.update_stat("battery", 1)
			var lines := ["you stare at yourself in the mirror", "someone bangs on the stall door", "you read the graffiti on the wall"]
			await Dialogue.start([lines.pick_random()])


func _dealer() -> void:
	var price = POWDER_PRICE
	for i in Global.flags.get("powder_bought", 0):
		price = price * 2
	var options = ["*buy powder - $" + str(price) + "*", "*back away slowly*"]
	if not Global.flags.get("dare"):
		options.insert(1, "*do his dare for a free bag*")
	var answer = await Dialogue.pick("what do you want", options)
	if answer == options[0]:
		if Global.buy(Global.POWDER, price):
			Global.flags.powder_bought = Global.flags.get("powder_bought", 0) + 1
			await Dialogue.start(["a bag slides under the door", "try it, ik youll need some more"])
		else:
			await Dialogue.start(["dont even comeback here you brokie"])
	elif answer == "*do his dare for a free bag*":
		Global.flags.dare = true
		var dare = dares.pick_random()
		await Dialogue.start(["ok. " + dare[0] + "'"])
		Global.update_stat(dare[1], dare[2])
		Global.inventory.add_item(Global.POWDER)
		await Dialogue.start(["you do it. a bag slides under the door"])


func _search() -> void:
	if randf() < 0.5:
		await Dialogue.start(["nothing just a really weird smell"])
		return
	var item = _not_found_yet().pick_random()
	Global.flags.searched = true
	Global.flags["found " + item.name] = true
	Global.inventory.add_item(item)
	await Dialogue.start(finds[item])


func _not_found_yet() -> Array:
	var result = []
	for item in finds:
		if not Global.flags.has("found " + item.name):
			result.append(item)
	return result
