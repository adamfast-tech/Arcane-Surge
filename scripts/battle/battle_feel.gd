class_name BattleFeel
extends RefCounted
## Le « ressenti » des sorts (docs/design/55-ressenti-des-sorts.md) : le monde réagit à leur puissance.
## Préparation à l'arme du héros, arrêt sur image à l'impact, secousse et zoom dans le sens du coup, ennemis bousculés,
## morts selon l'élément, débris, souffle dans la végétation, pénombre avant les plus gros coups, étendard qui bat.
## Uniquement du rendu : la simulation (dégâts, durées, équilibrage) n'est jamais modifiée. Tout part d'un « poids »
## calculé d'après les données du sort (rang, dégâts, rayon) ; « feel » dans spells.json l'impose à la main.
## Débris et dépouilles passent par le MultiMesh des unités : aucun nœud ni matériau de plus (iPhone).

## Rendus validés tels quels par le joueur : leur souffle reste en couronne.
const SIGNED := ["boule_de_feu", "meteore", "machoire_sepulcre", "ralliement_tombes"]
## Cercle tracé aux pieds du héros, selon le grimoire, sinon l'école ; à défaut : runes.
const CIRCLES := {"archer": "target", "epeiste": "star", "clerc": "cross", "chevalier": "hexa", "berserker": "fang",
	"givre": "snow", "foudre": "tri", "nature": "web", "ombre": "eye", "lumiere": "sun", "arcane": "clock"}
## Forme du souffle à l'impact, d'après la recette du sort (« vfx ») : premier genre de couche reconnu.
const GESTURES := {"slash": "slash", "crescent": "slash", "sweep": "slash", "streak": "slash", "swirl": "spiral", "orbit": "spiral", "accretion": "spiral",
	"pillar": "rise", "pillars": "rise", "rise": "rise", "rays": "star", "glyph": "star", "hglyph": "star", "cracks": "fountain", "dust": "fountain", "fling": "fountain", "tide": "fan"}
const HOLD_MIN := 0.45 ## poids à partir duquel un coup arrête l'image
const RANK_W := {"novice": 0.15, "intermediaire": 0.3, "apprenti": 0.4, "mage": 0.5, "maitre": 0.7, "archimage": 0.85, "interdit": 1.0}
const ELEM_COL := {"sang": Color(1.7, 0.2, 0.28), "feu": Color(1.9, 0.85, 0.3), "givre": Color(0.8, 1.35, 1.9), "foudre": Color(1.9, 1.8, 0.8), "nature": Color(0.8, 1.6, 0.6),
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
var _blood_t := -9.0 ## dernier coup d'un sort de sang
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
var _zones: Array[Dictionary] = [] ## zones durables : elles respirent
var _born: Dictionary = {} ## id d'invocation -> temps depuis sa sortie de terre
var _cheer_t := 99.0 ## élan donné aux invocations (renforts, frénésie)
var _cheer_pos := Vector2.ZERO
var _rumble_left := 0.0 ## grondement qui dure (séismes)
var _dim_left := 0.0 ## pénombre imposée au lancement d'un Ultime
var _hold_gap := 1.0
var numbers := true ## dégâts des sorts en chiffres (Options)
var _later: Array[Dictionary] = [] ## secousses à retardement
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
	numbers = Profile.spell_numbers_on()
	_rng.seed = 977


static func owns(sid: String) -> bool:
	return sid != "" and GameData.spells().has(sid)


static var _weights: Dictionary = {}
static var _gestures: Dictionary = {}


## Poids d'un sort, de 0 (à peine un souffle) à 1 (Ultime).
static func weight(sid: String) -> float:
	if not _weights.has(sid):
		_weights[sid] = _weigh(GameData.spells().get(sid, {}))
	return _weights[sid]


static func _weigh(sp: Dictionary) -> float:
	if sp.is_empty():
		return 0.0
	if sp.has("feel"):
		return clampf(float(sp["feel"]), 0.0, 1.0)
	if not sp.has("rank") and float(sp.get("mana", 0.0)) <= 0.0:
		return 1.0 # Ultime
	var dmg := maxf(float(sp.get("damage", 0.0)), maxf(float(sp.get("blast", 0.0)), float(sp.get("dps", 0.0)) * float(sp.get("dur", 0.0)) * 0.5))
	return clampf(0.12 + 0.45 * float(RANK_W.get(str(sp.get("rank", "")), 0.3)) + 0.35 * minf(1.0, dmg / 160.0)
		+ 0.2 * minf(1.0, float(sp.get("radius", 1.0)) / 3.0), 0.0, 1.0)


## Forme du souffle d'un sort et nombre de branches : lues dans sa recette, sinon tirées de son nom (toujours les mêmes).
static func gesture(sid: String) -> Array:
	if _gestures.has(sid):
		return _gestures[sid]
	var style := "crown"
	if sid not in SIGNED:
		var v: Dictionary = (GameData.spells()[sid] as Dictionary).get("vfx", {})
		style = ""
		for key in ["hit", "trap", "col", "zone"]:
			for layer in v.get(key, []):
				if style == "":
					style = str(GESTURES.get(str(layer).split(":")[0], ""))
		if style in ["", "star", "fountain"] and v.has("shot"):
			style = {"sky": "crown", "oblique": "fan", "lob": "fountain"}.get(str((v["shot"] as Dictionary).get("from", "caster")), "fan")
		if style == "":
			style = ["crown", "fan", "fountain", "spiral", "star", "rise", "slash"][absi(sid.hash()) % 7]
	_gestures[sid] = [style, 4 + absi(sid.hash() / 7) % 5]
	return _gestures[sid]


# ---------------------------------------------------------------- évènements

## Avant l'animation d'un évènement ; renvoie vrai s'il est entièrement pris en charge ici.
func before(e: Dictionary) -> bool:
	var sid := str(e.get("sid", ""))
	if not owns(sid):
		return false
	var sp: Dictionary = GameData.spells()[sid]
	var type := str(sp["type"])
	var mine := int(e.get("by", 0)) == 0
	var w := weight(sid) * (1.0 if mine else 0.55)
	if NecroSig.TINT.has(sid):
		e["color"] = NecroSig.TINT[sid]
	var col := Color(str(e.get("color", "FFFFFF")))
	var elem := str(sp.get("element", ""))
	if not ELEM_COL.has(elem):
		elem = "physique"
	var t := str(e["t"])
	# Pluies d'impacts : chacun est plus léger que le sort entier.
	var part := 0.5 if type == "barrage" or t == "explosion" and type == "quake" else 1.0
	if _palette(elem, col) == "sang" and t in ["explosion", "column", "lightning", "ring", "wave", "ground"]:
		_blood_t = _t
	e["weight"] = w # « w » est déjà la largeur des colonnes et des rayons
	match t:
		"flash", "shake":
			return true # réglés par le poids du sort
		"text":
			# Dégâts d'un sort au Nexus : même réglage que ceux des unités.
			return not numbers and str(e["text"]).begins_with("-") and str(e["text"]).is_valid_int()
		"spell":
			if mine:
				_begin_cast(e, sp, col, w)
		"fireball", "meteor", "shot", "bolt":
			_launch(e, t, type, elem, col, w * part, mine)
		"ground":
			if e.has("dur"):
				_omens.append({"pos": e["pos"], "r": float(e["r"]) * 0.8, "t": 0.0, "dur": float(e["dur"]), "col": Color("d8cfb8"), "w": w * 0.6, "acc": 0.0})
			elif float(sp.get("damage", 0.0)) > 0.0 and mine:
				_strike(e["pos"], float(e["r"]), col, w, elem, sid, mine)
			else:
				_settle(e["pos"], float(e["r"]), w, col)
		"explosion", "trap", "wave":
			if elem == "feu":
				e["core"] = true
			_strike(e["pos"], float(e["r"]), col, w * part, elem, sid, mine, 2.5 if part < 1.0 else 1.0)
		"column":
			_lane(e, col, w, elem, mine)
		"lightning":
			if not arena.spell_fx().sig.necro.has_method("s_" + sid): # sinon la scène montre elle-même le chemin
				_arcs(e["pts"], col, w, elem, mine)
		"quake":
			_quake(e, col, w, mine)
		"wall":
			_rise_wall(e, col, w)
		"rally":
			_cheer(e.get("from", e["pos"]), col, w, e.get("pts", []))
		"ring":
			match type:
				"army":
					_settle(e["pos"], float(e["r"]), w, col)
				"frenzy":
					_cheer(e["pos"], col, w, [])
					_shock_cam(0.2 + 0.4 * w, 0.0, w * 0.7)
				"harvest":
					_implode(e["pos"], float(e["r"]), col, w)
				"mirror":
					_mirror(e["pos"], float(e["r"]), col, w)
		"puff":
			if type == "harvest":
				# L'invocation sacrifiée se défait : une volute, une âme qui s'arrache.
				for i in range(3):
					_puff(e["pos"], 0.1, Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(0.6, 2.2), 0.0), _rng.randf_range(0.5, 0.8), 0.5, 0.05 * float(i), 0.0, _palette("ombre", col), Color.WHITE.lerp(_bright(col), 0.45))
			for i in range(4 + int(4.0 * w)):
				var a := _rng.randf() * TAU
				_spark(e["pos"], 0.05, Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(0.4, 1.6) + Vector3(0.0, _rng.randf_range(1.8, 4.2), 0.0), _bright(col) if i % 2 == 0 else Color(0.34, 0.28, 0.28),
					_rng.randf_range(0.06, 0.13), _rng.randf_range(0.4, 0.7), -12.0 if type == "army" else 1.0, 0.5)
		"shield":
			_barrier_glow(col, w)
		"pillar":
			_boost = maxf(_boost, 0.3 + 0.4 * w)
			_gust(e["pos"], 0.4)
			_rising(e["pos"], 1.2, col, 18 + int(14.0 * w))
		"grave_rally":
			_plant_banner(e, col, w)
		_:
			if type == "zone" and e.has("dur") and e.has("r"):
				_open_zone(e, sp, col, w, elem, mine)
	return false


