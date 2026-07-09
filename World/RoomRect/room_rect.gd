class_name RoomRect
extends Node2D

@export var constrain_camera := true
@export var cant_open_map := false
@export var lowpass := 10_000.0
@export var highpass := 0.0

@onready var rect : ColorRect = $ColorRect
@onready var connected
var is_inside := false

var discovered := true
var connected_door_markers := []

const Z__AQ_MUSIC_2_FINAL = preload("uid://bi7f4tpif48gi")
@export var dont_play_main_music := false

func _ready() -> void:
	if Audio.PLAY_MAIN and !Audio.music.playing and !dont_play_main_music:
		AudioServer.get_bus_effect(1,0).cutoff_hz = Audio.target_lowpass
		AudioServer.get_bus_effect(1,1).cutoff_hz = Audio.target_highpass
		
		Audio.music.stream = Z__AQ_MUSIC_2_FINAL
		await get_tree().create_timer(0.3).timeout
		Audio.music.play()
	if rect:
		rect.hide()




#TODO: 
# Map system, outline all rects.

#DOORS. On enter a door area, lose control, fade to black, and 
# simply move us to the exported Marker2D spawn location!

# This will also trigger a save, but we'll take this one step at a time.
