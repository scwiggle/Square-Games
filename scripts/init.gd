extends Control


func _ready() -> void:
	get_tree().change_scene_to_file(SSCS.settings.path_to_menu)