## Après les évènements : coups portés par les sorts et morts de cette image.
func after() -> void:
	var sim := arena.sim
	var hits: Array = []
	var by_unit: Dictionary = {}
	for h in sim.spell_hits:
		if bool(h.get("mini", false)):
			# Sort miniature de la Liche : ses cibles sursautent à peine.
			_react[(h["u"] as Unit).id] = [_away(h, h["u"]), 0.35 if (h["u"] as Unit).role != "boss" else 0.12, 0.0, false]
		elif owns(str(h["sid"])):
			hits.append(h)
			by_unit[(h["u"] as Unit).id] = h
	var link := 0
	var most := 2
	for h in hits:
		var u: Unit = h["u"]
		var sp: Dictionary = GameData.spells()[str(h["sid"])]
		var late := 0.0
		if str(sp["type"]) == "chain" and not sp.has("leap"):
			# Les ricochets se voient l'un après l'autre.
			late = -0.045 * float(link)
			link += 1
		if str(sp["type"]) != "barrage":
			most = 4
		if not u.alive:
			continue
		var w := weight(str(h["sid"])) * (1.0 if str(sp["type"]) != "barrage" else 0.7)
		var heavy := 0.22 if u.role == "boss" else clampf(1.15 - 0.28 * SpriteAtlas.height_m(u.sprite) * u.scale, 0.4, 1.0)
		_react[u.id] = [_away(h, u), (0.45 + 0.75 * w) * heavy, late, str(h["sid"]) == "machoire_sepulcre"]
	for d in sim.deaths:
		var u: Unit = d
		var h: Dictionary = by_unit.get(u.id, {})
		_die(u, _away(h, u) if not h.is_empty() else Vector2(_rng.randf_range(-0.4, 0.4), 0.5), weight(str(h["sid"])) if not h.is_empty() else 0.08)
	if not hits.is_empty():
		hits.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return float(a["dmg"]) > float(b["dmg"]))
		var shown: Array[Vector2] = []
		for hh in hits:
			if not numbers or shown.size() >= most:
				break
			if shown.any(func(q: Vector2) -> bool: return q.distance_to(hh["pos"]) < 0.9):
				continue
			shown.append(hh["pos"])
			arena.pop_number(hh["pos"], int(hh["dmg"]), bool(hh["crit"]), ELEM_COL.get(str(hh["el"]), Color.WHITE))
		if _want_hold > 0.0:
			_freeze(_want_hold, _hold_gap)
	_want_hold = 0.0
	for b in sim.spell_births:
		# Les invocations sortent de terre l'une après l'autre.
		var late := arena.spell_fx().sig.necro.born(b)
		_born[(b as Unit).id] = -late if late > 0.0 else -0.22 * _rng.randf()
	sim.spell_births.clear()
	sim.spell_hits.clear()
	sim.deaths.clear()


