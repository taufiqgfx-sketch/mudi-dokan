extends Node3D
# ============================================================
#  MUDI DOKAN SIMULATOR  -  v0.1 (testing build)
#  Sob kichu code diye banano: dokan, shelf, customer, UI.
#  Pore Blender model / asset diye shundor kora jabe.
# ============================================================

const Data = preload("res://scripts/data.gd")
const PlayerScript = preload("res://scripts/player.gd")
const CustomerScript = preload("res://scripts/customer.gd")
const CharBuilder = preload("res://scripts/char_builder.gd")

const SAVE_PATH_REAL := "user://mudi_dokan_save.json"
const SAVE_PATH_TEST := "user://mudi_dokan_autotest.json"
const MIN_PER_SEC := 2.0          # 1 second = 2 game minute (ekdin ~7 minute)
const DAY_START := 480.0          # 8:00
const DAY_CLOSE := 1320.0         # 22:00
const SPOT_X := [-1.6, 0.0, 1.6]  # counter er samne 3 jon customer dariye thakte pare
const LEVEL_XP := [0, 150, 400, 750, 1200, 1800, 999999]
const MAX_LEVEL := 6
const NOTES := [1, 2, 5, 10, 20, 50, 100, 200, 500, 1000]
const MAX_HAND := 12
const MAX_CARTONS := 16
const BACK_LV := [0.15, 0.6, 1.05, 1.5, 1.95]
const LEFT_LV := [0.4, 0.85, 1.3, 1.75]
const START_MONEY := 5000
const DEFAULT_NAME := "Ma Babar Doa Store"
const CUST_NAMES := [
	["Rahim Chacha", false], ["Karim Bhai", false], ["Salma Apa", true], ["Fatema Khala", true],
	["Jamal", false], ["Rina Bhabi", true], ["Babu", false], ["Shafiq Sir", false],
	["Nasrin Apa", true], ["Hasan Mama", false], ["Mitu", true], ["Rafiq Bhai", false],
	["Kamal Kaka", false], ["Shila", true], ["Tuhin", false], ["Ayesha Nani", true],
	["Sohel", false], ["Parvin Khala", true], ["Mokbul Chacha", false], ["Ruma", true],
]
const CONTROLS_TEXT := "WASD / Arrow: hata   |   Mouse: dekha   |   Shift: joldi hata\nE / Left click: nin, carton tolun, customer er hisab\nR / Right click: haater ekta jinish shelf e ferot\nQ: haat khali / carton namiye rakha\nTab: Mobile (order, dam, dokan er naam)   |   V: bahire theke dokan dekhun   |   Esc: menu"

const WALL := Color(0.56, 0.78, 0.74)
const DADO := Color(0.33, 0.55, 0.52)
const WOOD := Color(0.42, 0.26, 0.14)
const WOOD_L := Color(0.58, 0.39, 0.22)
const FLOOR := Color(0.52, 0.5, 0.47)
const TIN := Color(0.55, 0.57, 0.6)
const GOLD := Color(1, 0.85, 0.3)
const GREY := Color(0.7, 0.7, 0.7)

var P: Array = Data.PRODUCTS
var pidx := {}
var slot_of := {}
var mat_cache := {}

# ---- game state ----
var money := START_MONEY
var day := 1
var minutes := DAY_START
var rep := 50.0
var xp := 0
var level := 1
var shop_name := DEFAULT_NAME
var easy_mode := true
var stock := {}
var price := {}
var hand := {}
var carrying := ""
var carry_qty := 0
var cartons: Array = []
var deliveries: Array = []
var today := {}
var customers: Array = []
var spot_used: Array = [null, null, null]
var spawn_timer := 3.0
var paused := true
var started := false
var day_over := false
var open_panel := ""
var outside_view := false
var _t := 0.0
var orders_t := 0.0
var toast_t := 0.0
var newgame_confirm := false
var save_path := SAVE_PATH_REAL
var autotest := false
var at_t := 0.0
var at_days := 0

# ---- 3D nodes ----
var player
var cam_out: Camera3D
var sun: DirectionalLight3D
var env: Environment
var bulb: OmniLight3D
var fan: Node3D
var slots: Array = []
var sign_main: Label3D
var sign_inside: Label3D
var carry_mesh: MeshInstance3D
var look_target = null

# ---- UI nodes ----
var ui_root: Control
var hud: Control
var overlays := {}
var hud_name: Label
var hud_time: Label
var hud_money: Label
var hud_rep: Label
var orders_box: VBoxContainer
var tip_lbl: Label
var hand_lbl: Label
var hint_lbl: Label
var cross: Label
var toast_box: CenterContainer
var toast_lbl: Label
var tabs: TabContainer
var order_grid: GridContainer
var price_grid: GridContainer
var price_profit := {}
var phone_money: Label
var hisab_lbl: Label
var name_edit: LineEdit
var easy_chk: CheckBox
var newgame_btn: Button
var title_edit: LineEdit
var title_continue: Button
var dayend_lbl: Label
var co_cust = null
var co_items: Array = []
var co_total := 0
var co_change := 0
var co_title: Label
var co_lines: VBoxContainer
var co_total_lbl: Label
var co_paid_lbl: Label
var co_need_lbl: Label
var co_give_lbl: Label
var co_status: Label
var co_notes: GridContainer
var co_ok_btn: Button


# ============================================================
#  START
# ============================================================
func _ready() -> void:
	randomize()
	if OS.get_cmdline_user_args().has("--autotest"):
		autotest = true
		save_path = SAVE_PATH_TEST
	for i in range(P.size()):
		pidx[P[i]["id"]] = i
	_reset_state()
	_build_env()
	_build_shop()
	_build_exterior()
	_build_slots()
	_build_player()
	_build_ui()
	var loaded := _load_game()
	_refresh_all_slots()
	_update_signs()
	_update_light()
	_show_title(loaded)
	if autotest:
		print("[AUTOTEST] shuru")
		_open_gallery()
		print("[AUTOTEST] gallery: ", gallery_nodes.size(), " jon character banano holo")
		_close_gallery_nodes()
		_on_title_start.call_deferred(false)


func _reset_state() -> void:
	money = START_MONEY
	day = 1
	minutes = DAY_START
	rep = 50.0
	xp = 0
	level = 1
	shop_name = DEFAULT_NAME
	easy_mode = true
	stock = {}
	price = {}
	hand = {}
	carrying = ""
	carry_qty = 0
	for n in cartons:
		n.queue_free()
	cartons.clear()
	deliveries.clear()
	var uc := unlocked_count()
	for i in range(P.size()):
		var p = P[i]
		price[p["id"]] = int(p["b"])
		stock[p["id"]] = int(p["q"]) / 2 if i < uc else 0
	_reset_today()


func _reset_today() -> void:
	today = {"sales": 0, "cogs": 0, "served": 0, "angry": 0, "spent": 0, "costs": 0}


func unlocked_count() -> int:
	return mini(P.size(), 22 + 6 * (level - 1))


func req_level(i: int) -> int:
	if i < 22:
		return 1
	return 2 + floori((i - 22) / 6.0)


func _cost(p) -> int:
	return maxi(1, floori(float(p["b"]) * 0.8))


func _tk(n) -> String:
	var v := int(n)
	var neg := v < 0
	var s := str(absi(v))
	var out := ""
	while s.length() > 3:
		out = "," + s.substr(s.length() - 3, 3) + out
		s = s.substr(0, s.length() - 3)
	return ("-" if neg else "") + "Tk " + s + out


# ============================================================
#  3D HELPERS
# ============================================================
func _mat(c: Color, emissive: bool = false) -> StandardMaterial3D:
	var key := c.to_html() + ("e" if emissive else "")
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.roughness = 0.1
	if emissive:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = 2.5
	mat_cache[key] = m
	return m


func _col(parent: Node, size: Vector3, pos: Vector3) -> void:
	var sb := StaticBody3D.new()
	sb.collision_layer = 1
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = size
	cs.shape = sh
	sb.add_child(cs)
	sb.position = pos
	parent.add_child(sb)


