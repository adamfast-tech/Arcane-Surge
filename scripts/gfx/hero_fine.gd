class_name HeroFine
extends RefCounted
## Le héros en cubes deux fois plus fins (docs/design/50-heros-en-finesse.md). Le modèle est d'abord construit à
## l'échelle habituelle (HeroModel.build, HeroGear), puis affiné : chaque cube devient 2 × 2 × 2 cubes, les arêtes
## s'arrondissent, chaque matière prend son grain (trame du tissu, mèches, veinures, éclat du métal) et les détails
## se sculptent à cette échelle (yeux, sourcils, nez, lèvres, oreilles, mèches, capuche, broderies). Le
## personnage garde sa taille (33 cubes de haut) ; son image est deux fois plus fine.
##
## Repère fin : le cube grossier x occupe les cubes fins 2x et 2x + 1 ; un point grossier c tombe en 2c + 0,5.
## L'axe du visage passe entre les colonnes fines 0 et 1 : à la distance k de l'axe, colonnes -k et 1 + k.

const RES := 2
## Parties dont les arêtes s'arrondissent (pas les armes ni les petites pièces). Le buste, la robe, les jambes et
## la cape ne s'arrondissent qu'autour de l'axe vertical : leurs étages restent nets (pas de rayures).
const ROUND := ["body", "head", "legs", "arms", "cape", "back", "tail"]
const ROUND_FLAT := ["body", "legs", "cape"]
const SCLERA := Color("efe6dc")
const LASH := Color("150c1c")
const LIP := Color("8a3a44")
const SCAR := "e8b0a0" ## cicatrice (visage balafré) : gardée


## Matière de chaque couleur connue (palettes du héros et de l'équipement) : « metal », « cloth », « leather »,
## « fur », « wood », « stone », « gem », « bone », « skin », « hair ».
static func materials(info: Dictionary) -> Dictionary:
	var out := {}
	var cls_of := {"iron": "metal", "steel": "metal", "gold": "metal", "bronze": "metal", "copper": "metal",
		"silver": "metal", "crystal": "gem", "frost": "gem", "pearl": "gem", "coral": "gem", "obsidian": "stone",
		"stone": "stone", "wood": "wood", "darkwood": "wood", "moonwood": "wood", "bone": "bone", "fur": "fur",
		"leather": "leather", "scale": "leather", "ember": "gem"}
	for d in ItemArt.DYE.keys():
		for h in ItemArt.DYE[d]:
			out[str(h).to_lower()] = "fur" if d == "fur" else "cloth"
	for m in ItemArt.MAT.keys():
		for h in ItemArt.MAT[m]:
			out[str(h).to_lower()] = str(cls_of.get(m, "cloth"))
	for c in info["outfit"]:
		out[(c as Color).to_html(false)] = "cloth"
	for c in info["hair"]:
		out[(c as Color).to_html(false)] = "hair"
	for c in info["skin"]:
		out[(c as Color).to_html(false)] = "skin"
	out[Color("2a2030").to_html(false)] = "leather" ## bottes
	out[Color("6a4a2a").to_html(false)] = "leather" ## ceinture
	out[Color("e0b850").to_html(false)] = "metal" ## boucle
	return out


## Affine le modèle construit (voir l'en-tête). info : palette (PlayerLook.palette) et réglages de build().
static func refine(m: HeroModel, info: Dictionary) -> void:
	var mats := materials(info)
	var coarse: Dictionary = m.vox
	var fine := {}
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		var col: Color = v[0]
		var glow := bool(v[1])
		var part := str(v[2])
		var mat := str(mats.get(col.to_html(false), ""))
		var thick := 0
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			if coarse.has(q + (d as Vector3i)):
				thick += 1
		var rounds := part in ROUND and not glow and thick >= 3
		for a in range(2):
			for b in range(2):
				for c in range(2):
					var s := Vector3i(a * 2 - 1, b * 2 - 1, c * 2 - 1)
					if rounds and _corner_out(coarse, q, s, part in ROUND_FLAT):
						continue
					var f := Vector3i(q.x * 2 + a, q.y * 2 + b, q.z * 2 + c)
					fine[f] = [_grain(col, mat, f), glow, part, mat]
	m.vox = fine
	m.res = RES
	for k in m.pivots.keys():
		m.pivots[k] = (m.pivots[k] as Vector3) * float(RES) + Vector3(0.5, 0.5, 0.5)
	m._wx *= RES
	m._wy *= RES
	_plates(m)
	_pleats(m)
	_stitches(m)
	_face(m, info)
	if str(info["trait"]) == "ears":
		_ears(m, info)
	if bool(info.get("hood", false)):
		_hood(m, info)
	_hems(m, info)
	_jewels(m, info)
	_overhangs(m)


