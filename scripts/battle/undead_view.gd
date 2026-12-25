class_name UndeadView
extends RefCounted
## Rendu des morts-vivants du Nécromancien, dessinés sous tous leurs angles. Les uns se battent à leur manière
## (scripts/battle/undead.gd), les autres (SOLDIERS) suivent les règles communes : choix de l'image d'après le
## geste en cours, traînée de la lame, langue de l'Abomination et proie dans sa gueule, flèches et âmes en vol,
## sorts miniatures de la Liche. Sprites : tools/undead (modèles en volume rendus en pixels).

const SOUL := Color(0.5, 2.0, 1.0)
const BLADE := Color(1.9, 0.9, 2.4)
const GORE := [Color(1.5, 0.12, 0.22), Color(0.8, 0.05, 0.14), Color(1.7, 0.45, 0.6)]
const BONE := [Color(1.15, 1.1, 0.9), Color(0.8, 0.74, 0.6)]
const STANDING := 100.0 ## code de billboard_atlas.gdshader : profondeur d'un corps debout
const MAW := 41.0 ## bord de la mâchoire du bas, en pixels du sprite
const ROWS := {"chevalier": 5, "liche": 8, "archer": 8, "abomination": 8} ## angles dessinés : une ligne de la planche chacun
const TURN := 0.05 ## secondes par cran quand il pivote
## Troupe : dix poses (garde, six de marche, élan, coup, retour) sous huit angles ; images par seconde de sa marche.
const SOLDIERS := {"skeleton": 11.0, "ghoul": 15.0, "wraith": 7.0, "bone_golem": 7.0, "champion_bone": 7.0}

var arena: Arena3D
var held: Dictionary = {} ## proie -> [place, taille, cran de rotation]
var _minis: Dictionary = {} ## numéro du sort miniature -> MiniFx
var _steps: Dictionary = {}
var _pics: Dictionary = {} ## sprite -> toutes ses images
var _metre: Dictionary = {} ## sprite -> mètres par pixel
var _turnstile := 0 ## la troupe se relaie : un tiers s'oriente à chaque image
var _face: Dictionary = {} ## identifiant -> {row : angle affiché, t : attente avant le cran suivant, dir : là où il regarde}
var _souls: Array[Dictionary] = [] ## âmes de la Liche en route vers la Barrière
var _rng := RandomNumberGenerator.new()


func _init(a: Arena3D) -> void:
	arena = a
	_rng.seed = 4242


