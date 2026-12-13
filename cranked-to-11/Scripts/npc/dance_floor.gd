extends Area2D

const MOVES = {"move_left": "LEFT", "move_right": "RIGHT", "move_forward": "UP", "move_down": "DOWN"}

@onready var sign_label: Label = $Label
@onready var move_label: Label = $Moves/Label

var busy := false
var wanted := ""
var hits := 0


func _ready() -> void:
	$Music.play(Global.music_time)


func _exit_tree() -> void:
	Global.music_time = $Music.get_playback_position()


func _process(_delta: float) -> void:
	sign_label.text = "DANCE FLOOR\n*dancing*" if Global.dancing else "DANCE FLOOR"


func interact(_player) -> void:
	if busy:
		return
	var options = ["*just dance*", "leave"]
	if Global.social >= 8 and not Global.flags.get("dance_off"):
		options.insert(1, "*start a dance-off* !!!")
	var answer = await Dialogue.pick("djs  lowkey playing heat", options)
	if answer == "*just dance*":
		var hits = await dance(8, 0.8)
		if hits >= 7:
			Global.update_stat("social", 1)
			await Dialogue.start(["%d/8 - someone starts copying your moves" % hits])
		elif hits <= 3:
			Global.update_stat("social", -1)
			await Dialogue.start(["%d/8 - you dance like nobody's watching. everyone is watching" % hits])
		else:
			await Dialogue.start(["%d/8 - you try a move you saw on tiktok" % hits])
	elif answer == "*start a dance-off* !!!":
		Global.flags.dance_off = true
		var hits = await dance(10, 0.7)
		if hits >= 9:
			Global.crank("social", 4)
			Global.update_stat("battery", -2)
			await Dialogue.start(["%d/10 - you win the dance off" % hits, "congrats man"])
		else:
			Global.update_stat("social", -2)
			await Dialogue.start(["%d/10 - you slip mid-spin and take out a table" % hits])


func dance(moves: int, time: float) -> int:
	
	busy = true
	hits = 0
	var player = get_tree().get_first_node_in_group("Player")
	var anim_player = player.get_node("Sprite2D/Player_anim")
	anim_player.play("Walk_Back")
	
	player.set_physics_process(false)
	$Moves.show()
	for i in moves:
		wanted = MOVES.keys().pick_random()
		move_label.text = MOVES[wanted]
		move_label.modulate = Color.WHITE
		await get_tree().create_timer(time * (1.0 - Global.drunkness() * 0.4)).timeout
	wanted = ""
	$Moves.hide()
	player.set_physics_process(true)
	busy = false
	return hits


func _input(event: InputEvent) -> void:
	for action in MOVES:
		if wanted != "" and event.is_action_pressed(action):
			if action == wanted:
				hits += 1
			move_label.modulate = Color.GREEN if action == wanted else Color.RED
			wanted = ""
