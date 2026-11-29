class_name HeroFine
extends RefCounted
## Le héros en cubes quatre fois plus fins (docs/design/50-heros-en-finesse.md). Le modèle est d'abord construit
## à l'échelle habituelle (HeroModel.build, HeroGear), puis affiné : chaque cube devient R × R × R cubes, les
## arêtes s'arrondissent, chaque matière prend son grain (trame du tissu, mèches, veinures, éclat du métal) et les
## détails se sculptent à cette échelle (yeux, sourcils, nez, lèvres, oreilles, mèches, capuche, broderies). Le
## personnage garde sa taille (33 cubes de haut) ; son image est R fois plus fine.
##
## Repère fin : le cube grossier c occupe les cubes fins R·c à R·c + R − 1 ; un point grossier t tombe en
## R·t + (R − 1) / 2. L'axe du visage passe entre les colonnes fines R/2 − 1 et R/2 : à la distance k de l'axe,
## colonnes R/2 − 1 − k et R/2 + k. Les détails du visage sont dessinés pour R = 4.

const RES := 4
## Parties dont les arêtes s'arrondissent (pas les armes ni les petites pièces). Le buste, la robe, les jambes et
## la cape ne s'arrondissent qu'autour de l'axe vertical : leurs étages restent nets (pas de rayures).
const ROUND := ["body", "head", "legs", "arms", "cape", "back", "tail"]
const ROUND_FLAT := ["body", "legs", "cape"]
const SCLERA := Color("efe6dc")
const LASH := Color("150c1c")
const LIP := Color("8a3a44")
const SCAR := "e8b0a0" ## cicatrice (visage balafré) : gardée
const DIRS := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 1, 0), Vector3i(0, -1, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]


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
	out[(info["trim"] as Color).to_html(false)] = "trim"
	for c in info["skin"]:
		out[(c as Color).to_html(false)] = "skin"
	out[Color("2a2030").to_html(false)] = "leather" ## bottes
	out[Color("6a4a2a").to_html(false)] = "leather" ## ceinture
	out[Color("e0b850").to_html(false)] = "metal" ## boucle
	return out


