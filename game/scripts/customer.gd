extends Node3D
# Ekjon customer: rasta theke hete ashe, counter er samne dariye order bole,
# opekkha kore, tarpor chole jay. Chehara/poshak ashe char_builder.gd theke.

const CharBuilder = preload("res://scripts/char_builder.gd")

var main
var prof: Dictionary = {}
var cid := ""
var cname := ""
var female := false
var order: Array = []
var patience := 70.0
var max_patience := 70.0
var spot := 0
var refuse := {}
var paid := 0
var paid_total := -1
var state := "in"   # in = ashche, wait = opekkha, out = jacche, gallery = shudhu dariye
var path: Array = []
var exit_x := 14.0
var speed := 1.5
var phase := 0.0
var t := 0.0
var seed_t := 0.0
var blink_t := 3.0
var model: Node3D
var rig: Dictionary = {}
var anim: AnimationPlayer = null
var anim_walk := ""
var anim_idle := ""
var label: Label3D
var body: StaticBody3D


func setup(m, p: Dictionary, ord: Array, spot_x: float, s: int, from_x: float) -> void:
	main = m
	prof = p
	cid = p["id"]
	cname = p["n"]
	female = p["g"] == "f"
	order = ord
	spot = s
	exit_x = -from_x
	var age: String = p["age"]
	max_patience = 55.0 + 12.0 * order.size() + float(main.rep) * 0.25
	if age == "boy" or age == "girl":
		max_patience *= 0.8
		speed = randf_range(1.6, 2.0)
	elif age.begins_with("elder"):
		max_patience *= 1.25
		speed = randf_range(0.9, 1.15)
	else:
		speed = randf_range(1.25, 1.6)
	patience = max_patience
	_build()
	position = Vector3(from_x, 0, 2.7)
	path = [Vector3(spot_x, 0, 2.7), Vector3(spot_x, 0, 0.32)]
	_face(path[0])


func setup_gallery(m, p: Dictionary) -> void:
	main = m
	prof = p
	cid = p["id"]
	cname = p["n"]
	state = "gallery"
	_build()
	label.text = "%s\n%s" % [p["n"], p["desc"]]
	label.font_size = 22
	label.modulate = Color(1, 0.95, 0.75)
	body.collision_layer = 0


func _build() -> void:
	model = Node3D.new()
	add_child(model)
	seed_t = randf() * 10.0
	blink_t = randf_range(1.0, 4.0)
	rig = CharBuilder.build(model, prof)
	if rig.has("anim"):
		anim = rig["anim"]
		for a in anim.get_animation_list():
			var low := String(a).to_lower()
			if anim_walk == "" and low.contains("walk"):
				anim_walk = a
			if anim_idle == "" and low.contains("idle"):
				anim_idle = a
	var h := float(prof["h"])
	label = Label3D.new()
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.font_size = 30
	label.pixel_size = 0.0028
	label.outline_size = 8
	label.position = Vector3(0, h + 0.38, 0)
	add_child(label)

	body = StaticBody3D.new()
	body.collision_layer = 2
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.6, h + 0.1, 0.5)
	cs.shape = sh
	cs.position = Vector3(0, (h + 0.1) / 2.0, 0)
	body.add_child(cs)
	body.set_meta("kind", "customer")
	body.set_meta("cust", self)
	add_child(body)


func _face(target: Vector3) -> void:
	var tt := Vector3(target.x, position.y, target.z)
	if tt.distance_to(position) > 0.001:
		look_at(tt, Vector3.UP)


func order_text() -> String:
	var lines := PackedStringArray()
	for o in order:
		var p = main.P[main.pidx[o["id"]]]
		lines.append("%s x%d" % [p["n"], int(o["qty"])])
	return "\n".join(lines)


func say(txt: String, c: Color = Color(1, 1, 1)) -> void:
	label.text = txt
	label.modulate = c


func leave() -> void:
	state = "out"
	body.collision_layer = 0
	path = [Vector3(position.x, 0, 2.7), Vector3(exit_x, 0, 2.7)]


# ---------------- animation ----------------
func _play(a: String) -> void:
	if anim != null and a != "" and anim.current_animation != a:
		anim.play(a, 0.25)


func _animate(delta: float, walking: bool) -> void:
	t += delta
	if anim != null:
		_play(anim_walk if walking else anim_idle)
		return
	if rig.is_empty():
		return
	var swing := 0.0
	if walking:
		phase += delta * speed * 5.2
		swing = sin(phase)
	else:
		phase = lerpf(phase, roundf(phase / PI) * PI, minf(1.0, delta * 6.0))
		swing = sin(phase) * 0.2
	if rig.has("leg_l"):
		rig["leg_l"].rotation.x = swing * 0.42
		rig["leg_r"].rotation.x = -swing * 0.42
	if rig.has("arm_l"):
		var idle_arm := 0.0 if walking else sin(t * 1.3 + seed_t) * 0.03
		rig["arm_l"].rotation.x = -swing * 0.35 + idle_arm
		rig["arm_r"].rotation.x = swing * 0.35 - idle_arm
	if rig.has("hips"):
		rig["hips"].position.y = 0.86 + (absf(sin(phase)) * 0.025 if walking else 0.0)
	if rig.has("torso"):
		var br := 1.0 + sin(t * 2.0 + seed_t) * 0.008
		rig["torso"].scale = Vector3(1, br, 1)
	if rig.has("head"):
		if walking:
			rig["head"].rotation.y = 0.0
		else:
			rig["head"].rotation.y = sin(t * 0.45 + seed_t) * 0.35
	# chokh er polok
	if rig.has("eyes"):
		blink_t -= delta
		var sy := 1.0
		if blink_t < 0.0:
			sy = 0.1
			if blink_t < -0.12:
				blink_t = randf_range(2.0, 5.0)
		for e in rig["eyes"]:
			e.scale = Vector3(1, sy, 1)


func _process(delta: float) -> void:
	if main == null:
		return
	if state == "gallery":
		_animate(delta, false)
		return
	if main.paused:
		return
	if state == "wait":
		_animate(delta, false)
		patience -= delta
		var f := patience / max_patience
		if f > 0.5:
			label.modulate = Color(1, 1, 1)
		elif f > 0.25:
			label.modulate = Color(1, 0.85, 0.3)
		else:
			label.modulate = Color(1, 0.4, 0.35)
		if patience <= 0.0:
			main.customer_timeout(self)
		return
	if path.is_empty():
		if state == "in":
			state = "wait"
			_face(Vector3(position.x, 0, -5.0))
			label.text = order_text()
		else:
			queue_free()
		return
	var tg: Vector3 = path[0]
	var d := tg - position
	d.y = 0.0
	var dist := d.length()
	var stepv := speed * delta
	if dist <= stepv:
		position = Vector3(tg.x, 0, tg.z)
		path.pop_front()
	else:
		var dir := d / dist
		position += dir * stepv
		_face(position + dir)
		_animate(delta, true)
