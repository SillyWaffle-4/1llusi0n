extends TextureRect

@onready var popup_1: TextureRect = $"."

func _ready() -> void:
	pass

func _process(delta: float) -> void:
	pass
func _on_button_pressed() -> void:
	popup_1.hide()
	
func _on_yes_no_button_pressed() -> void:
	get_tree().call_group("p_signals", "virus")
	
