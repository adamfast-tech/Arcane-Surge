class_name PetArt
extends RefCounted
## Familiers en volume (docs/design/49-bestiaire-cauchemars-familiers.md) : petites créatures en cubes, rendues
## comme le héros (HeroModel : mêmes angles, mêmes lumières), avec leur squelette et leurs animations.
## Repère : x à droite, y en haut, l'avant vers -z. Pattes avant = legR/legL, pattes arrière ou ailes = armR/armL.

const FLYERS := ["lucion", "plumelune", "ecumeur"]
const BIPEDS := ["cristalou"]


## Construit le familier « kind » dans le modèle (voxels, parties, articulations).
static func build(m: HeroModel, kind: String) -> void:
	m.vox.clear()
	m.pivots = {"root": Vector3.ZERO}
	match kind:
		"moussin":
			_moussin(m)
		"lucion":
			_lucion(m)
		"braisillon":
			_braisillon(m)
		"plumelune":
			_plumelune(m)
		"cristalou":
			_cristalou(m)
		"ecumeur":
			_ecumeur(m)
	m._part = "body"
	m._build_surface()


## Ellipsoïde plein (couleur unique, ou dégradé du bas vers le haut).
static func _ell(m: HeroModel, c: Vector3, r: Vector3, col: Color, top: Color = Color(0, 0, 0, 0), glow: bool = false) -> void:
	for x in range(int(floor(c.x - r.x)) - 1, int(ceil(c.x + r.x)) + 2):
		for y in range(int(floor(c.y - r.y)) - 1, int(ceil(c.y + r.y)) + 2):
			for z in range(int(floor(c.z - r.z)) - 1, int(ceil(c.z + r.z)) + 2):
				var d := Vector3((float(x) - c.x) / r.x, (float(y) - c.y) / r.y, (float(z) - c.z) / r.z)
				if d.length_squared() <= 1.0:
					var k := clampf((float(y) - (c.y - r.y)) / (2.0 * r.y), 0.0, 1.0)
					m._put(x, y, z, col.lerp(top, k) if top.a > 0.0 else col, glow)


static func _box(m: HeroModel, a: Vector3i, b: Vector3i, col: Color, glow: bool = false) -> void:
	for x in range(a.x, b.x + 1):
		for y in range(a.y, b.y + 1):
			for z in range(a.z, b.z + 1):
				m._put(x, y, z, col, glow)


## Moussin : hérisson rond couvert de mousse piquée de fleurs, museau clair, petites pattes.
static func _moussin(m: HeroModel) -> void:
	var moss := Color("4f8a34")
	var moss2 := Color("7fbf4a")
	m.pivots.merge({"body": Vector3(0, 3, 0), "head": Vector3(0, 4, -2.5), "legR": Vector3(2, 2, -2), "legL": Vector3(-2, 2, -2),
		"armR": Vector3(2, 2, 2), "armL": Vector3(-2, 2, 2), "tail": Vector3(0, 4, 4)}, true)
	m._part = "body"
	_ell(m, Vector3(0, 4.2, 0.6), Vector3(3.8, 3.0, 4.2), Color("3a6a28"), moss2)
	# Piquants de mousse et fleurs.
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	for i in range(26):
		var a := rng.randf_range(0.0, TAU)
		var e := rng.randf_range(0.15, 1.2)
		var p := Vector3(cos(a) * 3.4 * cos(e), 4.2 + 3.0 * sin(e), 0.8 + sin(a) * 3.8 * cos(e))
		var q := Vector3i(int(round(p.x * 1.12)), int(round(p.y + 0.6)), int(round(p.z * 1.08)))
		if q.z > -3:
			m._put(q.x, q.y, q.z, moss2 if i % 3 else moss)
	for f in [Vector3i(-2, 7, 1), Vector3i(2, 7, 2), Vector3i(0, 8, 3), Vector3i(-3, 5, 3)]:
		m._put(f.x, f.y, f.z, Color("f2a0c8"), false)
		m._put(f.x, f.y + 1, f.z, Color("ffd8ec"), false)
	m._part = "head"
	_ell(m, Vector3(0, 3.6, -3.4), Vector3(2.2, 1.9, 1.8), Color("d8b088"), Color("f2d8b8"))
	m._put(0, 3, -5, Color("e8c8a0"))
	m._put(0, 3, -6, Color("2a1a14"))
	for s: int in [-1, 1]:
		m._put(s, 4, -5, Color("1a1014"))
		m._put(s, 5, -4, Color("f2d8b8"))
		m._put(s * 2, 3, -4, Color("f0a0a0"))
	m._part = "legR"
	_box(m, Vector3i(1, 0, -3), Vector3i(2, 1, -2), Color("6a4a30"))
	m._part = "legL"
	_box(m, Vector3i(-2, 0, -3), Vector3i(-1, 1, -2), Color("6a4a30"))
	m._part = "armR"
	_box(m, Vector3i(1, 0, 2), Vector3i(2, 1, 3), Color("6a4a30"))
	m._part = "armL"
	_box(m, Vector3i(-2, 0, 2), Vector3i(-1, 1, 3), Color("6a4a30"))