## Affine le modèle construit (voir l'en-tête). info : palette (PlayerLook.palette) et réglages de build().
## Les retouches de couleur ne parcourent que les cubes fins de surface (m._shell) : l'intérieur ne se voit pas.
static func refine(m: HeroModel, info: Dictionary) -> void:
	var R := RES
	var mats := materials(info)
	var coarse: Dictionary = m.vox
	var sk: Array = info["skin"]
	# La tête de peau sera refaite en ellipsoïde lisse, les oreilles d'elfe en lames effilées : leurs cubes
	# grossiers s'effacent d'abord (pas le cou).
	var mouth := (sk[0] as Color).darkened(0.25).to_html(false)
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		if str(v[2]) != "head" or q.y < 16 or absi(q.x) > 5:
			continue
		var mt := str(mats.get((v[0] as Color).to_html(false), ""))
		if mt == "skin" or (mt in ["", "trim"] and (bool(v[1]) or (v[0] as Color).to_html(false) == mouth)):
			coarse.erase(q)
	var fine := {}
	var erodable := {} ## cubes fins qui peuvent s'arrondir -> arrondi seulement autour de l'axe vertical
	var near := {} ## cubes fins proches d'une face exposée : candidats à la surface
	var depth := R / 2 ## épaisseur de l'arrondi (cubes fins) : un demi-cube grossier
	var band := depth + 1
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		var col: Color = v[0]
		var glow := bool(v[1])
		var part := str(v[2])
		var mat := str(mats.get(col.to_html(false), ""))
		var ox0 := not coarse.has(q + Vector3i(-1, 0, 0))
		var ox1 := not coarse.has(q + Vector3i(1, 0, 0))
		var oy0 := not coarse.has(q + Vector3i(0, -1, 0))
		var oy1 := not coarse.has(q + Vector3i(0, 1, 0))
		var oz0 := not coarse.has(q + Vector3i(0, 0, -1))
		var oz1 := not coarse.has(q + Vector3i(0, 0, 1))
		var thick := 6 - int(ox0) - int(ox1) - int(oy0) - int(oy1) - int(oz0) - int(oz1)
		var rounds := part in ROUND and not glow and thick >= 3
		var flat := part in ROUND_FLAT
		var exposed := ox0 or ox1 or oy0 or oy1 or oz0 or oz1
		for a in range(R):
			for b in range(R):
				for c in range(R):
					var f := Vector3i(q.x * R + a, q.y * R + b, q.z * R + c)
					fine[f] = [_grain(col, mat, f, R), glow, part, mat]
					if not exposed:
						continue
					var nx := (a < band and ox0) or (a >= R - band and ox1)
					var nz := (c < band and oz0) or (c >= R - band and oz1)
					var ny := (b < band and oy0) or (b >= R - band and oy1)
					if nx or ny or nz:
						near[f] = true
					# Près d'une face exposée : candidat à l'arrondi.
					if rounds and ((a < depth and ox0) or (a >= R - depth and ox1) or (c < depth and oz0) or (c >= R - depth and oz1) \
							or (not flat and ((b < depth and oy0 and q.y > 0) or (b >= R - depth and oy1)))):
						erodable[f] = flat
	m.vox = fine
	m.res = R
	_erode(m, erodable, depth)
	for k in m.pivots.keys():
		m.pivots[k] = (m.pivots[k] as Vector3) * float(R) + Vector3.ONE * (float(R) - 1.0) * 0.5
	for f in _smooth_head(m, sk):
		near[f] = true
	if str(info["trait"]) == "ears":
		for f in _ears(m, info):
			near[f] = true
	# La surface : les cubes fins qui ont un voisin vide.
	var shell: Array = []
	for p in near.keys():
		var f: Vector3i = p
		if not m.vox.has(f):
			continue
		for d in DIRS:
			if not m.vox.has(f + (d as Vector3i)):
				shell.append(f)
				break
	m._shell = shell
	_plates(m, shell)
	_pleats(m, shell)
	_stitches(m, shell)
	_edges(m, shell)
	_face(m, info)
	if bool(info.get("hood", false)):
		_hood(m, info, shell)
	_hems(m, shell)
	_jewels(m, info, shell)
	_overhangs(m, shell)


## Arrondi des arêtes vives : à chaque passe, un cube fin exposé sur deux axes (ou trois) disparaît. Le buste,
## la robe, les jambes et la cape n'ont que les axes horizontaux.
static func _erode(m: HeroModel, erodable: Dictionary, passes: int) -> void:
	for i in range(passes):
		var gone: Array = []
		for p in erodable.keys():
			var f: Vector3i = p
			if not m.vox.has(f):
				continue
			var n := 0
			if not m.vox.has(f + Vector3i(1, 0, 0)) or not m.vox.has(f + Vector3i(-1, 0, 0)):
				n += 1
			if not m.vox.has(f + Vector3i(0, 0, 1)) or not m.vox.has(f + Vector3i(0, 0, -1)):
				n += 1
			if not bool(erodable[f]) and (not m.vox.has(f + Vector3i(0, 1, 0)) or (not m.vox.has(f + Vector3i(0, -1, 0)) and f.y > 0)):
				n += 1
			if n >= 2:
				gone.append(f)
		for f in gone:
			m.vox.erase(f)
			erodable.erase(f)


static func _hash(f: Vector3i) -> int:
	return absi((f.x * 73856093) ^ (f.y * 19349663) ^ (f.z * 83492791))


