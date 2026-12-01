class_name HeroSprite
extends RefCounted
## Héros en sprites, d'après la planche du joueur (docs/design/52-heros-en-sprites.md). PROTOTYPE : seul l'écran
## d'Équipement l'affiche, par son bouton « Planche » ; le reste du jeu garde HeroModel / HeroCloak / HeroFine.
##
## Le corps vient des vues dessinées (assets/hero/encapuchonne/, manifeste hero.json) ; l'équipement n'y est jamais
## fusionné. Chaque emplacement est un calque à part, refait à chaque changement :
## - arme (main droite), main gauche, dos, couvre-chef : les pièces du modèle en volume habituel, isolées, rendues
##   sous le même angle, agrandies deux fois au plus proche voisin, puis épinglées sur l'ancre de la vue (mains,
##   haut du dos, cou) ; devant le corps si la pièce est du côté de la caméra, derrière sinon ;
## - armure, gants, bottes, amulette, liserés, regard : recoloration des zones de la vue (masques calculés au
##   chargement d'après les ancres), sans toucher à l'image d'origine ;
## - charme : une breloque de trois pixels à la ceinture.
##
## Vues : k = round((yaw − PI) / 45°) mod 8, la convention de HeroModel (PI : de face ; l'angle croissant tourne le
## héros vers la gauche de l'écran). Les vues 5, 6, 7 sont les miroirs des vues 3, 2, 1 : les deux côtés restent
## le même personnage, au pixel près.
## Poses : chaque animation (HeroModel.ANIMS) lit sa planche si le manifeste en donne une (images et ancres par vue
## et par image) ; sinon la vue de base est déformée (respiration, pas, élan, recul, saut, genou à terre).

const DIR := "res://assets/hero/encapuchonne/"
const RES := 2 ## image 72 × 88 (HeroModel.W, H × 2) : un pixel de la planche par pixel de l'image
const LAYER_MARGIN := 24 ## marge du rendu voxel avant épinglage, pour les armes tendues

## Zones des vues (masques).
enum Z { NONE, CLOTH, TRIM, GLOW, CLASP, BUCKLE, SKIN, GLOVE, BOOT, TORSO, TABARD }

static var preview := false ## prototype affiché dans l'Équipement
## Équipement visible (armes, couvre-chef, teintes d'armure, de gants, de bottes, d'amulette, charme). Coupé pendant le
## travail sur la rotation du corps : les teintes devinées par zones et les armes en volume variaient d'un angle à l'autre
## (docs/design/52, « Rotation d'abord »).
static var show_gear := false
## Corps en volume sculpté d'après la planche (HeroVolume) plutôt que les vues dessinées une à une.
static var use_volume := true
static var _man: Dictionary = {}
static var _views: Array = [] ## par vue : {img, mask, hands: [droite, gauche], neck, back, belt}
static var _sheet_cache: Dictionary = {}
static var _helm_cache: Dictionary = {}
const HELM_DIR := "res://assets/hero/couvre_chefs/"


## La planche est-elle là ?
static func available() -> bool:
	return FileAccess.file_exists(DIR + "hero.json")


static func _load() -> void:
	if not _views.is_empty():
		return
	_man = JSON.parse_string(FileAccess.get_file_as_string(DIR + "hero.json"))
	for e in _man["views"]:
		var d: Dictionary = e
		if d.has("mirror"):
			_views.append(_mirror(_views[int(d["mirror"])]))
			continue
		var t: Texture2D = load(DIR + str(d["file"]))
		var img := t.get_image()
		img.decompress()
		img.convert(Image.FORMAT_RGBA8)
		var h: Array = d["hands"]
		_views.append(_view(img, [_v2(h[0]), _v2(h[1])], _v2(d["neck"]), _v2(d["back"])))


static func _v2(a: Variant) -> Vector2:
	return Vector2(float((a as Array)[0]), float((a as Array)[1]))


