extends Area2D

@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var ding_sfx: AudioStreamPlayer = $AudioStreamPlayer3

var collected: bool = false


func _ready() -> void:
	var bob := create_tween().set_loops()
	bob.tween_property($Sprite2D, "position:y", -5.0, 0.6).set_trans(Tween.TRANS_SINE)
	bob.tween_property($Sprite2D, "position:y", 5.0, 0.6).set_trans(Tween.TRANS_SINE)


func _on_body_entered(body: Node2D) -> void:
	if collected or not body.has_method("collect_key"):
		return

	collected = true
	ding_sfx.play()
	body.collect_key()
	collision_shape.set_deferred("disabled", true)
	queue_free()
