class_name BattleFeel
extends RefCounted
## Le « ressenti » des sorts (docs/design/55-ressenti-des-sorts.md) : le monde réagit à leur puissance.
## Préparation à l'arme du héros, arrêt sur image à l'impact, secousse et zoom dans le sens du coup, ennemis bousculés,
## morts selon l'élément, débris, souffle dans la végétation, pénombre avant les plus gros coups, étendard qui bat.
## Uniquement du rendu : la simulation (dégâts, durées, équilibrage) n'est jamais modifiée. Tout part d'un « poids »
## calculé d'après les données du sort (rang, dégâts, rayon) ; « feel » dans spells.json l'impose à la main.
## Débris et dépouilles passent par le MultiMesh des unités : aucun nœud ni matériau de plus (iPhone).

## Prototype : sorts concernés pour l'instant.
const PROTO := ["boule_de_feu", "meteore", "machoire_sepulcre", "ralliement_tombes"]
const RANK_W := {"novice": 0.15, "intermediaire": 0.3, "apprenti": 0.4, "mage": 0.5, "maitre": 0.7, "archimage": 0.85, "interdit": 1.0}
const ELEM_COL := {"feu": Color(1.9, 0.85, 0.3), "givre": Color(0.8, 1.35, 1.9), "foudre": Color(1.9, 1.8, 0.8), "nature": Color(0.8, 1.6, 0.6),
	"ombre": Color(1.1, 0.6, 1.8), "lumiere": Color(1.9, 1.75, 1.1), "arcane": Color(1.3, 0.85, 1.9), "terre": Color(1.3, 1.0, 0.7), "physique": Color(1.4, 1.3, 1.2)}
const MAX_DEBRIS := 240
const MAX_CORPSES := 40
const ROLL := 32.0 ## crans de rotation codés dans l'alpha (voir billboard_atlas.gdshader)

var arena: Arena3D
var level := 2 ## option du joueur : 0 coupées, 1 douces, 2 fortes
var flash_a := 0.0 ## voile de couleur sur l'arène, à l'impact
var flash_col := Color.WHITE
var _flash_next := 0.0 ## voile en attente (après les silhouettes)
var light := 1.0 ## lumière du monde (pénombre avant un gros coup, silhouettes à l'impact)
var unit_light := 1.0

var _t := 0.0
var _real := 0.0
var _trauma := 0.0
var _rumble := 0.0
var _kp := Vector3.ZERO ## caméra : décalage et vitesse du ressort (droite, haut, recul)
var _kv := Vector3.ZERO
var _fp := 0.0 ## zoom : idem, en degrés
var _fv := 0.0
var _hold := 0.0 ## arrêt sur image restant (secondes réelles), puis reprise au ralenti
var _ramp := 0.0
var _ramp_len := 0.001
var _hold_cd := 0.0
var _want_hold := 0.0
var _holding := false
var _ratio := 1.0 ## ralenti en vigueur au début de cette image (delta en dépend)
var _base_scale := 1.0
var _dim := 0.0
var _dim_to := 0.0
var _boost := 0.0
var _sil := 0.0
var _lit := false ## la lumière de l'arène est modifiée (valeurs d'origine gardées ci-dessous)
var _amb0 := 1.0
var _sun0 := 1.0
var _gust_t := 99.0
var _react: Dictionary = {} ## id d'unité -> [direction, force, âge, écrasé]
var _corpses: Array[Dictionary] = []
var _debris: Array[Dictionary] = []
var _omens: Array[Dictionary] = [] ## impacts à venir : pierres qui lévitent, grondement, roche qui tombe
var _fires: Array[Dictionary] = [] ## foyers qui brûlent encore après une explosion
var _beats: Array[Dictionary] = [] ## étendards plantés : battement
var _beat_t := 99.0
var _beat_pos := Vector2.ZERO
var _cast: Dictionary = {} ## préparation en cours à l'arme du héros
var _rng := RandomNumberGenerator.new()

# Réaction de l'unité demandée en dernier (react) : décalage, hauteur, écrasement.
var off := Vector2.ZERO
var lift := 0.0
var sx := 1.0
var sy := 1.0


func _init(a: Arena3D) -> void:
	arena = a
	level = Profile.feel_level()
	_rng.seed = 977


static func owns(sid: String) -> bool:
	return sid in PROTO


## Poids d'un sort, de 0 (à peine un souffle) à 1 (Ultime).
static func weight(sid: String) -> float:
	var sp: Dictionary = GameData.spells().get(sid, {})
	if sp.is_empty():
		return 0.0
	if sp.has("feel"):
		return clampf(float(sp["feel"]), 0.0, 1.0)
	if not sp.has("rank") and float(sp.get("mana", 0.0)) <= 0.0:
		return 1.0 # Ultime
	return clampf(0.12 + 0.45 * float(RANK_W.get(str(sp.get("rank", "")), 0.3)) + 0.35 * minf(1.0, float(sp.get("damage", 0.0)) / 160.0)
		+ 0.2 * minf(1.0, float(sp.get("radius", 1.0)) / 3.0), 0.0, 1.0)


# ---------------------------------------------------------------- évènements

