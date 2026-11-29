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
## Style des portraits des cinématiques (PortraitArt) : aplats propres (pas de grain), visage dessiné comme sur le
## portrait (dans l'ombre de la capuche avec un regard lumineux, ou yeux à cils et blanc), col runique, pointe de
## capuche. Le rendu y ajoute des normales lissées et le reflet de lune sur le bord droit.
const PORTRAIT := true
const HOOD_DARK := Color("0c0a1c") ## l'ombre au fond de la capuche, comme sur le portrait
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
## Les cubes grossiers entièrement entourés ne sont pas découpés (m._interior : pleins, jamais vus) ; l'arrondi
## se décide au découpage ; les retouches de couleur ne parcourent que les cubes fins de surface (m._shell), en
## deux passes.
static func refine(m: HeroModel, info: Dictionary) -> void:
	var R := RES
	var sh := 0
	while (1 << sh) < R:
		sh += 1
	var mats := materials(info)
	var coarse: Dictionary = m.vox
	var sk: Array = info["skin"]
	# La tête de peau sera refaite en ellipsoïde lisse, les oreilles d'elfe en lames effilées : leurs cubes
	# grossiers s'effacent d'abord (pas le cou).
	var mouth := (sk[0] as Color).darkened(0.25).to_html(false)
	var smooth_hood := bool(info.get("hood", false))
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		if str(v[2]) != "head" or q.y < 16 or absi(q.x) > 5:
			continue
		var mt := str(mats.get((v[0] as Color).to_html(false), ""))
		if mt == "skin" or (mt in ["", "trim"] and (bool(v[1]) or (v[0] as Color).to_html(false) == mouth)):
			coarse.erase(q)
		elif PORTRAIT and smooth_hood and mt == "cloth":
			coarse.erase(q) ## la capuche sera refaite lisse
	var fine := {}
	var interior := {}
	var near: Array = [] ## cubes fins proches d'une face exposée : candidats à la surface
	var cut := R / 2 - 1 ## arrondi : un cube fin part si ses deux distances aux faces exposées les plus proches font au plus cut
	var band := cut + 2 ## au-delà, un cube fin ne se voit jamais : il ne compte que dans la grille (plein)
	m.vox = fine
	_make_grid(m, coarse, R)
	var g := m._grid
	var gx := m._gsx
	var gy := m._gsy
	var y0 := int(info.get("y0", 2))
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		if PORTRAIT and _in_robe(q, y0) and str(v[2]) == "body":
			continue ## le buste et la robe seront refaits lisses (_smooth_body)
		var ox0 := not coarse.has(q + Vector3i(-1, 0, 0))
		var ox1 := not coarse.has(q + Vector3i(1, 0, 0))
		var oy0 := not coarse.has(q + Vector3i(0, -1, 0))
		var oy1 := not coarse.has(q + Vector3i(0, 1, 0))
		var oz0 := not coarse.has(q + Vector3i(0, 0, -1))
		var oz1 := not coarse.has(q + Vector3i(0, 0, 1))
		var head_part := PORTRAIT and str(v[2]) == "head"
		if not (ox0 or ox1 or oy0 or oy1 or oz0 or oz1) and not head_part:
			interior[q] = true
			for a in range(R):
				for b in range(R):
					var base := m.gidx(Vector3i(q.x * R + a, q.y * R + b, q.z * R))
					for c in range(R):
						g[base + c] = 1
			continue
		var col: Color = v[0]
		var glow := bool(v[1])
		var part := str(v[2])
		var mat := str(mats.get(col.to_html(false), ""))
		var thick := 6 - int(ox0) - int(ox1) - int(oy0) - int(oy1) - int(oz0) - int(oz1)
		var rounds := part in ROUND and not glow and thick >= 3
		var flat := part in ROUND_FLAT
		# Le dessous des pieds reste à plat.
		var ry0 := oy0 and not flat and q.y > 0
		var ry1 := oy1 and not flat
		for a in range(R):
			var dx := mini(a if ox0 else 99, R - 1 - a if ox1 else 99)
			for b in range(R):
				var dy := mini(b if ry0 else 99, R - 1 - b if ry1 else 99)
				var vy := mini(b if oy0 else 99, R - 1 - b if oy1 else 99) ## distance visible (pieds compris)
				var base := m.gidx(Vector3i(q.x * R + a, q.y * R + b, q.z * R))
				for c in range(R):
					var dz := mini(c if oz0 else 99, R - 1 - c if oz1 else 99)
					if rounds:
						# Les deux plus petites distances aux faces exposées.
						var d1 := mini(dx, mini(dy, dz))
						var d2 := dx + dy + dz - d1 - maxi(dx, maxi(dy, dz))
						if d2 < 99 and d1 + d2 <= cut:
							continue
					g[base + c] = 1
					if mini(dx, mini(vy, dz)) >= band and not head_part:
						continue ## au cœur du cube : plein, jamais vu
					var f := Vector3i(q.x * R + a, q.y * R + b, q.z * R + c)
					fine[f] = [_grain(col, mat, f, R), glow, part, mat]
					near.append(f)
	m.res = R
	m._interior = interior
	m._ish = sh
	for k in m.pivots.keys():
		m.pivots[k] = (m.pivots[k] as Vector3) * float(R) + Vector3.ONE * (float(R) - 1.0) * 0.5
	if PORTRAIT:
		near.append_array(_smooth_body(m, coarse, mats, y0, info))
		near.append_array(_shrink_head(m))
	near.append_array(_smooth_head(m, sk))
	if PORTRAIT and smooth_hood:
		near.append_array(_smooth_hood(m, info))
	if str(info["trait"]) == "ears":
		near.append_array(_ears(m, info))
	# La surface : les cubes fins qui ont un voisin vide.
	var shell: Array = []
	var seen := PackedByteArray()
	seen.resize(g.size())
	for p in near:
		var f: Vector3i = p
		var i := m.gidx(f)
		if seen[i] == 1 or g[i] == 0 or not fine.has(f):
			continue
		seen[i] = 1
		if g[i + gx] == 0 or g[i - gx] == 0 or g[i + gy] == 0 or g[i - gy] == 0 or g[i + 1] == 0 or g[i - 1] == 0:
			shell.append(f)
	m._shell = shell
	_pass_materials(m, shell)
	_face(m, info)
	var hood := bool(info.get("hood", false)) and not PORTRAIT
	if hood:
		_hood_shape(m, info)
	_jewels(m, info)
	if PORTRAIT:
		_collar(m, info)
	_pass_finish(m, shell, info, hood)