## Lucion : luciole-lanterne qui vole, abdomen lumineux, antennes aux pointes claires, ailes pâles.
static func _lucion(m: HeroModel) -> void:
	m.pivots.merge({"body": Vector3(0, 10, 0), "head": Vector3(0, 11, -1.5), "armR": Vector3(1, 11, 0), "armL": Vector3(-1, 11, 0),
		"tail": Vector3(0, 10, 1)}, true)
	m._part = "tail"
	_ell(m, Vector3(0, 9.2, 2.2), Vector3(2.0, 2.0, 2.6), Color("e8c040"), Color("fff2a0"), true)
	for z in [1, 3]:
		for x in range(-2, 3):
			m._put(x, 10, z, Color("6a5a20"))
	m._part = "body"
	_ell(m, Vector3(0, 10.5, -0.4), Vector3(1.4, 1.4, 1.4), Color("2a2a3a"))
	for s: int in [-1, 1]:
		_box(m, Vector3i(s, 7, -1), Vector3i(s, 9, -1), Color("2a2a3a"))
	m._part = "head"
	_ell(m, Vector3(0, 11.0, -2.2), Vector3(1.5, 1.4, 1.3), Color("34344a"))
	for s: int in [-1, 1]:
		m._put(s, 11, -3, Color("c8e8ff"), true)
		m._put(s, 12, -2, Color("2a2a3a"))
		m._put(s * 2, 13, -2, Color("2a2a3a"))
		m._put(s * 2, 14, -3, Color("fff2a0"), true)
	m._part = "armR"
	for x in range(1, 5):
		for z in range(-1, 3 - (x - 1) / 2):
			m._put(x, 11 + (1 if x > 2 else 0), z, Color("d8f0ff"))
	m._part = "armL"
	for x in range(1, 5):
		for z in range(-1, 3 - (x - 1) / 2):
			m._put(-x, 11 + (1 if x > 2 else 0), z, Color("d8f0ff"))


## Braisillon : renardeau orange, ventre clair, oreilles pointues, yeux de braise, queue au bout incandescent.
static func _braisillon(m: HeroModel) -> void:
	var fur := Color("d8541e")
	var fur2 := Color("ff8a3a")
	m.pivots.merge({"body": Vector3(0, 5, 0), "head": Vector3(0, 7, -3), "legR": Vector3(1.5, 4, -2.5), "legL": Vector3(-1.5, 4, -2.5),
		"armR": Vector3(1.5, 4, 2.5), "armL": Vector3(-1.5, 4, 2.5), "tail": Vector3(0, 6, 3.5)}, true)
	m._part = "body"
	_ell(m, Vector3(0, 5.2, 0.4), Vector3(2.3, 2.1, 3.6), Color("f2c49a"), fur2)
	_ell(m, Vector3(0, 5.8, 0.4), Vector3(2.2, 1.6, 3.5), fur, fur2)
	m._part = "head"
	_ell(m, Vector3(0, 8.0, -3.8), Vector3(2.4, 2.2, 2.2), fur, fur2)
	_box(m, Vector3i(-1, 7, -7), Vector3i(1, 7, -6), Color("f2e0c8"))
	m._put(0, 8, -7, Color("1a1014"))
	for s: int in [-1, 1]:
		m._put(s * 2, 7, -5, Color("f2e0c8"))
		m._put(s, 9, -6, Color("ffd070"), true)
		_box(m, Vector3i(s * 2 - (1 if s < 0 else 0), 10, -4), Vector3i(s * 2 + (0 if s < 0 else 1), 11, -4), fur)
		m._put(s * 2, 12, -4, Color("2a1a14"))
		m._put(s * 2, 11, -5, Color("f2c49a"))
	for side: int in [1, -1]:
		m._part = "legR" if side > 0 else "legL"
		_box(m, Vector3i(side, 0, -3), Vector3i(side, 3, -3), Color("2a1a14"))
		m._part = "armR" if side > 0 else "armL"
		_box(m, Vector3i(side, 0, 3), Vector3i(side, 3, 3), Color("2a1a14"))
	m._part = "tail"
	for i in range(6):
		var z := 4 + i
		var y := 6 + i / 2
		var r := 1.6 - absf(float(i) - 2.5) * 0.25
		_ell(m, Vector3(0, y, z), Vector3(r, r, 0.8), fur2 if i < 4 else Color("ffd070"), Color(0, 0, 0, 0), i >= 4)
	m._put(0, 9, 10, Color("fff2c0"), true)


