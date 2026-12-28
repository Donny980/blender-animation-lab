extends Node2D
class_name FighterAnimationPlayer

## AnimationPlayer-driven visual animation for a layered 2D platform fighter.
## Attach this script to VisualRoot. Keep physics, input, hitboxes, and combat
## state in the fighter controller.

enum MotionState {
	IDLE,
	RUN,
	RISE,
	FALL
}

@export_group("Animation Player")
@export var animation_player_path: NodePath = ^"AnimationPlayer"
@export var idle_animation: StringName = &"idle"
@export var run_animation: StringName = &"run"
@export var rise_animation: StringName = &"rise"
@export var fall_animation: StringName = &"fall"
@export var attack_animation: StringName = &"attack"
@export var landing_animation: StringName = &"land"
@export_range(0.0, 1.0, 0.01) var blend_time: float = 0.12
@export_range(0.1, 3.0, 0.05) var animation_speed: float = 1.0

@export_group("Layer References")
@export var body_layer_path: NodePath = ^"Body"
@export var head_layer_path: NodePath = ^"Head"
@export var back_arm_layer_path: NodePath = ^"BackArm"
@export var front_arm_layer_path: NodePath = ^"FrontArm"

@export_group("Drop Shadow")
@export var shadow_path: NodePath = ^"../Shadow"
@export var apply_shadow_shader_on_ready: bool = true
@export var shadow_color: Color = Color(0.02, 0.025, 0.04, 0.42)
@export_range(0.01, 1.0, 0.01) var shadow_softness: float = 0.35

var motion_state: MotionState = MotionState.IDLE
var _current_animation: StringName = &""
var _facing_direction: float = 1.0

@onready var animation_player: AnimationPlayer = (
	get_node_or_null(animation_player_path) as AnimationPlayer
)
@onready var body_layer: Sprite2D = get_node_or_null(body_layer_path) as Sprite2D
@onready var head_layer: Sprite2D = get_node_or_null(head_layer_path) as Sprite2D
@onready var back_arm_layer: Sprite2D = get_node_or_null(back_arm_layer_path) as Sprite2D
@onready var front_arm_layer: Sprite2D = get_node_or_null(front_arm_layer_path) as Sprite2D
@onready var shadow_sprite: Sprite2D = get_node_or_null(shadow_path) as Sprite2D


func _ready() -> void:
	if animation_player == null:
		push_error("FighterAnimationPlayer: AnimationPlayer was not found. Check animation_player_path.")
		return

	_validate_layer_references()

	if apply_shadow_shader_on_ready:
		apply_drop_shadow_shader()

	play_animation(idle_animation)


## Call from the fighter controller after movement has been updated.
## This method selects a visual clip; it does not change velocity or physics.
func update_motion(current_velocity: Vector2, is_grounded: bool) -> void:
	if is_grounded:
		motion_state = MotionState.RUN if absf(current_velocity.x) > 8.0 else MotionState.IDLE
	else:
		motion_state = MotionState.RISE if current_velocity.y < 0.0 else MotionState.FALL

	match motion_state:
		MotionState.IDLE:
			play_animation(idle_animation)
		MotionState.RUN:
			play_animation(run_animation)
		MotionState.RISE:
			play_animation(rise_animation)
		MotionState.FALL:
			play_animation(fall_animation)


## Plays a named clip only when it is valid and not already active.
func play_animation(animation_name: StringName, custom_blend: float = -1.0) -> void:
	if animation_player == null:
		return
	if animation_name.is_empty():
		return
	if not animation_player.has_animation(animation_name):
		push_warning("FighterAnimationPlayer: missing animation '%s'." % animation_name)
		return
	if _current_animation == animation_name and animation_player.is_playing():
		return

	var blend := blend_time if custom_blend < 0.0 else custom_blend
	_current_animation = animation_name
	animation_player.speed_scale = animation_speed
	animation_player.play(animation_name, blend)


## Call when an attack begins. The attack clip can animate each sprite layer.
func play_attack() -> void:
	play_animation(attack_animation, 0.05)


## Call once when the fighter changes from airborne to grounded.
func play_landing() -> void:
	play_animation(landing_animation, 0.04)


## Mirrors only the visual rig. Pass -1 for left or +1 for right.
func set_facing(direction: float) -> void:
	if is_zero_approx(direction):
		return

	_facing_direction = signf(direction)
	scale.x = absf(scale.x) * _facing_direction


## Applies the included soft-ellipse CanvasItem shader to the shadow Sprite2D.
## The shadow Sprite2D must have a texture assigned so Godot draws the sprite.
func apply_drop_shadow_shader() -> void:
	if shadow_sprite == null:
		push_warning("FighterAnimationPlayer: Shadow Sprite2D was not found.")
		return

	var shader_material := ShaderMaterial.new()
	shader_material.shader = preload("res://shaders/drop_shadow.gdshader")
	shader_material.set_shader_parameter("shadow_color", shadow_color)
	shader_material.set_shader_parameter("softness", shadow_softness)
	shadow_sprite.material = shader_material


## Update shadow appearance without changing its world position.
## The controller or a separate ground-ray component should position the shadow.
func set_shadow_height(height_pixels: float, maximum_height: float = 500.0) -> void:
	if shadow_sprite == null:
		return

	var height_ratio := clampf(height_pixels / maxf(maximum_height, 1.0), 0.0, 1.0)
	shadow_sprite.modulate.a = lerpf(1.0, 0.35, height_ratio)
	shadow_sprite.scale = Vector2.ONE * lerpf(1.0, 0.65, height_ratio)


func _validate_layer_references() -> void:
	if body_layer == null:
		push_warning("FighterAnimationPlayer: Body layer reference is missing.")
	if head_layer == null:
		push_warning("FighterAnimationPlayer: Head layer reference is missing.")
	if back_arm_layer == null:
		push_warning("FighterAnimationPlayer: BackArm layer reference is missing.")
	if front_arm_layer == null:
		push_warning("FighterAnimationPlayer: FrontArm layer reference is missing.")
