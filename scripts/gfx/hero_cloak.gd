class_name HeroCloak
extends RefCounted
## Le héros encapuchonné (docs/design/51-heros-encapuchonne.md) : la direction artistique choisie pour le
## personnage principal. Une silhouette élancée modelée directement en cubes fins (un tiers de cube habituel),
## d'après la planche de référence :
## - capuche en ogive, pointue, le visage dans l'ombre et deux yeux qui luisent, les oreilles d'elfe qui sortent ;
## - petite cape à deux pans sur les épaules, bord violet découpé, fermoir d'or ;
## - longue cape jusqu'aux chevilles, ourlet violet en dents, petits triangles runiques ;
## - tunique, ceinture à boucle d'or, tabard violet à la rune, bras gantés, jambes, bottes.
## La tenue est fixe : l'équipement porté se voit par ses couleurs (tunique teintée par l'armure, gants, bottes,
## liserés à la couleur de rareté), le fermoir (amulette), une breloque (charme), et les armes et le carquois,
## repris du modèle habituel et placés dans les nouvelles mains.
##
## Repère (cubes fins) : x vers la droite du héros, y vers le haut (0 sous les pieds), z vers son dos.

const R := 3
const HOOD_DARK := Color("0c0a1c")

## Mains et dos du modèle habituel (cubes habituels) et leur place dans ce modèle (cubes fins).
const COARSE_HAND_R := Vector3(5.0, 7.0, -0.5)
const COARSE_HAND_L := Vector3(-5.0, 7.0, -0.5)
const COARSE_BACK := Vector3(0.0, 12.0, 3.0)
const HAND_R := Vector3(11.5, 31.5, -0.6)
const HAND_L := Vector3(-11.5, 31.5, -0.6)
const BACK := Vector3(0.0, 45.0, 12.5)

## Articulations (cubes fins) : hanches, cou, épaules, mains, haut de la cape.
const PIVOTS := {
	"body": Vector3(0, 24, 0), "head": Vector3(0, 55, 0), "armR": Vector3(9.5, 50, 0), "armL": Vector3(-9.5, 50, 0),
	"legR": Vector3(3.8, 24, 0), "legL": Vector3(-3.8, 24, 0), "cape": Vector3(0, 55, 3), "tail": Vector3(0, 24, 3),
	"back": Vector3(0, 46, 8), "wpnR": HAND_R, "wpnL": HAND_L, "root": Vector3.ZERO,
}


## Construit le héros encapuchonné dans m (à la place du modèle habituel déjà construit, dont on garde les armes).
## info : palette (PlayerLook.palette) et réglages de HeroModel.build (outfit, skin, hair, eyes, trim, trait, gear).
static func build(m: HeroModel, info: Dictionary) -> void:
	var coarse: Dictionary = m.vox
	var o: Array = info["outfit"]
	var sk: Array = info["skin"]
	var eyes: Color = info["eyes"]
	var trim: Color = info["trim"]
	var gear: Dictionary = info.get("gear", {})
	var mats := HeroFine.materials(info)
	# Étoffes : la tenue, avec un soupçon de la couleur des liserés (le noir devient un noir violacé).
	var cloth: Array = []
	for c in o:
		cloth.append((c as Color).lerp(trim, 0.17).darkened(0.3))
	var tunic: Color = cloth[1]
	if gear.has("armor"):
		tunic = (cloth[1] as Color).lerp((HeroGear.pal(gear["armor"])["m"] as Array)[1], 0.22)
	var glove := Color("2a2228")
	if gear.has("hands"):
		glove = ((HeroGear.pal(gear["hands"])["m"] as Array)[1] as Color).darkened(0.2)
	var boot := Color("3a2a22")
	if gear.has("feet"):
		var fp := HeroGear.pal(gear["feet"])
		boot = ((fp["m"] as Array)[1] as Color) if str((gear["feet"] as Dictionary).get("m", "")) != "leather" else ((fp["c"] as Array)[1] as Color)
	m.vox = {}
	m.res = R
	_legs(m, cloth, boot)
	_torso(m, tunic, sk)
	_belt(m)
	_tabard(m, trim)
	_arms(m, cloth, glove)
	_cape(m, cloth, trim)
	_capelet(m, cloth, trim)
	_hood(m, cloth)
	_face(m, sk, eyes)
	if str(info.get("trait", "")) == "ears":
		_ears(m, sk)
	_clasp(m, eyes, gear)
	if gear.has("charm"):
		_charm(m, gear["charm"])
	_held(m, coarse, mats)
	m.pivots = PIVOTS.duplicate()
	_finish(m)


