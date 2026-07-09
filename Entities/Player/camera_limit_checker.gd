extends Node2D


@export var camera : PhantomCamera2D


@onready var room_rects : Array = get_tree().get_nodes_in_group("RoomRect")
@onready var player : Player = get_parent()


# TODO: Only call this as a signal callback! 
# We don't want to update every frame. Let's have a global signal when we use 
# a passage that resets this
# Override player control.
# trigger transition animation.
# when black, teleport player.
# undo transition animation.
# give controls back.
# Shaboom. DONEZO.


func _ready() -> void:
	Cutscene.update_camera_limits.connect(set_camera_limits)
	call_deferred("set_camera_limits")


func _process(_delta: float) -> void:
	set_camera_limits()


func set_camera_limits():
	#MapSystem.cant_open_map = false
	var first_rect_detected : RoomRect = null
	for i : RoomRect in room_rects:
		if i.rect.get_global_rect().has_point(player.global_position):
			i.is_inside = true
			if first_rect_detected:
				if i.rect.color.v < first_rect_detected.rect.color.v:
					first_rect_detected = i
			else:
				first_rect_detected = i
			var r := i.rect.get_global_rect()
			Audio.target_highpass = i.highpass
			Audio.target_lowpass = i.lowpass
			#if i.cant_open_map:
				#MapSystem.cant_open_map = true
			if i.constrain_camera:
				camera.limit_left = int(r.position.x)
				camera.limit_right = int(r.position.x + r.size.x)
				camera.limit_top = int(r.position.y)
				camera.limit_bottom = int(r.position.y + r.size.y)
			else:
				camera.limit_left = -1000000000
				camera.limit_right = 1000000000
				camera.limit_top = -1000000000
				camera.limit_bottom = 1000000000
		else:
			i.is_inside = false
	#camera.limit_left = -1000000000
	#camera.limit_right = 1000000000
	#camera.limit_top = -1000000000
	#camera.limit_bottom = 1000000000
