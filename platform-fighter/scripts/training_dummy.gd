extends CharacterBody2D
class_name TrainingDummy

var damage_percent := 0.0
var hit_flash := 0.0

func _ready() -> void:
	collision_layer = 2
	collision_mask = 1
	var collision := CollisionShape2D.new()
	var capsule := CapsuleShape2D.new()
	capsule.radius = 22.0
	capsule.height = 82.0
	collision.shape = capsule
	add_child(collision)

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y += 1500.0 * delta
	else:
		velocity.x = move_toward(velocity.x, 0.0, 1100.0 * delta)
	hit_flash = maxf(0.0, hit_flash - delta)
	move_and_slide()
	queue_redraw()

func take_hit(base_knockback: Vector2, added_damage: float) -> void:
	damage_percent += added_damage
	velocity = base_knockback * (1.0 + damage_percent / 100.0)
	hit_flash = 0.14

func _draw() -> void:
	var tint := Color("#ffbd79") if hit_flash > 0.0 else Color("#a8b6c9")
	draw_rect(Rect2(Vector2(-17, -38), Vector2(34, 52)), tint)
	draw_circle(Vector2(0, -51), 18.0, Color("#d9c3aa"))
	draw_string(ThemeDB.fallback_font, Vector2(-20, -78), str(roundi(damage_percent)) + "%", HORIZONTAL_ALIGNMENT_LEFT, -1, 15, Color.WHITE)