## Grain de la matière au cube fin f.
static func _grain(c: Color, mat: String, f: Vector3i, R: int) -> Color:
	match mat:
		"cloth":
			# Trame : un damier très doux, et un fil plus marqué tous les deux rangs.
			var w := c.lightened(0.025) if (f.x + f.y + f.z) % 2 == 0 else c.darkened(0.02)
			return w.darkened(0.03) if f.y % 4 == 0 else w
		"leather":
			var h := _hash(f) % 6
			return c.lightened(0.07) if h == 0 else (c.darkened(0.08) if h == 1 else c)
		"fur":
			var h2 := _hash(Vector3i(f.x, f.y / 2, f.z)) % 4
			return c.lightened(0.14) if h2 == 0 else (c.darkened(0.14) if h2 == 1 else c)
		"wood":
			return c.darkened(0.14) if (f.y + (_hash(Vector3i(f.x, 0, f.z)) % 4)) % 4 == 0 else c
		"hair":
			# Mèches : des fils en long, clairs et sombres.
			var k := (f.x + f.z * 2 + (_hash(Vector3i(f.x, 0, f.z)) % 3)) % 4
			return c.darkened(0.14) if k == 0 else (c.lightened(0.08) if k == 2 else c)
		"stone":
			return c.darkened(0.08) if _hash(f) % 3 == 0 else c
		"metal":
			# Métal brossé : de fines stries horizontales.
			return c.darkened(0.04) if f.y % 3 == 0 else c
	return c


# ---------------------------------------------------------------- outils (repère fin)

static func front(m: HeroModel, x: int, y: int) -> int:
	for z in range(-40, 41):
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
	if old.size() > 4:
		m.vox[q] = [c, glow, pt, mt, old[4]] ## garde la normale lisse
	else:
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
	return [RES / 2 - 1 - k, RES / 2 + k]


## Colonne à la distance k de l'axe, côté gauche (side 0) ou droit (side 1).
static func _col(side: int, k: int) -> int:
	return RES / 2 - 1 - k if side == 0 else RES / 2 + k


## Symétrique d'une colonne par rapport à l'axe du visage.
static func _mirror(x: int) -> int:
	return RES - 1 - x


# ---------------------------------------------------------------- visage (R = 4)
# Rangées fines : la tête va de 64 à 91, l'ouverture de la capuche de 64 à 87 et sur dix colonnes de chaque côté
# de l'axe (k 0 à 9). Yeux 76-80, sourcils 81-83, nez 69-75, bouche 64-66.