func _box(parent: Node, size: Vector3, pos: Vector3, c: Color, collide: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = _mat(c)
	mi.position = pos
	parent.add_child(mi)
	if collide:
		_col(parent, size, pos)
	return mi


func _cyl(parent: Node, rt: float, rb: float, h: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	mi.mesh = cm
	mi.material_override = _mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sph(parent: Node, r: float, pos: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 16
	sm.rings = 8
	mi.mesh = sm
	mi.material_override = _mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi


func _text3d(parent: Node, t: String, pos: Vector3, fsize: int, psize: float, c: Color = Color(1, 1, 1)) -> Label3D:
	var l := Label3D.new()
	l.text = t
	l.font_size = fsize
	l.pixel_size = psize
	l.outline_size = 8
	l.modulate = c
	l.position = pos
	parent.add_child(l)
	return l


# ============================================================
#  WORLD
# ============================================================
func _build_env() -> void:
	env = Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.32, 0.52, 0.85)
	sm.sky_horizon_color = Color(0.78, 0.82, 0.86)
	sm.ground_horizon_color = Color(0.6, 0.6, 0.58)
	sm.ground_bottom_color = Color(0.3, 0.3, 0.28)
	sky.sky_material = sm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.ambient_light_energy = 0.6
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.ssao_enabled = true
	env.glow_enabled = true
	var we := WorldEnvironment.new()
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-42, 20, 0)
	sun.light_energy = 1.2
	sun.light_color = Color(1, 0.96, 0.88)
	sun.shadow_enabled = true
	add_child(sun)


func _build_shop() -> void:
	var s := Node3D.new()
	add_child(s)
	# mejhe, deyal, chad
	_box(s, Vector3(6.0, 0.04, 5.0), Vector3(0, 0.02, -2.5), FLOOR)
	_box(s, Vector3(0.15, 3.0, 5.2), Vector3(-3.05, 1.5, -2.5), WALL, true)
	_box(s, Vector3(0.15, 3.0, 5.2), Vector3(3.05, 1.5, -2.5), WALL, true)
	_box(s, Vector3(6.25, 3.0, 0.15), Vector3(0, 1.5, -5.05), WALL, true)
	_box(s, Vector3(0.02, 0.9, 4.9), Vector3(-2.965, 0.45, -2.5), DADO)
	_box(s, Vector3(0.02, 0.9, 4.9), Vector3(2.965, 0.45, -2.5), DADO)
	_box(s, Vector3(6.0, 0.9, 0.02), Vector3(0, 0.45, -4.965), DADO)
	_box(s, Vector3(6.6, 0.12, 5.5), Vector3(0, 3.06, -2.55), TIN)
	for k in range(22):
		_box(s, Vector3(0.05, 0.04, 5.2), Vector3(-2.9 + k * 0.276, 2.98, -2.5), TIN.darkened(0.25))
	# samner beam, khuti, gutano shutter
	var trim := Color(0.78, 0.72, 0.6)
	_box(s, Vector3(6.4, 0.3, 0.2), Vector3(0, 2.85, 0.0), trim)
	_box(s, Vector3(0.25, 3.0, 0.25), Vector3(-3.05, 1.5, 0.0), trim, true)
	_box(s, Vector3(0.25, 3.0, 0.25), Vector3(3.05, 1.5, 0.0), trim, true)
	var roll := _cyl(s, 0.12, 0.12, 5.9, Vector3(0, 2.6, 0.08), Color(0.45, 0.47, 0.5))
	roll.rotation.z = PI / 2.0
	# counter
	_box(s, Vector3(5.9, 0.9, 0.55), Vector3(0, 0.45, -0.62), WOOD, true)
	_box(s, Vector3(6.0, 0.05, 0.66), Vector3(0, 0.925, -0.62), WOOD_L)
	_box(s, Vector3(5.9, 0.55, 0.02), Vector3(0, 0.45, -0.335), Color(0.1, 0.45, 0.35))
	_box(s, Vector3(5.9, 0.06, 0.03), Vector3(0, 0.15, -0.33), Color(0.8, 0.2, 0.2))
	_build_counter_props(s)
	_build_shelves(s)
	_build_decor(s)


func _build_counter_props(s: Node3D) -> void:
	# cash box
	_box(s, Vector3(0.42, 0.16, 0.3), Vector3(-0.55, 1.03, -0.72), Color(0.25, 0.3, 0.36))
	_box(s, Vector3(0.2, 0.01, 0.03), Vector3(-0.55, 1.115, -0.72), Color(0.1, 0.1, 0.1))
	# daripalla (dari-palla)
	var b := Color(0.72, 0.6, 0.3)
	_box(s, Vector3(0.14, 0.05, 0.14), Vector3(0.65, 0.975, -0.65), b.darkened(0.3))
	_cyl(s, 0.015, 0.015, 0.45, Vector3(0.65, 1.2, -0.65), b)
	_box(s, Vector3(0.62, 0.02, 0.02), Vector3(0.65, 1.42, -0.65), b)
	for sx in [0.36, 0.94]:
		_cyl(s, 0.12, 0.1, 0.03, Vector3(sx, 1.1, -0.65), b)
		_cyl(s, 0.004, 0.004, 0.32, Vector3(sx, 1.26, -0.65), Color(0.2, 0.2, 0.2))
	# lozenge er boyam
	var candy := [Color(0.9, 0.2, 0.3), Color(0.95, 0.7, 0.1), Color(0.3, 0.7, 0.3), Color(0.4, 0.4, 0.9)]
	for k in range(4):
		var x := -2.45 + k * 0.3
		_cyl(s, 0.075, 0.075, 0.18, Vector3(x, 1.04, -0.6), candy[k])
		_cyl(s, 0.09, 0.09, 0.28, Vector3(x, 1.09, -0.6), Color(0.85, 0.95, 1.0, 0.28))
		_cyl(s, 0.095, 0.095, 0.03, Vector3(x, 1.245, -0.6), Color(0.85, 0.15, 0.15))
	# lal khata (baki er khata)
	_box(s, Vector3(0.24, 0.035, 0.32), Vector3(1.45, 0.968, -0.72), Color(0.7, 0.1, 0.12))
	_box(s, Vector3(0.02, 0.02, 0.2), Vector3(1.55, 0.99, -0.72), Color(0.1, 0.1, 0.5))


func _build_shelves(s: Node3D) -> void:
	# pichoner boro tak (6 column x 5 level)
	for lv in BACK_LV:
		_box(s, Vector3(5.5, 0.04, 0.48), Vector3(0, lv - 0.02, -4.65), WOOD)
	_box(s, Vector3(5.5, 0.04, 0.48), Vector3(0, 2.4, -4.65), WOOD)
	for c in range(7):
		_box(s, Vector3(0.04, 2.42, 0.48), Vector3(-2.7 + c * 0.9, 1.2, -4.65), WOOD)
	_box(s, Vector3(5.5, 2.42, 0.02), Vector3(0, 1.2, -4.9), WOOD_L.darkened(0.25))
	_col(s, Vector3(5.5, 2.4, 0.5), Vector3(0, 1.2, -4.65))
	# bam pasher tak (3 column x 4 level)
	for lv in LEFT_LV:
		_box(s, Vector3(0.42, 0.04, 2.7), Vector3(-2.75, lv - 0.02, -2.85), WOOD)
	_box(s, Vector3(0.42, 0.04, 2.7), Vector3(-2.75, 2.2, -2.85), WOOD)
	for c in range(4):
		_box(s, Vector3(0.42, 2.2, 0.04), Vector3(-2.75, 1.1, -4.2 + c * 0.9), WOOD)
	_col(s, Vector3(0.45, 2.2, 2.7), Vector3(-2.75, 1.1, -2.85))
	# dan pasher bosta rakhar macha
	_box(s, Vector3(1.35, 0.08, 2.95), Vector3(2.15, 0.04, -2.85), WOOD.darkened(0.2))
	_col(s, Vector3(1.35, 1.0, 2.95), Vector3(2.15, 0.5, -2.85))


func _build_decor(s: Node3D) -> void:
	# ceiling fan
	fan = Node3D.new()
	fan.position = Vector3(0, 2.82, -2.6)
	s.add_child(fan)
	_cyl(s, 0.02, 0.02, 0.16, Vector3(0, 2.92, -2.6), Color(0.3, 0.3, 0.3))
	_cyl(fan, 0.11, 0.11, 0.08, Vector3.ZERO, Color(0.85, 0.85, 0.8))
	for k in range(3):
		var piv := Node3D.new()
		piv.rotation.y = k * TAU / 3.0
		fan.add_child(piv)
		_box(piv, Vector3(0.75, 0.012, 0.13), Vector3(0.45, -0.01, 0), Color(0.82, 0.82, 0.78))
	# bulb
	_cyl(s, 0.006, 0.006, 0.35, Vector3(0, 2.83, -1.5), Color(0.1, 0.1, 0.1))
	_sph(s, 0.07, Vector3(0, 2.62, -1.5), Color(1, 0.9, 0.65)).material_override = _mat(Color(1, 0.9, 0.65), true)
	bulb = OmniLight3D.new()
	bulb.position = Vector3(0, 2.5, -1.6)
	bulb.omni_range = 7.0
	bulb.light_energy = 1.4
	bulb.light_color = Color(1, 0.86, 0.62)
	bulb.shadow_enabled = true
	s.add_child(bulb)
	# tube light
	_box(s, Vector3(1.2, 0.05, 0.05), Vector3(0, 2.88, -4.93), Color(0.95, 1, 1)).material_override = _mat(Color(0.95, 1, 1), true)
	var tube := OmniLight3D.new()
	tube.position = Vector3(0, 2.6, -4.0)
	tube.omni_range = 6.0
	tube.light_energy = 1.1
	tube.light_color = Color(0.92, 0.97, 1)
	s.add_child(tube)
	# bhitorer sign
	sign_inside = _text3d(s, "", Vector3(0, 2.63, -4.88), 64, 0.0042, GOLD)
	# "Baki chahiya lojja diben na" :)
	_box(s, Vector3(0.02, 0.55, 1.7), Vector3(2.96, 2.15, -2.9), Color(0.98, 0.85, 0.2))
	var bk := _text3d(s, "BAKI CHAHIYA\nLOJJA DIBEN NA", Vector3(2.94, 2.15, -2.9), 48, 0.0042, Color(0.7, 0.05, 0.05))
	bk.rotation.y = -PI / 2.0
	bk.outline_size = 0
	# calendar
	_box(s, Vector3(0.02, 0.5, 0.38), Vector3(-2.96, 1.75, -1.15), Color(0.97, 0.97, 0.95))
	_box(s, Vector3(0.025, 0.12, 0.38), Vector3(-2.958, 1.94, -1.15), Color(0.8, 0.1, 0.1))
	var cal := _text3d(s, "2026", Vector3(-2.94, 1.7, -1.15), 64, 0.0035, Color(0.1, 0.1, 0.1))
	cal.rotation.y = PI / 2.0
	cal.outline_size = 0
	# chips er jhulonto mala
	var bright := [Color(0.9, 0.2, 0.2), Color(0.95, 0.75, 0.1), Color(0.2, 0.6, 0.9), Color(0.2, 0.7, 0.3), Color(0.9, 0.4, 0.1)]
	for sx in [-2.75, -2.45, 2.45, 2.75]:
		_cyl(s, 0.004, 0.004, 1.1, Vector3(sx, 2.15, -0.15), Color(0.2, 0.2, 0.2))
		for k in range(7):
			_box(s, Vector3(0.15, 0.13, 0.02), Vector3(sx, 2.6 - k * 0.15, -0.15), bright[(k + int(sx * 10)) % bright.size()])


func _build_exterior() -> void:
	var e := Node3D.new()
	add_child(e)
	_box(e, Vector3(90, 0.1, 70), Vector3(0, -0.06, 10), Color(0.4, 0.42, 0.32))
	_box(e, Vector3(90, 0.06, 1.9), Vector3(0, 0.0, 0.95), Color(0.6, 0.45, 0.4))
	_box(e, Vector3(90, 0.04, 8.0), Vector3(0, 0.0, 5.9), Color(0.22, 0.22, 0.24))
	for k in range(-11, 12):
		_box(e, Vector3(1.5, 0.01, 0.12), Vector3(k * 4.0, 0.025, 5.9), Color(0.9, 0.9, 0.8))
	# upore dotola building (janala soho)
	_box(e, Vector3(44, 3.2, 5.6), Vector3(0, 4.72, -2.6), Color(0.86, 0.8, 0.68))
	for k in range(-10, 11):
		var wx := k * 2.0
		_box(e, Vector3(1.0, 1.2, 0.05), Vector3(wx, 4.9, 0.21), Color(0.15, 0.2, 0.25))
		_box(e, Vector3(1.1, 0.06, 0.12), Vector3(wx, 4.26, 0.24), Color(0.2, 0.45, 0.35))
	# pasher dokan
	_neighbor(e, -4.75, 3.1, Color(0.85, 0.65, 0.55), "")
	_neighbor(e, 4.75, 3.1, Color(0.7, 0.78, 0.85), "")
	_neighbor(e, -9.45, 6.2, Color(0.9, 0.85, 0.6), "SHAPLA PHARMACY")
	_neighbor(e, 9.45, 6.2, Color(0.75, 0.85, 0.7), "RAHMAN TAILORS")
	_neighbor(e, -15.7, 6.2, Color(0.8, 0.7, 0.85), "NOTUN TEA STALL")
	_neighbor(e, 15.7, 6.2, Color(0.9, 0.75, 0.6), "BISMILLAH HOTEL")
	# amader signboard
	_box(e, Vector3(6.4, 0.95, 0.1), Vector3(0, 3.6, 0.2), Color(0.0, 0.42, 0.3))
	_box(e, Vector3(6.5, 0.06, 0.12), Vector3(0, 4.08, 0.2), Color(0.8, 0.1, 0.12))
	_box(e, Vector3(6.5, 0.06, 0.12), Vector3(0, 3.12, 0.2), Color(0.8, 0.1, 0.12))
	_sph(e, 0.2, Vector3(-2.85, 3.6, 0.27), Color(0.85, 0.1, 0.12)).scale = Vector3(1, 1, 0.2)
	sign_main = _text3d(e, "", Vector3(0.15, 3.68, 0.27), 110, 0.004, Color(1, 1, 1))
	_text3d(e, "Mudi Dokan  -  Ekhane sob paowa jay", Vector3(0.15, 3.3, 0.27), 40, 0.004, GOLD)
	# biddut er khuti
	_cyl(e, 0.07, 0.1, 7.0, Vector3(4.1, 3.5, 1.7), Color(0.6, 0.6, 0.6))
	_box(e, Vector3(1.4, 0.08, 0.08), Vector3(4.1, 6.6, 1.7), Color(0.4, 0.4, 0.4))
	# rastar opare gach
	for k in range(-4, 5):
		var tx := k * 6.0 + 1.5
		_cyl(e, 0.15, 0.2, 2.4, Vector3(tx, 1.2, 12.0), Color(0.4, 0.27, 0.15))
		_sph(e, 1.5, Vector3(tx, 3.2, 12.0), Color(0.2, 0.5, 0.22))


func _neighbor(e: Node3D, x: float, w: float, c: Color, title: String) -> void:
	_box(e, Vector3(w, 3.1, 5.4), Vector3(x, 1.55, -2.6), c)
	if title == "":
		_box(e, Vector3(w * 0.4, 1.0, 0.05), Vector3(x, 1.7, 0.12), Color(0.15, 0.2, 0.25))
		return
	_box(e, Vector3(w - 0.4, 2.6, 0.06), Vector3(x, 1.3, 0.12), Color(0.55, 0.57, 0.6))
	for k in range(12):
		_box(e, Vector3(w - 0.4, 0.02, 0.08), Vector3(x, 0.15 + k * 0.21, 0.13), Color(0.4, 0.42, 0.45))
	_box(e, Vector3(w - 0.2, 0.8, 0.1), Vector3(x, 3.55, 0.2), c.darkened(0.45))
	_text3d(e, title, Vector3(x, 3.55, 0.27), 90, 0.0045, Color(1, 1, 1))


# ============================================================
#  SHELF SLOTS (50 ta product er jaiga)
# ============================================================
func _build_slots() -> void:
	var shelf_pos: Array = []
	for lvi in [2, 1, 3, 0, 4]:
		for c in range(6):
			shelf_pos.append({"p": Vector3(-2.25 + c * 0.9, BACK_LV[lvi], -4.62), "r": 0.0, "k": "back"})
	for lvi in [1, 2, 0, 3]:
		for c in range(3):
			shelf_pos.append({"p": Vector3(-2.72, LEFT_LV[lvi], -3.75 + c * 0.9), "r": PI / 2.0, "k": "left"})
	var sack_pos: Array = []
	for z in [-1.8, -2.5, -3.2, -3.9]:
		for x in [1.85, 2.45]:
			sack_pos.append({"p": Vector3(x, 0.08, z), "r": 0.0, "k": "sack"})
	var si := 0
	var ki := 0
	for i in range(P.size()):
		var d
		if P[i]["t"] == "sack":
			d = sack_pos[ki]
			ki += 1
		else:
			d = shelf_pos[si]
			si += 1
		_make_slot(i, d)


func _make_slot(i: int, d) -> void:
	var p = P[i]
	var n := Node3D.new()
	add_child(n)
	n.position = d["p"]
	n.rotation.y = d["r"]
	var vis := Node3D.new()
	n.add_child(vis)
	var is_sack: bool = d["k"] == "sack"
	var tag := Label3D.new()
	tag.outline_size = 6
	if is_sack:
		tag.font_size = 30
		tag.pixel_size = 0.0025
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.position = Vector3(0, 1.0, 0)
	else:
		tag.font_size = 26
		tag.pixel_size = 0.0022
		tag.position = Vector3(0, -0.07, 0.25)
	n.add_child(tag)
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	if is_sack:
		sh.size = Vector3(0.6, 0.9, 0.6)
		cs.position = Vector3(0, 0.45, 0)
	else:
		sh.size = Vector3(0.86, 0.42, 0.44)
		cs.position = Vector3(0, 0.21, 0)
	cs.shape = sh
	sb.add_child(cs)
	sb.set_meta("kind", "slot")
	sb.set_meta("idx", i)
	n.add_child(sb)
	slots.append({"node": n, "vis": vis, "tag": tag, "k": d["k"]})
	slot_of[p["id"]] = i


func _refresh_all_slots() -> void:
	for i in range(slots.size()):
		_refresh_slot(i)


func _refresh_slot(i: int) -> void:
	var s = slots[i]
	var p = P[i]
	var id: String = p["id"]
	var vis: Node3D = s["vis"]
	for ch in vis.get_children():
		vis.remove_child(ch)
		ch.queue_free()
	var st: int = int(stock.get(id, 0))
	var c := Color.html(p["c"])
	var locked := i >= unlocked_count()
	var tag: Label3D = s["tag"]
	if locked:
		tag.text = "%s\nLOCKED (Lv %d)" % [p["n"], req_level(i)]
		tag.modulate = Color(0.6, 0.6, 0.6)
	elif st <= 0:
		tag.text = "%s\nTk %d  SHESH!" % [p["n"], int(price[id])]
		tag.modulate = Color(1, 0.45, 0.4)
	else:
		tag.text = "%s\nTk %d" % [p["n"], int(price[id])]
		tag.modulate = Color(1, 1, 0.9)
	if locked:
		if p["t"] == "sack":
			_vis_sack(vis, 0, p, c)
		return
	match String(p["t"]):
		"sack":
			_vis_sack(vis, st, p, c)
		"packet":
			_vis_items(vis, mini(st, 12), 6, "box", Vector3(0.11, 0.17, 0.05), c)
		"bottle":
			_vis_items(vis, mini(st, 12), 6, "bottle", Vector3(0.04, 0.24, 0), c)
		"can":
			_vis_items(vis, mini(st, 12), 6, "bottle", Vector3(0.045, 0.11, 0), c)
		"small":
			_vis_items(vis, mini(st, 24), 8, "box", Vector3(0.07, 0.06, 0.07), c)
		"egg":
			_vis_eggs(vis, st)


func _vis_items(vis: Node3D, count: int, per_row: int, kind: String, sz: Vector3, c: Color) -> void:
	var step := 0.8 / per_row
	var k := 0
	for r in range(3):
		for col in range(per_row):
			if k >= count:
				return
			var x := -0.4 + step * 0.5 + col * step
			var z := 0.1 - r * 0.13
			if kind == "box":
				_box(vis, sz, Vector3(x, sz.y / 2.0, z), c)
			else:
				_cyl(vis, sz.x, sz.x, sz.y, Vector3(x, sz.y / 2.0, z), c)
				_cyl(vis, sz.x * 0.45, sz.x * 0.45, 0.03, Vector3(x, sz.y + 0.015, z), c.darkened(0.5))
			k += 1


func _vis_eggs(vis: Node3D, st: int) -> void:
	var trays := mini(ceili(st / 7.0), 4)
	for t in range(trays):
		var x := -0.18 if t % 2 == 0 else 0.18
		var y := floori(t / 2.0) * 0.07
		_box(vis, Vector3(0.32, 0.04, 0.3), Vector3(x, y + 0.02, 0), Color(0.75, 0.68, 0.58))
		for e in range(6):
			var ex := x - 0.09 + (e % 3) * 0.09
			var ez := -0.06 + floori(e / 3.0) * 0.12
			_sph(vis, 0.028, Vector3(ex, y + 0.065, ez), Color(0.93, 0.85, 0.7))


func _vis_sack(vis: Node3D, st: int, p, c: Color) -> void:
	_cyl(vis, 0.27, 0.3, 0.6, Vector3(0, 0.3, 0), Color(0.72, 0.6, 0.42))
	_cyl(vis, 0.3, 0.3, 0.07, Vector3(0, 0.6, 0), Color(0.62, 0.5, 0.34))
	if st <= 0:
		return
	var fill := clampf(st / float(p["q"]), 0.15, 1.2)
	var heap := _sph(vis, 0.26, Vector3(0, 0.6, 0), c)
	heap.scale = Vector3(1, 0.25 + 0.4 * fill, 1)
	if p["id"] == "peyaj" or p["id"] == "alu":
		for k in range(7):
			_sph(vis, 0.06, Vector3(cos(k * 0.9) * 0.13, 0.62 + 0.1 * fill, sin(k * 0.9) * 0.13), c.darkened(0.12))


func _where(i: int) -> String:
	var k: String = slots[i]["k"]
	if k == "back":
		return "pichoner boro tak"
	if k == "left":
		return "bam pasher tak"
	return "dan pasher bosta"


# ============================================================
#  PLAYER + CAMERA
# ============================================================
func _build_player() -> void:
	player = PlayerScript.new()
	add_child(player)
	player.position = Vector3(0, 0.9, -2.2)
	carry_mesh = MeshInstance3D.new()
	var bm := BoxMesh.new()
	bm.size = Vector3(0.36, 0.24, 0.28)
	carry_mesh.mesh = bm
	carry_mesh.material_override = _mat(Color(0.72, 0.55, 0.35))
	carry_mesh.position = Vector3(0.28, -0.34, -0.55)
	carry_mesh.visible = false
	player.cam.add_child(carry_mesh)
	cam_out = Camera3D.new()
	cam_out.fov = 65.0
	add_child(cam_out)
	cam_out.position = Vector3(0, 2.3, 8.0)
	cam_out.look_at(Vector3(0, 2.0, -1.5), Vector3.UP)
	cam_out.make_current()


func _toggle_outside() -> void:
	outside_view = not outside_view
	if outside_view:
		cam_out.position = Vector3(0, 2.3, 8.0)
		cam_out.look_at(Vector3(0, 2.0, -1.5), Vector3.UP)
		cam_out.make_current()
	else:
		player.cam.make_current()
	_set_panel("")


# ============================================================
#  MAIN LOOP
# ============================================================
func _process(delta: float) -> void:
	_t += delta
	if fan:
		fan.rotation.y += delta * 9.0
	if toast_t > 0.0:
		toast_t -= delta
		if toast_t <= 0.0:
			toast_box.visible = false
	if open_panel == "title":
		cam_out.position = Vector3(sin(_t * 0.25) * 2.5, 2.3, 8.0)
		cam_out.look_at(Vector3(0, 2.0, -1.5), Vector3.UP)
	elif open_panel == "gallery":
		_gallery_cam(delta)
	if autotest:
		_autotest_step(delta)
	if not started or paused:
		return
	minutes += delta * MIN_PER_SEC
	# delivery
	var k := deliveries.size() - 1
	while k >= 0:
		deliveries[k]["t"] -= delta
		if deliveries[k]["t"] <= 0.0:
			var did: String = deliveries[k]["id"]
			deliveries.remove_at(k)
			_spawn_carton(did, int(P[pidx[did]]["q"]))
			toast("Delivery chole asche: %s er carton (samner dike)" % P[pidx[did]]["n"])
		k -= 1
	# customer
	if minutes < DAY_CLOSE - 30.0:
		spawn_timer -= delta
		if spawn_timer <= 0.0:
			_spawn_customer()
			spawn_timer = _next_spawn_interval()
	elif minutes >= DAY_CLOSE:
		if customers.is_empty():
			_end_day()
		elif minutes >= DAY_CLOSE + 45.0:
			for c in customers.duplicate():
				c.say("Dokan bondho? Accha, kal ashbo.")
				_customer_leave(c)
	orders_t -= delta
	if orders_t <= 0.0:
		orders_t = 0.5
		_refresh_orders()
	_update_hud()
	_update_light()


func _physics_process(_delta: float) -> void:
	look_target = null
	if started and open_panel == "" and not outside_view:
		var cam: Camera3D = player.cam
		var from := cam.global_position
		var to := from - cam.global_transform.basis.z * 2.7
		var q := PhysicsRayQueryParameters3D.create(from, to, 2)
		var res := get_world_3d().direct_space_state.intersect_ray(q)
		if not res.is_empty():
			var col = res["collider"]
			if col != null and col.has_meta("kind"):
				look_target = col
	if started:
		_update_tooltip()


func _next_spawn_interval() -> float:
	var h := minutes / 60.0
	var f := 1.0
	if (h >= 8.0 and h < 10.5) or (h >= 17.0 and h < 20.5):
		f = 0.65
	elif h >= 12.0 and h < 15.0:
		f = 1.25
	var base := lerpf(26.0, 11.0, rep / 100.0)
	return base * f * randf_range(0.75, 1.3)


func _update_light() -> void:
	var h := minutes / 60.0
	var e := 1.0
	if h < 9.0:
		e = lerpf(0.6, 1.0, clampf(h - 8.0, 0.0, 1.0))
	elif h > 17.0:
		e = clampf(1.0 - (h - 17.0) / 2.0, 0.04, 1.0)
	sun.light_energy = e * 1.2
	env.background_energy_multiplier = maxf(e, 0.08)
	env.ambient_light_energy = maxf(e * 0.6, 0.15)
	bulb.light_energy = 1.4 if e > 0.5 else 2.6


# ============================================================
#  INPUT
# ============================================================
func _input(event) -> void:
	if open_panel == "gallery" and event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_WHEEL_UP:
			gal_dist -= 0.3
		elif event.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			gal_dist += 0.3
		return
	if not started:
		return
	if event is InputEventKey and event.pressed and not event.echo:
		if event.physical_keycode == KEY_TAB:
			if open_panel == "":
				_open_phone()
			elif open_panel == "phone":
				_set_panel("")
			get_viewport().set_input_as_handled()
		elif event.physical_keycode == KEY_ESCAPE:
			if open_panel == "":
				_set_panel("pause")
			elif open_panel == "phone" or open_panel == "pause":
				_set_panel("")
			elif open_panel == "checkout":
				_close_checkout()
			get_viewport().set_input_as_handled()


func _unhandled_input(event) -> void:
	if not started or open_panel != "":
		return
	if event is InputEventMouseButton and event.pressed:
		if outside_view:
			return
		if Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
			return
		if event.button_index == MOUSE_BUTTON_LEFT:
			_interact()
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			_put_back_one()
	elif event is InputEventKey and event.pressed and not event.echo:
		var kc = event.physical_keycode
		if kc == KEY_V:
			_toggle_outside()
		elif outside_view:
			return
		elif kc == KEY_E:
			_interact()
		elif kc == KEY_R:
			_put_back_one()
		elif kc == KEY_Q:
			_drop_all()
		elif kc == KEY_P:
			_open_phone()


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST and started:
		_save_game()


# ============================================================
#  INTERACTION
# ============================================================
func _interact() -> void:
	if look_target == null or not is_instance_valid(look_target):
		return
	var kind = look_target.get_meta("kind")
	if kind == "slot":
		_slot_interact(int(look_target.get_meta("idx")))
	elif kind == "carton":
		_pick_carton(look_target.get_meta("cnode"))
	elif kind == "customer":
		var c = look_target.get_meta("cust")
		if is_instance_valid(c) and c.state == "wait":
			_open_checkout(c)


func _hand_count() -> int:
	var n := 0
	for id in hand:
		n += int(hand[id])
	return n


func _slot_interact(i: int) -> void:
	var p = P[i]
	var id: String = p["id"]
	if i >= unlocked_count():
		toast("%s ekhono LOCKED. Level %d e khulbe." % [p["n"], req_level(i)])
		return
	if carrying != "":
		if carrying == id:
			stock[id] = int(stock[id]) + carry_qty
			toast("%s sajano holo (+%d). Ekhon stock %d." % [p["n"], carry_qty, stock[id]])
			carrying = ""
			carry_qty = 0
			carry_mesh.visible = false
			_refresh_slot(i)
		else:
			var ci: int = slot_of[carrying]
			toast("Eta %s er jaiga. Carton e %s ache -> %s e rakhun." % [p["n"], P[ci]["n"], _where(ci)])
		return
	if int(stock[id]) <= 0:
		toast("%s shesh! Tab chepe mobile theke order din." % p["n"])
		return
	if _hand_count() >= MAX_HAND:
		toast("Haat bhora! Age customer ke din, ba Q chepe ferot rakhun.")
		return
	stock[id] = int(stock[id]) - 1
	hand[id] = int(hand.get(id, 0)) + 1
	_refresh_slot(i)


func _put_back_one() -> void:
	if look_target == null or not is_instance_valid(look_target):
		return
	if look_target.get_meta("kind") != "slot":
		return
	var i := int(look_target.get_meta("idx"))
	var id: String = P[i]["id"]
	if int(hand.get(id, 0)) <= 0:
		toast("Haate %s nai." % P[i]["n"])
		return
	hand[id] = int(hand[id]) - 1
	if hand[id] <= 0:
		hand.erase(id)
	stock[id] = int(stock[id]) + 1
	_refresh_slot(i)


func _drop_all() -> void:
	if carrying != "":
		_spawn_carton(carrying, carry_qty)
		toast("Carton namiye rakha holo.")
		carrying = ""
		carry_qty = 0
		carry_mesh.visible = false
		return
	if hand.is_empty():
		return
	for id in hand.keys():
		stock[id] = int(stock[id]) + int(hand[id])
		_refresh_slot(slot_of[id])
	hand.clear()
	toast("Haater sob jinish shelf e ferot rakha holo.")


# ============================================================
#  CARTON / DELIVERY
# ============================================================
func _spawn_carton(id: String, qty: int) -> void:
	var p = P[pidx[id]]
	var n := Node3D.new()
	add_child(n)
	n.set_meta("pid", id)
	n.set_meta("qty", qty)
	_box(n, Vector3(0.46, 0.3, 0.36), Vector3(0, 0.15, 0), Color(0.72, 0.55, 0.35))
	_box(n, Vector3(0.47, 0.02, 0.08), Vector3(0, 0.305, 0), Color(0.88, 0.78, 0.52))
	_box(n, Vector3(0.1, 0.1, 0.005), Vector3(-0.15, 0.2, -0.183), Color.html(p["c"]))
	var l := _text3d(n, "%s\n%d ta" % [p["n"], qty], Vector3(0.03, 0.15, -0.185), 22, 0.0017, Color(0.1, 0.07, 0.03))
	l.rotation.y = PI
	l.outline_size = 0
	var sb := StaticBody3D.new()
	sb.collision_layer = 2
	sb.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sh := BoxShape3D.new()
	sh.size = Vector3(0.46, 0.3, 0.36)
	cs.shape = sh
	cs.position = Vector3(0, 0.15, 0)
	sb.add_child(cs)
	sb.set_meta("kind", "carton")
	sb.set_meta("cnode", n)
	n.add_child(sb)
	cartons.append(n)
	_layout_cartons()


func _layout_cartons() -> void:
	for k in range(cartons.size()):
		var n: Node3D = cartons[k]
		n.position = Vector3(-2.2 + (k % 6) * 0.5, floori(k / 6.0) * 0.31, -1.3)


func _pick_carton(n) -> void:
	if n == null or not is_instance_valid(n):
		return
	if carrying != "":
		toast("Age hater carton ta sajan (ba Q chepe namiye rakhun).")
		return
	if not hand.is_empty():
		toast("Age haat khali korun (Q), tarpor carton tolun.")
		return
	carrying = n.get_meta("pid")
	carry_qty = int(n.get_meta("qty"))
	cartons.erase(n)
	n.queue_free()
	_layout_cartons()
	carry_mesh.visible = true
	var i: int = slot_of[carrying]
	toast("%s er carton nilen. %s e niye giye E chapun." % [P[i]["n"], _where(i)])


func _buy(id: String) -> void:
	var p = P[pidx[id]]
	var cost := _cost(p) * int(p["q"])
	if money < cost:
		toast("Taka nai! %s lagbe." % _tk(cost))
		_update_phone_money()
		return
	if cartons.size() + deliveries.size() + (1 if carrying != "" else 0) >= MAX_CARTONS:
		toast("Ar jaiga nai. Age carton gula shelf e sajan.")
		return
	money -= cost
	today["spent"] += cost
	deliveries.append({"id": id, "t": 3.0})
	toast("%s er carton order holo (%s). Ektu pore delivery ashbe." % [p["n"], _tk(cost)])
	_update_phone_money()


# ============================================================
#  CUSTOMER
# ============================================================
func _spawn_customer() -> void:
	var free: Array = []
	for s in range(3):
		if spot_used[s] == null:
			free.append(s)
	if free.is_empty():
		return
	var used: Array = []
	for c0 in customers:
		used.append(c0.cid)
	var pool: Array = []
	for pr in CharBuilder.CHARACTERS:
		if not used.has(pr["id"]):
			pool.append(pr)
	if pool.is_empty():
		return
	var prof: Dictionary = pool.pick_random()
	var ord := _gen_order(prof)
	if ord.is_empty():
		return
	var s: int = free.pick_random()
	var c = CustomerScript.new()
	add_child(c)
	c.setup(self, prof, ord, SPOT_X[s], s, [-14.0, 14.0].pick_random())
	spot_used[s] = c
	customers.append(c)


func _gen_order(prof: Dictionary) -> Array:
	var n := 1
	var r := randf()
	var age: String = prof["age"]
	var kid := age == "boy" or age == "girl"
	if r > 0.45:
		n = 2
	if r > 0.82 and not kid:
		n = 3
	var likes: Array = []
	for lid in prof.get("likes", []):
		if pidx.has(lid) and pidx[lid] < unlocked_count():
			likes.append(lid)
	var ids: Array = []
	var ord: Array = []
	for k in range(n):
		var i := -1
		var cand: Array = []
		for lid in likes:
			if not ids.has(lid):
				cand.append(lid)
		if not cand.is_empty() and (kid or randf() < 0.7):
			i = pidx[cand.pick_random()]
		elif not kid:
			i = _weighted_pick(ids)
		if i < 0:
			break
		var id: String = P[i]["id"]
		ids.append(id)
		var mx := 3 if int(P[i]["pop"]) >= 4 else 2
		if kid:
			mx = 2
		ord.append({"id": id, "qty": randi_range(1, mx)})
	return ord


func _weighted_pick(exclude: Array) -> int:
	var uc := unlocked_count()
	var total := 0
	for i in range(uc):
		if not exclude.has(P[i]["id"]):
			total += int(P[i]["pop"])
	if total <= 0:
		return -1
	var r := randi_range(1, total)
	for i in range(uc):
		if exclude.has(P[i]["id"]):
			continue
		r -= int(P[i]["pop"])
		if r <= 0:
			return i
	return -1


func customer_timeout(c) -> void:
	rep = clampf(rep - 3.0, 0.0, 100.0)
	today["angry"] += 1
	c.say("Dhur! Eto deri! Ar ashbo na.", Color(1, 0.4, 0.35))
	toast("%s rag kore chole gelo! (Sunam -3)" % c.cname)
	_customer_leave(c)


func _customer_leave(c) -> void:
	if c.spot >= 0 and c.spot < 3 and spot_used[c.spot] == c:
		spot_used[c.spot] = null
	customers.erase(c)
	c.leave()


# ============================================================
#  CHECKOUT (hisab + ferot taka)
# ============================================================
func _open_checkout(c) -> void:
	co_cust = c
	co_change = 0
	co_status.text = ""
	_compute_checkout()
	_set_panel("checkout")


func _compute_checkout() -> void:
	var c = co_cust
	for ch in co_lines.get_children():
		co_lines.remove_child(ch)
		ch.queue_free()
	co_items = []
	co_total = 0
	for o in c.order:
		var id: String = o["id"]
		var p = P[pidx[id]]
		var qty := int(o["qty"])
		var have := int(hand.get(id, 0))
		var give := mini(have, qty)
		var pr := int(price[id])
		var status := "ok"
		var txt := ""
		if give <= 0:
			status = "missing"
			txt = "%s x%d   -   haate nai" % [p["n"], qty]
		else:
			if not c.refuse.has(id):
				var ratio := float(pr) / float(p["b"])
				var chance := clampf((ratio - 1.15) * 2.5, 0.0, 0.95)
				c.refuse[id] = randf() < chance
			if c.refuse[id]:
				status = "refused"
				txt = "%s   -   'Eto dam?! Bazare %s. Nibo na.'" % [p["n"], _tk(p["b"])]
			else:
				co_total += give * pr
				txt = "%s   %d x %s = %s" % [p["n"], give, _tk(pr), _tk(give * pr)]
				if give < qty:
					txt += "   (chaise %d, ache %d)" % [qty, give]
		co_items.append({"id": id, "qty": qty, "give": give, "status": status, "price": pr})
		var col := Color(0.8, 1, 0.8) if status == "ok" else Color(1, 0.6, 0.5)
		co_lines.add_child(_lbl(txt, 18, col))
	if c.paid_total != co_total:
		c.paid = _gen_paid(co_total)
		c.paid_total = co_total
	co_title.text = c.cname + " er hisab"
	_update_co_labels()


func _gen_paid(total: int) -> int:
	if total <= 0:
		return 0
	var opts: Array = [total]
	for m in [10, 20, 50, 100, 500, 1000]:
		var v: int = ceili(total / float(m)) * m
		if not opts.has(v):
			opts.append(v)
	if total < 500 and not opts.has(500):
		opts.append(500)
	if total < 1000 and not opts.has(1000):
		opts.append(1000)
	return opts.pick_random()


func _update_co_labels() -> void:
	var c = co_cust
	co_total_lbl.text = "Mot dam: " + _tk(co_total)
	var has_sale := co_total > 0
	co_paid_lbl.visible = has_sale
	co_need_lbl.visible = has_sale
	co_give_lbl.visible = has_sale
	co_notes.visible = has_sale
	if not has_sale:
		co_ok_btn.text = "Bidai din (kichu nai)"
		co_status.text = "Haate customer er kono jinish nai. Shelf theke niye ashun, ba bidai din (Sunam kombe)."
		return
	co_ok_btn.text = "Dao (bikri shesh)"
	var need: int = c.paid - co_total
	co_paid_lbl.text = "Customer dilo: " + _tk(c.paid)
	if easy_mode:
		co_need_lbl.text = "Ferot dite hobe: " + _tk(need)
	else:
		co_need_lbl.text = "Ferot dite hobe: ??? (nije hisab korun)"
	co_give_lbl.text = "Apni ferot dicchen: " + _tk(co_change)


func _add_change(n: int) -> void:
	co_change += n
	co_status.text = ""
	_update_co_labels()


func _clear_change() -> void:
	co_change = 0
	_update_co_labels()


func _close_checkout() -> void:
	co_cust = null
	_set_panel("")


func _co_confirm() -> void:
	var c = co_cust
	if c == null or not is_instance_valid(c):
		_close_checkout()
		return
	if co_total <= 0:
		rep = clampf(rep - 2.0, 0.0, 100.0)
		today["angry"] += 1
		c.say("Kichui nai? Onno dokan e jai...", Color(1, 0.6, 0.4))
		_customer_leave(c)
		_close_checkout()
		toast("Customer khali haate gelo (Sunam -2)")
		return
	var need: int = c.paid - co_total
	if co_change < need:
		co_status.text = "%s: 'Bhai, ferot kom disen! Aro %s din.'" % [c.cname, _tk(need - co_change)]
		return
	var excess := co_change - need
	money += c.paid - co_change
	var sold := 0
	var cogs := 0
	var missing := 0
	var refused := 0
	var cheap := false
	for it in co_items:
		var id: String = it["id"]
		var p = P[pidx[id]]
		if it["status"] == "ok":
			var g: int = it["give"]
			hand[id] = int(hand[id]) - g
			if hand[id] <= 0:
				hand.erase(id)
			cogs += _cost(p) * g
			sold += g
			if g < int(it["qty"]):
				missing += 1
			if int(it["price"]) < int(p["b"]) * 0.95:
				cheap = true
		elif it["status"] == "missing":
			missing += 1
		else:
			refused += 1
	today["sales"] += co_total
	today["cogs"] += cogs
	today["served"] += 1
	var d := 1.0 - missing * 1.5 - refused * 2.0
	if cheap:
		d += 1.0
	if excess > 0:
		d += 0.5
	if c.patience > c.max_patience * 0.5:
		d += 1.0
	rep = clampf(rep + d, 0.0, 100.0)
	xp += 4 + sold
	if d >= 1.5:
		c.say("Dhonnobad bhai!", Color(0.6, 1, 0.6))
	elif d >= 0.0:
		c.say("Accha, thik ache.", Color(1, 1, 1))
	else:
		c.say("Sob to pelam na...", Color(1, 0.7, 0.4))
	var msg := "Bikri: %s" % _tk(co_total)
	if excess > 0:
		msg += "  (beshi ferot disen %s!)" % _tk(excess)
	toast(msg)
	_customer_leave(c)
	_close_checkout()
	_check_level()


func _check_level() -> void:
	var up := false
	while level < MAX_LEVEL and xp >= LEVEL_XP[level]:
		level += 1
		up = true
	if up:
		var names := PackedStringArray()
		for i in range(P.size()):
			if req_level(i) == level:
				names.append(P[i]["n"])
		toast("LEVEL UP! Level %d. Notun item: %s" % [level, ", ".join(names)], 7.0)
		_refresh_all_slots()


# ============================================================
#  DIN SHESH
# ============================================================
func _end_day() -> void:
	if day_over:
		return
	day_over = true
	var costs := 200 + 50 + 30 * (level - 1)
	money -= costs
	today["costs"] = costs
	var gross: int = int(today["sales"]) - int(today["cogs"])
	var net: int = gross - costs
	var t := "Din %d shesh!\n\n" % day
	t += "Bikri:                    %s\n" % _tk(today["sales"])
	t += "Mal er kroy mullo:        %s\n" % _tk(today["cogs"])
	t += "Mot lav:                  %s\n" % _tk(gross)
	t += "Dokan bhara + current bill: %s\n" % _tk(costs)
	t += "Net lav:                  %s\n\n" % _tk(net)
	t += "Customer khushi kore bidai: %d\n" % int(today["served"])
	t += "Rag kore / khali haate gelo: %d\n" % int(today["angry"])
	t += "Aaj paikari kena:         %s\n" % _tk(today["spent"])
	t += "Sunam: %d/100     Level: %d\n" % [int(rep), level]
	t += "Cash ekhon:               %s" % _tk(money)
	if money < 0:
		t += "\n\nDena hoye gelo! Kom dame beshi bikri korun."
	dayend_lbl.text = t
	_save_game()
	_set_panel("dayend")


func _next_day() -> void:
	day += 1
	minutes = DAY_START
	day_over = false
	spawn_timer = 3.0
	_reset_today()
	_save_game()
	_set_panel("")
	toast("Shuprobhat! Din %d shuru." % day)


# ============================================================
#  SAVE / LOAD
# ============================================================
func _save_game() -> void:
	var cl: Array = []
	for n in cartons:
		cl.append([n.get_meta("pid"), int(n.get_meta("qty"))])
	if carrying != "":
		cl.append([carrying, carry_qty])
	for d in deliveries:
		cl.append([d["id"], int(P[pidx[d["id"]]]["q"])])
	var st := stock.duplicate()
	for id in hand:
		st[id] = int(st.get(id, 0)) + int(hand[id])
	var data := {
		"v": 1, "money": money, "day": day, "rep": rep, "xp": xp, "level": level,
		"name": shop_name, "easy": easy_mode, "stock": st, "price": price, "cartons": cl,
	}
	var f := FileAccess.open(save_path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data))
	f.close()


