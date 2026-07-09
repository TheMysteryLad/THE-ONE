extends Button

@export_file("*.tscn") var load_scene
@export var attempt_load_game := false

var lerp_factor := 0.1 * 160
var possible_hover_rotations := [-0.05, 0.05]
var target_hover_rotation := 0.0

func _ready() -> void:
	pivot_offset = size / 2



func _on_focus_entered() -> void:
	$Hover.play()
	target_hover_rotation = possible_hover_rotations.pick_random()


func _on_focus_exited() -> void:
	pass # Replace with function body.


func _on_pressed() -> void:
	$Click.play()
	if load_scene:
		SceneChanger.change_scene(load_scene, attempt_load_game)
	scale = Vector2.ZERO


func _process(delta: float) -> void:
	if Input.is_action_just_pressed("jump"):
		button_pressed = true
	pivot_offset = size / 2
	if has_focus():
		scale = scale.lerp(Vector2(1.2, 1.2), lerp_factor * delta)
		rotation = lerp_angle(rotation, target_hover_rotation, lerp_factor * delta)
	else:
		scale = scale.lerp(Vector2.ONE, lerp_factor * delta)
		rotation = lerp_angle(rotation, 0.0, lerp_factor * delta)


func _on_mouse_entered() -> void:
	grab_focus()


func _on_mouse_exited() -> void:
	release_focus()
