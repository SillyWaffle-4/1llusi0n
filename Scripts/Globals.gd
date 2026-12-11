extends Node2D

var current_level: int = 1
var deaths_by_level: Dictionary = {}
var levels_with_layout_hint: Dictionary = {}
var layout_hint_pending: bool = false
var skip_next_level_intro: bool = false

func sync_current_level() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var scene_name := scene.scene_file_path.get_file().get_basename()
	if scene_name.begins_with("level_"):
		var parsed_level := scene_name.trim_prefix("level_").to_int()
		if parsed_level > 0:
			current_level = parsed_level

func register_death(level: int) -> void:
	var count := int(deaths_by_level.get(level, 0)) + 1
	deaths_by_level[level] = count
	if level >= 6 and count >= 10 and not levels_with_layout_hint.has(level):
		levels_with_layout_hint[level] = true
		layout_hint_pending = true

func consume_layout_hint() -> bool:
	var should_show := layout_hint_pending
	layout_hint_pending = false
	return should_show