# ---------------------------------------------------------------- outils

static func _put(m: HeroModel, x: int, y: int, z: int, c: Color, part: String, mat: String, n: Vector3 = Vector3.ZERO,
		glow: bool = false, over: bool = false) -> void:
	var q := Vector3i(x, y, z)
	if not over and m.vox.has(q):
		return
	if n == Vector3.ZERO:
		m.vox[q] = [c, glow, part, mat]
	else:
		m.vox[q] = [c, glow, part, mat, n.normalized()]


## Ellipsoïde plein (centre c, demi-axes r).
static func _ell(m: HeroModel, c: Vector3, r: Vector3, col: Color, part: String, mat: String, over: bool = false) -> void:
	for y in range(int(floor(c.y - r.y)), int(ceil(c.y + r.y)) + 1):
		for x in range(int(floor(c.x - r.x)), int(ceil(c.x + r.x)) + 1):
			for z in range(int(floor(c.z - r.z)), int(ceil(c.z + r.z)) + 1):
				var d := Vector3((float(x) - c.x) / r.x, (float(y) - c.y) / r.y, (float(z) - c.z) / r.z)
				if d.length_squared() <= 1.0:
					_put(m, x, y, z, col, part, mat, Vector3(d.x / r.x, d.y / r.y, d.z / r.z), false, over)


## Membre : un cylindre aux bouts arrondis du point a au point b, de rayon r.
static func _limb(m: HeroModel, a: Vector3, b: Vector3, r: float, col: Color, part: String, mat: String) -> void:
	var lo := Vector3(minf(a.x, b.x), minf(a.y, b.y), minf(a.z, b.z)) - Vector3.ONE * (r + 1.0)
	var hi := Vector3(maxf(a.x, b.x), maxf(a.y, b.y), maxf(a.z, b.z)) + Vector3.ONE * (r + 1.0)
	var ab := b - a
	var len2 := ab.length_squared()
	for y in range(int(floor(lo.y)), int(ceil(hi.y)) + 1):
		for x in range(int(floor(lo.x)), int(ceil(hi.x)) + 1):
			for z in range(int(floor(lo.z)), int(ceil(hi.z)) + 1):
				var p := Vector3(x, y, z)
				var t := clampf((p - a).dot(ab) / len2, 0.0, 1.0)
				var d := p - (a + ab * t)
				if d.length() <= r:
					_put(m, x, y, z, col, part, mat, d if d != Vector3.ZERO else Vector3(0, 0, -1))


## Dent de scie de 0 à 1 (0 aux pointes) : bords découpés des capes.
static func _zig(ang: float, teeth: float) -> float:
	return absf(fposmod(ang * teeth / PI, 2.0) - 1.0)


# ---------------------------------------------------------------- corps

## Bottes (revers plus clair) et jambes.
static func _legs(m: HeroModel, cloth: Array, boot: Color) -> void:
	var trousers: Color = (cloth[0] as Color).lerp(cloth[1], 0.5)
	for s in [-1, 1]:
		var cx := 3.8 * float(s)
		for y in range(0, 26):
			var foot := y <= 2
			var is_boot := y <= 10
			var rx := 2.5 if is_boot else 2.1
			var rz := (3.4 if foot else 2.7) if is_boot else 2.3
			var zc := (-1.0 if foot else 0.2) if is_boot else 0.3
			var col: Color = trousers
			var mat := "cloth"
			if is_boot:
				mat = "leather"
				col = boot.darkened(0.3) if y == 0 else (boot.lightened(0.16) if y >= 9 else boot)
			for x in range(int(floor(cx - rx)), int(ceil(cx + rx)) + 1):
				for z in range(int(floor(zc - rz)), int(ceil(zc + rz)) + 1):
					var dx := (float(x) - cx) / rx
					var dz := (float(z) - zc) / rz
					if dx * dx + dz * dz <= 1.0:
						_put(m, x, y, z, col, "legs", mat, Vector3(dx, -0.4 if y == 0 else 0.0, dz))


## Demi-largeur et demi-profondeur du buste à la hauteur y : hanches, taille, poitrine, cou.
static func torso_r(y: int) -> Vector2:
	if y < 36:
		return Vector2(6.6, 4.0)
	if y < 41:
		return Vector2(6.2, 3.8)
	if y < 55:
		return Vector2(lerpf(6.8, 8.4, float(y - 41) / 13.0), 4.4)
	return Vector2(2.6, 2.6)