## Grille d'occupation du modèle fin (voir HeroModel._grid), vide : le découpage la remplit (cubes fins, cœur des
## cubes, intérieur des cubes grossiers entourés). Marge pour la tête lisse, les oreilles et le nez.
static func _make_grid(m: HeroModel, coarse: Dictionary, R: int) -> void:
	var lo := Vector3i(1 << 20, 1 << 20, 1 << 20)
	var hi := -lo
	for p in coarse.keys():
		var q: Vector3i = p
		lo = Vector3i(mini(lo.x, q.x), mini(lo.y, q.y), mini(lo.z, q.z))
		hi = Vector3i(maxi(hi.x, q.x), maxi(hi.y, q.y), maxi(hi.z, q.z))
	# La tête (refaite à part) et les oreilles peuvent dépasser des cubes grossiers restants.
	lo = Vector3i(mini(lo.x, -6), mini(lo.y, 0), mini(lo.z, -6))
	hi = Vector3i(maxi(hi.x, 6), maxi(hi.y, 28), maxi(hi.z, 6)) ## (la pointe de la capuche monte plus haut)
	m._gorg = lo * R - Vector3i(2, 2, 2)
	m._gdim = (hi - lo + Vector3i.ONE) * R + Vector3i(4, 4, 4)
	m._gsx = m._gdim.z
	m._gsy = m._gdim.x * m._gdim.z
	m._grid = PackedByteArray()
	m._grid.resize(m._gdim.x * m._gdim.y * m._gdim.z)


static func _hash(f: Vector3i) -> int:
	return absi((f.x * 73856093) ^ (f.y * 19349663) ^ (f.z * 83492791))


## Grain de la matière au cube fin f.
static func _grain(c: Color, mat: String, f: Vector3i, R: int) -> Color:
	if PORTRAIT and mat != "wood":
		return c ## aplats propres, comme les portraits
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
	for z in range(-28, 41):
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
	if old.is_empty() and not m._grid.is_empty():
		var gi := m.gidx(q)
		if gi >= 0:
			m._grid[gi] = 1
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