func _away(h: Dictionary, u: Unit) -> Vector2:
	if h.is_empty():
		return Vector2(0.0, 1.0)
	var d := u.pos - (h["from"] as Vector2)
	return d.normalized() if d.length_squared() > 0.02 else Vector2.from_angle(_rng.randf() * TAU)


# ---------------------------------------------------------------- lancement

func _begin_cast(e: Dictionary, sp: Dictionary, col: Color, w: float) -> void:
	var delay := float(sp.get("delay", 0.0))
	var ult := bool(e.get("ult", false))
	# Un sort instantané part aussitôt : la préparation ne doit jamais retarder ce que l'on voit.
	var prep := clampf(delay * 0.36, 0.09, 0.16) if delay > 0.0 else (0.12 if str(sp["type"]) == "barrage" else 0.02)
	if str(e["sid"]) not in SIGNED and arena.spell_fx().sig.has_method("s_" + str(e["sid"])):
		prep = 0.02 # sort signé : son animation démarre sur le geste
	_cast = {"t": 0.0, "dur": prep, "col": col, "w": w, "done": false}
	var shape := "runes"
	if str(e["sid"]) not in SIGNED:
		shape = str(CIRCLES.get(str(sp.get("grimoire", "")), CIRCLES.get(str(sp.get("element", "")), "runes")))
	arena.spell_fx().sig.line("glyph", {"pos": Vector2(arena.sim.player().x, BattleSim.CASTER_Y), "r": 0.55 + 0.55 * w, "shape": shape, "spin": 3.0,
		"dur": 0.45 + 0.35 * w, "color": col, "grow": 0.12})
	if ult and delay <= 0.0:
		# Ultime sans chute : la lumière du monde est aspirée un instant, puis rendue d'un coup.
		_dim = 1.0
		_dim_to = 1.0
		_dim_left = 0.22
		_shock_cam(0.55, 0.0, 0.8)
		flash_col = col.lerp(Color.WHITE, 0.4)
		Snd.sfx("terre_boom", -4.0, 0.55, 0.3)


## Le sort est en l'air : il part de l'arme, l'air vibre à son point de chute.
func _launch(e: Dictionary, t: String, type: String, elem: String, col: Color, w: float, mine: bool) -> void:
	var to: Vector2 = e.get("to", e["pos"])
	if mine and t != "meteor":
		if not _cast.is_empty() and not bool(_cast["done"]):
			e["hold"] = minf(float(_cast["dur"]), float(e["dur"]) * 0.4)
		e["tip"] = arena.staff_tip()
		e["puffs"] = trail.bind(_palette(elem, col))
	if t != "meteor" and (type == "barrage" or w < 0.4):
		return
	_omens.append({"e": e, "pos": to, "r": float(e["r"]), "t": 0.0, "dur": float(e["dur"]), "col": col, "w": w, "acc": 0.0, "rock": t == "meteor" and elem == "feu", "puff": 0.0, "shards": 5 if w >= 0.7 else 0})
	if w >= 0.7 and mine:
		_dim_to = 1.0


## Couleur vive des éclats : celle de l'élément, rouge pour les sorts de sang.
static func _hot(elem: String, col: Color) -> Color:
	return ELEM_COL["sang"] if _palette(elem, col) == "sang" else ELEM_COL.get(elem, Color.WHITE)


## Palette des volutes : l'atlas en a une par élément, l'arcane emprunte celle de l'ombre, le sang a la sienne.
static func _palette(elem: String, col: Color) -> String:
	if elem in ["ombre", "physique"] and col.r > 0.55 and maxf(col.g, col.b) < col.r * 0.5:
		return "sang"
	return elem if SpriteAtlas.ELEM.has(elem) else ("ombre" if elem == "arcane" else "physique")


static func _bright(c: Color) -> Color:
	return Color(c.r * 1.45, c.g * 1.45, c.b * 1.45)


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

## Secousse, recul et zoom ; les sorts des compagnons bougent à peine l'image.
func _shock_cam(trauma: float, side: float, w: float) -> void:
	_trauma = minf(1.0, maxf(_trauma, trauma))
	_kv += Vector3(side * 3.5, -5.5, 8.5) * w * _shake_k()
	_fv -= 34.0 * w * _shake_k()


## Force du voile de couleur : une teinte pâle grisaille l'image au lieu de l'éclairer, elle passe donc par la lumière.
func _veil(c: Color) -> float:
	return clampf(c.s * 2.4, 0.2, 1.0) * [0.0, 0.6, 1.0][level]


## Nuage de poussière de SpellFx, en volutes (boîte en coordonnées 3D).
func dust(p: Vector3, ext: Vector3, col: Color, amount: int) -> void:
	var cold := col.b > col.r
	for i in range(clampi(amount / 5, 4, 30)):
		var q := Vector2(p.x + ext.x * _rng.randf_range(-1.0, 1.0), -p.z + ext.z * _rng.randf_range(-1.0, 1.0))
		_puff(q, maxf(0.0, p.y - 0.2), Vector3(_rng.randf_range(-1.1, 1.1), _rng.randf_range(0.5, 1.8), _rng.randf_range(-0.6, 0.6)), _rng.randf_range(0.4, 0.85), _rng.randf_range(0.5, 0.95), 0.12 * _rng.randf(), 0.2,
			"givre" if cold else "physique", Color.WHITE if cold else Color(1.12, 0.95, 0.76))


## Coup au sol : tout ce qui se passe à l'impact, et l'arrêt sur image s'il touche quelqu'un.
func _strike(pos: Vector2, r: float, col: Color, w: float, elem: String, sid: String, mine: bool, gap: float = 1.0) -> void:
	_impact(pos, r, col, w, elem, gesture(sid), mine, sid in SIGNED)
	if mine:
		_want_hold = maxf(_want_hold, w)
		_hold_gap = gap


