extends Control

@onready var nested: Control = $Nested
var grabbed_focus := false
const Z__AQ_BOSS_MUSIC_ = preload("uid://bboyicqkhohdt")

#TODO: Opening the settings menu should be something triggerable both in the main menu and in the pause menu in-game. Save some resources!
# Counterpoint: It's always instantiated, just off-screen. It just tweens on-screen when we press the button!

# Audio settings are available via a tab switch?

# New Game: checks if save file exists. If it does, delete it.
# Continue. Just loads the game! Every in-game thing is responsible
# 

func _ready() -> void:
	Audio.music.stop()
	$MenuMusic.play()
		#return
	if !grabbed_focus:# and Input.is_action_just_pressed("jump") or Input.is_action_just_pressed("down") or Input.is_action_just_pressed("up"):
		grabbed_focus = true
		$Nested/Menu/Options/NewGame.grab_focus()


func _on_settings_pressed() -> void:
	$Nested/BackToMain.grab_focus()
	var t := create_tween()
	t.tween_property(nested, "position", Vector2(-1152, 0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _on_back_to_main_pressed() -> void:
	$Nested/Menu/Options/NewGame.grab_focus()
	
	var t := create_tween()
	t.tween_property(nested, "position", Vector2(0, 0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)


func _on_quit_pressed() -> void:
	get_tree().quit()


func _on_new_game_pressed() -> void:
	# TODO: Once save data global exists, delete any save data! 
	pass
