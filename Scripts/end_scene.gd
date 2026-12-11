extends Control

func _ready() -> void:
	get_tree().paused = false

func _on_menu_button_pressed() -> void:
	Globals.current_level = 1
	SceneTransition.change_to("res://Scenes/credits.tscn")
