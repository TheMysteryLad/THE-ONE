extends TextureRect

@onready var player : Player = get_tree().get_first_node_in_group("Player")
@onready var door_markers := get_tree().get_nodes_in_group("DoorMarker")

@export var map_room_rep : PackedScene
@export var player_room_rep : PackedScene
@export var room_outline : PackedScene
@export var door_rep : PackedScene
# TODO: Rooms are only added when the room has the "discovered" tag.
# 
# When exploring, add each room you travel to that's not already in the DiscoveredRooms to a "NewlyDiscoverdRooms" array. Or group?
# When saving the game, Map Updated! Add all rooms in NewlyDiscovered to Discovered. They will now show up on the map!
# For right now... we'll have the update be immediate. All rooms start out in an undiscovered state, in the same logic that checks the camera bounding we'll flip the rect's var to Discovered if we're in it.
#
#
@export var master_offset := Vector2(400.0, 100.0)
var zoom_speed := 0.001
var map_rooms := []
var map_room_outlines := []
var map_door_icons := []
var player_icon 

const MIN_ZOOM := 0.02
const MAX_ZOOM := 0.06

var downsize_factor := MAX_ZOOM

var is_zoomed := true
var mid_zoom_transition := false

func _ready() -> void:
	call_deferred("build_map")


func build_map(): 
	#printt(get_window().size / 2)
	
	var rooms = get_tree().get_nodes_in_group("RoomRect")
	for room_rect : RoomRect in rooms:
		var room = room_rect.rect.get_global_rect()
		# Draw room boxes.
		var downsized_size : Vector2 = room.size * downsize_factor
		var downsized_pos : Vector2 = room.position * downsize_factor
		var new_rect := map_room_rep.instantiate()
		add_child(new_rect)
		new_rect.size = downsized_size
		new_rect.position = downsized_pos + master_offset
		map_rooms.append(new_rect)
		# Draw room outlines.
		var new_outline : Line2D = room_outline.instantiate()
		add_child(new_outline)
		new_outline.points = PackedVector2Array([
			new_rect.position,
			new_rect.position + Vector2(new_rect.size.x, 0.0),
			new_rect.position + new_rect.size,
			new_rect.position + Vector2(0.0, new_rect.size.y),
			new_rect.position
		])
		map_room_outlines.append(new_outline)
		
		
		for dm : ColorRect in door_markers:
			if dm.get_global_rect().intersects(room):
				room_rect.connected_door_markers.append(dm)
		if !room_rect.discovered:
			new_rect.hide()
			new_outline.hide()
	
	# Now, back up and handle doors! They now contain all the info needed.
	for dm : ColorRect in door_markers:
		var door_icon : TextureRect = door_rep.instantiate()
		add_child(door_icon)
		var downsized_size : Vector2 = dm.size * downsize_factor
		var downsized_pos : Vector2 = dm.global_position * downsize_factor
		door_icon.size = downsized_size
		door_icon.position = downsized_pos + master_offset
		map_door_icons.append(door_icon)


func update_map():
	if map_rooms.size() == 0:
		return
	for i : int in door_markers.size():
		var dm = door_markers[i]
		var door_icon = map_door_icons[i]
		var downsized_size : Vector2 = dm.size * downsize_factor
		var downsized_pos : Vector2 = (dm.global_position) * downsize_factor
		door_icon.size = downsized_size
		door_icon.position = downsized_pos + master_offset
		door_icon.hide()
	
	var rooms = get_tree().get_nodes_in_group("RoomRect")
	for i : int in rooms.size():
		var room_rect : RoomRect = rooms[i]
		var room := room_rect.rect.get_global_rect()
		var downsized_size : Vector2 = room.size * downsize_factor
		var downsized_pos : Vector2 = (room.position) * downsize_factor
		var new_rect = map_rooms[i]
		new_rect.size = downsized_size
		new_rect.position = downsized_pos + master_offset
		var new_outline : Line2D = map_room_outlines[i]
		new_outline.points = PackedVector2Array([
			new_rect.position,
			new_rect.position + Vector2(new_rect.size.x, 0.0),
			new_rect.position + new_rect.size,
			new_rect.position + Vector2(0.0, new_rect.size.y),
			new_rect.position
		])
		if !room_rect.discovered:
			new_rect.hide()
			new_outline.hide()
		else:
			new_rect.show()
			new_outline.show()
			var cdm := room_rect.connected_door_markers
			for dm in cdm:
				var group_index = door_markers.find(dm)
				var map_door_icon = map_door_icons[group_index]
				map_door_icon.hide()

			
func update_player_map_position():
	if map_rooms.size() == 0:
		return
	if !player_icon:
		player_icon = player_room_rep.instantiate()
		add_child(player_icon)
	player_icon.position = (player.global_position * downsize_factor) + master_offset
	
	var center = get_viewport_rect().get_center()
	var player_pos = player_icon.position
	var vect_to_center = center - player_pos
	
	position = vect_to_center
	#pivot_offset = Vector2(0.5, 0.5)

func _process(delta: float) -> void:
	#if !MapSystem.map_open:
	#	return
	
	if Input.is_action_just_pressed("jump") and !mid_zoom_transition:
		if !is_zoomed:
			mid_zoom_transition = true
			var t := create_tween()
			t.tween_property(self, "downsize_factor", MAX_ZOOM, 0.5).set_trans(Tween.TRANS_BACK)
			await t.finished
			is_zoomed = true
			mid_zoom_transition = false
		else:
			mid_zoom_transition = true
			var t := create_tween()
			t.tween_property(self, "downsize_factor", MIN_ZOOM, 0.5).set_trans(Tween.TRANS_BACK)
			await t.finished
			is_zoomed = false
			mid_zoom_transition = false
	update_map()
	var x := Input.get_axis("ui_left", "ui_right")
	var y := Input.get_axis("ui_up", "ui_down")
	var movement := Vector2(-x, -y) * 250.0 * delta
	position += movement
	pivot_offset -= movement
	
	update_player_map_position()
