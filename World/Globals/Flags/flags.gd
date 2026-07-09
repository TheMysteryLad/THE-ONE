extends Node

######################
####### INFO ########
######################

var actual_dialogue_on_screen := false
var mid_dialogue := false

######################
####### FLAGS ########
######################

# These will all be set as we play and periodically saved by the save manager
# as we progress.
# On loading the game, the save manager will set them all to be what they 
# were on the last save.
# When we need this data we'll read it FROM HERE--no need to check the save file manually!
# This will be more up to date anyway! :D

var player_respawn_pos : Vector2
var brenda_ticker := 0
var shady_ticker := 0
var kiosk_ticker := 0
var sir_hote_slump_ticker := 0
var saw_photo := false
var rung_doorbell := false
var entered_hote_ap_first_time := false
var dumpster_ticker := 0

var hote_mount_enc_ticker := 0
var hote_love_enc_ticker := 0

@export var FLUTTER_UNLOCKED := true
@export var DASH_UNLOCKED := false
@export var GRAPPLE_UNLOCKED := false
@export var WALLCLIMB_UNLOCKED := false


var alch_i_door_open := false


######################
## HELPER FUNCTIONS ##
######################

func _ready() -> void:
	Dialogic.timeline_started.connect(on_timeline_started)
	Dialogic.timeline_ended.connect(on_timeline_ended)
	var player = get_tree().get_first_node_in_group("Player")
	if !player_respawn_pos and player:
		player_respawn_pos = player.global_position


func on_timeline_started():
	actual_dialogue_on_screen = true
	mid_dialogue = true


func on_timeline_ended():
	actual_dialogue_on_screen = false
	await get_tree().create_timer(0.65).timeout
	mid_dialogue = false


func increment(name : String):
	self.set(name, self.get(name) + 1)