## Avant l'animation d'un évènement ; renvoie vrai s'il est entièrement pris en charge ici.
func before(e: Dictionary) -> bool:
	var sid := str(e.get("sid", ""))
	if not owns(sid):
		return false
	var mine := int(e.get("by", 0)) == 0
	var w := weight(sid) * (1.0 if mine else 0.55)
	var col := Color(str(e.get("color", "FFFFFF")))
	var elem := str((GameData.spells()[sid] as Dictionary).get("element", ""))
	e["w"] = w
	match str(e["t"]):
		"flash", "shake":
			return true # réglés par le poids du sort
		"spell":
			if mine:
				_begin_cast(e, col, w)
		"fireball":
			if mine:
				e["hold"] = float(_cast.get("dur", 0.0))
				e["tip"] = arena.staff_tip()
				e["puffs"] = trail
		"meteor":
			_omens.append({"pos": e["to"], "r": float(e["r"]), "t": 0.0, "dur": float(e["dur"]), "col": col, "w": w, "acc": 0.0, "rock": elem == "feu", "puff": 0.0, "shards": 5 if w >= 0.7 else 0})
			if w >= 0.7:
				_dim_to = 1.0
		"ground":
			_omens.append({"pos": e["pos"], "r": float(e["r"]) * 0.8, "t": 0.0, "dur": float(e["dur"]), "col": Color("d8cfb8"), "w": w * 0.6, "acc": 0.0})
		"explosion":
			_impact(e["pos"], float(e["r"]), col, w, elem)
			_want_hold = maxf(_want_hold, w if mine else 0.0)
		"grave_rally":
			_plant_banner(e, col, w)
	return false


## Après les évènements : coups portés par les sorts et morts de cette image.
func after() -> void:
	var sim := arena.sim
	var hits: Array = []
	var by_unit: Dictionary = {}
	for h in sim.spell_hits:
		if owns(str(h["sid"])):
			hits.append(h)
			by_unit[(h["u"] as Unit).id] = h
	for h in hits:
		var u: Unit = h["u"]
		if not u.alive:
			continue
		var w := weight(str(h["sid"]))
		var heavy := 0.22 if u.role == "boss" else clampf(1.15 - 0.28 * SpriteAtlas.height_m(u.sprite) * u.scale, 0.4, 1.0)
		_react[u.id] = [_away(h, u), (0.45 + 0.75 * w) * heavy, 0.0, str(h["sid"]) == "machoire_sepulcre"]
	for d in sim.deaths:
		var u: Unit = d
		var h: Dictionary = by_unit.get(u.id, {})
		_die(u, _away(h, u) if not h.is_empty() else Vector2(_rng.randf_range(-0.4, 0.4), 0.5), weight(str(h["sid"])) if not h.is_empty() else 0.08)
	if not hits.is_empty():
		hits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dmg"]) > float(b["dmg"]))
		var shown: Array[Vector2] = []
		for hh in hits:
			if shown.size() >= 4:
				break
			if shown.any(func(q: Vector2) -> bool: return q.distance_to(hh["pos"]) < 0.9):
				continue
			shown.append(hh["pos"])
			arena.pop_number(hh["pos"], int(hh["dmg"]), bool(hh["crit"]), ELEM_COL.get(str(hh["el"]), Color.WHITE))
		if _want_hold > 0.0:
			_freeze(_want_hold)
	_want_hold = 0.0
	sim.spell_hits.clear()
	sim.deaths.clear()


func _away(h: Dictionary, u: Unit) -> Vector2:
	if h.is_empty():
		return Vector2(0.0, 1.0)
	var d := u.pos - (h["from"] as Vector2)
	return d.normalized() if d.length_squared() > 0.02 else Vector2.from_angle(_rng.randf() * TAU)


# ---------------------------------------------------------------- lancement

func _begin_cast(e: Dictionary, col: Color, w: float) -> void:
	var delay := float((GameData.spells()[str(e["sid"])] as Dictionary).get("delay", 0.0))
	_cast = {"t": 0.0, "dur": clampf(delay * 0.36, 0.09, 0.16), "col": col, "w": w, "done": false}
	var fx := arena.spell_fx()
	fx.sig.line("glyph", {"pos": Vector2(arena.sim.player().x, BattleSim.CASTER_Y), "r": 0.55 + 0.55 * w, "shape": "runes", "spin": 3.0,
		"dur": 0.45 + 0.35 * w, "color": col, "grow": 0.12})


func _release() -> void:
	var col: Color = _cast["col"]
	var w := float(_cast["w"])
	var tip := arena.staff_tip()
	var fx := arena.spell_fx()
	fx._flash(tip, 1.3 + 1.6 * w, col.lerp(Color.WHITE, 0.35), 0.2)
	fx._burst(tip, 12 + int(18.0 * w), [Color.WHITE, col.lightened(0.3), col, Color(col, 0.0)], 2.2 + 2.0 * w, 0.075, 0.4, -2.0, 180.0)
	arena.kick_caster(1.0 + 1.6 * w)
	_kv += Vector3(0.0, -1.2, 1.6) * w * _shake_k()


## Lueur de l'arme pendant la préparation (0 → 1 → 0).
func staff_glow() -> float:
	if _cast.is_empty():
		return 0.0
	var t := float(_cast["t"])
	var d := float(_cast["dur"])
	return (minf(1.0, t / d) if t < d else maxf(0.0, 1.0 - (t - d) / 0.25)) * (0.5 + float(_cast["w"]))


func staff_color(base: Color) -> Color:
	return base.lerp(_cast["col"], minf(1.0, staff_glow() * 1.5)) if not _cast.is_empty() else base


## Le héros se ramasse pendant la préparation, puis se détend quand le sort part.
func caster_scale() -> Vector3:
	if _cast.is_empty():
		return Vector3.ONE
	var t := float(_cast["t"])
	var d := float(_cast["dur"])
	var w := 0.5 + 0.5 * float(_cast["w"])
	var s := -0.13 * w * sin(minf(1.0, t / d) * PI * 0.5) if t < d else 0.15 * w * exp(-(t - d) * 9.0) * cos((t - d) * 24.0)
	return Vector3(1.0 - s * 0.7, 1.0 + s, 1.0)


# ---------------------------------------------------------------- impact

