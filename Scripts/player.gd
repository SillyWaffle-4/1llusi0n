extends CharacterBody2D

const SPEED = 180.0
const JUMP_VELOCITY = -360.0
const LERP_FACTOR = 0.2

const MAX_EXTRA_JUMPS = 0

const MAX_DASHES = 1
const DASH_SPEED = 580.0
const DASH_TIME = 0.15
const DASH_GRAVITY = 100

const JUMP_BUFFER_TIME = 0.15
const COYOTE_TIME = 0.2

const GRAVITY_WALL = 900
const WALL_JUMP_VELOCITY = -264.0
const WALL_JUMP_PUSH_FORCE = 280.0

var wall_contact_coyote: float = 0.0
const WALL_CONTACT_COYOTE_TIME: float = 0.48

var wall_jump_lock: float = 0.0
const WALL_JUMP_LOCK_TIME: float = 0.15

var look_dir_x: int = 1
var last_wall_normal: Vector2 = Vector2.ZERO
var jumps = MAX_EXTRA_JUMPS
var dashes = MAX_DASHES
var dash_timer: float = 0.0
var jump_buffer_timer: float = 0.0
var coyote_timer: float = 0.0
var scale_tween: Tween
var is_stretched: bool = false
var is_anchored_bottom: bool = false
var was_on_floor: bool = false
var has_key: bool = false
var is_dead: bool = false
var base_scale_x: float = 1.0
var base_scale_y: float = 1.0
var orig_offset_y: float = 0.0
var orig_pos_y: float = 0.0

var invert_controls = false

@onready var nearsight: TextureRect = $Nearsight
@onready var anim_sprite_2d: AnimatedSprite2D = $AnimatedSprite2D
@onready var cpu_particles_2d: CPUParticles2D = $CPUParticles2D
@onready var held_key: Sprite2D = $HeldKey

func _ready() -> void:
	if Globals.current_level >= 10:
		invert_controls = true
	anim_sprite_2d.play("default")
	if Globals.current_level >= 6:
		nearsight.show()
	else:
		nearsight.hide()
	add_to_group("p_signals")
	add_to_group("player")
	base_scale_x = anim_sprite_2d.scale.x
	base_scale_y = anim_sprite_2d.scale.y
	orig_offset_y = anim_sprite_2d.offset.y
	orig_pos_y = anim_sprite_2d.position.y
	held_key.hide()
	
	dashes = 0

func death() -> void:
	if is_dead:
		return
	is_dead = true
	Globals.register_death(Globals.current_level)
	cpu_particles_2d.emitting = true
	anim_sprite_2d.visible = false
	set_physics_process(false)

func dash() -> void:
	dashes += 1

func jump_orb() -> void:
	jumps += 1

func collect_key() -> void:
	has_key = true
	held_key.show()

func use_key() -> bool:
	if not has_key:
		return false
	has_key = false
	held_key.hide()
	return true

