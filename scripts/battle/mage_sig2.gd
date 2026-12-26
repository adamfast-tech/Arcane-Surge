class_name MageSig2
extends MageSig
## Suite des sorts du Mage animés sur mesure : Foudre et Nature. Mêmes règles que MageSig.
## Images : MageArt2 ; décors de sol : shaders/spell_ground4.gdshader.

const ART4 := {"decharge": ["kite", "key"], "javelot_foudre": ["godarm", "keraunos"], "orage": ["raijin0", "raijin1", "taiko0", "taiko1"],
	"tempete": ["loong", "loongseg", "loongleg", "loongtail", "pearl"], "jugement_celeste": ["mjolnir"], "colere_ciel": ["tbird0", "tbird1"], "champ_statique": ["tesla"],
	"ronces": ["hedgeball0", "hedgeball1", "hedgeball2", "hedgeball3", "hedgehog", "briar"], "racines": ["mandrake0", "mandrake1", "rootclaw"], "nuee_lucioles": ["jar", "lid"],
	"epines": ["cactus0", "cactus1", "cactus2", "cactusflower"], "etreinte_foret": ["ent0", "ent1", "woodhand"], "seve_vitale": ["trunk", "canopy0", "canopy1", "canopy2", "canopy3"],
	"floraison_putride": ["arum0", "arum1", "arum2", "mush"], "marais": ["toad0", "toad1", "toad2", "lily0", "lily1", "reed"]}
const VOLT := [Color(2.5, 2.4, 1.9), Color(2.2, 1.7, 0.5), Color(0.6, 1.1, 2.3)]
const LEAF := [Color(1.25, 1.6, 0.4), Color(0.5, 0.95, 0.2), Color(0.28, 0.5, 0.14)]
const SPLASH := [Color(0.35, 0.8, 0.75), Color(0.9, 1.4, 1.3), Color(0.15, 0.4, 0.42)]
const YELLOW := Color("ffe27a")
const BLUE := Color("9fd8ff")
const GREEN := Color("a8e05a")
const UMBER := Color("8a6a4a")


func _prepare() -> void:
	super()
	_warm(ART4, 100)


# ================================================================ outils

func _h(x: float) -> float:
	return fposmod(sin(x) * 43758.5453, 1.0)


## Éclair en zigzag, redessiné 22 fois par seconde : halo coloré, cœur blanc.
func _zap(mm: MultiMesh, n: int, cap: int, a: Vector3, b: Vector3, size: float, key: float, glow: Color, t: float) -> int:
	if size < 0.02:
		return n
	var front := _cam().z
	var side := (b - a).cross(front).normalized() * minf(0.36, a.distance_to(b) * 0.14)
	var m := int(clampf(a.distance_to(b) / 0.5, 3.0, 16.0))
	var frame := floorf(t * 22.0) * 3.7 + key * 78.2
	var prev := a
	for i in range(1, m + 1):
		var q := a.lerp(b, float(i) / float(m))
		if i < m:
			q += side * (_h(float(i) * 12.99 + frame) * 2.0 - 1.0)
		var l := maxi(1, int(prev.distance_to(q) / (size * 0.95)))
		for j in range(l):
			var p := prev.lerp(q, float(j) / float(l))
			n = _dot(mm, n, cap, p, size * 2.1, glow)
			n = _dot(mm, n, cap, p + front * 0.14, size, Color(2.6, 2.6, 2.4))
		prev = q
	return n


## Ajoute un éclair de « a » à « b » à la scène ; _bolts le dessine et l'éteint.
func _bolt(s: Dictionary, a: Vector3, b: Vector3, dur: float = 0.32, size: float = 0.12) -> void:
	(s["bolts"] as Array).append([a, b, float(s["t"]), dur, size, _rng.randf() * 50.0])


func _bolts(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float, glow: Color = Color(1.5, 1.1, 0.25)) -> int:
	for c: Array in s["bolts"]:
		var k := (t - float(c[2])) / float(c[3])
		if k >= 0.0 and k < 1.0:
			n = _zap(mm, n, cap, c[0], c[1], float(c[4]) * (1.0 - k * k), float(c[5]), glow, t)
	return n


func _sky(p: Vector2) -> Vector3:
	return SpellSig.w3(p + Vector2(_r(-0.8, 0.8), 1.5), 8.0)


## Un impact de foudre au sol : figure de Lichtenberg, étincelles, éclat.
func _hit_bolt(p: Vector2, r: float, dur: float = 1.2) -> void:
	ground(100, p, Vector2.ONE * r * 2.0, dur, YELLOW, BLUE, _r(0.0, 9.0))
	_drops(p, 9, 6.0, VOLT, 0.12)
	fx._flash(SpellSig.w3(p, 0.5), 1.3 + r * 0.5, Color("fff8d0"), 0.1)
	_jolt(p, r, 0.8)


## Oriente un sprite dessiné vers la droite dans le sens de la marche, sans jamais le mettre sur le dos.
func _heading(n: Sprite3D, at: Vector3, a: float, k: Vector2 = Vector2.ONE) -> void:
	if n == null:
		return
	n.flip_h = cos(a) < 0.0
	_turn(n, at, a - PI if n.flip_h else a, k)


## Vrai une fois par temps, à partir de « first » et tous les « every ».
func _tick(s: Dictionary, t: float, first: float, every: float, until: float) -> bool:
	var k := int(floorf((t - first) / every))
	if t < first or t > until or k < int(s.get("tk", 0)):
		return false
	s["tk"] = k + 1
	return true


## Sol d'un sort de terrain : par-dessus la surface que le jeu dessine et qui prend ensuite le relais.
func _above(mi: MeshInstance3D) -> void:
	mi.position.y = 0.13
	(mi.material_override as ShaderMaterial).render_priority = 0


# ================================================================ Foudre

