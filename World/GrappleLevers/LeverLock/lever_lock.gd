extends Node2D

@export var thing_to_tween : Node2D
@export var pan_cam_to : Marker2D
@export var offset_to_tween_to : Vector2
@export var tween_type : Tween.TransitionType
@export var dur := 2.0
@onready var levers := get_children()
var triggered_unlock := false


func _ready() -> void: 
	return
	# TODO: SET A FLAG THAT THIS WAS FLIPPED IN A TABLE IN FLAGS.
	# ON LOAD, check if existent and true. if so, automatically place door in its final pos!


func _process(_delta: float) -> void:
	for l : GrappleLever in levers:
		if !l.flipped:
			return
	if !triggered_unlock and thing_to_tween:
		triggered_unlock = true
		var t := create_tween()
		t.tween_property(thing_to_tween, "global_position", thing_to_tween.global_position + offset_to_tween_to, dur).set_trans(tween_type)
		if pan_cam_to:
			Cutscene.pan_to(pan_cam_to.global_position)
			await t.finished
			await get_tree().create_timer(0.3).timeout
			Cutscene.pan_back()