## Le cube fin du coin s (signes) d'un cube grossier dépasse-t-il d'une arête vive ? Oui si, sur au moins deux
## des trois axes, le voisin de ce côté est vide, ainsi que le voisin en diagonale (pas un creux).
static func _corner_out(coarse: Dictionary, q: Vector3i, s: Vector3i, flat: bool = false) -> bool:
	var ex := not coarse.has(q + Vector3i(s.x, 0, 0))
	var ey := not coarse.has(q + Vector3i(0, s.y, 0)) and not flat
	var ez := not coarse.has(q + Vector3i(0, 0, s.z))
	var n := int(ex) + int(ey) + int(ez)
	if n < 2:
		return false
	if ex and ey and coarse.has(q + Vector3i(s.x, s.y, 0)):
		return false
	if ex and ez and coarse.has(q + Vector3i(s.x, 0, s.z)):
		return false
	if ey and ez and coarse.has(q + Vector3i(0, s.y, s.z)):
		return false
	# Le bas des pieds reste à plat sur le sol.
	if s.y < 0 and q.y == 0:
		return false
	return true


static func _hash(f: Vector3i) -> int:
	return absi((f.x * 73856093) ^ (f.y * 19349663) ^ (f.z * 83492791))


## Grain de la matière au cube fin f.
static func _grain(c: Color, mat: String, f: Vector3i) -> Color:
	match mat:
		"cloth":
			# Trame : un damier très doux.
			return c.lightened(0.025) if (f.x + f.y + f.z) % 2 == 0 else c.darkened(0.02)
		"leather":
			var h := _hash(f) % 5
			return c.lightened(0.06) if h == 0 else (c.darkened(0.07) if h == 1 else c)
		"fur":
			var h2 := _hash(f) % 4
			return c.lightened(0.12) if h2 == 0 else (c.darkened(0.12) if h2 == 1 else c)
		"wood":
			return c.darkened(0.12) if (f.y + (_hash(Vector3i(f.x, 0, f.z)) % 3)) % 3 == 0 else c
		"hair":
			# Mèches : un trait sombre sur deux, en long.
			return c.darkened(0.1) if (f.x + f.z) % 2 == 0 else c.lightened(0.04)
		"stone":
			return c.darkened(0.08) if _hash(f) % 3 == 0 else c
	return c


# ---------------------------------------------------------------- outils (repère fin)

static func front(m: HeroModel, x: int, y: int) -> int:
	for z in range(-16, 17):
		if m.vox.has(Vector3i(x, y, z)):
			return z
	return 99


static func _at(m: HeroModel, x: int, y: int, z: int) -> Array:
	return m.vox.get(Vector3i(x, y, z), [])


static func _mat_at(m: HeroModel, x: int, y: int, z: int) -> String:
	var v := _at(m, x, y, z)
	return str(v[3]) if v.size() > 3 else ""


static func _put_f(m: HeroModel, x: int, y: int, z: int, c: Color, glow: bool = false, mat: String = "", part: String = "") -> void:
	var q := Vector3i(x, y, z)
	var old: Array = m.vox.get(q, [])
	var pt := part if part != "" else (str(old[2]) if old.size() > 2 else "head")
	var mt := mat if mat != "" else (str(old[3]) if old.size() > 3 else "")
	m.vox[q] = [c, glow, pt, mt]


## Repeint la face avant (côté visage) de la colonne (x, y) si c'est de la peau.
static func _skin_px(m: HeroModel, x: int, y: int, c: Color, glow: bool = false) -> bool:
	var z := front(m, x, y)
	if z == 99 or _mat_at(m, x, y, z) not in ["skin", "eye"]:
		return false
	_put_f(m, x, y, z, c, glow, "skin")
	return true


