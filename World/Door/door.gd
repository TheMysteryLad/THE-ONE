extends Area2D


@export_file("*.tscn") var where_to : String
@export var says_exit := false
@export var ring_doorbell := false
@export var doorbell_dialogue : DialogicTimeline
@export_category("Cutscene Unlock")
@export var npc_await_get_item_from : NPC # If not null, this door will be
# unusable until the player recieves an item from this NPC.
# Upon getting one, this door will open (+ screenshake,) if it had a light, it
# will be re-enabled. 

var can_enter := false
var LOCKED := false

@onready var enter_prompt: Label = $EnterPrompt
@onready var enter_prompt_og_pos := enter_prompt.position
@onready var ep_offset := Vector2(0.0, -50.0)
var fade_rate := 20.0
@export_category("Fuzzy References (Optional)")
@export var anim_sprite : AnimatedSprite2D # If you use NPC item unlocking, provide a
# sprite with "Open" and "Closed" animations.
@export var light_ref : Light2D
@export var need_HAX := false

func _ready() -> void:
	
	
	if Flags.rung_doorbell:
		ring_doorbell = false
	if ring_doorbell:
		enter_prompt.text = "Ring"
	
	if npc_await_get_item_from:
		light_ref.enabled = false
		LOCKED = true
		#anim_sprite.play("Closed")
	
	if Flags.alch_i_door_open and need_HAX:
		print("UNLOX")
		LOCKED = false
		light_ref.enabled = true


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and !LOCKED:
		can_enter = true


func _on_body_exited(body: Node2D) -> void:
	if body.is_in_group("Player"):
		can_enter = false



func _process(delta: float) -> void:
	if ring_doorbell and can_enter and Input.is_action_just_pressed("down"):
		Dialogic.start(doorbell_dialogue)
		ring_doorbell = false
		Flags.rung_doorbell = true
		enter_prompt.text = "Enter"
		return
	
	
	if says_exit:
		enter_prompt.text = "Exit"
	if can_enter and !Flags.mid_dialogue:
		enter_prompt.position = enter_prompt.position.lerp(enter_prompt_og_pos, fade_rate*delta)
		enter_prompt.modulate = enter_prompt.modulate.lerp(Color.WHITE, fade_rate*delta)
		if !LOCKED and Input.is_action_just_pressed("down") and !SceneChanger.mid_transition:
			SceneChanger.COMING_FROM = self.name
			SceneChanger.change_scene(where_to)
	else:
		enter_prompt.position = enter_prompt.position.lerp(enter_prompt_og_pos + ep_offset, fade_rate*delta)
		enter_prompt.modulate = enter_prompt.modulate.lerp(Color.TRANSPARENT, fade_rate*delta)
	
	if npc_await_get_item_from and npc_await_get_item_from.GOT_THE_ITEM and LOCKED:
		LOCKED = false
		# HACK
		Flags.alch_i_door_open = true
		#anim_sprite.play("Open")
		Screenshake.shake_camera(10.0)
		if light_ref:
			light_ref.enabled = true