static func _torso(m: HeroModel, tunic: Color, sk: Array) -> void:
	var neck: Color = (sk[0] as Color).darkened(0.3)
	for y in range(24, 59):
		var r := torso_r(y)
		for x in range(int(floor(-r.x)), int(ceil(r.x)) + 1):
			for z in range(int(floor(-r.y)), int(ceil(r.y)) + 1):
				var dx := float(x) / r.x
				var dz := float(z) / r.y
				if dx * dx + dz * dz <= 1.0:
					_put(m, x, y, z, tunic if y < 55 else neck, "body", "cloth" if y < 55 else "skin", Vector3(dx, 0.0, dz))


## Ceinture de cuir, boucle d'or carrée au milieu.
static func _belt(m: HeroModel) -> void:
	var belt := Color("3a2a22")
	for y in range(35, 39):
		var r := torso_r(y) + Vector2(0.8, 0.8)
		for x in range(int(floor(-r.x)), int(ceil(r.x)) + 1):
			for z in range(int(floor(-r.y)), int(ceil(r.y)) + 1):
				var dx := float(x) / r.x
				var dz := float(z) / r.y
				if dx * dx + dz * dz <= 1.0:
					_put(m, x, y, z, belt, "body", "leather", Vector3(dx, 0.0, dz))
	var zf := -int(ceil(torso_r(36).y + 0.8)) - 1
	for y in range(35, 39):
		for x in range(-2, 3):
			var inner := absi(x) <= 1 and y >= 36 and y <= 37
			_put(m, x, y, zf, Color("2a2030") if inner else Color("e0b850"), "body", "metal", Vector3(0, 0, -1), false, true)


## Tabard : un pan violet qui pend de la ceinture, bordé, pointu en bas, une rune au milieu.
static func _tabard(m: HeroModel, trim: Color) -> void:
	var base := trim.darkened(0.5)
	var edge := trim.darkened(0.12)
	var rune := trim.lightened(0.05)
	var zf := -int(ceil(torso_r(30).y)) - 1
	for y in range(11, 36):
		var w := 4.2 + float(35 - y) * 0.05
		for x in range(-6, 7):
			if absf(float(x)) > w:
				continue
			var bottom := 11.0 + absf(float(x)) * 0.9
			if float(y) < bottom:
				continue
			var col := base
			if absf(float(x)) > w - 1.0 or float(y) < bottom + 1.0:
				col = edge
			else:
				# La rune : un losange ouvert, une pointe dessous.
				var d := absf(float(x)) + absf(float(y) - 25.0) * 0.7
				if (d <= 2.6 and d > 1.5) or (absi(x) == 0 and y >= 18 and y <= 20):
					col = rune
			_put(m, x, y, zf, col, "body", "cloth", Vector3(float(x) * 0.08, 0.0, -1.0), false, true)
			_put(m, x, y, zf + 1, col, "body", "cloth", Vector3(float(x) * 0.08, 0.0, -1.0))


# ---------------------------------------------------------------- capes, capuche

## Longue cape : des épaules aux chevilles, ouverte devant, ourlet violet en dents avec de petits triangles.
static func _cape(m: HeroModel, cloth: Array, trim: Color) -> void:
	for y in range(3, 57):
		var t := float(56 - y) / 53.0
		var rx := lerpf(10.0, 25.0, pow(t, 0.8))
		var rz := lerpf(6.0, 12.5, t)
		var zc := lerpf(0.8, 3.6, t)
		var gap := lerpf(11.5, 19.0, t) ## ouverte devant : les bras, le tabard et les jambes passent devant elle
		var inner_k := 1.0 - 2.2 / minf(rx, rz)
		for x in range(int(floor(-rx)) - 1, int(ceil(rx)) + 2):
			for z in range(int(floor(zc - rz)) - 1, int(ceil(zc + rz)) + 2):
				var dx := float(x) / rx
				var dz := (float(z) - zc) / rz
				var e := dx * dx + dz * dz
				if e > 1.0 or e < inner_k * inner_k:
					continue
				if float(z) < zc and absf(float(x)) < gap:
					continue ## ouverte devant
				var zig := _zig(atan2(float(z) - zc, float(x)), 11.0)
				var yb := 3.0 + 3.0 * zig
				if float(y) < yb:
					continue
				var col: Color = (cloth[1] as Color).lerp(cloth[0], 0.45) if e > 0.8 else HOOD_DARK
				if float(y) < yb + 2.0:
					col = trim
				elif float(y) < yb + 2.0 + (0.28 - zig) * 16.0:
					col = trim.darkened(0.3) ## petits triangles au-dessus des pointes
				_put(m, x, y, z, col, "cape", "cloth", Vector3(dx, 0.12, dz))