func _load_game() -> bool:
	if not FileAccess.file_exists(save_path):
		return false
	var txt := FileAccess.get_file_as_string(save_path)
	var d = JSON.parse_string(txt)
	if typeof(d) != TYPE_DICTIONARY:
		return false
	money = int(d.get("money", START_MONEY))
	day = int(d.get("day", 1))
	rep = float(d.get("rep", 50.0))
	xp = int(d.get("xp", 0))
	level = clampi(int(d.get("level", 1)), 1, MAX_LEVEL)
	shop_name = str(d.get("name", DEFAULT_NAME))
	easy_mode = bool(d.get("easy", true))
	var st = d.get("stock", {})
	var pr = d.get("price", {})
	for p in P:
		var id: String = p["id"]
		if typeof(st) == TYPE_DICTIONARY and st.has(id):
			stock[id] = int(st[id])
		if typeof(pr) == TYPE_DICTIONARY and pr.has(id):
			price[id] = maxi(1, int(pr[id]))
	var cl = d.get("cartons", [])
	if typeof(cl) == TYPE_ARRAY:
		for e in cl:
			if typeof(e) == TYPE_ARRAY and e.size() == 2 and pidx.has(str(e[0])) and cartons.size() < MAX_CARTONS:
				_spawn_carton(str(e[0]), int(e[1]))
	return true