## Les deux colonnes symétriques à la distance k de l'axe du visage.
static func _pair(k: int) -> Array:
	return [-k, 1 + k]


# ---------------------------------------------------------------- visage

## Visage de dix colonnes : des yeux en amande (trait de cils étiré vers la tempe, iris lumineux, reflet),
## des sourcils fins, un nez en relief, une bouche d'un trait, un peu de rose aux joues.
static func _face(m: HeroModel, info: Dictionary) -> void:
	var sk: Array = info["skin"]
	var hr: Array = info["hair"]
	var eyes: Color = info["eyes"]
	var base: Color = sk[1]
	# Le visage d'abord nettoyé : peau unie (les yeux, sourcils et bouche grossiers disparaissent, pas une cicatrice).
	for y in range(31, 44):
		for k in range(0, 5):
			for x in _pair(k):
				var z := front(m, x, y)
				if z == 99 or str(_at(m, x, y, z)[2]) != "head":
					continue
				var mt := _mat_at(m, x, y, z)
				if mt == "skin" or (mt == "" and (_at(m, x, y, z)[0] as Color).to_html(false) != SCAR):
					_put_f(m, x, y, z, base, false, "skin")
	var brow: Color = base.lerp(hr[0].lerp(LASH, 0.4), 0.75)
	for side in [0, 1]:
		var col := func(k: int) -> int: return -k if side == 0 else 1 + k
		# Sourcils fins.
		_skin_px(m, col.call(1), 41, brow)
		_skin_px(m, col.call(2), 41, brow)
		# Trait de cils, étiré vers la tempe (l'amande).
		_skin_px(m, col.call(1), 39, LASH)
		_skin_px(m, col.call(2), 39, LASH)
		_skin_px(m, col.call(3), 39, LASH.lerp(base, 0.3))
		# L'œil : iris lumineux, reflet en haut côté tempe, fond plus sombre.
		_skin_px(m, col.call(1), 38, eyes, true)
		_skin_px(m, col.call(2), 38, Color(1, 1, 1).lerp(eyes, 0.15), true)
		_skin_px(m, col.call(1), 37, eyes.darkened(0.35), true)
		_skin_px(m, col.call(2), 37, eyes.lightened(0.1), true)
		# Ombre sous l'œil, rose aux joues.
		_skin_px(m, col.call(3), 37, base.darkened(0.06))
		_skin_px(m, col.call(3), 35, base.lerp(Color("e07a7a"), 0.2))
	# Nez : un cube fin en relief (la lumière le dessine), l'ombre d'une narine.
	for x in _pair(0):
		var z := front(m, x, 35)
		if z != 99 and _mat_at(m, x, 35, z) == "skin":
			_put_f(m, x, 35, z - 1, base.lightened(0.04), false, "skin", "head")
	_skin_px(m, 0, 34, base.darkened(0.14))
	# Bouche : un trait.
	for x in _pair(0):
		_skin_px(m, x, 32, base.lerp(LIP, 0.5))
	_skin_px(m, -1, 32, base.lerp(LIP, 0.22))
	_skin_px(m, 2, 32, base.lerp(LIP, 0.22))


# ---------------------------------------------------------------- oreilles, capuche, liserés

## Oreilles d'elfe : effilées, qui sortent de la capuche vers l'arrière et le haut.
static func _ears(m: HeroModel, info: Dictionary) -> void:
	var sk: Array = info["skin"]
	# Les oreilles grossières s'effacent.
	for q in m.vox.keys():
		var f: Vector3i = q
		if absf(float(f.x) - 0.5) >= 7.0 and f.y >= 36 and f.y <= 43 and str(m.vox[f][3]) == "skin":
			m.vox.erase(f)
	# Profil d'une oreille (côté droit) : [x, y bas, y haut, z avant, z arrière].
	var prof := [[7, 36, 38, 0, 2], [8, 37, 39, 0, 2], [9, 38, 40, 1, 2], [10, 39, 41, 1, 2], [11, 41, 42, 2, 2], [12, 42, 43, 2, 2]]
	for side in [1, -1]:
		for r in prof:
			var x := int(r[0]) if side == 1 else 1 - int(r[0])
			for y in range(int(r[1]), int(r[2]) + 1):
				for z in range(int(r[3]), int(r[4]) + 1):
					var inner := z == int(r[3]) and y == int(r[1]) and int(r[0]) <= 10
					var c: Color = sk[0].lerp(Color("c86a74"), 0.2) if inner else (sk[2] if int(r[0]) >= 11 else sk[1])
					_put_f(m, x, y, z, c, false, "skin", "head")


