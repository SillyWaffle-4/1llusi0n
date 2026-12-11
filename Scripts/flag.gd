extends Node2D


@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var particles: CPUParticles2D = $CPUParticles2D

@export var level: int = 1
 
var won: bool = false
 
func _ready() -> void:
	pass
 
func _on_body_entered(body: CharacterBody2D) -> void:
	if won:
		return
	won = true
	particles.emitting = true
	get_tree().call_group("p_signals", "win")
	await get_tree().create_timer(0.2).timeout
	
	if Globals.current_level >= 11:
		SceneTransition.change_to("res://Scenes/ending_scene.tscn")
		return
	Globals.current_level += 1
	SceneTransition.change_to("res://Scenes/level_" + str(Globals.current_level) + ".tscn")
