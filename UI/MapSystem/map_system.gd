extends CanvasLayer


@onready var blur_bg: ColorRect = $BlurBG
@onready var dark_bg: ColorRect = $DarkBG
@onready var player : Player = get_tree().get_first_node_in_group("Player")
@onready var map_builder: TextureRect = $MapBuilder

@onready var dark_bg_color : Color = dark_bg.color

var map_open := false
var blur_amount := 0.0
var cant_open_map := false


func _ready() -> void:
	blur_bg.show()
	dark_bg.show()
	blur_bg.material.set_shader_parameter("blur_amount", 0.0)
	dark_bg.modulate.a = 0.0


func _process(delta: float) -> void:
	var lerp_speed := 10.0
	if Input.is_action_pressed("open_map") and !cant_open_map:# and player.velocity == Vector2.ZERO:
		blur_amount = lerp(blur_amount, 3.5, lerp_speed * delta)
		dark_bg.modulate = lerp(dark_bg.modulate, dark_bg_color, lerp_speed * delta)
		map_builder.show()
		map_open = true
	else:
		blur_amount = lerp(blur_amount, 0.0, lerp_speed * delta)
		dark_bg.modulate = lerp(dark_bg.modulate, Color.TRANSPARENT, lerp_speed * delta)
		map_builder.hide()
		map_open = false
	
	blur_bg.material.set_shader_parameter("blur_amount", blur_amount)