func _impact(pos: Vector2, r: float, col: Color, w: float, elem: String) -> void:
	var side := clampf((pos.x - 4.5) / 4.5, -1.0, 1.0)
	_trauma = minf(1.0, maxf(_trauma, 0.2 + 0.75 * w))
	_kv += Vector3(side * 3.5, -5.5, 8.5) * w * _shake_k()
	_fv -= 34.0 * w * _shake_k()
	_flash_next = 0.34 * w * w * [0.0, 0.6, 1.0][level]
	flash_col = col.lerp(Color.WHITE, 0.4)
	_boost = 0.9 * w
	_dim_to = 0.0
	if w >= 0.9 and level > 0:
		_sil = 0.07 # le monde en ombres chinoises devant l'éclair, puis le voile de couleur
	_gust(pos, w)
	# Les pierres qui lévitaient partent avec le souffle.
	for d in _debris:
		if bool(d.get("lev", false)):
			var dv := (d["p"] as Vector3) - Vector3(pos.x, 0.0, -pos.y)
			dv.y = 0.0
			d["lev"] = false
			d["g"] = -13.0
			d["v"] = (dv.normalized() * _rng.randf_range(2.5, 5.0) + Vector3(0.0, _rng.randf_range(2.5, 5.5), 0.0)) * (0.5 + 0.7 * w)
			d["life"] = float(d["age"]) + _rng.randf_range(0.6, 1.0)
	for i in range(_omens.size() - 1, -1, -1):
		if (_omens[i]["pos"] as Vector2).distance_to(pos) < 0.6:
			_omens.remove_at(i)
	if elem == "feu":
		_blast(pos, r, w, "feu", col)
	elif elem == "physique":
		# Choc sec : poussière d'os et de terre chassée au ras du sol.
		for i in range(8 + int(12.0 * w)):
			var dir := Vector2.from_angle(TAU * (float(i) + _rng.randf() * 0.6) / (8.0 + 12.0 * w))
			_puff(pos + dir * r * 0.45, 0.0, Vector3(dir.x, 0.0, -dir.y) * r * _rng.randf_range(2.6, 4.4) + Vector3(0.0, _rng.randf_range(0.2, 1.0), 0.0), r * _rng.randf_range(0.26, 0.46), _rng.randf_range(0.4, 0.65), 0.0, 0.12, "physique", Color(1.15, 1.0, 0.8))
	else:
		_blast(pos, r, w * 0.6, elem, col)
	# Couronne de poussière au ras du sol, puis éclats de l'élément.
	var n := 12 + int(22.0 * w)
	for i in range(n):
		var dir := Vector2.from_angle(TAU * (float(i) + _rng.randf()) / float(n))
		_spark(pos + dir * r * 0.35, 0.08, Vector3(dir.x, 0.12, -dir.y) * r * _rng.randf_range(2.6, 4.2), Color(0.5, 0.45, 0.42), _rng.randf_range(0.1, 0.2), _rng.randf_range(0.35, 0.6), 0.0, 5.0)
	var hot: Color = ELEM_COL.get(elem, Color.WHITE)
	if elem == "physique":
		hot = Color(1.25, 1.18, 1.0)
	for i in range(10 + int(26.0 * w)):
		var dir := Vector2.from_angle(_rng.randf() * TAU)
		_spark(pos + dir * 0.2, 0.3, Vector3(dir.x, 0.0, -dir.y) * _rng.randf_range(1.2, 3.8) * (0.6 + w) + Vector3(0.0, _rng.randf_range(3.0, 7.0) * (0.6 + 0.5 * w), 0.0),
			hot.lerp(Color(col.r * 1.4, col.g * 1.4, col.b * 1.4), _rng.randf()), _rng.randf_range(0.06, 0.13), _rng.randf_range(0.5, 1.0), -14.0, 0.4)
	var fx := arena.spell_fx()
	if elem == "feu":
		fx.fire_blast(pos, r, col, w)
	if w >= 0.4:
		Snd.sfx("terre_boom", -9.0 + 7.0 * w, 0.62, 0.15)


## Boule de feu en volutes : cœur blanc, panaches qui s'ouvrent en refroidissant, fumée, puis des foyers qui brûlent encore.
func _blast(pos: Vector2, r: float, w: float, elem: String, col: Color) -> void:
	var mix := elem
	if elem == "feu" and col.b > col.r * 0.8:
		mix = "ombre" # feu arcanique : des volutes violettes dans les flammes
	for i in range(3 + int(3.0 * w)):
		var a := Vector2.from_angle(_rng.randf() * TAU) * r * 0.18 * float(mini(i, 1))
		_puff(pos + a, 0.05, Vector3(a.x, _rng.randf_range(0.6, 1.6) * (1.0 + w), -a.y) * 1.2, r * _rng.randf_range(0.95, 1.25), _rng.randf_range(0.42, 0.6), 0.0, 0.0, mix if i % 2 == 1 else elem)
	var n := 9 + int(13.0 * w)
	for i in range(n):
		var dir := Vector2.from_angle(TAU * (float(i) + _rng.randf() * 0.7) / float(n))
		_puff(pos + dir * r * 0.25, 0.05, Vector3(dir.x, 0.0, -dir.y) * r * _rng.randf_range(2.4, 4.6) + Vector3(0.0, _rng.randf_range(0.3, 2.6) * (0.6 + w), 0.0),
			r * _rng.randf_range(0.4, 0.78), _rng.randf_range(0.45, 0.95) * (0.8 + 0.4 * w), _rng.randf() * 0.07, 0.0, mix if i % 3 == 0 else elem)
	if w >= 0.9:
		# Champignon : une colonne monte du cratère après le souffle.
		for i in range(14):
			_puff(pos + Vector2(_rng.randf_range(-0.35, 0.35), 0.0), 0.2, Vector3(_rng.randf_range(-0.7, 0.7), _rng.randf_range(4.0, 8.5), 0.0), _rng.randf_range(1.2, 2.0), _rng.randf_range(0.8, 1.35), 0.05 + 0.022 * float(i), 0.0, mix if i % 3 == 0 else elem)
			_debris.back()["drag"] = 1.5 + 0.14 * float(i)
	if elem != "feu":
		return
	for i in range(3 + int(6.0 * w)):
		_fires.append({"pos": pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.85, "t": -0.3 - 0.2 * _rng.randf(), "dur": _rng.randf_range(0.7, 1.2) + 1.7 * w, "acc": _rng.randf(), "s": _rng.randf_range(0.22, 0.4) * (0.8 + 0.6 * w)})


