class_name WallDetector
extends Node2D

@onready var left_check: Area2D = $LeftCheck
@onready var right_check: Area2D = $RightCheck

var wall_direction := Vector2.RIGHT

func is_on_wall() -> bool:
	var player := get_parent()  # or however you reference the player node
	var left_collision = left_check.get_overlapping_bodies().filter(func(b): return b != player)
	var right_collision = right_check.get_overlapping_bodies().filter(func(b): return b != player)
	
	
	if left_collision.is_empty() and right_collision.is_empty():
		wall_direction = Vector2.ZERO
		return false
	else:
		if !left_collision.is_empty():
			wall_direction = Vector2.LEFT
		elif !right_collision.is_empty():
			wall_direction = Vector2.RIGHT
		return true
