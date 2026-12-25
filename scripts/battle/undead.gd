class_name Undead
extends RefCounted
## Les morts-vivants du Nécromancien qui se battent à leur manière (« brain » dans data/units.json) :
## chevalier : avance lentement, grands coups d'épée qui blessent tout ce qui se tient devant lui ;
## liche : immobile, lance les sorts du grimoire de son maître, réduits de 60 % (MINI), et répare la Barrière ;
## archer : planté sur place, décoche de vraies flèches ;
## abomination : attrape un ennemi à distance avec sa langue, le ramène dans sa gueule et le mâche.
## « life » : durée d'invocation (0 : sans limite) ; « wake » : temps de leur entrée en scène, avant d'agir.
## Le rendu (UndeadView) lit Unit.act, act_t, act_n, aim et prey, et les évènements « undead ».

const TICK := BattleSim.TICK
const MINI := 0.4 ## la Liche : tout son sort à 40 % de celui du Nécromancien
const BOOK := ["chaine_ames", "ames_damnees", "abime", "grande_peste", "fin_des_temps", "pluie_os", "ossuaire_infini", "lances_os"]
const CAST_EVERY := 1.7
const CAST_REACH := 6.5
const MEND_FLY := 0.55 ## vol de l'âme qui répare la Barrière

const SWING_HIT := 0.26 ## la lame touche
const SWING_DUR := 0.7
const SWING_ARC := 1.4 ## demi-angle du coup (radians) : tout l'avant
const SWING_MULT := 1.7

const LASH_SPEED := 13.0
const REEL_SPEED := 6.5
const BITE_EVERY := 0.3
const BITES := 6
const BITE_MULT := 0.7
const BITE_HEAL := 0.025 ## PV rendus par bouchée, en part du maximum…
const MEAL_HEAL := 0.06 ## … et par proie avalée
const FIXED := ["boss", "tete", "banniere", "rune", "oeuf", "miroir"] ## la langue s'y colle sans les déplacer


static func born(u: Unit, d: Dictionary) -> void:
	u.brain = str(d.get("brain", ""))
	u.wake_t = float(d.get("wake", 0.0))
	u.life_t = float(d.get("life", 0.0))
	u.reach = float(d.get("reach", 0.0))
	u.mend = float(d.get("mend", 0.0))
	if u.brain == "archer":
		u.atk_cd = float(u.id % 4) * 0.17 # ils décochent l'un après l'autre


static func step(s: BattleSim) -> void:
	for e in s.enemies:
		e.held_t = maxf(0.0, e.held_t - TICK)
	for a in s.allies:
		if a.brain == "" or not a.alive:
			continue
		if a.wake_t > 0.0:
			a.wake_t -= TICK
			continue
		a.act_t += TICK
		match a.brain:
			"chevalier":
				_knight(s, a)
			"liche":
				_lich(s, a)
			"archer":
				_archer(s, a)
			"abomination":
				_maw(s, a)
	_fly(s)


static func _say(s: BattleSim, k: String, a: Unit, more: Dictionary = {}) -> void:
	var e := {"t": "undead", "k": k, "u": a, "pos": a.pos}
	e.merge(more, true)
	s._event(e)


static func _act(a: Unit, act: String) -> void:
	a.act = act
	a.act_t = 0.0
	a.act_done = false


## Un ennemi que l'on peut viser : en vie, pas déjà dans une gueule, pas en vol.
static func _fair(s: BattleSim, e: Unit) -> bool:
	return e.alive and e.held_t <= 0.0 and e.airborne_t <= 0.0 and not (s.traitor_broken and e == s.traitor_unit)


static func _nearest(s: BattleSim, a: Unit, reach: float) -> Unit:
	var best: Unit = null
	var bd := 1e9
	for e: Unit in s._query(s._grid_e, a.pos, reach + 1.2):
		var d := e.pos.distance_to(a.pos) - e.radius
		if d <= reach and d < bd and _fair(s, e) and not (e.role == "rune" and e.element != a.element):
			bd = d
			best = e
	return best


# ================================================================ Chevalier de la mort

## Ennemis à portée de lame, devant lui.
static func _ahead(s: BattleSim, a: Unit, dir: Vector2) -> Array:
	var out: Array = []
	for e: Unit in s._query(s._grid_e, a.pos, a.reach + 1.2):
		var to := e.pos - a.pos
		if to.length() - e.radius <= a.reach and _fair(s, e) and (to.length() < a.radius or absf(dir.angle_to(to)) <= SWING_ARC):
			out.append(e)
	return out


