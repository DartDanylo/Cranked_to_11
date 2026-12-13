extends CanvasLayer


func _process(_delta: float) -> void:
	Global.wobble(self, 2.0)