func _puff(pos: Vector2, y: float, v: Vector3, size: float, life: float, delay: float, heat: float = 0.0, pal: String = "feu", tint: Color = Color.WHITE) -> void:
	if _debris.size() >= MAX_DEBRIS:
		return
	_debris.append({"p": Vector3(pos.x, y, -pos.y), "v": v, "c": tint, "pal": pal, "s": size, "age": -delay, "life": life, "g": 0.7, "drag": 5.0, "puff": heat, "roll": _rng.randi() % int(ROLL)})


## Traînée d'une boule en vol (SpellFx).
func trail(p: Vector3, size: float) -> void:
	_puff(Vector2(p.x, -p.z) + Vector2(_rng.randf_range(-0.1, 0.1), _rng.randf_range(-0.1, 0.1)), p.y, Vector3(0.0, 0.4, 0.0), size * _rng.randf_range(0.7, 1.2), 0.26, 0.0, 0.2)


## Chute de la roche : même trajet que celle de SpellFx, qui porte la lumière et la traînée.
func _rock_at(o: Dictionary) -> Vector3:
	var to := o["pos"] as Vector2
	return arena.w3(to + Vector2(-2.4, 3.2), 9.5).lerp(arena.w3(to, 0.35), pow(clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0), 1.9))


## Le souffle couche la végétation autour de l'impact (shaders/foliage.gdshader).
func _gust(pos: Vector2, w: float) -> void:
	_gust_t = 0.0
	arena.foliage_param("blast", Vector4(pos.x, -pos.y, w * 0.9, 0.0))


func _freeze(w: float) -> void:
	if level == 0 or _hold_cd > 0.0 or w < 0.4 or _holding:
		return
	_hold = lerpf(0.045, 0.11, clampf((w - 0.4) / 0.6, 0.0, 1.0)) * (1.0 if level == 2 else 0.6)
	_ramp_len = 0.22 if w >= 0.9 else 0.06
	_ramp = _ramp_len
	_hold_cd = 0.5
	_base_scale = Engine.time_scale
	_holding = true
	Engine.time_scale = _base_scale * 0.04


## Rend sa vitesse normale au jeu (fin de l'arrêt, ou combat quitté pendant l'arrêt).
func release_time() -> void:
	if _holding:
		_holding = false
		Engine.time_scale = _base_scale


func _shake_k() -> float:
	return [0.0, 0.45, 1.0][level]


# ---------------------------------------------------------------- étendard

func _plant_banner(e: Dictionary, col: Color, w: float) -> void:
	var pos: Vector2 = e["pos"]
	_trauma = minf(1.0, _trauma + 0.55)
	_kv += Vector3(0.0, 6.0, 4.0) * w * _shake_k()
	_fv -= 16.0 * w * _shake_k()
	flash_a = 0.1 * _shake_k()
	flash_col = col
	_boost = 0.5
	_gust(pos, 0.7)
	for i in range(34):
		# La terre s'ouvre : mottes et éclats d'os.
		var dir := Vector2.from_angle(_rng.randf() * TAU)
		_spark(pos + dir * 0.15, 0.1, Vector3(dir.x, 0.0, -dir.y) * _rng.randf_range(0.8, 3.0) + Vector3(0.0, _rng.randf_range(3.0, 6.5), 0.0),
			[Color(0.36, 0.28, 0.3), Color(0.24, 0.2, 0.26), Color(1.2, 1.15, 1.0), Color(1.2, 0.8, 1.8)][i % 4], _rng.randf_range(0.07, 0.16), _rng.randf_range(0.6, 1.0), -14.0, 0.4)
	for i in range(14):
		var dir := Vector2.from_angle(TAU * (float(i) + _rng.randf() * 0.5) / 14.0)
		_puff(pos + dir * 0.2, 0.0, Vector3(dir.x, 0.0, -dir.y) * _rng.randf_range(4.0, 8.0) + Vector3(0.0, _rng.randf_range(0.2, 1.4), 0.0), _rng.randf_range(0.5, 0.85), _rng.randf_range(0.4, 0.65), 0.0, 0.0, "ombre")
	Snd.sfx("terre_boom", -7.0, 0.7, 0.15)
	_beats.append({"pos": pos, "r": float(e["r"]), "t": 0.0, "dur": float(e["dur"]), "next": 0.314, "col": col})


