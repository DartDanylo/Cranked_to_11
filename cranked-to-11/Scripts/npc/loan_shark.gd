extends Area2D

const DOOR = Vector2(224, 40)

var leaving := false

@onready var player = get_tree().get_first_node_in_group("Player")


func _ready() -> void:
	hide()


func arrive() -> void:
	position = DOOR
	leaving = false
	show()


func _process(delta: float) -> void:
	if Dialogue.visible or not visible:
		return
	var target = DOOR if leaving else player.position
	position = position.move_toward(target, 45 * delta)
	if leaving and position == DOOR:
		hide()
	elif not leaving and position.distance_to(player.position) < 16:
		leaving = true
		_collect()


func _collect() -> void:
	if Global.debt == 0:
		await Dialogue.start(["oh YoU aLreAdY PaiD. bYe"])
		return
	var options := ["i don't have it", "*run*"]
	if Global.cash >= Global.debt:
		options.push_front("*pay $%d*" % Global.debt)
	var answer = await Dialogue.pick("the dice guy walks up to you, he wants his $%d back" % Global.debt, options)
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
		_:
			Global.update_stat("cash", -Global.debt)
			Global.update_stat("debt", -Global.debt)
			await Dialogue.start(["*pleasure doing business*"])
