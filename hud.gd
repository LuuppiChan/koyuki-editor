extends Control

class_name Hud

@onready var main: Main = $".."


func visualise_nihas(nihas: Array[Dictionary]):
	for niha in nihas:
		var visualised: NihaData = preload("res://niha_data.tscn").instantiate()
		add_child(visualised)
		visualised.data = niha
		visualised.find_child("SpinBoxType").value = niha["type"]
		visualised.find_child("SpinBoxPosition").value = niha["position"]
		var viewport = get_viewport()
		var random_position = Vector2(randf_range(0, viewport.size.x), randf_range(0, viewport.size.y))
		visualised.get_window().position = random_position
