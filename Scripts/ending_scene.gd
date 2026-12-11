extends Node2D

@onready var artwork: Control = $CanvasLayer/Artwork
@onready var first_frame: TextureRect = $CanvasLayer/Artwork/Frame1

func _ready() -> void:
	get_tree().paused = false
	get_viewport().size_changed.connect(_fit_artwork)
	_fit_artwork()

func _fit_artwork() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var texture_size := first_frame.texture.get_size()
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return
	var scale_factor := minf(viewport_size.x / texture_size.x, viewport_size.y / texture_size.y)
	artwork.position = Vector2.ZERO
	artwork.size = texture_size * scale_factor
	artwork.position = (viewport_size - artwork.size) * 0.5

func _on_animation_player_animation_finished(animation_name: StringName) -> void:
	if animation_name != &"ending_scene":
		return
	Globals.current_level = 1
	SceneTransition.change_to("res://Scenes/end_scene.tscn")
