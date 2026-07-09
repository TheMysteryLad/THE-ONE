extends Node2D

signal update_camera_limits

var mid_cam_pan := false

@export var max_blur := 4.0
@export var cover_alpha := 0.7
var blur_amount := 0.0

@onready var cover_grey: TextureRect = $UI/CoverGrey
@onready var cover_blur: TextureRect = $UI/CoverBlur
@onready var pancam : Camera2D = $Camera2D
@onready var pcam : PhantomCamera2D = $PhantomCamera2D
@onready var item_reveal: Sprite2D = $UI/ItemReveal
@onready var og_item_reveal_size := item_reveal.scale
@onready var og_item_reveal_pos := item_reveal.position
@onready var item_text: Label = $UI/ItemText
@onready var og_item_text_size := item_text.scale

@onready var og_lowpass : float = Audio.target_lowpass

var current_cam : Camera2D
var is_awaiting_item_reveal_input_to_progress := false

func _ready() -> void:
	cover_grey.modulate.a = 0.0
	cover_blur.material.set_shader_parameter("blur_amount", 0.0)
	item_reveal.hide()
	item_text.hide()
	item_text.pivot_offset = item_text.size / 2


func pan_to(target_pos : Vector2):
	mid_cam_pan = true
	pcam.global_position = target_pos
	pcam.priority = 2
	
	# HOLY COW DOES PHANTOM CAMERA MAKE THIS EASIER OR WHAT. xD
	#current_cam = get_viewport().get_camera_2d()
	#pancam.global_position = current_cam.global_position
	#pancam.offset = current_cam.offset
	#pancam.make_current()
	#var t := create_tween()
	#t.tween_property(pancam, "global_position", target_pos, dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
	#await t.finished
	#pancam.make_current()
	#finished.emit()


func pan_back():
	pcam.priority = 0
	mid_cam_pan = false


func blur_in(dur := 1.0):
	var t := create_tween()
	t.tween_property(cover_grey, "modulate", Color.WHITE, dur)
	t.set_parallel().tween_property(self, "blur_amount", max_blur, dur)


func blur_out(dur := 1.0):
	var t := create_tween()
	t.tween_property(cover_grey, "modulate", Color.TRANSPARENT, dur)
	t.set_parallel().tween_property(self, "blur_amount", 0.0, dur)


func reveal_item_animation(texture : Texture = null, text := "", color : Color = Color.WHITE):
	var dur := 1.3
	get_tree().paused = true
	$AbilityGet.play()
	if texture:
		item_reveal.texture = texture
	if text != "":
		item_text.text = text
	og_lowpass = Audio.target_lowpass
	Audio.target_lowpass = 100.0
	blur_in()
	item_reveal.modulate = color
	item_reveal.rotation_degrees = -1200.0
	item_reveal.scale = Vector2.ZERO
	item_text.scale = Vector2(0.0, 1.0)
	item_reveal.show()
	item_text.show()
	var t := create_tween()
	t.tween_property(item_reveal, "rotation_degrees", 0.0, dur).set_trans(Tween.TRANS_EXPO)
	t.set_parallel().tween_property(item_reveal, "scale", og_item_reveal_size, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	t.tween_property(item_text, "scale", og_item_text_size, dur).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
	await t.finished
	await get_tree().create_timer(1.0).timeout
	is_awaiting_item_reveal_input_to_progress = true


func hide_item_animation(dur := 1.0):
	Audio.target_lowpass = og_lowpass
	var t := create_tween()
	t.tween_property(item_reveal, "rotation_degrees", 1200.0, dur).set_trans(Tween.TRANS_EXPO)
	t.set_parallel().tween_property(item_reveal, "scale", Vector2.ZERO, dur).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	t.tween_property(item_text, "scale", Vector2(1.0, 0.0), dur).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_BACK)
	await t.finished
	blur_out()
	item_reveal.position = og_item_reveal_pos
	get_tree().paused = false
	


func _process(_delta: float) -> void:
	cover_blur.material.set_shader_parameter("blur_amount", blur_amount)
	if is_awaiting_item_reveal_input_to_progress and Input.is_action_just_pressed("jump"):
		hide_item_animation()
		is_awaiting_item_reveal_input_to_progress = false
