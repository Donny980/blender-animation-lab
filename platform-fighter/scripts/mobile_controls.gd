extends Control
class_name MobileFighterControls

# Touch overlay for phones and tablets. Uses the same InputMap actions as a
# keyboard/controller, so the fighter controller stays platform-independent.
@export var force_visible := false

const DEAD_ZONE := 28.0
const JOYSTICK_RADIUS := 76.0

var _touches: Dictionary = {}
var _move_finger := -1
var _move_origin := Vector2.ZERO
var _move_direction := 0
var _pressed_actions: Dictionary = {}


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	visible = force_visible or OS.has_feature("mobile") or OS.has_feature("web_android") or OS.has_feature("web_ios")
	mouse_filter = Control.MOUSE_FILTER_IGNORE

	# Clear this control's internal touch bookkeeping when the app is
	# interrupted. The lifecycle manager also releases the shared InputMap.
	var lifecycle := get_node_or_null("/root/PlatformLifecycle")
	if lifecycle != null and lifecycle.has_signal("application_suspended"):
		lifecycle.application_suspended.connect(_on_application_suspended)

	queue_redraw()


func _on_application_suspended() -> void:
	_touches.clear()
	_pressed_actions.clear()
	_move_finger = -1
	_move_origin = Vector2.ZERO
	_move_direction = 0

	for action: StringName in ["move_left", "move_right", "jump", "dash", "attack", "heavy_attack", "block", "fast_fall"]:
		Input.action_release(action)

	queue_redraw()


func _input(event: InputEvent) -> void:
	if not visible:
		return
	if event is InputEventScreenTouch:
		if event.pressed:
			_begin_touch(event.index, event.position)
		else:
			_end_touch(event.index)
	elif event is InputEventScreenDrag:
		_update_touch(event.index, event.position)


func _begin_touch(index: int, point: Vector2) -> void:
	var screen := get_viewport_rect().size
	if point.x < screen.x * 0.43 and point.y > screen.y * 0.38 and _move_finger == -1:
		_move_finger = index
		_move_origin = point
		_touches[index] = "move"
		_update_move(point)
	else:
		var action := _button_at(point, screen)
		if action != "":
			_touches[index] = action
			_pressed_actions[action] = int(_pressed_actions.get(action, 0)) + 1
			Input.action_press(action)


func _update_touch(index: int, point: Vector2) -> void:
	if index == _move_finger:
		_update_move(point)


func _end_touch(index: int) -> void:
	if not _touches.has(index):
		return
	var action: String = _touches[index]
	if action == "move":
		_move_finger = -1
		_set_move_direction(0)
	elif action != "":
		var remaining := int(_pressed_actions.get(action, 1)) - 1
		if remaining <= 0:
			_pressed_actions.erase(action)
			Input.action_release(action)
		else:
			_pressed_actions[action] = remaining
	_touches.erase(index)
	queue_redraw()


func _update_move(point: Vector2) -> void:
	var dx := point.x - _move_origin.x
	var next_direction := 0
	if dx < -DEAD_ZONE:
		next_direction = -1
	elif dx > DEAD_ZONE:
		next_direction = 1
	_set_move_direction(next_direction)
	queue_redraw()


func _set_move_direction(direction: int) -> void:
	if direction == _move_direction:
		return
	if _move_direction < 0:
		Input.action_release("move_left")
	elif _move_direction > 0:
		Input.action_release("move_right")
	_move_direction = direction
	if _move_direction < 0:
		Input.action_press("move_left")
	elif _move_direction > 0:
		Input.action_press("move_right")


func _button_at(point: Vector2, screen: Vector2) -> String:
	var jump_center := Vector2(screen.x * 0.73, screen.y * 0.69)
	var dash_center := Vector2(screen.x * 0.69, screen.y * 0.88)
	var attack_center := Vector2(screen.x * 0.89, screen.y * 0.79)
	var heavy_center := Vector2(screen.x * 0.88, screen.y * 0.57)
	var block_center := Vector2(screen.x * 0.70, screen.y * 0.48)
	if point.distance_to(block_center) < 43.0:
		return "block"
	if point.distance_to(heavy_center) < 48.0:
		return "heavy_attack"
	if point.distance_to(attack_center) < 60.0:
		return "attack"
	if point.distance_to(jump_center) < 50.0:
		return "jump"
	if point.distance_to(dash_center) < 50.0:
		return "dash"
	return ""


func _draw() -> void:
	if not visible:
		return
	var screen := get_viewport_rect().size
	var left_center := Vector2(screen.x * 0.18, screen.y * 0.80)
	_draw_button(left_center, 76.0, "◀  ▶", Color(0.35, 0.55, 0.9, 0.20))
	_draw_button(Vector2(screen.x * 0.73, screen.y * 0.69), 48.0, "JUMP", Color(0.3, 0.75, 0.55, 0.28))
	_draw_button(Vector2(screen.x * 0.69, screen.y * 0.88), 44.0, "DASH", Color(0.55, 0.55, 0.8, 0.28))
	_draw_button(Vector2(screen.x * 0.89, screen.y * 0.79), 58.0, "LIGHT", Color(0.9, 0.35, 0.35, 0.30))
	_draw_button(Vector2(screen.x * 0.88, screen.y * 0.57), 46.0, "HEAVY", Color(0.95, 0.62, 0.25, 0.30))
	_draw_button(Vector2(screen.x * 0.70, screen.y * 0.48), 43.0, "BLOCK", Color(0.25, 0.75, 0.95, 0.28))


func _draw_button(center: Vector2, radius: float, label: String, tint: Color) -> void:
	draw_circle(center, radius, tint)
	draw_arc(center, radius, 0.0, TAU, 48, Color(1, 1, 1, 0.55), 2.0)
	var font := ThemeDB.fallback_font
	var font_size := 15
	var text_size := font.get_string_size(label, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	draw_string(font, center + Vector2(-text_size.x / 2.0, 5.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, font_size, Color.WHITE)
