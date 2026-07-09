class_name AbilityManager
extends Node2D

# TODO: Flutter jump flickers on/off like crazy

@export var leave_to_flags_to_decide := true
@export var FLUTTER_UNLOCKED := true
@export var DASH_UNLOCKED := true
@export var GRAPPLE_UNLOCKED := true
@export var WALLCLIMB_UNLOCKED := true
@export_category("DEBUG")
@export var debug_ability_states := false

@onready var switches: Array = $DEBUG/HBoxContainer/Switches.get_children()

var mid_flutter := false
var mid_dash := false
var mid_grapple := false
var mid_wallclimb := false

var using_an_ability := false


func _ready() -> void:
	if leave_to_flags_to_decide:
		FLUTTER_UNLOCKED = Flags.FLUTTER_UNLOCKED
		DASH_UNLOCKED = Flags.DASH_UNLOCKED
		GRAPPLE_UNLOCKED = Flags.GRAPPLE_UNLOCKED
		FLUTTER_UNLOCKED = Flags.FLUTTER_UNLOCKED


func _process(_delta: float) -> void:
	if debug_ability_states:
		printt("F: "+str(mid_flutter)+" D: "+str(mid_dash)+" G: "+str(mid_grapple)+" WC: "+str(mid_wallclimb))
	using_an_ability = false
	if mid_dash or mid_flutter or mid_grapple or mid_wallclimb:
		using_an_ability = true
	return
	for i : CheckButton in switches:
		match i.name:
			"F":
				FLUTTER_UNLOCKED = i.button_pressed
			"D":
				DASH_UNLOCKED = i.button_pressed
			"G":
				GRAPPLE_UNLOCKED = i.button_pressed
			"W":
				WALLCLIMB_UNLOCKED = i.button_pressed