func _beat(b: Dictionary) -> void:
	_beat_t = 0.0
	_beat_pos = b["pos"]
	_trauma = maxf(_trauma, 0.24)
	_kv += Vector3(0.0, 1.1, 0.0) * _shake_k()
	var col: Color = b["col"]
	arena.spell_fx().sig.line("shock", {"pos": b["pos"], "r": float(b["r"]) * 0.95, "dur": 0.7, "color": col})
	Snd.sfx("terre_hit", -15.0, 0.5, 0.3)
	for u in arena.sim.allies:
		if u.alive and u.grave_rally_until > arena.sim.time and u.pos.distance_to(b["pos"]) < 3.2:
			for s in [-1.0, 1.0]:
				_spark(u.pos + Vector2(0.1 * s, 0.0), 0.04, Vector3(s * _rng.randf_range(0.5, 1.1), _rng.randf_range(0.4, 0.9), 0.0), Color(0.55, 0.48, 0.55), 0.075, 0.35, -3.0, 2.0, 0.24)
			for j in range(4):
				# Flammes d'âme arrachées au sol quand les pieds retombent.
				_spark(u.pos + Vector2(_rng.randf_range(-0.2, 0.2), 0.0), 0.05, Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(1.6, 3.4), 0.0), [Color(1.6, 1.0, 2.2), Color(0.9, 0.6, 1.8)][j % 2], _rng.randf_range(0.06, 0.12), 0.5, 0.0, 2.0, u.pos.distance_to(b["pos"]) * 0.045 + 0.2)
	for i in range(5):
		_puff((b["pos"] as Vector2) + Vector2(_rng.randf_range(-0.2, 0.2), 0.05), 0.0, Vector3(_rng.randf_range(-0.6, 0.6), _rng.randf_range(2.0, 4.5), 0.0), _rng.randf_range(0.35, 0.6), 0.55, 0.0, 0.1, "ombre")


# ---------------------------------------------------------------- unités

## Vrai si l'unité réagit ; remplit off, lift, sx, sy.
func react(u: Unit) -> bool:
	off = Vector2.ZERO
	lift = 0.0
	sx = 1.0
	sy = 1.0
	var any := false
	if _react.has(u.id):
		any = true
		var r: Array = _react[u.id]
		var a := float(r[1])
		var t := float(r[2])
		off = (r[0] as Vector2) * a * 0.62 * minf(1.0, t / 0.05) * exp(-4.5 * t)
		if bool(r[3]):
			# Pris dans la mâchoire : écrasé net, puis il se redresse en tremblant.
			var c := exp(-5.0 * t) * (0.55 + 0.45 * cos(t * 26.0))
			sy = 1.0 - 0.58 * c * minf(1.0, a)
			sx = 1.0 + 0.5 * c * minf(1.0, a)
			off *= 0.25
		else:
			lift = a * 0.55 * maxf(0.0, sin(PI * minf(1.0, t / 0.3)))
			var c := exp(-7.0 * t) * cos(t * 27.0)
			sy = 1.0 - 0.34 * a * c
			sx = 1.0 + 0.3 * a * c
		if _holding:
			# Pendant l'arrêt sur image, la cible vibre sur place.
			off.x += 0.07 * a * signf(sin(_real * 150.0))
	if u.rooted_t > 0.0 and u.team == 1:
		any = true
		off.x += 0.022 * sin(_t * 48.0 + float(u.id) * 1.7)
	if u.grave_rally_until > 0.0 and _beat_t < 0.6 and u.grave_rally_until > arena.sim.time:
		# Les morts ralliés frappent le sol en rythme, du plus proche au plus lointain.
		var bt := _beat_t - u.pos.distance_to(_beat_pos) * 0.045
		if bt > 0.0 and bt < 0.34:
			any = true
			var k := bt / 0.34
			lift += 0.34 * sin(PI * k)
			sy *= 1.0 + 0.16 * sin(TAU * k)
			sx *= 1.0 - 0.1 * sin(TAU * k)
	return any


func _die(u: Unit, dir: Vector2, w: float) -> void:
	if _corpses.size() >= MAX_CORPSES:
		_corpses.remove_at(0)
	var fr := SpriteAtlas.frame(u.sprite, u.element, 0)
	var h := SpriteAtlas.height_m(u.sprite) * u.scale
	var st := u.last_elem if ELEM_COL.has(u.last_elem) else "physique"
	var big := clampf(0.75 / maxf(0.3, h), 0.35, 1.3)
	var v := Vector3(dir.x, 0.0, -dir.y) * (0.4 + 4.6 * w) * big + Vector3(0.0, (0.8 + 6.0 * w) * big, 0.0)
	var life := 0.5 + 0.3 * _rng.randf()
	match st:
		"givre":
			v = Vector3.ZERO
			life = 0.2
		"ombre":
			v *= 0.25
			v.y = 1.1
			life = 0.7
		"lumiere":
			v *= 0.2
			v.y = 1.6
			life = 0.7
	_corpses.append({"uv": fr["uv"], "w": h * float(fr["w"]) / float(fr["h"]), "h": h, "p": Vector3(u.pos.x, 0.0, -u.pos.y), "v": v, "roll": 0.0,
		"rv": signf(dir.x + 0.01) * (1.5 + 12.0 * w) * big if v.length() > 1.5 else 0.0, "age": 0.0, "life": life, "st": st, "acc": 0.0})


func _spark(pos: Vector2, y: float, v: Vector3, c: Color, size: float, life: float, g: float, drag: float, delay: float = 0.0) -> void:
	if _debris.size() >= MAX_DEBRIS:
		return
	_debris.append({"p": Vector3(pos.x, y, -pos.y), "v": v, "c": c, "s": size, "age": -delay, "life": life, "g": g, "drag": drag})


# ---------------------------------------------------------------- mise à jour

