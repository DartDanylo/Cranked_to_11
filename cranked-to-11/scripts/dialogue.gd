extends CanvasLayer


signal finished
signal choice_made(index)


@onready var label: Label = $Panel/Label
@onready var choices: VBoxContainer = $Choices


var lines = []
var is_open = false


func _ready() -> void:
	hide()


func start(new_lines: Array) -> void:
	lines = new_lines
	is_open = true
	show()
	next_line()


func next_line() -> void:
	if lines.is_empty():
		is_open = false
		hide()
		finished.emit()
	else:
		label.text = lines.pop_front()


func ask(question: String, options: Array) -> void:
	label.text = question
	show()
	for i in options.size():
		var button = Button.new()
		button.text = options[i]
		button.pressed.connect(_on_choice_pressed.bind(i))
		choices.add_child(button)
	choices.get_child(0).grab_focus()


func _on_choice_pressed(i: int) -> void:
	for button in choices.get_children():
		button.queue_free()
	hide()
	choice_made.emit(i)


func _input(event: InputEvent) -> void:
	if is_open and event.is_action_pressed("ui_accept"):
		get_viewport().set_input_as_handled()
		next_line()
