extends AnimatedSprite2D
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D

@onready var tongue: Line2D = $Tongue
@onready var tongue_pos := tongue.points[1]
@export var num_points := 60.0
@export var slack_rope_curve : Curve
@export var curve_magnitude := 30.0
var slack_in_line := true
var speed := 5200.0
@onready var tongue_base := tongue.points[0]


func _ready() -> void:
	for i in num_points:
		tongue.add_point(Vector2.ZERO)
	for i in tongue.points.size():
		tongue.points[i].x = slack_rope_curve.sample(float(i) / num_points) * curve_magnitude
		tongue.points[i].y = tongue.points[0].y
	do_the_thing()


func do_the_thing():
	cpu_particles_2d.restart()
	
	await get_tree().create_timer(0.3).timeout
	var t := create_tween()
	t.tween_property(self, "tongue_pos", tongue_pos + (Vector2.UP * 1000), 0.3)
	t.tween_property(self, "curve_magnitude", 0.0, 0.4)
	t.tween_property(self, "global_position", self.global_position + (Vector2.UP * 1000), 0.75).set_trans(Tween.TRANS_EXPO)
	await t.finished
	hide()

func _process(_delta: float) -> void:
	update_points()


func update_points():
	for j in num_points:
		var i = int(j)
		if slack_in_line:
			tongue.points[i].x = slack_rope_curve.sample(float(i) / num_points) * curve_magnitude
		tongue.points[i].y = lerpf(tongue_base.y, tongue_pos.y, float(i)/num_points)
