extends Node2D

const SPOTS = [Vector2(-25, -30), Vector2(20, -60), Vector2(40, 20), Vector2(90, 40), Vector2(-105, 50), Vector2(-60, 90), Vector2(60, 100)]

@export var count := 5
@export var dancing := false
@export var lines: Array[String] = [
	"lets go gambling",
	"aw dang it",
	"who invited this guy",
	"ELEVEN",
	"whats the wifi password",
	"bro thinks hes him",
	"i lost my shoe",
	"one more shot",
	"is that the dice guy",
	"i love this song",
	"we ball",
	"my mom thinks im at church",
	"is it 6 am yet",
	"skill issue",
	"who took my wine",
]

var people := []
var targets := []


func _ready() -> void:
	for i in count:
		var person := Node2D.new()
		var sprite = preload("res://Scenes/person.tscn").instantiate()
		sprite.modulate = Color.from_hsv(randf(), 0.5, 1.0)
		person.add_child(sprite)
		var bubble := Label.new()
		bubble.position = Vector2(-120, -32)
		bubble.size = Vector2(240, 16)
		bubble.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bubble.add_theme_font_size_override("font_size", 12)
		bubble.add_theme_constant_override("outline_size", 4)
		bubble.add_theme_color_override("font_outline_color", Color.BLACK)
		person.add_child(bubble)
		person.position = _spot()
		add_child(person)
		people.append(person)
		targets.append(person.position)


func _spot() -> Vector2:
	if dancing:
		return Vector2(randf_range(-30, 30), randf_range(-25, 25))
	return SPOTS.pick_random() + Vector2(randf_range(-20, 20), randf_range(-20, 20))


func _process(delta: float) -> void:
	var time := Time.get_ticks_msec() * 0.001
	for i in people.size():
		var person = people[i]
		var bubble = person.get_child(1)
		if randf() < delta * 0.06:
			bubble.text = lines.pick_random()
		elif randf() < delta * 0.2:
			bubble.text = ""
		if dancing:
			person.get_child(0).position.y = -abs(sin(time * 6 + i)) * 3
		else:
			person.position = person.position.move_toward(targets[i], 20 * delta)
			if person.position == targets[i] and randf() < delta * 0.5:
				targets[i] = _spot()