func _impact(pos: Vector2, r: float, col: Color, w: float, elem: String, how: Array, mine: bool, signed: bool) -> void:
	var cam := 1.0 if mine else 0.4
	_shock_cam((0.2 + 0.75 * w) * cam, clampf((pos.x - 4.5) / 4.5, -1.0, 1.0), w * cam)
	_flash_next = 0.34 * w * w * _veil(col)
	flash_col = col.lerp(Color.WHITE, 0.4)
	_boost = maxf(_boost, 0.9 * w)
	if _dim_left <= 0.0:
		_dim_to = 0.0
	if w >= 0.9 and level > 0 and _dim > 0.3:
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
	var style := str(how[0])
	var dir := (pos - Vector2(arena.sim.player().x, BattleSim.CASTER_Y)).normalized()
	if elem == "feu":
		_blast(pos, r, w, "feu", col)
	else:
		# Volutes de l'élément, teintées par le sort, dans la forme de son geste.
		var pal := _palette(elem, col)
		var tint := Color.WHITE if pal == "sang" else Color(1.15, 1.0, 0.8) if signed else (Color(1.15, 1.0, 0.8).lerp(_bright(col), 0.35) if pal == "physique" else Color.WHITE.lerp(_bright(col), 0.4))
		var np := (8 if signed else 6) + int((12.0 if signed else 9.0) * w)
		for i in range(np):
			var m := _throw(style, i, np, r, dir, int(how[1]))
			_puff(pos + (m[0] as Vector2), 0.0, m[1], r * _rng.randf_range(0.26, 0.46), _rng.randf_range(0.4, 0.65), float(m[2]), 0.12, pal, tint)
	# Poussière au ras du sol, puis éclats de l'élément.
	var n := 12 + int(22.0 * w)
	for i in range(n):
		var m := _throw(style, i, n, r, dir, int(how[1]))
		_spark(pos + (m[0] as Vector2) * 0.8, 0.08, (m[1] as Vector3) * 0.95, Color(0.5, 0.45, 0.42), _rng.randf_range(0.1, 0.2), _rng.randf_range(0.35, 0.6), 0.0, 5.0, float(m[2]))
	var hot := _hot(elem, col)
	if elem == "physique":
		hot = Color(1.25, 1.18, 1.0)
	for i in range(10 + int(26.0 * w)):
		var d := Vector2.from_angle(_rng.randf() * TAU)
		if style == "fan":
			d = dir.rotated(_rng.randf_range(-0.8, 0.8))
		_spark(pos + d * 0.2, 0.3, Vector3(d.x, 0.0, -d.y) * _rng.randf_range(1.2, 3.8) * (0.6 + w) + Vector3(0.0, _rng.randf_range(3.0, 7.0) * (0.6 + 0.5 * w), 0.0),
			hot.lerp(Color(col.r * 1.4, col.g * 1.4, col.b * 1.4), _rng.randf()), _rng.randf_range(0.06, 0.13), _rng.randf_range(0.5, 1.0), -14.0, 0.4)
	var fx := arena.spell_fx()
	if elem == "feu":
		fx.fire_blast(pos, r, col, w)
	if w >= 0.4:
		Snd.sfx("terre_boom", -9.0 + 7.0 * w, 0.62, 0.15)


## Une particule du souffle : [décalage au sol, vitesse, retard], selon la forme du geste.
func _throw(style: String, i: int, n: int, r: float, dir: Vector2, arms: int) -> Array:
	var a := TAU * (float(i) + _rng.randf() * 0.7) / float(n)
	var d := Vector2.from_angle(a)
	var sp := r * _rng.randf_range(2.6, 4.4)
	var up := _rng.randf_range(0.2, 1.0)
	match style:
		"fan": # dans l'élan du projectile
			d = dir.rotated(_rng.randf_range(-0.75, 0.75))
			return [d * r * 0.2, Vector3(d.x, 0.0, -d.y) * sp * 1.35 + Vector3(0.0, up * 1.6, 0.0), 0.0]
		"fountain": # gerbe vers le haut
			return [d * r * 0.3, Vector3(d.x, 0.0, -d.y) * sp * 0.4 + Vector3(0.0, _rng.randf_range(4.0, 9.0), 0.0), 0.0]
		"slash": # balafre en travers du coup
			var side := dir.orthogonal() * (2.0 * float(i) / float(maxi(1, n - 1)) - 1.0)
			return [side * r * 0.9 + dir * r * 0.3 * (1.0 - side.length_squared()), Vector3(side.x, 0.0, -side.y) * sp * 0.6 + Vector3(dir.x, 0.0, -dir.y) * 1.6 + Vector3(0.0, up, 0.0), 0.09 * float(i) / float(n)]
		"spiral": # tourbillon
			var t := d.orthogonal() * 0.9 + d * 0.45
			return [d * r * 0.55, Vector3(t.x, 0.0, -t.y) * sp * 1.1 + Vector3(0.0, up * 1.4, 0.0), 0.12 * float(i) / float(n)]
		"star": # branches nettes
			d = Vector2.from_angle(TAU * float(i % arms) / float(arms) + 0.3)
			return [d * r * 0.2, Vector3(d.x, 0.0, -d.y) * r * (1.6 + 4.2 * float(i / arms + 1) / float(n / arms + 1)) + Vector3(0.0, up * 0.6, 0.0), 0.0]
		"rise": # colonne qui monte du cercle
			return [d * r * 0.6, Vector3(d.x, 0.0, -d.y) * sp * 0.12 + Vector3(0.0, _rng.randf_range(3.0, 7.5), 0.0), 0.1 * _rng.randf()]
	return [d * r * 0.45, Vector3(d.x, 0.0, -d.y) * sp + Vector3(0.0, up, 0.0), 0.0]