func _new_game() -> void:
	for c in customers:
		c.queue_free()
	customers.clear()
	spot_used = [null, null, null]
	_reset_state()
	carry_mesh.visible = false
	started = false
	day_over = false
	_refresh_all_slots()
	_update_signs()
	_save_game()
	_show_title(false)


func _update_signs() -> void:
	var nlen := maxi(shop_name.length(), 8)
	sign_main.text = shop_name.to_upper()
	sign_main.pixel_size = minf(0.0045, 5.6 / (nlen * 110.0 * 0.62))
	sign_inside.text = shop_name
	sign_inside.pixel_size = minf(0.0042, 4.8 / (nlen * 64.0 * 0.6))


# ============================================================
#  UI
# ============================================================
func _sb(c: Color, r: int = 10, m: float = 10.0) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.set_corner_radius_all(r)
	s.set_content_margin_all(m)
	return s


func _lbl(t: String, size: int = 17, c: Color = Color(1, 1, 1)) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	return l


func _btn(t: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = t
	b.custom_minimum_size = Vector2(0, 40)
	b.pressed.connect(cb)
	return b


func _clear(node: Node) -> void:
	for ch in node.get_children():
		node.remove_child(ch)
		ch.queue_free()


func _make_theme() -> Theme:
	var th := Theme.new()
	th.default_font_size = 17
	th.set_stylebox("normal", "Button", _sb(Color(0.12, 0.45, 0.34), 8, 10))
	th.set_stylebox("hover", "Button", _sb(Color(0.16, 0.56, 0.42), 8, 10))
	th.set_stylebox("pressed", "Button", _sb(Color(0.08, 0.32, 0.24), 8, 10))
	th.set_stylebox("disabled", "Button", _sb(Color(0.28, 0.28, 0.28), 8, 10))
	th.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	th.set_color("font_color", "Button", Color(1, 1, 1))
	th.set_color("font_disabled_color", "Button", Color(0.6, 0.6, 0.6))
	return th


func _overlay(key: String, min_size: Vector2, dim_alpha: float = 0.55) -> VBoxContainer:
	var dim := ColorRect.new()
	dim.color = Color(0, 0, 0, dim_alpha)
	ui_root.add_child(dim)
	dim.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	var cc := CenterContainer.new()
	dim.add_child(cc)
	cc.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", _sb(Color(0.08, 0.13, 0.11, 0.97), 14, 22))
	pan.custom_minimum_size = min_size
	cc.add_child(pan)
	var vb := VBoxContainer.new()
	vb.add_theme_constant_override("separation", 10)
	pan.add_child(vb)
	dim.visible = false
	overlays[key] = dim
	return vb


func _build_ui() -> void:
	var cl := CanvasLayer.new()
	add_child(cl)
	ui_root = Control.new()
	cl.add_child(ui_root)
	ui_root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui_root.theme = _make_theme()
	_build_hud()
	_build_phone()
	_build_checkout()
	_build_title()
	_build_pause()
	_build_dayend()
	_build_gallery_ui()


func _build_hud() -> void:
	hud = Control.new()
	ui_root.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# upore bame: dokan info
	var tl := PanelContainer.new()
	tl.add_theme_stylebox_override("panel", _sb(Color(0, 0, 0, 0.55), 10, 12))
	tl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(tl)
	tl.position = Vector2(14, 14)
	var v := VBoxContainer.new()
	tl.add_child(v)
	hud_name = _lbl("", 22, GOLD)
	hud_time = _lbl("", 17)
	hud_money = _lbl("", 20, Color(0.6, 1, 0.6))
	hud_rep = _lbl("", 15, GREY)
	v.add_child(hud_name)
	v.add_child(hud_time)
	v.add_child(hud_money)
	v.add_child(hud_rep)
	# upore dane: customer der order
	var tr := PanelContainer.new()
	tr.add_theme_stylebox_override("panel", _sb(Color(0, 0, 0, 0.55), 10, 12))
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hud.add_child(tr)
	tr.anchor_left = 1.0
	tr.anchor_right = 1.0
	tr.offset_left = -340
	tr.offset_right = -14
	tr.offset_top = 14
	tr.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	orders_box = VBoxContainer.new()
	tr.add_child(orders_box)
	# majhe crosshair
	cross = _lbl("+", 26, Color(1, 1, 1, 0.85))
	hud.add_child(cross)
	cross.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	cross.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cross.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	# niche: tooltip, haat, hint
	var bot := VBoxContainer.new()
	hud.add_child(bot)
	bot.anchor_left = 0.0
	bot.anchor_right = 1.0
	bot.anchor_top = 1.0
	bot.anchor_bottom = 1.0
	bot.offset_top = -150
	bot.offset_bottom = -10
	bot.alignment = BoxContainer.ALIGNMENT_END
	bot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_lbl = _lbl("", 20, Color(1, 0.93, 0.55))
	hand_lbl = _lbl("", 17, Color(0.85, 0.95, 1))
	hint_lbl = _lbl("E: nin/hisab   R: ferot   Q: haat khali   Tab: mobile   V: bahire dekhun   Esc: menu", 14, GREY)
	for l in [tip_lbl, hand_lbl, hint_lbl]:
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		bot.add_child(l)
	# toast
	toast_box = CenterContainer.new()
	ui_root.add_child(toast_box)
	toast_box.anchor_left = 0.0
	toast_box.anchor_right = 1.0
	toast_box.offset_top = 150
	toast_box.offset_bottom = 200
	toast_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast_lbl = _lbl("", 19, Color(1, 1, 1))
	toast_lbl.add_theme_stylebox_override("normal", _sb(Color(0.05, 0.1, 0.08, 0.85), 8, 10))
	toast_box.add_child(toast_lbl)
	toast_box.visible = false


func toast(t: String, secs: float = 3.5) -> void:
	toast_lbl.text = t
	toast_box.visible = true
	toast_t = secs


func _update_hud() -> void:
	hud_name.text = shop_name
	var hh := floori(minutes / 60.0)
	var mm := int(minutes) % 60
	var part := "Sokal"
	if hh >= 12 and hh < 15:
		part = "Dupur"
	elif hh >= 15 and hh < 18:
		part = "Bikal"
	elif hh >= 18 and hh < 20:
		part = "Sondha"
	elif hh >= 20:
		part = "Rat"
	var close_txt := "   (dokan bondher somoy!)" if minutes >= DAY_CLOSE - 30.0 else ""
	hud_time.text = "Din %d    %02d:%02d  %s%s" % [day, hh, mm, part, close_txt]
	hud_money.text = "Cash: " + _tk(money)
	if level < MAX_LEVEL:
		hud_rep.text = "Sunam: %d/100    Level %d  (XP %d/%d)" % [int(rep), level, xp, LEVEL_XP[level]]
	else:
		hud_rep.text = "Sunam: %d/100    Level %d (MAX)" % [int(rep), level]
	if carrying != "":
		var i: int = slot_of[carrying]
		hand_lbl.text = "Hate carton: %s (%d ta)  ->  %s     [Q] namiye rakhun" % [P[i]["n"], carry_qty, _where(i)]
	elif hand.is_empty():
		hand_lbl.text = "Haat khali"
	else:
		var parts := PackedStringArray()
		for id in hand:
			parts.append("%s x%d" % [P[pidx[id]]["n"], int(hand[id])])
		hand_lbl.text = "Haate: " + ", ".join(parts) + "   (%d/%d)" % [_hand_count(), MAX_HAND]


func _update_tooltip() -> void:
	var t := ""
	if outside_view:
		t = "Bahire theke dekhchen. V chepe bhitore jan."
	elif open_panel == "" and Input.mouse_mode != Input.MOUSE_MODE_CAPTURED:
		t = "Mouse dhorte screen e click korun"
	elif look_target != null and is_instance_valid(look_target):
		var kind = look_target.get_meta("kind")
		if kind == "slot":
			var i := int(look_target.get_meta("idx"))
			var p = P[i]
			var id: String = p["id"]
			if i >= unlocked_count():
				t = "%s  -  LOCKED (Level %d e khulbe)" % [p["n"], req_level(i)]
			elif carrying != "":
				if carrying == id:
					t = "[E] carton theke %s sajan (+%d)" % [p["n"], carry_qty]
				else:
					t = "Eta %s er jaiga" % p["n"]
			else:
				t = "%s (%s)   Stock: %d   Dam: %s\n[E] ekta nin     [R] ekta ferot rakhun" % [p["n"], p["u"], int(stock[id]), _tk(price[id])]
		elif kind == "carton":
			var n = look_target.get_meta("cnode")
			if is_instance_valid(n):
				t = "Carton: %s (%d ta)    [E] tule nin" % [P[pidx[n.get_meta("pid")]]["n"], int(n.get_meta("qty"))]
		elif kind == "customer":
			var c = look_target.get_meta("cust")
			if is_instance_valid(c):
				t = "%s    [E] hisab / bikri korun" % c.cname
	tip_lbl.text = t


func _refresh_orders() -> void:
	_clear(orders_box)
	orders_box.add_child(_lbl("Customer er order", 18, GOLD))
	var any := false
	for c in customers:
		if c.state != "wait":
			continue
		any = true
		var f: float = c.patience / c.max_patience
		var col := Color(0.7, 1, 0.7)
		if f < 0.25:
			col = Color(1, 0.45, 0.4)
		elif f < 0.5:
			col = Color(1, 0.85, 0.3)
		orders_box.add_child(_lbl("%s   (%d sec)" % [c.cname, int(c.patience)], 16, col))
		for o in c.order:
			var p = P[pidx[o["id"]]]
			var have := int(hand.get(o["id"], 0))
			var mark := "   [haate ache]" if have >= int(o["qty"]) else ""
			orders_box.add_child(_lbl("   - %s x%d%s" % [p["n"], int(o["qty"]), mark], 15, Color(0.92, 0.92, 0.92)))
	if not any:
		orders_box.add_child(_lbl("Ekhon keu nai", 15, GREY))


func _set_panel(key: String) -> void:
	for k in overlays:
		overlays[k].visible = (k == key)
	open_panel = key
	paused = key != ""
	var playing := key == "" and started and not outside_view
	player.enabled = playing
	cross.visible = playing
	hud.visible = key != "title" and key != "gallery"
	if playing:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


# ---------- Mobile (phone) ----------
func _build_phone() -> void:
	var vb := _overlay("phone", Vector2(980, 600))
	var top := HBoxContainer.new()
	vb.add_child(top)
	var t := _lbl("Mobile", 24, GOLD)
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top.add_child(t)
	phone_money = _lbl("", 18, Color(0.6, 1, 0.6))
	top.add_child(phone_money)
	var close_b := _btn("  Bondho (Tab)  ", func(): _set_panel(""))
	top.add_child(close_b)
	tabs = TabContainer.new()
	tabs.custom_minimum_size = Vector2(940, 500)
	tabs.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vb.add_child(tabs)
	# 1. Paikari order
	var s1 := ScrollContainer.new()
	tabs.add_child(s1)
	order_grid = GridContainer.new()
	order_grid.columns = 6
	order_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	order_grid.add_theme_constant_override("h_separation", 22)
	order_grid.add_theme_constant_override("v_separation", 6)
	s1.add_child(order_grid)
	tabs.set_tab_title(0, "Paikari Order")
	# 2. Dam
	var s2 := ScrollContainer.new()
	tabs.add_child(s2)
	var v2 := VBoxContainer.new()
	v2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s2.add_child(v2)
	v2.add_child(_lbl("Bazar dam er 15% er beshi rakhle customer na nite pare. Kom rakhle sunam bare.", 15, GREY))
	var rb := _btn("  Sob item bazar dame fire jan  ", _reset_prices)
	rb.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v2.add_child(rb)
	price_grid = GridContainer.new()
	price_grid.columns = 5
	price_grid.add_theme_constant_override("h_separation", 22)
	v2.add_child(price_grid)
	tabs.set_tab_title(1, "Dam Thik Korun")
	# 3. Dokan
	var v3 := VBoxContainer.new()
	v3.add_theme_constant_override("separation", 12)
	tabs.add_child(v3)
	v3.add_child(_lbl("Dokaner naam:", 18, GOLD))
	name_edit = LineEdit.new()
	name_edit.max_length = 32
	name_edit.custom_minimum_size = Vector2(440, 42)
	name_edit.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v3.add_child(name_edit)
	var sv := _btn("  Naam save korun  ", _on_save_name)
	sv.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v3.add_child(sv)
	easy_chk = CheckBox.new()
	easy_chk.text = "Sohoj mode (koto taka ferot dite hobe ta dekhabe)"
	easy_chk.toggled.connect(_on_easy_toggled)
	v3.add_child(easy_chk)
	v3.add_child(_lbl("Control:", 18, GOLD))
	v3.add_child(_lbl(CONTROLS_TEXT, 15, GREY))
	newgame_btn = _btn("  Notun khela shuru (sob muche jabe)  ", _on_new_game_pressed)
	newgame_btn.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	v3.add_child(newgame_btn)
	tabs.set_tab_title(2, "Dokan")
	# 4. Hisab
	var s4 := ScrollContainer.new()
	tabs.add_child(s4)
	hisab_lbl = _lbl("", 17)
	s4.add_child(hisab_lbl)
	tabs.set_tab_title(3, "Hisab")


func _open_phone() -> void:
	if not started or day_over:
		return
	_build_order_tab()
	_build_price_tab()
	name_edit.text = shop_name
	easy_chk.set_pressed_no_signal(easy_mode)
	newgame_confirm = false
	newgame_btn.text = "  Notun khela shuru (sob muche jabe)  "
	_update_hisab()
	_update_phone_money()
	_set_panel("phone")


func _update_phone_money() -> void:
	var pend := deliveries.size()
	phone_money.text = "Cash: %s    %s" % [_tk(money), ("Delivery ashche: %d" % pend) if pend > 0 else ""]


func _build_order_tab() -> void:
	_clear(order_grid)
	for h in ["Item", "Unit", "Stock", "Carton", "Paikari dam", ""]:
		order_grid.add_child(_lbl(h, 16, GOLD))
	var uc := unlocked_count()
	for i in range(P.size()):
		var p = P[i]
		var id: String = p["id"]
		var q := int(p["q"])
		var c := _cost(p)
		var lk := i >= uc
		var st := int(stock[id])
		order_grid.add_child(_lbl(p["n"], 16, GREY if lk else Color(1, 1, 1)))
		order_grid.add_child(_lbl(p["u"], 15, GREY))
		order_grid.add_child(_lbl(str(st), 16, Color(1, 0.45, 0.4) if (st == 0 and not lk) else Color(1, 1, 1)))
		order_grid.add_child(_lbl("%d ta" % q, 15))
		order_grid.add_child(_lbl("%s  (%s/ta)" % [_tk(c * q), _tk(c)], 15))
		var b := Button.new()
		b.custom_minimum_size = Vector2(120, 34)
		if lk:
			b.text = "Level %d" % req_level(i)
			b.disabled = true
		else:
			b.text = "Order"
			b.pressed.connect(_buy.bind(id))
		order_grid.add_child(b)


func _build_price_tab() -> void:
	_clear(price_grid)
	price_profit.clear()
	for h in ["Item", "Paikari (kroy)", "Bazar dam", "Apnar dam", "Lav / ta"]:
		price_grid.add_child(_lbl(h, 16, GOLD))
	for i in range(unlocked_count()):
		var p = P[i]
		var id: String = p["id"]
		price_grid.add_child(_lbl("%s (%s)" % [p["n"], p["u"]], 16))
		price_grid.add_child(_lbl(_tk(_cost(p)), 15, GREY))
		price_grid.add_child(_lbl(_tk(p["b"]), 15, GREY))
		var sp := SpinBox.new()
		sp.min_value = 1
		sp.max_value = int(p["b"]) * 3 + 10
		sp.step = 1
		sp.value = int(price[id])
		sp.custom_minimum_size = Vector2(130, 0)
		sp.value_changed.connect(_on_price_changed.bind(id))
		price_grid.add_child(sp)
		var pl := _lbl("", 16)
		price_profit[id] = pl
		price_grid.add_child(pl)
		_update_profit_lbl(id)


func _on_price_changed(v: float, id: String) -> void:
	price[id] = int(v)
	_update_profit_lbl(id)
	_refresh_slot(pidx[id])


func _update_profit_lbl(id: String) -> void:
	var p = P[pidx[id]]
	var pr := int(price[id])
	var lav := pr - _cost(p)
	var l: Label = price_profit[id]
	var t := _tk(lav)
	var c := Color(0.6, 1, 0.6)
	if lav < 0:
		c = Color(1, 0.45, 0.4)
		t += "  (loss!)"
	elif pr > int(p["b"]) * 1.15:
		c = Color(1, 0.85, 0.3)
		t += "  (beshi dam)"
	l.text = t
	l.add_theme_color_override("font_color", c)


func _reset_prices() -> void:
	for p in P:
		price[p["id"]] = int(p["b"])
	_build_price_tab()
	_refresh_all_slots()
	toast("Sob dam bazar dame fire gelo.")


func _on_save_name() -> void:
	var nm := name_edit.text.strip_edges()
	if nm == "":
		toast("Naam khali rakha jabe na.")
		return
	shop_name = nm
	_update_signs()
	_save_game()
	toast("Dokaner notun naam: " + shop_name)


func _on_easy_toggled(v: bool) -> void:
	easy_mode = v


func _on_new_game_pressed() -> void:
	if not newgame_confirm:
		newgame_confirm = true
		newgame_btn.text = "  Nishchit? Abar chapun - sob muche jabe  "
		return
	newgame_confirm = false
	_new_game()


func _update_hisab() -> void:
	var t := "Aaj (Din %d)\n\n" % day
	t += "Bikri: %s\n" % _tk(today["sales"])
	t += "Mot lav (bikri - kroy): %s\n" % _tk(int(today["sales"]) - int(today["cogs"]))
	t += "Paikari kena: %s\n" % _tk(today["spent"])
	t += "Customer bidai: %d     Rag kore gelo: %d\n\n" % [int(today["served"]), int(today["angry"])]
	t += "Cash: %s\nSunam: %d/100\nLevel: %d   XP: %d\n\n" % [_tk(money), int(rep), level, xp]
	t += "Prottek raat e dokan bhara + current bill kata hobe: %s" % _tk(200 + 50 + 30 * (level - 1))
	hisab_lbl.text = t


# ---------- Checkout ----------
func _build_checkout() -> void:
	var vb := _overlay("checkout", Vector2(640, 0))
	co_title = _lbl("", 24, GOLD)
	vb.add_child(co_title)
	co_lines = VBoxContainer.new()
	vb.add_child(co_lines)
	vb.add_child(HSeparator.new())
	co_total_lbl = _lbl("", 22)
	co_paid_lbl = _lbl("", 19)
	co_need_lbl = _lbl("", 19, Color(0.6, 1, 0.6))
	co_give_lbl = _lbl("", 20, Color(1, 0.9, 0.4))
	vb.add_child(co_total_lbl)
	vb.add_child(co_paid_lbl)
	vb.add_child(co_need_lbl)
	vb.add_child(co_give_lbl)
	co_notes = GridContainer.new()
	co_notes.columns = 5
	for n in NOTES:
		var b := _btn("Tk %d" % n, _add_change.bind(n))
		b.custom_minimum_size = Vector2(112, 44)
		co_notes.add_child(b)
	vb.add_child(co_notes)
	co_status = _lbl("", 17, Color(1, 0.55, 0.45))
	co_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	co_status.custom_minimum_size = Vector2(590, 0)
	vb.add_child(co_status)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)
	hb.add_child(_btn("  Ferot muche felun  ", _clear_change))
	co_ok_btn = _btn("  Dao  ", _co_confirm)
	hb.add_child(co_ok_btn)
	hb.add_child(_btn("  Pore (jinish ante jan)  ", _close_checkout))