func _physics_process(delta: float) -> void:
	wall_contact_coyote -= delta
	wall_jump_lock -= delta
	dash_timer -= delta
	jump_buffer_timer -= delta
	coyote_timer -= delta
	
	if velocity.y >= 100:
		anim_sprite_2d.play("fall")
	
	if Input.is_action_just_pressed("R"):
		SceneTransition.reload_current_scene()

	var jump_action = "S" if invert_controls else "W"
	if Input.is_action_just_pressed(jump_action):
		jump_buffer_timer = JUMP_BUFFER_TIME

	if is_on_floor():
		jumps = MAX_EXTRA_JUMPS
		last_wall_normal = Vector2.ZERO
		coyote_timer = COYOTE_TIME
		dashes = 0

	if Input.is_action_just_pressed("S") and dashes > 0 and dash_timer <= 0:
		dashes -= 1
		anim_sprite_2d.play("dash")
		dash_timer = DASH_TIME
		velocity.y = DASH_GRAVITY
		velocity.x = look_dir_x * DASH_SPEED

	if not is_on_floor() and dash_timer <= 0:
		if wall_jump_lock <= 0:
			velocity += get_gravity() * delta

	var current_speed = SPEED
	var direction := Input.get_axis("A", "D")
	if invert_controls:
		direction = -direction

	if dash_timer <= 0 and wall_jump_lock <= 0:
		var target_x = direction * current_speed
		velocity.x = lerp(velocity.x, target_x, LERP_FACTOR)

	if direction != 0:
		look_dir_x = sign(direction)
		if is_on_floor():
			anim_sprite_2d.play("walking")
		anim_sprite_2d.flip_h = direction < 0
	elif is_on_floor():
		anim_sprite_2d.play("default")

	if not is_on_floor() and is_on_wall():
		wall_contact_coyote = WALL_CONTACT_COYOTE_TIME
		velocity.y = min(velocity.y, GRAVITY_WALL)
		if direction != 0:
			anim_sprite_2d.play("wall_cling")
	else:
		anim_sprite_2d.rotation_degrees = 0

	if jump_buffer_timer > 0:
		if is_on_floor() or coyote_timer > 0.0:
			velocity.y = JUMP_VELOCITY
			anim_sprite_2d.play("jump")
			expand_upward(1.1, 0.15)
			jump_buffer_timer = 0.0
			coyote_timer = 0.0
			dash_timer = 0.0
		elif jumps > 0:
			velocity.y = JUMP_VELOCITY
			jumps -= 1
			anim_sprite_2d.play("jump")
			expand_upward(1.1, 0.15)
			jump_buffer_timer = 0.0
			dash_timer = 0.0
		elif wall_contact_coyote > 0.0 and get_wall_normal() != last_wall_normal:
			anim_sprite_2d.play("wall_jump")
			velocity.y = WALL_JUMP_VELOCITY
			velocity.x = get_wall_normal().x * WALL_JUMP_PUSH_FORCE
			last_wall_normal = get_wall_normal()
			wall_jump_lock = WALL_JUMP_LOCK_TIME
			wall_contact_coyote = 0.0
			jump_buffer_timer = 0.0
			dash_timer = 0.0
			expand_upward(1.15, 0.1)

	was_on_floor = is_on_floor()
	move_and_slide()

	if not was_on_floor and is_on_floor():
		land_squish(0.9, 1.35, 0.2)
	elif is_stretched and velocity.y >= 0.0:
		retract_upward(0.12)

func anchor_bottom() -> void:
	if anim_sprite_2d.centered and not is_anchored_bottom:
		var current_tex: Texture2D = anim_sprite_2d.sprite_frames.get_frame_texture(
			anim_sprite_2d.animation,
			anim_sprite_2d.frame
		)
		var half_h: float = current_tex.get_height() / 2.0
		anim_sprite_2d.offset.y = orig_offset_y - half_h
		anim_sprite_2d.position.y = orig_pos_y + half_h * base_scale_y
		is_anchored_bottom = true

func reset_anchor() -> void:
	anim_sprite_2d.offset.y = orig_offset_y
	anim_sprite_2d.position.y = orig_pos_y
	is_anchored_bottom = false

func expand_upward(multiplier_y: float, duration: float) -> void:
	is_stretched = true
	anchor_bottom()

	if scale_tween and scale_tween.is_valid():
		scale_tween.kill()

	scale_tween = create_tween()
	scale_tween.set_trans(Tween.TRANS_LINEAR)
	scale_tween.tween_property(
		anim_sprite_2d,
		"scale",
		Vector2(base_scale_x, base_scale_y * multiplier_y),
		duration
	)

func retract_upward(duration: float) -> void:
	is_stretched = false
	if scale_tween and scale_tween.is_valid():
		scale_tween.kill()

	scale_tween = create_tween()
	scale_tween.set_trans(Tween.TRANS_LINEAR)
	scale_tween.tween_property(
		anim_sprite_2d,
		"scale",
		Vector2(base_scale_x, base_scale_y),
		duration
	)
	scale_tween.finished.connect(reset_anchor)

func land_squish(multiplier_y: float, multiplier_x: float, duration: float) -> void:
	is_stretched = false
	anchor_bottom()

	if scale_tween and scale_tween.is_valid():
		scale_tween.kill()

	var down_time: float = duration * 0.35
	var up_time: float = duration * 0.65

	scale_tween = create_tween()
	scale_tween.set_trans(Tween.TRANS_LINEAR)
	scale_tween.tween_property(
		anim_sprite_2d,
		"scale",
		Vector2(base_scale_x * multiplier_x, base_scale_y * multiplier_y),
		down_time
	)
	scale_tween.tween_property(
		anim_sprite_2d,
		"scale",
		Vector2(base_scale_x, base_scale_y),
		up_time
	)
	scale_tween.finished.connect(reset_anchor)
