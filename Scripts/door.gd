extends Node2D

@onready var sprite: Sprite2D = $Sprite2D
@onready var solid_collision: CollisionShape2D = $SolidBody/CollisionShape2D

var unlocked: bool = false


func _on_unlock_area_body_entered(body: Node2D) -> void:
	if unlocked or not body.has_method("use_key"):
		return
	if not body.use_key():
		return

	unlocked = true
	sprite.texture = load("res://Assets/Art/door_2.png")
	solid_collision.set_deferred("disabled", true)
	$UnlockArea/CollisionShape2D.set_deferred("disabled", true)

	var open_tween := create_tween()
	open_tween.tween_property(sprite, "modulate:a", 0.0, 0.35)
	open_tween.tween_callback(queue_free)