## Colonne : le coup file jusqu'au fond de l'arène.
func _lane(e: Dictionary, col: Color, w: float, elem: String, mine: bool) -> void:
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	var half := maxf(0.3, float(e.get("w", 0.8)) * 0.5)
	_shock_cam((0.2 + 0.6 * w) * (1.0 if mine else 0.4), clampf((x - 4.5) / 4.5, -1.0, 1.0), w * (0.8 if mine else 0.3))
	_boost = maxf(_boost, 0.6 * w)
	_gust(Vector2(x, lerpf(y0, y1, 0.4)), 0.5 + 0.4 * w)
	if mine:
		_want_hold = maxf(_want_hold, w)
		_hold_gap = 1.0
	var pal := _palette(elem, col)
	var tint := Color.WHITE.lerp(_bright(col), 0.4 if pal != "sang" else 0.0)
	var hot := _hot(elem, col).lerp(_bright(col), 0.5)
	var n := 12 + int(18.0 * w)
	for i in range(n):
		var k := float(i) / float(n)
		var sd := -1.0 if i % 2 == 0 else 1.0
		var p := Vector2(x + sd * half * 0.7, lerpf(y0 + 0.4, y1, k))
		_spark(p, 0.1, Vector3(sd * _rng.randf_range(1.4, 4.0), _rng.randf_range(1.5, 4.5), -_rng.randf_range(0.5, 3.0)), hot, _rng.randf_range(0.07, 0.14), _rng.randf_range(0.4, 0.8), -12.0, 0.4, 0.16 * k)
		if i % 2 == 0:
			sd = -1.0 if i % 4 == 0 else 1.0
			_puff(Vector2(x + sd * half * 0.7, p.y), 0.0, Vector3(sd * _rng.randf_range(1.8, 4.2), _rng.randf_range(0.2, 1.2), -1.5), _rng.randf_range(0.4, 0.75) * (0.7 + 0.5 * w), _rng.randf_range(0.35, 0.6), 0.16 * k, 0.1, pal, tint)
	if w >= 0.4 and mine:
		Snd.sfx("terre_boom", -10.0 + 6.0 * w, 0.75, 0.2)


## Ricochets : une gerbe à chaque cible, l'une après l'autre, et la lumière vacille.
func _arcs(pts: Array, col: Color, w: float, elem: String, mine: bool) -> void:
	var hot := _hot(elem, col).lerp(_bright(col), 0.5)
	# L'arc lui-même : une ligne brisée, gaine colorée et cœur blanc, qui court de cible en cible.
	var total := 0.1
	for i in range(1, pts.size()):
		total += (pts[i] as Vector2).distance_to(pts[i - 1])
	var step := maxf(0.13, total / (45.0 + 35.0 * w))
	for i in range(1, pts.size()):
		var a0: Vector2 = pts[i - 1]
		var b0: Vector2 = pts[i]
		var n := maxi(2, int(a0.distance_to(b0) / step))
		var side := (b0 - a0).normalized().orthogonal()
		var from := 0.0
		var to := _rng.randf_range(-0.3, 0.3)
		for j in range(n):
			if j % 5 == 0:
				from = to
				to = _rng.randf_range(-0.32, 0.32) if j + 5 < n else 0.0
			var p := a0.lerp(b0, float(j) / float(n)) + side * lerpf(from, to, float(j % 5) / 5.0)
			var late := 0.045 * (float(i - 1) + float(j) / float(n))
			_spark(p, 0.55, Vector3.ZERO, hot, 0.2 + 0.1 * w, 0.2 + 0.1 * w, 0.0, 0.0, late)
			_spark(p, 0.56, Vector3.ZERO, Color(2.4, 2.4, 2.4), 0.1 + 0.06 * w, 0.14 + 0.08 * w, 0.0, 0.0, late)
	for i in range(1, pts.size()):
		arena.spell_fx()._flash(arena.w3(pts[i], 0.5), 1.1 + 1.2 * w, hot, 0.16 + 0.03 * float(i))
		for j in range(5 + int(5.0 * w)):
			var a := _rng.randf() * TAU
			_spark(pts[i], 0.35, Vector3(cos(a), 0.0, sin(a)) * _rng.randf_range(1.5, 4.0) + Vector3(0.0, _rng.randf_range(1.0, 4.5), 0.0), hot if j % 3 != 0 else Color(2.0, 2.0, 2.0), _rng.randf_range(0.05, 0.11), _rng.randf_range(0.25, 0.5), -11.0, 0.5, 0.045 * float(i - 1))
	_boost = maxf(_boost, 0.35 + 0.4 * w)
	_shock_cam((0.15 + 0.4 * w) * (1.0 if mine else 0.4), 0.0, 0.4 * w * (1.0 if mine else 0.3))
	if mine and w >= 0.6:
		_want_hold = maxf(_want_hold, w * 0.8)
		_hold_gap = 1.0


## Séisme : le grondement dure, la terre saute sur toute la largeur.
func _quake(e: Dictionary, col: Color, w: float, mine: bool) -> void:
	var y := (e["pos"] as Vector2).y
	var band := minf(float(e["band"]), 5.0)
	_shock_cam((0.5 + 0.5 * w) * (1.0 if mine else 0.4), 0.0, w * (1.0 if mine else 0.3))
	_rumble_left = maxf(_rumble_left, (0.5 + 0.8 * w) * (1.0 if mine else 0.3))
	_gust(Vector2(4.5, y), 0.9)
	for i in range(26 + int(34.0 * w)):
		var p := Vector2(_rng.randf_range(0.3, 8.7), y + _rng.randf_range(-band, band) * 0.8)
		var late := absf(p.x - 4.5) * 0.05
		_spark(p, 0.05, Vector3(_rng.randf_range(-0.8, 0.8), _rng.randf_range(2.5, 6.5) * (0.6 + 0.5 * w), 0.0), [Color(0.42, 0.36, 0.34), Color(0.28, 0.24, 0.26), _bright(col)][i % 3], _rng.randf_range(0.08, 0.2), _rng.randf_range(0.6, 1.1), -14.0, 0.3, late)
		if i % 4 == 0:
			_puff(p, 0.0, Vector3(_rng.randf_range(-1.0, 1.0), _rng.randf_range(0.6, 2.0), 0.0), _rng.randf_range(0.6, 1.1), _rng.randf_range(0.5, 0.8), late, 0.25, "physique", Color(1.0, 0.86, 0.7))
	if mine:
		_want_hold = maxf(_want_hold, w)
		_hold_gap = 1.0
	Snd.sfx("terre_boom", -8.0 + 6.0 * w, 0.5, 0.3)