## Visage : des yeux en amande (cils, blanc, iris lumineux, pupille, reflet, paupière), des sourcils arqués, un nez
## en relief avec ses narines, des lèvres, du rose aux joues.
static func _face(m: HeroModel, info: Dictionary) -> void:
	var sk: Array = info["skin"]
	var hr: Array = info["hair"]
	var eyes: Color = info["eyes"]
	var base: Color = sk[1]
	# Le visage d'abord nettoyé : peau unie (les yeux, sourcils et bouche grossiers disparaissent, pas une cicatrice).
	for y in range(62, 88):
		for k in range(0, 10):
			for x in _pair(k):
				var z := front(m, x, y)
				if z == 99 or str(_at(m, x, y, z)[2]) != "head":
					continue
				var mt := _mat_at(m, x, y, z)
				if mt == "skin" or (mt in ["", "trim"] and (_at(m, x, y, z)[0] as Color).to_html(false) != SCAR):
					_put_f(m, x, y, z, base, false, "skin")
	var brow: Color = base.lerp(hr[0].lerp(LASH, 0.4), 0.8)
	var iris_d := eyes.darkened(0.45)
	var pupil := eyes.darkened(0.8)
	for side in [0, 1]:
		# Sourcils arqués, qui remontent vers la tempe.
		for c in [[2, 81], [3, 82], [4, 82], [5, 83], [6, 83]]:
			_skin_px(m, _col(side, int(c[0])), int(c[1]), brow)
		_skin_px(m, _col(side, 7), 83, base.lerp(brow, 0.5))
		# Trait de cils, et le coin extérieur qui s'étire (l'amande).
		for k in range(2, 7):
			_skin_px(m, _col(side, k), 80, LASH)
		_skin_px(m, _col(side, 7), 81, LASH.lerp(base, 0.25))
		_skin_px(m, _col(side, 1), 79, LASH.lerp(base, 0.55))
		# L'œil : le haut dans l'ombre de la paupière, la pupille, le reflet, le blanc de part et d'autre.
		var rows := {
			79: [SCLERA.darkened(0.18), iris_d, pupil, iris_d, SCLERA.darkened(0.25)],
			78: [SCLERA.darkened(0.04), Color(1, 1, 1), pupil, eyes, SCLERA.darkened(0.08)],
			77: [SCLERA.darkened(0.1), eyes.lightened(0.25), eyes, eyes.lightened(0.3), SCLERA.darkened(0.14)],
		}
		for y in rows.keys():
			var cs: Array = rows[y]
			for i in range(5):
				var k := 2 + i
				var c: Color = cs[i]
				var lit := i >= 1 and i <= 3
				_skin_px(m, _col(side, k), int(y), c, lit)
		# Paupière du bas, ombre sous l'œil.
		for k in [3, 4, 5]:
			_skin_px(m, _col(side, k), 76, base.darkened(0.12))
		_skin_px(m, _col(side, 2), 76, base.darkened(0.05))
		_skin_px(m, _col(side, 6), 76, base.darkened(0.05))
		for k in [3, 4, 5]:
			_skin_px(m, _col(side, k), 75, base.darkened(0.04))
		# Rose aux joues.
		for c in [[5, 72], [6, 72], [7, 72], [5, 73], [6, 73]]:
			_skin_px(m, _col(side, int(c[0])), int(c[1]), base.lerp(Color("e07a7a"), 0.18))
		# Ombre sous les pommettes, le long de la joue.
		for y in range(65, 71):
			_skin_px(m, _col(side, 8), y, base.darkened(0.06))
	# Nez : l'arête éclairée, le bout et les ailes en relief, les narines dans l'ombre.
	for y in range(72, 76):
		for x in _pair(0):
			_skin_px(m, x, y, base.lightened(0.05 if y > 73 else 0.03))
	for y in [70, 71]:
		for k in [0, 1]:
			for x in _pair(k):
				var z := front(m, x, y)
				if z != 99 and _mat_at(m, x, y, z) == "skin":
					_put_f(m, x, y, z - 1, base.lightened(0.06) if (k == 0 and y == 71) else (base if k == 0 else base.darkened(0.04)), false, "skin", "head")
					m._shell.append(Vector3i(x, y, z - 1))
	for x in _pair(1):
		_skin_px(m, x, 69, base.darkened(0.32))
	for x in _pair(0):
		_skin_px(m, x, 69, base.darkened(0.14))
	# Lèvres : la fente, la lèvre du haut, la lèvre du bas plus claire, les coins qui remontent à peine.
	for k in [0, 1, 2]:
		for x in _pair(k):
			_skin_px(m, x, 66, base.lerp(LIP, 0.62 if k < 2 else 0.45))
			_skin_px(m, x, 67, base.lerp(LIP, 0.2))
	for x in _pair(3):
		_skin_px(m, x, 67, base.lerp(LIP, 0.3))
	for k in [0, 1]:
		for x in _pair(k):
			_skin_px(m, x, 65, base.lerp(Color("c86a74"), 0.32 if k == 0 else 0.22))
			_skin_px(m, x, 64, base.darkened(0.06))


## La tête de peau refaite en ellipsoïde lisse à l'échelle fine (au lieu de disques empilés, qui laissaient des
## marches sur les joues) ; la capuche, les cheveux, les cornes et les défenses restent tels quels.
static func _smooth_head(m: HeroModel, sk: Array) -> Array:
	var R := float(RES)
	var cx := R * 0.5 - 0.5
	var cy := 19.0 * R + (R - 1.0) * 0.5
	var cz := (R - 1.0) * 0.5
	var rx := 3.7 * R
	var ry := 3.55 * R
	var rzf := 3.0 * R ## le visage, un peu plus plat
	var rzb := 3.35 * R
	var lo := Vector3i(int(floor(cx - rx)) - 2, int(floor(cy - ry)) - 1, int(floor(cz - rzf)) - 2)
	var hi := Vector3i(int(ceil(cx + rx)) + 2, int(ceil(cy + ry)) + 2, int(ceil(cz + rzb)) + 2)
	var made: Array = []
	for y in range(lo.y, hi.y + 1):
		var dy := (float(y) - cy) / ry
		if absf(dy) > 1.0:
			continue
		for x in range(lo.x, hi.x + 1):
			var dx := (float(x) - cx) / rx
			for z in range(lo.z, hi.z + 1):
				var dz := (float(z) - cz) / (rzf if float(z) < cz else rzb)
				if dx * dx + dy * dy + dz * dz > 1.0:
					continue
				var f := Vector3i(x, y, z)
				if not m.vox.has(f):
					# Normale lisse : celle de l'ellipsoïde (pas celle des faces des cubes, en escalier).
					var nrm := Vector3(dx / rx, dy / ry, dz / (rzf if float(z) < cz else rzb)).normalized()
					m.vox[f] = [sk[1], false, "head", "skin", nrm]
					made.append(f)
	return made