## Décharge : le cerf-volant de Franklin passe, le ciel le frappe, et la clé au bout du fil rend l'éclair aux ennemis.
func s_decharge(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = (e["pts"] as Array).slice(1)
	var mid := Vector2.ZERO
	for p: Vector2 in pts:
		mid += p / float(pts.size())
	_start("decharge", {"pos": mid, "r": 1.0}, 1.55, {"pts": pts, "kite": _blade("kite", 0.62, 1.6), "key": _blade("key", 0.95, 1.6), "bolts": [], "a": Vector3.ZERO, "b": Vector3.ZERO})
	Snd.sfx("sw_air", -2.0, 1.4, 0.05)
	return true


func _u_decharge(s: Dictionary, t: float, _delta: float) -> void:
	var pts: Array = s["pts"]
	var pos: Vector2 = s["pos"]
	var c := _cam()
	var out_ := maxf(0.0, t - 1.1)
	var in_ := pow(1.0 - minf(1.0, t / 0.12), 2.0)
	var sway := sin(t * 5.0)
	var kite := SpellSig.w3(pos + Vector2(0.4, 0.6), 2.0) + c.y * (1.6 + 3.0 * in_ + 9.0 * out_ * out_ * 4.0) + c.x * (0.35 * sway + 1.6 * in_ + 4.0 * out_)
	var key := SpellSig.w3((pts[0] as Vector2) + Vector2(0.0, 0.1), 1.25) + c.x * 0.16 * sin(t * 6.0 + 1.0) + c.y * (9.0 * out_ * out_ * 4.0) + c.x * 4.0 * out_
	s["a"] = kite
	s["b"] = key
	var shock := exp(-maxf(0.0, t - 0.08) * 9.0) if t > 0.08 else 0.0
	_turn(_held(s["kite"]), kite, -0.25 + 0.22 * sway + 0.12 * shock * sin(t * 90.0), Vector2.ONE * (1.0 + 0.25 * shock))
	_turn(_held(s["key"]), key, 0.35 * sin(t * 7.0), Vector2.ONE * (1.0 + 0.3 * shock))
	if _once(s, "sky", 0.07):
		_bolt(s, _sky(pos), kite, 0.35, 0.13)
		fx._flash(kite, 3.0, Color("fff8d0"), 0.12)
		fx.feel._shock_cam(0.3, 0.0, 0.25)
		Snd.sfx("foudre_boom", 0.0, 1.4, 0.05)
	for i in range(pts.size()):
		if _once(s, "hit%d" % i, 0.1 + 0.08 * float(i)):
			_bolt(s, key if i == 0 else SpellSig.w3(pts[i - 1], 0.6), SpellSig.w3(pts[i], 0.4), 0.45, 0.1)
			_hit_bolt(pts[i], 0.95)
			Snd.sfx("foudre_hit", -3.0, 1.1 + 0.15 * float(i), 0.05)
	for j in range(3): # la clé crépite encore
		if _once(s, "again%d" % j, 0.5 + 0.17 * float(j)):
			var p: Vector2 = pts[j % pts.size()]
			_bolt(s, key, SpellSig.w3(p, 0.4), 0.16, 0.07)
			_drops(p, 4, 4.0, VOLT, 0.1)


func _d_decharge(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var a: Vector3 = s["a"]
	var b: Vector3 = s["b"]
	var c := _cam()
	var live := t > 0.08 and t < 0.75
	n = _thread(mm, n, cap, a, b, 1.0, 0.25 * sin(t * 4.0) - 0.3, 0.075 if live else 0.05, Color(1.9, 1.5, 0.5) if live else Color(0.8, 0.75, 0.65), Color(2.5, 2.5, 2.3) if live else Color(0.8, 0.75, 0.65), t * 2.0)
	for i in range(16): # queue à nœuds de papier
		var u := float(i) / 15.0
		var p := a - c.y * (0.95 + 1.7 * u) + c.x * (0.3 * sin(t * 8.0 - u * 5.0) * u + 0.35 * u)
		n = _dot(mm, n, cap, p, 0.05, Color(0.8, 0.75, 0.65))
		if i % 4 == 3:
			var col := Color(1.2, 0.25, 0.3) if i % 8 == 3 else Color(1.4, 1.05, 0.3)
			n = _dot(mm, n, cap, p + c.x * 0.13, 0.16, col)
			n = _dot(mm, n, cap, p - c.x * 0.13, 0.16, col)
	return _bolts(mm, n, cap, s, t)


const ARC := Color("4f7dff")
const ARC2 := Color("cfeaff")
const PULSE := 0.6 ## le courant repasse dans toute la chaîne


## Éclair en chaîne : la décharge fouette le premier ennemi, l'enserre dans ses anneaux et saute au suivant.
## Tous restent reliés et figés ; le courant repasse dans la chaîne, puis elle claque et les lâche un à un.
func s_eclair_chaine(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = e["pts"]
	var who: Array = e.get("who", [])
	var nodes: Array = []
	for i in range(1, pts.size()):
		nodes.append({"u": who[i - 1] if i <= who.size() else null, "pos": pts[i], "hit": -1.0, "live": false, "cage": null})
	var leap := float(e.get("leap", 0.09))
	var run := leap * float(nodes.size() - 1)
	var s := _start("eclair_chaine", {"pos": pts[1], "r": 1.2}, run + float(e.get("hold", 2.5)) + 0.5, {"nodes": nodes, "links": [], "leap": leap, "run": run, "from": _tip(e)})
	_link(s, -1, 0, 0.5)
	fx._flash(s["from"], 1.8, ARC2, 0.14)
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = run + 0.7
	Snd.sfx("foudre_proj", 2.0, 1.1, 0.04)
	Snd.sfx("foudre_loop", -5.0, 1.15, 0.03)
	return true


## Milieu du corps d'un maillon ; -1 : le bâton du lanceur.
func _node_at(s: Dictionary, i: int) -> Vector3:
	if i < 0:
		return s["from"]
	var nd: Dictionary = s["nodes"][i]
	var u: Unit = nd["u"]
	if u != null and u.alive:
		nd["pos"] = u.pos
		return SpellSig.w3(u.pos, _tall(u) * 0.5)
	return SpellSig.w3(nd["pos"], 0.3)


func _tall(u: Unit) -> float:
	return maxf(0.6, SpriteAtlas.height_m(u.sprite) * u.scale)


func _link(s: Dictionary, a: int, b: int, dur: float) -> void:
	var l := _node_at(s, a).distance_to(_node_at(s, b))
	var mi := ground(112, Vector2.ZERO, Vector2(1.0, 2.4), dur, Color(ARC, _rng.randf()), ARC2, -1.0)
	var m := mi.material_override as ShaderMaterial
	m.render_priority = 0
	m.set_shader_parameter("size", Vector2(maxf(0.3, l), 2.4))
	(s["links"] as Array).append({"mi": mi, "m": m, "a": a, "b": b, "born": s["t"], "off": false})


## Éteint un décor en « left » s.
func _cut(m: ShaderMaterial, left: float) -> void:
	m.set_shader_parameter("dur", minf(float(m.get_shader_parameter("dur")), float(m.get_shader_parameter("t")) + left))


## Un ennemi lâche la chaîne (mort ou libéré) : ses liens claquent.
func _drop_node(s: Dictionary, i: int) -> void:
	var nd: Dictionary = s["nodes"][i]
	nd["live"] = false
	if is_instance_valid(nd["cage"]):
		_cut((nd["cage"] as MeshInstance3D).material_override as ShaderMaterial, 0.22)
	for l: Dictionary in s["links"]:
		if not bool(l["off"]) and (int(l["a"]) == i or int(l["b"]) == i):
			l["off"] = true
			if is_instance_valid(l["mi"]):
				_cut(l["m"], 0.18)


## Relie entre eux les ennemis encore pris, par-dessus ceux qui sont tombés.
func _knit(s: Dictionary) -> void:
	var prev := -1
	var nodes: Array = s["nodes"]
	for i in range(nodes.size()):
		if not bool(nodes[i]["live"]):
			continue
		if prev >= 0 and not (s["links"] as Array).any(func(l: Dictionary) -> bool: return not bool(l["off"]) and int(l["a"]) == prev and int(l["b"]) == i):
			_link(s, prev, i, float(s["dur"]) - float(s["t"]))
		prev = i


func _grab(s: Dictionary, i: int, t: float) -> void:
	var nd: Dictionary = s["nodes"][i]
	var u: Unit = nd["u"]
	var at := _node_at(s, i)
	var held := u != null and u.alive and u.shock_t > 0.0
	var tall := _tall(u) if u != null else 0.8
	var left := float(s["dur"]) - t
	nd["hit"] = t
	nd["live"] = held
	nd["cage"] = _panel(113, at + _cam().z * 0.3, Vector2(tall * 1.05 + 1.3, tall + 1.2), left if held else 0.45, Color(ARC, _rng.randf()), ARC2, 0.0)
	((nd["cage"] as MeshInstance3D).material_override as ShaderMaterial).render_priority = 3
	ground(100, nd["pos"], Vector2.ONE * 1.8, 0.9, ARC, ARC2, _r(0.0, 9.0))
	_drops(nd["pos"], 12, 6.0, [VOLT[0], VOLT[2], Color(1.2, 1.8, 2.6)], 0.12)
	fx._flash(at, 1.3, ARC2, 0.08)
	if i % 2 == 0:
		fx._light(at, ARC2, 3.0, 1.5, left if held else 0.4, 0.5)
	fx.feel._shock_cam(0.3 if i > 0 else 0.5, 0.25 if i % 2 == 0 else -0.25, 0.25)
	Snd.sfx("foudre_hit", 0.0, 0.85 + 0.09 * float(i), 0.03)
	if not held:
		for l: Dictionary in s["links"]:
			if int(l["b"]) == i and int(l["a"]) >= 0:
				l["off"] = true
				_cut(l["m"], 0.4)
	if i + 1 < (s["nodes"] as Array).size():
		_link(s, i, i + 1, float(s["dur"]) - t)


func _u_eclair_chaine(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var nodes: Array = s["nodes"]
	var leap := float(s["leap"])
	var last_hit := true
	# Le courant repasse d'un bout à l'autre : un renflement court le long des liens, chaque ennemi sursaute à son passage.
	var beat := fposmod(t - float(s["run"]) - 0.25, PULSE) / 0.08 if t > float(s["run"]) + 0.25 else -9.0
	var turn := int((t - float(s["run"]) - 0.25) / PULSE)
	var rank := 0
	for i in range(nodes.size()):
		var nd: Dictionary = nodes[i]
		var u: Unit = nd["u"]
		if float(nd["hit"]) < 0.0:
			var due := leap * float(i)
			if (t >= due - 0.02 and (u == null or not u.alive or u.shock_t > 0.0)) or t >= due + 0.08:
				_grab(s, i, t)
			else:
				last_hit = false
			continue
		if not bool(nd["live"]):
			continue
		if u == null or not u.alive or u.shock_t <= 0.0: # il lâche : la chaîne claque
			_drop_node(s, i)
			s["knit"] = true
			var free := u != null and u.alive
			sig.line("rays", {"pos": nd["pos"], "r": 1.1, "n": 7, "dur": 0.2, "color": ARC2})
			_drops(nd["pos"], 14, 6.5, [VOLT[0], VOLT[2], Color(1.2, 1.8, 2.6)], 0.12)
			fx._flash(_node_at(s, i), 1.6, ARC2, 0.1)
			for j in range(3):
				f._puff((nd["pos"] as Vector2) + Vector2(_r(-0.25, 0.25), 0.0), 0.5, Vector3(_r(-0.3, 0.3), _r(0.9, 1.5), 0.0), _r(0.4, 0.6), _r(0.6, 0.9), 0.05 * float(j), 0.05, "physique", Color(0.45, 0.45, 0.55))
			Snd.sfx("foudre_hit", -4.0 if free else -2.0, 1.25 + 0.06 * float(i), 0.05)
			continue
		var pass_ := beat - float(rank)
		rank += 1
		var glow := exp(-pass_ * 0.55) if pass_ >= 0.0 else 0.0
		if is_instance_valid(nd["cage"]):
			var cage := nd["cage"] as MeshInstance3D
			_aim(cage, _node_at(s, i) + _cam().z * 0.3, 1.0)
			(cage.material_override as ShaderMaterial).set_shader_parameter("power", glow)
		if pass_ >= 0.0 and _once(s, "jerk%d_%d" % [turn, i], 0.0):
			f._react[u.id] = [Vector2(_r(-1.0, 1.0), 0.3), 0.55, 0.0, false]
			_drops(nd["pos"], 5, 4.5, [VOLT[0], Color(1.2, 1.8, 2.6)], 0.1)
			if rank == 1:
				Snd.sfx("sw_spark", -4.0, _r(0.9, 1.1), 0.05)
		if _rng.randf() < 0.16: # étincelles qui tombent du corps
			f._spark((nd["pos"] as Vector2) + Vector2(_r(-0.3, 0.3), 0.0), _tall(u) * _r(0.4, 1.0), Vector3(_r(-1.5, 1.5), _r(0.0, 1.5), 0.0), VOLT[2] if _rng.randf() < 0.5 else VOLT[0], _r(0.07, 0.12), 0.5, -9.0, 0.2)
	if (last_hit and _once(s, "first_knit", float(s["run"]) + 0.4)) or bool(s.get("knit", false)):
		s["knit"] = false
		_knit(s)
	var order := {}
	for i in range(nodes.size()):
		if bool(nodes[i]["live"]):
			order[i] = order.size()
	for l: Dictionary in s["links"]:
		if not is_instance_valid(l["mi"]):
			continue
		var a := _node_at(s, int(l["a"]))
		var b := _node_at(s, int(l["b"]))
		var len_ := maxf(0.3, a.distance_to(b))
		var x := (b - a) / len_
		var y := _cam().z.cross(x).normalized()
		(l["mi"] as MeshInstance3D).global_transform = Transform3D(Basis(x * len_, x.cross(y), -y), (a + b) * 0.5 - _cam().z * 0.12) # derrière les corps
		var m: ShaderMaterial = l["m"]
		m.set_shader_parameter("size", Vector2(len_, 2.4))
		var k := beat - float(order[l["a"]]) if order.has(l["a"]) and order.has(l["b"]) else -1.0
		m.set_shader_parameter("power", k if k >= 0.0 and k <= 1.0 else -1.0)


## Javelot de foudre : le bras de marbre d'un dieu sort de terre, brandit la foudre antique et la lance dans la colonne.
func s_javelot_foudre(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var sd := 1.0 if x < 6.0 else -1.0
	_start("javelot_foudre", {"pos": Vector2(x, float(e["y0"])), "r": float(e["w"])}, 1.9, {"y1": minf(float(e["y1"]), BattleSim.H - 0.5), "sd": sd, "bolts": [],
		"arm": _blade("godarm", 0.56, 1.9, Vector2(0.0, 48.0)), "spear": _blade("keraunos", 0.56, 1.9)})
	Snd.sfx("rubble", -5.0, 1.4, 0.05)
	return true


const THROW := 0.2
const FLIGHT := 0.18


func _u_javelot_foudre(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var y1 := float(s["y1"])
	var sd := float(s["sd"])
	var c := _cam()
	var swing := smoothstep(THROW - 0.08, THROW, t)
	var tilt := sd * lerpf(-0.5 - 0.15 * minf(1.0, t / 0.1), 0.42, swing) * (1.0 - 0.7 * smoothstep(0.35, 0.8, t))
	var sink := smoothstep(1.0, 1.3, t)
	var foot := SpellSig.w3(pos + Vector2(sd * 1.0, 0.25), -0.05)
	_turn(_held(s["arm"]), foot, tilt, Vector2(1.0, _pop(t, 17.0) * (1.0 - sink)))
	var spear := _held(s["spear"])
	if t < THROW:
		var hand := foot + (c.y * cos(tilt) - c.x * sin(tilt)) * 80.0 * 0.56 * SpellFx.TEXEL * minf(1.0, _pop(t, 17.0))
		_turn(spear, hand + c.z * 0.05, tilt * 0.5 + 0.06 * sin(t * 90.0), Vector2.ONE * minf(1.0, t * 14.0))
		for i in range(2):
			f._spark(Vector2(hand.x, -hand.z), hand.y, Vector3(_r(-4.0, 4.0), _r(-2.0, 4.0), 0.0), VOLT[i], _r(0.08, 0.15), 0.25, -6.0, 0.2)
	else:
		var k := (t - THROW) / FLIGHT
		if spear != null and k >= 1.0:
			spear.visible = false
		elif k < 1.0:
			var y := lerpf(pos.y + 1.5, y1, k)
			_lay(spear, SpellSig.w3(Vector2(pos.x, y), 0.95), Vector2(0.0, 1.0), Vector2(1.5, 1.7))
			for i in range(4):
				f._spark(Vector2(pos.x + _r(-0.5, 0.5), y - _r(0.0, 2.0)), _r(0.2, 1.3), Vector3(_r(-5.0, 5.0), _r(0.0, 4.0), 0.0), VOLT[i % 3], _r(0.1, 0.18), 0.35, -8.0, 0.2)
	if _once(s, "rise", 0.0):
		_ring_puffs(pos + Vector2(sd * 1.0, 0.25), 0.3, 8, "physique", 0.6, 2.4)
	if _once(s, "throw", THROW):
		ground(101, Vector2(pos.x, (pos.y + y1) * 0.5), Vector2(float(s["r"]) * 2.3, y1 - pos.y), 1.7, YELLOW, BLUE, FLIGHT)
		_bolt(s, SpellSig.w3(pos + Vector2(0.0, 0.5), 0.9), SpellSig.w3(Vector2(pos.x, y1), 0.9), 0.5, 0.15)
		f._shock_cam(0.6, 0.0, 0.8)
		f._flash_next = 0.22 * f._veil(Color("fff3b0"))
		Snd.sfx("foudre_proj", 3.0, 0.8, 0.05)
		Snd.sfx("thunder", 0.0, 1.3, 0.05)
	for i in range(5): # la foudre claque de part et d'autre
		var y := lerpf(pos.y + 2.0, y1 - 0.8, float(i) / 4.0)
		if _once(s, "side%d" % i, THROW + FLIGHT * float(i) / 4.0):
			var p := Vector2(pos.x, y)
			for q: float in [-1.0, 1.0]:
				_bolt(s, SpellSig.w3(p, 0.8), SpellSig.w3(p + Vector2(q * _r(1.0, 1.7), _r(-0.7, 0.7)), 0.1), 0.3, 0.08)
			_drops(p, 9, 6.0, VOLT, 0.14)
			_jolt(p, 1.3, 0.9)
	if _once(s, "end", THROW + FLIGHT):
		_slam(Vector2(pos.x, y1 - 1.0), 1.7, 0.8, YELLOW, "foudre", VOLT)
		Snd.sfx("foudre_boom", 3.0, 0.8, 0.05)


func _d_javelot_foudre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	return _bolts(mm, n, cap, s, t)


## Orage : Raijin, le démon du tonnerre, trône sur son nuage au milieu de six tambours ; chaque coup de baguette fait tomber la foudre.
func s_orage(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var drums: Array = []
		for i in range(6):
			drums.append(_blade("taiko0", 0.5, 3.4))
		_start("orage", {"pos": e["pos"], "r": 2.2}, 3.4, {"oni": _blade("raijin0", 0.5, 3.4), "drums": drums, "lit": [-9.0, -9.0, -9.0, -9.0, -9.0, -9.0], "shots": 0, "bolts": [], "last": 9.0})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = 2.4
		Snd.sfx("thunder_far", 2.0, 0.9, 0.05)
		return false
	var s := _last("orage")
	if s.is_empty():
		return false
	if ph == "bolt":
		var i := int(s["shots"])
		s["shots"] = i + 1
		s["lit"][i % 6] = s["t"]
		s["beat"] = s["t"]
		fx._flash(_drum_at(s, i % 6), 1.4, Color("fff8d0"), 0.1)
		sig.line("mark", {"pos": e["to"], "r": float(e.get("r", 0.9)), "dur": float(e["dur"]), "color": YELLOW})
		fx.feel._shock_cam(0.16, 0.0, 0.16)
		Snd.sfx("forge_strike", -4.0, 0.42 + 0.03 * float(i % 3), 0.02)
		return true
	if ph != "explosion":
		return false
	var hits := int(s.get("hits", 0))
	s["hits"] = hits + 1
	s["last"] = s["t"]
	var p: Vector2 = e["pos"]
	_bolt(s, _drum_at(s, hits % 6), SpellSig.w3(p, 0.1), 0.36, 0.15)
	_hit_bolt(p, float(e["r"]) * 1.35, 1.5)
	fx.feel._shock_cam(0.5, 0.0, 0.45)
	fx.feel._flash_next = 0.12 * fx.feel._veil(Color("fff3b0"))
	_ring_puffs(p, 0.2, 7, "foudre", 0.7, 3.4)
	Snd.sfx("foudre_boom", 1.0, 0.8 + 0.06 * float(hits % 6), 0.03)
	return true


func _oni_at(s: Dictionary) -> Vector3:
	var c := _cam()
	return SpellSig.w3((s["pos"] as Vector2) + Vector2(0.0, 1.7), 1.2) + c.y * (1.5 + 0.08 * sin(float(s["t"]) * 3.0)) + c.z * 0.3


func _drum_at(s: Dictionary, i: int) -> Vector3:
	var c := _cam()
	var a := PI * (1.04 - 1.08 * float(i) / 5.0)
	return _oni_at(s) + c.y * 0.1 - c.z * 0.1 + (c.x * cos(a) * 1.95 + c.y * sin(a) * 1.55)


func _u_orage(s: Dictionary, t: float, _delta: float) -> void:
	var out_ := 1.0 - smoothstep(float(s["last"]) + 0.55, float(s["last"]) + 0.85, t)
	if int(s["shots"]) > int(s.get("hits", 0)):
		out_ = 1.0
	var beat := t - float(s.get("beat", -9.0))
	var oni := _held(s["oni"])
	if oni != null:
		oni.texture = NecroArt.get_tex("raijin1" if beat < 0.13 else "raijin0")
	_turn(oni, _oni_at(s) - _cam().y * 0.12 * exp(-beat * 14.0), 0.0, Vector2(1.0 + 0.1 * exp(-beat * 14.0), 1.0 - 0.08 * exp(-beat * 14.0)) * _pop(t, 11.0) * out_)
	for i in range(6):
		var k := t - float(s["lit"][i])
		var n := _held(s["drums"][i])
		if n != null:
			n.texture = NecroArt.get_tex("taiko1" if k < 0.5 else "taiko0")
		_turn(n, _drum_at(s, i), 0.05 * sin(t * 4.0 + float(i)), Vector2.ONE * _pop(t - 0.04 * float(i), 14.0) * (1.0 + 0.4 * exp(-k * 9.0) * float(k >= 0.0)) * out_)


func _d_orage(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if int(s["shots"]) > int(s.get("hits", 0)): # courant d'un tambour à l'autre
		var i := int(t * 12.0) % 5
		n = _zap(mm, n, cap, _drum_at(s, i), _drum_at(s, i + 1), 0.05, float(i), Color(0.4, 0.8, 1.8), t)
	return _bolts(mm, n, cap, s, t)


## Tempête : un dragon d'orage descend des nuages et tourne au-dessus de la zone ; sa perle foudroie les ennemis à chaque seconde.
func s_tempete(ph: String, e: Dictionary) -> bool:
	if ph != "storm":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	ground(103, e["pos"], Vector2.ONE * r * 2.25, dur + 0.3, YELLOW, BLUE)
	var body: Array = []
	for i in range(17):
		body.append(_blade("loongtail" if i == 16 else "loongseg", 0.62 * (1.0 - 0.45 * pow(float(i) / 16.0, 2.0)), dur + 0.3))
	var legs: Array = []
	for i in range(4):
		legs.append(_blade("loongleg", 0.55, dur + 0.3, Vector2(0.0, -14.0)))
	var s := {"pos": e["pos"], "r": r, "end": dur}
	var path := PackedVector3Array() # tout le trajet du dragon, calculé une fois au lancer
	for i in range(int((dur + 3.4) / 0.015)):
		path.append(_coil(s, float(i) * 0.015 - 3.0))
	var rain: Array = []
	for i in range(64):
		var a := float(i) * 2.399
		rain.append([(e["pos"] as Vector2) + Vector2(cos(a), sin(a)) * r * sqrt((float(i) + 0.5) / 64.0), _h(float(i) * 3.1)])
	_start("tempete", e, dur + 0.3, {"end": dur, "path": path, "rain": rain, "head": _blade("loong", 0.64, dur + 0.3), "body": body, "legs": legs, "pearl": _blade("pearl", 1.0, dur + 0.3), "bolts": []})
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = dur
	Snd.sfx("tempete_cast", 2.0, 0.8, 0.05)
	Snd.sfx("roar_dragon", 0.0, 0.9, 0.05)
	return true


func _coil(s: Dictionary, u: float) -> Vector3:
	var a := 1.2 + u * 2.25
	var r := float(s["r"])
	var up := pow(clampf(1.0 - u / 0.8, 0.0, 1.0), 2.0) * 6.0 + pow(maxf(0.0, u - float(s["end"]) + 0.55) / 0.55, 2.0) * 5.0
	return SpellSig.w3((s["pos"] as Vector2) + Vector2(cos(a), sin(a)) * r * (0.92 + 0.08 * sin(u * 1.3)), 1.5 + 0.5 * sin(u * 2.7) + up)


func _u_tempete(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var path: PackedVector3Array = s["path"]
	var u := clampi(int((t + 3.0) / 0.015), 4, path.size() - 5)
	var last := path[u].lerp(path[u + 1], clampf((t + 3.0) / 0.015 - float(u), 0.0, 1.0))
	_heading(_held(s["head"]), last, _screen_angle(path[u - 3], path[u + 3]))
	for i in range(17):
		var p := last
		var gap := (0.8 if i == 0 else 0.62) * (1.0 - 0.4 * pow(float(i) / 16.0, 2.0)) # anneaux à distance constante
		while u > 4 and p.distance_to(last) < gap:
			u -= 1
			p = path[u]
		p = last + (p - last).limit_length(gap)
		last = p
		var a := _screen_angle(path[u - 3], path[u + 3])
		_heading(_held(s["body"][i]), p - _cam().z * 0.02 * float(i), a)
		if i in [2, 3, 10, 11]:
			_heading(_held(s["legs"][[2, 3, 10, 11].find(i)]), p + _cam().z * 0.05 * (1.0 if i % 2 == 0 else -1.0), a + 0.35 * sin(t * 9.0 + float(i)))
	var pearl := SpellSig.w3(pos, 0.6) + _cam().y * 2.6
	var pulse := exp(-fposmod(t - 0.8, 1.0) * 6.0) if t > 0.8 else 0.0
	_turn(_held(s["pearl"]), pearl + _cam().y * 0.1 * sin(t * 4.0), 0.0, Vector2.ONE * _pop(t - 0.3, 10.0) * (1.0 + 0.8 * pulse) * (1.0 - smoothstep(float(s["end"]) - 0.3, float(s["end"]), t)))
	if _tick(s, t, 0.8, 0.5, float(s["end"]) - 0.35):
		var strong := int(s["tk"]) % 2 == 1
		var prey := _caught(pos, r, 9)
		for i in range(3 if strong else 1):
			var p := pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.9
			if not prey.is_empty():
				p = prey[_rng.randi() % prey.size()][1]
			_bolt(s, pearl, SpellSig.w3(p, 0.2), 0.34, 0.13 if strong else 0.09)
			_hit_bolt(p, 1.1)
		f._shock_cam(0.45 if strong else 0.2, _r(-0.3, 0.3), 0.35)
		fx._flash(pearl, 2.6, Color("e8f6ff"), 0.14)
		if strong:
			f._flash_next = 0.13 * f._veil(BLUE)
			f._gust(pos, 0.7)
			_jolt(pos, r, 0.5)
		Snd.sfx("tempete_hit" if not strong else "thunder", -2.0, _r(0.9, 1.15), 0.05)
	if _once(s, "end", float(s["end"]) - 0.3):
		Snd.sfx("roar_dragon", 0.0, 1.15, 0.05)


func _d_tempete(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t < float(s["end"]) - 0.2: # pluie oblique
		for c: Array in s["rain"]:
			var k := fposmod(t * 2.6 + float(c[1]), 1.0)
			var p := (c[0] as Vector2) + Vector2(1.1 * (1.0 - k), 0.0)
			for j in range(2):
				n = _dot(mm, n, cap, SpellSig.w3(p + Vector2(0.05 * float(j), 0.0), 4.4 * (1.0 - k) + 0.17 * float(j)), 0.055, Color(0.75, 0.95, 1.4))
	return _bolts(mm, n, cap, s, t, Color(0.5, 0.9, 1.9))


## Jugement céleste : le marteau du tonnerre tombe du ciel, ricoche d'ennemi en ennemi, puis revient dans la main du lanceur.
const RICOCHET := 0.085


func s_jugement_celeste(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = (e["pts"] as Array).slice(1)
	var run := 0.12 + RICOCHET * float(pts.size() - 1)
	_start("jugement_celeste", {"pos": pts[0], "r": 1.6}, run + 0.95, {"pts": pts, "run": run, "home": _tip(e), "hammer": _blade("mjolnir", 0.62, run + 0.5), "bolts": []})
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = run + 0.3
	Snd.sfx("sw_air", 2.0, 0.6, 0.05)
	return true


func _u_jugement_celeste(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pts: Array = s["pts"]
	var run := float(s["run"])
	var hammer := _held(s["hammer"])
	var at := Vector3.ZERO
	if t < 0.12:
		at = SpellSig.w3((pts[0] as Vector2) + Vector2(1.2, 1.5) * (1.0 - t / 0.12), 0.6 + 8.0 * (1.0 - t / 0.12))
	elif t < run:
		var i := mini(int((t - 0.12) / RICOCHET), pts.size() - 2)
		var k := (t - 0.12) / RICOCHET - float(i)
		at = SpellSig.w3((pts[i] as Vector2).lerp(pts[i + 1], k), 0.6 + 0.55 * sin(k * PI))
	else:
		var k := minf(1.0, (t - run) / 0.3)
		at = SpellSig.w3(pts[-1], 0.6).lerp(s["home"], k) + Vector3(0.0, 1.8 * sin(k * PI), 0.0)
	if hammer != null:
		_turn(hammer, at + _cam().z * 0.2, -t * 27.0, Vector2.ONE * (1.25 if t < run else lerpf(1.25, 0.6, minf(1.0, (t - run) / 0.3))))
		hammer.visible = t < run + 0.3
	for i in range(2):
		f._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-3.0, 3.0), _r(-1.0, 3.0), 0.0), VOLT[i], _r(0.1, 0.18), 0.35, -5.0, 0.3)
	for i in range(pts.size()):
		if _once(s, "blow%d" % i, 0.12 + RICOCHET * float(i)):
			var p: Vector2 = pts[i]
			_bolt(s, _sky(p), SpellSig.w3(p, 0.2), 0.34, 0.15 if i == 0 else 0.1)
			if i > 0:
				_bolt(s, SpellSig.w3(pts[i - 1], 0.6), SpellSig.w3(p, 0.6), 0.5, 0.08)
			_hit_bolt(p, 1.9 if i == 0 else 1.15, 1.5)
			_ring_puffs(p, 0.15, 5, "foudre", 0.6, 3.0)
			Snd.sfx("forge_strike", 0.0, 0.75 + 0.05 * float(i), 0.02)
			if i == 0:
				_slam(p, 1.6, 0.9, YELLOW, "foudre", VOLT)
				f._flash_next = 0.3 * f._veil(Color("fff3b0"))
				Snd.sfx("foudre_boom", 4.0, 0.6, 0.05)
			else:
				f._shock_cam(0.34, 0.35 if i % 2 == 0 else -0.35, 0.2)
	if _once(s, "catch", run + 0.3):
		var home: Vector3 = s["home"]
		fx._flash(home, 2.6, Color("fff8d0"), 0.16)
		_bolt(s, _sky(Vector2(home.x, -home.z)), home, 0.3, 0.12)
		sig.line("shock", {"pos": Vector2(home.x, -home.z), "r": 1.3, "dur": 0.4, "color": YELLOW})
		f._shock_cam(0.4, 0.0, -0.4)
		Snd.sfx("foudre_boom", 1.0, 1.2, 0.05)


func _d_jugement_celeste(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	return _bolts(mm, n, cap, s, t)


## Colère du ciel : l'oiseau-tonnerre des totems couvre le ciel ; chaque battement d'ailes sème la foudre dans toute l'arène.
func s_colere_ciel(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		_start("colere_ciel", {"pos": Vector2(4.5, 8.5), "r": 6.0}, 3.7, {"bird": _blade("tbird0", 0.78, 3.7), "bolts": [], "hits": 0})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = 3.1
		fx.feel._rumble_left = 2.6
		Snd.sfx("roar_phoenix", 4.0, 0.6, 0.05)
		Snd.sfx("thunder_far", 3.0, 0.7, 0.05)
		return true
	var s := _last("colere_ciel")
	if s.is_empty():
		return false
	if ph == "bolt":
		sig.line("mark", {"pos": e["to"], "r": float(e.get("r", 1.2)), "dur": float(e["dur"]), "color": YELLOW})
		return true
	if ph != "explosion":
		return false
	var i := int(s["hits"])
	s["hits"] = i + 1
	var p: Vector2 = e["pos"]
	var c := _cam()
	var wing := _bird_at(s) + c.x * (1.0 if p.x > 4.5 else -1.0) * _r(0.8, 2.8) + c.y * _r(-0.2, 0.5)
	_bolt(s, wing, SpellSig.w3(p, 0.1), 0.32, 0.15)
	_hit_bolt(p, float(e["r"]) * 1.3, 1.6)
	_ring_puffs(p, 0.2, 6, "foudre", 0.8, 3.6)
	fx.feel._shock_cam(0.42, _r(-0.4, 0.4), 0.35)
	if i % 3 == 0:
		fx.feel._flash_next = 0.16 * fx.feel._veil(Color("fff3b0"))
		fx.feel._gust(p, 0.8)
	Snd.sfx("foudre_boom" if i % 3 == 0 else "foudre_hit", 1.0, _r(0.7, 1.05), 0.03)
	return true


func _bird_at(s: Dictionary) -> Vector3:
	var t := float(s["t"])
	var c := _cam()
	return SpellSig.w3(Vector2(4.5, 11.3), 1.5) + c.y * (0.8 + 0.22 * sin(t * TAU / 0.36) + 7.0 * pow(1.0 - minf(1.0, t / 0.4), 2.0)) + c.x * 0.35 * sin(t * 1.7)


func _u_colere_ciel(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var c := _cam()
	var bird := _held(s["bird"])
	if bird == null:
		return
	var away := clampf((t - 2.95) / 0.6, 0.0, 1.0) # il plonge vers nous et passe au-dessus
	var beat := fposmod(t, 0.36) / 0.36
	bird.texture = NecroArt.get_tex("tbird0" if beat < 0.5 else "tbird1")
	bird.modulate = Color(1.25, 1.25, 1.25, 1.0) if fposmod(t * 9.0, 1.0) < 0.25 and away <= 0.0 else Color.WHITE
	_turn(bird, _bird_at(s) - c.y * 9.0 * away * away + c.z * 5.0 * away, 0.06 * sin(t * 1.7), Vector2.ONE * (1.0 + 0.9 * away * away))
	bird.visible = away < 1.0
	if _tick(s, t, 0.2, 0.36, 2.9):
		f._gust(Vector2(4.5, 8.0), 0.6)
		Snd.sfx("sw_air", -3.0, 0.5, 0.05)
		for i in range(10):
			var p := _bird_at(s) + c.x * _r(-3.0, 3.0)
			f._spark(Vector2(p.x, -p.z), p.y, Vector3(_r(-1.0, 1.0), -2.0, _r(0.0, 1.5)), VOLT[i % 3], _r(0.1, 0.2), 1.0, -3.0, 0.3)
	if _once(s, "cry", 2.95):
		Snd.sfx("roar_phoenix", 4.0, 0.8, 0.05)
		f._shock_cam(0.8, 0.0, -0.8)


func _d_colere_ciel(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t > 0.4 and t < 2.9:
		var c := _cam()
		var a := _bird_at(s)
		var sd := 1.0 if int(t * 7.0) % 2 == 0 else -1.0
		n = _zap(mm, n, cap, a + c.x * sd * 0.6 + c.z * 0.1, a + c.x * sd * 3.2 + c.y * 0.5 + c.z * 0.1, 0.06, sd, Color(0.4, 0.8, 1.8), t)
	return _bolts(mm, n, cap, s, t)


## Champ statique : une bobine Tesla sort d'un circuit imprimé ; son tore foudroie trois ennemis tous les huit dixièmes de seconde.
func s_champ_statique(ph: String, e: Dictionary) -> bool:
	if ph != "ground":
		return false
	var pos: Vector2 = e["pos"]
	_above(ground(102, pos, Vector2.ONE * float(e["r"]) * 2.1, 7.0, Color("ffc24a"), YELLOW))
	_start("champ_statique", e, 7.0, {"coil": _blade("tesla", 0.72, 7.0, Vector2(0.0, 40.0)), "bolts": []})
	Snd.sfx("forge_place", 0.0, 0.8, 0.05)
	Snd.sfx("foudre_loop", -4.0, 1.0, 0.0)
	return true


func _u_champ_statique(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var c := _cam()
	var beat := fposmod(t, 0.8)
	var kick := exp(-beat * 11.0) if t > 0.8 else 0.0
	var foot := SpellSig.w3(pos + Vector2(0.0, 0.55), -0.02)
	_turn(_held(s["coil"]), foot + c.x * 0.03 * kick * sin(t * 95.0), 0.0, Vector2(1.0 + 0.1 * kick, (1.0 - 0.07 * kick) * _pop(t, 13.0) * (1.0 - smoothstep(6.5, 6.8, t))))
	var top := foot + c.y * 70.0 * 0.72 * SpellFx.TEXEL
	if _once(s, "rise", 0.0):
		_ring_puffs(pos, 0.5, 12, "foudre", 0.7, 3.0)
		_slam(pos, r, 0.45, YELLOW, "foudre", VOLT)
	if _tick(s, t, 0.8, 0.8, 6.6):
		var prey := _caught(pos, r, 3)
		for p: Array in prey:
			_bolt(s, top, SpellSig.w3(p[1], 0.4), 0.4, 0.11)
			_hit_bolt(p[1], 0.85, 0.8)
		for i in range(3 - prey.size()): # à vide, elle décharge dans le sol
			_bolt(s, top, SpellSig.w3(pos + Vector2.from_angle(_rng.randf() * TAU) * r * 0.85, 0.05), 0.3, 0.07)
		fx._flash(top, 2.0, Color("e8f6ff"), 0.12)
		fx.feel._shock_cam(0.2 if prey.is_empty() else 0.32, 0.0, 0.2)
		Snd.sfx("foudre_hit", -3.0, 0.9 + 0.05 * float(int(s["tk"]) % 4), 0.03)
	if _once(s, "off", 6.6):
		_drops(pos, 18, 6.0, VOLT, 0.15)
		_ring_puffs(pos, 0.3, 10, "physique", 0.7, 2.4)


func _d_champ_statique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t > 0.35 and t < 6.5: # couronne d'effluves autour du tore
		var c := _cam()
		var top := SpellSig.w3((s["pos"] as Vector2) + Vector2(0.0, 0.55), -0.02) + c.y * 70.0 * 0.72 * SpellFx.TEXEL
		var charge := clampf(fposmod(t, 0.8) / 0.8, 0.0, 1.0)
		for i in range(3):
			var a := _h(floorf(t * 14.0) + float(i) * 7.3) * TAU
			n = _zap(mm, n, cap, top + (c.x * cos(a) * 1.0 + c.y * sin(a) * 0.3), top + (c.x * cos(a) + c.y * sin(a)) * (1.3 + 0.7 * charge), 0.035 + 0.02 * charge, float(i), Color(0.5, 0.9, 2.0), t)
	return _bolts(mm, n, cap, s, t, Color(0.5, 0.9, 2.0))


# ================================================================ Nature

## Ronces : un hérisson de ronces roulé en boule fait la ronde ; les arceaux poussent sur son passage, et ses piquants jaillissent à chaque seconde.
func s_ronces(ph: String, e: Dictionary) -> bool:
	if ph != "roots":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	ground(105, pos, Vector2.ONE * r * 2.35, dur + 0.2, Color("6c9a2c"), GREEN)
	var arcs: Array = []
	for i in range(6):
		var a := 0.4 + TAU * float(i) / 6.0
		arcs.append([_blade("briar", 0.5, dur + 0.2, Vector2(0.0, 16.0)), pos + Vector2(cos(a), sin(a)) * r * (0.92 if i % 2 == 0 else 0.55), 0.1 + 0.11 * float(i)])
	_start("ronces", e, dur + 0.2, {"end": dur, "arcs": arcs, "ball": _blade("hedgeball0", 0.8, dur), "hog": _blade("hedgehog", 0.95, dur + 0.2)})
	Snd.sfx("nature_cast", 0.0, 1.2, 0.05)
	return true


func _u_ronces(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	for c: Array in s["arcs"]:
		var k := t - float(c[2])
		if k > 0.0:
			_turn(_held(c[0]), SpellSig.w3(c[1], -0.03), 0.06 * sin(t * 7.0 + float(c[2]) * 30.0), Vector2(1.0, _pop(k, 13.0) * (1.0 - smoothstep(end - 0.1, end + 0.15, t))))
			if _once(s, "arc%s" % c[2], float(c[2])):
				_drops(c[1], 5, 3.6, LEAF, 0.13)
	var open_ := end - 0.75
	var beat := fposmod(t, 1.0)
	var a := 0.4 + 5.4 * minf(t, open_)
	var at := pos + Vector2(cos(a), sin(a)) * r * 0.74
	var ball := _held(s["ball"])
	var leap := maxf(0.0, sin(clampf((beat - 0.7) / 0.3, 0.0, 1.0) * PI)) * 1.5
	if ball != null and t < open_:
		ball.texture = NecroArt.get_tex("hedgeball%d" % (int(t * 30.0) % 4))
		_turn(ball, SpellSig.w3(at, 0.85 + 0.18 * absf(sin(t * 13.0)) + leap), 0.0, Vector2.ONE * _pop(t, 14.0) * (1.0 + 0.3 * exp(-beat * 9.0) * float(t > 0.9)))
		f._spark(at, 0.1, Vector3(sin(a) * 3.0, _r(1.0, 3.0), 0.0), LEAF[_rng.randi() % 3], _r(0.09, 0.16), 0.4, -9.0, 0.2)
	elif ball != null:
		ball.visible = false
	if _tick(s, t, 1.0, 1.0, open_ + 0.3):
		_jolt(pos, r + 0.1, 0.7)
		f._shock_cam(0.25, 0.0, 0.22)
		sig.line("rays", {"pos": at, "r": r * 1.1, "n": 14, "dur": 0.25, "color": Color("ece2c8")})
		_drops(at, 14, 7.0, [Color(1.3, 1.2, 0.95), LEAF[0], LEAF[1]], 0.12)
		Snd.sfx("nature_hit", 0.0, 1.0 + 0.08 * float(s["tk"]), 0.05)
	var hog := _held(s["hog"])
	var h := t - open_
	if hog != null and h >= 0.0:
		# Il se déroule, s'ébroue, puis s'enterre.
		var dig := smoothstep(0.55, 0.75, h)
		hog.flip_h = at.x > pos.x
		_turn(hog, SpellSig.w3(at, 0.8 - 1.2 * dig), 0.22 * sin(h * 50.0) * float(h > 0.15 and h < 0.45), Vector2.ONE * _pop(h, 16.0) * (1.0 - dig))
		if _once(s, "shake", open_ + 0.2):
			_drops(at, 12, 4.5, LEAF, 0.12)
			Snd.sfx("sw_rattle", -5.0, 1.5, 0.05)


## Racines : une mandragore s'arrache du sol et hurle à chaque seconde ; ses racines griffues se referment autour d'elle.
func s_racines(ph: String, e: Dictionary) -> bool:
	if ph != "roots":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	ground(106, pos, Vector2.ONE * r * 2.2, dur + 0.3, UMBER, GREEN)
	var claws: Array = []
	for i in range(9):
		var a := TAU * (float(i) + 0.5) / 9.0
		claws.append([_blade("rootclaw", 0.55, dur + 0.3, Vector2(0.0, 26.0)), pos + Vector2(cos(a), sin(a)) * r * 0.88, 0.12 + 0.05 * float((i * 4) % 9), cos(a)])
	_start("racines", e, dur + 0.3, {"end": dur, "claws": claws, "doll": _blade("mandrake0", 0.54, dur + 0.3, Vector2(0.0, 38.0))})
	Snd.sfx("rubble", -2.0, 1.2, 0.05)
	Snd.sfx("nature_boom", -1.0, 1.0, 0.05)
	return true


func _u_racines(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var beat := fposmod(t - 0.55, 1.0) if t > 0.55 else 9.0
	var yell := beat < 0.55 and t < end - 0.1
	var gone := smoothstep(end - 0.15, end + 0.15, t)
	var doll := _held(s["doll"])
	if doll != null:
		doll.texture = NecroArt.get_tex("mandrake1" if yell else "mandrake0")
	var up := _pop(t - 0.1, 9.0)
	_turn(doll, SpellSig.w3(pos, -0.1 + 0.7 * maxf(0.0, sin(clampf(t / 0.45, 0.0, 1.0) * PI))) + _cam().x * 0.05 * sin(t * 85.0) * float(yell), 0.05 * sin(t * 6.0), Vector2(1.0 - 0.1 * exp(-beat * 5.0), up * (1.0 + 0.16 * exp(-beat * 5.0))) * (1.0 - gone))
	if _once(s, "pull", 0.1):
		_ring_puffs(pos, 0.4, 14, "physique", 0.8, 3.4)
		_drops(pos, 22, 6.5, DIRT, 0.18)
		f._shock_cam(0.4, 0.0, 0.4)
	if _tick(s, t, 0.55, 1.0, end - 0.2):
		s["yell"] = t
		f._shock_cam(0.5, 0.0, 0.3)
		f._gust(pos, 0.9)
		_jolt(pos, r + 0.2, 0.9)
		Snd.sfx("roar_small", 3.0, 1.35, 0.05)
		Snd.sfx("roar_tree", -2.0, 1.6, 0.05)
	for i in range(4): # ondes du cri
		if s.has("yell") and _once(s, "wave%d_%d" % [int(s["tk"]), i], float(s["yell"]) + 0.09 * float(i)):
			sig.line("shock", {"pos": pos, "r": r * 1.15, "dur": 0.4, "color": GREEN if i % 2 == 0 else Color("fff6d0")})
	for c: Array in s["claws"]:
		var k := t - float(c[2])
		if k <= 0.0:
			continue
		var n := _held(c[0])
		var sd := float(c[3])
		if n != null:
			n.flip_h = sd > 0.0
		var grab := exp(-beat * 4.0) if beat < 1.0 else 0.0
		_turn(n, SpellSig.w3((c[1] as Vector2).lerp(pos, 0.2 * grab), -0.05), sd * (-0.12 + 0.4 * grab) + 0.05 * sin(t * 4.0 + float(c[2]) * 40.0), Vector2(1.0, (0.62 if (c[1] as Vector2).y < pos.y else 1.0) * _pop(k, 12.0) * (1.0 - gone)))
		if _once(s, "claw%s_%s" % [c[2], sd], float(c[2])):
			_drops(c[1], 5, 4.0, DIRT, 0.14)
			_ring_puffs(c[1], 0.1, 3, "physique", 0.45, 1.6)


## Nuée de lucioles : un bocal se débouche ; les lucioles courent le long de la Barrière, dessinent un cœur qui bat, et s'y fondent.
func s_nuee_lucioles(ph: String, e: Dictionary) -> bool:
	if ph == "shield":
		return true # montré quand le cœur se fond dans la Barrière
	if ph != "spell":
		return false
	_start("nuee_lucioles", {"pos": Vector2(4.5, BattleSim.BARRIER_Y + 1.5), "r": 1.0}, 3.0, {"jar": _blade("jar", 0.66, 1.6)})
	Snd.sfx("sw_ping", -2.0, 1.4, 0.05)
	return false


func _u_nuee_lucioles(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var c := _cam()
	var at := SpellSig.w3(pos, 0.9)
	var pour := smoothstep(0.24, 0.42, t)
	_turn(_held(s["jar"]), at + c.x * 0.04 * sin(t * 70.0) * float(t < 0.24), -0.25 * pour, Vector2(1.0, 1.0 + 0.12 * exp(-absf(t - 0.26) * 14.0)) * _pop(t, 14.0) * (1.0 - smoothstep(1.2, 1.4, t)))
	if _once(s, "pop", 0.24):
		sig.mover(NecroArt.get_tex("lid"), at + c.y * 0.9, at + c.x * 1.6 + c.y * 0.2, 0.6, {"scale": 0.7, "arc": 1.8})
		fx._flash(at + c.y * 0.8, 1.8, GOLD, 0.14)
		Snd.sfx("sw_glass", -8.0, 1.8, 0.02)
		Snd.sfx("star", 0.0, 1.3, 0.05)
	if _once(s, "heart", 1.62):
		Snd.sfx("soin_cast", 0.0, 1.0, 0.05)
	for i in range(2):
		if _once(s, "thump%d" % i, 1.66 + 0.3 * float(i)):
			fx._flash(_heart(s), 3.0, GOLD, 0.16)
			fx.feel._shock_cam(0.14, 0.0, -0.14)
	if _once(s, "heal", 2.52):
		fx._shield(YELLOW)
		for i in range(6):
			var p := Vector2(0.75 + 1.5 * float(i), BattleSim.BARRIER_Y)
			fx._light(SpellSig.w3(p, 0.7), Color("f2e28b"), 2.5, 1.6, 0.9)
			_drops(p, 7, 3.5, [Color(2.4, 2.1, 0.9), Color(1.6, 1.9, 0.6)], 0.11)
		Snd.sfx("soin_boom", 2.0, 1.1, 0.05)


func _heart(s: Dictionary) -> Vector3:
	return SpellSig.w3(s["pos"], 0.8) + _cam().y * 1.9


func _d_nuee_lucioles(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var jar := SpellSig.w3(s["pos"], 0.9)
	var mid := _heart(s)
	var beat := 1.0 + 0.16 * exp(-fposmod(t - 1.66, 0.3) * 12.0) * float(t > 1.66 and t < 2.26)
	for i in range(96):
		var u := float(i) / 95.0
		var go := t - 0.24 - 0.0045 * float(i)
		if go < 0.0:
			continue
		var line_ := SpellSig.w3(Vector2(0.3 + 8.4 * _h(float(i) * 1.7), BattleSim.BARRIER_Y), 0.55 + 0.4 * sin(t * 5.0 + float(i)))
		var rim := i % 3 != 2 # deux lucioles sur trois tracent le contour, les autres remplissent
		var th := TAU * (float(i / 3 * 2 + i % 3) / 64.0 if rim else float(i / 3) / 32.0)
		var sz := 1.0 if rim else (0.62 if i % 2 == 0 else 0.3)
		var heart := mid + (c.x * 16.0 * pow(sin(th), 3.0) + c.y * (13.0 * cos(th) - 5.0 * cos(2.0 * th) - 2.0 * cos(3.0 * th) - cos(4.0 * th))) * 0.1 * sz * beat
		var p := (jar + c.y * 0.7).lerp(line_, smoothstep(0.0, 0.5, go)) + c.y * 1.1 * sin(clampf(go / 0.5, 0.0, 1.0) * PI)
		p = p.lerp(heart, smoothstep(1.1 + 0.25 * u, 1.45 + 0.2 * u, t))
		var down := smoothstep(2.26 + 0.1 * u, 2.5 + 0.1 * u, t)
		if down >= 1.0:
			continue
		p = p.lerp(line_, down) + Vector3(0.05 * sin(t * 9.0 + float(i) * 2.0), 0.05 * cos(t * 8.0 + float(i)), 0.0)
		var glow := 0.6 + 0.4 * sin(t * 12.0 + float(i) * 1.9)
		n = _dot(mm, n, cap, p - c.z * 0.05, 0.15 + 0.06 * glow, Color(0.9, 0.75, 0.15) * (0.6 + 0.6 * glow))
		n = _dot(mm, n, cap, p + c.z * 0.1, 0.08, Color(2.5, 2.4, 1.2))
	return n


## Épines : une allée de cactus jaillit du sable ; ils gonflent, crachent leurs aiguilles de tous côtés, et fleurissent.
func s_epines(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := minf(float(e["y1"]), BattleSim.H)
	ground(107, Vector2(x, (y0 + y1) * 0.5), Vector2(float(e["w"]) * 2.2, y1 - y0), 2.4, UMBER, GREEN)
	var row: Array = []
	for i in range(8):
		row.append([_blade("cactus%d" % ((i * 2) % 3), 0.5, 2.4, Vector2(0.0, 37.0)), _blade("cactusflower", 0.62, 2.4), Vector2(x + (0.22 if i % 2 == 0 else -0.22), lerpf(y0 + 0.9, y1 - 1.2, float(i) / 7.0)), 0.045 * float(i)])
	_start("epines", {"pos": Vector2(x, y0), "r": float(e["w"])}, 2.4, {"row": row})
	Snd.sfx("nature_boom", 0.0, 1.1, 0.05)
	return true


func _u_epines(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	for i in range((s["row"] as Array).size()):
		var c: Array = s["row"][i]
		var k := t - float(c[3])
		if k < 0.0:
			continue
		var at: Vector2 = c[2]
		var fire := 0.62 + 0.03 * float(i)
		var swell := smoothstep(fire - 0.2, fire, t) * float(t < fire)
		var kick := exp(-(t - fire) * 9.0) * float(t >= fire)
		var gone := smoothstep(1.95, 2.25, t)
		var tall := _pop(k, 14.0) * (1.0 - gone)
		var wide := 1.0 + 0.28 * swell - 0.16 * kick
		var lean := 0.05 * sin(k * 45.0) * exp(-k * 6.0) + 0.06 * sin(t * 6.0 + float(i)) * float(t > 0.9)
		_turn(_held(c[0]), SpellSig.w3(at, -0.05), lean, Vector2(wide, tall * (1.0 - 0.1 * swell + 0.12 * kick)))
		if _once(s, "up%d" % i, float(c[3])):
			_drops(at, 7, 5.0, [Color(0.95, 0.75, 0.45), Color(0.7, 0.5, 0.3), LEAF[1]], 0.14)
			_ring_puffs(at, 0.15, 4, "physique", 0.5, 2.0)
			_jolt(at, 1.2, 0.9)
			f._shock_cam(0.2, 0.12 if i % 2 == 0 else -0.12, 0.16)
			Snd.sfx("nature_hit", -4.0, 0.8 + 0.06 * float(i), 0.03)
		if _once(s, "fire%d" % i, fire):
			_jolt(at, 1.5, 0.7)
			_drops(at, 6, 6.5, [Color(1.5, 1.5, 1.3)], 0.09)
			Snd.sfx("fleche_proj", -7.0, 1.2 + 0.05 * float(i), 0.03)
		var high := (77.0 if (i * 2) % 3 != 1 else 47.0) * 0.5 * SpellFx.TEXEL
		var up := _cam().y * cos(lean) - _cam().x * sin(lean)
		_turn(_held(c[1]), SpellSig.w3(at, -0.05) + up * (high * tall + 0.12) + _cam().z * 0.05, lean, Vector2.ONE * _pop(t - 1.0 - 0.05 * float(i), 11.0) * (1.0 - gone))
	if _once(s, "salvo", 0.62):
		f._shock_cam(0.5, 0.0, 0.3)
	if _once(s, "bloom", 1.0):
		Snd.sfx("sw_ping", -5.0, 1.5, 0.05)


func _d_epines(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	for i in range((s["row"] as Array).size()):
		var c: Array = s["row"][i]
		var k := (t - 0.62 - 0.03 * float(i)) / 0.3
		if k < 0.0 or k >= 1.0:
			continue
		for j in range(12): # aiguilles en éventail
			var a := PI * float(j) / 11.0
			var d := _cam().x * cos(a) + _cam().y * sin(a) * 0.75
			var from := SpellSig.w3(c[2], 0.9)
			for q in range(3):
				n = _dot(mm, n, cap, from + d * (0.5 + 2.1 * k - 0.1 * float(q)), 0.075 * (1.0 - k * 0.5), Color(1.7, 1.7, 1.4) if q < 2 else Color(0.8, 0.9, 0.4))
	return n


## Étreinte de la forêt : un arbre-géant se dresse derrière la zone et referme ses deux mains d'écorce sur les ennemis, à chaque seconde.
func s_etreinte_foret(ph: String, e: Dictionary) -> bool:
	if ph != "roots":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	ground(108, pos, Vector2.ONE * r * 2.15, dur + 0.4, UMBER, Color("d8ff8a"))
	_start("etreinte_foret", e, dur + 0.4, {"end": dur, "ent": _blade("ent0", 0.6, dur + 0.4, Vector2(0.0, 44.0)), "hands": [_blade("woodhand", 0.66, dur + 0.4, Vector2(8.0, 50.0)), _blade("woodhand", 0.66, dur + 0.4, Vector2(-8.0, 50.0))]})
	fx.feel._rumble_left = 0.8
	Snd.sfx("quake", 0.0, 1.2, 0.05)
	Snd.sfx("roar_tree", 1.0, 0.8, 0.05)
	return true


func _u_etreinte_foret(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var gone := smoothstep(end - 0.05, end + 0.3, t)
	var beat := fposmod(t, 1.0)
	var hug := 0.0
	if t > 0.7 and t < end - 0.1:
		hug = smoothstep(0.72, 0.98, beat) if beat > 0.72 else 1.0 - smoothstep(0.3, 0.68, beat)
	var ent := _held(s["ent"])
	if ent != null:
		ent.texture = NecroArt.get_tex("ent1" if t > 0.5 and t < end else "ent0")
	_turn(ent, SpellSig.w3(pos + Vector2(0.0, r * 0.8), -0.05) + _cam().x * 0.05 * exp(-t * 3.0) * sin(t * 80.0), 0.03 * sin(t * 2.2), Vector2(1.0 + 0.05 * hug, _pop(t, 6.5) * (1.0 - 0.05 * hug) * (1.0 - gone)))
	for i in range(2):
		var sd := -1.0 if i == 0 else 1.0
		var n := _held(s["hands"][i])
		if n != null:
			n.flip_h = i == 1
		_turn(n, SpellSig.w3(pos + Vector2(sd * r * lerpf(1.05, 0.95, hug), -0.25 * r), -0.1), sd * lerpf(-0.42, 0.88, hug), Vector2(1.0, _pop(t - 0.15 - 0.1 * float(i), 8.0) * (1.0 - gone)))
	for i in range(3):
		if _once(s, "up%d" % i, [0.0, 0.15, 0.25][i]):
			var p: Vector2 = pos + [Vector2(0.0, r * 0.8), Vector2(-r, -0.25 * r), Vector2(r, -0.25 * r)][i]
			_ring_puffs(p, 0.5, 12, "physique", 0.8, 3.0)
			_drops(p, 16, 6.0, DIRT, 0.17)
			f._shock_cam(0.45, 0.0, 0.4)
	if _tick(s, t, 0.98, 1.0, end - 0.1): # les mains se touchent
		_slam(pos, r * 0.8, 0.55, GREEN, "nature", LEAF)
		Snd.sfx("tree_fall", -1.0, 1.1, 0.05)
		Snd.sfx("nature_hit", 0.0, 0.8, 0.05)


func _d_etreinte_foret(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if t < 0.3 or t > float(s["end"]) + 0.2:
		return n
	for i in range(46): # feuilles qui tombent en se balançant
		var k := fposmod(t * 0.42 + _h(float(i) * 2.3), 1.0)
		var a := float(i) * 2.399
		var p := pos + Vector2(cos(a), sin(a)) * r * sqrt((float(i) + 0.5) / 46.0) + Vector2(0.35 * sin(t * 3.0 + float(i)), 0.0)
		n = _dot(mm, n, cap, SpellSig.w3(p, 3.4 * (1.0 - k)), 0.12 + 0.05 * absf(sin(t * 6.0 + float(i))), LEAF[i % 3] if i % 7 != 0 else Color(1.5, 0.8, 0.2))
	return n


## Sève vitale : un arbre pousse sur la Barrière et traverse les quatre saisons ; sa sève d'or court d'un bout à l'autre et la répare.
func s_seve_vitale(ph: String, e: Dictionary) -> bool:
	if ph == "shield":
		return true # montré quand la sève a fini de couler
	if ph != "spell":
		return false
	var pos := Vector2(4.5, BattleSim.BARRIER_Y + 0.5)
	_start("seve_vitale", {"pos": pos, "r": 2.0}, 3.4, {"trunk": _blade("trunk", 0.56, 3.4, Vector2(0.0, 35.0)), "top": _blade("canopy0", 0.52, 3.4)})
	Snd.sfx("nature_cast", 1.0, 0.8, 0.05)
	return false


const SEASONS := [0.35, 0.9, 1.4, 1.9] ## printemps, été, automne, sève d'or


func _u_seve_vitale(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var c := _cam()
	var gone := smoothstep(2.85, 3.2, t)
	var tall := _pop(t, 7.0) * (1.0 - gone)
	var foot := SpellSig.w3(pos, -0.05)
	_turn(_held(s["trunk"]), foot, 0.02 * sin(t * 3.0), Vector2(minf(1.0, t * 5.0), tall))
	var k := -1
	for i in range(4):
		if t >= float(SEASONS[i]):
			k = i
	var top := _held(s["top"])
	var crown := foot + c.y * (71.0 * 0.56 * SpellFx.TEXEL * tall + 0.35) + c.z * 0.1
	if top != null and k >= 0:
		top.texture = NecroArt.get_tex("canopy%d" % k)
		_turn(top, crown, 0.03 * sin(t * 3.0 + 1.0), Vector2.ONE * _pop(t - float(SEASONS[0]), 9.0) * (1.0 + 0.16 * exp(-(t - float(SEASONS[k])) * 8.0)) * (1.0 - gone))
	for i in range(4):
		if _once(s, "season%d" % i, float(SEASONS[i])):
			var cols: Array = [[Color(1.6, 0.7, 1.1), Color(1.5, 1.1, 1.2)], [LEAF[0], LEAF[1]], [Color(1.7, 0.6, 0.15), Color(1.2, 0.25, 0.1)], [Color(2.3, 1.9, 0.8), Color(2.4, 2.3, 1.7)]][i]
			for j in range(26):
				var d := Vector2.from_angle(_rng.randf() * TAU)
				var p := crown + (c.x * d.x * 1.6 + c.y * d.y * 0.9)
				f._spark(Vector2(p.x, -p.z), maxf(0.2, p.y), c.x * d.x * _r(0.5, 3.0) + c.y * _r(0.5, 2.5), cols[j % 2], _r(0.11, 0.2), _r(0.9, 1.6), -3.2, 1.2)
			f._shock_cam(0.15, 0.0, -0.12)
			Snd.sfx("sw_ping" if i < 3 else "soin_cast", -4.0 if i < 3 else 1.0, 0.8 + 0.2 * float(i), 0.02)
	if _once(s, "sap", 1.0):
		ground(111, Vector2(4.5, BattleSim.BARRIER_Y + 0.1), Vector2(9.0, 1.5), 2.3, Color("ffc24a"), GOLD)
	if _once(s, "heal", 1.95):
		fx._shield(GOLD)
		fx._flash(crown, 4.0, GOLD, 0.2)
		for i in range(7):
			var p := Vector2(0.6 + 1.3 * float(i), BattleSim.BARRIER_Y)
			fx._light(SpellSig.w3(p, 0.7), GOLD, 2.8, 2.0, 1.1)
			_drops(p, 7, 4.0, [Color(2.4, 2.0, 0.8), LEAF[0]], 0.12)
		Snd.sfx("soin_boom", 3.0, 0.85, 0.05)


## Floraison putride : un arum géant s'ouvre dans la pourriture ; à chaque seconde il exhale son nuage, au milieu des mouches et des champignons.
func s_floraison_putride(ph: String, e: Dictionary) -> bool:
	if ph != "roots":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	ground(109, pos, Vector2.ONE * r * 2.1, dur + 0.5, Color("9ad03a"), Color("e8ff8a"))
	var caps: Array = []
	for i in range(13):
		var a := float(i) * 2.399 + 0.6
		caps.append([_blade("mush", _r(0.7, 1.15), dur + 0.5, Vector2(0.0, 5.0)), pos + Vector2(cos(a), sin(a)) * r * sqrt((float(i) + 2.5) / 16.0), 0.5 + 0.17 * float(i)])
	_start("floraison_putride", e, dur + 0.5, {"end": dur, "caps": caps, "arum": _blade("arum0", 0.74, dur + 0.5, Vector2(0.0, 56.0))})
	fx.feel._rumble_left = 0.7
	Snd.sfx("nature_boom", 2.0, 0.6, 0.05)
	return true


func _u_floraison_putride(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var arum := _held(s["arum"])
	var beat := fposmod(t, 1.0) if t >= 1.0 else 9.0
	var wilt := smoothstep(end - 0.25, end + 0.35, t)
	if arum != null:
		arum.texture = NecroArt.get_tex("arum%d" % (0 if t < 0.55 else (1 if t < 0.78 else 2)))
		var puff := 0.15 * exp(-beat * 5.0)
		var pre := 0.07 * smoothstep(0.75, 1.0, fposmod(t, 1.0)) * float(t > 0.8)
		_turn(arum, SpellSig.w3(pos + Vector2(0.0, r * 0.42), -0.05), 0.04 * sin(t * 2.4) + 1.1 * wilt * wilt, Vector2(1.0 + puff - pre, (_pop(t, 6.0) + 0.25 * exp(-absf(t - 0.8) * 9.0)) * (1.0 - puff * 0.6 + pre) * (1.0 - 0.75 * wilt)))
	if _once(s, "bud", 0.0):
		_drops(pos, 20, 6.0, DIRT, 0.18)
		_ring_puffs(pos, 0.4, 12, "physique", 0.8, 3.0)
	if _once(s, "open", 0.78):
		_slam(pos, r, 0.9, GREEN, "nature", [LEAF[0], Color(0.8, 0.25, 0.5), LEAF[2]])
		Snd.sfx("poison_boom", 3.0, 0.7, 0.05)
	if _tick(s, t, 1.0, 1.0, end - 0.3): # exhalaison
		f._shock_cam(0.35, 0.0, 0.3)
		_jolt(pos, r + 0.2, 0.6)
		sig.line("shock", {"pos": pos, "r": r * 1.1, "dur": 0.6, "color": Color("c8f04a")})
		_ring_puffs(pos, r * 0.3, 20, "nature", 1.1, 5.0)
		_ring_puffs(pos, r * 0.15, 8, "nature", 0.9, 2.4)
		_drops(pos + Vector2(0.0, r * 0.4), 16, 6.5, [LEAF[0], Color(0.9, 0.3, 0.7)], 0.14)
		Snd.sfx("poison_hit", 0.0, 0.7 + 0.04 * float(s["tk"]), 0.05)
	for c: Array in s["caps"]:
		var k := t - float(c[2])
		if k > 0.0:
			_turn(_held(c[0]), SpellSig.w3(c[1], -0.02), 0.08 * sin(t * 5.0 + float(c[2]) * 9.0), Vector2(1.0 + 0.2 * exp(-beat * 6.0), _pop(k, 12.0) * (1.0 - 0.2 * exp(-beat * 6.0)) * (1.0 - wilt)))


func _d_floraison_putride(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if t < 0.8 or t > float(s["end"]):
		return n
	var c := _cam()
	for i in range(30): # mouches
		var a := t * (1.6 + _h(float(i)) * 2.0) * (1.0 if i % 2 == 0 else -1.0) + float(i) * 2.4
		var p := SpellSig.w3(pos + Vector2(cos(a), sin(a * 1.3)) * r * (0.25 + 0.6 * _h(float(i) * 3.3)), 1.3 + 1.0 * sin(a * 2.1 + float(i)))
		n = _dot(mm, n, cap, p, 0.1, Color(0.04, 0.04, 0.03))
		n = _dot(mm, n, cap, p + c.y * 0.07 + c.x * 0.05 * (1.0 if int(t * 30.0 + float(i)) % 2 == 0 else -1.0), 0.06, Color(0.8, 0.9, 0.9))
	var top := SpellSig.w3(pos + Vector2(0.0, r * 0.42), 0.0) + c.y * 2.6
	for i in range(5): # relents
		for j in range(9):
			var u := fposmod(float(j) / 9.0 + t * 0.45 + 0.17 * float(i), 1.0)
			n = _dot(mm, n, cap, top + c.x * (float(i - 2) * 0.55 * (0.6 + u) + 0.18 * sin(u * 11.0 + float(i))) + c.y * 2.3 * u + c.z * 0.15, 0.13 * sin(u * PI), Color(0.75, 1.0, 0.2))
	return n


## Marais : un crapaud géant jaillit de l'eau, saute de nénuphar en nénuphar, gobe une mouche, coasse et replonge.
func s_marais(ph: String, e: Dictionary) -> bool:
	if ph != "ground":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	_above(ground(110, pos, Vector2.ONE * r * 2.1, 3.9, UMBER, GREEN))
	var pads: Array = []
	for i in range(5):
		var a := 2.6 + float(i) * 2.1
		pads.append([_blade("lily%d" % (i % 2), _r(0.62, 0.72), 3.9), pos + Vector2(cos(a), sin(a) * 0.85) * r * 0.55, 0.1 + 0.07 * float(i)])
	var reeds: Array = []
	for i in range(7):
		var a := TAU * (float(i) + 0.3) / 7.0
		reeds.append([_blade("reed", _r(0.5, 0.68), 3.9, Vector2(0.0, 30.0)), pos + Vector2(cos(a), sin(a)) * r * 0.86, 0.15 + 0.05 * float(i)])
	_start("marais", e, 3.9, {"pads": pads, "reeds": reeds, "toad": _blade("toad2", 0.56, 3.9, Vector2(0.0, 26.0)), "mouth": Vector3.ZERO})
	_ring_puffs(pos, r * 0.4, 14, "givre", 0.6, 3.6, Color(0.5, 0.8, 0.7))
	Snd.sfx("wave_crash", -3.0, 1.2, 0.05)
	return true


func _splash(p: Vector2, force: float) -> void:
	_drops(p, int(16.0 * force), 5.0 + 2.0 * force, SPLASH, 0.15)
	for i in range(2):
		sig.line("shock", {"pos": p, "r": (0.8 + 0.6 * float(i)) * force, "dur": 0.45, "color": Color("b8f0e0")})
	_jolt(p, 1.2, 0.6 * force)
	fx.feel._shock_cam(0.25 * force, 0.0, 0.2 * force)
	Snd.sfx("wave_swoosh", -6.0 + 4.0 * force, 1.3, 0.08)


## Position de la mouche que le crapaud finira par gober.
func _fly_at(s: Dictionary, t: float) -> Vector3:
	return SpellSig.w3((s["pads"][2][1] as Vector2) + Vector2(1.5 * cos(t * 3.1), 0.3 + 0.4 * sin(t * 4.3)), 2.1 + 0.3 * sin(t * 6.0))


const HOPS := [[0.3, 0.42], [1.0, 0.4], [1.65, 0.4], [3.0, 0.5]] ## départ et durée des sauts : sortie de l'eau, deux bonds, plongeon
const GULP := 2.3


func _u_marais(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var gone := smoothstep(3.55, 3.85, t)
	for c: Array in s["pads"]:
		_lay(_held(c[0]), SpellSig.w3(c[1], 0.19 + 0.02 * sin(t * 3.0 + float(c[2]) * 20.0)), Vector2(sin(float(c[2]) * 40.0), cos(float(c[2]) * 40.0)), Vector2.ONE * maxf(0.01, _pop(t - float(c[2]), 9.0) * (1.0 - gone)))
	for c: Array in s["reeds"]:
		if t > float(c[2]):
			_turn(_held(c[0]), SpellSig.w3(c[1], -0.03), 0.09 * sin(t * 2.6 + float(c[2]) * 30.0), Vector2(1.0, _pop(t - float(c[2]), 9.0) * (1.0 - gone)))
	var stops: Array = [pos + Vector2(0.0, -0.4), s["pads"][0][1], s["pads"][1][1], s["pads"][2][1], pos + Vector2(0.0, -0.6)]
	var toad := _held(s["toad"])
	if toad == null or t < float(HOPS[0][0]):
		return
	var seat := 0
	for i in range(4):
		var k := (t - float(HOPS[i][0])) / float(HOPS[i][1])
		if _once(s, "jump%d" % i, float(HOPS[i][0])):
			if i == 0:
				_splash(stops[0], 1.4)
			else:
				Snd.sfx("roar_small", -4.0, 0.6, 0.05)
		if _once(s, "land%d" % i, float(HOPS[i][0]) + float(HOPS[i][1])):
			_splash(stops[i + 1], 1.0 if i < 3 else 1.7)
		if k >= 0.0 and k < 1.0:
			toad.texture = NecroArt.get_tex("toad2")
			var a: Vector2 = stops[i]
			var b: Vector2 = stops[i + 1]
			toad.flip_h = b.x < a.x
			_turn(toad, SpellSig.w3(a.lerp(b, k), 0.2 + (2.2 if i in [0, 3] else 1.5) * sin(k * PI)), (0.35 if b.x < a.x else -0.35) * (1.0 - 2.0 * (1.0 - k)) * (1.0 if i < 3 else 2.0), Vector2(0.92, 1.12))
			return
		if k >= 1.0:
			seat = i + 1
	if seat == 4:
		toad.visible = false
		return
	# Assis : il gonfle la gorge, puis tire la langue.
	var sat := t - float(HOPS[seat - 1][0]) - float(HOPS[seat - 1][1])
	var croak := seat < 3 and sat > 0.08 or t > GULP + 0.28
	var swell := absf(sin(sat * 12.0)) * float(croak)
	toad.texture = NecroArt.get_tex("toad1" if swell > 0.35 else "toad0")
	toad.flip_h = false
	_turn(toad, SpellSig.w3(stops[seat], 0.2), 0.0, Vector2(1.0 + 0.25 * exp(-sat * 12.0) + 0.07 * swell, 1.0 - 0.3 * exp(-sat * 12.0) + 0.05 * swell))
	s["mouth"] = SpellSig.w3(stops[seat], 0.2) + _cam().y * 26.0 * 0.56 * SpellFx.TEXEL + _cam().z * 0.2
	if croak and _once(s, "croak%d" % seat, 0.0):
		Snd.sfx("roar_small", 1.0, 0.42, 0.03)
		sig.line("shock", {"pos": stops[seat], "r": 1.7, "dur": 0.5, "color": GREEN})
	if _once(s, "gulp", GULP):
		Snd.sfx("shot_hit", 0.0, 1.8, 0.02)


func _d_marais(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	if t > 0.3 and t < GULP + 0.2:
		var k := clampf((t - GULP) / 0.1, 0.0, 1.0)
		var back := clampf((t - GULP - 0.1) / 0.1, 0.0, 1.0)
		var fly := _fly_at(s, minf(t, GULP))
		if back > 0.0:
			fly = fly.lerp(s["mouth"], back)
		n = _dot(mm, n, cap, fly, 0.17, Color(0.05, 0.05, 0.04))
		for sd: float in [-1.0, 1.0]:
			n = _dot(mm, n, cap, fly + c.x * sd * 0.13 + c.y * (0.1 if int(t * 40.0) % 2 == 0 else 0.0), 0.11, Color(0.9, 1.1, 1.2))
		if k > 0.0:
			n = _thread(mm, n, cap, s["mouth"], (s["mouth"] as Vector3).lerp(fly, k if back <= 0.0 else 1.0), 1.0, 0.0, 0.13, Color(1.3, 0.4, 0.6), Color(1.5, 0.6, 0.8), t)
	return n
