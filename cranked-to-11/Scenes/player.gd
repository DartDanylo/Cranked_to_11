extends CharacterBody2D

var interactive = false
const SPEED = 300.0
const JUMP_VELOCITY = -400.0

func _physics_process(delta: float) -> void:
	
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = direction * SPEED
	move_and_slide()
	interact()
	

func interact() -> void:
	if Input.is_action_just_pressed("interact") and interactive == true:
		print("dfdfe")




func _on_area_2d_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	interactive = true
	print(3)

func _on_area_2d_area_shape_exited(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
		interactive = false