# ---------------------------------------------------------------- oreilles, capuche

## Oreilles d'elfe : longues lames effilées qui sortent de la capuche vers l'arrière et le haut, creux rosé.
static func _ears(m: HeroModel, info: Dictionary) -> Array:
	var sk: Array = info["skin"]
	var made: Array = []
	for i in range(12):
		var t := float(i) / 11.0
		var x := 15 + i
		var yc := 75.0 + 15.0 * t
		var half := 3.6 * (1.0 - t) + 0.4
		var z0 := int(round(1.0 + 4.0 * t))
		var z1 := z0 + maxi(1, int(round(3.0 * (1.0 - t))))
		for y in range(int(floor(yc - half)), int(ceil(yc + half)) + 1):
			for z in range(z0, z1 + 1):
				var inner := z == z0 and absf(float(y) - yc) < half - 1.2 and i <= 8
				var c: Color = sk[0].lerp(Color("c86a74"), 0.3) if inner else (sk[2] if i >= 9 or y >= int(yc + half) else sk[1])
				_put_f(m, x, y, z, c, false, "skin", "head")
				_put_f(m, _mirror(x), y, z, c, false, "skin", "head")
				made.append(Vector3i(x, y, z))
				made.append(Vector3i(_mirror(x), y, z))
	return made


## Capuche : ouverture arrondie, doublure dans l'ombre, bord éclairé, plis, mèches qui s'échappent.
static func _hood(m: HeroModel, info: Dictionary, shell: Array) -> void:
	var o: Array = info["outfit"]
	var hr: Array = info["hair"]
	var axis := float(RES) * 0.5 - 0.5
	# Coins de l'ouverture comblés : un ovale plutôt qu'un rectangle.
	for c in [[9, 87], [9, 86], [9, 85], [8, 87], [8, 86], [7, 87], [9, 64], [9, 65], [8, 64]]:
		for x in _pair(int(c[0])):
			var z := front(m, x, int(c[1]))
			if z != 99 and _mat_at(m, x, int(c[1]), z) == "skin":
				_put_f(m, x, int(c[1]), z, o[0], false, "cloth")
	var rim := {}
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[2]) != "head" or str(v[3]) != "cloth" or f.y < 62 or f.z > 3:
			continue
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, -1, 0), Vector3i(0, 0, -1)]:
			var nv: Array = m.vox.get(f + (d as Vector3i), [])
			if not nv.is_empty() and str(nv[3]) in ["skin", "hair"] and str(nv[2]) == "head":
				rim[f] = true
	# Doublure : l'intérieur de la capuche, dans l'ombre autour du visage ; le bord, éclairé.
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[2]) == "head" and str(v[3]) == "cloth" and f.z <= 3 and absf(float(f.x) - axis) <= 15.0 and f.y >= 62 and f.y <= 92:
			m.vox[f] = [o[0].darkened(0.25) if not rim.has(f) else o[2].lightened(0.12), false, "head", "cloth"]
	# Plis : de longs traits qui descendent du sommet vers la nuque, ombre puis arête claire.
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[2]) != "head" or str(v[3]) != "cloth" or f.y < 66 or f.z < 6:
			continue
		var t := posmod(f.x + 80, 9)
		if t <= 1:
			m.vox[f] = [(v[0] as Color).darkened(0.24), false, "head", "cloth"]
		elif t == 2:
			m.vox[f] = [(v[0] as Color).lightened(0.12), false, "head", "cloth"]
	# Mèches : sur le front (de longueurs inégales, avec un reflet) et le long des joues.
	var bottom := [84, 82, 85, 83, 84, 82, 85, 83, 70, 66]
	for side in [0, 1]:
		for k in range(10):
			var x := _col(side, k)
			for y in range(int(bottom[k]), 88):
				var z := front(m, x, y)
				if z == 99 or _mat_at(m, x, y, z) != "skin":
					continue
				var c: Color = hr[1] if (k + y) % 3 else hr[0]
				if y == 87 and k in [2, 5]:
					c = hr[2]
				elif y == int(bottom[k]):
					c = hr[0] ## pointe de la mèche, plus sombre
				_put_f(m, x, y, z, c, false, "hair")