# ---------- Title ----------
func _build_title() -> void:
	var vb := _overlay("title", Vector2(560, 0), 0.25)
	vb.add_child(_lbl("MUDI DOKAN SIMULATOR", 34, GOLD))
	vb.add_child(_lbl("Parar dokan cholan - mal kinun, sajan, hisab korun.", 16, GREY))
	vb.add_child(HSeparator.new())
	vb.add_child(_lbl("Apnar dokaner naam:", 18))
	title_edit = LineEdit.new()
	title_edit.max_length = 32
	title_edit.custom_minimum_size = Vector2(500, 44)
	vb.add_child(title_edit)
	var hb := HBoxContainer.new()
	hb.add_theme_constant_override("separation", 10)
	vb.add_child(hb)
	title_continue = _btn("  Continue  ", _on_title_start.bind(true))
	hb.add_child(title_continue)
	hb.add_child(_btn("  Notun khela  ", _on_title_start.bind(false)))
	hb.add_child(_btn("  Character Gallery (20 jon)  ", _open_gallery))
	vb.add_child(_lbl(CONTROLS_TEXT, 14, GREY))
	vb.add_child(_lbl("v0.1 testing build", 12, Color(0.5, 0.5, 0.5)))


func _show_title(has_save: bool) -> void:
	title_edit.text = shop_name
	title_continue.visible = has_save
	outside_view = false
	cam_out.make_current()
	_set_panel("title")


