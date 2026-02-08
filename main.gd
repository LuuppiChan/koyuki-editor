extends Node2D

class_name Main

enum NihaType {
	Ni,
	Ha,
	Haa,
}

@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var video_stream_player_song: VideoStreamPlayer = $VideoStreamPlayerSong
@onready var file_dialog: FileDialog = $FileDialog
@onready var countdown_label: Label = $CountdownLabel
@onready var hud: Hud = $Hud

var ni: AudioStreamWAV
var ha: AudioStreamWAV
var haa: AudioStreamWAV

var number: float = 3:
	set(v):
		number = v
		number_changed.emit()
	get:
		return number
signal number_changed
var threads: Array[Thread] = []
var niha_marks: Array[Dictionary] = []


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	ni = AudioStreamWAV.load_from_file("res://assets/Koyuki-audio/Ni.wav")
	ha = AudioStreamWAV.load_from_file("res://assets/Koyuki-audio/Ha.wav")
	haa = AudioStreamWAV.load_from_file("res://assets/Koyuki-audio/Haa.wav")
	file_dialog.file_selected.connect(on_video_load)
	number_changed.connect(change_countdown)


func change_countdown():
	countdown_label.text = "Countdown: %s" % snapped(number, 0.1)
	countdown_label.visible = not is_zero_approx(number)


func on_video_load(media: String):
	print(media)
	
	video_stream_player_song.stream = load(media)
	var tween = create_tween()
	number = 3
	tween.tween_property(self, "number", 0.0, 3)
	tween.tween_callback(video_stream_player_song.play)
	#video_stream_player_song.play()


func create_niha(type: NihaType, niha_position = null):
	for child in hud.get_children():
		hud.remove_child(child)
	hud.hide()
	mark_niha(type)
	var texture: String = "res://assets/koyuki.png"
	var viewport = get_viewport()
	var sprite_position = Vector2(randf_range(0, viewport.size.x), randf_range(0, viewport.size.y))
	if niha_position != null:
		sprite_position = niha_position
	var sound: AudioStreamWAV = null
	var offset = 0.0
	var delete_delay = 0.0
	match type:
		NihaType.Ni:
			sound = ni
			delete_delay = 0.18 * 2
			offset = 0.0
		NihaType.Ha:
			sound = ha
			delete_delay = 0.2 * 2
			offset = 0.0
		NihaType.Haa:
			sound = haa
			delete_delay = 0.5 * 2
			offset = 0.0
		_:
			printerr("Invalid sound selected! Returning early...")
			return
	
	var playback: AudioStreamPlaybackPolyphonic = audio_stream_player.get_stream_playback()
	playback.play_stream(sound, offset)
	
	create_visual(texture, delete_delay, sprite_position)


func create_visual(texture: String, delete_delay: float, sprite_position: Vector2):
	var sprite = Sprite2D.new()
	add_child(sprite)
	sprite.texture = load(texture)
	sprite.scale *= randf_range(0.1, 0.4)
	sprite.global_position = sprite_position
	var size_tween = create_tween()
	size_tween.tween_property(sprite, "scale", sprite.scale * 1.2, delete_delay)
	
	var tween = create_tween()
	tween.tween_property(sprite, "self_modulate", Color(sprite.self_modulate, 0), delete_delay)
	tween.tween_callback(sprite.queue_free)


func mark_niha(type: NihaType, position_offset=0.0):
	niha_marks.append(
		{
			"position": video_stream_player_song.stream_position + position_offset,
			"type": type,
		}
	)


func _input(event: InputEvent) -> void:
	if event.is_action_pressed("ni"):
		create_niha(NihaType.Ni)
	elif event.is_action_pressed("ha"):
		create_niha(NihaType.Ha)
	elif event.is_action_pressed("haa"):
		create_niha(NihaType.Haa)
	elif event.is_action_pressed("open"):
		file_dialog.popup_centered()
	elif event.is_action_pressed("pause") and video_stream_player_song.stream != null:
			video_stream_player_song.paused = not video_stream_player_song.paused
	elif event.is_action_pressed("seek_back") and video_stream_player_song.stream != null:
		video_stream_player_song.stream_position -= 10
	elif event.is_action_pressed("seek_forward") and video_stream_player_song.stream != null:
		video_stream_player_song.stream_position += 10
	elif event.is_action_pressed("escape"):
		video_stream_player_song.stream = null
	elif event.is_action_pressed("mouse_primary"):
		create_niha(NihaType.Ha, get_viewport().get_mouse_position())
	elif event.is_action_pressed("mouse_secondary"):
		create_niha(NihaType.Ni, get_viewport().get_mouse_position())
	elif event.is_action_pressed("mouse_third"):
		create_niha(NihaType.Haa, get_viewport().get_mouse_position())
	elif event.is_action_pressed("show_hud"):
		hud.visible = not hud.visible
		if hud.visible:
			hud.visualise_nihas(niha_marks)
		else:
			for child in hud.get_children():
				hud.remove_child(child)
	elif event.is_action_pressed("clear_nihas"):
		niha_marks.clear()
		for child in hud.get_children():
			hud.remove_child(child)
	elif event.is_action_pressed("replay_recording"):
		#video_stream_player_song.stream_position = 0
		pass