## Mur qui sort de terre.
func _rise_wall(e: Dictionary, col: Color, w: float) -> void:
	var c: Vector2 = e["pos"]
	var hw := float(e["hw"])
	_shock_cam(0.42 + 0.3 * w, 0.0, 0.3)
	_kv += Vector3(0.0, 5.0, 3.0) * (0.4 + w) * _shake_k()
	_gust(c, 0.4)
	for i in range(34 + int(20.0 * w)):
		var p := c + Vector2(_rng.randf_range(-hw, hw), _rng.randf_range(-0.85, -0.4))
		_spark(p, 0.05, Vector3(_rng.randf_range(-2.2, 2.2), _rng.randf_range(2.5, 6.5), _rng.randf_range(0.0, 2.2)), Color(0.4, 0.35, 0.34) if i % 3 != 0 else _bright(col), _rng.randf_range(0.09, 0.22), _rng.randf_range(0.6, 1.0), -13.0, 0.3)
		if i % 2 == 0:
			_puff(p, 0.0, Vector3(signf(p.x - c.x) * _rng.randf_range(0.8, 3.2), _rng.randf_range(0.2, 1.2), _rng.randf_range(1.0, 3.0)), _rng.randf_range(0.55, 1.05), _rng.randf_range(0.5, 0.8), 0.1 * _rng.randf(), 0.1, "physique", Color(1.1, 0.95, 0.78))
	Snd.sfx("terre_hit", -6.0, 0.6, 0.2)


## Sort qui se pose sans frapper (piège, armée qui se lève) : le sol accuse le coup.
func _settle(pos: Vector2, r: float, w: float, col: Color) -> void:
	_shock_cam(0.12 + 0.35 * w, 0.0, 0.25 * w)
	_gust(pos, 0.2 + 0.4 * w)
	for i in range(8 + int(12.0 * w)):
		var d := Vector2.from_angle(TAU * (float(i) + _rng.randf()) / (8.0 + 12.0 * w))
		_spark(pos + d * r * 0.5, 0.06, Vector3(d.x, _rng.randf_range(0.1, 0.5), -d.y) * r * _rng.randf_range(1.4, 2.6), Color(0.46, 0.4, 0.4) if i % 3 != 0 else _bright(col), _rng.randf_range(0.08, 0.15), _rng.randf_range(0.35, 0.6), 0.0, 4.0)


## Points de lumière qui montent.
func _rising(pos: Vector2, r: float, col: Color, n: int) -> void:
	for i in range(n):
		_spark(pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()), 0.05, Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(1.6, 4.4), 0.0), _bright(col) if i % 3 != 0 else Color(1.9, 1.85, 1.7), _rng.randf_range(0.05, 0.11), _rng.randf_range(0.6, 1.2), 0.0, 1.2, 0.35 * _rng.randf())


## Âmes aspirées vers le centre.
func _implode(pos: Vector2, r: float, col: Color, w: float) -> void:
	_shock_cam(0.25 + 0.4 * w, 0.0, -0.5 * w)
	_boost = maxf(_boost, 0.5 * w)
	for i in range(18 + int(20.0 * w)):
		var d := Vector2.from_angle(_rng.randf() * TAU)
		_spark(pos + d * r * 1.3, _rng.randf_range(0.2, 1.4), Vector3(-d.x, 0.0, d.y) * r * 2.9, _bright(col), _rng.randf_range(0.08, 0.17), 0.45, 0.0, 0.0, 0.15 * _rng.randf())
	# Puis tout ce qui a été pris rejaillit.
	for i in range(14 + int(8.0 * w)):
		var d := Vector2.from_angle(TAU * (float(i) + _rng.randf() * 0.5) / (14.0 + 8.0 * w))
		_puff(pos + d * 0.2, 0.05, Vector3(d.x, 0.0, -d.y) * r * _rng.randf_range(2.6, 4.2) + Vector3(0.0, _rng.randf_range(0.5, 2.5), 0.0), _rng.randf_range(0.6, 1.1), _rng.randf_range(0.45, 0.7), 0.42, 0.0, _palette("ombre", col), Color.WHITE.lerp(_bright(col), 0.45))
	_later.append({"t": 0.42, "trauma": 0.45 + 0.35 * w, "kick": w, "boost": 0.7 * w})


## Miroir : un éclat de verre éclate entre chaque double et son modèle.
func _mirror(pos: Vector2, r: float, col: Color, w: float) -> void:
	_cheer(pos, col, w, [])
	_shock_cam(0.35 + 0.25 * w, 0.0, 0.45 * w)
	arena.spell_fx()._flash(arena.w3(pos, 0.8), r * 2.6, Color.WHITE.lerp(col, 0.3), 0.22)
	for i in range(44):
		var d := Vector2.from_angle(TAU * (float(i) + _rng.randf()) / 44.0)
		_spark(pos + d * r * _rng.randf_range(0.2, 1.0), 0.5, Vector3(d.x, 0.0, -d.y) * _rng.randf_range(1.5, 4.5) + Vector3(0.0, _rng.randf_range(1.5, 5.0), 0.0), Color(2.0, 2.1, 2.3) if i % 3 == 0 else _bright(col), _rng.randf_range(0.08, 0.18), _rng.randf_range(0.5, 0.9), -9.0, 0.6)


## La Barrière répond : étincelles sur toute sa longueur.
func _barrier_glow(col: Color, w: float) -> void:
	_boost = maxf(_boost, 0.2 + 0.25 * w)
	_kv += Vector3(0.0, 1.4, 0.0) * (0.4 + w) * _shake_k()
	var n := 46 + int(34.0 * w)
	for i in range(n):
		# Une vague de lumière part du héros et court vers les deux bords.
		var x := 0.2 + 8.6 * (float(i) + _rng.randf()) / float(n)
		_spark(Vector2(x, BattleSim.BARRIER_Y), 0.05, Vector3(0.0, _rng.randf_range(1.8, 4.6) * (0.8 + 0.5 * w), 0.0), _bright(col) if i % 3 != 0 else Color(2.0, 2.0, 1.9), _rng.randf_range(0.07, 0.17), _rng.randf_range(0.45, 0.85), 0.0, 1.4, absf(x - arena.sim.player().x) * 0.07)