## Visage, à la manière des portraits des cinématiques (PortraitArt, humeur neutre) :
## - sous une capuche (ou pour un Revenant) : le visage dans l'ombre, deux yeux-barres lumineux (cœur, éclat blanc,
##   cœur) et leur halo ;
## - tête nue : des yeux de 4 × 3 (cils, blanc, iris avec son reflet, pupille, bas de l'iris plus sombre), des
##   sourcils ;
## - une bouche d'un trait, du rose aux joues (tête nue).
static func _face(m: HeroModel, info: Dictionary) -> void:
	var sk: Array = info["skin"]
	var hr: Array = info["hair"]
	var eyes: Color = info["eyes"]
	var shadowed := bool(info.get("hood", false)) or str(info["trait"]) == "ghost"
	# Dans l'ombre de la capuche, la peau prend le ton sombre du portrait.
	var base: Color = (sk[0] as Color).darkened(0.3) if shadowed else sk[1]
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
	if shadowed:
		# Toute la tête de peau dans l'ombre (le cou, les joues), pas seulement le devant.
		for q in m.vox.keys():
			var f: Vector3i = q
			var v: Array = m.vox[f]
			if str(v[2]) == "head" and str(v[3]) == "skin" and f.y >= 58 and f.y < 92 and absf(float(f.x) - 1.5) < 14.0:
				m.vox[f] = [base, false, "head", "skin"] if v.size() < 5 else [base, false, "head", "skin", v[4]]
		var core := eyes.lightened(0.3)
		for side in [0, 1]:
			# Halo du regard, puis la barre : cœur, éclat blanc, cœur (de gauche à droite à l'écran).
			for dk in range(1, 8):
				for y in range(75, 82):
					var d := Vector2(float(dk) - 4.0, float(y) - 78.0).length()
					if d <= 3.6:
						_skin_px(m, _col(side, dk), y, base.lerp(eyes, 0.42 * (1.0 - d / 4.6)))
			var cols: Array = [_col(0, 5), _col(0, 4), _col(0, 3)] if side == 0 else [_col(1, 3), _col(1, 4), _col(1, 5)]
			_skin_px(m, int(cols[0]), 78, core, true)
			_skin_px(m, int(cols[1]), 78, Color(1, 1, 1), true)
			_skin_px(m, int(cols[2]), 78, core, true)
	else:
		var lash := Color("2a2030")
		var white := Color("f4f0ff")
		var pupil := eyes.darkened(0.55)
		for side in [0, 1]:
			# De gauche à droite à l'écran : k 5 à 2 pour l'œil gauche, 2 à 5 pour le droit.
			var cols: Array = [_col(0, 5), _col(0, 4), _col(0, 3), _col(0, 2)] if side == 0 else [_col(1, 2), _col(1, 3), _col(1, 4), _col(1, 5)]
			for i in range(4):
				_skin_px(m, int(cols[i]), 80, lash)
			_skin_px(m, int(cols[0]), 79, white, true)
			_skin_px(m, int(cols[1]), 79, white.lerp(eyes, 0.3), true)
			_skin_px(m, int(cols[2]), 79, pupil, true)
			_skin_px(m, int(cols[3]), 79, white, true)
			_skin_px(m, int(cols[1]), 78, eyes.darkened(0.2), true)
			_skin_px(m, int(cols[2]), 78, eyes.darkened(0.2), true)
			# Sourcil, deux rangées au-dessus des cils.
			for k in range(1, 6):
				_skin_px(m, _col(side, k), 82, hr[0])
			# Rose aux joues.
			for c in [[5, 74], [6, 74], [5, 73], [6, 73]]:
				_skin_px(m, _col(side, int(c[0])), int(c[1]), base.lerp(Color("f08080"), 0.16))
	# Bouche : un trait, plus sombre au milieu.
	var mouth := (sk[0] as Color).darkened(0.4)
	for x in _pair(0):
		_skin_px(m, x, 69, mouth)
	for x in _pair(1):
		_skin_px(m, x, 69, base.lerp(mouth, 0.55))


## Col runique (comme sur le portrait) : des runes à la couleur du regard le long de l'encolure, et un fermoir d'or
## au centre quand aucune gemme ne l'occupe.
static func _collar(m: HeroModel, info: Dictionary) -> void:
	var eyes: Color = info["eyes"]
	var gear: Dictionary = info.get("gear", {})
	for k in range(0, 13):
		if k % 3 == 2:
			continue
		for x in _pair(k):
			var y := 57 if k < 9 else 56
			var z := front(m, x, y)
			if z != 99 and str(_at(m, x, y, z)[2]) == "body":
				_put_f(m, x, y, z, eyes, true)
	if gear.has("armor") and str((gear["armor"] as Dictionary).get("t", "")) == "cuirasse":
		return
	var gold := [Color("a87a28"), Color("f2c46b"), Color("fff0b0")]
	for r in range(3):
		for k in [0, 1]:
			for x in _pair(k):
				var y := 55 - r
				var z := front(m, x, y)
				if z != 99 and str(_at(m, x, y, z)[2]) == "body":
					var c: Color = gold[2] if (r == 0 and k == 0) else (gold[1] if r < 2 else gold[0])
					_put_f(m, x, y, z, c, false, "metal")


## Rayons (en cubes grossiers) du buste et de la robe à la hauteur y (continue), comme HeroModel.build : la robe
## s'évase vers le bas, le buste s'élargit aux épaules.
static func _robe_radii(y: float, y0: int) -> Vector2:
	var f := clampf((y - 2.0) / 8.0, 0.0, 1.0)
	if y <= 10.0:
		return Vector2(lerpf(5.6, 4.1, f), lerpf(3.3, 2.5, f))
	return Vector2(lerpf(4.1, 4.6, clampf((y - 10.0) / 4.0, 0.0, 1.0)), 2.5)


