extends Window

class_name NihaData

@onready var hud: Hud = $".."
var data: Dictionary = {}


func _on_close_requested() -> void:
	var data_index = hud.main.niha_marks.find(data)
	if data_index == -1:
		push_error("Data not found!")
		push_error(data)
		push_error(hud.main.niha_marks)
	else:
		hud.main.niha_marks.remove_at( data_index )
	queue_free()


func _on_spin_box_position_value_changed(value: float) -> void:
	data["position"] = value


func _on_spin_box_type_value_changed(value: float) -> void:
	data["type"] = value
