extends CharacterBody2D

const SPEED = 150.0
const SPRITE_SCALE := 0.105
const ZOOM := 3.0

@export var inventory: PackedScene
@export var audio: AudioStreamPlayer
var inv: Control
var inv_open := false

var zones: Array[Area2D] = []
var ended := false
var _sober := ItemData.new() # an item with no effects, used when you're not on anything

@onready var screen_fx: ShaderMaterial = $Effects/Screen.material
@onready var sprite_fx: ShaderMaterial = $Sprite2D.material


func _ready() -> void:
	if Global.player_position != null:
		position = Global.player_position
		$Camera2D.reset_smoothing()
	inv = inventory.instantiate()
	inv.hide()
	var layer = CanvasLayer.new()
	layer.layer = 3 # above the Effects layer (2), so the inventory stays sharp
	add_child(layer)
	layer.add_child(inv)
	inv.item_consumed.connect(_on_item_consumed)
	get_viewport().size_changed.connect(_lock_camera_to_room)
	_lock_camera_to_room.call_deferred()
	$Camera2D.ignore_rotation = false # so trips can spin the camera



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
	if item.battery != 0:
		if item.cranks:
			Global.crank("battery", item.battery)
		else:
			Global.update_stat("battery", item.battery)
	if item.social != 0:
		if item.cranks:
			Global.crank("social", item.social)
		else:
			Global.update_stat("social", item.social)
	if item.intoxication != 0:
		if item.cranks:
			Global.crank("intoxication", item.intoxication)
		else:
			Global.update_stat("intoxication", item.intoxication)
	if item.cash != 0:
		if item.cranks:
			Global.crank("cash", item.cash)
		else:
			Global.update_stat("cash", item.cash)
	if item.sound:
		audio.stream = item.sound
		audio.play()
	if item.high_time > 0.0:
		Global.start_high(item)
		_shockwave(0.08 * item.high_strength, 0.5 + 0.3 * item.high_strength)


func _shockwave(strength: float, duration: float) -> void:
	screen_fx.set_shader_parameter("shock_strength", strength)
	create_tween().tween_method(set_shock, 0.0, 1.0, duration)


func set_shock(progress: float) -> void:
	screen_fx.set_shader_parameter("shock", progress)


func _process(_delta: float) -> void:
	_show_trip()

	Global.hiding = false
	Global.dancing = false
	for zone in zones:
		if zone.name == "Bathroom_zone":
			Global.hiding = true
		if zone.name == "Dance_zone":
			Global.dancing = true

	if ended or Dialogue.visible:
		return
	if Global.social >= Global.MAX_STAT: 
		_shockwave(0.25, 1.5)
		end_night("THE COOL GUY", ["WOW DUDE UR ACTULLY PRETTY COOL", "THE COOL GUY ENDING"])
	elif Global.intoxication >= Global.MAX_STAT:
		end_night("BLACKOUT", ["ugh", "wake up", "not the bathroom again"])
	elif Global.social <= 0:
		end_night("KICKED OUT", ["out", "now"])
	elif Global.battery <= 0:
		end_night("PATHETIC EXIT", ["*you just stand in the corner like a little bitch", "pathetic exit honestly"])
	elif Global.hour >= Global.DAWN:
		if Global.social >= 8:
			end_night("TALK OF THE TOWN", ["*you left an impression on them, nice"])
		elif Global.social >= 4:
			end_night("SURVIVOR", ["you're still here?", "congrats i guess", "don't come back"])
		else:
			end_night("GHOST", ["*nobody even noticed you were here"])


func _show_trip() -> void:
	var trip := Global.trip
	var item = _sober
	if Global.high_item:
		item = Global.high_item
	screen_fx.set_shader_parameter("level", trip)
	screen_fx.set_shader_parameter("rainbow", trip * item.rainbow)
	screen_fx.set_shader_parameter("kaleidoscope", trip * item.kaleidoscope)
	screen_fx.set_shader_parameter("melt", trip * item.melt)
	sprite_fx.set_shader_parameter("strength", trip * 3.0)

	var time := Time.get_ticks_msec() * 0.001
	$Camera2D.rotation = sin(time * 0.6) * 0.5 * trip * item.spin
	$Camera2D.zoom = Vector2.ONE * ZOOM * (1.0 + 0.3 * trip * item.spin * sin(time * 2.0))

	var size := 1.0
	if item.high_strength > 0.0:
		size = 1.0 + (item.size - 1.0) * trip / item.high_strength
	$Sprite2D.scale = Vector2.ONE * SPRITE_SCALE * size



func end_night(ending: String, lines: Array) -> void:
	ended = true
	Global.high_item = null
	Global.trip = 0.0
	await Dialogue.start(lines + [Global.unlock_ending(ending)])
	Global.reset()
	get_tree().reload_current_scene()


func _physics_process(_delta: float) -> void:
	if Dialogue.visible:
		return
	if inv_open:
		velocity = Vector2.ZERO
		return
	var direction := Input.get_vector("move_left", "move_right", "move_forward", "move_down")
	var speed := SPEED
	if Global.overcharged():
		speed *= 1.5
	var item: ItemData = Global.high_item
	if item and item.speed > 1.0:
		speed *= item.speed
		direction = direction.rotated(sin(Time.get_ticks_msec() * 0.004) * 0.5)
	if item and item.inverted_controls and Global.trip > 0.2:
		direction = -direction
	velocity = direction * speed
	move_and_slide()


func toggle_inventory() -> void:
	inv.visible = not inv.visible
	inv_open = inv.visible


func _input(event: InputEvent) -> void:
	if Dialogue.visible:
		return
	if event.is_action_pressed("inventory"):
		toggle_inventory()
	elif event.is_action_pressed("interact") and not zones.is_empty():
		Global.player_position = position
		zones.back().interact(self)


func _on_interactive_zone_area_entered(area: Area2D) -> void:
	if area not in zones:
		zones.append(area)


func _on_interactive_zone_area_exited(area: Area2D) -> void:
	zones.erase(area)
