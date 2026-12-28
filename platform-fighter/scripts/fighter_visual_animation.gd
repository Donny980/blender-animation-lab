extends Node2D
class_name FighterVisualAnimation

## Visual-only animation driver for a layered 2D platform-fighter character.
## Attach to VisualRoot. Keep movement, input, hitboxes, and combat physics
## in the existing fighter controller.

enum MotionState { IDLE, RUN, RISE, FALL }

@export_group("Layer references")
@export var pose_root_path: NodePath = ^"PoseRoot"
@export var body_path: NodePath = ^"PoseRoot/Body"
@export var head_path: NodePath = ^"PoseRoot/Head"
@export var back_arm_path: NodePath = ^"PoseRoot/BackArm"
@export var front_arm_path: NodePath = ^"PoseRoot/FrontArm"
@export var shadow_path: NodePath = ^"../Shadow"
@export var ground_ray_path: NodePath = ^"../GroundRay"

@export_group("Locomotion")
@export_range(0.0, 20.0, 0.1) var run_lean_degrees: float = 5.0
@export_range(0.0, 10.0, 0.1) var idle_bob_pixels: float = 2.0
@export_range(0.0, 20.0, 0.1) var run_bob_pixels: float = 3.0
@export_range(0.0, 1.0, 0.01) var air_tilt_strength: float = 0.12
@export_range(0.0, 10.0, 0.1) var run_arc_pixels: float = 2.0
@export var animation_speed: float = 10.0

@export_group("Anticipation and follow-through")
@export var landing_scale: Vector2 = Vector2(1.12, 0.88)
@export var anticipation_scale: Vector2 = Vector2(0.92, 1.08)
@export_range(0.0, 90.0, 1.0) var follow_through_degrees: float = 48.0
@export_range(0.0, 90.0, 1.0) var recovery_arm_degrees: float = 12.0
@export var recovery_time: float = 0.16

@export_group("Shadow and optional height depth")
@export var shadow_ground_offset: Vector2 = Vector2(0.0, 3.0)
@export_range(0.0, 1.0, 0.01) var minimum_shadow_alpha: float = 0.18
@export_range(0.0, 1.0, 0.01) var maximum_shadow_alpha: float = 0.55
@export var enable_height_scale: bool = false
@export_range(0.0, 0.02, 0.0001) var height_scale_per_pixel: float = 0.00025
@export_range(0.5, 1.0, 0.01) var minimum_height_scale: float = 0.88

var motion_state: MotionState = MotionState.IDLE
var horizontal_speed: float = 0.0
var vertical_speed: float = 0.0
var facing_direction: float = 1.0

var _clock: float = 0.0
var _base_scale: Vector2
var _base_rotation: float
var _base_pose_scale: Vector2
var _base_body_position: Vector2
var _base_head_position: Vector2
var _base_back_arm_position: Vector2
var _base_front_arm_position: Vector2
var _base_back_arm_rotation: float = 0.0
var _base_front_arm_rotation: float = 0.0
var _pose_tween: Tween
var _arm_tween: Tween

@onready var pose_root: Node2D = get_node_or_null(pose_root_path) as Node2D
@onready var body_sprite: Sprite2D = get_node_or_null(body_path) as Sprite2D
@onready var head_sprite: Sprite2D = get_node_or_null(head_path) as Sprite2D
@onready var back_arm_sprite: Sprite2D = get_node_or_null(back_arm_path) as Sprite2D
@onready var front_arm_sprite: Sprite2D = get_node_or_null(front_arm_path) as Sprite2D
@onready var shadow_sprite: Sprite2D = get_node_or_null(shadow_path) as Sprite2D
@onready var ground_ray: RayCast2D = get_node_or_null(ground_ray_path) as RayCast2D


func _ready() -> void:
	_base_scale = scale
	_base_rotation = rotation

	if pose_root:
		_base_pose_scale = pose_root.scale
	else:
		push_warning("FighterVisualAnimation: add a Node2D named PoseRoot under VisualRoot.")

	if body_sprite:
		_base_body_position = body_sprite.position
	if head_sprite:
		_base_head_position = head_sprite.position
	if back_arm_sprite:
		_base_back_arm_position = back_arm_sprite.position
		_base_back_arm_rotation = back_arm_sprite.rotation
	if front_arm_sprite:
		_base_front_arm_position = front_arm_sprite.position
		_base_front_arm_rotation = front_arm_sprite.rotation

	if ground_ray:
		ground_ray.enabled = true

	_apply_facing()


func _process(delta: float) -> void:
	_clock += delta
	_update_locomotion_pose(delta)
	_update_shadow_and_height()


## Forward the existing controller's velocity and floor state after movement.
func set_motion_state(current_velocity: Vector2, is_grounded: bool) -> void:
	horizontal_speed = current_velocity.x
	vertical_speed = current_velocity.y

	if is_grounded:
		motion_state = MotionState.RUN if absf(horizontal_speed) > 8.0 else MotionState.IDLE
	else:
		motion_state = MotionState.RISE if vertical_speed < 0.0 else MotionState.FALL


## Pass -1 for left or +1 for right. Zero leaves the current direction unchanged.
func set_facing(direction: float) -> void:
	if not is_zero_approx(direction):
		facing_direction = signf(direction)
		_apply_facing()


## Call once on the landing transition, not on every grounded frame.
func play_landing() -> void:
	_play_scale_pulse(landing_scale, recovery_time)


## Call when an attack starts, before its active hit frames.
func play_attack_anticipation() -> void:
	_play_scale_pulse(anticipation_scale, 0.09)