## Petite cape à deux pans sur les épaules : ouverte devant en V, bord violet découpé.
static func _capelet(m: HeroModel, cloth: Array, trim: Color) -> void:
	var tiers := [[58.0, 46.0, 7.0, 19.0, 5.2, 10.5, cloth[1]], [52.0, 38.0, 9.0, 21.5, 6.0, 11.5, (cloth[1] as Color).lerp(cloth[0], 0.3)]]
	for tier in tiers:
		var top: float = tier[0]
		var bot: float = tier[1]
		for y in range(int(bot) - 4, int(top) + 1):
			var t := clampf((top - float(y)) / (top - bot), 0.0, 1.2)
			var rx := lerpf(float(tier[2]), float(tier[3]), pow(minf(t, 1.0), 0.75))
			var rz := lerpf(float(tier[4]), float(tier[5]), pow(minf(t, 1.0), 0.75))
			var zc := 0.4
			var open := lerpf(1.5, 6.5, minf(t, 1.0))
			var inner_k := 1.0 - 1.9 / minf(rx, rz)
			for x in range(int(floor(-rx)) - 1, int(ceil(rx)) + 2):
				for z in range(int(floor(zc - rz)) - 1, int(ceil(zc + rz)) + 2):
					var dx := float(x) / rx
					var dz := (float(z) - zc) / rz
					var e := dx * dx + dz * dz
					if e > 1.0 or e < inner_k * inner_k:
						continue
					if float(z) < zc and absf(float(x)) < open:
						continue
					var zig := _zig(atan2(float(z) - zc, float(x)) + 0.4, 3.0)
					var yb := bot - 7.0 * (1.0 - zig) - (1.5 if float(z) > zc else 0.0)
					if float(y) < yb:
						continue
					var col: Color = tier[6] if e > 0.75 else HOOD_DARK
					if float(y) < yb + 1.2 or (float(z) < zc and absf(float(x)) < open + 0.8):
						col = trim
					_put(m, x, y, z, col, "body", "cloth", Vector3(dx, 0.45, dz))


## Capuche en ogive : le capuchon autour de la tête, pointu, le creux noir autour du visage, la pointe en arrière.
static func _hood(m: HeroModel, cloth: Array) -> void:
	var outer: Color = (cloth[1] as Color).lerp(cloth[2], 0.25)
	var cz := 0.8
	for y in range(52, 88):
		var ex: float
		var ez: float
		if y >= 65:
			var dy := float(y - 65) / 21.0
			if dy >= 1.0: # La tranche à deux rayons nuls est couverte par la pointe.
				continue
			var k := sqrt(1.0 - dy * dy)
			ex = 13.0 * k * (1.0 - 0.18 * dy)
			ez = 11.5 * k
		else:
			var t := float(65 - y) / 13.0
			ex = lerpf(13.0, 9.5, t)
			ez = lerpf(11.5, 8.0, t)
		for x in range(int(floor(-ex)) - 1, int(ceil(ex)) + 2):
			for z in range(int(floor(cz - ez)) - 1, int(ceil(cz + ez)) + 2):
				var dx := float(x) / ex
				var dz := (float(z) - cz) / ez
				if dx * dx + dz * dz > 1.0:
					continue
				# Le creux : la tête et un peu de jeu (plus devant : le visage est en retrait).
				var gap := 2.8 if float(z) < -0.6 else 1.6
				var hx := float(x) / (5.4 + gap)
				var hy := (float(y) - 65.5) / (6.6 + 1.6)
				var hz := (float(z) + 0.6) / ((4.4 if float(z) < -0.6 else 5.2) + gap)
				var cav := hx * hx + hy * hy + hz * hz
				if cav <= 1.0:
					continue
				# L'ouverture devant le visage.
				var ox := float(x) / 7.2
				var oy := (float(y) - 65.0) / 8.2
				if float(z) < cz and ox * ox + oy * oy <= 1.0:
					continue
				var lining := cav <= 1.45 and float(z) < cz + 1.0
				_put(m, x, y, z, HOOD_DARK if lining else outer, "head", "cloth", Vector3(dx, (float(y) - 65.0) / 21.0, dz))
	# La pointe, qui part un peu vers l'arrière.
	for t in range(6):
		var r := 3.4 - float(t) * 0.5
		var y := 84 + t
		var zc := 2.0 + float(t) * 1.2
		for x in range(-4, 5):
			for z in range(-2, 14):
				var d := Vector2(float(x), float(z) - zc)
				if d.length() <= r:
					_put(m, x, y, z, outer, "head", "cloth", Vector3(d.x, r * 0.6, d.y))