func update(delta: float) -> void:
	var real := delta / _ratio
	_t += delta
	_real += real
	_hold_cd = maxf(0.0, _hold_cd - real)
	if _holding:
		if _hold > 0.0:
			_hold -= real
		else:
			# Reprise : brève pour un coup, au ralenti pour un Ultime.
			_ramp -= real
			var k := 1.0 - clampf(_ramp / _ramp_len, 0.0, 1.0)
			Engine.time_scale = _base_scale * lerpf(0.12, 1.0, k * k)
			if _ramp <= 0.0:
				release_time()
	_ratio = Engine.time_scale / _base_scale if _holding else 1.0
	flash_a = maxf(0.0, flash_a - real * (0.6 + flash_a * 3.0))
	_update_camera(real)
	_update_light(real)
	if _flash_next > 0.0 and _sil <= 0.0:
		flash_a = maxf(flash_a, _flash_next)
		_flash_next = 0.0
	if _gust_t < 3.0:
		_gust_t += delta
		arena.foliage_param("blast_t", _gust_t)
	_beat_t += delta
	if not _cast.is_empty():
		_cast["t"] = float(_cast["t"]) + delta
		if not bool(_cast["done"]) and float(_cast["t"]) >= float(_cast["dur"]):
			_cast["done"] = true
			_release()
		elif float(_cast["t"]) > 0.9:
			_cast = {}
	for id in _react.keys():
		_react[id][2] = float(_react[id][2]) + delta
		if float(_react[id][2]) > 0.8:
			_react.erase(id)
	_update_omens(delta)
	for i in range(_beats.size() - 1, -1, -1):
		var b := _beats[i]
		b["t"] = float(b["t"]) + delta
		if float(b["t"]) >= float(b["next"]) and float(b["next"]) < float(b["dur"]) - 0.3:
			b["next"] = float(b["next"]) + TAU / 5.0
			_beat(b)
		if float(b["t"]) >= float(b["dur"]):
			_beats.remove_at(i)
	_update_corpses(delta)
	_update_debris(delta)


func _update_camera(real: float) -> void:
	_trauma = maxf(0.0, _trauma - real * 1.7)
	# Ressort amorti, par petits pas (stable même à 20 images par seconde).
	var left := minf(real, 0.1)
	while left > 0.0:
		var h := minf(left, 0.008)
		_kv += (-_kp * 230.0 - _kv * 15.0) * h
		_kp += _kv * h
		_fv += (-_fp * 170.0 - _fv * 15.0) * h
		_fp += _fv * h
		left -= h


## Transformation de la caméra : secousse, recul du coup et léger roulis.
func camera(base: Transform3D) -> Transform3D:
	var s := maxf(_trauma * _trauma, _rumble * _rumble) * _shake_k()
	if s < 0.0005 and _kp.length_squared() < 0.000004:
		return base
	var n := Vector3(sin(_real * 71.0) + sin(_real * 113.0 + 1.3), sin(_real * 83.0 + 2.1) + sin(_real * 127.0), sin(_real * 59.0 + 0.7)) * 0.5
	var out := base
	out.origin += base.basis * (_kp + Vector3(n.x, n.y, 0.0) * s * 0.42)
	out.basis = base.basis.rotated(base.basis.z.normalized(), deg_to_rad(n.z * s * 1.5))
	return out


func fov() -> float:
	return clampf(_fp, -3.5, 3.5)


## Pénombre pendant la chute d'un gros sort ; à l'impact, silhouettes un instant, puis sursaut de lumière.
func _update_light(real: float) -> void:
	_dim = move_toward(_dim, _dim_to, real * (1.9 if _dim_to > _dim else 5.0))
	_boost = maxf(0.0, _boost - real * 2.6)
	_sil = maxf(0.0, _sil - real)
	var on := _dim > 0.0 or _boost > 0.0 or _sil > 0.0
	if not on and not _lit:
		return
	if on and not _lit:
		_lit = true
		_amb0 = arena.ambient()
		_sun0 = arena.sunlight()
	light = (1.0 - 0.86 * smoothstep(0.0, 1.0, _dim)) * (1.0 + _boost) if _sil <= 0.0 else 0.04
	unit_light = lerpf(1.0, 0.5, _dim) if _sil <= 0.0 else 0.03
	if not on:
		light = 1.0
		unit_light = 1.0
		_lit = false
	arena.set_light(_amb0 * light, _sun0 * light, light, not _lit)


func _update_omens(delta: float) -> void:
	_rumble = maxf(0.0, _rumble - delta * 2.0)
	for i in range(_omens.size() - 1, -1, -1):
		var o := _omens[i]
		o["t"] = float(o["t"]) + delta
		var k := clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0)
		var w := float(o["w"])
		_rumble = maxf(_rumble, 0.5 * w * k)
		# Le sol tremble avant le coup : des pierres s'arrachent et lévitent.
		o["acc"] = float(o["acc"]) + delta * (14.0 + 46.0 * w) * k
		while float(o["acc"]) >= 1.0:
			o["acc"] = float(o["acc"]) - 1.0
			if _debris.size() < MAX_DEBRIS - 60:
				var p := (o["pos"] as Vector2) + Vector2.from_angle(_rng.randf() * TAU) * sqrt(_rng.randf()) * float(o["r"]) * 0.95
				var c := (Color(0.3, 0.27, 0.34) if _rng.randf() < 0.6 else Color((o["col"] as Color) * 1.3, 1.0))
				_spark(p, 0.03, Vector3(0.0, _rng.randf_range(0.7, 1.9), 0.0), c, _rng.randf_range(0.06, 0.15), float(o["dur"]) + 0.6, 0.0, 0.9)
				_debris.back()["lev"] = true
		if bool(o.get("rock", false)) and k < 1.0:
			var rp := _rock_at(o)
			o["puff"] = float(o["puff"]) + delta * 95.0
			while float(o["puff"]) >= 1.0:
				o["puff"] = float(o["puff"]) - 1.0
				_puff(Vector2(rp.x, -rp.z) + Vector2(_rng.randf_range(-0.45, 0.45), _rng.randf_range(-0.45, 0.45)), rp.y - 0.3, Vector3(-0.8, 3.0, -1.0) * _rng.randf_range(0.4, 1.2), _rng.randf_range(0.8, 1.7) * (0.6 + 0.6 * k), _rng.randf_range(0.3, 0.6), 0.0, 0.2, "ombre" if (o["col"] as Color).b > (o["col"] as Color).r * 0.8 and _rng.randf() < 0.36 else "feu")
			# Des éclats se détachent et tombent autour.
			if int(o["shards"]) > 0 and k > 0.45 + 0.09 * float(5 - int(o["shards"])):
				o["shards"] = int(o["shards"]) - 1
				var spot := (o["pos"] as Vector2) + Vector2.from_angle(TAU * (float(o["shards"]) + _rng.randf() * 0.6) / 5.0) * float(o["r"]) * _rng.randf_range(0.95, 1.35)
				var fall := 0.42
				var tgt := arena.w3(spot, 0.0)
				var src := tgt + Vector3(-1.9, 7.5, -2.4)
				_debris.append({"p": src, "v": (tgt - src) / fall, "c": Color(1.5, 1.2, 1.1), "s": _rng.randf_range(0.4, 0.62), "age": 0.0, "life": 2.0, "g": 0.0, "drag": 0.0, "shard": true, "roll": _rng.randi() % int(ROLL), "acc": 0.0})
		if k >= 1.0 and float(o["t"]) > float(o["dur"]) + 0.12:
			_omens.remove_at(i)
	for i in range(_fires.size() - 1, -1, -1):
		var f := _fires[i]
		f["t"] = float(f["t"]) + delta
		if float(f["t"]) < 0.0:
			continue
		var left := 1.0 - float(f["t"]) / float(f["dur"])
		if left <= 0.0:
			_fires.remove_at(i)
			continue
		f["acc"] = float(f["acc"]) + delta * 13.0
		while float(f["acc"]) >= 1.0:
			f["acc"] = float(f["acc"]) - 1.0
			_puff((f["pos"] as Vector2) + Vector2(_rng.randf_range(-0.12, 0.12), 0.0), 0.0, Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(2.2, 4.0), 0.0), float(f["s"]) * (0.5 + 0.5 * left) * _rng.randf_range(0.8, 1.3), 0.42, 0.0, 0.16)


