extends RefCounted
# ============================================================
#  20 ta Bangali character (phase 1)
#  Prottek ta character er chehara, poshak, ki kinte pochondo kore.
#
#  REALISTIC MODEL: "res://characters/<id>.glb" file thakle game
#  procedural model er bodole oi model ta use korbe (Mixamo/Meshy/Tripo).
#  Animation er naam e "walk" ar "idle" thakle nijei chalabe.
# ============================================================

# age: man / woman / boy / girl / elder_m / elder_f
# top: panjabi, shirt_full, shirt_half, tshirt, vest, kameez, blouse, burqa, frock
# lower: pant, shorts, lungi, salwar, saree, robe, none
# head: none, tupi, hijab, ghomta, burqa_hood, cap
# hair: short, long, braid, pigtails, bun, bald
# beard: none, stubble, mustache, short, full_black, full_grey, full_white
const CHARACTERS = [
	{"id": "rahim_chacha", "n": "Rahim Chacha", "g": "m", "age": "elder_m", "h": 1.64, "skin": "8d5f43", "build": "slim",
		"top": "panjabi", "lower": "pant", "c1": "f2f0ea", "c2": "f2f0ea", "c3": "4e7a3a", "head": "tupi", "hair": "bald",
		"hairc": "c9c6bf", "beard": "full_white", "extras": ["bag"],
		"likes": ["chal_miniket", "dal_mosur", "tel_soybean", "cha_pata", "chini"],
		"desc": "Masjid theke fire bajar kore. Sada panjabi, tupi, sada dari."},
	{"id": "karim_bhai", "n": "Karim Bhai", "g": "m", "age": "man", "h": 1.68, "skin": "7a5039", "build": "normal",
		"top": "shirt_half", "lower": "lungi", "c1": "3d6fb0", "c2": "2e4a7a", "c3": "8fb3d9", "head": "none", "hair": "short",
		"beard": "mustache", "extras": [],
		"likes": ["alu", "peyaj", "dim", "chal_mota"],
		"desc": "Para-r bhai. Half shirt ar check lungi, gof."},
	{"id": "jamal", "n": "Jamal", "g": "m", "age": "man", "h": 1.72, "skin": "9a6a4c", "build": "slim",
		"top": "tshirt", "lower": "pant", "c1": "c94040", "c2": "2b3a55", "c3": "000000", "head": "none", "hair": "short",
		"beard": "stubble", "extras": [],
		"likes": ["cold_drink", "chips", "noodles", "pani", "chanachur"],
		"desc": "Varsity student. T-shirt, jeans, halka dari."},
	{"id": "shafiq_sir", "n": "Shafiq Sir", "g": "m", "age": "man", "h": 1.70, "skin": "8a5d42", "build": "normal",
		"top": "shirt_full", "lower": "pant", "c1": "e8eef5", "c2": "4a4a4a", "c3": "000000", "head": "none", "hair": "short",
		"hairc": "2e2a26", "beard": "mustache", "extras": ["glasses"],
		"likes": ["cha_pata", "biscuit", "pauruti", "dim", "gura_dudh"],
		"desc": "School er math teacher. Full shirt, chosma, gof."},
	{"id": "mokbul_chacha", "n": "Mokbul Chacha", "g": "m", "age": "elder_m", "h": 1.62, "skin": "6e4733", "build": "heavy",
		"top": "panjabi", "lower": "lungi", "c1": "9aa3a8", "c2": "3b5d3a", "c3": "a8c29a", "head": "tupi", "hair": "bald",
		"hairc": "8a8a8a", "beard": "full_grey", "extras": ["bag"],
		"likes": ["chal_mota", "dal_mosur", "tel_sorisha", "lobon", "atta"],
		"desc": "Mash-er bajar kore. Chai rong er panjabi, lungi, kacha-paka dari."},
	{"id": "hasan_mama", "n": "Hasan Mama", "g": "m", "age": "man", "h": 1.70, "skin": "7d533b", "build": "heavy",
		"top": "shirt_half", "lower": "pant", "c1": "2f7d5b", "c2": "c2b49a", "c3": "6b4a2b", "head": "none", "hair": "short",
		"beard": "short", "extras": ["bag"],
		"likes": ["chal_miniket", "tel_soybean", "dim", "chini", "detergent"],
		"desc": "Office theke fire shongshar er bajar. Chhoto kalo dari."},
	{"id": "rafiq_bhai", "n": "Rafiq Bhai", "g": "m", "age": "man", "h": 1.66, "skin": "5f3d2a", "build": "slim",
		"top": "vest", "lower": "lungi", "c1": "eeeeee", "c2": "6b2d2d", "c3": "c9a14a", "head": "none", "hair": "short",
		"beard": "stubble", "extras": ["gamcha"],
		"likes": ["biscuit", "cake", "pani", "diyasalai", "cha_pata"],
		"desc": "Rickshaw chalan. Sando genji, lungi, kadhe gamcha."},
	{"id": "salma_apa", "n": "Salma Apa", "g": "f", "age": "woman", "h": 1.55, "skin": "9b6b4d", "build": "normal",
		"top": "kameez", "lower": "salwar", "c1": "8e3b6e", "c2": "e9d9c9", "c3": "2d3e5c", "head": "hijab", "hair": "short",
		"beard": "none", "extras": ["bag"],
		"likes": ["holud", "morich", "dhonia", "peyaj", "rosun", "ada"],
		"desc": "Rannar moshla kinte ashen. Salwar kameez, nil hijab."},
	{"id": "fatema_khala", "n": "Fatema Khala", "g": "f", "age": "woman", "h": 1.53, "skin": "8a5c41", "build": "heavy",
		"top": "burqa", "lower": "robe", "c1": "1b1b1f", "c2": "1b1b1f", "c3": "1b1b1f", "head": "burqa_hood", "hair": "short",
		"beard": "none", "extras": ["bag"],
		"likes": ["dal_mosur", "chal_miniket", "chini", "atta", "suji"],
		"desc": "Kalo borka, mukh khola. Shongshar er pura bajar ekbare."},
	{"id": "rina_bhabi", "n": "Rina Bhabi", "g": "f", "age": "woman", "h": 1.56, "skin": "a06f50", "build": "normal",
		"top": "blouse", "lower": "saree", "c1": "b8323a", "c2": "d94f5c", "c3": "e8c048", "head": "ghomta", "hair": "bun",
		"beard": "none", "extras": [],
		"likes": ["dim", "alu", "peyaj", "tel_soybean", "lobon"],
		"desc": "Lal shari, sonali par, mathay ghomta."},
	{"id": "nasrin_apa", "n": "Nasrin Apa", "g": "f", "age": "woman", "h": 1.58, "skin": "93664a", "build": "slim",
		"top": "kameez", "lower": "salwar", "c1": "2f8f83", "c2": "f0ece4", "c3": "f2c14e", "head": "none", "hair": "braid",
		"beard": "none", "extras": ["orna"],
		"likes": ["shampoo", "saban_gaye", "toothpaste", "biscuit", "noodles"],
		"desc": "Teal kameez, holud orna, lomba beni."},
	{"id": "ayesha_nani", "n": "Ayesha Nani", "g": "f", "age": "elder_f", "h": 1.48, "skin": "7f563e", "build": "slim",
		"top": "blouse", "lower": "saree", "c1": "f4f1e8", "c2": "f4f1e8", "c3": "3a7d44", "head": "ghomta", "hair": "bun",
		"hairc": "d0ccc4", "beard": "none", "extras": ["glasses"],
		"likes": ["chira", "muri", "chini", "momobati", "coil", "tejpata"],
		"desc": "Sada shari sobuj par, chosma, ektu kujo hoye hatan."},
	{"id": "parvin_khala", "n": "Parvin Khala", "g": "f", "age": "woman", "h": 1.54, "skin": "8c5f45", "build": "heavy",
		"top": "kameez", "lower": "salwar", "c1": "d98a2b", "c2": "5c3d2e", "c3": "6b2f4a", "head": "hijab", "hair": "short",
		"beard": "none", "extras": ["bag"],
		"likes": ["chal_mota", "alu", "tel_soybean", "saban_kapor", "detergent"],
		"desc": "Komla rong er kameez, khoyeri hijab, boro bajar er bag."},
	{"id": "ruma", "n": "Ruma", "g": "f", "age": "woman", "h": 1.57, "skin": "a87657", "build": "slim",
		"top": "kameez", "lower": "salwar", "c1": "e7a1b0", "c2": "ffffff", "c3": "ffffff", "head": "none", "hair": "long",
		"beard": "none", "extras": ["orna"],
		"likes": ["chips", "chocolate", "juice", "noodles", "shampoo"],
		"desc": "College er chatri. Golapi kameez, khola lomba chul."},
	{"id": "babu", "n": "Babu", "g": "m", "age": "boy", "h": 1.22, "skin": "93654a", "build": "slim",
		"top": "shirt_half", "lower": "shorts", "c1": "ffffff", "c2": "1f2f5a", "c3": "c0392b", "head": "none", "hair": "short",
		"beard": "none", "extras": ["backpack"],
		"likes": ["chips", "chocolate", "cake", "juice"],
		"desc": "8 bochor, school uniform, pithe lal bag."},
	{"id": "tuhin", "n": "Tuhin", "g": "m", "age": "boy", "h": 1.36, "skin": "7a5039", "build": "slim",
		"top": "tshirt", "lower": "shorts", "c1": "f1c40f", "c2": "4a6b8a", "c3": "c0392b", "head": "cap", "hair": "short",
		"beard": "none", "extras": [],
		"likes": ["cold_drink", "chips", "chanachur", "chocolate"],
		"desc": "11 bochor, cricket khela theke ashche. Lal cap."},
	{"id": "sohel", "n": "Sohel", "g": "m", "age": "boy", "h": 1.52, "skin": "8a5d42", "build": "slim",
		"top": "panjabi", "lower": "pant", "c1": "a7c7e7", "c2": "ffffff", "c3": "ffffff", "head": "tupi", "hair": "short",
		"beard": "none", "extras": [],
		"likes": ["cold_drink", "cake", "biscuit", "noodles"],
		"desc": "14 bochor, Jummar namaz er pore. Halka nil panjabi."},
	{"id": "mitu", "n": "Mitu", "g": "f", "age": "girl", "h": 1.20, "skin": "a06f50", "build": "slim",
		"top": "frock", "lower": "none", "c1": "e84a8a", "c2": "e84a8a", "c3": "ffffff", "head": "none", "hair": "pigtails",
		"beard": "none", "extras": [],
		"likes": ["chocolate", "cake", "chips", "juice"],
		"desc": "9 bochor, golapi frock, duita jhuti."},
	{"id": "shila", "n": "Shila", "g": "f", "age": "girl", "h": 1.40, "skin": "93654a", "build": "slim",
		"top": "kameez", "lower": "salwar", "c1": "2f5fa8", "c2": "ffffff", "c3": "ffffff", "head": "none", "hair": "braid",
		"beard": "none", "extras": ["sash"],
		"likes": ["biscuit", "chocolate", "pani", "cake"],
		"desc": "12 bochor, nil school dress, sada belt, beni."},
	{"id": "raisa", "n": "Raisa", "g": "f", "age": "girl", "h": 1.05, "skin": "a87657", "build": "slim",
		"top": "frock", "lower": "none", "c1": "f5c542", "c2": "f5c542", "c3": "e84a8a", "head": "none", "hair": "bun",
		"beard": "none", "extras": [],
		"likes": ["chocolate", "cake", "juice"],
		"desc": "6 bochor, holud frock. Ammur sathe na, eka chocolate kinte ashche!"},
]

