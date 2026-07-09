class_name GrappleLever
extends StaticBody2D


var flipped := false
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D


func _on_flip_zone_body_entered(body: Node2D) -> void:
	if body.is_in_group("Player") and !flipped:
		flipped = true
		sprite.play("Flip")
		$Hit.play()
		cpu_particles_2d.emitting = true
		if body.velocity.y > 0.0:
			body.velocity = Vector2.UP * 1000.0
			# This is automatically added by the grapple ability script if we disengage the grapple by detecting we've overshot it!
			# So this is a little hack to make sure we bounce when we jump on top of it.
		Screenshake.shake_camera(80.0)