## Une vue et ses masques.
static func _view(img: Image, hands: Array, neck: Vector2, back: Vector2, skin_pixels: Array = []) -> Dictionary:
	var v := {"img": img, "hands": hands, "neck": neck, "back": back, "skin_pixels": skin_pixels}
	var mask := _classify(v)
	var bounds := Rect2i(Vector2i.ZERO, img.get_size())
	for point in skin_pixels:
		var p := Vector2i(_v2(point))
		if bounds.has_point(p) and img.get_pixelv(p).a > 0.5:
			mask[p.y * img.get_width() + p.x] = Z.SKIN
	v["mask"] = mask
	return v


## Miroir d'une vue : l'image retournée, les mains échangées (la main droite passe de l'autre côté).
static func _mirror(src: Dictionary) -> Dictionary:
	var img := (src["img"] as Image).duplicate() as Image
	img.flip_x()
	var w := float(img.get_width() - 1)
	var hs: Array = src["hands"]
	var fl := func(p: Vector2) -> Vector2: return Vector2(w - p.x, p.y)
	var skin_pixels: Array = []
	for point in src["skin_pixels"]:
		skin_pixels.append([int(w) - int(point[0]), point[1]])
	return _view(img, [fl.call(hs[1]), fl.call(hs[0])], fl.call(src["neck"]), fl.call(src["back"]), skin_pixels)


## Violet vif des liserés et du tabard (les étoffes sombres, à peine violacées, n'en sont pas).
static func _violet(c: Color) -> bool:
	return c.h > 0.66 and c.h < 0.86 and c.s > 0.35 and c.v > 0.4


