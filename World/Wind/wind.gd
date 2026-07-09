extends Node2D

@export var current_room_rect : RoomRect
@export var direction := Vector2.LEFT
@export var strength := 105.0
var winding := false
@onready var wind: Sprite2D = $Parallax2D/Wind
@onready var parallax_2d: Parallax2D = $Parallax2D


func _ready() -> void:
	wind.modulate.a = 0.0


func _physics_process(_delta: float) -> void:
	var player : Player = get_tree().get_first_node_in_group("Player")
	if !player:
		return
	if winding:
		if player.is_on_floor():
			player.knockback =  direction * strength / 4
		else:
			player.knockback = direction * strength


func _on_wind_timer_timeout() -> void:
	if !current_room_rect.is_inside:
		winding = false
		wind.modulate.a = 0.0
		return
	var t := create_tween()
	if winding:
		winding = !winding
		t.tween_property(wind, "modulate", Color.TRANSPARENT, 1.0).set_trans(Tween.TRANS_CIRC)
		await t.finished
		direction.x = direction.x * -1.0
		parallax_2d.autoscroll.x = parallax_2d.autoscroll.x * -1.0
	else:
		t.tween_property(wind, "modulate", Color.WHITE, 1.0).set_trans(Tween.TRANS_CIRC)
		await t.finished
		winding = !winding