## Renfort, frénésie : l'élan part du lanceur et soulève les invocations une à une.
func _cheer(from: Vector2, col: Color, w: float, pts: Array) -> void:
	_cheer_t = 0.0
	_cheer_pos = from
	_boost = maxf(_boost, 0.25 + 0.35 * w)
	_kv += Vector3(0.0, 2.2, 0.0) * (0.3 + w) * _shake_k()
	_trauma = maxf(_trauma, 0.15 + 0.2 * w)
	_gust(from, 0.3 + 0.3 * w)
	for i in range(mini(16, pts.size())):
		var p: Vector2 = pts[i]
		for j in range(3):
			_spark(p + Vector2(_rng.randf_range(-0.2, 0.2), 0.0), 0.05, Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(1.6, 3.6), 0.0), _bright(col), _rng.randf_range(0.05, 0.1), 0.55, 0.0, 1.5, p.distance_to(from) * 0.045)


## Zone durable : elle s'ouvre d'un coup, puis respire jusqu'à la fin.
func _open_zone(e: Dictionary, sp: Dictionary, col: Color, w: float, elem: String, mine: bool) -> void:
	_settle(e["pos"], float(e["r"]), w * (0.9 if mine else 0.4), col)
	_boost = maxf(_boost, 0.5 * w)
	if _zones.size() >= 6:
		_zones.remove_at(0)
	_zones.append({"pos": e["pos"], "r": float(e["r"]), "t": 0.0, "dur": float(e["dur"]), "col": col, "w": w, "elem": elem, "pull": float(sp.get("pull", 0.0)) > 0.0, "acc": 0.0})


func _update_zones(delta: float) -> void:
	for i in range(_zones.size() - 1, -1, -1):
		var z := _zones[i]
		z["t"] = float(z["t"]) + delta
		if float(z["t"]) >= float(z["dur"]):
			_zones.remove_at(i)
			continue
		# Une respiration : l'effet enfle et retombe.
		var breath := 0.55 + 0.45 * sin(float(z["t"]) * 3.4)
		z["acc"] = minf(6.0, float(z["acc"]) + delta * (9.0 + 15.0 * float(z["w"])) * breath)
		while float(z["acc"]) >= 1.0:
			z["acc"] = float(z["acc"]) - 1.0
			if _debris.size() < 130:
				_breathe(z)


## Brume : des volutes basses, tant que dure la zone (ou d'un coup, à l'impact).
func mist(pos: Vector2, r: float, col: Color, lasting: bool) -> void:
	if lasting and not _zones.is_empty():
		_zones.back()["mist"] = true
		return
	for i in range(12):
		_haze(pos, r, col, "ombre")


func _haze(pos: Vector2, r: float, col: Color, pal: String) -> void:
	var p := pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.9
	_puff(p, 0.0, Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(0.2, 0.9), 0.0), _rng.randf_range(0.45, 0.9), _rng.randf_range(0.7, 1.2), 0.1 * _rng.randf(), 0.3, pal, Color.WHITE.lerp(_bright(col), 0.75))


## Un souffle de zone, selon l'élément.
func _breathe(z: Dictionary) -> void:
	var r := float(z["r"])
	var d := Vector2.from_angle(_rng.randf() * TAU)
	var p := (z["pos"] as Vector2) + d * r * sqrt(_rng.randf())
	var col := _hot(str(z["elem"]), z["col"]).lerp(_bright(z["col"]), 0.6)
	var s := _rng.randf_range(0.05, 0.11)
	if bool(z["pull"]):
		var turn := d.orthogonal() * 1.1 - d * 1.2
		_spark((z["pos"] as Vector2) + d * r, _rng.randf_range(0.05, 0.5), Vector3(turn.x, 0.15, -turn.y) * r, col, s, 0.75, 0.0, 0.0)
		return
	if bool(z.get("mist", false)) and _rng.randf() < 0.6:
		_haze(z["pos"], r, z["col"], _palette(str(z["elem"]), z["col"]))
		return
	match str(z["elem"]):
		"feu":
			_puff(p, 0.0, Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(2.0, 3.8), 0.0), _rng.randf_range(0.22, 0.42), 0.45, 0.0, 0.16)
		"givre":
			_spark(p, _rng.randf_range(1.6, 2.6), Vector3(_rng.randf_range(-0.5, 0.5), -1.5, 0.0), col, s, 1.3, 0.0, 0.0)
		"foudre":
			for j in range(3):
				_spark(p, 0.1, Vector3(_rng.randf_range(-2.5, 2.5), _rng.randf_range(1.0, 4.0), _rng.randf_range(-2.0, 2.0)), col, s, 0.3, -10.0, 0.5)
			if _rng.randf() < 0.08:
				_boost = maxf(_boost, 0.25)
		"ombre", "arcane":
			_puff(p, 0.0, Vector3(_rng.randf_range(-0.3, 0.3), _rng.randf_range(0.8, 2.0), 0.0), _rng.randf_range(0.2, 0.38), 0.6, 0.0, 0.35, "ombre", Color.WHITE.lerp(_bright(z["col"]), 0.4))
		"nature":
			_spark(p, 0.1, Vector3(_rng.randf_range(-0.9, 0.9), _rng.randf_range(1.2, 2.4), 0.0), col, s * 1.2, 1.2, -2.0, 0.6)
		_:
			_spark(p, 0.05, Vector3(_rng.randf_range(-0.2, 0.2), _rng.randf_range(0.8, 2.0), 0.0), col, s, 1.0, 0.0, 0.5)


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
	if elem != "feu" or _fires.size() > 20:
		return
	for i in range(3 + int(6.0 * w)):
		_fires.append({"pos": pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.85, "t": -0.3 - 0.2 * _rng.randf(), "dur": _rng.randf_range(0.7, 1.2) + 1.7 * w, "acc": _rng.randf(), "s": _rng.randf_range(0.22, 0.4) * (0.8 + 0.6 * w)})