## Zones d'une vue, d'après les couleurs et les ancres.
static func _classify(v: Dictionary) -> PackedByteArray:
	var img: Image = v["img"]
	var w := img.get_width()
	var h := img.get_height()
	var neck: Vector2 = v["neck"]
	var hands: Array = v["hands"]
	var mask := PackedByteArray()
	mask.resize(w * h)
	# Boucle de ceinture (vues de face et de profil) : la zone de l'armure s'étend du col à l'ourlet du tabard.
	var bx := 0.0
	var by := 0.0
	var bn := 0
	for y in range(int(neck.y) + 8, h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.a > 0.5 and c.r > 0.55 and c.g > 0.4 and c.b < 0.47 and c.r > c.b + 0.2:
				bx += x
				by += y
				bn += 1
	v["belt"] = null
	if bn > 0:
		v["belt"] = Vector2(bx / bn, by / bn)
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			var z := Z.NONE
			if c.a < 0.5:
				z = Z.NONE
			elif c.r > 0.55 and c.g > 0.4 and c.b < 0.47 and c.r > c.b + 0.2:
				z = Z.CLASP if y < int(neck.y) + 7 else Z.BUCKLE
			elif c.h < 0.12 and c.r > 0.55 and c.g > 0.4 and c.r > c.b + 0.1:
				z = Z.SKIN
			elif _violet(c) and c.v > 0.75 and y < int(neck.y):
				z = Z.GLOW
			else:
				var near_hand := false
				for hp in hands:
					var q: Vector2 = hp
					if absf(x - q.x) <= 2.0 and absf(y - q.y) <= 2.5:
						near_hand = true
				# Armure : le buste sous le col (au-dessus de la ceinture) et le tabard qui pend devant.
				var band := bn > 0 and absf(x - neck.x) <= 4.0 and y >= int(neck.y) + 4
				var chest := band and y < int(by / bn) - 1
				var tabard := band and y <= int(by / bn) + 13 and _violet(c)
				if near_hand and not _violet(c):
					z = Z.GLOVE
				elif y >= h - 7 and c.r >= c.b and not _violet(c):
					z = Z.BOOT
				elif tabard:
					z = Z.TABARD
				elif chest:
					z = Z.TORSO
				else:
					z = Z.TRIM if _violet(c) else Z.CLOTH
			mask[y * w + x] = z
	return mask


# ---------------------------------------------------------------- construction

## Prépare le héros en sprites : les vues aux couleurs de la tenue et de l'équipement, et les calques des pièces.
static func build(m: HeroModel, look: Dictionary, race: String, cls: String, cos: Dictionary, gear: Dictionary) -> void:
	_load()
	var full := _coarse(look, race, cls, cos, gear)
	var pal := PlayerLook.palette(look, race)
	var hair: Array = pal["hair"]
	var wr := {}
	var wl := {}
	var bk := {}
	for p in full.vox.keys():
		var v: Array = full.vox[p]
		match str(v[2]):
			"hand":
				if (p as Vector3i).x >= 0:
					wr[p] = v
				else:
					wl[p] = v
			"back":
				bk[p] = v
	# Dos cosmétique porté comme une cape, couvre-chef : ce que la pièce ajoute au modèle (différence avec le
	# modèle sans elle).
	if cos.has("dos"):
		var c2 := cos.duplicate()
		c2.erase("dos")
		for p in _diff(full, _coarse(look, race, cls, c2, gear), "cape").keys():
			bk[p] = full.vox[p]
	var hd := {}
	if cos.has("tete") or gear.has("head"):
		var c3 := cos.duplicate()
		c3.erase("tete")
		var g3 := gear.duplicate()
		g3.erase("head")
		var dif := _diff(full, _coarse(look, race, cls, c3, g3), "head")
		for p in dif.keys():
			var col: Color = (full.vox[p] as Array)[0]
			if not (col.is_equal_approx(hair[0]) or col.is_equal_approx(hair[1]) or col.is_equal_approx(hair[2])):
				hd[p] = full.vox[p]
	# Couvre-chef dessiné (assets/hero/couvre_chefs/<type>.png) : il remplace la pièce du modèle en volume.
	var helm := [] if cos.has("tete") else _helm_views(gear.get("head", {}))
	if not helm.is_empty():
		hd = {}
	var layers := {}
	for pair in [["wpnR", wr], ["wpnL", wl], ["back", bk], ["head", hd]]:
		var sub := _sub(pair[1])
		if sub != null:
			layers[pair[0]] = sub
	var trim: Color = pal["eyes"]
	var o: Array = pal["outfit"]
	var k_tenue := str(cos.get("tenue", "")).get_slice(".", 0)
	if HeroModel.TENUE.has(k_tenue):
		var tp: Array = HeroModel.TENUE[k_tenue]
		o = [Color(str(tp[0])), Color(str(tp[1])), Color(str(tp[2])), Color(str(tp[3]))]
		trim = Color(str(tp[4]))
	var gt: Variant = HeroGear.trim_of(gear)
	if gt != null and not HeroModel.TENUE.has(k_tenue) and show_gear:
		trim = gt
	var info := {"outfit": o, "trim": trim, "eyes": pal["eyes"], "skin": pal["skin"],
		"gear": gear if not HeroModel.TENUE.has(k_tenue) else {}}
	var views: Array = []
	for v in _views:
		views.append(_paint(v, info))
	m.sprite = {"views": views, "layers": layers, "info": info, "helm": helm}
	m.res = RES
	m.vox = {}
	m._surface = []
	m.pivots = HeroModel.HERO_PIVOTS.duplicate()


static func _coarse(look: Dictionary, race: String, cls: String, cos: Dictionary, gear: Dictionary) -> HeroModel:
	var hm := HeroModel.new()
	hm.want_fine = false
	hm.build(look, race, cls, cos, gear)
	return hm


## Cubes d'une partie que a possède et que b n'a pas (ou d'une autre couleur).
static func _diff(a: HeroModel, b: HeroModel, part: String) -> Dictionary:
	var out := {}
	for p in a.vox.keys():
		var v: Array = a.vox[p]
		if str(v[2]) != part:
			continue
		if not b.vox.has(p) or not (b.vox[p] as Array)[0].is_equal_approx(v[0]):
			out[p] = true
	return out


static func _sub(vx: Dictionary) -> HeroModel:
	if vx.is_empty():
		return null
	var s := HeroModel.new()
	s.want_fine = false
	s.vox = vx
	s.pivots = HeroModel.HERO_PIVOTS.duplicate()
	s._build_surface()
	return s


## Couleurs d'une vue pour ce héros : chaque zone prend la couleur de sa pièce.
static func _paint(v: Dictionary, info: Dictionary) -> Dictionary:
	var src: Image = v["img"]
	var img := src.duplicate() as Image
	var mask: PackedByteArray = v["mask"]
	var w := img.get_width()
	var gear: Dictionary = info["gear"] if show_gear else {}
	var trim: Color = info["trim"]
	var eyes: Color = info["eyes"]
	var cloth: Color = (info["outfit"] as Array)[2]
	var sk: Array = info["skin"]
	var arm := HeroGear.pal(gear["armor"]) if gear.has("armor") else {}
	var gl := HeroGear.pal(gear["hands"]) if gear.has("hands") else {}
	var ft := HeroGear.pal(gear["feet"]) if gear.has("feet") else {}
	var am := HeroGear.pal(gear["amulet"]) if gear.has("amulet") else {}
	for y in range(img.get_height()):
		for x in range(w):
			var z := mask[y * w + x]
			if z == Z.NONE:
				continue
			var c := img.get_pixel(x, y)
			var n := c
			match z:
				Z.CLOTH:
					n = _cloth(c, cloth)
				Z.TRIM:
					n = _hue(c, trim)
				Z.GLOW:
					n = _hue(c, eyes)
				Z.SKIN:
					n = _ramp(sk, c, 0.45, 0.9)
				Z.CLASP:
					if not am.is_empty():
						n = _ramp(am["m"], c, 0.4, 0.95)
				Z.GLOVE:
					n = _ramp(gl["c"] if str((gear["hands"] as Dictionary).get("m", "")) != "leather" else gl["m"], c, 0.05, 0.45) if not gl.is_empty() else _cloth(c, cloth)
				Z.BOOT:
					if not ft.is_empty():
						n = _ramp(ft["m"], c, 0.05, 0.5)
				Z.TORSO:
					n = c.lerp(_tone(c, (arm["m"] as Array)[2], 0.1, 0.42), 0.6) if not arm.is_empty() else _cloth(c, cloth)
				Z.TABARD:
					n = _tone(c, (arm["c"] as Array)[2], 0.3, 0.85) if not arm.is_empty() else _hue(c, trim)
			n.a = 1.0
			img.set_pixel(x, y, n)
	# Charme : une breloque à la ceinture, sur la hanche du côté de la caméra.
	if gear.has("charm") and v["belt"] != null:
		var cp := HeroGear.pal(gear["charm"])
		var b: Vector2 = v["belt"]
		var cx := int(b.x) + (4 if b.x <= float(w) * 0.5 else -4)
		var cols: Array = [(cp["m"] as Array)[2], cp["g"], (cp["m"] as Array)[1]]
		for i in range(3):
			var cy := int(b.y) + 1 + i
			if cx >= 0 and cx < w and cy < img.get_height():
				img.set_pixel(cx, cy, cols[i])
	var out := v.duplicate()
	out["img"] = img
	return out


## Étoffe sombre : un soupçon de la teinte de la tenue.
static func _cloth(c: Color, cloth: Color) -> Color:
	if cloth.s < 0.12:
		return c
	return Color.from_hsv(cloth.h, clampf(c.s * 0.5 + cloth.s * 0.35, 0.0, 1.0), c.v)


## Même éclat, autre teinte.
static func _hue(c: Color, to: Color) -> Color:
	return Color.from_hsv(to.h, clampf(c.s * to.s / 0.62, 0.0, 1.0), c.v)


## La couleur d'une pièce, modelée par l'éclat du pixel (entre lo et hi) : les ombres de la planche restent.
static func _tone(c: Color, to: Color, lo: float, hi: float) -> Color:
	var t := clampf((c.v - lo) / maxf(0.01, hi - lo), 0.0, 1.0)
	return to.darkened(0.55 * (1.0 - t)).lightened(0.25 * t * t)


## Ton d'une palette (du plus sombre au plus clair) selon l'éclat du pixel entre lo et hi.
static func _ramp(pal: Array, c: Color, lo: float, hi: float) -> Color:
	var t := clampf((c.v - lo) / maxf(0.01, hi - lo), 0.0, 1.0)
	return pal[clampi(int(t * float(pal.size())), 0, pal.size() - 1)]


# ---------------------------------------------------------------- rendu

## Vue la plus proche de l'angle yaw (PI : de face).
static func view_of(yaw: float) -> int:
	var n := count()
	return posmod(int(round(fposmod(yaw - PI, TAU) / (TAU / float(n)))), n)


## Nombre de directions (manifeste : 8, ou 16 tous les 22,5°). Les vues au-delà de la moitié sont des miroirs.
static func count() -> int:
	_load()
	return maxi(1, _views.size())


## Vue dessinée d'où vient la vue k (k, ou son miroir N − k).
static func src_of(k: int) -> int:
	var n := count()
	return k if k <= n / 2 else n - k


## Image d'une pose : même taille et même repère que HeroModel.render (pieds sur la rangée du bas).
static func render(m: HeroModel, yaw: float, pose_d: Dictionary, light_id: String) -> Image:
	var w := m.iw()
	var h := m.ih()
	var base_row := h - RES - 1
	var k := view_of(yaw)
	var fr := _frame(m, k, str(pose_d.get("_anim", "")), int(pose_d.get("_f", 0)))
	if use_volume and HeroVolume.available():
		# Le héros en volume (docs/design/54) : le même personnage sous tous les angles, au pas de 7,5°. Les poses
		# déforment l'image (en attendant le squelette).
		var full := HeroVolume.frame(yaw)
		fr = {"img": full.get_region(Rect2i(0, HeroVolume.H - 3 - 63, HeroVolume.W, 64)),
			"hands": [Vector2(26, 39), Vector2(46, 39)], "neck": Vector2(36, 21), "back": Vector2(36, 26)}
	var deform := not bool(fr.get("drawn", false))
	var v: Image = fr["img"]
	var vw := v.get_width()
	var vh := v.get_height()
	var out := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	# Déformation de la pose (vue de base) : rangées de la tête, du buste et du bas, chacune décalée.
	var d := {"head": 0, "hip": int(vh * 0.55), "shoulder": int(vh * 0.4), "squash": 1.0, "lean": 0.0, "stride": 0}
	var lift := 0
	if deform:
		var root_y := 0.0
		if pose_d.has("root"):
			root_y = float(((pose_d["root"] as Array)[1] as Vector3).y) * float(RES)
		if pose_d.has("head") and (pose_d["head"] as Array).size() > 1:
			d["head"] = -int(round(float(((pose_d["head"] as Array)[1] as Vector3).y))) ## vers le bas
		if pose_d.has("body"):
			# Élan : le haut du corps glisse du côté où le héros regarde (sin(yaw) : vers la droite de l'écran).
			d["lean"] = sin(deg_to_rad(float(((pose_d["body"] as Array)[0] as Vector3).x))) * 0.6 * sin(yaw)
		if pose_d.has("legR"):
			d["stride"] = int(signf(float(((pose_d["legR"] as Array)[0] as Vector3).x)))
		d["squash"] = clampf(1.0 - maxf(0.0, -root_y) / float(vh - int(d["hip"])), 0.4, 1.0) ## genou à terre
		lift = int(round(maxf(0.0, root_y))) ## saut
	var hip: int = d["hip"]
	var new_h := hip + int(round(float(vh - hip) * float(d["squash"])))
	d["x0"] = int(round(float(w) * 0.5 - float(vw) * 0.5))
	d["top"] = base_row - (new_h - 1) - lift
	var lt: Dictionary = HeroModel.LIGHTS.get(light_id, HeroModel.LIGHTS["jour"])
	var tint: Color = lt.get("tint", Color.WHITE)
	var tint_k := float(lt.get("tint_k", 0.0))
	var dim := maxf(0.0, float(lt.get("s1", 0.22)) - 0.22) * 0.6
	var flash := float(pose_d.get("_flash", 0.0))
	var glow_k := float(pose_d.get("_glow", 0.0))
	for oy in range(new_h):
		var sy := _src_row(d, oy, vh)
		if sy < 0 or sy >= vh:
			continue
		var ty := int(d["top"]) + oy
		if ty < 0 or ty >= h:
			continue
		var tx0 := int(d["x0"]) + _shift(d, oy, vh)
		for sx in range(vw):
			var c := v.get_pixel(sx, sy)
			if c.a < 0.5:
				continue
			var tx := tx0 + sx
			if tx < 0 or tx >= w:
				continue
			if tint_k > 0.0:
				c = c.lerp(c * tint, tint_k)
			if dim > 0.0:
				c = c.darkened(dim)
			if glow_k > 0.0 and c.v > 0.75 and c.s > 0.25:
				c = c.lerp(Color.WHITE, 0.5 * glow_k)
			if flash > 0.0:
				c = c.lerp(Color.WHITE, flash)
			c.a = 1.0
			out.set_pixel(tx, ty, c)
	# Calques de l'équipement, épinglés sur les ancres de l'image.
	var hands: Array = fr["hands"]
	var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var layers: Dictionary = m.sprite["layers"] if show_gear else {}
	var pd := _equipment_pose(pose_d, fr)
	for spec in [["back", "back", fr["back"]], ["wpnR", "wpnR", hands[0]], ["wpnL", "wpnL", hands[1]], ["head", "head", fr["neck"]]]:
		var name := str(spec[0])
		if not layers.has(name):
			continue
		var piv: Vector3 = HeroModel.HERO_PIVOTS[name] if name != "head" else Vector3(0, 15, 0)
		var depth := piv.dot(fwd)
		var front := name == "head" or depth < (-0.5 if name == "back" else 0.0)
		var at := _map(d, spec[2], vh) if deform else (spec[2] as Vector2) + Vector2(d["x0"], d["top"])
		_pin(layers[name], yaw, pd, light_id, str(spec[1]), piv, at, out, front)
	var helm: Array = m.sprite.get("helm", []) if show_gear else []
	if not helm.is_empty():
		var nk := _map(d, fr["neck"], vh) if deform else (fr["neck"] as Vector2) + Vector2(d["x0"], d["top"])
		# Couvre-chef : 5 vues tous les 45° ; la plus proche de la vue k.
		_put_helm(helm[clampi(int(round(float(src_of(k)) * 8.0 / float(count()))), 0, helm.size() - 1)], k > count() / 2, nk, out)
	return out


## Ajustement du poignet droit d'une pose dessinée, sans modifier la prise ni le corps.
static func _equipment_pose(pose_d: Dictionary, frame: Dictionary) -> Dictionary:
	# Le repos dessiné anime les ancres. Les rotations du mannequin voxel déformaient les pièces entre deux poses identiques.
	if bool(frame.get("static_equipment", false)) or (str(pose_d.get("_anim", "")) == "idle" and bool(frame.get("drawn", false))):
		return {}
	var pitch := float(frame.get("right_wrist_pitch_offset", 0.0))
	if is_zero_approx(pitch):
		return pose_d
	var pd := pose_d.duplicate()
	var wrist: Array = pd.get("wpnR", [Vector3.ZERO, Vector3.ZERO]).duplicate()
	var rotation: Vector3 = wrist[0]
	rotation.x += pitch
	wrist[0] = rotation
	pd["wpnR"] = wrist
	return pd


## Vues 0 à 4 du couvre-chef dessiné, s'il y en a un pour ce type (planche d'une rangée, cellules carrées).
static func _helm_views(g: Variant) -> Array:
	if not (g is Dictionary):
		return []
	var path := HELM_DIR + str((g as Dictionary).get("t", "")) + ".png"
	if not ResourceLoader.exists(path):
		return []
	if not _helm_cache.has(path):
		var sheet := (load(path) as Texture2D).get_image()
		sheet.decompress()
		sheet.convert(Image.FORMAT_RGBA8)
		var c := sheet.get_height()
		var views: Array = []
		for i in 5:
			views.append(sheet.get_region(Rect2i(c * i, 0, c, c)))
		_helm_cache[path] = views
	return _helm_cache[path]


## Couvre-chef posé sur le cou (bas de la pièce deux pixels sous at), toujours devant ; miroir pour les vues 5 à 7.
static func _put_helm(src: Image, flip: bool, at: Vector2, out: Image) -> void:
	var img := src
	if flip:
		img = src.duplicate() as Image
		img.flip_x()
	var used := img.get_used_rect()
	var ox := int(round(at.x)) - (used.position.x + used.size.x / 2)
	var oy := int(round(at.y)) + 2 - (used.position.y + used.size.y)
	for y in range(used.position.y, used.end.y):
		for x in range(used.position.x, used.end.x):
			var c := img.get_pixel(x, y)
			var tx := ox + x
			var ty := oy + y
			if c.a > 0.5 and tx >= 0 and ty >= 0 and tx < out.get_width() and ty < out.get_height():
				out.set_pixel(tx, ty, Color(c.r, c.g, c.b, 1.0))


## Rangée de la vue lue par la rangée oy de l'image déformée.
static func _src_row(d: Dictionary, oy: int, vh: int) -> int:
	var hip: int = d["hip"]
	if oy < int(d["shoulder"]):
		return oy - int(d["head"])
	if oy >= hip:
		return hip + int(float(oy - hip) / float(d["squash"]))
	return oy


## Décalage horizontal de la rangée oy (élan du buste, pas).
static func _shift(d: Dictionary, oy: int, vh: int) -> int:
	var hip: int = d["hip"]
	if oy < hip:
		return int(round(float(d["lean"]) * float(hip - oy)))
	if oy > vh - 10:
		return int(d["stride"])
	return 0


## Où tombe un point de la vue dans l'image déformée.
static func _map(d: Dictionary, p: Vector2, vh: int) -> Vector2:
	var hip: int = d["hip"]
	var oy := p.y
	if p.y < float(d["shoulder"]):
		oy = p.y + float(d["head"])
	elif p.y >= float(hip):
		oy = float(hip) + (p.y - float(hip)) * float(d["squash"])
	return Vector2(float(d["x0"]) + p.x + float(_shift(d, int(oy), vh)), float(d["top"]) + oy)


## Image de la vue k pour l'image f d'une animation : sa planche si le manifeste en donne une, sinon la vue de base.
static func _frame(m: HeroModel, k: int, anim: String, f: int) -> Dictionary:
	var a: Dictionary = (_man.get("anims", {}) as Dictionary).get(anim, {})
	if a.has("sheet") and (_has_view(a, k) or _has_view(a, src_of(k))):
		var key := "%s|%d|%d" % [anim, k, f]
		var cache: Dictionary = m.sprite.get("sheet_frames", {})
		if not cache.has(key):
			var fr := _sheet_frame(a, k, f)
			cache[key] = _paint(fr, m.sprite["info"]) if not fr.is_empty() else {}
			m.sprite["sheet_frames"] = cache
		var got: Dictionary = cache[key]
		if not got.is_empty():
			return got
	return (m.sprite["views"] as Array)[k]


## La planche d'une animation a-t-elle la vue dessinée k ? Les nombres du JSON sont des flottants.
static func _has_view(a: Dictionary, k: int) -> bool:
	if not a.has("views"):
		return k <= count() / 2
	for v in (a["views"] as Array):
		if int(v) == k:
			return true
	return false


## Une image d'une planche d'animation : rangées = vues dessinées, colonnes = images. À défaut, prend le miroir.
## Manifeste : {"sheet": fichier, "cell": [l, h], "hands": [vue][image] = [[x, y], [x, y]], "neck": [vue][image]}.
static func _sheet_frame(a: Dictionary, k: int, f: int) -> Dictionary:
	var src_k := k if _has_view(a, k) else src_of(k)
	# Une marche à appuis alternés décale ses miroirs d'un demi-cycle pour garder le même pied à chaque angle.
	if k != src_k and a.has("mirror_phase"):
		f = posmod(f + int(a["mirror_phase"]), int(HeroModel.ANIMS["walk"]["frames"]))
	var key := "%s|%d|%d" % [str(a["sheet"]), src_k, f]
	if not _sheet_cache.has(key):
		var t: Texture2D = load(DIR + str(a["sheet"]))
		if t == null:
			return {}
		var sheet := t.get_image()
		sheet.decompress()
		sheet.convert(Image.FORMAT_RGBA8)
		var cell := _v2(a["cell"])
		var img := sheet.get_region(Rect2i(int(cell.x) * f, int(cell.y) * src_k, int(cell.x), int(cell.y)))
		var hs: Array = ((a["hands"] as Array)[src_k] as Array)[f]
		var nk: Vector2 = _v2(((a["neck"] as Array)[src_k] as Array)[f]) if a.has("neck") else Vector2(cell.x * 0.5, cell.y * 0.33)
		var bk: Vector2 = nk + Vector2(0, 5)
		var skin_pixels: Array = a["skin_pixels"][src_k][f] if a.has("skin_pixels") else []
		var v := _view(img, [_v2(hs[0]), _v2(hs[1])], nk, bk, skin_pixels)
		v["drawn"] = true
		if a.has("right_wrist_pitch_offset"):
			v["right_wrist_pitch_offset"] = a["right_wrist_pitch_offset"][src_k][f]
		if a.has("static_equipment_frames"):
			v["static_equipment"] = a["static_equipment_frames"].any(func(index: Variant) -> bool: return int(index) == f)
		_sheet_cache[key] = v
	var base: Dictionary = _sheet_cache[key]
	var out := base if k == src_k else _mirror(base)
	out["drawn"] = true
	if base.has("static_equipment"):
		out["static_equipment"] = base["static_equipment"]
	return out


## Une pièce rendue sous l'angle et la pose, agrandie deux fois (plus proche voisin), contour ramené à un pixel,
## épinglée : son point piv (partie part) tombe sur at. Devant le corps (front) ou seulement là où il n'y a rien.
static func _pin(lay: HeroModel, yaw: float, pd: Dictionary, light_id: String, part: String, piv: Vector3, at: Vector2,
		out: Image, front: bool) -> void:
	var img := lay.render(yaw, pd, light_id, LAYER_MARGIN)
	var bounds := img.get_used_rect()
	if not bounds.has_area():
		return
	var big := img.get_region(bounds)
	big.resize(bounds.size.x * 2, bounds.size.y * 2, Image.INTERPOLATE_NEAREST)
	_thin_outline(big)
	var hp := (lay.project(yaw, pd, part, piv) + Vector2.ONE * LAYER_MARGIN - Vector2(bounds.position)) * 2.0
	var ox := int(round(at.x - hp.x))
	var oy := int(round(at.y - hp.y))
	var w := out.get_width()
	var h := out.get_height()
	for y in range(big.get_height()):
		var ty := y + oy
		if ty < 0 or ty >= h:
			continue
		for x in range(big.get_width()):
			var c := big.get_pixel(x, y)
			if c.a < 0.5:
				continue
			var tx := x + ox
			if tx < 0 or tx >= w:
				continue
			if front or out.get_pixel(tx, ty).a < 0.5:
				out.set_pixel(tx, ty, c)


## Contour de deux pixels (un cube agrandi) ramené à un, comme celui de la planche : on retire sa rangée extérieure.
static func _thin_outline(img: Image) -> void:
	var w := img.get_width()
	var h := img.get_height()
	var drop: Array[Vector2i] = []
	for y in range(h):
		for x in range(w):
			var c := img.get_pixel(x, y)
			if c.a < 0.5 or not c.is_equal_approx(HeroModel.OUTLINE):
				continue
			for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x, y) + dd
				if q.x < 0 or q.y < 0 or q.x >= w or q.y >= h or img.get_pixelv(q).a < 0.5:
					drop.append(Vector2i(x, y))
					break
	for q in drop:
		img.set_pixelv(q, Color(0, 0, 0, 0))