func _r(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


static func _at(t: float, marks: Array) -> int:
	for i in range(marks.size()):
		if t < float(marks[i]):
			return i
	return marks.size() - 1


# ================================================================ images

## Vrai si cette unité a ses propres angles.
func draws(u: Unit) -> bool:
	return u.brain != "" or SOLDIERS.has(u.sprite)


## Son coup part quand son attente repart de zéro : l'élan précède, le retour suit.
func _soldier(u: Unit) -> int:
	if u.rise_t > 0.0:
		return 0
	var q := u.atk_interval
	var since := q - u.atk_cd
	if since < q * 0.22:
		return 8
	if since < q * 0.45:
		return 9
	if u.atk_cd > 0.0 and u.atk_cd < q * 0.36 and (u.engaged or u.attack_range > 0.0):
		return 7
	if u.engaged or (u.speed_factor() <= 0.0 and u.sprite != "wraith"):
		return 0
	return 1 + int(u.anim * float(SOLDIERS[u.sprite]) + float(u.id) * 1.7) % 6


func index(u: Unit) -> int:
	var beat := int(u.anim * 6.0)
	match u.brain:
		"chevalier":
			if u.wake_t > 0.0:
				return 2 if u.wake_t < 0.1 else beat / 3 % 2
			if u.act == "swing":
				return 9 + 6 * u.act_n + _at(u.act_t, [0.1, 0.21, 0.28, 0.36, 0.52, 0.8])
			return 3 if u.engaged else 3 + beat % 6
		"liche":
			match u.act:
				"chant":
					return 4 + _at(u.act_t, [0.16, 0.34, 0.5, 0.66, 0.9])
				"bolt":
					return 7 if u.act_t < 0.18 else 8
			return beat / 2 % 4
		"archer":
			if u.act == "draw":
				return 2 + _at(u.act_t, [0.1, 0.22, 0.34, 0.43, 0.6])
			return beat / 3 % 2
		"abomination":
			if u.wake_t > 0.0:
				return 7 + beat % 2 if u.wake_t < 0.5 else 0
			match u.act:
				"lash":
					return 6 if u.act_t < 0.04 else 7
				"reel", "suck":
					return 7 + int(u.act_t * 14.0) % 2
				"chew":
					return [9, 11, 10][_at(fmod(u.act_t, Undead.BITE_EVERY) / Undead.BITE_EVERY, [0.3, 0.62, 1.1])]
				"gulp":
					return 12 if u.act_t < 0.24 else 13
			return 0 if u.engaged else beat % 6
	return 0


## Image de la pose du moment, sous l'angle où il est tourné.
func frame(u: Unit) -> Dictionary:
	var all := _all(u)
	if u.brain == "":
		return all[_row(u) * 10 + _soldier(u)]
	var row := _row(u)
	var cols := all.size() / int(ROWS.get(u.brain, 8))
	var fr: Dictionary = all[row * cols + index(u)]
	if int(fr["w"]) > 2:
		return fr
	# Pose absente sous cet angle, le temps de pivoter : gueule ouverte, ou garde.
	var rest := (8 if u.act == "chew" else 0) if u.brain == "abomination" else (3 if row > 1 else 2 * row)
	return all[row * cols + rest]


func _all(u: Unit) -> Array:
	var got: Variant = _pics.get(u.sprite)
	if got != null:
		return got
	var out: Array = []
	for i in range(SpriteAtlas.frame_count(u.sprite)):
		out.append(SpriteAtlas.frame(u.sprite, "", i))
	_pics[u.sprite] = out
	_metre[u.sprite] = SpriteAtlas.height_m(u.sprite) / float(out[0]["h"])
	return out


func _row(u: Unit) -> int:
	var f: Variant = _face.get(u.id)
	return int(f["row"]) if f != null else _first(u)


## Il naît face au joueur ; dédoublé par un portail, il est déjà en route.
func _first(u: Unit) -> int:
	if u.wake_t > 0.0 or u.rise_t > 0.0:
		return 0
	return 2 if u.brain == "chevalier" else 3 + u.id % 2


## Vu de dos : ce qui sort de sa gueule passe derrière lui.
func _back(u: Unit) -> bool:
	return _row(u) in [3, 4]


## Angle voulu, d'après ce qu'il fait. Lignes de 0 à 7 : un huitième de tour chacune, de la face vers la droite, le dos puis
## la gauche. Le Chevalier n'a que face, profil, dos trois quarts droit, dos, dos trois quarts gauche.
func _wanted(u: Unit, f: Dictionary) -> int:
	var row := int(f["row"])
	if u.brain == "chevalier":
		if u.wake_t > 0.0:
			return 1 if u.wake_t < 0.1 else 0
		var x := u.aim.x if u.act == "swing" else (u.pos.x - u.prev_pos.x) * 8.0
		if absf(x) > 0.12:
			return 2 if x > 0.0 else 4
		return row if row in [2, 4] else 2
	if u.wake_t > 0.0 or u.rise_t > 0.0:
		return 0
	if u.brain == "":
		# Il regarde qui il frappe, sinon où il marche ; vers le fond, la moitié de la troupe penche à gauche, l'autre à droite.
		var go := u.pos - u.prev_pos
		if u.engaged or u.atk_interval - u.atk_cd < 0.3:
			f["dir"] = u.aim
		elif go.length_squared() > 0.00001:
			f["dir"] = go.normalized() + Vector2(0.06 if u.id % 2 == 0 else -0.06, 0.0)
	match u.act:
		"chant", "lash", "reel", "suck":
			if u.aim.distance_to(u.pos) > 0.5:
				f["dir"] = u.aim - u.pos
		"bolt", "draw":
			f["dir"] = u.aim
		"chew", "gulp":
			return 1 if row < 4 else 6
		_:
			if u.brain == "abomination":
				# En marche : toujours de dos trois quarts, du côté où elle va.
				var x := u.pos.x - u.prev_pos.x
				return (3 if x > 0.0 else 4) if absf(x) > 0.004 else (3 if row < 4 else 4)
	var d: Vector2 = f["dir"]
	var a := fposmod(rad_to_deg(atan2(d.x, -d.y)), 360.0)
	# Il ne change d'angle que si l'actuel est franchement faux : pas de tremblement entre deux.
	if absf(wrapf(a - 22.5 - 45.0 * float(row), -180.0, 180.0)) < 31.0 and not (u.brain == "abomination" and row in [3, 4]):
		return row
	row = int(a / 45.0) % 8
	# L'Abomination ne tourne jamais tout à fait le dos quand elle chasse : on voit sa langue jaillir.
	return clampi(row, 1, 2) if u.brain == "abomination" and row < 4 else (clampi(row, 5, 6) if u.brain == "abomination" else row)


func _turn(u: Unit, delta: float) -> void:
	if not _face.has(u.id):
		_face[u.id] = {"row": _first(u), "t": 0.0, "dir": Vector2(0.0, 1.0), "cd": 0.0}
	var f: Dictionary = _face[u.id]
	f["t"] = float(f["t"]) - delta
	if float(f["t"]) > 0.0:
		return
	f["t"] = TURN
	var row := int(f["row"])
	var to := _wanted(u, f)
	if to == row:
		return
	if u.brain == "chevalier":
		f["row"] = row + signi(to - row)
	else:
		f["row"] = posmod(row + (1 if posmod(to - row, 8) <= 4 else -1), 8)


## Hauteur de l'image du moment : toutes ont la même échelle que la première.
func height(u: Unit, fr: Dictionary) -> float:
	return float(fr["h"]) * float(_metre[u.sprite])


## Mètres par pixel de son image.
func _px(u: Unit) -> float:
	_all(u)
	return float(_metre[u.sprite]) * u.scale


func _lp(u: Unit) -> Vector2:
	return u.prev_pos.lerp(u.pos, arena.alpha)


## Facteur qui avance un point vers la caméra, sans le bouger à l'image, jusqu'à « off » devant un corps debout en « foot ».
func _ahead(p: Vector3, foot: Vector2, off: float) -> float:
	var eye := arena.cam.global_position
	return minf(1.0, (off - foot.y - eye.z) / minf(-0.01, p.z - eye.z))


func _toward(p: Vector3, k: float) -> Vector3:
	return arena.cam.global_position.lerp(p, k)


## Avant le dessin des unités : place des proies prises par une langue.
func begin() -> void:
	held.clear()
	var up := arena.cam.global_transform.basis.y
	for a in arena.sim.allies:
		if a.brain != "abomination" or not a.alive or a.prey == null or a.act not in ["reel", "chew"]:
			continue
		var p := a.prey
		var ap := _lp(a)
		var mouth := SpellSig.w3(ap) + up * MAW * _px(a)
		if a.act == "reel":
			var q := _lp(p)
			var near := 1.0 - clampf(q.distance_to(ap) / 1.7, 0.0, 1.0)
			held[p.id] = [SpellSig.w3(q, 0.1).lerp(mouth, near * near), 1.0 - 0.12 * near, int(sin(a.act_t * 30.0) * 3.0)]
		else:
			var ph := fmod(a.act_t, Undead.BITE_EVERY) / Undead.BITE_EVERY
			var big := minf(1.0, 0.95 / maxf(0.3, SpriteAtlas.height_m(p.sprite) * p.scale))
			held[p.id] = [mouth - up * (0.1 + 0.07 * float(a.act_n) + (0.2 if ph > 0.62 else 0.0)) + arena.cam.global_transform.basis.x * 0.05 * sin(a.act_t * 40.0), big * (0.92 - 0.06 * float(a.act_n)), int(sin(a.act_t * 23.0) * 4.0)]
		var h: Array = held[p.id]
		# Gueule fermée : la proie est derrière les crocs.
		var shut := _back(a) or (a.act == "chew" and fmod(a.act_t, Undead.BITE_EVERY) > Undead.BITE_EVERY * 0.62)
		var k := _ahead(h[0], ap, -0.3 if shut else 0.1)
		h[0] = _toward(h[0], k)
		h[1] = float(h[1]) * k


# ================================================================ dessin

func _put(mm: MultiMesh, n: int, fr: Dictionary, p: Vector3, w: float, h: float, c: Color, roll: int = 0) -> int:
	var uv: Rect2 = fr["uv"]
	mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(w, h, 1.0)), p))
	mm.set_instance_color(n, Color(c.r, c.g, c.b, 2.0 * float(posmod(roll, 32)) + 1.0 + STANDING))
	mm.set_instance_custom_data(n, Color(uv.position.x, uv.position.y, uv.size.x, uv.size.y))
	return n + 1


