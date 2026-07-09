extends Node2D


var is_open := false
@onready var canvas_layer: CanvasLayer = $CanvasLayer


func _ready() -> void:
	canvas_layer.hide()


func _process(_delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		if !is_open:
			open_menu()
		else:
			close_menu()


func _on_continue_pressed() -> void:
	close_menu()


func open_menu():
	get_tree().paused = true
	canvas_layer.show()
	Cutscene.blur_amount = 6.0
	is_open = true


func close_menu():
	get_tree().paused = false
	canvas_layer.hide()
	Cutscene.blur_amount = 0.0
	is_open = false
