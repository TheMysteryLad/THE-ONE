extends VBoxContainer

@onready var master_slider: HSlider = $MasterSlider
@onready var music_slider: HSlider = $MusicSlider
@onready var sfx_slider: HSlider = $SFXSlider


func _ready() -> void:
	master_slider.value = AudioServer.get_bus_volume_linear(0)
	music_slider.value = AudioServer.get_bus_volume_linear(1)
	sfx_slider.value = AudioServer.get_bus_volume_linear(2)


func _on_master_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(0, value)


func _on_music_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(1, value)


func _on_sfx_slider_value_changed(value: float) -> void:
	AudioServer.set_bus_volume_linear(2, value)
