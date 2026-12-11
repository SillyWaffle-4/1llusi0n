extends Control

const SPLASH_TEXT: Array[String] = [
	"Look up… IT’S A GIANT BANANA FALLING FROM THE SKY!",
	"Did you know that one of the devs nicknames is eleven? (not kidding)",
	"You’re the world’s only hope!",
	"VIBE CODING SUX",
	"Try not to ragequit! :D",
	"BOO",
	"Don’t worry you’ll be fine",
	"TECHNOBLADE NEVER DIES",
]

@onready var splash_label: Label = $SplashText

func _ready() -> void:
	splash_label.text = SPLASH_TEXT.pick_random()

func _on_button_pressed() -> void:
	Globals.current_level = 1
	SceneTransition.change_to("res://Scenes/level_1.tscn")
	

func _on_button_2_pressed() -> void:
	#get_tree().change_scene_to_file("res://Scenes/settings.tscn")
	pass
