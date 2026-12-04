extends Node3D
## Spins the camera around the scene in 90° steps, like XCOM.
## Q turns one way, E the other.

@export var turn_time := 0.3      # seconds per 90° turn

var _target_yaw := 0.0            # the angle we're turning to, in radians
var _tween: Tween                 # the turn in progress, if any


func _ready() -> void:
	_target_yaw = rotation.y      # start from wherever the rig was placed


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("cam_rotate_left"):
		turn(1)
	elif event.is_action_pressed("cam_rotate_right"):
		turn(-1)


func turn(steps: int) -> void:
	_target_yaw += steps * PI / 2.0
	if _tween:
		_tween.kill()             # stop a turn that's still running
	_tween = create_tween()
	_tween.tween_property(self, "rotation:y", _target_yaw, turn_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
