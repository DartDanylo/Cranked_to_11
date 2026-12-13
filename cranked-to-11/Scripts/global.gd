extends Node

signal stat_changed(stat_name: String, value: int)
signal new_night

const FULL := 10
const MAX_STAT := 11 
const DAWN := 6
const SECONDS_PER_HOUR := 40.0
const DRAIN_SECONDS := 20.0
const WINE := preload("res://wine.tres")
const SHOT := preload("res://shot.tres")
const POWDER := preload("res://poroshok.tres")
const ID := preload("res://id.tres")
const PILL := preload("res://pill.tres")
const ADRENALINE := preload("res://syringe.tres")
const MUSHROOMS := preload("res://mushroom.tres")


const ENDINGS := [
	"THE COOL GUY", "BLACKOUT", "KICKED OUT", "PATHETIC EXIT",
	"TALK OF THE TOWN", "SURVIVOR", "GHOST",
	"ARRESTED", "MOTH MANAGEMENT", "THE DICE GUY'S INTERN", "THE OTHER YOU",
]
const SAVE_FILE := "user://endings.cfg"

const WEIRD_WORDS := ["bees", "the void", "ELEVEN", "your mum", "wario", "communism", "china", "ai","skin", "the moon", "*screaming*", "soup", "wife"
,"politics", "mandarin"]

var chip_type = 0

var social: int = 5
var battery: int = 6
var intoxication: int = 0
var cash: int = 10
var debt: int = 0
var hour: int = 0
var player_position = null
var music_time := 0.0
var hiding := false 
var dancing := false 
var flags := {}
var endings_found: Array = [] 
var inventory: Inventory = preload("res://inv.tres")

var high_item: ItemData
var high_left := 0.0 
var high_total := 0.0
var trip := 0.0 

var _hour_time := 0.0
var _drain_time := 0.0


func _ready() -> void:
	var save := ConfigFile.new()
	if save.load(SAVE_FILE) == OK:
		endings_found = save.get_value("endings", "found", [])
	reset()



func unlock_ending(ending: String) -> String:
	if ending not in endings_found:
		endings_found.append(ending)
		var save := ConfigFile.new()
		save.set_value("endings", "found", endings_found)
		save.save(SAVE_FILE)
	return "ENDING: %s   (%d/%d found)" % [ending, endings_found.size(), ENDINGS.size()]


func _process(delta: float) -> void:
	if hour >= DAWN:
		return
	if Dialogue.visible:
		return
	var time := delta
	var scene := get_tree().current_scene
	if scene and scene.scene_file_path in ["res://Scenes/roullete.tscn", "res://Scenes/dice.tscn"]:
		time = delta / 2
	_hour_time += time
	if _hour_time >= SECONDS_PER_HOUR:
		_hour_time -= SECONDS_PER_HOUR
		update_stat("hour", 1)
		update_stat("social", -1)

	_drain_time += time
	if _drain_time >= DRAIN_SECONDS:
		_drain_time = 0.0
		if hiding: 
			update_stat("battery", 3)
			update_stat("social", -1)
		elif dancing:
			update_stat("battery", -2)
			if randf() < drunkness():
				update_stat("social", -1) 
			else:
				update_stat("social", 1)
		else:
			update_stat("battery", -1)

	trip = 0.0
	if high_item:
		high_left -= delta
		trip = minf(high_item.high_strength * maxf(high_left, 0.0) / high_total, 1.0)
		if high_left <= 0.0:
			if high_item.crash_battery > 0 or high_item.crash_social > 0:
				Dialogue.start(["*the %s wears off*" % high_item.name.to_lower()])
			update_stat("battery", -high_item.crash_battery)
			update_stat("social", -high_item.crash_social)
			high_item = null



func crank(stat: String, amount: int) -> void:
	if stat == "social":
		social = clampi(social + amount, 0, MAX_STAT)
		stat_changed.emit(stat, social)
	elif stat == "battery":
		battery = clampi(battery + amount, 0, MAX_STAT)
		stat_changed.emit(stat, battery)
	elif stat == "intoxication":
		intoxication = clampi(intoxication + amount, 0, MAX_STAT)
		stat_changed.emit(stat, intoxication)
	elif stat == "cash":
		cash = clampi(cash + amount, 0, MAX_STAT)
		stat_changed.emit(stat, cash)
	else:
		push_error("unknown stat: %s" % stat)


func update_stat(stat: String, amount: int) -> void:
	if stat == "cash":
		cash = maxi(cash + amount, 0)
		stat_changed.emit(stat, cash)
	elif stat == "debt":
		debt = maxi(debt + amount, 0)
		stat_changed.emit(stat, debt)
	elif stat == "hour":
		hour = maxi(hour + amount, 0)
		stat_changed.emit(stat, hour)
	elif stat == "social":
		
		var limit = FULL
		if social > FULL:
			limit = MAX_STAT
		social = clampi(social + amount, 0, limit)
		stat_changed.emit(stat, social)
	elif stat == "battery":
		var limit = FULL
		if battery > FULL:
			limit = MAX_STAT
		battery = clampi(battery + amount, 0, limit)
		stat_changed.emit(stat, battery)
	elif stat == "intoxication":
		intoxication = clampi(intoxication + amount, 0, MAX_STAT)
		stat_changed.emit(stat, intoxication)
	else:
		push_error("unknown stat: %s" % stat)



func start_high(item: ItemData) -> void:
	if high_item and high_item.high_strength >= item.high_strength:
		high_left += item.high_time
		return
	high_item = item
	high_total = item.high_time
	high_left = high_total



func is_high() -> bool:
	return high_item != null and high_item.high_strength >= 0.7



func weird_text(line: String) -> String:
	var drunk := drunkness()
	if drunk < 0.3:
		return line
	var words := line.split(" ")
	for i in words.size():
		if randf() < drunk * 0.25:
			words[i] = WEIRD_WORDS.pick_random()
		elif randf() < drunk * 0.5:
			words[i] = _wobbly_case(words[i])
	return " ".join(words)


func _wobbly_case(word: String) -> String:
	var out := ""
	for i in word.length():
		if i % 2 == 0:
			out += word[i].to_upper()
		else:
			out += word[i].to_lower()
	return out


func drunkness() -> float:
	return float(intoxication) / MAX_STAT


func drunk_sway() -> Vector2:
	var t := Time.get_ticks_msec() * 0.001
	return Vector2(sin(t * 1.3), cos(t * 0.9)) * 25.0 * drunkness()



func overcharged() -> bool:
	return battery >= MAX_STAT


# Wa
func wobble(layer: CanvasLayer, amount: float) -> void:
	if intoxication >= 8:
		layer.offset = drunk_sway() * amount * 1.1
		layer.rotation = sin(Time.get_ticks_msec() * 0.002) * 0.04
	else:
		layer.offset = Vector2.ZERO
		layer.rotation = 0.0


func drunk_bet(bet: int) -> int:
	if intoxication >= 7 and randf() < (intoxication - 6) * 0.15:
		return cash
	return bet


func buy(item: ItemData, price: int) -> bool:
	if cash < price:
		return false
	update_stat("cash", -price)
	inventory.add_item(item)
	return true


func reset() -> void:
	social = 5
	battery = 6
	intoxication = 0
	cash = 10
	debt = 0
	hour = 0
	_hour_time = 0.0
	_drain_time = 0.0
	hiding = false
	dancing = false
	player_position = null
	high_item = null
	trip = 0.0
	flags.clear()
	inventory.clear()
	new_night.emit()