static func _knight(s: BattleSim, a: Unit) -> void:
	if a.act == "swing":
		if not a.act_done and a.act_t >= SWING_HIT:
			a.act_done = true
			var hit := _ahead(s, a, a.aim)
			for e: Unit in hit:
				s._hit(a, e, SWING_MULT)
				if e.alive and e.weight <= 3.0 and e.hold_y <= 0.0 and e.role not in FIXED:
					e.pos = Vector2(clampf(e.pos.x + a.aim.x * 0.22, 0.3, BattleSim.W - 0.3), minf(BattleSim.H - 0.6, e.pos.y + a.aim.y * 0.22))
			_say(s, "cleave", a, {"hits": hit, "aim": a.aim, "n": a.act_n})
		if a.act_t >= SWING_DUR:
			_act(a, "")
		return
	if a.atk_cd > 0.0:
		return
	var foes := _ahead(s, a, Vector2(0.0, 1.0))
	if foes.is_empty():
		return
	var mid := Vector2.ZERO
	for e: Unit in foes:
		mid += (e.pos - a.pos).normalized()
	a.aim = Vector2(clampf(mid.x / float(foes.size()), -0.8, 0.8), 1.0).normalized()
	a.atk_cd = a.atk_interval
	swing(s, a)


## Lance le geste ; « blow » faux quand le coup est déjà compté (Nexus, tours).
static func swing(s: BattleSim, a: Unit, blow: bool = true) -> void:
	a.act_n = (a.act_n + 1) % 3
	_act(a, "swing")
	a.act_done = not blow
	_say(s, "swing", a, {"aim": a.aim, "n": a.act_n})


# ================================================================ Liche

## Chaque seconde, une âme quitte la Liche, rejoint la Barrière et la répare.
static func _mend(s: BattleSim, a: Unit) -> void:
	if a.mend <= 0.0 or s.barrier_hp <= 0.0 or (s.barrier_hp >= s.barrier_max and a.mend_t < 1.0 - MEND_FLY):
		return
	var before := a.mend_t
	a.mend_t += TICK
	if before < 1.0 - MEND_FLY and a.mend_t >= 1.0 - MEND_FLY:
		a.mend_x = clampf(a.pos.x + s.rng.randf_range(-2.2, 2.2), 0.8, BattleSim.W - 0.8)
		_say(s, "mend", a, {"to": Vector2(a.mend_x, BattleSim.BARRIER_Y)})
	if a.mend_t >= 1.0:
		a.mend_t -= 1.0
		var got := minf(s.barrier_max - s.barrier_hp, a.mend * (1.0 + s._mod("heal_bonus")))
		s.barrier_hp += got
		var at := Vector2(a.mend_x, BattleSim.BARRIER_Y)
		_say(s, "mended", a, {"to": at})
		if got >= 0.5:
			s._event({"t": "text", "pos": at + Vector2(0.0, 0.7), "text": "+%d" % roundi(got), "color": "6FE39A"})


static func _lich(s: BattleSim, a: Unit) -> void:
	_mend(s, a)
	if a.act == "chant":
		if not a.act_done and a.act_t >= 0.42:
			a.act_done = true
			_mini_cast(s, a)
		if a.act_t >= 0.85:
			_act(a, "")
		return
	a.brew -= TICK
	if a.brew <= 0.0:
		var at := _cluster(s, a.pos)
		if at.x >= 0.0:
			a.brew = CAST_EVERY - 0.85
			a.aim = at
			_act(a, "chant")
			_say(s, "chant", a)
			return
	if a.act == "bolt":
		if a.act_t >= 0.3:
			_act(a, "")
		return
	if a.atk_cd <= 0.0:
		var t := _nearest(s, a, a.attack_range)
		if t != null:
			a.atk_cd = a.atk_interval
			_act(a, "bolt")
			_loose(s, a, t, "ame", 9.0)


## Là où les ennemis sont le plus serrés, à portée de la Liche ; x < 0 : personne.
static func _cluster(s: BattleSim, from: Vector2) -> Vector2:
	var best := Vector2(-1.0, -1.0)
	var top := 0.0
	for e: Unit in s._query(s._grid_e, from, CAST_REACH):
		if not _fair(s, e):
			continue
		var n := float(s._query(s._grid_e, e.pos, 1.2).size()) + (3.0 if e.elite or e.role == "boss" else 0.0) - 0.1 * e.pos.distance_to(from)
		if best.x < 0.0 or n > top:
			top = n
			best = e.pos
	return best


