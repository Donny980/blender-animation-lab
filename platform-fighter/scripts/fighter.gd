extends CharacterBody2D
class_name PlatformFighter

const SPEED := 420.0
const JUMP_VELOCITY := -650.0
const DASH_SPEED := 900.0
const DASH_TIME := 0.14
const MAX_AIR_JUMPS := 1
const ATTACK_COOLDOWN := 0.32

var facing := 1
var air_jumps_left := MAX_AIR_JUMPS
var dash_timer := 0.0
var attack_cooldown := 0.0
var damage_percent := 0.0
var hitstun := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var shape := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 20.0
	capsule.height = 76.0
	shape.shape = capsule
	add_child(shape)
	queue_redraw()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	else:
		air_jumps_left = MAX_AIR_JUMPS

	attack_cooldown = maxf(0.0, attack_cooldown - delta)
	hitstun = maxf(0.0, hitstun - delta)

	if dash_timer > 0.0:
		dash_timer -= delta
		velocity.x = facing * DASH_SPEED
	else:
		var direction := Input.get_axis("move_left", "move_right")
		if absf(direction) > 0.01 and hitstun <= 0.0:
			facing = 1 if direction > 0.0 else -1
			velocity.x = direction * SPEED
		else:
			velocity.x = move_toward(velocity.x, 0.0, SPEED * 7.0 * delta)

		if Input.is_action_just_pressed("jump"):
			if is_on_floor():
				velocity.y = JUMP_VELOCITY
			elif air_jumps_left > 0:
				air_jumps_left -= 1
				velocity.y = JUMP_VELOCITY * 0.88

		if Input.is_action_just_pressed("dash"):
			dash_timer = DASH_TIME
			velocity.y *= 0.25

		if Input.is_action_just_pressed("attack") and attack_cooldown <= 0.0:
			attack_cooldown = ATTACK_COOLDOWN
			_perform_placeholder_attack()

	move_and_slide()
	queue_redraw()

func take_hit(base_knockback: Vector2, added_damage: float) -> void:
	damage_percent += added_damage
	var launch_scale := 1.0 + damage_percent / 100.0
	velocity = base_knockback * launch_scale
	hitstun = 0.18

func _perform_placeholder_attack() -> void:
	# Temporary visual cue. The next combat milestone replaces this with
	# active hitboxes, hurtboxes, hit-stop, and damage/knockback resolution.
	print("Attack input registered")

func _draw() -> void:
	var body_color := Color("#f0c9a4")
	draw_rect(Rect2(Vector2(-15, -35), Vector2(30, 48)), Color("#354b80"))
	draw_circle(Vector2(0, -48), 17.0, Color("#e9b98e"))
	draw_line(Vector2(0, -47), Vector2(facing * 11, -47), Color("#24202a"), 3.0)
