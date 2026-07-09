extends CanvasLayer

var transition_speed := 1.1
var transition_type := Tween.TRANS_LINEAR
var _transition_progress := 0.0
enum {NONE, FADING_OUT, FADING_BACK_IN}
var state = NONE
var mid_transition := false
var COMING_FROM := ""

@onready var cover_black: ColorRect = $CoverBlack

func change_scene(new_scene, load_player_data := false):
	mid_transition = true
	state = FADING_OUT
	var t := create_tween()
	t.tween_property(self, "_transition_progress", 3.0, transition_speed).set_trans(transition_type)
	await t.finished
	if type_string(typeof(new_scene)) == "PackedScene":
		get_tree().change_scene_to_packed(new_scene)
	elif type_string(typeof(new_scene)) == "String":
		get_tree().change_scene_to_file(new_scene)
	else:
		printerr("Hey buddy what da heck didja just try passing to the change_scene function huh?? A DIRTY SOCK?!?!?!")
	#MapSystem.call_deferred("build_map")
	if load_player_data:
		await get_tree().create_timer(0.1).timeout
		SaveDataManager.load_game()
	
	if COMING_FROM != "":
		await get_tree().create_timer(0.1).timeout
		var p = get_tree().get_first_node_in_group("Player")
		var doors = get_tree().get_nodes_in_group("Door")
		print(COMING_FROM)
		print(doors)
		for i in doors:
			if i.name == COMING_FROM:
				print("sending player to...")
				p.global_position = i.global_position
	 
	
	state = FADING_BACK_IN
	t = create_tween()
	t.tween_property(self,"_transition_progress", 0.0, transition_speed).set_trans(transition_type)
	await t.finished
	mid_transition = false
	state = NONE


func transition_out():
	mid_transition = true
	state = FADING_OUT
	var t := create_tween()
	t.tween_property(self, "_transition_progress", 3.0, transition_speed).set_trans(transition_type)


func transition_in():
	state = FADING_BACK_IN
	var t := create_tween()
	t.tween_property(self,"_transition_progress", 0.0, transition_speed).set_trans(transition_type)
	await t.finished
	mid_transition = false
	state = NONE


func _process(_delta: float) -> void:
	cover_black.material.set_shader_parameter("progress", _transition_progress)
