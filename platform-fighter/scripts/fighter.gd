extends CharacterBody2D
class_name PlatformFighter

# Tunable platform-fighter movement. Values are intentionally centralized so
# the feel can be adjusted without rewriting the controller.
const RUN_SPEED := 420.0
const GROUND_ACCEL := 2600.0
const AIR_ACCEL := 1550.0
const GROUND_FRICTION := 2200.0
const AIR_FRICTION := 380.0
const GRAVITY := 1500.0
const FAST_FALL_GRAVITY := 2450.0
const MAX_FALL_SPEED := 1100.0
const JUMP_VELOCITY := -650.0
const JUMP_CUT_MULTIPLIER := 0.48
const COYOTE_TIME := 0.11
const JUMP_BUFFER_TIME := 0.13
const DASH_SPEED := 900.0
const DASH_TIME := 0.14
const DASH_INVULNERABLE_TIME := 0.095
const DASH_COOLDOWN := 0.55
const MAX_AIR_JUMPS := 1
const LIGHT_COOLDOWN := 0.30
const HEAVY_COOLDOWN := 0.62
const LIGHT_ACTIVE_TIME := 0.12
const HEAVY_ACTIVE_TIME := 0.18
const BLOCK_SPEED_MULTIPLIER := 0.42
const BLOCK_DAMAGE_MULTIPLIER := 0.25
const BLOCK_KNOCKBACK_MULTIPLIER := 0.32

var facing := 1
var air_jumps_left := MAX_AIR_JUMPS
var coyote_timer := 0.0
var jump_buffer_timer := 0.0
var dash_timer := 0.0
var dash_cooldown := 0.0
var air_dash_available := true
var attack_cooldown := 0.0
var attack_timer := 0.0
var attack_damage := 0.0
var attack_knockback := 0.0
var attack_has_hit := false
var damage_percent := 0.0
var hitstun := 0.0
var attack_area: Area2D

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 20.0
	capsule.height = 76.0
	shape.shape = capsule
	add_child(shape)
	_build_attack_area()
	queue_redraw()

func _build_attack_area() -> void:
	attack_area = Area2D.new()
	attack_area.name = "AttackHitbox"
	attack_area.collision_layer = 0
	attack_area.collision_mask = 2
	attack_area.monitoring = false
	attack_area.monitorable = false
	add_child(attack_area)
	var hit_shape := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = Vector2(62.0, 42.0)
	hit_shape.shape = rectangle
	attack_area.add_child(hit_shape)

func _physics_process(delta: float) -> void:
	_update_timers(delta)
	_update_ground_state(delta)
	_read_buffered_jump()
	_update_movement(delta)
	_update_attack(delta)
	move_and_slide()
	queue_redraw()

func _update_timers(delta: float) -> void:
	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hitstun = maxf(0.0, hitstun - delta)
	dash_cooldown = maxf(0.0, dash_cooldown - delta)
	if Input.is_action_just_pressed("jump"):
		jump_buffer_timer = JUMP_BUFFER_TIME
	else:
		jump_buffer_timer = maxf(0.0, jump_buffer_timer - delta)
	if dash_timer > 0.0:
		dash_timer = maxf(0.0, dash_timer - delta)

func _update_ground_state(delta: float) -> void:
	if is_on_floor():
		coyote_timer = COYOTE_TIME
		air_jumps_left = MAX_AIR_JUMPS
		air_dash_available = true
	else:
		coyote_timer = maxf(0.0, coyote_timer - delta)

func _read_buffered_jump() -> void:
	if jump_buffer_timer <= 0.0 or dash_timer > 0.0 or hitstun > 0.0:
		return
	if coyote_timer > 0.0:
		velocity.y = JUMP_VELOCITY
		coyote_timer = 0.0
		jump_buffer_timer = 0.0
	elif air_jumps_left > 0:
		air_jumps_left -= 1
		velocity.y = JUMP_VELOCITY * 0.88
		jump_buffer_timer = 0.0

func _is_blocking() -> bool:
	return Input.is_action_pressed("block") and is_on_floor() and dash_timer <= 0.0 and attack_timer <= 0.0 and hitstun <= 0.0

