extends Node2D

var closed = true

@onready var anim: AnimationPlayer = $Sprite2D/AnimationPlayer

func _on_player_finder_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		if closed:
			anim.play("open")
			closed = false



func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	if anim_name == "open":
		anim.play("close")
		closed = true