func _on_title_start(cont: bool) -> void:
	var nm := title_edit.text.strip_edges()
	if not cont:
		_reset_state()
	if nm != "":
		shop_name = nm
	_update_signs()
	_refresh_all_slots()
	started = true
	day_over = false
	minutes = DAY_START
	spawn_timer = 3.0
	_reset_today()
	player.position = Vector3(0, 0.9, -2.2)
	outside_view = false
	player.cam.make_current()
	_save_game()
	_set_panel("")
	toast("Shuprobhat! %s khola holo. Customer ashle take dekhe E chapun." % shop_name, 6.0)


# ---------- Pause ----------
func _build_pause() -> void:
	var vb := _overlay("pause", Vector2(520, 0))
	vb.add_child(_lbl("Bishram", 28, GOLD))
	vb.add_child(_btn("Khela chalu korun", func(): _set_panel("")))
	vb.add_child(_btn("Save korun", _on_pause_save))
	vb.add_child(_btn("Save kore ber hon", _on_quit))
	vb.add_child(_lbl(CONTROLS_TEXT, 14, GREY))


func _on_pause_save() -> void:
	_save_game()
	toast("Save holo.")


func _on_quit() -> void:
	_save_game()
	get_tree().quit()


# ---------- Day end ----------
func _build_dayend() -> void:
	var vb := _overlay("dayend", Vector2(520, 0))
	dayend_lbl = _lbl("", 18)
	vb.add_child(dayend_lbl)
	vb.add_child(_btn("Porer din shuru korun", _next_day))