# ---------------------------------------------------------------- liserés, armure, plis, coutures, ombres

## Liserés brodés : sur la couleur du liseré, un motif fin (chevrons).
static func _hems(m: HeroModel, shell: Array) -> void:
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[3]) != "trim":
			continue
		var pat := posmod(f.x + f.y, 6) == 0 or posmod(f.x - f.y, 6) == 0
		m.vox[f] = [(v[0] as Color).lightened(0.3) if pat else (v[0] as Color).darkened(0.08), v[1], v[2], "trim"]


## Armure de métal du buste : des lames horizontales (un trait sombre, un bord clair au-dessus), des rivets
## aux extrémités ; les épaulières de métal prennent un bord clair et une rangée de rivets.
static func _plates(m: HeroModel, shell: Array) -> void:
	var R := RES
	var axis := float(R) * 0.5 - 0.5
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[3]) != "metal" or bool(v[1]):
			continue
		var part := str(v[2])
		var c: Color = v[0]
		if part == "body" and f.y >= 9 * R and f.y < 15 * R:
			var band := posmod(f.y - 9 * R, 2 * R)
			if band == 0:
				c = c.darkened(0.3)
				if absf(float(f.x) - axis) >= 12.0 and posmod(f.x + f.z, 3) == 0:
					c = Color(1, 1, 1).lerp(v[0], 0.3) ## rivet
			elif band == 1:
				c = c.lightened(0.16)
		elif part == "arms" and f.y >= 12 * R:
			if not m.vox.has(f + Vector3i(0, -1, 0)):
				c = c.lightened(0.22) ## bord de l'épaulière
			elif f.y == 13 * R + 2 and posmod(f.x + f.z, 3) == 0:
				c = Color(1, 1, 1).lerp(c, 0.35)
		m.vox[f] = [c, v[1], part, "metal"]


## Plis de la robe : des plis rayonnants, sombres au creux et clairs sur l'arête, du bas jusqu'à la taille.
static func _pleats(m: HeroModel, shell: Array) -> void:
	var R := RES
	var axis := float(R) * 0.5 - 0.5
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[2]) != "body" or str(v[3]) != "cloth" or f.y > 10 * R or bool(v[1]):
			continue
		var ang := atan2(float(f.z) - axis, float(f.x) - axis)
		var t := fposmod(ang / TAU * 26.0 + float(f.y) * 0.012, 1.0)
		var c: Color = v[0]
		if t < 0.14:
			c = c.darkened(0.32)
		elif t < 0.24:
			c = c.darkened(0.12)
		elif t < 0.36:
			c = c.lightened(0.16)
		m.vox[f] = [c, v[1], v[2], v[3]]


## Coutures du cuir : un trait clair en pointillés au milieu de la ceinture et au revers des bottes.
static func _stitches(m: HeroModel, shell: Array) -> void:
	var R := RES
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[3]) != "leather" or bool(v[1]):
			continue
		var belt := str(v[2]) == "body" and f.y == 10 * R + R / 2
		var cuff := str(v[2]) == "legs" and not m.vox.has(f + Vector3i(0, 1, 0))
		if (belt or cuff) and posmod(f.x + f.z, 4) < 2:
			m.vox[f] = [(v[0] as Color).lightened(0.34), v[1], v[2], v[3]]