## Le cube grossier q fait-il partie du buste ou de la robe de base (pas d'une pièce posée dessus) ?
static func _in_robe(q: Vector3i, y0: int) -> bool:
	if q.y < y0 or q.y >= 15:
		return false
	var r := _robe_radii(float(q.y), y0)
	var dx := float(q.x) / r.x
	var dz := float(q.z) / r.y
	return dx * dx + dz * dz <= 1.0


## Buste et robe lisses (style des portraits) : la même forme que les disques empilés, mais avec des rayons qui
## varient sans à-coups d'une rangée fine à l'autre et des normales calculées d'après la forme. Chaque cube fin
## prend la couleur du cube grossier qu'il remplace (liserés, ceinture, cuirasse, col restent à leur place).
static func _smooth_body(m: HeroModel, coarse: Dictionary, mats: Dictionary, y0: int, info: Dictionary) -> Array:
	var R := RES
	var o: Array = info["outfit"]
	var made: Array = []
	for y in range(y0 * R, 15 * R):
		var yc := (float(y) + 0.5) / float(R) - 0.5
		var r := _robe_radii(yc, y0)
		var r2 := _robe_radii(yc + 0.25, y0)
		var drdy := (r2.x - r.x) / 0.25
		var ex := r.x + 0.4
		var ez := r.y + 0.4
		var cy := int(floor(float(y) / float(R)))
		for x in range(int(floor(-ex * R)) - 1, int(ceil(ex * R)) + 3):
			var xc := (float(x) - 1.5) / float(R)
			for z in range(int(floor(-ez * R)) - 1, int(ceil(ez * R)) + 3):
				var zc := (float(z) - 1.5) / float(R)
				var dx := xc / ex
				var dz := zc / ez
				if dx * dx + dz * dz > 1.0:
					continue
				var f := Vector3i(x, y, z)
				if m.vox.has(f):
					continue
				# Au cœur de la robe : plein, jamais vu (la grille suffit).
				var gi0 := m.gidx(f)
				if (1.0 - sqrt(dx * dx + dz * dz)) * minf(ex, ez) * float(R) > 2.5:
					if gi0 >= 0:
						m._grid[gi0] = 1
					continue
				# La couleur du cube grossier remplacé (en rentrant vers l'axe s'il manque).
				var col: Color = o[2]
				var k := 1.0
				for i in range(6):
					var q := Vector3i(int(round(xc * k)), cy, int(round(zc * k)))
					if coarse.has(q) and str(coarse[q][2]) == "body":
						col = coarse[q][0]
						break
					k *= 0.82
				var mat := str(mats.get(col.to_html(false), ""))
				var nrm := Vector3(dx / ex, -drdy * 0.35, dz / ez).normalized()
				m.vox[f] = [col, false, "body", mat, nrm]
				var gi := m.gidx(f)
				if gi >= 0:
					m._grid[gi] = 1
				made.append(f)
	return made


