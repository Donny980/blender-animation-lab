extends CharacterBody2D
class_name PlatformFighter

const SPEED := 420.0
const JUMP_VELOCITY := -650.0
const DASH_SPEED := 900.0
const DASH_TIME := 0.14
const MAX_AIR_JUMPS := 1
const LIGHT_COOLDOWN := 0.30
const HEAVY_COOLDOWN := 0.62
const LIGHT_ACTIVE_TIME := 0.12
const HEAVY_ACTIVE_TIME := 0.18

var facing := 1
var air_jumps_left := MAX_AIR_JUMPS
var dash_timer := 0.0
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
		if Input.is_action_just_pressed("attack"):
			_start_attack(false)
		elif Input.is_action_just_pressed("heavy_attack"):
			_start_attack(true)
	_update_attack(delta)
	move_and_slide()
	queue_redraw()

func _start_attack(heavy: bool) -> void:
	if attack_cooldown > 0.0 or attack_timer > 0.0:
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
	damage_percent += added_damage
	var launch_scale := 1.0 + damage_percent / 100.0
	velocity = base_knockback * launch_scale
	hitstun = 0.18

func _draw() -> void:
	draw_rect(Rect2(Vector2(-15, -35), Vector2(30, 48)), Color("#354b80"))
	draw_circle(Vector2(0, -48), 17.0, Color("#e9b98e"))
	draw_line(Vector2(0, -47), Vector2(facing * 11, -47), Color("#24202a"), 3.0)
	if attack_timer > 0.0:
		draw_arc(Vector2(facing * 42.0, -28.0), 30.0, -1.0, 1.0, 16, Color("#fff0a6"), 5.0)