func _update_movement(delta: float) -> void:
	if dash_timer > 0.0:
		velocity.y = 0.0
		velocity.x = _dash_direction() * DASH_SPEED
		return

	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01 and hitstun <= 0.0:
		facing = 1 if direction > 0.0 else -1
		var acceleration := GROUND_ACCEL if is_on_floor() else AIR_ACCEL
		var target_speed := direction * RUN_SPEED
		if _is_blocking():
			target_speed *= BLOCK_SPEED_MULTIPLIER
		velocity.x = move_toward(velocity.x, target_speed, acceleration * delta)
	else:
		var friction := GROUND_FRICTION if is_on_floor() else AIR_FRICTION
		velocity.x = move_toward(velocity.x, 0.0, friction * delta)

	if not is_on_floor():
		var falling_fast := Input.is_action_pressed("fast_fall") and velocity.y > 0.0
		var gravity_now := FAST_FALL_GRAVITY if falling_fast else GRAVITY
		velocity.y = minf(velocity.y + gravity_now * delta, MAX_FALL_SPEED)

	if Input.is_action_just_released("jump") and velocity.y < 0.0:
		velocity.y *= JUMP_CUT_MULTIPLIER

	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0.0:
		if is_on_floor() or air_dash_available:
			_start_dash()

	if not _is_blocking():
		if Input.is_action_just_pressed("attack"):
			_start_attack(false)
		elif Input.is_action_just_pressed("heavy_attack"):
			_start_attack(true)

func _dash_direction() -> float:
	var direction := Input.get_axis("move_left", "move_right")
	if absf(direction) > 0.01:
		return signf(direction)
	return float(facing)

func _start_dash() -> void:
	var direction := _dash_direction()
	facing = 1 if direction >= 0.0 else -1
	dash_timer = DASH_TIME
	dash_cooldown = DASH_COOLDOWN
	velocity = Vector2(direction * DASH_SPEED, 0.0)
	if not is_on_floor():
		air_dash_available = false

func _start_attack(heavy: bool) -> void:
	if attack_cooldown > 0.0 or attack_timer > 0.0 or dash_timer > 0.0:
		return
	attack_cooldown = HEAVY_COOLDOWN if heavy else LIGHT_COOLDOWN
	attack_timer = HEAVY_ACTIVE_TIME if heavy else LIGHT_ACTIVE_TIME
	attack_damage = 14.0 if heavy else 7.0
	attack_knockback = 760.0 if heavy else 440.0
	attack_has_hit = false
	attack_area.position = Vector2(facing * (48.0 if heavy else 40.0), -26.0)
	attack_area.monitoring = true

func _update_attack(delta: float) -> void:
	if attack_timer <= 0.0:
		attack_area.monitoring = false
		return
	attack_timer = maxf(0.0, attack_timer - delta)
	if not attack_has_hit:
		for body in attack_area.get_overlapping_bodies():
			if body == self or not body.has_method("take_hit"):
				continue
			var launch := Vector2(facing * attack_knockback, -attack_knockback * 0.48)
			body.take_hit(launch, attack_damage)
			attack_has_hit = true
			break
	if attack_timer <= 0.0:
		attack_area.monitoring = false

func take_hit(base_knockback: Vector2, added_damage: float) -> void:
	# A well-timed dash avoids the hit; holding block reduces damage and launch.
	if dash_timer > DASH_TIME - DASH_INVULNERABLE_TIME:
		return
	if _is_blocking():
		damage_percent += added_damage * BLOCK_DAMAGE_MULTIPLIER
		velocity = base_knockback * BLOCK_KNOCKBACK_MULTIPLIER
		hitstun = 0.07
	else:
		damage_percent += added_damage
		var launch_scale := 1.0 + damage_percent / 100.0
		velocity = base_knockback * launch_scale
		hitstun = 0.18

func _draw() -> void:
	draw_rect(Rect2(Vector2(-15, -35), Vector2(30, 48)), Color("#354b80"))
	draw_circle(Vector2(0, -48), 17.0, Color("#e9b98e"))
	draw_line(Vector2(0, -47), Vector2(facing * 11, -47), Color("#24202a"), 3.0)
	if _is_blocking():
		draw_arc(Vector2(0, -28), 39.0, -1.3, 1.3, 20, Color("#8ce6ff"), 5.0)
	if attack_timer > 0.0:
		draw_arc(Vector2(facing * 42.0, -28.0), 30.0, -1.0, 1.0, 16, Color("#fff0a6"), 5.0)
