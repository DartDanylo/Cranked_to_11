extends CharacterBody2D

const SPEED = 150.0

@export var inventory: PackedScene
@export var audio: AudioStreamPlayer

var dir : Vector2 = Vector2.ZERO
var inv: Control
var inv_open := false

@export var debug_item: ItemData


var zones: Array[Area2D] = []

@onready var sprite: Sprite2D = $Sprite2D
@onready var anim: AnimationPlayer = $Sprite2D/Player_anim


func _ready() -> void:
	if Global.player_position != null:
		position = Global.player_position
		$Camera2D.reset_smoothing()
	inv = inventory.instantiate()
	inv.hide()
	var layer = CanvasLayer.new()
	add_child(layer)
	layer.add_child(inv)
	inv.item_consumed.connect(_on_item_consumed)
	get_viewport().size_changed.connect(_lock_camera_to_room)
	_lock_camera_to_room.call_deferred()


## Bounds of every TileMapLayer in the current scene, in global coordinates.
func _room_rect() -> Rect2:
	var room := Rect2()
	var scene := get_tree().current_scene
	if scene == null:
		return room
	for layer: TileMapLayer in scene.find_children("*", "TileMapLayer", true, false):
		var used := layer.get_used_rect()
		if used.size == Vector2i.ZERO or layer.tile_set == null:
			continue
		var half_tile := Vector2(layer.tile_set.tile_size) / 2.0
		var top_left := layer.to_global(layer.map_to_local(used.position) - half_tile)
		var bottom_right := layer.to_global(layer.map_to_local(used.end - Vector2i.ONE) + half_tile)
		var rect := Rect2(top_left, bottom_right - top_left).abs()
		room = rect if room.size == Vector2.ZERO else room.merge(rect)
	return room


## Stops the camera at the room's edges. If the room is smaller than the view
## on an axis, the room is centred on that axis instead.
func _lock_camera_to_room() -> void:
	var camera: Camera2D = $Camera2D
	var room := _room_rect()
	if room.size == Vector2.ZERO:
		return
	var view := get_viewport_rect().size / camera.zoom
	var limits := room
	if room.size.x < view.x:
		limits = limits.grow_individual((view.x - room.size.x) / 2.0, 0, (view.x - room.size.x) / 2.0, 0)
	if room.size.y < view.y:
		limits = limits.grow_individual(0, (view.y - room.size.y) / 2.0, 0, (view.y - room.size.y) / 2.0)
	camera.limit_left = floori(limits.position.x)
	camera.limit_top = floori(limits.position.y)
	camera.limit_right = ceili(limits.end.x)
	camera.limit_bottom = ceili(limits.end.y)
	camera.limit_smoothed = camera.position_smoothing_enabled
	camera.reset_smoothing()


func _on_item_consumed(item: ItemData) -> void:
	if item.name == "Wine":
		Global.update_stat("battery", 1)
		Global.update_stat("social", 1)
		Global.update_stat("intoxication", 1)
	if item.name == "White powder":
		audio.play()	


func _physics_process(_delta: float) -> void:
	if Dialogue.visible:
		return
	if inv_open:
		velocity = Vector2.ZERO
		return
	dir = Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	velocity = dir * SPEED
	move_and_slide()
	update_animation()


func toggle_inventory() -> void:
	inv.visible = not inv.visible
	inv_open = inv.visible


func current_zone() -> String:
	return String(zones.back().name) if not zones.is_empty() else ""


func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if event.is_action_pressed("inventory"):
		toggle_inventory()
	elif event.is_action_pressed("interact"):
		if not zones.is_empty():
			interact(current_zone())
		elif inv_open:
			inv.inventory.add_item(debug_item, 1)
	elif  event.is_action_pressed("interact") and inv_open:
		pass


func interact(zone_name: String) -> void:
	Global.player_position = position
	match zone_name:
		"Dice_zone":
			get_tree().change_scene_to_file("res://Scenes/dice.tscn")
		"Casino_zone":
			get_tree().change_scene_to_file("res://Scenes/roullete.tscn")
		_:
			Dialogue.start(["This is a test dialogue", "i guess"])
			await Dialogue.finished
			Dialogue.ask("Test question?", ["yes", "no", "fuck off"])
			var answer = await Dialogue.choice_made
			print("Dialogue answer: ", answer)

func update_animation():
	match dir:
		Vector2(0,0):
			anim.play("Idle_front")
		Vector2(1,0):
			anim.play("Walk_Side")
			sprite.flip_h = false
		Vector2(-1,0):
			anim.play("Walk_Side")
			sprite.flip_h = true
		Vector2(0,1):
			anim.play("Walk_Front")
			sprite.flip_h = true
		Vector2(0,-1):
			anim.play("Walk_Back")
			sprite.flip_h = true



func _on_interactive_zone_area_entered(area: Area2D) -> void:
	if area not in zones:
		zones.append(area)


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	zones.erase(area)