## Le visage dans l'ombre de la capuche, et deux yeux qui luisent (avec leur halo).
static func _face(m: HeroModel, sk: Array, eyes: Color) -> void:
	var base: Color = (sk[0] as Color).darkened(0.35)
	var cy := 65.5
	var cz := -0.6
	for y in range(58, 73):
		var dy := (float(y) - cy) / 6.6
		if absf(dy) > 1.0:
			continue
		var taper := 1.0 - 0.34 * pow(maxf(0.0, -dy), 1.6)
		var rx := 4.9 * taper
		for x in range(-6, 7):
			var dx := float(x) / rx
			for z in range(-6, 6):
				var rz := 4.4 * (0.5 + 0.5 * taper) if float(z) < cz else 5.2
				var dz := (float(z) - cz) / rz
				if dx * dx + dy * dy + dz * dz <= 1.0:
					_put(m, x, y, z, base, "head", "skin", Vector3(dx / rx, dy / 6.6, dz / rz), false, true)
	var core := eyes.lightened(0.35)
	for side in [-1, 1]:
		# Halo autour de l'œil, puis l'œil : un éclat clair vers le nez, le cœur vers la tempe.
		for x in range(1, 5):
			for y in range(65, 68):
				var d := Vector2(float(x) - 2.5, float(y) - 66.0).length()
				if d <= 1.6:
					_paint(m, x * side, y, base.lerp(eyes, 0.5 * (1.0 - d / 2.2)), false)
		_paint(m, 2 * side, 66, eyes.lightened(0.75), true)
		_paint(m, 3 * side, 66, core, true)
		_paint(m, 2 * side, 67, eyes.lightened(0.2), true)


## Repeint le cube le plus en avant de la colonne (x, y) s'il appartient au visage.
static func _paint(m: HeroModel, x: int, y: int, c: Color, glow: bool) -> void:
	for z in range(-12, 8):
		var q := Vector3i(x, y, z)
		if m.vox.has(q):
			var v: Array = m.vox[q]
			if str(v[3]) == "skin":
				m.vox[q] = [c, glow, "head", "skin"] if v.size() < 5 else [c, glow, "head", "skin", v[4]]
			return


## Oreilles d'elfe : de longues lames effilées qui sortent de la capuche, creux rosé, pointe claire.
static func _ears(m: HeroModel, sk: Array) -> void:
	for i in range(14):
		var t := float(i) / 13.0
		var x := 5 + i
		var yc := 66.0 + 9.0 * t
		var half := 2.6 * (1.0 - t) + 0.4
		for y in range(int(floor(yc - half)), int(ceil(yc + half)) + 1):
			for z in range(0, 2 if i < 9 else 1):
				var inner := z == 0 and i <= 8 and absf(float(y) - yc) < half - 0.8
				var c: Color = (sk[0] as Color).lerp(Color("c86a74"), 0.3) if inner else (sk[2] if i >= 10 else sk[1])
				_put(m, x, y, z, c, "head", "skin", Vector3(0.5, 0.3, -1.0), false, true)
				_put(m, -x, y, z, c, "head", "skin", Vector3(-0.5, 0.3, -1.0), false, true)


## Bras : manches sombres, puis les gants.
static func _arms(m: HeroModel, cloth: Array, glove: Color) -> void:
	var sleeve: Color = (cloth[1] as Color).lightened(0.05)
	for s in [-1.0, 1.0]:
		_limb(m, Vector3(9.5 * s, 50.0, 0.3), Vector3(10.8 * s, 41.0, 0.0), 2.3, sleeve, "arms", "cloth")
		_limb(m, Vector3(10.8 * s, 41.0, 0.0), Vector3(11.3 * s, 34.0, -0.5), 2.1, sleeve, "arms", "cloth")
		_ell(m, Vector3(11.5 * s, 31.5, -0.6), Vector3(2.4, 2.8, 2.3), glove, "arms", "leather")