## Capuche lisse (style des portraits) : une coque ovale autour de la tête, ouverte devant en amande sur le visage,
## doublée de noir, qui retombe sur les épaules et finit en pointe vers l'arrière. Ses normales sont celles de sa
## forme : la lumière la modèle en aplats doux, comme sur le portrait.
static func _smooth_hood(m: HeroModel, info: Dictionary) -> Array:
	var R := float(RES)
	var o: Array = info["outfit"]
	var cx := R * 0.5 - 0.5
	var hs := head_size()
	var hy := 19.0 * R + (R - 1.0) * 0.5 ## centre de la tête
	var hz := (R - 1.0) * 0.5
	# Le capuchon : une coque ajustée autour de la tête, un peu au-dessus et en arrière.
	var cy := hy + 0.5 * R
	var cz := hz + 0.5 * R
	var rx := hs.x + 1.9 * R
	var ry := hs.y + 1.6 * R
	var rz := (hs.z + hs.w) * 0.5 + 1.5 * R
	# Le pan qui retombe sur les épaules, de la mâchoire au haut des épaules.
	var y_m := hy - 1.6 * R
	var y_s := 14.5 * R
	var sx := 4.9 * R
	var sz := 3.4 * R
	var szc := hz + 0.2 * R
	# L'ouverture du visage, et la fente devant la poitrine.
	var oy := 18.8 * R + (R - 1.0) * 0.5
	var orx := hs.x + 0.5 * R
	var ory := hs.y + 0.2 * R
	var made: Array = []
	var outer: Color = o[2]
	var top := int(ceil(cy + ry))
	for y in range(int(floor(y_s)) - 1, top + 1):
		var fy := float(y)
		# Demi-largeurs et centre en profondeur à cette hauteur.
		var ex: float
		var ez: float
		var zc: float
		var dy := (fy - cy) / ry
		if fy >= y_m:
			if absf(dy) > 1.0:
				continue
			# En ogive : le haut se resserre vers la pointe, comme sur le portrait.
			var k := sqrt(1.0 - dy * dy) * (1.0 - 0.3 * maxf(0.0, dy))
			ex = rx * k
			ez = rz * sqrt(1.0 - dy * dy)
			zc = cz
		else:
			var dym := (y_m - cy) / ry
			var km := sqrt(maxf(0.0, 1.0 - dym * dym))
			var t := clampf((y_m - fy) / (y_m - y_s), 0.0, 1.0)
			ex = lerpf(rx * km, sx, pow(t, 0.8))
			ez = lerpf(rz * km, sz, t)
			zc = lerpf(cz, szc, t)
		for x in range(int(floor(cx - ex)) - 1, int(ceil(cx + ex)) + 2):
			var dx := (float(x) - cx) / ex
			for z in range(int(floor(zc - ez)) - 1, int(ceil(zc + ez)) + 2):
				var dz := (float(z) - zc) / ez
				if dx * dx + dz * dz > 1.0:
					continue
				var f := Vector3i(x, y, z)
				if m.vox.has(f) or m.solid(f):
					continue
				# Le creux : la tête, avec un peu de jeu.
				# (un creux plus large devant : le visage est en retrait dans l'ombre de la capuche)
				var gap := 3.0 if float(z) < hz else 1.6
				var hdy := (fy - hy) / (hs.y + gap)
				var tap := chin_taper(hdy)
				var hdx := (float(x) - cx) / (hs.x * tap + gap)
				var hdz := (float(z) - hz) / ((hs.z * (0.5 + 0.5 * tap) if float(z) < hz else hs.w) + gap)
				var cav := hdx * hdx + hdy * hdy + hdz * hdz
				if cav <= 1.0:
					continue
				# Ouverture en amande devant le visage.
				var ox := (float(x) - cx) / orx
				var oyy := (fy - oy) / ory
				if float(z) < hz and ox * ox + oyy * oyy <= 1.0:
					continue
				# Devant la poitrine, le pan s'ouvre : le col reste visible.
				if fy < y_m and float(z) < zc - 0.3 * R and absf(float(x) - cx) < lerpf(2.0 * R, 2.8 * R, clampf((y_m - fy) / (y_m - y_s), 0.0, 1.0)):
					continue
				# Près du creux, vu par l'ouverture : la doublure noire ; dehors : l'étoffe.
				var lining := cav <= 1.4 and float(z) < hz + 2.0 and fy >= y_m
				var nrm := Vector3(dx, (dy if fy >= y_m else 0.35), dz).normalized()
				m.vox[f] = [HOOD_DARK if lining else outer, false, "head", "cloth", nrm]
				var gi := m.gidx(f)
				if gi >= 0:
					m._grid[gi] = 1
				made.append(f)
	# Pointe : elle monte du sommet et part un peu vers l'arrière.
	for t in range(8):
		var r := 4.6 - float(t) * 0.55
		var zt := cz + 1.5 + float(t) * 1.3
		for x in range(-8, 12):
			for z in range(-6, 22):
				var d := Vector2(float(x) - cx, float(z) - zt)
				if d.length() > r:
					continue
				var f := Vector3i(x, top - 2 + t, z)
				if m.vox.has(f):
					continue
				m.vox[f] = [outer, false, "head", "cloth", Vector3(d.x, r * 0.6, d.y).normalized()]
				var gi := m.gidx(f)
				if gi >= 0:
					m._grid[gi] = 1
				made.append(f)
	return made


## Demi-tailles de la tête (cubes fins) : largeur, hauteur, profondeur devant, profondeur derrière. Style des
## portraits : une tête plus petite et ovale, aux proportions des portraits (pas une grosse tête ronde).
static func head_size() -> Vector4:
	var R := float(RES)
	if PORTRAIT:
		return Vector4(2.55 * R, 3.25 * R, 2.4 * R, 2.8 * R)
	return Vector4(3.7 * R, 3.55 * R, 3.0 * R, 3.35 * R)


## Rétrécissement du visage vers le menton (dy : hauteur relative, −1 en bas de la tête).
static func chin_taper(dy: float) -> float:
	return 1.0 - 0.34 * pow(maxf(0.0, -dy), 1.6)


