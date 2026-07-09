extends Node2D

@export var end_dialogue : DialogicTimeline
@onready var delc: Label = $CanvasLayer/delc
@onready var delc_pos := delc.position
@onready var sub_text: Label = $CanvasLayer/sub_text
@onready var sub_text_pos := sub_text.position
@onready var sub_text_2: Label = $CanvasLayer/sub_text_2
@onready var sub_text_2_pos := sub_text_2.position
@onready var tfp: Label = $CanvasLayer/tfp
@onready var tfp_pos:= tfp.position
var offset := Vector2.DOWN * 200.0
@onready var labels := [delc, sub_text, sub_text_2, tfp]
@onready var whiteout: ColorRect = $CanvasLayer/WHITEOUT


func _ready() -> void:
	for i in labels:
		i.modulate = Color.TRANSPARENT
	pass


func _on_end_fight_timeout() -> void:
	get_tree().paused = true
	Audio.ambience.stop()
	var y := create_tween()
	y.tween_property($BossMusic, "pitch_scale", 0.0, 0.5)
	y.set_parallel().tween_property(whiteout, "modulate", Color.WHITE, 3.0)
	y.set_parallel(false).tween_property(whiteout, "modulate", Color.TRANSPARENT, 1.0)
	SceneChanger.transition_out()
	await get_tree().create_timer(1.0).timeout
	$ChandelierCrash.play()
	Dialogic.process_mode = Node.PROCESS_MODE_ALWAYS
	Dialogic.start(end_dialogue)
	await Dialogic.timeline_ended
	for i in labels:
		print(self.get(i.name+"_pos"))
		i.position += offset
		var t := create_tween()
		t.tween_property(i, "position", self.get(i.name+"_pos"), 1.0).set_trans(Tween.TRANS_EXPO)
		t.set_parallel().tween_property(i, "modulate", Color.WHITE, 1.0)
		await t.finished
	Audio.music.play()