## Tranchants : le métal des armes brille sur ses arêtes.
static func _edges(m: HeroModel, shell: Array) -> void:
	var lit: Array = []
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if str(v[3]) != "metal" or not str(v[2]).begins_with("hand") and not str(v[2]).begins_with("wpn"):
			continue
		var n := 0
		for d in DIRS:
			if not m.vox.has(f + (d as Vector3i)):
				n += 1
		if n >= 3:
			lit.append(f)
	for f in lit:
		var v: Array = m.vox[f]
		m.vox[f] = [(v[0] as Color).lightened(0.3), v[1], v[2], v[3]]


## Pièces d'équipement : la gemme d'un plastron de métal (cuirasse) brille au centre de la poitrine, dans sa
## monture ; les gantelets prennent des rivets sur les phalanges.
static func _jewels(m: HeroModel, info: Dictionary, shell: Array) -> void:
	var gear: Dictionary = info.get("gear", {})
	if gear.has("armor") and str((gear["armor"] as Dictionary).get("t", "")) == "cuirasse":
		var gem := Color(str((gear["armor"] as Dictionary).get("g", "f2c46b")))
		# Gemme taillée 4 × 4 : reflet en haut à gauche, facettes, ombre en bas à droite.
		var grid := [
			[gem.lightened(0.7), gem.lightened(0.35), gem.lightened(0.2), gem],
			[gem.lightened(0.35), gem.lightened(0.1), gem, gem.darkened(0.15)],
			[gem.lightened(0.15), gem, gem.darkened(0.15), gem.darkened(0.3)],
			[gem, gem.darkened(0.2), gem.darkened(0.35), gem.darkened(0.45)],
		]
		var top := 54
		for r in range(4):
			for c in range(4):
				var x := c
				var y := top - r
				var z := front(m, x, y)
				if z != 99 and str(_at(m, x, y, z)[2]) == "body":
					_put_f(m, x, y, z, grid[r][c], true, "gem")
		# La monture : un anneau sombre autour, des griffes claires aux coins.
		for y in range(top - 4, top + 2):
			for x in range(-1, 5):
				if y > top - 4 and y < top + 1 and x >= 0 and x <= 3:
					continue
				var z2 := front(m, x, y)
				if z2 == 99 or _mat_at(m, x, y, z2) != "metal":
					continue
				var corner := (x == -1 or x == 4) and (y == top - 4 or y == top + 1)
				var base: Color = _at(m, x, y, z2)[0]
				_put_f(m, x, y, z2, Color(1, 1, 1).lerp(base, 0.3) if corner else base.darkened(0.4))
	if gear.has("hands") and str((gear["hands"] as Dictionary).get("t", "")) == "gantelets":
		var R := RES
		for q in shell:
			var f: Vector3i = q
			if not m.vox.has(f):
				continue
			var v: Array = m.vox[f]
			if str(v[2]) == "arms" and str(v[3]) == "metal" and f.y >= 7 * R and f.y < 9 * R and posmod(f.y, 3) == 0 \
					and posmod(f.x + f.z, 3) == 0 and not m.vox.has(f + Vector3i(0, 0, -1)):
				m.vox[f] = [Color(1, 1, 1).lerp(v[0], 0.4), v[1], v[2], v[3]]


## Ombres portées : une face sous un surplomb (bord de la cuirasse, épaulières, capuche sur les épaules)
## s'assombrit.
static func _overhangs(m: HeroModel, shell: Array) -> void:
	var dark := []
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		if bool(v[1]) or str(v[3]) in ["skin", "hair"]:
			continue
		for d in [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, 0, 1), Vector3i(0, 0, -1)]:
			var side: Vector3i = f + (d as Vector3i)
			if not m.vox.has(side) and (m.vox.has(side + Vector3i(0, 1, 0)) or m.vox.has(side + Vector3i(0, 2, 0))):
				dark.append(f)
				break
	for f in dark:
		var v: Array = m.vox[f]
		m.vox[f] = [(v[0] as Color).darkened(0.16), v[1], v[2], v[3]]
