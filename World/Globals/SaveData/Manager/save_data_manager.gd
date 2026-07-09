extends Node

const SAVE_PATH := "user://saved_game.tres"
var save_data : SaveData = null
@export var load_old_data := false

var player : Player 


func _ready() -> void:
	if OS.has_feature("Web"):
		print("can't save on web! returning...")
	if ResourceLoader.exists(SAVE_PATH):
		print("save file exists!")
		save_data = ResourceLoader.load(SAVE_PATH, "", ResourceLoader.CACHE_MODE_IGNORE)
		if !load_old_data:
			Flags.brenda_ticker = 0
			
			return
		# LOAD OUR DATA HERE!
		# tickers, abilities, etc.
		load_game()
	else:
		print("save file doesn't exist! Creating... (user://saved_game.tres)")
		save_data = SaveData.new()


func save():
	if OS.has_feature("Web"):
		print("can't save on web! returning...")
		return
	print("Saving...")
	
	# SAVE OUR DATA HERE!
	
	save_data.player_respawn_pos = Flags.player_respawn_pos
	
	Flags.brenda_ticker = save_data.brenda_ticker
	
	var error := ResourceSaver.save(save_data, SAVE_PATH)
	if error != OK:
		print("Error attempting to save Resource! Error code: "+str(error))


func load_game():
	if OS.has_feature("Web"):
		print("can't load game on web! returning...")
	player = get_tree().get_first_node_in_group("Player")
	
	if save_data.player_respawn_pos:
		Flags.player_respawn_pos = save_data.player_respawn_pos
		player.global_position = save_data.player_respawn_pos
	Flags.brenda_ticker = save_data.brenda_ticker


func delete_old_save():
	if ResourceLoader.exists(SAVE_PATH):
		print("save file exists! deleting it...!")
		# TODO: Get the old save file and delete it. Then, in the main menu, call this when New Game is pressed..
		# Erase all flags, etc.
