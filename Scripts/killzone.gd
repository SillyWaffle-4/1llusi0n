extends Area2D

@onready var timer: Timer = $Timer

func _on_body_entered(body: CharacterBody2D) -> void:
	if not body.is_in_group("player"):
		return
	get_tree().call_group("player", "death")
	SceneTransition.respawn_current_scene()

func _on_timer_timeout() -> void:
	SceneTransition.respawn_current_scene()
