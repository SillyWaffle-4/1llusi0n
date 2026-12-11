extends CanvasLayer

@onready var dimmer: ColorRect = $Overlay/Dimmer
@onready var scanline: ColorRect = $Overlay/Scanline
@onready var glitch_band_a: ColorRect = $Overlay/GlitchBandA
@onready var glitch_band_b: ColorRect = $Overlay/GlitchBandB
@onready var status_label: Label = $Overlay/Status

var transitioning: bool = false
var fast_respawn: bool = false

func _ready() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS
	hide()

func change_to(scene_path: String) -> void:
	if transitioning:
		return
	transitioning = true
	get_tree().paused = false
	show()
	await _play_cover()
	var error := get_tree().change_scene_to_file(scene_path)
	if error == OK:
		await get_tree().scene_changed
	await _play_reveal()
	transitioning = false

func reload_current_scene() -> void:
	var scene := get_tree().current_scene
	if scene != null and not scene.scene_file_path.is_empty():
		await change_to(scene.scene_file_path)

func respawn_current_scene() -> void:
	var scene := get_tree().current_scene
	if transitioning or scene == null or scene.scene_file_path.is_empty():
		return
	Globals.skip_next_level_intro = true
	fast_respawn = true
	await change_to(scene.scene_file_path)
	fast_respawn = false

func _play_cover() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	scanline.size.x = viewport_size.x
	status_label.position.y = viewport_size.y - 75.0
	dimmer.color = Color(0.015, 0.035, 0.09, 0.0)
	scanline.position.y = -8.0
	scanline.modulate.a = 0.0
	glitch_band_a.position = Vector2(-260.0, viewport_size.y * 0.32)
	glitch_band_b.position = Vector2(viewport_size.x + 260.0, viewport_size.y * 0.68)
	glitch_band_a.modulate.a = 0.0
	glitch_band_b.modulate.a = 0.0
	status_label.modulate.a = 0.0
	status_label.visible = not fast_respawn
	status_label.text = "LOADING..."
	var tween := create_tween().set_parallel(true)
	var sweep_time := 0.16 if fast_respawn else 0.5
	var cover_time := 0.12 if fast_respawn else 0.32
	tween.tween_property(dimmer, "color", Color(0.015, 0.035, 0.09, 0.94), cover_time)
	tween.tween_property(scanline, "position:y", viewport_size.y + 8.0, sweep_time)
	tween.tween_property(scanline, "modulate:a", 0.9, 0.08 if fast_respawn else 0.08)
	tween.tween_property(glitch_band_a, "position:x", viewport_size.x + 80.0, 0.13 if fast_respawn else 0.26).set_delay(0.0 if fast_respawn else 0.06)
	tween.tween_property(glitch_band_a, "modulate:a", 0.85, 0.04).set_delay(0.06)
	tween.tween_property(glitch_band_a, "modulate:a", 0.0, 0.08 if fast_respawn else 0.12).set_delay(0.08 if fast_respawn else 0.22)
	tween.tween_property(glitch_band_b, "position:x", -280.0, 0.12 if fast_respawn else 0.24).set_delay(0.04 if fast_respawn else 0.18)
	tween.tween_property(glitch_band_b, "modulate:a", 0.8, 0.04).set_delay(0.04 if fast_respawn else 0.18)
	tween.tween_property(glitch_band_b, "modulate:a", 0.0, 0.08 if fast_respawn else 0.1).set_delay(0.12 if fast_respawn else 0.34)
	if not fast_respawn:
		tween.tween_property(status_label, "modulate:a", 1.0, 0.12).set_delay(0.12)
	await tween.finished

func _play_reveal() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	scanline.size.x = viewport_size.x
	status_label.position.y = viewport_size.y - 75.0
	scanline.position.y = -8.0
	scanline.modulate.a = 0.9
	status_label.modulate.a = 1.0
	status_label.visible = not fast_respawn
	var tween := create_tween().set_parallel(true)
	var reveal_time := 0.18 if fast_respawn else 0.42
	tween.tween_property(dimmer, "color:a", 0.0, reveal_time)
	tween.tween_property(scanline, "position:y", viewport_size.y + 8.0, reveal_time)
	tween.tween_property(scanline, "modulate:a", 0.0, 0.18 if fast_respawn else 0.35)
	if not fast_respawn:
		tween.tween_property(status_label, "modulate:a", 0.0, 0.24).set_delay(0.08)
	await tween.finished
	hide()
	status_label.visible = true
