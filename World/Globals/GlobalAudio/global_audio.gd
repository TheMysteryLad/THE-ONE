extends Node2D

@onready var music: AudioStreamPlayer = $Music
@onready var ambience: AudioStreamPlayer = $Ambience
var target_lowpass := 10000.0
var target_highpass := 00.0
var pass_rate := 0.3
var PLAY_MAIN := true

func _ready() -> void:
	ambience.play()


func _process(delta: float) -> void:
	AudioServer.get_bus_effect(1, 0).cutoff_hz = lerpf(AudioServer.get_bus_effect(1, 0).cutoff_hz, target_lowpass, delta*pass_rate)
	AudioServer.get_bus_effect(1, 1).cutoff_hz = lerpf(AudioServer.get_bus_effect(1, 1).cutoff_hz, target_highpass, delta*pass_rate)
