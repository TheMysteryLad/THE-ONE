extends Node



@export var NOISE_SHAKE_SPEED := 5.0
@export var NOISE_SHAKE_STRENGTH := 80.0
@export var SHAKE_DECAY_RATE := 5.0

@onready var rand := RandomNumberGenerator.new()
@onready var noise := FastNoiseLite.new()

var noise_i := 0.0
var shake_strength := 0.0
var camera_ref : Camera2D = null

func _ready():
	rand.randomize()
	noise.seed = rand.randi()
	noise.frequency = 2


func shake_camera(power := NOISE_SHAKE_STRENGTH):
	camera_ref = get_viewport().get_camera_2d()
	shake_strength = power


func _process(delta):
	if camera_ref == null:
		return
	shake_strength = lerp(shake_strength, 0.0, SHAKE_DECAY_RATE * delta)
	camera_ref.offset = get_noise_offset(delta)


func get_noise_offset(delta):
	noise_i += delta * NOISE_SHAKE_SPEED
	return Vector2(
		noise.get_noise_2d(1, noise_i) * shake_strength,
		noise.get_noise_2d(100, noise_i) * shake_strength
	)
