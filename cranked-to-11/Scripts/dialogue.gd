extends CanvasLayer


signal finished
signal choice_made(index)


@onready var label: Label = $Panel/Label
@onready var choices: VBoxContainer = $Choices


var lines = []
var is_open = false


func _ready() -> void:
	hide()


func _process(_delta: float) -> void:
	Global.wobble(self, 4.0) # wasted: the dialogue box slides off the screen


# Shows lines one by one. "await Dialogue.start([...])" waits until they're all read.
func start(new_lines: Array) -> void:
	lines = new_lines.duplicate()
	is_open = true
	show()
	next_line()
	if is_open:
		await finished


func next_line() -> void:
	if lines.is_empty():
		is_open = false
		hide()
		finished.emit()
	else:
		label.text = Global.weird_text(lines.pop_front()) # tripping: words go weird



func ask(question: String, options: Array) -> int:
	if options.size() > 4:
		push_warning("more than 4 options won't fit nicely: %s" % question)
	label.text = Global.weird_text(question)
	show()
	for i in options.size():
		var button = Button.new()
		button.text = options[i] # options stay readable, even when tripping
		button.pressed.connect(_on_choice_pressed.bind(i))
		choices.add_child(button)
		if i == 0:
			button.grab_focus()
	return await choice_made


#
func pick(question: String, options: Array) -> String:
	return options[await ask(question, options)]


func _on_choice_pressed(i: int) -> void:
	for button in choices.get_children():
		button.queue_free()
	hide()
	choice_made.emit(i)


func _input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		next_line()