## Plumelune : chouette ronde couleur de lune, grands yeux d'or, aigrettes, croissant d'or sur la poitrine.
static func _plumelune(m: HeroModel) -> void:
	var lite := Color("c8d4ec")
	var dark := Color("7a88a8")
	m.pivots.merge({"body": Vector3(0, 7, 0), "head": Vector3(0, 9, 0), "armR": Vector3(3, 9, 0), "armL": Vector3(-3, 9, 0),
		"legR": Vector3(1, 4, -1), "legL": Vector3(-1, 4, -1), "tail": Vector3(0, 5, 3)}, true)
	m._part = "body"
	_ell(m, Vector3(0, 7.4, 0.2), Vector3(3.0, 3.6, 2.6), dark, lite)
	_ell(m, Vector3(0, 7.0, -1.2), Vector3(2.2, 2.8, 1.4), Color("e8eef8"))
	for p in [Vector3i(-1, 6, -3), Vector3i(0, 5, -3), Vector3i(1, 6, -3), Vector3i(1, 7, -3)]:
		m._put(p.x, p.y, p.z, Color("f2c46b"), true)
	m._part = "head"
	_ell(m, Vector3(0, 10.6, 0.0), Vector3(2.8, 2.2, 2.4), dark, lite)
	_ell(m, Vector3(0, 10.5, -1.6), Vector3(2.4, 1.8, 0.9), Color("e8eef8"))
	for s: int in [-1, 1]:
		_box(m, Vector3i(s, 10, -3), Vector3i(s, 11, -3), Color("ffd070"), true)
		m._put(s, 10, -3, Color("1a1014"))
		m._put(s * 2, 13, 0, dark)
		m._put(s * 2, 14, 1, dark)
	m._put(0, 9, -3, Color("e0a040"))
	m._part = "armR"
	_box(m, Vector3i(3, 5, -1), Vector3i(3, 9, 2), dark)
	m._part = "armL"
	_box(m, Vector3i(-3, 5, -1), Vector3i(-3, 9, 2), dark)
	m._part = "tail"
	_box(m, Vector3i(-1, 4, 2), Vector3i(1, 5, 3), dark)
	m._part = "legR"
	_box(m, Vector3i(1, 3, -1), Vector3i(1, 3, 0), Color("e0a040"))
	m._part = "legL"
	_box(m, Vector3i(-1, 3, -1), Vector3i(-1, 3, 0), Color("e0a040"))