## Fermoir d'or au col, avec sa gemme (celle de l'amulette, sinon la couleur du regard).
static func _clasp(m: HeroModel, eyes: Color, gear: Dictionary) -> void:
	var gold := [Color("a87a28"), Color("e0b850"), Color("fff0b0")]
	var gem := eyes
	if gear.has("amulet"):
		var ap := HeroGear.pal(gear["amulet"])
		gold = [(ap["m"] as Array)[1], (ap["m"] as Array)[2], (ap["m"] as Array)[3]]
		gem = ap["g"]
	var zf := 99
	for z in range(-14, 4):
		if m.vox.has(Vector3i(0, 52, z)):
			zf = z
			break
	if zf == 99:
		return
	for y in range(51, 54):
		for x in range(-1, 2):
			var c: Color = gem if (x == 0 and y == 52) else (gold[2] if (x == -1 and y == 53) else (gold[1] if y > 51 else gold[0]))
			_put(m, x, y, zf - 1, c, "body", "gem" if (x == 0 and y == 52) else "metal", Vector3(0, 0, -1), x == 0 and y == 52, true)


## Breloque (charme) pendue à la ceinture, côté droit.
static func _charm(m: HeroModel, g: Dictionary) -> void:
	var p := HeroGear.pal(g)
	var zf := -int(ceil(torso_r(34).y + 0.8)) - 1
	_put(m, 4, 34, zf, (p["m"] as Array)[2], "body", "metal", Vector3(0, 0, -1), false, true)
	_put(m, 4, 33, zf, p["g"], "body", "gem", Vector3(0, 0, -1), int(p["rk"]) >= 2, true)
	_put(m, 4, 32, zf, (p["m"] as Array)[1], "body", "metal", Vector3(0, 0, -1), false, true)


## Armes, main gauche et carquois : les pièces du modèle habituel (cubes habituels), placées dans les nouvelles
## mains et sur le dos, chaque cube devenant R × R × R cubes fins.
static func _held(m: HeroModel, coarse: Dictionary, mats: Dictionary) -> void:
	for p in coarse.keys():
		var q: Vector3i = p
		var v: Array = coarse[q]
		var part := str(v[2])
		var src: Vector3
		var dst: Vector3
		if part == "hand":
			src = COARSE_HAND_R if q.x > 0 else COARSE_HAND_L
			dst = HAND_R if q.x > 0 else HAND_L
		elif part == "back":
			src = COARSE_BACK
			dst = BACK
		else:
			continue
		var base := (Vector3(q) - src) * float(R) + dst
		var mat := str(mats.get((v[0] as Color).to_html(false), ""))
		for a in range(R):
			for b in range(R):
				for c in range(R):
					var f := Vector3i(int(round(base.x)) + a - 1, int(round(base.y)) + b - 1, int(round(base.z)) + c - 1)
					if not m.vox.has(f):
						m.vox[f] = [v[0], v[1], part, mat]


# ---------------------------------------------------------------- grille, surface

## Grille d'occupation (voir HeroModel._grid) et cubes de surface.
static func _finish(m: HeroModel) -> void:
	var lo := Vector3i(1 << 20, 1 << 20, 1 << 20)
	var hi := -lo
	for p in m.vox.keys():
		var q: Vector3i = p
		lo = Vector3i(mini(lo.x, q.x), mini(lo.y, q.y), mini(lo.z, q.z))
		hi = Vector3i(maxi(hi.x, q.x), maxi(hi.y, q.y), maxi(hi.z, q.z))
	m._gorg = lo - Vector3i(2, 2, 2)
	m._gdim = hi - lo + Vector3i(5, 5, 5)
	m._gsx = m._gdim.z
	m._gsy = m._gdim.x * m._gdim.z
	m._grid = PackedByteArray()
	m._grid.resize(m._gdim.x * m._gdim.y * m._gdim.z)
	for p in m.vox.keys():
		m._grid[m.gidx(p)] = 1
	m._interior = {}
	m._ish = 0
	var shell: Array = []
	var g := m._grid
	for p in m.vox.keys():
		var i := m.gidx(p)
		if g[i + m._gsx] == 0 or g[i - m._gsx] == 0 or g[i + m._gsy] == 0 or g[i - m._gsy] == 0 or g[i + 1] == 0 or g[i - 1] == 0:
			shell.append(p)
	m._shell = shell
	m.outline_px = 1
	m.rim_px = 1
