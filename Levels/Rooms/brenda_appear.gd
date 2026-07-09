extends Node2D


@export var brenda : AnimatedSprite2D
@onready var og_scale := brenda.scale

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	brenda.scale.x = 0.0
	brenda.scale.y = 1.5
	await get_tree().create_timer(0.5).timeout
	var t := create_tween()
	t.tween_property(brenda, "scale", og_scale, 1.0).set_trans(Tween.TRANS_EXPO)
