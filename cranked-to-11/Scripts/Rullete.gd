extends CanvasLayer

@onready var text: RichTextLabel = $Text


func _on_area_2d_area_entered(area: Area2D) -> void:
	var number = area.name
	text.text = String(area.name).trim_prefix("Red").trim_prefix("Black").trim_prefix("Green")
	
	
