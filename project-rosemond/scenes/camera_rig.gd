extends Node3D
## The tactics camera.
## Q/E: turn 90°.  Hold right mouse and drag: orbit around and tilt.
## WASD: slide the camera across the map.

@export var turn_time := 0.3            # seconds per 90° turn
@export var pan_speed := 10.0           # metres per second when moving with WASD
@export var mouse_sensitivity := 0.005  # radians of turn per pixel dragged
@export var min_pitch := -85.0          # degrees: the steepest tilt (almost straight down)
@export var max_pitch := -15.0          # degrees: the flattest tilt (almost side-on)

var _target_yaw := 0.0            # the angle Q/E are turning to, in radians
var _tween: Tween                 # the Q/E turn in progress, if any

@onready var _pitch: Node3D = $Pitch               # the child that tilts up and down
@onready var _camera: Camera3D = $Pitch/Camera3D   # the camera at the end of the arm


func _ready() -> void:
	_target_yaw = rotation.y      # start from wherever the rig was placed


func _unhandled_input(event: InputEvent) -> void:
	if not _camera.current:
		return                    # the free cam is in charge, so ignore input
	if event.is_action_pressed("cam_rotate_left"):
		turn(1)
	elif event.is_action_pressed("cam_rotate_right"):
		turn(-1)
	elif event.is_action_pressed("cam_orbit"):
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED   # hide and lock the mouse while dragging
	elif event.is_action_released("cam_orbit"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.is_action_pressed("cam_orbit"):
		orbit(event.relative)


func _process(delta: float) -> void:
	if not _camera.current:
		return
	var input := Input.get_vector("cam_left", "cam_right", "cam_forward", "cam_back")
	var move := basis * Vector3(input.x, 0, input.y)   # turn the input to match where we face
	position += move * pan_speed * delta


func turn(steps: int) -> void:
	_target_yaw += steps * PI / 2.0
	if _tween:
		_tween.kill()             # stop a turn that's still running
	_tween = create_tween()
	_tween.tween_property(self, "rotation:y", _target_yaw, turn_time) \
			.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)


func orbit(mouse_move: Vector2) -> void:
	if _tween:
		_tween.kill()             # dragging takes over from a Q/E turn
	rotation.y -= mouse_move.x * mouse_sensitivity      # left/right: circle around
	_target_yaw = rotation.y      # so the next Q/E turns from here
	var new_pitch := _pitch.rotation.x - mouse_move.y * mouse_sensitivity   # up/down: tilt
	_pitch.rotation.x = clampf(new_pitch, deg_to_rad(min_pitch), deg_to_rad(max_pitch))