## Style des portraits : tout ce qui coiffe ou orne la tête (cheveux, barbe, cornes, défenses, chapeaux, casques)
## est ramené à la taille de la tête, plus petite : rééchantillonné autour du centre de la tête.
static func _shrink_head(m: HeroModel) -> Array:
	var R := float(RES)
	var c := Vector3(R * 0.5 - 0.5, 19.0 * R + (R - 1.0) * 0.5, (R - 1.0) * 0.5)
	var old := head_size_old()
	var hs := head_size()
	var sc := Vector3(hs.x / old.x, hs.y / old.y, (hs.z + hs.w) / (old.z + old.w))
	var src := {}
	var lo := Vector3i(1 << 20, 1 << 20, 1 << 20)
	var hi := -lo
	for q in m.vox.keys():
		var f: Vector3i = q
		if f.y < int(14.0 * R) or str(m.vox[f][2]) != "head":
			continue
		src[f] = m.vox[f]
		lo = Vector3i(mini(lo.x, f.x), mini(lo.y, f.y), mini(lo.z, f.z))
		hi = Vector3i(maxi(hi.x, f.x), maxi(hi.y, f.y), maxi(hi.z, f.z))
	for f in src.keys():
		m.vox.erase(f)
		var gi := m.gidx(f)
		if gi >= 0:
			m._grid[gi] = 0
	var made: Array = []
	if src.is_empty():
		return made
	var a := c + (Vector3(lo) - c) * sc
	var b := c + (Vector3(hi) - c) * sc
	for y in range(int(floor(minf(a.y, b.y))) - 1, int(ceil(maxf(a.y, b.y))) + 2):
		for x in range(int(floor(minf(a.x, b.x))) - 1, int(ceil(maxf(a.x, b.x))) + 2):
			for z in range(int(floor(minf(a.z, b.z))) - 1, int(ceil(maxf(a.z, b.z))) + 2):
				var q := Vector3i(x, y, z)
				var p := c + (Vector3(q) - c) / sc
				var s := Vector3i(int(round(p.x)), int(round(p.y)), int(round(p.z)))
				if not src.has(s) or m.vox.has(q):
					continue
				m.vox[q] = src[s]
				var gi := m.gidx(q)
				if gi >= 0:
					m._grid[gi] = 1
				made.append(q)
	return made


## Demi-tailles de la tête construite à l'échelle habituelle (repère fin), avant le style des portraits.
static func head_size_old() -> Vector4:
	var R := float(RES)
	return Vector4(3.7 * R, 3.55 * R, 3.0 * R, 3.35 * R)


## La tête de peau refaite en ellipsoïde lisse à l'échelle fine (au lieu de disques empilés, qui laissaient des
## marches sur les joues) ; la capuche, les cheveux, les cornes et les défenses restent tels quels.
static func _smooth_head(m: HeroModel, sk: Array) -> Array:
	var R := float(RES)
	var cx := R * 0.5 - 0.5
	var cy := 19.0 * R + (R - 1.0) * 0.5
	var cz := (R - 1.0) * 0.5
	var hs := head_size()
	var rx: float = hs.x
	var ry: float = hs.y
	var rzf := hs.z ## le visage, un peu plus plat
	var rzb := hs.w
	var lo := Vector3i(int(floor(cx - rx)) - 2, int(floor(cy - ry)) - 1, int(floor(cz - rzf)) - 2)
	var hi := Vector3i(int(ceil(cx + rx)) + 2, int(ceil(cy + ry)) + 2, int(ceil(cz + rzb)) + 2)
	var made: Array = []
	for y in range(lo.y, hi.y + 1):
		var dy := (float(y) - cy) / ry
		if absf(dy) > 1.0:
			continue
		# Le bas du visage s'affine jusqu'au menton (un œuf, pas un ballon).
		var taper := chin_taper(dy) if PORTRAIT else 1.0
		var rxy := rx * taper
		var rzy := rzf * (0.5 + 0.5 * taper)
		for x in range(lo.x, hi.x + 1):
			var dx := (float(x) - cx) / rxy
			for z in range(lo.z, hi.z + 1):
				var dz := (float(z) - cz) / (rzy if float(z) < cz else rzb)
				if dx * dx + dy * dy + dz * dz > 1.0:
					continue
				var f := Vector3i(x, y, z)
				if not m.vox.has(f):
					# Normale lisse : celle de l'ellipsoïde (pas celle des faces des cubes, en escalier).
					var nrm := Vector3(dx / rxy, dy / ry, dz / (rzy if float(z) < cz else rzb)).normalized()
					m.vox[f] = [sk[1], false, "head", "skin", nrm]
					m._grid[m.gidx(f)] = 1
					made.append(f)
	return made


# ---------------------------------------------------------------- oreilles, capuche

## Oreilles d'elfe : longues lames effilées qui sortent de la capuche vers l'arrière et le haut, creux rosé.
static func _ears(m: HeroModel, info: Dictionary) -> Array:
	var sk: Array = info["skin"]
	var made: Array = []
	var x_root := int(round(float(RES) * 0.5 - 0.5 + head_size().x)) - 1
	for i in range(13):
		var t := float(i) / 12.0
		var x := x_root + i
		var yc := 75.0 + 16.0 * t
		var half := 3.4 * (1.0 - t) + 0.4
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


