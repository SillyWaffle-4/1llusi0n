extends AnimatedSprite2D

@export var target_animations: Array[StringName] = [&"wall_jump", &"wall_cling"]
@export var target_frame: int = 0
@export var scale_multiplier: float = 1.5

var _default_scale: Vector2

func _ready() -> void:
	_default_scale = scale
	frame_changed.connect(_update_scale)
	animation_changed.connect(_update_scale)

func _update_scale() -> void:
	if animation in target_animations and frame == target_frame:
		scale = _default_scale * scale_multiplier
	else:
		scale = _default_scale