static func mini_spell(s: BattleSim, id: String) -> Dictionary:
	var sp: Dictionary = (s.spells_db[id] as Dictionary).duplicate(true)
	for k: String in ["damage", "radius", "dps", "dur", "spread", "pull", "barrier_heal", "knock", "stun", "weak", "wither", "blast"]:
		if sp.has(k):
			sp[k] = float(sp[k]) * MINI
	for k: String in ["barrier_cost", "rally", "spawn", "raise", "surge_gain", "impact_flash"]:
		sp.erase(k)
	sp["id"] = id
	return sp


static func _mini_cast(s: BattleSim, a: Unit) -> void:
	if a.owner_idx < 0 or a.owner_idx >= s.casters.size():
		return
	if a.book.is_empty():
		# Chaque sort passe une fois avant de revenir.
		a.book = BOOK.duplicate()
		for i in range(a.book.size() - 1, 0, -1):
			var j := s.rng.randi() % (i + 1)
			var w: Variant = a.book[i]
			a.book[i] = a.book[j]
			a.book[j] = w
	var id := str(a.book.pop_back())
	var again := _cluster(s, a.pos)
	var at := again if again.x >= 0.0 else a.aim
	var sp := mini_spell(s, id)
	sp["mini"] = {"n": s.next_id, "at": at}
	s.next_id += 1
	s._sid = id
	s._sid_owner = a.owner_idx
	s._mini = sp["mini"]
	s._apply_spell(s.casters[a.owner_idx], sp, at)
	s._sid = ""
	s._mini = {}
	_say(s, "release", a, {"at": at, "sid": ""})


# ================================================================ Archer

static func _archer(s: BattleSim, a: Unit) -> void:
	if a.act == "draw":
		if not a.act_done and a.act_t >= 0.34:
			a.act_done = true
			var t := a.prey if a.prey != null and _fair(s, a.prey) else _nearest(s, a, a.attack_range)
			a.prey = null
			if t != null:
				_loose(s, a, t, "fleche", 11.0)
		if a.act_t >= 0.52:
			_act(a, "")
		return
	if a.atk_cd > 0.0:
		return
	var foe := _mark(s, a)
	if foe != null:
		a.atk_cd = a.atk_interval * s.rng.randf_range(0.9, 1.1)
		a.prey = foe
		a.aim = (foe.pos - a.pos).normalized()
		_act(a, "draw")


## Le plus proche ennemi que les autres archers ne visent pas déjà.
static func _mark(s: BattleSim, a: Unit) -> Unit:
	var best: Unit = null
	var top := 1e9
	for e: Unit in s._query(s._grid_e, a.pos, a.attack_range + 1.2):
		var d := e.pos.distance_to(a.pos) - e.radius
		if d > a.attack_range or not _fair(s, e) or (e.role == "rune" and e.element != a.element):
			continue
		for b in s.bolts:
			if b["tgt"] == e:
				d += 1.6
		for o in s.allies:
			if o != a and o.prey == e and o.alive:
				d += 1.6
		if d < top:
			top = d
			best = e
	return best


# ---------------------------------------------------------------- projectiles

static func _loose(s: BattleSim, a: Unit, t: Unit, kind: String, speed: float) -> void:
	a.aim = (t.pos - a.pos).normalized()
	s.bolts.append({"src": a, "tgt": t, "pos": a.pos, "prev": a.pos, "from": a.pos, "to": t.pos, "v": speed, "kind": kind, "age": 0.0})
	_say(s, "loose", a, {"kind": kind})


static func _fly(s: BattleSim) -> void:
	for i in range(s.bolts.size() - 1, -1, -1):
		var b: Dictionary = s.bolts[i]
		var t: Unit = b["tgt"]
		var src: Unit = b["src"]
		b["age"] = float(b["age"]) + TICK
		b["prev"] = b["pos"]
		if not t.alive:
			# Sa cible est tombée : la plus proche du point visé prend la flèche.
			var other := s._nearest(s._grid_e, b["to"], 0.9)
			if other != null and _fair(s, other):
				t = other
				b["tgt"] = other
		if t.alive:
			b["to"] = t.pos
		var to: Vector2 = b["to"]
		b["pos"] = (b["pos"] as Vector2).move_toward(to, float(b["v"]) * TICK)
		if (b["pos"] as Vector2).distance_to(to) <= (t.radius if t.alive else 0.05) or float(b["age"]) > 2.0:
			if t.alive:
				s._hit(src, t)
			s._event({"t": "undead", "k": "hit", "u": t, "pos": b["pos"], "kind": b["kind"], "dir": (to - (b["from"] as Vector2)).normalized(), "on": t.alive})
			s.bolts.remove_at(i)