func draw(mm: MultiMesh, n: int, cap: int) -> int:
	var light := arena.feel.unit_light
	for a in arena.sim.allies:
		if a.brain == "abomination" and a.alive and a.prey != null and a.act in ["lash", "reel", "chew", "suck"]:
			n = _tongue(mm, n, cap, a, light)
	var cam := arena.cam.global_transform.basis
	for b in arena.sim.bolts:
		if n + 2 > cap:
			return n
		var from: Vector2 = b["from"]
		var to: Vector2 = b["to"]
		var p := (b["prev"] as Vector2).lerp(b["pos"], arena.alpha)
		var way := maxf(0.2, from.distance_to(to))
		var k := clampf(p.distance_to(from) / way, 0.0, 1.0)
		var bow := str(b["kind"]) == "fleche"
		var y0 := 0.55 if bow else 1.5
		var arc := 0.12 * way if bow else 0.05 * way
		var y := lerpf(y0, 0.35, k) + arc * 4.0 * k * (1.0 - k)
		var v := SpellSig.w3(to - from) + Vector3.UP * (0.35 - y0 + arc * 4.0 * (1.0 - 2.0 * k))
		var roll := int(round(atan2(v.dot(cam.x), v.dot(cam.y)) / TAU * 32.0))
		var fr := SpriteAtlas.frame("bone_arrow" if bow else "soul_bolt", "", int(float(b["age"]) * 14.0))
		var h := SpriteAtlas.height_m("bone_arrow" if bow else "soul_bolt")
		n = _put(mm, n, fr, SpellSig.w3(p, y) - cam.y * h * 0.5, h * float(fr["w"]) / float(fr["h"]), h, Color(1.25, 1.25, 1.25) if bow else Color(1.5, 1.6, 1.5), roll)
		if _rng.randf() < 0.45:
			arena.feel._spark(p, y, Vector3(_r(-0.3, 0.3), _r(-0.1, 0.4), 0.0), SOUL, _r(0.05, 0.09), 0.28, 0.0, 1.0)
	for o in _souls:
		if n >= cap:
			return n
		var k := clampf(float(o["age"]) / Undead.MEND_FLY, 0.0, 1.0)
		var p := _soul_at(o, k)
		var v := _soul_at(o, minf(1.0, k + 0.05)) - _soul_at(o, minf(1.0, k + 0.05) - 0.05)
		var fr := SpriteAtlas.frame("soul_bolt", "", int(float(o["age"]) * 14.0))
		n = _put(mm, n, fr, p - cam.y * 0.4, 0.8 * float(fr["w"]) / float(fr["h"]), 0.8, Color(1.6, 1.8, 1.6), int(round(atan2(v.dot(cam.x), v.dot(cam.y)) / TAU * 32.0)))
	for m: MiniFx in _minis.values():
		n = m.draw(mm, n, cap)
	return n


