extends Control

@onready var message_label: Label = $Broadcast/Message
@onready var hide_timer: Timer = $HideTimer

func _ready() -> void:
	add_to_group("dialogue_system")
	hide()

func broadcast(message: String) -> void:
	message_label.text = message
	show()
	hide_timer.start(3.0)

func _on_hide_timer_timeout() -> void:
	hide()