## Capuche (formes) : ouverture arrondie, mèches qui s'échappent sur le front et le long des joues. Les couleurs
## (doublure, bord éclairé, plis) viennent avec la dernière passe (_pass_finish).
static func _hood_shape(m: HeroModel, info: Dictionary) -> Array:
	var o: Array = info["outfit"]
	var hr: Array = info["hair"]
	var made: Array = []
	if PORTRAIT:
		# Pointe de la capuche, comme sur le portrait : elle monte du sommet et part un peu vers l'arrière.
		var top := 0
		for q in m.vox.keys():
			var f: Vector3i = q
			if str(m.vox[f][2]) == "head" and absi(f.x * 2 - 3) <= 3 and f.y > top:
				top = f.y
		for t in range(7):
			var r := 5.2 - float(t) * 0.75
			var zc := 4.0 + float(t) * 1.1
			for x in range(-6, 10):
				for z in range(-4, 18):
					var d := Vector2(float(x) - 1.5, float(z) - zc)
					if d.length() <= r:
						var f := Vector3i(x, top + 1 + t, z)
						if not m.vox.has(f):
							_put_f(m, f.x, f.y, f.z, o[2] if d.x > 0.0 else o[1], false, "cloth", "head")
							made.append(f)
	# Coins de l'ouverture comblés : un ovale plutôt qu'un rectangle.
	for c in [[9, 87], [9, 86], [9, 85], [8, 87], [8, 86], [7, 87], [9, 64], [9, 65], [8, 64]]:
		for x in _pair(int(c[0])):
			var z := front(m, x, int(c[1]))
			if z != 99 and _mat_at(m, x, int(c[1]), z) == "skin":
				_put_f(m, x, int(c[1]), z, o[0], false, "cloth")
	if PORTRAIT:
		return made ## comme sur le portrait : pas de mèches, le visage sort directement de l'ombre de la capuche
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
	return made


# ---------------------------------------------------------------- passes de couleur (cubes de surface)

## Première passe, avant le visage :
## - armure de métal du buste : des lames horizontales (un trait sombre, un bord clair au-dessus), des rivets aux
##   extrémités ; épaulières de métal bordées de clair, une rangée de rivets ;
## - tranchants : le métal des armes brille sur ses arêtes ;
## - plis de la robe : rayonnants, sombres au creux et clairs sur l'arête, du bas jusqu'à la taille ;
## - coutures du cuir : un trait clair en pointillés au milieu de la ceinture et au revers des bottes.
static func _pass_materials(m: HeroModel, shell: Array) -> void:
	var R := RES
	var axis := float(R) * 0.5 - 0.5
	for q in shell:
		var f: Vector3i = q
		var v: Array = m.vox[f]
		if bool(v[1]):
			continue
		var mat := str(v[3])
		var part := str(v[2])
		var c: Color = v[0]
		match mat:
			"metal":
				if part == "body" and f.y >= 9 * R and f.y < 15 * R:
					var band := posmod(f.y - 9 * R, 2 * R)
					if band == 0:
						c = c.darkened(0.3)
						if absf(float(f.x) - axis) >= 12.0 and posmod(f.x + f.z, 3) == 0:
							c = Color(1, 1, 1).lerp(v[0], 0.3) ## rivet
					elif band == 1:
						c = c.lightened(0.16)
				elif part == "arms" and f.y >= 12 * R:
					if not m.solid(f + Vector3i(0, -1, 0)):
						c = c.lightened(0.22) ## bord de l'épaulière
					elif f.y == 13 * R + 2 and posmod(f.x + f.z, 3) == 0:
						c = Color(1, 1, 1).lerp(c, 0.35)
				elif part == "hand":
					var n := 0
					for d in DIRS:
						if not m.solid(f + (d as Vector3i)):
							n += 1
					if n >= 3:
						c = c.lightened(0.3)
				else:
					continue
			"cloth":
				if part != "body" or f.y > 10 * R:
					continue
				var ang := atan2(float(f.z) - axis, float(f.x) - axis)
				var t := fposmod(ang / TAU * 26.0 + float(f.y) * 0.012, 1.0)
				if t < 0.14:
					c = c.darkened(0.32)
				elif t < 0.24:
					c = c.darkened(0.12)
				elif t < 0.36:
					c = c.lightened(0.16)
				else:
					continue
			"leather":
				var belt := part == "body" and f.y == 10 * R + R / 2
				var cuff := part == "legs" and not m.solid(f + Vector3i(0, 1, 0))
				if (belt or cuff) and posmod(f.x + f.z, 4) < 2:
					c = c.lightened(0.34)
				else:
					continue
			_:
				continue
		m.vox[f] = [c, v[1], part, mat] if v.size() < 5 else [c, v[1], part, mat, v[4]]