static var _mats := {}
static var _texs := {}


# ---------------- materials ----------------
static func mat(c: Color, rough: float = 0.85) -> StandardMaterial3D:
	var key := "m" + c.to_html() + str(rough)
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	_mats[key] = m
	return m


static func skin_mat(c: Color) -> StandardMaterial3D:
	var key := "s" + c.to_html()
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.55
	m.rim_enabled = true
	m.rim = 0.25
	m.rim_tint = 0.6
	m.subsurf_scatter_enabled = true
	m.subsurf_scatter_strength = 0.25
	_mats[key] = m
	return m


static func tex_mat(t: Texture2D, uv: Vector2, key: String) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_texture = t
	m.uv1_scale = Vector3(uv.x, uv.y, 1)
	m.roughness = 0.9
	_mats[key] = m
	return m


static func check_tex(base: Color, stripe: Color) -> ImageTexture:
	var key := "chk" + base.to_html() + stripe.to_html()
	if _texs.has(key):
		return _texs[key]
	var img := Image.create_empty(64, 64, false, Image.FORMAT_RGB8)
	for y in range(64):
		for x in range(64):
			var sx := (x % 16) < 4
			var sy := (y % 16) < 4
			var col := base
			if sx and sy:
				col = stripe.darkened(0.25)
			elif sx or sy:
				col = stripe
			elif (x % 16) == 9 or (y % 16) == 9:
				col = base.lerp(stripe, 0.4)
			img.set_pixel(x, y, col)
	var t := ImageTexture.create_from_image(img)
	_texs[key] = t
	return t