## Cristalou : petit golem de cristal violet, cœur bleu qui bat, éclats sur le dos, yeux lumineux.
static func _cristalou(m: HeroModel) -> void:
	var cry := Color("7a5ac8")
	var cry2 := Color("b89af0")
	m.pivots.merge({"body": Vector3(0, 3, 0), "head": Vector3(0, 9, 0), "armR": Vector3(3.5, 8, 0), "armL": Vector3(-3.5, 8, 0),
		"legR": Vector3(1.5, 3, 0), "legL": Vector3(-1.5, 3, 0), "back": Vector3(0, 7, 2)}, true)
	m._part = "legR"
	_box(m, Vector3i(1, 0, -1), Vector3i(2, 2, 1), Color("4a4a6a"))
	m._part = "legL"
	_box(m, Vector3i(-2, 0, -1), Vector3i(-1, 2, 1), Color("4a4a6a"))
	m._part = "body"
	for y in range(3, 9):
		var w := 3 if y < 8 else 2
		for x in range(-w, w + 1):
			for z in range(-2, 3):
				var facet := (x + y + z) % 3 == 0
				m._put(x, y, z, cry2 if facet else cry)
	_box(m, Vector3i(-1, 5, -3), Vector3i(1, 6, -3), Color("4fe3ff"), true)
	m._put(0, 7, -3, Color("c8f8ff"), true)
	m._part = "head"
	_box(m, Vector3i(-2, 9, -2), Vector3i(2, 11, 1), cry2)
	for s: int in [-1, 1]:
		m._put(s, 10, -3, Color("8ff0ff"), true)
	m._put(0, 12, 0, Color("8ff0ff"), true)
	m._part = "back"
	for p in [[-2, 8, 3, 3], [0, 9, 3, 4], [2, 8, 3, 3]]:
		for k in range(int(p[3])):
			m._put(int(p[0]), int(p[1]) + k, int(p[2]) + (1 if k > 1 else 0), Color("7fe8e0") if k < int(p[3]) - 1 else Color("d8fff8"), k == int(p[3]) - 1)
	m._part = "armR"
	_box(m, Vector3i(4, 4, -1), Vector3i(5, 7, 1), cry)
	m._part = "armL"
	_box(m, Vector3i(-5, 4, -1), Vector3i(-4, 7, 1), cry)


## Écumeur : dragonnet d'écume qui flotte, écailles turquoise, ventre clair, cornes blanches, nageoires d'écume.
static func _ecumeur(m: HeroModel) -> void:
	var sc := Color("2a9a98")
	var sc2 := Color("5ad8c8")
	m.pivots.merge({"body": Vector3(0, 8, 0), "head": Vector3(0, 9, -2.5), "armR": Vector3(2, 9, 0), "armL": Vector3(-2, 9, 0),
		"tail": Vector3(0, 7, 3)}, true)
	m._part = "body"
	_ell(m, Vector3(0, 7.8, 0.6), Vector3(2.0, 2.0, 3.2), Color("a8f0e0"), sc2)
	_ell(m, Vector3(0, 8.4, 0.8), Vector3(1.9, 1.5, 3.0), sc, sc2)
	for z in range(-1, 4):
		m._put(0, 10, z, Color("e8fcff"))
	m._part = "head"
	_ell(m, Vector3(0, 9.6, -3.4), Vector3(1.8, 1.7, 2.0), sc, sc2)
	_box(m, Vector3i(-1, 8, -6), Vector3i(1, 9, -5), sc2)
	for s: int in [-1, 1]:
		m._put(s, 10, -5, Color("8ff8ff"), true)
		m._put(s, 11, -3, Color("f2f8ff"))
		m._put(s, 12, -2, Color("f2f8ff"))
		m._put(s, 8, -6, Color("1a4a4a"))
	m._part = "armR"
	for x in range(2, 6):
		for z in range(-1, 3 - (x - 2) / 2):
			m._put(x, 9 + (x - 2) / 2, z, Color("e8fcff") if (x + z) % 2 else Color("c8f0f8"))
	m._part = "armL"
	for x in range(2, 6):
		for z in range(-1, 3 - (x - 2) / 2):
			m._put(-x, 9 + (x - 2) / 2, z, Color("e8fcff") if (x + z) % 2 else Color("c8f0f8"))
	m._part = "tail"
	for i in range(5):
		var r := 1.3 - float(i) * 0.2
		_ell(m, Vector3(0, 7.2 - float(i) * 0.3, 4.0 + float(i)), Vector3(r, r, 0.8), sc)
	_box(m, Vector3i(-2, 6, 9), Vector3i(2, 7, 9), Color("e8fcff"))


# ---------------------------------------------------------------- animations

