extends CanvasLayer

const GLITCH_SHADER: Shader = preload("res://Assets/Shaders/glitch_hue.gdshader")
const BLOB_TEXTURES: Array[Texture2D] = [
	preload("res://Assets/Art/Glitched/smallglitchblob_1 1.png"),
	preload("res://Assets/Art/Glitched/smallglitchblob_2 1.png"),
]
const SCREEN_TEXTURES: Array[Texture2D] = [
	preload("res://Assets/Art/Glitched/glitch_screen_1 1.png"),
	preload("res://Assets/Art/Glitched/glitch_screen_2 1.png"),
]

const BLOB_COUNT: int = 4
const SCREEN_FRAGMENT_COUNT: int = 1
const GLITCH_HUES := Vector2(0.29, 0.79) # green through cyan and blue to purple

var glitch_sprites: Array[Sprite2D] = []
var glitch_materials: Array[ShaderMaterial] = []
var effect_time: float = 0.0
var next_glitch_in: float = 0.0
var last_viewport_size: Vector2 = Vector2.ZERO


func _ready() -> void:
	randomize()
	layer = 10
	for i in range(BLOB_COUNT):
		_add_glitch_sprite(BLOB_TEXTURES, i)
	for i in range(SCREEN_FRAGMENT_COUNT):
		_add_glitch_sprite(SCREEN_TEXTURES, BLOB_COUNT + i)
	_randomize_glitch_sprites(true)
	last_viewport_size = get_viewport().get_visible_rect().size


func _process(delta: float) -> void:
	effect_time += delta
	var viewport_size := get_viewport().get_visible_rect().size
	if viewport_size != last_viewport_size:
		last_viewport_size = viewport_size
		_randomize_glitch_sprites(true)
	for i in range(glitch_sprites.size()):
		var hue_wave := (sin(effect_time * 0.8 + float(i) * 0.83) + 1.0) * 0.5
		glitch_materials[i].set_shader_parameter(
			"hue_shift", lerpf(GLITCH_HUES.x, GLITCH_HUES.y, hue_wave)
		)

	next_glitch_in -= delta
	if next_glitch_in <= 0.0:
		_randomize_glitch_sprites(false)
		next_glitch_in = randf_range(0.16, 0.36)


func _add_glitch_sprite(texture_options: Array[Texture2D], index: int) -> void:
	var fragment := Sprite2D.new()
	fragment.texture = texture_options[randi_range(0, texture_options.size() - 1)]
	fragment.centered = true
	fragment.z_index = index
	fragment.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	add_child(fragment)

	var material := ShaderMaterial.new()
	material.shader = GLITCH_SHADER
	fragment.material = material
	glitch_sprites.append(fragment)
	glitch_materials.append(material)


func _randomize_glitch_sprites(force_all: bool) -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	for i in range(glitch_sprites.size()):
		if not force_all and randf() > 0.32:
			continue

		var fragment := glitch_sprites[i]
		var is_screen_fragment := i >= BLOB_COUNT
		var base_texture: Texture2D
		if is_screen_fragment:
			base_texture = SCREEN_TEXTURES[randi_range(0, SCREEN_TEXTURES.size() - 1)]
			fragment.scale = Vector2(
				randf_range(viewport_size.x / 400.0 * 0.65, viewport_size.x / 400.0 * 1.15),
				randf_range(viewport_size.y / 250.0 * 0.35, viewport_size.y / 250.0 * 0.9)
			)
		else:
			base_texture = BLOB_TEXTURES[randi_range(0, BLOB_TEXTURES.size() - 1)]
			var blob_size := randf_range(0.5, 1.35)
			fragment.scale = Vector2(blob_size, blob_size * randf_range(0.55, 1.4))

		fragment.texture = base_texture
		fragment.position = Vector2(
			randf_range(-viewport_size.x * 0.08, viewport_size.x * 1.08),
			randf_range(-viewport_size.y * 0.08, viewport_size.y * 1.08)
		)
		fragment.flip_h = randf() < 0.5
		fragment.flip_v = randf() < 0.35
		fragment.rotation = randf_range(-0.12, 0.12)
		fragment.modulate.a = randf_range(0.19, 0.45)
