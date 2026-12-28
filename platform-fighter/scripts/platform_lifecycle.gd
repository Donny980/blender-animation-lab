extends Node
class_name PlatformLifecycleManager

## Handles application focus changes and prevents stuck gameplay inputs.
## Register as an Autoload named "PlatformLifecycle".

signal application_suspended
signal application_resumed

# These names must match the actions actually defined in project.godot.
const GAMEPLAY_ACTIONS: PackedStringArray = [
	"move_left",
	"move_right",
	"jump",
	"dash",
	"attack",
	"heavy_attack",
	"block",
	"fast_fall"
]

var _suspended := false
var _paused_by_lifecycle := false


func _ready() -> void:
	# The project setting is the primary orientation declaration. This runtime
	# request reinforces landscape orientation on supported mobile devices.
	if OS.has_feature("mobile"):
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_LANDSCAPE)


func _notification(what: int) -> void:
	match what:
		NOTIFICATION_APPLICATION_PAUSED, NOTIFICATION_APPLICATION_FOCUS_OUT:
			_suspend_application()
		NOTIFICATION_APPLICATION_RESUMED, NOTIFICATION_APPLICATION_FOCUS_IN:
			_resume_application()


func _suspend_application() -> void:
	if _suspended:
		return

	_suspended = true
	_release_gameplay_inputs()

	# Do not unpause a pause menu that was already open before suspension.
	if not get_tree().paused:
		get_tree().paused = true
		_paused_by_lifecycle = true

	application_suspended.emit()


func _resume_application() -> void:
	if not _suspended:
		return

	_suspended = false

	# Only undo the pause introduced by this manager. A pre-existing pause
	# menu remains paused after the app returns to the foreground.
	if _paused_by_lifecycle:
		get_tree().paused = false
		_paused_by_lifecycle = false

	application_resumed.emit()


func _release_gameplay_inputs() -> void:
	for action: StringName in GAMEPLAY_ACTIONS:
		Input.action_release(action)
