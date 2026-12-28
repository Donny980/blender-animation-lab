extends Node2D
class_name FighterVisualAnimation

## Visual-only animation driver for a layered 2D platform-fighter character.
## Attach this script to the fighter's VisualRoot Node2D.
## It does not read input, move the CharacterBody2D, or apply combat physics.

enum MotionState { IDLE, RUN, RISE, FALL }

@export_group("Layer references")
@export var body_path: NodePath = ^"Body"
@export var head_path: NodePath = ^"Head"
@export var back_arm_path: NodePath = ^"BackArm"
@export var front_arm_path: NodePath = ^"FrontArm"
@export var shadow_path: NodePath = ^"../Shadow"
@export var ground_ray_path: NodePath = ^"../GroundRay"

@export_group("Motion")
@export_range(0.0, 20.0, 0.1) var run_lean_degrees: float = 5.0
@export_range(0.0, 10.0, 0.1) var idle_bob_pixels: float = 2.0
@export_range(0.0, 20.0, 0.1) var run_bob_pixels: float = 3.0
@export_range(0.0, 1.0, 0.01) var air_tilt_strength: float = 0.12
@export var animation_speed: float = 10.0

@export_group("Landing and anticipation")
@export var landing_scale: Vector2 = Vector2(1.12, 0.88)
@export var anticipation_scale: Vector2 = Vector2(0.92, 1.08)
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
var _base_body_position: Vector2
var _base_head_position: Vector2
var _base_back_arm_position: Vector2
var _base_front_arm_position: Vector2
var _pose_tween: Tween

@onready var body_sprite: Sprite2D = get_node_or_null(body_path) as Sprite2D
@onready var head_sprite: Sprite2D = get_node_or_null(head_path) as Sprite2D
@onready var back_arm_sprite: Sprite2D = get_node_or_null(back_arm_path) as Sprite2D
@onready var front_arm_sprite: Sprite2D = get_node_or_null(front_arm_path) as Sprite2D
@onready var shadow_sprite: Sprite2D = get_node_or_null(shadow_path) as Sprite2D
@onready var ground_ray: RayCast2D = get_node_or_null(ground_ray_path) as RayCast2D


func _ready() -> void:
	_base_scale = scale
	_base_rotation = rotation
	if body_sprite:
		_base_body_position = body_sprite.position
	if head_sprite:
		_base_head_position = head_sprite.position
	if back_arm_sprite:
		_base_back_arm_position = back_arm_sprite.position
	if front_arm_sprite:
		_base_front_arm_position = front_arm_sprite.position

	if ground_ray:
		ground_ray.enabled = true

	_apply_facing()


func _process(delta: float) -> void:
	_clock += delta
	_update_locomotion_pose(delta)
	_update_shadow_and_height()


## Called by the existing fighter controller. Pass its current velocity and floor state.
func set_motion_state(current_velocity: Vector2, is_grounded: bool) -> void:
	horizontal_speed = current_velocity.x
	vertical_speed = current_velocity.y

	if is_grounded:
		motion_state = MotionState.RUN if absf(horizontal_speed) > 8.0 else MotionState.IDLE
	else:
		motion_state = MotionState.RISE if vertical_speed < 0.0 else MotionState.FALL


## Pass -1 for left, +1 for right. Zero keeps the current facing direction.
func set_facing(direction: float) -> void:
	if not is_zero_approx(direction):
		facing_direction = signf(direction)
		_apply_facing()


## Call on the frame the fighter lands. This is visual squash only.
func play_landing() -> void:
	_play_scale_pulse(landing_scale, recovery_time)


## Call when an attack begins. This gives a short anticipation pose.
## The attack hitbox and timing remain owned by the combat controller.
func play_attack_anticipation() -> void:
	_play_scale_pulse(anticipation_scale, 0.09)


## Call after the attack's active frames to settle the character back to neutral.
func recover_from_attack() -> void:
	_play_scale_pulse(Vector2.ONE, recovery_time)


func _apply_facing() -> void:
	# Flip the whole art rig around its origin; physics/collision nodes are untouched.
	scale.x = absf(_base_scale.x) * facing_direction


func _update_locomotion_pose(delta: float) -> void:
	var target_rotation := _base_rotation
	var target_y_offset := 0.0
	var bob_amount := 0.0

	match motion_state:
		MotionState.IDLE:
			bob_amount = idle_bob_pixels
			target_y_offset = sin(_clock * 2.2) * bob_amount
		MotionState.RUN:
			target_rotation = deg_to_rad(run_lean_degrees) * -facing_direction
			target_y_offset = absf(sin(_clock * animation_speed)) * run_bob_pixels
		MotionState.RISE:
			target_rotation = -air_tilt_strength * facing_direction
		MotionState.FALL:
			target_rotation = air_tilt_strength * facing_direction

	rotation = lerpf(rotation, target_rotation, _smooth_factor(delta, 12.0))

	# Move the torso and head subtly to create a readable motion arc.
	if body_sprite:
		var body_target := _base_body_position + Vector2(0.0, target_y_offset)
		body_sprite.position = body_sprite.position.lerp(body_target, _smooth_factor(delta, 14.0))

	if head_sprite:
		var head_lag := -target_y_offset * 0.35
		var head_target := _base_head_position + Vector2(0.0, head_lag)
		head_sprite.position = head_sprite.position.lerp(head_target, _smooth_factor(delta, 10.0))

	if back_arm_sprite:
		var arm_swing := 0.0
		if motion_state == MotionState.RUN:
			arm_swing = sin(_clock * animation_speed) * 0.18
		back_arm_sprite.position = back_arm_sprite.position.lerp(
			_base_back_arm_position + Vector2(0.0, arm_swing * 8.0),
			_smooth_factor(delta, 12.0)
		)

	if front_arm_sprite:
		var arm_swing := 0.0
		if motion_state == MotionState.RUN:
			arm_swing = -sin(_clock * animation_speed) * 0.18
		front_arm_sprite.position = front_arm_sprite.position.lerp(
			_base_front_arm_position + Vector2(0.0, arm_swing * 8.0),
			_smooth_factor(delta, 12.0)
		)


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

	var height := maxf(0.0, ground_point.y - global_position.y)
	var height_ratio := clampf(height / 500.0, 0.0, 1.0)
	var shadow_alpha := lerpf(maximum_shadow_alpha, minimum_shadow_alpha, height_ratio)
	shadow_sprite.modulate.a = shadow_alpha
	shadow_sprite.scale = Vector2.ONE * lerpf(1.0, 0.65, height_ratio)

	if enable_height_scale:
		# Optional subtle presentation cue only; never changes collision or world position.
		var depth_scale := clampf(
			1.0 - height * height_scale_per_pixel,
			minimum_height_scale,
			1.0
		)
		scale.y = absf(_base_scale.y) * depth_scale


func _play_scale_pulse(target_scale: Vector2, duration: float) -> void:
	if _pose_tween and _pose_tween.is_running():
		_pose_tween.kill()

	_pose_tween = create_tween()
	_pose_tween.set_trans(Tween.TRANS_BACK)
	_pose_tween.set_ease(Tween.EASE_OUT)
	_pose_tween.tween_property(self, "scale", Vector2(
		absf(_base_scale.x) * facing_direction * target_scale.x,
		absf(_base_scale.y) * target_scale.y
	), duration)


func _smooth_factor(delta: float, response: float) -> float:
	return 1.0 - exp(-response * delta)
