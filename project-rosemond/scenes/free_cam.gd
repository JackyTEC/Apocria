extends Camera3D
## A fly-around debug camera, like the editor's.
## Hold right mouse to look, WASD to move, Space/Ctrl for up/down,
## Shift to go faster, F2 to switch between this and the tactics camera.

@export var speed := 8.0                 # metres per second
@export var mouse_sensitivity := 0.003   # radians per pixel of mouse movement

var _yaw := 0.0     # left/right look angle
var _pitch := 0.0   # up/down look angle


func _ready() -> void:
	_yaw = rotation.y
	_pitch = rotation.x


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_F2:
		current = not current            # switch cameras
		return
	if not current:
		return                           # the tactics camera is in charge, so ignore input
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_RIGHT:
		# Hide and lock the mouse while the right button is held.
		if event.pressed:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
		else:
			Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_yaw -= event.relative.x * mouse_sensitivity
		_pitch -= event.relative.y * mouse_sensitivity
		_pitch = clampf(_pitch, deg_to_rad(-89), deg_to_rad(89))   # no flipping upside down
		rotation = Vector3(_pitch, _yaw, 0)


func _process(delta: float) -> void:
	if not current:
		return
	var dir := Vector3.ZERO
	if Input.is_key_pressed(KEY_W): dir.z -= 1    # forward is -Z
	if Input.is_key_pressed(KEY_S): dir.z += 1
	if Input.is_key_pressed(KEY_A): dir.x -= 1
	if Input.is_key_pressed(KEY_D): dir.x += 1
	if Input.is_key_pressed(KEY_SPACE): dir.y += 1
	if Input.is_key_pressed(KEY_CTRL): dir.y -= 1
	var fast := 3.0 if Input.is_key_pressed(KEY_SHIFT) else 1.0
	translate(dir.normalized() * speed * fast * delta)   # move relative to where we're looking
