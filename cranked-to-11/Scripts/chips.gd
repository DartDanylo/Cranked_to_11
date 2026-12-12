extends Sprite2D

@export_category("Chips_fall")
@export var spin_speed := 12.0

var angle := 0.0
var can_rotate = true

@onready var chips_body: RigidBody2D = $".."

func _ready() -> void:
	frame = Global.chip_type

func _process(delta):
	if !can_rotate:
		return

	angle += spin_speed * delta
	material.set_shader_parameter("rotation_x", angle)


func _on_area_2d_body_shape_entered(body_rid: RID, body: Node2D, body_shape_index: int, local_shape_index: int) -> void:
	can_rotate = false

func _on_area_2d_area_shape_entered(area_rid: RID, area: Area2D, area_shape_index: int, local_shape_index: int) -> void:
	can_rotate = false
