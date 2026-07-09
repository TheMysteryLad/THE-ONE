class_name DroppableObject
extends AnimatedSprite2D

signal finished

@onready var og_scale := scale
@onready var og_pos := position
var spawn_offset := Vector2.UP * 50.0
@onready var poff : CPUParticles2D = $CPUParticles2D

func _ready() -> void:
	hide()
	scale = Vector2.ZERO
	position = position + spawn_offset


func appear():
	show()
	var t := create_tween()
	t.tween_property(self, "scale", og_scale, 0.8).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "position", og_pos, 0.8).set_trans(Tween.TRANS_BOUNCE).set_ease(Tween.EASE_OUT)
	await t.finished
	poff.emitting = true
	finished.emit()


func disappear():
	var t := create_tween()
	t.tween_property(self, "position", og_pos + spawn_offset, 0.7).set_trans(Tween.TRANS_ELASTIC).set_ease(Tween.EASE_OUT)
	t.tween_property(self, "scale", Vector2.ZERO, 0.4).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_IN)
	finished.emit()