## Course d'une âme : elle s'élève du bâton, puis plonge vers la Barrière.
func _soul_at(o: Dictionary, k: float) -> Vector3:
	var a := SpellSig.w3(o["from"], 1.7)
	var b := SpellSig.w3(o["to"], 0.5)
	var e := k * k * (3.0 - 2.0 * k)
	return a.lerp(b, e) + Vector3(sin(k * PI) * float(o["side"]), sin(k * PI) * 0.9, 0.0)


## Langue : chapelet de chair qui sort de la gorge, fouette et se tend ; de face, la mâchoire du bas repasse devant.
func _tongue(mm: MultiMesh, n: int, cap: int, a: Unit, light: float) -> int:
	var cam := arena.cam.global_transform.basis
	var px := _px(a)
	var root := SpellSig.w3(_lp(a)) + cam.y * (MAW - 2.0) * px
	var p := a.prey
	var end := SpellSig.w3(_lp(p), 0.35)
	if held.has(p.id):
		end = (held[p.id][0] as Vector3) + cam.y * 0.22
	var k := 1.0
	if a.act == "lash":
		k = clampf(a.act_t * Undead.LASH_SPEED / maxf(0.1, p.pos.distance_to(a.pos)), 0.0, 1.0)
	var way := root.distance_to(end)
	var back := _back(a)
	if a.act != "chew":
		var links := clampi(int(way * k * 6.5), 3, 26)
		var top := root.lerp(end, 0.35) + cam.y * (0.55 + 0.22 * way) * (0.5 if a.act == "suck" else 1.0)
		var seg := SpriteAtlas.frame("tongue", "", 0)
		for i in range(links):
			if n >= cap:
				return n
			var u := k * float(i) / float(maxi(1, links - 1))
			var q := root.lerp(top, u).lerp(top.lerp(end, u), u) + cam.x * sin(u * 9.0 - a.act_t * 26.0) * 0.09 * u * (1.0 - u) * 4.0
			var s := lerpf(0.34, 0.2, u)
			var c := (1.15 if i % 2 == 0 else 0.95) * light
			var f := _ahead(q, _lp(a), -0.3 if back else 0.06)
			n = _put(mm, n, seg, _toward(q - cam.y * s * 0.5, f), s * f, s * f, Color(c, c, c))
			if i == links - 1 and n < cap:
				f = _ahead(q, _lp(a), -0.25 if back else 0.14)
				n = _put(mm, n, SpriteAtlas.frame("tongue_tip", "", 0), _toward(q - cam.y * 0.2, f), 0.4 * f, 0.4 * f, Color(1.2 * light, 1.2 * light, 1.2 * light), int(a.act_t * 40.0))
	# Le bas de la gueule, redessiné devant la langue et la proie.
	if n < cap and not back:
		var fr := frame(a)
		var uv: Rect2 = fr["uv"]
		var part := MAW / float(fr["h"])
		n = _put(mm, n, {"uv": Rect2(uv.position.x, uv.position.y + uv.size.y * (1.0 - part), uv.size.x, uv.size.y * part)}, SpellSig.w3(_lp(a)) + Vector3(0.0, 0.0, 0.2), float(fr["w"]) * px, MAW * px, Color(light, light, light))
	return n


