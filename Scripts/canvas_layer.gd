extends CanvasLayer
 
@onready var label: Label = $Label
@onready var timer: Timer = $Timer2
@onready var popup_spawn_timer: Timer = $PopupSpawnTimer
@onready var jumpscare_1: TextureRect = $Jumpscare1
@onready var jumpscare_2: TextureRect = $Jumpscare2
@onready var jumpscare_3: TextureRect = $Jumpscare3
@onready var popup_1: TextureRect = $Popup1
@onready var popup_2: TextureRect = $Popup2
@onready var popup_3: TextureRect = $Popup3
@onready var popup_4: TextureRect = $Popup4
@onready var popup_5: TextureRect = $Popup5
@onready var pop_sfx: AudioStreamPlayer = $AudioStreamPlayer
@onready var jump_sfx: AudioStreamPlayer = $AudioStreamPlayer2


var jumpscare_reference = ""
var time_left: float = 11.0
var pulse_tween: Tween
 
var jumpscare_time = -10
var jumpscare_num = 1
var yes_popups = false
var popup_num = 0

var has_spawned = false
var level_intro_active: bool = true

var hackable = false
var hacked = false
var layout_peek_active: bool = false
var saved_canvas_visibility: Dictionary = {}
var popup_timer_was_running: bool = false
var popup_timer_remaining: float = 0.0
func _ready() -> void:
	Globals.sync_current_level()
	process_mode = Node.PROCESS_MODE_ALWAYS
	var skip_intro := Globals.skip_next_level_intro
	Globals.skip_next_level_intro = false
	get_tree().paused = not skip_intro
	if skip_intro:
		label.hide()
	else:
		label.show()
		label.text = "TRIAL %d" % Globals.current_level
		label.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_KEEP_SIZE)
		label.add_theme_font_size_override("font_size", 104)
		label.pivot_offset = label.size / 2.0
	if Globals.current_level >= 4:
		jumpscare_time = randi_range(2,10)
		jumpscare_num = randi_range(1,3)
	if Globals.current_level >= 7:
		yes_popups = true
	if Globals.current_level == 11:
		hackable = true
		
	add_to_group("p_signals")
	label.pivot_offset = label.size / 2.0
	jumpscare_1.hide()
	jumpscare_2.hide()
	jumpscare_3.hide()
	popup_1.hide()
	popup_2.hide()
	popup_3.hide()
	popup_4.hide()
	popup_5.hide()
	if not skip_intro:
		await get_tree().create_timer(1.0, true).timeout
	get_tree().paused = false
	level_intro_active = false
	if yes_popups:
		popup_spawn_timer.start()
	if Globals.consume_layout_hint():
		get_tree().call_group(
			"dialogue_system",
			"broadcast",
			"Hint: Press H to reveal the full level layout and hitboxes. 
			Press H again to return; the timer and movement pause so you can see the level fully."
		)
	label.text = "11:0"
	label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	label.offset_left = -74.0
	label.offset_top = 33.0
	label.offset_right = 74.0
	label.offset_bottom = 92.0
	label.add_theme_font_size_override("font_size", 76)
	label.pivot_offset = label.size / 2.0
 
func _all_popups() -> Array[TextureRect]:
	return [popup_1, popup_2, popup_3, popup_4, popup_5]

func spawn_random_popup() -> void:
	if layout_peek_active or not yes_popups:
		return
	var available_popups: Array[TextureRect] = []
	for popup in _all_popups():
		if not popup.visible:
			available_popups.append(popup)
	if available_popups.is_empty():
		return
	var popup: TextureRect = available_popups.pick_random() as TextureRect
	_randomize_popup_position(popup)
	pop_sfx.play()
	popup.show()
	

func _randomize_popup_position(popup: TextureRect) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var scaled_size := popup.size * popup.scale.abs()
	var position_min := Vector2(
		maxf(0.0, -popup.size.x * popup.scale.x),
		maxf(0.0, -popup.size.y * popup.scale.y)
	)
	var position_max := viewport_size - scaled_size + position_min
	position_max.x = maxf(position_min.x, position_max.x)
	position_max.y = maxf(position_min.y, position_max.y)
	popup.position = Vector2(
		randf_range(position_min.x, position_max.x),
		randf_range(position_min.y, position_max.y)
	)

