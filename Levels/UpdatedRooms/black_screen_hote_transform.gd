extends Node2D

@export var dialogue : DialogicTimeline
@export_file("*.tscn") var where_to : String

func _ready() -> void:
	await get_tree().create_timer(1.0).timeout
	Dialogic.start(dialogue)
	await Dialogic.timeline_ended
	SceneChanger.change_scene(where_to)