func collect(lines: Array, points: Array) -> void:
	for b in arena.sim.bolts:
		var p := (b["prev"] as Vector2).lerp(b["pos"], arena.alpha)
		var d := ((b["to"] as Vector2) - (b["from"] as Vector2)).normalized()
		for i in range(3):
			var a := p - d * (0.25 + 0.22 * float(i))
			lines.append([SpellSig.w3(a, 0.5), SpellSig.w3(a - d * 0.22, 0.5), Color(0.45, 1.0, 0.65, 0.7 - 0.22 * float(i))])
	for m: MiniFx in _minis.values():
		m.collect(lines, points)


## Pas lourds, brume d'âme, fin des sorts miniatures.
func update(delta: float) -> void:
	for i in range(_souls.size() - 1, -1, -1):
		var o := _souls[i]
		o["age"] = float(o["age"]) + delta
		if float(o["age"]) >= Undead.MEND_FLY:
			_souls.remove_at(i)
			continue
		var p := _soul_at(o, float(o["age"]) / Undead.MEND_FLY)
		for j in range(2):
			arena.feel._spark(Vector2(p.x, -p.z) + Vector2(_r(-0.08, 0.08), 0.0), p.y, Vector3(_r(-0.4, 0.4), _r(0.1, 0.7), 0.0), SOUL, _r(0.07, 0.13), 0.4, 0.0, 1.0)
	_turnstile += 1
	if _face.size() > arena.sim.allies.size() * 2 + 16:
		var here: Dictionary = {}
		for a in arena.sim.allies:
			if _face.has(a.id):
				here[a.id] = _face[a.id]
		_face = here
	for a in arena.sim.allies:
		if not a.alive or not draws(a):
			continue
		if a.brain == "":
			if (a.id + _turnstile) % 3 == 0:
				_turn(a, delta * 3.0)
				_blow(a)
			continue
		_turn(a, delta)
		if a.wake_t > 0.0:
			continue
		match a.brain:
			"chevalier", "abomination":
				var foot := int(a.anim * 6.0) / 3
				if not a.engaged and int(_steps.get(a.id, -1)) != foot:
					_steps[a.id] = foot
					for i in range(2):
						arena.feel._puff(a.pos + Vector2(_r(-0.3, 0.3), -0.05), 0.02, Vector3(_r(-0.7, 0.7), _r(0.2, 0.6), 0.0), _r(0.22, 0.36), 0.4, 0.0, 0.2, "physique", Color(0.72, 0.66, 0.62))
			"liche":
				if _rng.randf() < 0.25:
					arena.feel._spark(a.pos + Vector2(_r(-0.35, 0.35), 0.0), _r(0.05, 0.5), Vector3(0.0, _r(0.5, 1.1), 0.0), SOUL, _r(0.05, 0.09), 0.6, 0.3, 0.6)
	for key: Variant in _minis.keys():
		var m: MiniFx = _minis[key]
		if m.idle > 0.4:
			m.queue_free()
			_minis.erase(key)


