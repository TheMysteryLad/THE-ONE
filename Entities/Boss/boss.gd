extends CharacterBody2D
@onready var wall_checker: RayCast2D = $WallChecker
@onready var sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var player := get_tree().get_first_node_in_group("Player")
@onready var tongue: Line2D = $TongueHolder/Tongue

enum { ROAR, WALLCLIMB_ATTACK, GRAPPLE_ATTACK, GET_HIT_BY_CHANDELIER}
var state = ROAR
var roared := false
var phase := 0
var phases := [1.0, 2.0, 3,0]
var speed_mult := 1.0
# Start at 1, increase by one each cycle through?

## WALLCLIMB ATTACK ##

var wc_charge_acc := 150.0
var wc_charge_max := 20000.0
var wc_charge_curr_sp := 0.0
var charge_dir := Vector2.LEFT
@onready var phase_change_timer: Timer = $PhaseChangeTimer
@onready var roar_rings: CPUParticles2D = $RoarRings

@export var grapple_phase_time := 10.0
@export var wc_phase_dur := 6.0

#### GRAPPLE ATTACK #########
var started_g := false
var tongue_end : Vector2=Vector2.ZERO
var global_tongue_end := Vector2.ZERO
var will_start_wc_again_next_hit := false
var retracting := false
@export var roar_dialogue : DialogicTimeline


func _physics_process(delta: float) -> void:
	match state:
		ROAR:
			if !roared:
				roared = true
				Screenshake.shake_camera(100.0)
				sprite.play()
				# TODO: ROAR SFX
				roar_rings.emitting = true
				Dialogic.start(roar_dialogue)
				await Dialogic.timeline_ended
				#await get_tree().create_timer(3.0).timeout
				roar_rings.emitting = false
				state = WALLCLIMB_ATTACK
				phase_change_timer.start(wc_phase_dur)
		WALLCLIMB_ATTACK:
			wc_charge_curr_sp = clampf(wc_charge_curr_sp + wc_charge_acc, 0.0, wc_charge_max)
			
			wall_checker.target_position = charge_dir * 101.0
			wall_checker.force_raycast_update()
			if wall_checker.get_collider():
				charge_dir = charge_dir.rotated(deg_to_rad(90.0))
				var t := create_tween()
				t.tween_property(sprite, "rotation_degrees", sprite.rotation_degrees + 90.0, 0.5).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)
			
			velocity = charge_dir * wc_charge_curr_sp * delta * speed_mult
		GRAPPLE_ATTACK:
			var rot := wrapf(sprite.global_rotation_degrees, 0, 360)
			if rot > 90 and rot < 270:
				sprite.flip_v = true
			else:
				sprite.flip_v = false
			
			
			
			if !started_g:
				started_g = true
				while state == GRAPPLE_ATTACK:
					var wall_dir : Vector2
					for i in [Vector2.LEFT, Vector2.RIGHT, Vector2.UP, Vector2.DOWN]:
						wall_checker.target_position = i * 175.0
						wall_checker.force_raycast_update()
						await get_tree().create_timer(0.1).timeout
						if wall_checker.get_collider():
							wall_dir = i
					#velocity = wall_dir * 1000.0 * delta
					#create_tween().tween_property(self, "velocity", Vector2.ZERO, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
					var t := create_tween().tween_property(self, "global_position", global_position + (-wall_dir * 300.0), 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_EXPO)
					await t.finished
					var player_angle := rad_to_deg(global_position.angle_to_point(player.global_position))
					var y := create_tween()
					y.tween_property(sprite, "rotation_degrees", player_angle - 180.0, 0.5).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
					
					wall_checker.target_position = global_position.direction_to(player.global_position) * 1_000_000
					wall_checker.force_raycast_update()
					
					var collision_point := wall_checker.get_collision_point()
					global_tongue_end = collision_point
					
					retracting = true
					
					y.tween_property(self, "tongue_end", tongue.to_local(collision_point), 0.75)
					y.tween_property(self, "global_position", collision_point, 1.0).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_IN)
					
					await y.finished
					retracting = false
					Screenshake.shake_camera(80.0)
					tongue_end = Vector2.ZERO
					speed_mult += 0.1
					print(speed_mult)
					if will_start_wc_again_next_hit:
						started_g = false
						state = WALLCLIMB_ATTACK
						var i := create_tween()
						i.tween_property(sprite, "rotation", 4.2, 0.5).set_trans(Tween.TRANS_BACK)
						sprite.rotation = 4.2
				
			if retracting and tongue_end != Vector2.ZERO:
				tongue_end = tongue.to_local(global_tongue_end)
				tongue.points[1] = tongue_end
			else:
				tongue.points[1] = Vector2.ZERO
		GET_HIT_BY_CHANDELIER:
			return
	move_and_slide()



func _on_phase_change_timer_timeout() -> void:
	match state:
		WALLCLIMB_ATTACK:
			state = GRAPPLE_ATTACK
			phase_change_timer.start(grapple_phase_time)
		GRAPPLE_ATTACK:
			will_start_wc_again_next_hit = true
