extends Area2D

# The dance floor. Stand here to dance: every tick you get social but lose a lot of social battery.
# The drunker you are, the more likely you fall over (numbers are in Global._process).
# The opposite of the bathroom.

@onready var sign_label: Label = $Label


func _process(_delta: float) -> void:
	if Global.dancing:
		sign_label.text = "DANCE FLOOR\n*dancing*"
	else:
		sign_label.text = "DANCE FLOOR"


func interact(_player) -> void:
	var options = ["*just dance*", "leave"]
	if Global.social >= 8 and not Global.flags.get("dance_off"):
		options.insert(1, "*start a dance-off* !!!")
	var answer = await Dialogue.pick("djs  lowkey playing heat", options)
	if answer == "*just dance*":
		var lines = [
			"you dance like nobody's watching everyone is watching",
			"you try a move you saw on tiktok",
			"someone starts copying your moves",
		]
		await Dialogue.start([lines.pick_random()])
	elif answer == "*start a dance-off* !!!":
		Global.flags.dance_off = true
		if randf() < 0.5 - Global.drunkness() * 0.3: # harder when you're drunk
			Global.crank("social", 4)
			Global.update_stat("battery", -2)
			await Dialogue.start(["you win the dance off", "congrats man"])
		else:
			Global.update_stat("social", -2)
			await Dialogue.start(["you slip mid-spin and take out a table"])
