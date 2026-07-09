extends AnimatedSprite2D


func _ready() -> void:
	play("Poof")
	await animation_finished
	queue_free()