## Poids des coups et des pas de la troupe : poussière du Golem et du Colosse, sang de la Goule, âme du Spectre.
func _blow(a: Unit) -> void:
	var f: Dictionary = _face[a.id]
	var hit := a.atk_cd > float(f["cd"]) + 0.05
	f["cd"] = a.atk_cd
	var heavy := a.sprite == "bone_golem" or a.sprite == "champion_bone"
	if heavy and not a.engaged and a.speed_factor() > 0.0:
		var foot := int(a.anim * float(SOLDIERS[a.sprite])) / 3
		if int(_steps.get(a.id, -1)) != foot:
			_steps[a.id] = foot
			for i in range(2):
				arena.feel._puff(a.pos + Vector2(_r(-0.25, 0.25), -0.05), 0.02, Vector3(_r(-0.6, 0.6), _r(0.2, 0.5), 0.0), _r(0.2, 0.32), 0.4, 0.0, 0.2, "physique", Color(0.72, 0.66, 0.62))
	if not hit:
		return
	var d := a.aim.normalized()
	var at := a.pos + d * (a.radius + 0.25)
	match a.sprite:
		"bone_golem", "champion_bone":
			var soul := Color(0.5, 1.3, 2.2) if a.sprite == "bone_golem" else Color(2.2, 1.0, 0.35)
			for i in range(6):
				var o := Vector2.from_angle(TAU * float(i) / 6.0)
				arena.feel._puff(at + o * 0.15, 0.02, Vector3(o.x, 0.3, -o.y) * 1.8, _r(0.26, 0.4), 0.38, 0.0, 0.1, "physique", Color(0.78, 0.72, 0.66))
			for i in range(8):
				arena.feel._spark(at, 0.12, Vector3(_r(-2.0, 2.0), _r(1.4, 3.6), _r(-0.6, 0.6)), soul if i % 2 else BONE[0], _r(0.06, 0.12), 0.42, -11.0, 0.3)
		"ghoul":
			for i in range(3):
				arena.feel._spark(at, 0.4, Vector3(_r(-1.4, 1.4), _r(0.6, 2.2), 0.0), GORE[i], _r(0.05, 0.1), 0.35, -11.0, 0.4)
		"wraith":
			for i in range(5):
				arena.feel._spark(a.pos + d * 0.3, 0.6, Vector3(d.x, 0.0, -d.y) * _r(2.0, 5.0) + Vector3(_r(-0.5, 0.5), _r(-0.2, 0.5), 0.0), Color(1.5, 0.9, 2.3), _r(0.06, 0.12), 0.32, 0.0, 0.8)


# ================================================================ évènements

