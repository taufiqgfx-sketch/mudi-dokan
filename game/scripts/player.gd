extends CharacterBody3D
# First-person dokandar. WASD/Arrow diye hata, mouse diye dekha.

var cam: Camera3D
var enabled := false
var yaw := PI
var pitch := -0.1
var sens := 0.0025
var walk_speed := 2.6
var run_speed := 4.0


func _ready() -> void:
	collision_layer = 1
	collision_mask = 1
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var cs := CollisionShape3D.new()
	var sh := CapsuleShape3D.new()
	sh.radius = 0.28
	sh.height = 1.7
	cs.shape = sh
	add_child(cs)
	cam = Camera3D.new()
	cam.position = Vector3(0, 0.65, 0)
	cam.fov = 72.0
	cam.near = 0.05
	add_child(cam)
	rotation.y = yaw
	cam.rotation.x = pitch


func _unhandled_input(event) -> void:
	if not enabled:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		yaw -= event.relative.x * sens
		pitch = clampf(pitch - event.relative.y * sens, -1.35, 1.35)
		rotation.y = yaw
		cam.rotation.x = pitch


func _physics_process(delta: float) -> void:
	if not enabled:
		velocity = Vector3.ZERO
		return
	var dir := Vector3.ZERO
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		dir.z -= 1.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		dir.z += 1.0
	if Input.is_physical_key_pressed(KEY_A):
		dir.x -= 1.0
	if Input.is_physical_key_pressed(KEY_D):
		dir.x += 1.0
	# Arrow left/right diye ghora (mouse chara khelte)
	if Input.is_physical_key_pressed(KEY_LEFT):
		yaw += 2.2 * delta
		rotation.y = yaw
	if Input.is_physical_key_pressed(KEY_RIGHT):
		yaw -= 2.2 * delta
		rotation.y = yaw
	if dir.length() > 0.0:
		dir = dir.normalized()
	var sp := walk_speed
	if Input.is_physical_key_pressed(KEY_SHIFT):
		sp = run_speed
	var v: Vector3 = global_transform.basis * dir * sp
	v.y = 0.0
	velocity = v
	move_and_slide()
	position.y = 0.9