func _update_corpses(delta: float) -> void:
	var i := 0
	while i < _corpses.size():
		var c := _corpses[i]
		c["age"] = float(c["age"]) + delta
		var st := str(c["st"])
		var p: Vector3 = c["p"]
		var v: Vector3 = c["v"]
		var float_up := st == "ombre" or st == "lumiere"
		if not float_up:
			v.y -= 15.0 * delta
		p += v * delta
		if p.y < 0.0:
			p.y = 0.0
			v = Vector3(v.x * 0.45, absf(v.y) * 0.32 if absf(v.y) > 1.2 else 0.0, v.z * 0.45)
			c["rv"] = float(c["rv"]) * 0.4
		c["p"] = p
		c["v"] = v
		c["roll"] = float(c["roll"]) + float(c["rv"]) * delta
		# Cendres, éclats de glace, volutes : quelques points de la couleur de l'élément.
		c["acc"] = float(c["acc"]) + delta * 22.0
		var mid := Vector2(p.x, -p.z)
		var col: Color = ELEM_COL[st]
		while float(c["acc"]) >= 1.0 and _debris.size() < MAX_DEBRIS - 30:
			c["acc"] = float(c["acc"]) - 1.0
			if st != "physique" and st != "terre" and st != "givre":
				_spark(mid + Vector2(_rng.randf_range(-0.4, 0.4) * float(c["w"]), 0.0), p.y + _rng.randf() * float(c["h"]), Vector3(_rng.randf_range(-0.5, 0.5), _rng.randf_range(0.8, 2.0), 0.0),
					col if _rng.randf() < 0.55 else Color(0.2, 0.17, 0.2), _rng.randf_range(0.05, 0.09), _rng.randf_range(0.35, 0.7), 0.6, 1.0)
		if float(c["age"]) >= float(c["life"]):
			if st == "givre":
				for k in range(9):
					_spark(mid, p.y + _rng.randf() * float(c["h"]), Vector3(_rng.randf_range(-2.6, 2.6), _rng.randf_range(1.0, 3.6), _rng.randf_range(-1.5, 1.5)), col, _rng.randf_range(0.07, 0.14), 0.6, -13.0, 0.3)
			_corpses.remove_at(i)
		else:
			i += 1


func _update_debris(delta: float) -> void:
	var i := 0
	while i < _debris.size():
		var d := _debris[i]
		var age := float(d["age"]) + delta
		d["age"] = age
		if age >= float(d["life"]):
			_debris[i] = _debris.back()
			_debris.pop_back()
			continue
		i += 1
		if age < 0.0:
			continue
		var v: Vector3 = d["v"]
		v.y += float(d["g"]) * delta
		v *= maxf(0.0, 1.0 - float(d["drag"]) * delta)
		var p: Vector3 = (d["p"] as Vector3) + v * delta
		if d.has("shard"):
			d["acc"] = float(d["acc"]) + delta * 40.0
			while float(d["acc"]) >= 1.0:
				d["acc"] = float(d["acc"]) - 1.0
				_puff(Vector2(p.x, -p.z), p.y, Vector3.UP * 0.5, float(d["s"]) * _rng.randf_range(0.7, 1.1), 0.24, 0.0, 0.25)
			if p.y < 0.03:
				d["life"] = 0.0
				_trauma = maxf(_trauma, 0.35)
				for j in range(4):
					_puff(Vector2(p.x, -p.z), 0.05, Vector3(_rng.randf_range(-2.5, 2.5), _rng.randf_range(0.5, 2.0), _rng.randf_range(-1.5, 1.5)), _rng.randf_range(0.5, 0.8), _rng.randf_range(0.3, 0.5), 0.0, 0.1)
				_fires.append({"pos": Vector2(p.x, -p.z), "t": -0.1, "dur": 1.6, "acc": 0.0, "s": 0.3})
		if p.y < 0.03:
			p.y = 0.03
			v = Vector3(v.x * 0.55, absf(v.y) * 0.35, v.z * 0.55)
		d["p"] = p
		d["v"] = v


