extends CanvasLayer

@onready var text: RichTextLabel = $Text


func _on_area_2d_area_entered(area: Area2D) -> void:
	var number = area.name
	if "Black" in area.name:
		for i in range(5):
			number = number.replace(str(i), "")
			print(number)
	elif "Red" in area.name:
		for i in range(3):
			number = number.replace(str(i), "")
			print(number)
	
	else:
		number = str(0)
	text.text = number
