class_name ItemData
extends Resource
# one kind of item. make a new one in the FileSystem, fill it in, done.

@export var name: String = ""
@export var icon: Texture2D # any picture works, it gets pixelated in the inventory
@export var max_stack: int = 1
@export var usable: bool = true # false for stuff you just show, like the ID
@export var cranks: bool = false # can push stats to 11

@export_group("When used")
@export var battery: int = 0
@export var social: int = 0
@export var intoxication: int = 0
@export var cash: int = 0
@export var sound: AudioStream # played when you use it

@export_group("High")
@export var high_time: float = 0.0 # seconds of screen effects, 0 = none
@export_range(0.0, 1.0) var high_strength: float = 0.35
@export var speed: float = 1.0 # walking speed while high, 1 = normal
@export var crash_battery: int = 0 # taken away when it wears off
@export var crash_social: int = 0

@export_group("Trip")
@export_range(0.0, 1.0) var rainbow: float = 0.0
@export_range(0.0, 1.0) var kaleidoscope: float = 0.0
@export_range(0.0, 1.0) var melt: float = 0.0
@export_range(0.0, 1.0) var spin: float = 0.0 # camera spins
@export var size: float = 1.0 # your size while high, 1 = normal
@export var inverted_controls: bool = false
