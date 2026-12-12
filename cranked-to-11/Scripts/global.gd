extends Node

signal stat_changed(stat_name: String, value: int)

var chip_type = 0

var social: int = 5
var battery: int = 5
var intoxication: int = 0
var cash: int = 100
var player_position = null

const MAX_STAT := 10

func update_stat(stat: String, amount: int) -> void:
	match stat:
		"cash":
			cash += amount
		"social", "battery", "intoxication":
			set(stat, clampi(get(stat) + amount, 0, MAX_STAT))
		_:
			push_error("unknown stat: %s" % stat)
			return
	stat_changed.emit(stat, get(stat))