# ---------------------------------------------------------------- dessin

## Dépouilles et débris, dans le MultiMesh des unités à partir de l'instance n ; renvoie la suivante.
func draw_sprites(mm: MultiMesh, n: int, cap: int) -> int:
	for c in _corpses:
		if n >= cap:
			return n
		var k := clampf(float(c["age"]) / float(c["life"]), 0.0, 1.0)
		var st := str(c["st"])
		var w := float(c["w"])
		var h := float(c["h"])
		if st == "ombre":
			h *= 1.0 + 0.7 * k
			w *= 1.0 - 0.45 * k
		var left := 1.0 if st == "givre" else clampf(1.0 - (k - 0.22) / 0.78, 0.03, 0.97)
		var roll := posmod(int(round(float(c["roll"]) / TAU * ROLL)), int(ROLL))
		var col: Color = ELEM_COL[st]
		if float(c["age"]) < 0.05:
			col = Color(3.0, 3.0, 3.0)
		mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(w, h, 1.0)), c["p"]))
		mm.set_instance_color(n, Color(col.r * unit_light, col.g * unit_light, col.b * unit_light, 2.0 * float(roll) + left))
		var uv: Rect2 = c["uv"]
		mm.set_instance_custom_data(n, Color(uv.position.x, uv.position.y, uv.size.x, uv.size.y))
		n += 1
	for o in _omens:
		if bool(o.get("rock", false)) and n < cap:
			var s := lerpf(1.3, 2.7, clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0))
			n = _put(mm, n, SpriteAtlas.frame("roche")["uv"], _rock_at(o) - arena.cam.global_transform.basis.y * s * 0.5, s, Color(1.25, 1.2, 1.2), int(_t * 14.0))
	if _debris.is_empty():
		return n
	var px: Rect2 = SpriteAtlas.frame("px")["uv"]
	var rock: Rect2 = SpriteAtlas.frame("roche")["uv"]
	for d in _debris:
		if n >= cap:
			return n
		var age := float(d["age"])
		if age < 0.0:
			continue
		var c: Color = d["c"]
		if d.has("puff"):
			# Gonfle d'un coup, refroidit d'image en image.
			var k := age / float(d["life"])
			var s := float(d["s"]) * (0.55 + 0.45 * minf(1.0, age / 0.09) + 0.2 * k)
			var fr := clampi(int((float(d["puff"]) + (1.0 - float(d["puff"])) * k) * float(SpriteAtlas.PUFF_N)), 0, SpriteAtlas.PUFF_N - 1)
			n = _put(mm, n, SpriteAtlas.frame("bouffee", str(d["pal"]), fr)["uv"], (d["p"] as Vector3) - Vector3(0.0, s * 0.35, 0.0), s, c * 1.25 if fr < 3 else c, int(d["roll"]))
		elif d.has("shard"):
			n = _put(mm, n, rock, d["p"], float(d["s"]), c, int(d["roll"]) + int(age * 30.0))
		else:
			var s := float(d["s"]) * (1.0 if bool(d.get("lev", false)) else clampf((float(d["life"]) - age) / 0.25, 0.15, 1.0))
			n = _put(mm, n, px, d["p"], s, c, 0)
	return n


func _put(mm: MultiMesh, n: int, uv: Rect2, p: Vector3, s: float, c: Color, roll: int) -> int:
	mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(s, s, 1.0)), p))
	mm.set_instance_color(n, Color(c.r, c.g, c.b, 2.0 * float(posmod(roll, int(ROLL))) + 1.0))
	mm.set_instance_custom_data(n, Color(uv.position.x, uv.position.y, uv.size.x, uv.size.y))
	return n + 1


## Traits : l'énergie aspirée par l'arme, l'ombre du météore, les étoiles des étourdis.
func collect(lines: Array, points: Array) -> void:
	if not _cast.is_empty() and not bool(_cast["done"]):
		var k := float(_cast["t"]) / float(_cast["dur"])
		var tip := arena.staff_tip()
		var col: Color = _cast["col"]
		var reach := 0.9 + 1.5 * float(_cast["w"])
		var right := arena.cam.global_transform.basis.x
		var up := arena.cam.global_transform.basis.y
		for i in range(12):
			var a := TAU * float(i) / 12.0 + 0.4 * sin(float(i) * 7.0)
			var dir := right * cos(a) + up * sin(a)
			var r0 := reach * (1.0 - k) * (0.75 + 0.35 * float(i % 3) / 2.0)
			lines.append([tip + dir * r0, tip + dir * (r0 + 0.32 + 0.3 * k), Color(col.lerp(Color.WHITE, 0.5 * k), 0.35 + 0.65 * k)])
	for o in _omens:
		var k := clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0)
		if float(o["w"]) < 0.7:
			continue
		var col: Color = o["col"]
		for j in range(3):
			arena._ring(lines, o["pos"], float(o["r"]) * (1.9 - 0.9 * k) + 0.05 * float(j), Color(col.lerp(Color.WHITE, k), (0.25 + 0.7 * k) * (1.0 - 0.25 * float(j))), 0.07)
		arena._ring(lines, o["pos"], float(o["r"]) * k, Color(col, 0.5 * k), 0.07)
	for u in arena.sim.enemies:
		if u.alive and u.rooted_t > 0.0 and _react.has(u.id) and bool(_react[u.id][3]):
			var top := arena.w3(u.pos, SpriteAtlas.height_m(u.sprite) * u.scale + 0.14)
			for j in range(3):
				var a := _t * 7.0 + TAU * float(j) / 3.0
				points.append([top + Vector3(cos(a) * 0.24, 0.03 * sin(a * 2.0), sin(a) * 0.14), Color(1.0, 0.92, 0.45)])