static func saree_tex(base: Color, border: Color) -> ImageTexture:
	var key := "sar" + base.to_html() + border.to_html()
	if _texs.has(key):
		return _texs[key]
	var img := Image.create_empty(64, 128, false, Image.FORMAT_RGB8)
	for y in range(128):
		for x in range(64):
			var col := base
			if y >= 108:
				col = border
				if (x + y) % 8 < 2:
					col = border.lightened(0.35)
			elif y >= 102 and y < 105:
				col = border
			elif (x % 16) == 8 and (y % 16) == 8:
				col = border.lightened(0.2)
			img.set_pixel(x, y, col)
	var t := ImageTexture.create_from_image(img)
	_texs[key] = t
	return t


# ---------------- mesh helpers ----------------
static func _mi(parent: Node3D, mesh: Mesh, pos: Vector3, m: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = m
	mi.position = pos
	parent.add_child(mi)
	return mi


static func caps(parent: Node3D, r: float, h: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var cm := CapsuleMesh.new()
	cm.radius = r
	cm.height = maxf(h, r * 2.0 + 0.001)
	cm.radial_segments = 16
	cm.rings = 6
	return _mi(parent, cm, pos, m)


static func sph(parent: Node3D, r: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r * 2.0
	sm.radial_segments = 20
	sm.rings = 12
	return _mi(parent, sm, pos, m)


static func hemi(parent: Node3D, r: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var sm := SphereMesh.new()
	sm.radius = r
	sm.height = r
	sm.is_hemisphere = true
	sm.radial_segments = 20
	sm.rings = 8
	return _mi(parent, sm, pos, m)


static func cyl(parent: Node3D, rt: float, rb: float, h: float, pos: Vector3, m: Material) -> MeshInstance3D:
	var cm := CylinderMesh.new()
	cm.top_radius = rt
	cm.bottom_radius = rb
	cm.height = h
	cm.radial_segments = 20
	return _mi(parent, cm, pos, m)


static func box(parent: Node3D, size: Vector3, pos: Vector3, m: Material) -> MeshInstance3D:
	var bm := BoxMesh.new()
	bm.size = size
	return _mi(parent, bm, pos, m)


# ---------------- GLB (realistic model) ----------------
static func glb_path(p: Dictionary) -> String:
	return "res://characters/%s.glb" % p["id"]


static func try_glb(model: Node3D, p: Dictionary) -> Dictionary:
	var path := glb_path(p)
	if not ResourceLoader.exists(path):
		return {}
	var ps = load(path)
	if ps == null or not (ps is PackedScene):
		return {}
	var inst: Node3D = ps.instantiate()
	inst.rotation.y = PI
	var gs := float(p.get("glb_scale", 1.0))
	inst.scale = Vector3(gs, gs, gs)
	model.add_child(inst)
	var rig := {"glb": inst}
	var players := inst.find_children("*", "AnimationPlayer", true, false)
	if players.size() > 0:
		rig["anim"] = players[0]
	return rig


# ---------------- procedural Bangali character ----------------
static func build(model: Node3D, p: Dictionary) -> Dictionary:
	var g := try_glb(model, p)
	if not g.is_empty():
		return g
	var rig := {}
	var skin_c := Color.html(p["skin"])
	var hair_c := Color.html(p.get("hairc", "0b0908"))
	var c1 := Color.html(p["c1"])
	var c2 := Color.html(p["c2"])
	var c3 := Color.html(p["c3"])
	var skin := skin_mat(skin_c)
	var hair := mat(hair_c, 0.6)
	var cl1 := mat(c1)
	var cl2 := mat(c2)
	var cl3 := mat(c3)
	var top: String = p["top"]
	var lower: String = p["lower"]
	var age: String = p["age"]
	var female: bool = p["g"] == "f"
	var kid := age == "boy" or age == "girl"
	var elder := age == "elder_m" or age == "elder_f"
	var bw := 1.0
	if p.get("build", "normal") == "slim":
		bw = 0.9
	elif p.get("build", "normal") == "heavy":
		bw = 1.22
	if kid:
		bw *= 0.95
	var extras: Array = p.get("extras", [])
	var s := float(p["h"]) / 1.7
	model.scale = Vector3(s, s, s)
	var shoe := mat(Color(0.22, 0.15, 0.1), 0.7)

	# ---------- pa ----------
	var hips := Node3D.new()
	hips.position = Vector3(0, 0.86, 0)
	model.add_child(hips)
	rig["hips"] = hips
	var thigh_m: Material = skin
	var shin_m: Material = skin
	if lower == "pant" or lower == "salwar":
		thigh_m = cl2
		shin_m = cl2
	elif lower == "shorts":
		thigh_m = cl2
	var legw := 1.35 if lower == "salwar" else 1.0
	for side in [-1, 1]:
		var leg := Node3D.new()
		leg.position = Vector3(0.09 * side * bw, 0, 0)
		hips.add_child(leg)
		caps(leg, 0.068 * legw * bw, 0.48, Vector3(0, -0.22, 0), thigh_m)
		caps(leg, 0.052 * legw, 0.46, Vector3(0, -0.62, 0), shin_m)
		if lower == "shorts":
			caps(leg, 0.05, 0.3, Vector3(0, -0.58, 0), skin)
		box(leg, Vector3(0.07, 0.035, 0.15), Vector3(0, -0.8, -0.05), skin)
		box(leg, Vector3(0.088, 0.03, 0.22), Vector3(0, -0.845, -0.045), shoe)
		rig["leg_l" if side < 0 else "leg_r"] = leg

	# ---------- nicher poshak ----------
	if lower == "lungi":
		var lm := tex_mat(check_tex(c2, c3), Vector2(4, 4), "lungi" + p["id"])
		cyl(hips, 0.175 * bw, 0.2 * bw, 0.76, Vector3(0, -0.4, 0), lm)
		cyl(hips, 0.182 * bw, 0.182 * bw, 0.07, Vector3(0, 0.0, 0), lm)
	elif lower == "saree":
		var sm := tex_mat(saree_tex(c2, c3), Vector2(3, 1), "saree" + p["id"])
		cyl(hips, 0.17 * bw, 0.25 * bw, 0.84, Vector3(0, -0.41, 0), sm)
		for k in range(4):
			box(hips, Vector3(0.025, 0.7, 0.02), Vector3(-0.04 + k * 0.03, -0.42, -0.2 * bw), sm)
	elif lower == "robe":
		cyl(hips, 0.18 * bw, 0.26 * bw, 0.86, Vector3(0, -0.42, 0), cl1)

	# ---------- shorir ----------
	var torso := Node3D.new()
	hips.add_child(torso)
	rig["torso"] = torso
	var top_m: Material = cl1
	var sw := bw * (0.93 if female else 1.0)
	if kid:
		sw *= 0.95
	var chest := caps(torso, 0.155, 0.6, Vector3(0, 0.29, 0), top_m)
	chest.scale = Vector3(1.12 * sw, 1, 0.72 * (0.85 + 0.15 * bw))
	if female and not kid:
		var bust := sph(torso, 0.1, Vector3(0, 0.38, -0.05), top_m)
		bust.scale = Vector3(1.5 * sw, 0.8, 0.8)
	if female or p.get("build", "normal") == "heavy":
		var belly := sph(torso, 0.15, Vector3(0, 0.08, -0.01), top_m)
		belly.scale = Vector3(1.12 * bw, 0.85, 0.82 * bw)
	match top:
		"panjabi":
			cyl(torso, 0.17 * bw, 0.2 * bw, 0.56, Vector3(0, -0.18, 0), top_m)
			cyl(torso, 0.055, 0.058, 0.05, Vector3(0, 0.6, 0), top_m)
			for k in range(3):
				sph(torso, 0.01, Vector3(0, 0.5 - k * 0.07, -0.112 * (0.85 + 0.15 * bw)), mat(c1.darkened(0.35)))
		"kameez":
			cyl(torso, 0.16 * bw, 0.24 * bw, 0.58, Vector3(0, -0.2, 0), top_m)
		"burqa":
			cyl(torso, 0.17 * bw, 0.2 * bw, 0.3, Vector3(0, -0.02, 0), top_m)
		"frock":
			cyl(torso, 0.14, 0.28, 0.36, Vector3(0, -0.1, 0), top_m)
			cyl(torso, 0.282, 0.29, 0.04, Vector3(0, -0.28, 0), cl3)
			box(torso, Vector3(0.3 * sw, 0.05, 0.2), Vector3(0, 0.12, 0), cl3)
		"blouse":
			var mid := sph(torso, 0.14, Vector3(0, 0.1, 0), skin)
			mid.scale = Vector3(1.05 * bw, 0.8, 0.75)
		"shirt_full", "shirt_half", "tshirt", "vest":
			cyl(torso, 0.168 * bw, 0.172 * bw, 0.14, Vector3(0, 0.02, 0), top_m)
			if top.begins_with("shirt"):
				box(torso, Vector3(0.12, 0.03, 0.06), Vector3(0, 0.6, -0.06), top_m)
				for k in range(4):
					sph(torso, 0.008, Vector3(0, 0.52 - k * 0.09, -0.112 * (0.85 + 0.15 * bw)), mat(c1.darkened(0.4)))
			if top == "vest":
				var nk := sph(torso, 0.08, Vector3(0, 0.5, -0.06), skin)
				nk.scale = Vector3(1.2, 0.6, 0.6)
	if top == "blouse" or lower == "saree":
		var sm2 := tex_mat(saree_tex(c2, c3), Vector2(1, 1), "anchal" + p["id"])
		var an := box(torso, Vector3(0.13, 0.78, 0.025), Vector3(-0.02, 0.28, -0.12 * bw), sm2)
		an.rotation.z = 0.5
		var bk := box(torso, Vector3(0.24, 0.62, 0.025), Vector3(0.05, 0.25, 0.12 * bw), sm2)
		bk.rotation.z = -0.15
	cyl(torso, 0.048, 0.055, 0.12, Vector3(0, 0.6, 0), skin)

	# ---------- hat ----------
	var sleeve := "full"
	if top == "shirt_half" or top == "tshirt" or top == "frock":
		sleeve = "half"
	elif top == "vest":
		sleeve = "none"
	elif top == "blouse":
		sleeve = "short"
	elif top == "kameez":
		sleeve = "three"
	for side in [-1, 1]:
		var sh := Node3D.new()
		sh.position = Vector3(0.19 * side * sw, 0.53, 0)
		sh.rotation.z = 0.07 * side * bw
		torso.add_child(sh)
		var up_m: Material = top_m if sleeve != "none" else skin
		var fo_m: Material = top_m if sleeve == "full" else skin
		sph(torso, 0.058 * bw, Vector3(0.19 * side * sw, 0.53, 0), up_m)
		caps(sh, 0.046 * bw, 0.34, Vector3(0, -0.15, 0), up_m)
		if sleeve == "short":
			caps(sh, 0.047 * bw, 0.18, Vector3(0, -0.08, 0), top_m)
			caps(sh, 0.044 * bw, 0.22, Vector3(0, -0.2, 0), skin)
		caps(sh, 0.039 * bw, 0.32, Vector3(0, -0.43, 0), fo_m)
		if sleeve == "three":
			caps(sh, 0.036 * bw, 0.14, Vector3(0, -0.52, 0), skin)
		var hand := sph(sh, 0.045, Vector3(0, -0.61, -0.005), skin)
		hand.scale = Vector3(0.75, 1.15, 0.55)
		rig["arm_l" if side < 0 else "arm_r"] = sh

	# ---------- matha ----------
	var head := Node3D.new()
	head.position = Vector3(0, 0.66, 0)
	torso.add_child(head)
	rig["head"] = head
	if kid:
		var hk := 1.0 + (1.0 - s) * 0.55
		head.scale = Vector3(hk, hk, hk)
	var hs := sph(head, 0.105, Vector3(0, 0.11, 0), skin)
	hs.scale = Vector3(0.9, 1.1, 0.98)
	var jaw := sph(head, 0.07, Vector3(0, 0.045, -0.025), skin)
	jaw.scale = Vector3(1.05, 0.85, 1.0)
	# kan
	for side in [-1, 1]:
		var ear := sph(head, 0.026, Vector3(0.092 * side, 0.11, 0.005), skin)
		ear.scale = Vector3(0.45, 1.0, 0.75)
	# chokh
	var eyes: Array = []
	var white := mat(Color(0.95, 0.93, 0.9), 0.3)
	var iris := mat(Color(0.1, 0.06, 0.035), 0.2)
	var lid := skin_mat(skin_c.darkened(0.12))
	for side in [-1, 1]:
		var eye := Node3D.new()
		eye.position = Vector3(0.036 * side, 0.125, -0.086)
		head.add_child(eye)
		var ew := sph(eye, 0.017, Vector3.ZERO, white)
		ew.scale = Vector3(1.0, 0.72, 0.6)
		sph(eye, 0.0095, Vector3(0, 0, -0.0105), iris)
		var ul := hemi(head, 0.019, Vector3(0.036 * side, 0.128, -0.084), lid)
		ul.scale = Vector3(1.05, 0.45, 0.62)
		eyes.append(eye)
		var brow := box(head, Vector3(0.036, 0.0075, 0.012), Vector3(0.037 * side, 0.149, -0.094), mat(hair_c.darkened(0.2) if not elder else hair_c, 0.8))
		brow.rotation.z = -0.12 * side
	rig["eyes"] = eyes
	# nak
	var nose := cyl(head, 0.008, 0.017, 0.05, Vector3(0, 0.1, -0.1), skin)
	nose.rotation.x = 0.4
	sph(head, 0.016, Vector3(0, 0.082, -0.106), skin)
	for side in [-1, 1]:
		sph(head, 0.009, Vector3(0.012 * side, 0.08, -0.101), skin_mat(skin_c.darkened(0.08)))
	# thot
	var lip_c := skin_c.darkened(0.28).lerp(Color(0.5, 0.2, 0.2), 0.3)
	box(head, Vector3(0.038, 0.008, 0.012), Vector3(0, 0.062, -0.097), mat(lip_c, 0.4))
	box(head, Vector3(0.034, 0.01, 0.012), Vector3(0, 0.052, -0.095), mat(lip_c.lightened(0.05), 0.4))

	# chul
	var hstyle: String = p.get("hair", "short")
	if hstyle != "bald":
		var top_h := hemi(head, 0.1, Vector3(0, 0.15, 0.006), hair)
		top_h.scale = Vector3(0.97, 0.85, 1.05)
	var back_h := sph(head, 0.096, Vector3(0, 0.1, 0.026), hair)
	back_h.scale = Vector3(0.98, 1.0, 1.0)
	match hstyle:
		"long":
			var lh := caps(head, 0.09, 0.42, Vector3(0, -0.05, 0.06), hair)
			lh.scale = Vector3(1.05, 1, 0.45)
		"braid":
			caps(head, 0.03, 0.46, Vector3(0, -0.12, 0.095), hair)
			sph(head, 0.022, Vector3(0, -0.36, 0.095), cl3)
		"pigtails":
			for side in [-1, 1]:
				sph(head, 0.022, Vector3(0.09 * side, 0.12, 0.04), cl3)
				caps(head, 0.03, 0.2, Vector3(0.105 * side, 0.03, 0.05), hair)
		"bun":
			sph(head, 0.05, Vector3(0, 0.17, 0.085), hair)

	# matha dhaka
	var hd: String = p.get("head", "none")
	match hd:
		"tupi":
			var tm := mat(Color(0.97, 0.97, 0.95))
			cyl(head, 0.097, 0.1, 0.055, Vector3(0, 0.198, 0.004), tm)
			var tt := hemi(head, 0.097, Vector3(0, 0.225, 0.004), tm)
			tt.scale = Vector3(1, 0.3, 1)
		"cap":
			var cp := hemi(head, 0.106, Vector3(0, 0.15, 0.004), cl3)
			cp.scale = Vector3(1, 0.85, 1.05)
			box(head, Vector3(0.14, 0.012, 0.09), Vector3(0, 0.155, -0.13), cl3)
		"hijab", "burqa_hood":
			var hm: Material = cl3 if hd == "hijab" else cl1
			var t1 := hemi(head, 0.118, Vector3(0, 0.152, 0.002), hm)
			t1.scale = Vector3(1.0, 0.95, 1.06)
			var b1 := hemi(head, 0.126, Vector3(0, 0.1, -0.008), hm)
			b1.rotation.x = PI / 2.0
			b1.scale = Vector3(1.0, 1.0, 1.05)
			cyl(head, 0.085, 0.1, 0.16, Vector3(0, -0.03, 0.006), hm)
			var capew := 0.3 if hd == "burqa_hood" else 0.25
			cyl(head, 0.1, capew * bw, 0.2, Vector3(0, -0.13, 0.01), hm)
		"ghomta":
			var gm := tex_mat(saree_tex(c2, c3), Vector2(2, 1), "ghomta" + p["id"])
			var gb := hemi(head, 0.123, Vector3(0, 0.11, 0.012), gm)
			gb.rotation.x = PI / 2.0
			var gt := hemi(head, 0.115, Vector3(0, 0.15, 0.03), gm)
			gt.scale = Vector3(1.02, 0.9, 1.0)

	# dari / gof
	var bd: String = p.get("beard", "none")
	var bc := hair_c
	if bd == "full_white":
		bc = Color(0.93, 0.92, 0.9)
	elif bd == "full_grey":
		bc = Color(0.45, 0.44, 0.42)
	elif bd == "stubble":
		bc = hair_c.lerp(skin_c, 0.45)
	if bd.begins_with("full") or bd == "short" or bd == "stubble":
		var bsz := 0.095 if bd.begins_with("full") else 0.088
		var beard := sph(head, bsz, Vector3(0, 0.02 if bd.begins_with("full") else 0.04, -0.03), mat(bc, 0.9))
		beard.scale = Vector3(0.95, 0.7 if bd.begins_with("full") else 0.6, 0.8)
		if bd.begins_with("full"):
			var tip := sph(head, 0.05, Vector3(0, -0.035, -0.06), mat(bc, 0.9))
			tip.scale = Vector3(1.1, 1.3, 0.8)
	if bd == "mustache" or bd == "short" or bd.begins_with("full"):
		box(head, Vector3(0.05, 0.012, 0.014), Vector3(0, 0.071, -0.1), mat(bc, 0.9))

	# extras
	if extras.has("glasses"):
		var gm2 := mat(Color(0.1, 0.08, 0.06), 0.3)
		for side in [-1, 1]:
			var tor := TorusMesh.new()
			tor.inner_radius = 0.015
			tor.outer_radius = 0.019
			var ring := _mi(head, tor, Vector3(0.037 * side, 0.126, -0.108), gm2)
			ring.rotation.x = PI / 2.0
			box(head, Vector3(0.004, 0.004, 0.1), Vector3(0.056 * side, 0.128, -0.06), gm2)
		box(head, Vector3(0.02, 0.004, 0.004), Vector3(0, 0.128, -0.108), gm2)
	if extras.has("gamcha"):
		var gch := tex_mat(check_tex(Color(0.8, 0.15, 0.15), Color(0.95, 0.95, 0.9)), Vector2(2, 6), "gamcha")
		box(torso, Vector3(0.11, 0.42, 0.02), Vector3(-0.13 * sw, 0.38, -0.115), gch)
		box(torso, Vector3(0.11, 0.42, 0.02), Vector3(-0.13 * sw, 0.38, 0.115), gch)
		box(torso, Vector3(0.12, 0.03, 0.24), Vector3(-0.13 * sw, 0.6, 0), gch)
	if extras.has("orna"):
		var om := mat(c3)
		var of := box(torso, Vector3(0.36 * sw, 0.09, 0.025), Vector3(0, 0.45, -0.125), om)
		of.rotation.x = 0.15
		for side in [-1, 1]:
			box(torso, Vector3(0.08, 0.55, 0.02), Vector3(0.14 * side * sw, 0.26, 0.12), om)
	if extras.has("sash"):
		var sa := box(torso, Vector3(0.06, 0.62, 0.02), Vector3(0, 0.3, -0.122), cl3)
		sa.rotation.z = 0.6
		box(torso, Vector3(0.36 * sw, 0.05, 0.25), Vector3(0, 0.05, 0), cl3)
	if extras.has("backpack"):
		box(torso, Vector3(0.26, 0.32, 0.12), Vector3(0, 0.32, 0.16), cl3)
		for side in [-1, 1]:
			box(torso, Vector3(0.03, 0.3, 0.02), Vector3(0.09 * side, 0.4, -0.11), cl3)
	if extras.has("bag") and rig.has("arm_r"):
		var bag_c := c3 if lower != "robe" else Color(0.55, 0.45, 0.3)
		var bag := box(rig["arm_r"], Vector3(0.08, 0.26, 0.22), Vector3(0.03, -0.78, 0), mat(bag_c, 0.95))
		bag.rotation.z = 0.05
		box(rig["arm_r"], Vector3(0.01, 0.1, 0.12), Vector3(0.01, -0.62, 0), mat(bag_c.darkened(0.3)))

	# buro der kujo
	if elder:
		torso.rotation.x = -0.12 if age == "elder_f" else -0.06
		head.rotation.x = 0.1
	return rig