func _on_popup_spawn_timer_timeout() -> void:
	spawn_random_popup()

func virus() -> void:
	if layout_peek_active:
		return
	for popup in _all_popups():
		popup.show()
		_randomize_popup_position(popup)

func _input(event: InputEvent) -> void:
	if level_intro_active:
		return
	if event is InputEventMouseButton and _handle_popup_click(event as InputEventMouseButton):
		get_viewport().set_input_as_handled()
		return
	if not (event is InputEventKey):
		return
	var key_event := event as InputEventKey
	if key_event.pressed and not key_event.echo and (key_event.keycode == KEY_H or key_event.physical_keycode == KEY_H):
		if hackable:
			get_tree().call_group("dialogue_system", "broadcast", "TROLL! YOU CAN'T USE IT RIGHT NOW!!!")
		else:
			_toggle_layout_peek()
		get_viewport().set_input_as_handled()

func _handle_popup_click(mouse_event: InputEventMouseButton) -> bool:
	if layout_peek_active or not mouse_event.pressed or mouse_event.button_index != MOUSE_BUTTON_LEFT:
		return false
	var ordered_popups := _all_popups()
	ordered_popups.reverse()
	for popup in ordered_popups:
		if not popup.visible:
			continue
		if popup == popup_4:
			var yes_no_button := popup.get_node_or_null("YesNoButton") as Control
			if yes_no_button and yes_no_button.get_global_rect().grow(10.0).has_point(mouse_event.position):
				virus()
				return true
		var close_button := popup.get_node_or_null("Button") as Control
		if close_button and close_button.get_global_rect().grow(12.0).has_point(mouse_event.position):
			popup.hide()
			return true
	return false

func _toggle_layout_peek() -> void:
	layout_peek_active = not layout_peek_active
	if layout_peek_active:
		saved_canvas_visibility.clear()
		popup_timer_was_running = popup_spawn_timer.time_left > 0.0
		popup_timer_remaining = popup_spawn_timer.time_left
		popup_spawn_timer.stop()
		_hide_everything_except_tilemap(get_parent())
		get_tree().paused = true
	else:
		for item in saved_canvas_visibility:
			if is_instance_valid(item):
				item.visible = saved_canvas_visibility[item]
		saved_canvas_visibility.clear()
		get_tree().paused = false
		if popup_timer_was_running:
			popup_spawn_timer.start(maxf(popup_timer_remaining, 0.01))
		popup_timer_was_running = false

func _hide_everything_except_tilemap(parent_node: Node, inside_tilemap: bool = false) -> void:
	for child in parent_node.get_children():
		var keep_visible := inside_tilemap or child is TileMapLayer
		if child is CanvasItem:
			saved_canvas_visibility[child] = child.visible
			if keep_visible:
				child.show()
			else:
				child.hide()
		_hide_everything_except_tilemap(child, keep_visible)

func _process(delta: float) -> void:
	if has_spawned or level_intro_active or layout_peek_active:
		return

	time_left = maxf(0.0, time_left - delta)
	if hackable and time_left < 1.0:
		hacked = true
	if hacked:
		label.text = "HACKED..."
		return
	var s: int = int(time_left)
	var tenths: int = int((time_left - s) * 10)
	label.text = "%02d:%d" % [s, tenths]
	
	if (time_left - 0.5) <= jumpscare_time and (time_left + 0.5) >= jumpscare_time:
		if jumpscare_num == 1:
			jump_sfx.play()
			jumpscare_1.show()
		elif jumpscare_num == 2:
			jump_sfx.play()
			jumpscare_2.show()
		elif jumpscare_num == 3:
			jump_sfx.play()
			jumpscare_3.show()
			
	else:
		jumpscare_1.hide()
		jumpscare_2.hide()
		jumpscare_3.hide()

	if time_left <= 0.0:
		has_spawned = true
		get_tree().call_group("player", "death")
		SceneTransition.respawn_current_scene()


func _on_timer_timeout() -> void:
	SceneTransition.respawn_current_scene()
