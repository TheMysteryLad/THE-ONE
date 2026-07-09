extends Area2D
@onready var timer: Timer = $Timer
@onready var sprite: AnimatedSprite2D = $Sprite
@onready var og_scale := sprite.scale
@export var time_allotted := 3.0
var flipped := false
@onready var poufe: CPUParticles2D = $Poufe
var PUZZLE_SOLVED := false


func _on_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and !flipped and body.get_node("Abilities").mid_dash and !PUZZLE_SOLVED:
		flip()


func flip():
	$Hit.play()
	flipped = true
	timer.start(time_allotted)
	poufe.restart()
	while flipped and !PUZZLE_SOLVED:
		var t := create_tween()
		t.tween_property(sprite, "scale", og_scale * Vector2(1.3, 1.3), 0.3).set_trans(Tween.TRANS_EXPO)
		t.tween_property(sprite, "scale", og_scale, 0.3).set_trans(Tween.TRANS_EXPO)
		await t.finished
	# TODO: SFX. Clock tick.


func _physics_process(delta: float) -> void:
	var collision := get_overlapping_bodies()
	for i in collision:
		if i.is_in_group("Player") and !flipped and i.get_node("Abilities").mid_dash and !PUZZLE_SOLVED:
			print("WHAT")
			flip()


func _process(delta: float) -> void:
	if PUZZLE_SOLVED:
		modulate = Color.CYAN
	elif !flipped:
		modulate = Color.RED
	else:
		modulate = Color.GREEN
	#sprite.material.set_shader_parameter("speed", sprite.material.get_shader_parameter("speed") + 0.1)


func _on_timer_timeout() -> void:
	flipped = false