# ============================================================
#  AUTO TEST (shudhu "-- --autotest" diye chalale)
# ============================================================
func _autotest_step(delta: float) -> void:
	if not started:
		return
	at_t -= delta
	if at_t > 0.0:
		return
	at_t = 1.5
	if open_panel == "dayend":
		print("[AUTOTEST] din shesh: ", dayend_lbl.text.replace("\n", " | "))
		at_days += 1
		if at_days >= 2:
			print("[AUTOTEST] SOB THIK. Cash ", money, " level ", level, " rep ", rep)
			get_tree().quit()
			return
		_next_day()
		return
	if open_panel != "":
		return
	_open_phone()
	_set_panel("")
	if not cartons.is_empty() and hand.is_empty():
		_pick_carton(cartons[0])
		if carrying != "":
			_slot_interact(slot_of[carrying])
			print("[AUTOTEST] carton sajano holo")
	for i in range(unlocked_count()):
		var id: String = P[i]["id"]
		if int(stock[id]) < 3 and deliveries.size() < 2 and money > 3000:
			_buy(id)
			print("[AUTOTEST] order: ", id)
			break
	for c in customers:
		if c.state != "wait":
			continue
		for o in c.order:
			for k in range(int(o["qty"])):
				_slot_interact(slot_of[o["id"]])
		_open_checkout(c)
		if co_total > 0:
			co_change = c.paid - co_total
		var nm: String = c.cname
		_co_confirm()
		print("[AUTOTEST] serve: ", nm, " total ", co_total, " cash ", money, " t=", int(minutes))
		_drop_all()
		break