func handle(e: Dictionary) -> bool:
	if e.has("mini"):
		var mk: Dictionary = e["mini"]
		if not _minis.has(mk["n"]):
			var m := MiniFx.new()
			arena.add_child(m)
			m.open(mk["at"], arena.feel)
			_minis[mk["n"]] = m
		(_minis[mk["n"]] as MiniFx).play(e)
		return true
	if str(e["t"]) != "undead":
		return false
	var f := arena.feel
	var u: Unit = e["u"]
	var pos: Vector2 = e["pos"]
	match str(e["k"]):
		"swing":
			Snd.sfx("wave_swoosh", -7.0, _r(0.72, 0.82) if int(e["n"]) != 2 else 0.6, 0.08)
		"cleave":
			_cleave(u, pos, e)
		"chant":
			arena.spell_fx().sig.necro.ground(27, pos, Vector2.ONE * 2.7, 1.0, Color("2fc878"), Color("d8ffe0"))
			arena.spell_fx()._light(SpellSig.w3(pos, 1.6), Color("6fdc8a"), 3.4, 4.0, 0.8, 6.0)
			for i in range(8):
				var d := Vector2.from_angle(TAU * float(i) / 8.0)
				f._spark(pos + d * 0.9, 0.1, Vector3(-d.x, 2.6, d.y) * 1.1, SOUL, 0.09, 0.42, 0.0, 0.5, 0.03 * float(i % 3))
			Snd.sfx("ames_cast", -8.0, _r(1.05, 1.2), 0.1)
		"release":
			var top := SpellSig.w3(pos, 0.0) + arena.cam.global_transform.basis.y * 1.9
			var to := SpellSig.w3(e["at"], 0.4)
			for i in range(14):
				var v := (to - top) / 0.24
				f._debris.append({"p": top, "v": v * _r(0.85, 1.05) + Vector3(_r(-0.6, 0.6), _r(-0.3, 0.9), 0.0), "c": SOUL if i % 3 else Color(1.9, 2.2, 1.9), "s": _r(0.08, 0.17), "age": -0.012 * float(i), "life": 0.25, "g": 0.0, "drag": 0.0})
		"mend":
			_souls.append({"from": pos, "to": e["to"], "age": 0.0, "side": _r(-0.9, 0.9)})
			for i in range(5):
				f._spark(pos, 1.6, Vector3(_r(-0.9, 0.9), _r(0.4, 1.8), 0.0), SOUL, _r(0.07, 0.12), 0.35, 0.0, 1.0)
		"mended":
			var at: Vector2 = e["to"]
			for i in range(20):
				f._spark(at + Vector2(_r(-1.1, 1.1), 0.0), 0.1, Vector3(_r(-0.2, 0.2), _r(1.2, 2.8), 0.0), SOUL if i % 3 else Color(1.9, 2.2, 1.9), _r(0.06, 0.12), _r(0.4, 0.7), 0.0, 1.2)
			Snd.sfx("ames_hit", -15.0, _r(1.6, 1.8), 0.2)
		"loose":
			if str(e["kind"]) == "fleche":
				Snd.sfx("fleche_proj", -11.0, _r(1.15, 1.35), 0.05)
			else:
				Snd.sfx("ames_hit", -12.0, _r(1.3, 1.5), 0.08)
		"hit":
			if bool(e["on"]):
				var d: Vector2 = e["dir"]
				f._react[u.id] = [d, 0.3, 0.0, false]
				for i in range(5):
					f._spark(pos, 0.4, Vector3(d.x, 0.0, -d.y) * _r(0.4, 1.6) + Vector3(_r(-1.2, 1.2), _r(0.8, 2.4), 0.0), SOUL if i % 2 else BONE[0], _r(0.06, 0.11), 0.34, -9.0, 0.6)
				Snd.sfx("fleche_hit", -13.0, _r(1.1, 1.3), 0.06)
		"lash":
			Snd.sfx("tentacle", -6.0, _r(1.25, 1.45), 0.08)
		"latch":
			_gore((e["prey"] as Unit).pos, 0.4, 7, 2.6)
			f._react[(e["prey"] as Unit).id] = [((e["prey"] as Unit).pos - pos).normalized(), 0.5, 0.0, false]
			Snd.sfx("sang_hit", -7.0, 1.3, 0.05)
		"gob":
			f._shock_cam(0.1, 0.0, 0.18)
			Snd.sfx("hit_1", -5.0, 0.7, 0.05)
		"bite":
			_gore(pos, 1.35, 9, 3.4)
			f._shock_cam(0.08, 0.0, 0.14)
			Snd.sfx("os_hit", -7.0, _r(0.75, 0.95), 0.06)
		"gulp":
			for i in range(8):
				f._spark(pos + Vector2(_r(-0.5, 0.5), 0.0), _r(0.2, 1.2), Vector3(0.0, _r(1.0, 2.2), 0.0), Color(0.5, 1.9, 0.8), _r(0.07, 0.12), 0.6, 0.0, 0.8)
			Snd.sfx("sang_boom", -10.0, 1.5, 0.1)
		"spit":
			_gore(pos + Vector2(0.0, 0.5), 1.0, 12, 4.0)
			f._react[(e["prey"] as Unit).id] = [Vector2(0.0, 1.0), 0.9, 0.0, false]
			Snd.sfx("tentacle", -5.0, 0.9, 0.05)
		"end", "fall":
			_face.erase(u.id)
			_crumble(u, pos)
	return true


