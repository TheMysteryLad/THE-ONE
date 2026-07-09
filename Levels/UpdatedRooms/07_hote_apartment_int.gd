extends Node2D

@export var d : DialogicTimeline
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if !Flags.entered_hote_ap_first_time:
		Dialogic.start(d)