## Pose d'un familier pour une animation du héros (HeroModel.ANIMS), même format que HeroModel.pose().
static func pose(kind: String, anim: String, f: int) -> Dictionary:
	var V := Vector3.ZERO
	var fly := kind in FLYERS
	var biped := kind in BIPEDS
	match anim:
		"idle":
			var bob: int = [0, 1, 1, 0][f % 4] if fly else 0
			var flap := 25.0 + 20.0 * float([0, 1, 0, -1][f % 4])
			var d := {"root": [V, Vector3(0, bob, 0)], "head": [Vector3(float([0, 4, 0, -4][f % 4]), float([0, 6, 0, -6][f % 4]), 0), V],
				"tail": [Vector3(0, float([14, 0, -14, 0][f % 4]), 0), V], "body": [V, Vector3(0, -1 if f % 4 == 2 and not fly else 0, 0)]}
			if fly:
				d["armR"] = [Vector3(0, 0, flap), V]
				d["armL"] = [Vector3(0, 0, -flap), V]
			elif biped:
				d["armR"] = [Vector3(0, 0, 4.0 * float(f % 2)), V]
				d["armL"] = [Vector3(0, 0, -4.0 * float(f % 2)), V]
			return d
		"walk":
			var ph := float(f) / 8.0 * TAU
			var sw := sin(ph)
			if fly:
				var fl := 40.0 * sin(ph * 2.0)
				return {"root": [V, Vector3(0, 1 if sin(ph) > 0.0 else 0, 0)], "armR": [Vector3(0, 0, 20.0 + fl), V],
					"armL": [Vector3(0, 0, -20.0 - fl), V], "body": [Vector3(-8, 0, 0), V], "tail": [Vector3(0, 18.0 * sw, 0), V],
					"head": [Vector3(4, 0, 0), V]}
			if biped:
				return {"legR": [Vector3(28.0 * sw, 0, 0), V], "legL": [Vector3(-28.0 * sw, 0, 0), V],
					"armR": [Vector3(-22.0 * sw, 0, 6), V], "armL": [Vector3(22.0 * sw, 0, -6), V],
					"root": [V, Vector3(0, 1 if absf(sw) < 0.5 else 0, 0)], "head": [Vector3(0, 8.0 * sw, 0), V]}
			# Quatre pattes : trot (diagonales ensemble), petits bonds, la queue balance.
			return {"legR": [Vector3(32.0 * sw, 0, 0), V], "armL": [Vector3(32.0 * sw, 0, 0), V],
				"legL": [Vector3(-32.0 * sw, 0, 0), V], "armR": [Vector3(-32.0 * sw, 0, 0), V],
				"root": [V, Vector3(0, 1 if absf(sw) > 0.7 else 0, 0)], "tail": [Vector3(0, 22.0 * sin(ph * 2.0), 0), V],
				"head": [Vector3(5.0 * sw, 0, 0), V]}
		"cast", "victory":
			# Un bond de joie, la tête levée, la queue (ou les ailes) en l'air.
			var up: Array = [0, 2, 4, 5, 4, 2, 0]
			var k := float(up[mini(f, 6)]) / 5.0
			var d2 := {"root": [V, Vector3(0, int(up[mini(f, 6)]), 0)], "head": [Vector3(-18.0 * k, 0, 0), V],
				"tail": [Vector3(-30.0 * k, 0, 0), V], "body": [Vector3(-8.0 * k, 0, 0), V]}
			if fly or biped:
				d2["armR"] = [Vector3(0, 0, 60.0 * k + 10.0), V]
				d2["armL"] = [Vector3(0, 0, -60.0 * k - 10.0), V]
			else:
				d2["legR"] = [Vector3(-30.0 * k, 0, 0), V]
				d2["legL"] = [Vector3(-30.0 * k, 0, 0), V]
				d2["armR"] = [Vector3(25.0 * k, 0, 0), V]
				d2["armL"] = [Vector3(25.0 * k, 0, 0), V]
			return d2
		"hit":
			var kh: float = [1.0, 0.7, 0.4, 0.2, 0.0][mini(f, 4)]
			return {"body": [Vector3(10.0 * kh, 0, 6.0 * kh), V], "head": [Vector3(12.0 * kh, 0, 0), V],
				"_flash": 0.7 if f == 0 else 0.0}
		"defeat":
			var t := clampf(float(f) / 4.0, 0.0, 1.0)
			return {"root": [V, Vector3(0, -round(1.0 * t), 0)], "head": [Vector3(20.0 * t, 0, 0), V],
				"body": [Vector3(6.0 * t, 0, 0), V], "tail": [Vector3(20.0 * t, 0, 0), V]}
	return {}