## Capuche : ouverture arrondie sur le visage, doublure dans l'ombre, bord éclairé, plis, mèches qui s'échappent.
static func _hood(m: HeroModel, info: Dictionary) -> void:
	var o: Array = info["outfit"]
	var hr: Array = info["hair"]
	# Coins de l'ouverture comblés : un ovale plutôt qu'un rectangle.
	for c in [[4, 43], [4, 42], [3, 43], [4, 32]]:
		for x in _pair(int(c[0])):
			var z := front(m, x, int(c[1]))
			if z != 99 and _mat_at(m, x, int(c[1]), z) == "skin":
				_put_f(m, x, int(c[1]), z, o[0], false, "cloth")
	var rim := {}
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[2]) != "head" or str(v[3]) != "cloth" or f.y < 31 or f.z > 1:
			continue
		# Bord de l'ouverture : à côté de la peau.
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, -1, 0), Vector3i(0, 0, -1)]:
			var nv: Array = m.vox.get(f + (d as Vector3i), [])
			if not nv.is_empty() and str(nv[3]) in ["skin", "hair"] and str(nv[2]) == "head":
				rim[f] = true
	# Doublure : l'intérieur de la capuche, dans l'ombre autour du visage.
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[2]) == "head" and str(v[3]) == "cloth" and f.z <= 0 and absf(float(f.x) - 0.5) <= 7.0 and f.y >= 31 and f.y <= 45:
			m.vox[f] = [o[0].darkened(0.25) if not rim.has(f) else o[2].lightened(0.1), false, "head", "cloth"]
	# Plis : de longs traits qui descendent du sommet vers la nuque.
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[2]) != "head" or str(v[3]) != "cloth" or f.y < 33 or f.z < 2:
			continue
		if (f.x + 40) % 5 == 0:
			m.vox[f] = [(v[0] as Color).darkened(0.22), false, "head", "cloth"]
		elif (f.x + 41) % 5 == 0:
			m.vox[f] = [(v[0] as Color).lightened(0.1), false, "head", "cloth"]
	# Mèches sur le front et le long des joues.
	var lens := [[0, 43, 43], [1, 43, 42], [2, 43, 43], [3, 42, 40], [4, 41, 34]]
	for r in lens:
		for x in _pair(int(r[0])):
			for y in range(int(r[2]), int(r[1]) + 1):
				var z := front(m, x, y)
				if z != 99 and _mat_at(m, x, y, z) == "skin":
					_put_f(m, x, y, z, hr[1] if (x + y) % 2 else hr[0], false, "hair")


## Liserés brodés : sur la couleur du liseré, un motif fin (losanges) ; la boucle de ceinture gravée.
static func _hems(m: HeroModel, info: Dictionary) -> void:
	var trim: Color = info["trim"]
	var key := trim.to_html(false)
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if (v[0] as Color).to_html(false) != key:
			continue
		var pat := (f.x + f.y) % 4 == 0 or (f.x - f.y + 400) % 4 == 0
		m.vox[f] = [trim.lightened(0.3) if pat else trim.darkened(0.08), v[1], v[2], "trim"]


# ---------------------------------------------------------------- armure, plis, coutures, ombres

## Armure de métal du buste : des lames horizontales (un trait sombre, un bord clair au-dessus), des rivets
## aux extrémités ; les épaulières de métal prennent un bord clair et un rivet.
static func _plates(m: HeroModel) -> void:
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[3]) != "metal" or bool(v[1]):
			continue
		var part := str(v[2])
		var c: Color = v[0]
		if part == "body" and f.y >= 18 and f.y <= 29:
			var band := (f.y - 18) % 4
			if band == 0:
				c = c.darkened(0.28)
				if absi(f.x * 2 - 1) >= 7 and (f.x + f.z) % 2 == 0:
					c = Color(1, 1, 1).lerp(v[0], 0.35) ## rivet
			elif band == 1:
				c = c.lightened(0.14)
		elif part == "arms" and f.y >= 24:
			if not m.vox.has(f + Vector3i(0, -1, 0)):
				c = c.lightened(0.2) ## bord de l'épaulière
			elif f.y == 27 and (f.x + f.z) % 3 == 0:
				c = Color(1, 1, 1).lerp(c, 0.4)
		m.vox[f] = [c, v[1], part, "metal"]