## Dernière passe :
## - capuche : doublure dans l'ombre autour du visage, bord éclairé, plis qui descendent du sommet vers la nuque ;
## - liserés brodés : un motif fin (chevrons) ;
## - gantelets : des rivets sur les phalanges ;
## - ombres portées : une face sous un surplomb (bord de la cuirasse, épaulières, capuche sur les épaules)
##   s'assombrit.
static func _pass_finish(m: HeroModel, shell: Array, info: Dictionary, hood: bool) -> void:
	var R := RES
	var axis := float(R) * 0.5 - 0.5
	var o: Array = info["outfit"]
	var gear: Dictionary = info.get("gear", {})
	var gauntlets := gear.has("hands") and str((gear["hands"] as Dictionary).get("t", "")) == "gantelets"
	var lining: Color = HOOD_DARK if PORTRAIT else o[0].darkened(0.25)
	var edge: Color = o[2].lightened(0.12)
	var g := m._grid
	var gx := m._gsx
	var gy := m._gsy
	var sides := PackedInt32Array([gx, -gx, 1, -1])
	var rim_dirs := [Vector3i(1, 0, 0), Vector3i(-1, 0, 0), Vector3i(0, -1, 0), Vector3i(0, 0, -1)]
	for q in shell:
		var f: Vector3i = q
		if not m.vox.has(f):
			continue
		var v: Array = m.vox[f]
		var c: Color = v[0]
		var glow := bool(v[1])
		var part := str(v[2])
		var mat := str(v[3])
		var changed := false
		if hood and part == "head" and mat == "cloth" and f.y >= 62:
			if f.z <= 3 and absf(float(f.x) - axis) <= 15.0 and f.y <= 92:
				var rim := false
				for d in rim_dirs:
					var nv: Array = m.vox.get(f + (d as Vector3i), [])
					if not nv.is_empty() and str(nv[3]) in ["skin", "hair"] and str(nv[2]) == "head":
						rim = true
						break
				c = edge if rim else lining
				changed = true
			elif PORTRAIT:
				# Comme sur le portrait : une capuche d'une seule étoffe, que seule la lumière modèle.
				c = o[2]
				changed = true
			elif f.y >= 66 and f.z >= 6:
				var t := posmod(f.x + 80, 9)
				if t <= 1:
					c = c.darkened(0.24)
					changed = true
				elif t == 2:
					c = c.lightened(0.12)
					changed = true
		elif mat == "trim":
			c = c.lightened(0.3) if (posmod(f.x + f.y, 6) == 0 or posmod(f.x - f.y, 6) == 0) else c.darkened(0.08)
			changed = true
		elif gauntlets and part == "arms" and mat == "metal" and f.y >= 7 * R and f.y < 9 * R and posmod(f.y, 3) == 0 \
				and posmod(f.x + f.z, 3) == 0 and g[m.gidx(f) - 1] == 0:
			c = Color(1, 1, 1).lerp(c, 0.4)
			changed = true
		if not glow and mat != "skin" and mat != "hair":
			var gi := m.gidx(f)
			for d in sides:
				var sd := gi + d
				if g[sd] == 0 and (g[sd + gy] == 1 or g[sd + 2 * gy] == 1):
					c = c.darkened(0.16)
					changed = true
					break
		if changed:
			m.vox[f] = [c, glow, part, mat] if v.size() < 5 else [c, glow, part, mat, v[4]]


## La gemme d'un plastron de métal (cuirasse) : taillée 4 × 4, au centre de la poitrine, dans sa monture à griffes.
static func _jewels(m: HeroModel, info: Dictionary) -> void:
	var gear: Dictionary = info.get("gear", {})
	if not (gear.has("armor") and str((gear["armor"] as Dictionary).get("t", "")) == "cuirasse"):
		return
	var gem := Color(str((gear["armor"] as Dictionary).get("g", "f2c46b")))
	# Reflet en haut à gauche, facettes, ombre en bas à droite.
	var grid := [
		[gem.lightened(0.7), gem.lightened(0.35), gem.lightened(0.2), gem],
		[gem.lightened(0.35), gem.lightened(0.1), gem, gem.darkened(0.15)],
		[gem.lightened(0.15), gem, gem.darkened(0.15), gem.darkened(0.3)],
		[gem, gem.darkened(0.2), gem.darkened(0.35), gem.darkened(0.45)],
	]
	var top := 54
	for r in range(4):
		for c in range(4):
			var z := front(m, c, top - r)
			if z != 99 and str(_at(m, c, top - r, z)[2]) == "body":
				_put_f(m, c, top - r, z, grid[r][c], true, "gem")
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