## Call after the attack connects or its active frames finish.
## The front arm overshoots, then settles back to its authored pose.
func play_attack_follow_through() -> void:
	if not front_arm_sprite:
		return

	if _arm_tween and _arm_tween.is_running():
		_arm_tween.kill()

	var overshoot := deg_to_rad(follow_through_degrees) * facing_direction
	_arm_tween = create_tween()
	_arm_tween.set_trans(Tween.TRANS_CUBIC)
	_arm_tween.set_ease(Tween.EASE_OUT)
	_arm_tween.tween_property(
		front_arm_sprite,
		"rotation",
		_base_front_arm_rotation + overshoot,
		0.10
	)
	_arm_tween.tween_property(
		front_arm_sprite,
		"rotation",
		_base_front_arm_rotation + deg_to_rad(recovery_arm_degrees) * facing_direction,
		recovery_time
	).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_arm_tween.tween_property(
		front_arm_sprite,
		"rotation",
		_base_front_arm_rotation,
		0.08
	)


## Safe recovery hook for the existing combat controller.
func recover_from_attack() -> void:
	_play_scale_pulse(Vector2.ONE, recovery_time)
	if front_arm_sprite:
		if _arm_tween and _arm_tween.is_running():
			_arm_tween.kill()
		_arm_tween = create_tween()
		_arm_tween.tween_property(front_arm_sprite, "rotation", _base_front_arm_rotation, recovery_time)


func _apply_facing() -> void:
	# Only VisualRoot is mirrored. PoseRoot handles squash/stretch independently.
	scale.x = absf(_base_scale.x) * facing_direction


func _update_locomotion_pose(delta: float) -> void:
	var target_rotation := _base_rotation
	var target_y_offset := 0.0
	var target_x_offset := 0.0

	match motion_state:
		MotionState.IDLE:
			target_y_offset = sin(_clock * 2.2) * idle_bob_pixels
		MotionState.RUN:
			target_rotation = deg_to_rad(run_lean_degrees) * -facing_direction
			target_y_offset = absf(sin(_clock * animation_speed)) * run_bob_pixels
			target_x_offset = sin(_clock * animation_speed) * run_arc_pixels
		MotionState.RISE:
			target_rotation = -air_tilt_strength * facing_direction
			target_x_offset = -facing_direction * run_arc_pixels * 0.5
		MotionState.FALL:
			target_rotation = air_tilt_strength * facing_direction
			target_x_offset = facing_direction * run_arc_pixels * 0.5

	rotation = lerpf(rotation, target_rotation, _smooth_factor(delta, 12.0))

	# Small offsets create a readable arc and subtle follow-through between layers.
	if body_sprite:
		var body_target := _base_body_position + Vector2(target_x_offset, target_y_offset)
		body_sprite.position = body_sprite.position.lerp(body_target, _smooth_factor(delta, 14.0))

	if head_sprite:
		var head_target := _base_head_position + Vector2(-target_x_offset * 0.35, -target_y_offset * 0.35)
		head_sprite.position = head_sprite.position.lerp(head_target, _smooth_factor(delta, 10.0))

	if back_arm_sprite:
		var arm_swing := sin(_clock * animation_speed) * 0.18 if motion_state == MotionState.RUN else 0.0
		var arm_target := _base_back_arm_position + Vector2(0.0, arm_swing * 8.0)
		back_arm_sprite.position = back_arm_sprite.position.lerp(arm_target, _smooth_factor(delta, 12.0))

	if front_arm_sprite:
		var arm_swing := -sin(_clock * animation_speed) * 0.18 if motion_state == MotionState.RUN else 0.0
		var arm_target := _base_front_arm_position + Vector2(0.0, arm_swing * 8.0)
		front_arm_sprite.position = front_arm_sprite.position.lerp(arm_target, _smooth_factor(delta, 12.0))


func _update_shadow_and_height() -> void:
	if not ground_ray or not shadow_sprite:
		return

	ground_ray.force_raycast_update()
	if not ground_ray.is_colliding():
		shadow_sprite.visible = false
		return

	shadow_sprite.visible = true
	var ground_point := ground_ray.get_collision_point()
	shadow_sprite.global_position = ground_point + shadow_ground_offset

	var height := maxf(0.0, global_position.y - ground_point.y) * -1.0
	# Ray collision is below the fighter, so invert the vertical world-space delta.
	height = maxf(0.0, ground_point.y - global_position.y)
	var height_ratio := clampf(height / 500.0, 0.0, 1.0)
	shadow_sprite.modulate.a = lerpf(maximum_shadow_alpha, minimum_shadow_alpha, height_ratio)
	shadow_sprite.scale = Vector2.ONE * lerpf(1.0, 0.65, height_ratio)

	if enable_height_scale:
		# Depth scaling stays on VisualRoot; squash/stretch stays on PoseRoot.
		var depth_scale := clampf(
			1.0 - height * height_scale_per_pixel,
			minimum_height_scale,
			1.0
		)
		scale.y = absf(_base_scale.y) * depth_scale
	else:
		scale.y = _base_scale.y


func _play_scale_pulse(target_scale: Vector2, duration: float) -> void:
	if not pose_root:
		return

	if _pose_tween and _pose_tween.is_running():
		_pose_tween.kill()

	_pose_tween = create_tween()
	_pose_tween.set_trans(Tween.TRANS_BACK)
	_pose_tween.set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(
		pose_root,
		"scale",
		_base_pose_scale * target_scale,
		duration
	)


func _smooth_factor(delta: float, response: float) -> float:
	return 1.0 - exp(-response * delta)