## Plis de la robe : des plis rayonnants, sombres au creux et clairs sur l'arête, du bas jusqu'à la taille.
static func _pleats(m: HeroModel) -> void:
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[2]) != "body" or str(v[3]) != "cloth" or f.y > 20 or bool(v[1]):
			continue
		var ang := atan2(float(f.z) - 0.5, float(f.x) - 0.5)
		var t := fposmod(ang / TAU * 22.0 + float(f.y) * 0.03, 1.0)
		var c: Color = v[0]
		if t < 0.18:
			c = c.darkened(0.3)
		elif t < 0.34:
			c = c.lightened(0.15)
		m.vox[f] = [c, v[1], v[2], v[3]]


## Coutures du cuir : un trait clair en pointillés au milieu de la ceinture et au revers des bottes.
static func _stitches(m: HeroModel) -> void:
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if str(v[3]) != "leather" or bool(v[1]):
			continue
		var belt := str(v[2]) == "body" and f.y == 20 and not m.vox.has(f + Vector3i(0, 1, 0)) == false
		var cuff := str(v[2]) == "legs" and not m.vox.has(f + Vector3i(0, 1, 0))
		if (belt or cuff) and (f.x + f.z) % 2 == 0:
			m.vox[f] = [(v[0] as Color).lightened(0.32), v[1], v[2], v[3]]


## Ombres portées : une face sous un surplomb (bord de la cuirasse, capuche, menton, nez) s'assombrit.
static func _overhangs(m: HeroModel) -> void:
	var dark := []
	for q in m.vox.keys():
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if bool(v[1]) or str(v[3]) in ["skin", "hair"]:
			continue
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			var side: Vector3i = f + (d as Vector3i)
			if not m.vox.has(side) and m.vox.has(side + Vector3i(0, 1, 0)):
				dark.append(f)
				break
	for f in dark:
		var v: Array = m.vox[f]
		m.vox[f] = [(v[0] as Color).darkened(0.16), v[1], v[2], v[3]]


## Pièces d'équipement : la gemme d'un plastron de métal (cuirasse) brille au centre de la poitrine ; les
## gantelets prennent des rivets sur les phalanges.
static func _jewels(m: HeroModel, info: Dictionary) -> void:
	var gear: Dictionary = info.get("gear", {})
	if gear.has("armor") and str((gear["armor"] as Dictionary).get("t", "")) == "cuirasse":
		var gem := Color(str((gear["armor"] as Dictionary).get("g", "f2c46b")))
		var cells := [[0, 26, gem.lightened(0.45)], [1, 26, gem], [0, 25, gem], [1, 25, gem.darkened(0.3)]]
		for c in cells:
			var x := int(c[0])
			var y := int(c[1])
			var z := front(m, x, y)
			if z != 99 and str(_at(m, x, y, z)[2]) == "body":
				_put_f(m, x, y, z, c[2], true, "gem")
		# La monture : un anneau sombre autour.
		for c in [[-1, 25], [-1, 26], [2, 25], [2, 26], [0, 27], [1, 27], [0, 24], [1, 24]]:
			var z2 := front(m, int(c[0]), int(c[1]))
			if z2 != 99 and _mat_at(m, int(c[0]), int(c[1]), z2) == "metal":
				_put_f(m, int(c[0]), int(c[1]), z2, (_at(m, int(c[0]), int(c[1]), z2)[0] as Color).darkened(0.35))
	if gear.has("hands") and str((gear["hands"] as Dictionary).get("t", "")) == "gantelets":
		for q in m.vox.keys():
			var f: Vector3i = q
			var v: Array = m.vox[f]
			if str(v[2]) == "arms" and str(v[3]) == "metal" and f.y >= 14 and f.y <= 17 and (f.y + f.z) % 2 == 0 \
					and not m.vox.has(f + Vector3i(0, 0, -1)):
				m.vox[f] = [Color(1, 1, 1).lerp(v[0], 0.45), v[1], v[2], v[3]]