# ================================================================ Abomination

static func _hold(e: Unit) -> void:
	e.held_t = 0.12
	e.engaged = false
	e.atk_cd = maxf(e.atk_cd, 0.2)
	e.cast_cd = maxf(e.cast_cd, 0.2)


static func _maw(s: BattleSim, a: Unit) -> void:
	var p := a.prey
	match a.act:
		"lash":
			if p == null or not p.alive or p.held_t > 0.0:
				_let_go(a)
				return
			a.aim = p.pos
			if a.act_t * LASH_SPEED >= p.pos.distance_to(a.pos):
				if p.role in FIXED or p.hold_y > 0.0 or p.speed <= 0.0:
					_act(a, "suck")
				else:
					_act(a, "reel")
					_hold(p)
				_say(s, "latch", a, {"prey": p})
		"reel":
			if not p.alive:
				_let_go(a)
				return
			_hold(p)
			p.pos = p.pos.move_toward(a.pos, REEL_SPEED * TICK)
			a.aim = p.pos
			if p.pos.distance_to(a.pos) < 0.1:
				a.act_n = 0
				_act(a, "chew")
				_say(s, "gob", a, {"prey": p})
		"chew":
			if p.alive:
				_hold(p)
				p.pos = a.pos
				if a.act_t >= BITE_EVERY * float(a.act_n + 1):
					_bite(s, a, p)
			if not p.alive:
				_swallow(s, a, p)
			elif a.act_n >= BITES:
				# Trop coriace : elle le recrache devant elle.
				p.held_t = 0.0
				p.pos = Vector2(p.pos.x, minf(BattleSim.H - 0.6, p.pos.y + a.radius + p.radius + 0.15))
				_say(s, "spit", a, {"prey": p})
				_let_go(a)
		"suck":
			if not p.alive or p.airborne_t > 0.0 or p.pos.distance_to(a.pos) - p.radius > a.reach + 0.8:
				_let_go(a)
				return
			a.aim = p.pos
			if a.act_t >= BITE_EVERY * float(a.act_n + 1):
				_bite(s, a, p)
				if a.act_n >= 4:
					_let_go(a)
		"gulp":
			if a.act_t >= 0.5:
				_let_go(a)
		_:
			if a.atk_cd > 0.0:
				return
			var t := _tasty(s, a)
			if t != null:
				a.prey = t
				a.aim = t.pos
				a.act_n = 0
				_act(a, "lash")
				_say(s, "lash", a, {"prey": t})


## Sa proie : la première qui approche devant elle, à bout de langue ; à défaut, celle qui la touche.
static func _tasty(s: BattleSim, a: Unit) -> Unit:
	var best: Unit = null
	var bd := 1e9
	for e: Unit in s._query(s._grid_e, a.pos, a.reach + 1.2):
		var d := e.pos.distance_to(a.pos) - e.radius
		if d > 1.1 and d <= a.reach and d < bd and e.pos.y > a.pos.y - 0.4 and _fair(s, e) and not (e.role == "rune" and e.element != a.element):
			bd = d
			best = e
	return best if best != null else _nearest(s, a, a.reach)


static func _let_go(a: Unit) -> void:
	a.prey = null
	a.act_n = 0
	a.atk_cd = a.atk_interval
	_act(a, "")


static func _bite(s: BattleSim, a: Unit, p: Unit) -> void:
	a.act_n += 1
	p.eaten = a.act == "chew"
	s._hit(a, p, BITE_MULT)
	a.hp = minf(a.max_hp, a.hp + a.max_hp * BITE_HEAL)
	_say(s, "bite", a, {"prey": p, "n": a.act_n})
	if p.alive:
		p.eaten = false


static func _swallow(s: BattleSim, a: Unit, p: Unit) -> void:
	var gain := minf(a.max_hp - a.hp, a.max_hp * MEAL_HEAL)
	a.hp += gain
	if gain >= 1.0:
		s._event({"t": "text", "pos": a.pos + Vector2(0.0, 2.3), "text": "+%d" % int(gain), "color": "6FE39A"})
	_act(a, "gulp")
	_say(s, "gulp", a, {"prey": p})
