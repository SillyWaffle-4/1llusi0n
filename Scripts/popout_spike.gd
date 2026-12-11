extends Area2D

@onready var timer: Timer = $Timer
@onready var spike_sprite: Sprite2D = $Sprite2D

var popped_out: bool = false
var stowed_position: Vector2
var resting_position: Vector2
var resting_scale: Vector2

func _ready() -> void:
	resting_position = spike_sprite.position
	resting_scale = spike_sprite.scale
	stowed_position = resting_position + Vector2(0, 18)
	spike_sprite.hide()

func _on_body_entered(body: CharacterBody2D) -> void:
	if not body.is_in_group("player"):
		return
	get_tree().call_group("player", "death")
	SceneTransition.respawn_current_scene()

func _on_timer_timeout() -> void:
	SceneTransition.respawn_current_scene()

func _on_pop_area_body_entered(body: Node2D) -> void:
	if popped_out or not body.is_in_group("player"):
		return
	popped_out = true
	spike_sprite.position = stowed_position
	spike_sprite.scale = resting_scale * 0.25
	spike_sprite.show()
	var pop_tween := create_tween().set_parallel(true)
	pop_tween.tween_property(spike_sprite, "position", resting_position, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_tween.tween_property(spike_sprite, "scale", resting_scale, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
