class_name Grapple
extends RayCast2D

@export var num_points := 60.0
@export var slack_rope_curve : Curve
@export var curve_magnitude := 30.0
@export var max_grapple_distance := 2000.0
@export var snap_back_knockback := 1000.0

enum { LAUNCHING, ATTACHED, RETRACTING, RETRACTING_EMPTY }
var state = LAUNCHING
var direction := Vector2(0.7, 0.7)
var speed := 5200.0
var retract_empty_speed := 2000.0
var target_location : Vector2
var slack_in_line := true
var parent_ref 

@onready var grapple_projectile : Area2D = $GrappleProjectile
@onready var grapple_line: Line2D = $GrappleLine


func _ready() -> void:
	for i in num_points:
		grapple_line.add_point(Vector2.ZERO)
	
	
	await get_tree().create_timer(0.01).timeout
	target_position = direction * 50_000
	force_raycast_update()
	target_location = get_collision_point()
	$DebugTargetVisual.global_position = target_location
	# check the raycast, force update. get intersecting location


func _process(delta: float) -> void:
	match state:
		LAUNCHING:
			grapple_projectile.position += direction * speed * delta
			if target_location:
				if direction == Vector2.RIGHT:
					if grapple_projectile.global_position.x > target_location.x:
						grapple_projectile.global_position.x = target_location.x
				elif direction == Vector2.LEFT:
					if grapple_projectile.global_position.x < target_location.x:
						grapple_projectile.global_position.x = target_location.x
				elif direction == Vector2.UP:
					if grapple_projectile.global_position.y < target_location.y:
						grapple_projectile.global_position.y = target_location.y
				elif direction == Vector2.DOWN:
					if grapple_projectile.global_position.y > target_location.y:
						grapple_projectile.global_position.y = target_location.y
				
				if grapple_projectile.global_position.ceil() == target_location.ceil():
					var t := create_tween()
					t.tween_property(self, "curve_magnitude", 0.0, parent_ref.tighten_rope_delay).set_trans(Tween.TRANS_BACK)
					state = ATTACHED
					#print("mathematically hit a thing!")
			if grapple_projectile.global_position.distance_to(global_position) > max_grapple_distance:
				#print("ran out of line--retracting!")
				var t := create_tween()
				t.tween_property(self, "curve_magnitude", 0.0, parent_ref.tighten_rope_delay).set_trans(Tween.TRANS_BACK)
				state = RETRACTING_EMPTY
		RETRACTING_EMPTY:
			#grapple_projectile.position = lerp(grapple_projectile.position, global_position, 0.2 * delta)
			grapple_projectile.position -= direction * retract_empty_speed * delta
			if direction == Vector2.RIGHT:
				if grapple_projectile.global_position.x < global_position.x:
					grapple_projectile.global_position.x = global_position.x
			elif direction == Vector2.LEFT:
				if grapple_projectile.global_position.x > global_position.x:
					grapple_projectile.global_position.x = global_position.x
			elif direction == Vector2.UP:
				if grapple_projectile.global_position.y > global_position.y:
					grapple_projectile.global_position.y = global_position.y
			elif direction == Vector2.DOWN:
				if grapple_projectile.global_position.y < global_position.y:
					grapple_projectile.global_position.y = global_position.y
					
			if grapple_projectile.global_position.ceil() == global_position.ceil():
				if direction != Vector2.DOWN:
					parent_ref.player.knockback = -direction * snap_back_knockback
				else:
					parent_ref.player.knockback = -direction * (snap_back_knockback / 2)
				parent_ref.stop_grappling()
	update_points()


func update_points():
	if direction == Vector2.UP or direction == Vector2.DOWN:
		for i in num_points:
			if slack_in_line:
				grapple_line.points[i].x = slack_rope_curve.sample(float(i) / num_points) * curve_magnitude
			grapple_line.points[i].y = lerpf(to_local(parent_ref.global_position).y, grapple_projectile.position.y, float(i)/num_points)
	elif direction == Vector2.LEFT or direction == Vector2.RIGHT:
		for i in num_points:
			if slack_in_line:
				grapple_line.points[i].y = slack_rope_curve.sample(float(i) / num_points) * curve_magnitude
			grapple_line.points[i].x = lerpf(to_local(parent_ref.global_position).x, grapple_projectile.position.x, float(i)/num_points)