# ============================================================
#  CHARACTER GALLERY (title theke) - 20 jon ke kach theke dekha
# ============================================================
var gallery_nodes: Array = []
var gal_x := 0.0
var gal_dist := 3.2


func _build_gallery_ui() -> void:
	var pan := PanelContainer.new()
	pan.add_theme_stylebox_override("panel", _sb(Color(0.05, 0.1, 0.08, 0.88), 12, 14))
	ui_root.add_child(pan)
	pan.anchor_left = 0.5
	pan.anchor_right = 0.5
	pan.anchor_top = 1.0
	pan.anchor_bottom = 1.0
	pan.offset_left = -330
	pan.offset_right = 330
	pan.offset_top = -96
	pan.offset_bottom = -14
	var v := VBoxContainer.new()
	pan.add_child(v)
	var l := _lbl("A / D ba Arrow: baye-dane    W / S ba mouse wheel: kache-dure", 16, GREY)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(l)
	var b := _btn("  Phire jan  ", _close_gallery)
	b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	v.add_child(b)
	pan.visible = false
	overlays["gallery"] = pan


func _open_gallery() -> void:
	_close_gallery_nodes()
	var n := CharBuilder.CHARACTERS.size()
	for i in range(n):
		var c = CustomerScript.new()
		add_child(c)
		c.setup_gallery(self, CharBuilder.CHARACTERS[i])
		c.position = Vector3((i - (n - 1) / 2.0) * 1.1, 0, 1.6)
		c.rotation.y = PI
		gallery_nodes.append(c)
	gal_x = -((n - 1) / 2.0) * 1.1
	gal_dist = 3.2
	_set_panel("gallery")


func _close_gallery_nodes() -> void:
	for c in gallery_nodes:
		if is_instance_valid(c):
			c.queue_free()
	gallery_nodes.clear()


func _close_gallery() -> void:
	_close_gallery_nodes()
	_show_title(title_continue.visible)


func _gallery_cam(delta: float) -> void:
	var mv := 0.0
	if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT):
		mv -= 1.0
	if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT):
		mv += 1.0
	if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP):
		gal_dist -= delta * 2.0
	if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN):
		gal_dist += delta * 2.0
	var lim := (CharBuilder.CHARACTERS.size() - 1) / 2.0 * 1.1
	gal_x = clampf(gal_x + mv * delta * 3.0, -lim, lim)
	gal_dist = clampf(gal_dist, 1.0, 9.0)
	var eye_y := 1.15 + gal_dist * 0.12
	cam_out.position = Vector3(gal_x, eye_y, 1.6 + gal_dist)
	cam_out.look_at(Vector3(gal_x, 1.05, 1.6), Vector3.UP)