func _puff(pos: Vector2, y: float, v: Vector3, size: float, life: float, delay: float, heat: float = 0.0, pal: String = "feu", tint: Color = Color.WHITE) -> void:
	if _debris.size() >= MAX_DEBRIS:
		return # plafond partagé : au-delà, l'effet de base du sort suffit
	_debris.append({"p": Vector3(pos.x, y, -pos.y), "v": v, "c": tint, "pal": pal, "s": size, "age": -delay, "life": life, "g": 0.7, "drag": 5.0, "puff": heat, "roll": _rng.randi() % int(ROLL)})


## Traînée d'une boule en vol (SpellFx).
func trail(p: Vector3, size: float, pal: String) -> void:
	_puff(Vector2(p.x, -p.z) + Vector2(_rng.randf_range(-0.1, 0.1), _rng.randf_range(-0.1, 0.1)), p.y, Vector3(0.0, 0.4, 0.0), size * _rng.randf_range(0.7, 1.2), 0.26, 0.0, 0.2, pal)


## Roche en fusion : seulement quand SpellFx joue la chute générique (un sort signé dessine la sienne).
static func _rocky(o: Dictionary) -> bool:
	return bool(o.get("rock", false)) and bool((o["e"] as Dictionary).get("generic", false))


## Chute de la roche : même trajet que celle de SpellFx, qui porte la lumière et la traînée.
func _rock_at(o: Dictionary) -> Vector3:
	var to := o["pos"] as Vector2
	return arena.w3(to + Vector2(-2.4, 3.2), 9.5).lerp(arena.w3(to, 0.35), pow(clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0), 1.9))


## Le souffle couche la végétation autour de l'impact (shaders/foliage.gdshader).
func _gust(pos: Vector2, w: float) -> void:
	_gust_t = 0.0
	arena.foliage_param("blast", Vector4(pos.x, -pos.y, w * 0.9, 0.0))


func _freeze(w: float, gap: float) -> void:
	if level == 0 or (_hold_cd > 0.0 and w < 0.85) or w < HOLD_MIN or _holding:
		return
	_hold = lerpf(0.045, 0.11, clampf((w - 0.4) / 0.6, 0.0, 1.0)) * (1.0 if level == 2 else 0.6)
	_ramp_len = 0.22 if w >= 0.9 else 0.06
	_ramp = _ramp_len
	_hold_cd = gap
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
	if _react.has(u.id) and float(_react[u.id][2]) >= 0.0:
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
	if _born.has(u.id):
		# Sort de terre d'un élan, dépasse sa taille, se tasse.
		var bt := float(_born[u.id])
		any = true
		sy = maxf(0.03, 1.0 - exp(-8.0 * bt) * cos(bt * 17.0)) if bt > 0.0 else 0.03
		sx = 2.0 - sy if sy > 0.5 else 1.3
	if u.team == 1 and u.zone_slow > 0.0:
		any = true
		off.x += 0.014 * sin(_t * 31.0 + float(u.id) * 2.3)
	if _cheer_t < 1.0 and u.team == 0 and (u.buff_t > 0.0 or u.frenzy_t > 0.0):
		var ct := _cheer_t - u.pos.distance_to(_cheer_pos) * 0.045
		if ct > 0.0 and ct < 0.36:
			any = true
			lift += 0.32 * sin(PI * ct / 0.36)
			sy *= 1.0 + 0.18 * sin(TAU * ct / 0.36)
			sx *= 1.0 - 0.1 * sin(TAU * ct / 0.36)
	if u.shock_t > 0.0:
		# Électrocuté : raide et secoué de spasmes.
		any = true
		var spasm := maxf(0.0, sin(_t * 9.0 + float(u.id) * 2.1))
		off.x += (0.03 + 0.035 * spasm) * sin(_t * 83.0 + float(u.id) * 1.7)
		lift += 0.05 * spasm * absf(sin(_t * 41.0 + float(u.id)))
		sy *= 1.05 + 0.05 * spasm
		sx *= 0.96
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
	if u.eaten:
		return # avalé par l'Abomination
	if _corpses.size() >= MAX_CORPSES:
		_corpses.remove_at(0)
	var fr := arena.undead.frame(u) if arena.undead.draws(u) else SpriteAtlas.frame(u.sprite, u.element, 0)
	var h := SpriteAtlas.height_m(u.sprite) * u.scale
	if arena.undead.draws(u):
		h = arena.undead.height(u, fr) * u.scale
	var st := u.last_elem if ELEM_COL.has(u.last_elem) else "physique"
	if st == "ombre" and _t - _blood_t < 0.35:
		st = "sang" # tué par un sort de sang : il tombe et saigne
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
	_cheer_t += delta
	for id in _born.keys():
		_born[id] = float(_born[id]) + delta
		if float(_born[id]) > 0.7:
			_born.erase(id)
	_update_zones(delta)
	for i in range(_later.size() - 1, -1, -1):
		_later[i]["t"] = float(_later[i]["t"]) - delta
		if float(_later[i]["t"]) <= 0.0:
			_shock_cam(float(_later[i]["trauma"]), 0.0, float(_later[i]["kick"]))
			_boost = maxf(_boost, float(_later[i]["boost"]))
			_later.remove_at(i)
	if _dim_left > 0.0:
		_dim_left -= real
		if _dim_left <= 0.0:
			_dim_to = 0.0
			_boost = maxf(_boost, 0.8)
			_flash_next = maxf(_flash_next, 0.22 * _veil(flash_col))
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
	arena.spell_fx().sig.necro.update(delta)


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
	_rumble_left = maxf(0.0, _rumble_left - delta)
	_rumble = maxf(maxf(0.0, _rumble - delta * 2.0), minf(0.6, _rumble_left))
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
		if _rocky(o) and k < 1.0:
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
			if _omens.is_empty() and _dim_left <= 0.0:
				_dim_to = 0.0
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
		if _rocky(o) and n < cap:
			var s := lerpf(1.3, 2.7, clampf(float(o["t"]) / float(o["dur"]), 0.0, 1.0))
			n = _put(mm, n, SpriteAtlas.frame("roche")["uv"], _rock_at(o) - arena.cam.global_transform.basis.y * s * 0.5, s, Color(1.25, 1.2, 1.2), int(_t * 14.0))
	n = arena.spell_fx().sig.necro.draw(mm, n, cap)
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
