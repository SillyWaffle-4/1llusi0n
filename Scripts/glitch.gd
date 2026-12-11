extends AudioStreamPlayer

@onready var glitch: AudioStreamPlayer = $"."

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	if Globals.current_level >= 8:
		glitch.play()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