func _gore(pos: Vector2, y: float, n: int, v: float) -> void:
	for i in range(n):
		var d := Vector2.from_angle(_rng.randf() * TAU)
		arena.feel._spark(pos + Vector2(d.x * 0.15, 0.0), y, Vector3(d.x * 0.7, _r(0.3, 1.0), d.y * 0.5) * v, GORE[i % 3], _r(0.06, 0.13), _r(0.4, 0.7), -13.0, 0.4)


## La lame passe : croissant de lumière sur toute sa portée, éclats sur chaque ennemi touché ; le troisième coup fend le sol.
func _cleave(u: Unit, pos: Vector2, e: Dictionary) -> void:
	var f := arena.feel
	var aim: Vector2 = e["aim"]
	var n := int(e["n"])
	var hits: Array = e["hits"]
	var necro := arena.spell_fx().sig.necro
	var mi := necro.ground(38, pos, Vector2.ONE * (u.reach + 0.35) * 2.0, 0.42, Color("b04ae0"), Color("ffe0ff"), -1.0 if n == 1 else (1.0 if n == 0 else 2.0))
	mi.position.y = 0.5
	mi.rotation.y = -atan2(aim.x, aim.y)
	for i in range(mini(7, hits.size())):
		var t: Unit = hits[i]
		var d := (t.pos - pos).normalized()
		f._react[t.id] = [d, 0.75 if t.role != "boss" else 0.2, 0.0, false]
		for j in range(4):
			f._spark(t.pos, 0.45, Vector3(d.x, 0.0, -d.y) * _r(1.0, 3.2) + Vector3(_r(-1.4, 1.4), _r(0.6, 2.8), 0.0), BLADE if j % 2 else Color(2.0, 1.9, 2.2), _r(0.06, 0.12), 0.36, -8.0, 0.6)
	if n == 2:
		var hitp := pos + aim * u.reach * 0.62
		arena.spell_fx().sig.line("cracks", {"pos": hitp, "r": 1.0, "n": 7, "dur": 0.9, "color": Color("d070ff"), "seed": _rng.randi() % 99, "cool": true})
		for i in range(9):
			var d := Vector2.from_angle(TAU * float(i) / 9.0)
			f._puff(hitp + d * 0.25, 0.02, Vector3(d.x, 0.35, -d.y) * 2.2, _r(0.35, 0.55), 0.45, 0.0, 0.1, "ombre")
			f._spark(hitp, 0.1, Vector3(d.x * 1.6, _r(2.0, 4.2), -d.y * 1.6), Color(0.4, 0.34, 0.42), _r(0.08, 0.15), 0.55, -13.0, 0.3)
		f._shock_cam(0.22, 0.0, 0.35)
		Snd.sfx("terre_hit", -5.0, 0.8, 0.08)
	Snd.sfx("lame_hit" if not hits.is_empty() else "lame_cast", -6.0, _r(0.72, 0.85), 0.06)


## Il s'écroule : os qui roulent, âme qui s'élève.
func _crumble(u: Unit, pos: Vector2) -> void:
	var f := arena.feel
	var big := SpriteAtlas.height_m(u.sprite) * u.scale
	var flesh := u.brain == "abomination"
	for i in range(int(6.0 + 7.0 * big)):
		f._spark(pos + Vector2(_r(-0.2, 0.2) * big, 0.0), _r(0.15, 0.8) * big, Vector3(_r(-1.4, 1.4), _r(0.4, 2.4), _r(-0.8, 0.8)), (GORE if flesh else BONE)[i % 2], _r(0.07, 0.15), _r(0.5, 0.85), -12.0, 0.4)
	for i in range(int(3.0 + 3.0 * big)):
		f._puff(pos + Vector2(_r(-0.3, 0.3) * big, 0.0), _r(0.05, 0.6) * big, Vector3(_r(-0.5, 0.5), _r(0.5, 1.6), 0.0), _r(0.3, 0.5) * minf(1.3, big), _r(0.5, 0.8), 0.04 * float(i), 0.1, "sang" if flesh else ("ombre" if u.brain == "chevalier" else "nature"))
	Snd.sfx("sang_boom" if flesh else ("os_boom" if big > 1.4 else "os_hit"), -9.0, _r(0.9, 1.1), 0.1)
