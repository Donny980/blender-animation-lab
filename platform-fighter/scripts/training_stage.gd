extends Node2D

const FighterScript = preload("res://scripts/fighter.gd")
const DummyScript = preload("res://scripts/training_dummy.gd")

var fighter: CharacterBody2D
var dummy: CharacterBody2D

func _ready() -> void:
	_build_arena()
	fighter = FighterScript.new()
	fighter.position = Vector2(360, 470)
	add_child(fighter)
	dummy = DummyScript.new()
	dummy.position = Vector2(760, 470)
	add_child(dummy)

func _build_arena() -> void:
	_add_platform(Vector2(640, 670), Vector2(1280, 100), Color("#25283d"))
	_add_platform(Vector2(420, 500), Vector2(230, 24), Color("#424966"))
	_add_platform(Vector2(850, 410), Vector2(230, 24), Color("#424966"))
	_add_platform(Vector2(640, 280), Vector2(190, 24), Color("#59627f"))

func _add_platform(center: Vector2, size: Vector2, tint: Color) -> void:
	var body := StaticBody2D.new()
	body.position = center
	body.collision_layer = 1
	body.collision_mask = 0
	var collision := CollisionShape2D.new()
	var rectangle := RectangleShape2D.new()
	rectangle.size = size
	collision.shape = rectangle
	body.add_child(collision)
	var visual := Polygon2D.new()
	visual.polygon = PackedVector2Array([
		Vector2(-size.x / 2, -size.y / 2),
		Vector2(size.x / 2, -size.y / 2),
		Vector2(size.x / 2, size.y / 2),
		Vector2(-size.x / 2, size.y / 2)
	])
	visual.color = tint
	body.add_child(visual)
	add_child(body)

func _draw() -> void:
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#111421"))
	for x in range(0, 1280, 80):
		draw_line(Vector2(x, 0), Vector2(x, 720), Color(1, 1, 1, 0.035), 1.0)
	for y in range(0, 720, 80):
		draw_line(Vector2(0, y), Vector2(1280, y), Color(1, 1, 1, 0.035), 1.0)
