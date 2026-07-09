class_name NPC
extends Area2D

# TODO:
# Add option for a char to leave something behind on 
# finishing their dialogue.
# 

@export var LOOK_AT_THIS_PHOTOGRAPH := false
@export var photo : Sprite2D
@export var blur_layer : Sprite2D
var photo_blur := 0.0
#@onready var photo := 
var showing_photo := false

@export_category("Dialogue")
@export var dialogue : DialogicTimeline
@export var character_file : DialogicCharacter
@export var will_try_talk_anim := true

@export_category("Appear based on flag")
@export var flag_to_check := ""
@export var value_to_check_for := false


@export_category("Unlockables")
@export var will_unlock_dash := false
@export var will_unlock_wallclimb := false
@export var will_unlock_grapple := false

@export_category("Item Drop Logic")
@export var will_drop_item := false
@export var ticker_value_to_drop_at := 0
@export var dialogue_ticker_name := ""
@export var item_to_appear : DroppableObject
@export var hyped_up_cutscene_image : Texture
@export_multiline var hyped_up_cutscene_text : String
var can_pick_up_item := false
var GOT_THE_ITEM := false
@export var potion_color : Color = Color.WHITE
@export var hide_afterwards := false


var can_talk := false

@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var talk_prompt: Label = $Talk
@onready var talk_prompt_og_pos := talk_prompt.position
var talk_prompt_offset := Vector2(0.0, -50.0)
var fade_rate := 30.0

var current_prompt_text := "Talk"


func _ready() -> void:
	if dialogue_ticker_name == "brenda_ticker" and Flags.brenda_ticker > 1:
		print("THATS THE CASE")
		
	
	if LOOK_AT_THIS_PHOTOGRAPH:
		photo.modulate.a = 0.0
	
	if hide_afterwards and Flags.get(dialogue_ticker_name) != 0:
		queue_free()
	if sprite:
		sprite.play("Idle")
	if !Engine.is_editor_hint():
		if item_to_appear:
			item_to_appear.hide()
	
	Dialogic.state_changed.connect(dialogic_changed_state)


func _on_can_talk_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_talk = true


func _on_can_talk_zone_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_talk = false

#abs(Input.get_axis("down", "up")) > 0.8

func _process(delta: float) -> void:
	if flag_to_check != "":
		if Flags.get(flag_to_check) == value_to_check_for:
			hide()
		else:
			show()
	
	if !visible:
		return
	
	var new_text := "Check" if LOOK_AT_THIS_PHOTOGRAPH else "Get" if can_pick_up_item else "Talk"
	#printt(new_text, current_prompt_text)
	################
	if Input.is_action_just_pressed("down") and can_talk and LOOK_AT_THIS_PHOTOGRAPH:
		if !showing_photo:
			photo_blur = 2.5
			Cutscene.blur_in()
			create_tween().tween_property(photo, "modulate", Color.WHITE, 1.0)
			await create_tween().tween_property(self, "photo_blur", 0.0, 3.0).finished
			showing_photo = true
	if showing_photo and Input.is_action_just_pressed("jump"):
		Flags.saw_photo = true
		showing_photo = false
		Cutscene.blur_out()
		create_tween().tween_property(photo, "modulate", Color.TRANSPARENT, 1.0)
		#create_tween().tween_property(self, "photo_blur", 2.5,.0)
	
	##################
	
	
	
	
	
	
	
	if new_text != current_prompt_text:
		current_prompt_text = new_text
		if talk_prompt.modulate.a > 0.05:
			await create_tween().tween_property(talk_prompt, "modulate:a", 0.0, 0.5).finished
		talk_prompt.text = current_prompt_text
		if can_talk and !Flags.mid_dialogue:
			create_tween().tween_property(talk_prompt, "modulate:a", 1.0, 0.5)
	
	
	if can_talk and !Flags.mid_dialogue:
		talk_prompt.position = talk_prompt.position.lerp(talk_prompt_og_pos, fade_rate*delta)
		talk_prompt.modulate = talk_prompt.modulate.lerp(Color.WHITE, fade_rate*delta)
		if Input.is_action_just_pressed("down") and !Flags.mid_dialogue and get_tree().get_first_node_in_group("Player").is_on_floor():
			talk()
	else:
		talk_prompt.position = talk_prompt.position.lerp(talk_prompt_og_pos + talk_prompt_offset, fade_rate*delta)
		talk_prompt.modulate = talk_prompt.modulate.lerp(Color.TRANSPARENT, fade_rate*delta)
	
	if LOOK_AT_THIS_PHOTOGRAPH:
		talk_prompt.text = "Check"
	elif can_pick_up_item:
		talk_prompt.text = "Get"
	else:
		talk_prompt.text = "Talk"
	
	
	if blur_layer:
		blur_layer.material.set_shader_parameter("blur_amount", photo_blur)



func dialogic_changed_state(new_state):
	if not sprite:
		return
	if not sprite.sprite_frames.has_animation("Talk") or Engine.is_editor_hint():
		return
	if new_state == 1 and will_try_talk_anim:
		
		if Dialogic.Text.get_current_speaker() == self.character_file and character_file != null:
			print("plaY!!")
			sprite.play("Talk")
	#await get_tree().create_timer(0.5).timeout
	if new_state == 0 and will_try_talk_anim:
		if Dialogic.Text.get_current_speaker() == self.character_file and character_file != null:
			await sprite.animation_looped
			if Dialogic.current_state != 0:
				return
			print("staHP")
			sprite.play("Idle")



func talk():
	can_talk = false
	#await get_tree().create_timer(0.1).timeout 
	# TODO: Add some kind of pop/visual feedback that you just triggered a dialogue!
	# A twinkle, camera zooms in a little?
	# NPC bounces a little? flashes?
	
	# Face the NPC if we aren't already
	var player := get_tree().get_first_node_in_group("Player")
	if self.global_position.x > player.global_position.x:
		player.get_node("Sprite").flip_h = false
	else:
		player.get_node("Sprite").flip_h = true
	
	
	# Handle ABILITY/ITEM GET scenes prompted by NPCs
	if can_pick_up_item: # Pick it up
		print("Picked up item!")
		can_pick_up_item = false
		item_to_appear.disappear()
		await get_tree().create_timer(0.8).timeout
		if hide_afterwards:
			queue_free()
		# Trigger special message.
		Cutscene.reveal_item_animation(hyped_up_cutscene_image, hyped_up_cutscene_text, potion_color)
		Flags.increment(dialogue_ticker_name)
		GOT_THE_ITEM = true
		var abilities : AbilityManager = get_tree().get_first_node_in_group("AbilityManager")
		if will_unlock_dash:
			abilities.DASH_UNLOCKED = true
			Flags.DASH_UNLOCKED = true
		if will_unlock_grapple:
			abilities.GRAPPLE_UNLOCKED = true
			Flags.GRAPPLE_UNLOCKED = true
		if will_unlock_wallclimb:
			abilities.WALLCLIMB_UNLOCKED = true
			Flags.WALLCLIMB_UNLOCKED = true
	else: # Play dialogue normally; if applicable, actually drop the item, making it pickable
		Dialogic.start(dialogue)
		await Dialogic.timeline_ended
		if will_drop_item and Flags.get(dialogue_ticker_name) == ticker_value_to_drop_at:
			print("DROP ITEM!")
			item_to_appear.appear()
			await item_to_appear.finished
			can_pick_up_item = true
			# TODO: On drop item, item appears.
		can_talk = true
