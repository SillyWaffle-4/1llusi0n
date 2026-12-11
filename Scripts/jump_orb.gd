extends Area2D
 
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var respawn_timer: Timer = $Timer
@onready var ding_sfx: AudioStreamPlayer = $AudioStreamPlayer3
 
 
func _ready() -> void:
	pass
 
func _on_body_entered(body: Node2D) -> void:
	get_tree().call_group("p_signals", "jump_orb")
	ding_sfx.play()
	visible = false
	collision_shape.set_deferred("disabled", true)
	respawn_timer.start()
