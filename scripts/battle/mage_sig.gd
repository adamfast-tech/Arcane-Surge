class_name MageSig
extends NecroSig2
## Sorts du Mage animés sur mesure (docs/design/55-ressenti-des-sorts.md). Mêmes règles et mêmes outils que NecroSig2 :
## s_<sort> répond aux phases, _u_<sort> anime, _d_<sort> dessine les petits éléments dans le MultiMesh commun.
## Images : MageArt ; décors de sol et panneaux : shaders/spell_ground3.gdshader.

const ART3 := {"etincelle": ["match0", "match1", "cracker"], "brasier": ["log", "newt0", "newt1"], "mur_flammes": ["torii"], "comete": ["comet", "star7"], "pluie_meteores": ["star7"], "soleil_noir": [],
	"terre_brulee": ["volcano", "bomb"], "eclat_givre": ["swallow0", "swallow1", "feather"], "pluie_de_givre": ["cloud", "icicle"], "prison_glace": ["plinth", "chunk0", "chunk1", "chunk2", "chunk3"], "lance_glace": ["icelance", "chunk0", "chunk1", "chunk2", "chunk3"],
	"blizzard": ["boreas0", "boreas1"], "hiver_eternel": ["spire0", "spire1", "spire2", "chunk0", "chunk1", "chunk2", "chunk3"], "tombeau_glace": ["glacier0", "glacier1", "icicle", "chunk0", "chunk1", "chunk2", "chunk3"], "banquise": ["penguin0", "penguin1", "penguin2"]}
const HEAT := [Color(2.4, 2.0, 1.2), Color(2.1, 0.9, 0.25), Color(1.1, 0.2, 0.08)]
const FROST := [Color(2.1, 2.3, 2.5), Color(0.9, 1.6, 2.2), Color(0.35, 0.75, 1.4)]
const FIRE := Color("ff7a24")
const GOLD := Color("ffe9a8")
const ICE := Color("7fd0ff")
const SNOW := Color("f4fdff")


func _prepare() -> void:
	super()
	_warm(ART3, 80)


# ================================================================ outils

## Sprite couché sur le sol (ou volant à plat), le haut de l'image vers « dir ».
func _lay(n: Sprite3D, at: Vector3, dir: Vector2, k: Vector2 = Vector2.ONE) -> void:
	if n == null:
		return
	var d := dir.normalized()
	n.visible = true
	n.global_transform = Transform3D(Basis(Vector3(d.y, 0.0, d.x) * maxf(0.01, k.x), Vector3(d.x, 0.0, -d.y) * maxf(0.01, k.y), Vector3.UP), at)


## Angle, dans le plan de l'écran, du segment a → b.
func _screen_angle(a: Vector3, b: Vector3) -> float:
	var c := _cam()
	return atan2((b - a).dot(c.y), (b - a).dot(c.x))


## Flamme dressée dont le pied est en « at ».
func _fire(at: Vector3, size: Vector2, dur: float, seed_: float, c1: Color = FIRE, c2: Color = GOLD) -> MeshInstance3D:
	return _panel(82, at + _cam().y * size.y * 0.5, size, dur, c1, c2, seed_)


func _fling(art: String, from: Vector3, to: Vector2, fly: float, scale: float, arc: float, trail: Array = []) -> void:
	var o := {"scale": scale, "arc": arc}
	if not trail.is_empty():
		o.merge({"trail": trail, "trail_n": 14, "trail_size": 0.13})
	sig.mover(NecroArt.get_tex(art), from, SpellSig.w3(to, 0.1), fly, o)


## Éclats de glace projetés tout autour.
func _shatter(at: Vector3, n: int, force: float) -> void:
	var frames: Array = []
	for i in range(4):
		frames.append(NecroArt.get_tex("chunk%d" % i))
	for i in range(n):
		var d := Vector2.from_angle(TAU * float(i) / float(n) + _r(-0.2, 0.2))
		sig.mover(frames[i % 4], at, SpellSig.w3(Vector2(at.x, -at.z) + d * force * _r(0.5, 1.1), 0.1), _r(0.35, 0.6), {"scale": _r(0.6, 1.3), "arc": _r(0.8, 2.2), "frames": frames if i % 2 == 0 else [frames[3], frames[2], frames[1], frames[0]], "spin": _r(0.04, 0.08)})


# ================================================================ Feu

## Étincelle : une allumette géante se frotte au sol jusqu'à sa cible, s'enflamme, et un chapelet de pétards claque.
func s_etincelle(ph: String, e: Dictionary) -> bool:
	if ph == "fireball":
		var from: Vector2 = e["from"]
		_start("etincelle", {"pos": e["to"], "r": e["r"]}, float(e["dur"]) + 1.35, {"a": from + ((e["to"] as Vector2) - from).normalized() * 0.5, "fly": float(e["dur"]), "hit": -1.0, "match": _blade("match0", 0.62, 1.2, Vector2(0.0, -21.0)), "pops": []})
		Snd.sfx("sw_spark", 0.0, 0.7, 0.05)
		return true
	if ph != "explosion":
		return false
	var s := _flying("etincelle")
	if s.is_empty():
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	s["hit"] = s["t"]
	s["flame"] = _fire(SpellSig.w3(pos, 0.5), Vector2(0.9, 1.3), 0.95, 3.0)
	ground(80, pos, Vector2.ONE * r * 2.3, 1.6, FIRE, GOLD, 2.0)
	fx._flash(SpellSig.w3(pos, 0.7), 2.4, GOLD, 0.12)
	for i in range(9): # la mèche s'enroule autour de la cible
		(s["pops"] as Array).append([_blade("cracker", 0.62, 1.2), pos + Vector2.from_angle(0.7 * float(i) + 0.3) * r * (0.62 + 0.075 * float(i)), 0.16 + 0.075 * float(i)])
	return true


func _u_etincelle(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var m := _held(s["match"])
	var hit := float(s["hit"])
	if hit < 0.0:
		var at := (s["a"] as Vector2).lerp(pos, minf(1.0, t / float(s["fly"])))
		_lay(m, SpellSig.w3(at + Vector2(0.06 * sin(t * 90.0), 0.0), 0.5), pos - (s["a"] as Vector2), Vector2.ONE * 1.25)
		for i in range(4):
			f._spark(at, 0.1, Vector3(_r(-2.5, 2.5), _r(1.5, 5.0), _r(0.0, 2.0)), HEAT[i % 2], _r(0.06, 0.13), 0.35, -12.0, 0.3)
		return
	var h := t - hit
	if m != null:
		# L'allumette saute, embrasée, et retombe.
		m.texture = NecroArt.get_tex("match1")
		var at := SpellSig.w3(pos, 0.5 + 5.2 * h - 7.0 * h * h)
		_turn(m, at, _screen_angle(SpellSig.w3(s["a"]), SpellSig.w3(pos)) - PI * 0.5 + 9.0 * h)
		m.visible = h < 0.78
		if is_instance_valid(s["flame"]):
			_aim(s["flame"], at + _cam().y * 0.55, 1.0 - smoothstep(0.55, 0.78, h))
	for c: Array in s["pops"]:
		var n := _held(c[0])
		if n == null:
			continue
		if h < float(c[2]):
			var k := minf(1.0, h / 0.12)
			var fuse := 1.0 - (float(c[2]) - h) * 3.0
			_turn(n, SpellSig.w3(pos.lerp(c[1], k), 0.3 + 0.9 * sin(k * PI) + 0.12 * absf(sin(h * 60.0)) * fuse), 0.5 * sin(float(c[2]) * 60.0) + 0.25 * sin(h * 70.0) * fuse, Vector2.ONE * (1.0 + 0.35 * maxf(0.0, fuse)))
		elif n.visible:
			n.visible = false
			var p: Vector2 = c[1]
			fx._flash(SpellSig.w3(p, 0.35), 1.5, GOLD, 0.1)
			sig.line("rays", {"pos": p, "r": 0.65, "n": 8, "dur": 0.16, "color": Color("ffd45a")})
			_drops(p, 8, 5.0, [HEAT[0], HEAT[1], Color(1.7, 0.3, 0.3)], 0.12)
			f._puff(p, 0.1, Vector3(0.0, 1.2, 0.0), 0.6, 0.4, 0.0, 0.2)
			f._shock_cam(0.14, _r(-0.4, 0.4), 0.08)
			Snd.sfx("shot_hit", -2.0, _r(1.2, 1.7), 0.02)


func _d_etincelle(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	# La trace du frottement rougeoie, puis s'éteint.
	var k := minf(1.0, t / float(s["fly"]))
	var cool := clampf((t - float(s["fly"])) / 0.7, 0.0, 1.0)
	if cool < 1.0:
		for i in range(int(34.0 * k)):
			var u := float(i) / 34.0
			n = _dot(mm, n, cap, SpellSig.w3((s["a"] as Vector2).lerp(s["pos"], u) + Vector2(0.05 * sin(float(i) * 2.4), 0.0), 0.06), 0.15 * (1.0 - cool), HEAT[0].lerp(HEAT[2], clampf((k - u) * 1.5 + cool, 0.0, 1.0)))
	return n


## Brasier : un bûcher de rondins se dresse et prend ; une salamandre court autour, et le feu enfle à chaque seconde.
func s_brasier(ph: String, e: Dictionary) -> bool:
	if ph != "blaze":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(81, pos, Vector2.ONE * r * 2.15, dur, FIRE, GOLD)
	var logs: Array = []
	for i in range(7):
		var a := TAU * float(i) / 7.0 + 0.35
		logs.append([_blade("log", 0.5, dur), Vector2(cos(a), sin(a)) * 0.62, 0.05 * float(i)])
	_start("brasier", e, dur, {"logs": logs, "newt": _blade("newt0", 0.58, dur), "beat": 0, "fires": []})
	fx._light(SpellSig.w3(pos, 1.4), FIRE, r * 3.0, 7.0, dur, 9.0)
	Snd.sfx("rubble", -4.0, 1.3, 0.05)
	return true


func _u_brasier(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var dur := float(s["dur"])
	var top := SpellSig.w3(pos, 1.35)
	var fall := smoothstep(dur - 0.5, dur - 0.15, t)
	for c: Array in s["logs"]:
		var k := clampf((t - float(c[2])) / 0.16, 0.0, 1.0)
		if k <= 0.0:
			continue
		var foot := SpellSig.w3(pos + (c[1] as Vector2) * (1.0 + 0.9 * fall), 0.05)
		var tip := top.lerp(foot + (foot - SpellSig.w3(pos)).normalized() * 1.2, fall)
		var drop := Vector3(0.0, 4.0 * (1.0 - k) * (1.0 - k), 0.0)
		_turn(_held(c[0]), foot.lerp(tip, 0.55) + drop, _screen_angle(foot, tip) + 2.0 * (1.0 - k), Vector2(1.0, 1.0 - smoothstep(dur - 0.15, dur, t)))
		if _once(s, "log%s" % c[2], float(c[2]) + 0.16):
			f._shock_cam(0.12, 0.0, 0.12)
			_drops(pos + (c[1] as Vector2), 4, 3.5, DIRT, 0.12)
			Snd.sfx("tree_fall" if float(c[2]) > 0.29 else "terre_hit", -10.0, 1.5, 0.02)
	if _once(s, "lit", 0.42):
		s["fires"] = [_fire(SpellSig.w3(pos, 0.1) - _cam().z * 0.1, Vector2(r * 1.5, 3.3), dur - 0.42, 1.0, Color("e8481a"), Color("ffb040")), _fire(SpellSig.w3(pos, 0.1) + _cam().z * 0.5, Vector2(r * 0.95, 2.1), dur - 0.42, 5.0)]
		_slam(pos, r, 0.6, GOLD, "feu", HEAT)
		Snd.sfx("wildfire", 1.0, 1.0, 0.1)
	var since := fposmod(t, 1.0)
	if t >= float(int(s["beat"]) + 1) and t < dur - 0.3:
		s["beat"] = int(s["beat"]) + 1
		f._shock_cam(0.25, 0.0, 0.2)
		_jolt(pos, r + 0.2, 0.55)
		_ring_puffs(pos, r * 0.7, 12, "feu", 0.7, 2.6)
		_drops(pos, 18, 7.0, HEAT, 0.15)
		Snd.sfx("feu_hit", -3.0, 0.8 + 0.06 * float(s["beat"]), 0.05)
	var big := 1.0 + (0.32 * exp(-since * 4.0) if t > 1.0 else 0.0)
	var i := 0
	for m in s["fires"]:
		var size := Vector2(r * 1.5, 3.3) if i == 0 else Vector2(r * 0.95, 2.1)
		_aim(m, SpellSig.w3(pos, 0.1) + _cam().z * (-0.1 if i == 0 else 0.5) + _cam().y * size.y * 0.5 * big, big)
		i += 1
	# La salamandre fait la ronde.
	var a := t * 3.6
	var d := Vector2(-sin(a), cos(a))
	var at := pos + Vector2(cos(a), sin(a)) * r * 0.95
	var newt := _held(s["newt"])
	if newt != null:
		newt.texture = NecroArt.get_tex("newt%d" % (int(t * 14.0) % 2))
		_lay(newt, SpellSig.w3(at, 0.42), d, Vector2.ONE * smoothstep(0.35, 0.6, t) * (1.0 - fall))
	s["acc"] = float(s["acc"]) + delta * 34.0
	while float(s["acc"]) >= 1.0 and t > 0.4:
		s["acc"] = float(s["acc"]) - 1.0
		f._spark(at - d * 0.5, 0.1, Vector3(_r(-0.5, 0.5), _r(1.0, 3.0), 0.0), HEAT[_rng.randi() % 3], _r(0.09, 0.2), 0.45, 1.0, 0.3)


## Mur de flammes : une allée de portiques s'embrase, l'un après l'autre, puis un souffle de feu la traverse.
func s_mur_flammes(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	ground(83, Vector2(x, (y0 + y1) * 0.5), Vector2(float(e["w"]) * 1.45, y1 - y0), 2.0, FIRE, GOLD)
	var gates: Array = []
	for i in range(8):
		gates.append([_blade("torii", 0.68, 2.0, Vector2(0.0, 26.0)), Vector2(x, lerpf(y0 + 0.7, y1 - 0.5, float(i) / 7.0)), 0.075 * float(i), 0])
	_start("mur_flammes", {"pos": Vector2(x, y0), "r": float(e["w"])}, 2.0, {"gates": gates, "y0": y0, "y1": y1})
	fx.feel._rumble_left = 0.6
	Snd.sfx("wildfire", 2.0, 0.9, 0.05)
	return true


func _u_mur_flammes(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var r := float(s["r"])
	var all: Array = s["gates"]
	for i in range(all.size()):
		var c: Array = all[i]
		var at: Vector2 = c[1]
		var k := t - float(c[2])
		if k < 0.0:
			continue
		if _once(s, "g%d" % i, float(c[2])):
			_fire(SpellSig.w3(at, 0.0) - _cam().z * 0.2, Vector2(r * 1.35, 1.35), 1.45 - 0.03 * float(i), float(i) * 1.7, Color("e8481a"), Color("ffe08a"))
			_ring_puffs(at, 0.3, 6, "feu", 0.7, 2.6)
			_drops(at, 8, 5.5, HEAT, 0.14)
			_jolt(at, 1.2, 0.8)
			f._shock_cam(0.2 + 0.03 * float(i), 0.2 if i % 2 == 0 else -0.2, 0.16)
			Snd.sfx("feu_hit", -4.0, 0.75 + 0.07 * float(i), 0.03)
		var out := smoothstep(1.42 + 0.04 * float(i), 1.62 + 0.04 * float(i), t)
		_turn(_held(c[0]), SpellSig.w3(at, -0.05), 0.05 * exp(-k * 7.0) * sin(k * 50.0) + 0.5 * out * (1.0 if i % 2 == 0 else -1.0), Vector2(1.0, _pop(k, 15.0) * (1.0 - out)))
	# Le souffle.
	var go := (t - 0.72) / 0.5
	if go > 0.0 and go < 1.0:
		var p := Vector2((s["pos"] as Vector2).x, lerpf(float(s["y0"]), float(s["y1"]), go))
		for i in range(5):
			f._puff(p + Vector2(_r(-0.4, 0.4), _r(-0.5, 0.2)), _r(0.2, 1.2), Vector3(_r(-0.7, 0.7), _r(0.2, 1.4), -6.0), _r(0.8, 1.5), _r(0.3, 0.5), 0.0, 0.5)
			f._spark(p, _r(0.2, 1.4), Vector3(_r(-2.0, 2.0), _r(0.5, 3.0), -9.0), HEAT[i % 2], _r(0.12, 0.24), 0.4, 0.0, 0.3)
	if _once(s, "rush", 0.72):
		f._shock_cam(0.7, 0.0, 0.8)
		Snd.sfx("roar_dragon", -1.0, 1.0, 0.05)
	if _once(s, "end", 1.22):
		_slam(Vector2((s["pos"] as Vector2).x, float(s["y1"]) - 0.4), 1.7, 0.7, GOLD, "feu", HEAT)
		Snd.sfx("feu_boom", 0.0, 0.9, 0.1)


## Comète : elle entre par le fond, boucle autour de la zone en y laissant sa double queue, et s'écrase en étoile.
func s_comete(ph: String, e: Dictionary) -> bool:
	if ph == "meteor":
		var fly := float(e["dur"])
		_start("comete", {"pos": e["to"], "r": e["r"]}, fly + 2.1, {"fly": fly, "hit": -1.0, "head": _blade("comet", 1.0, fly + 0.1)})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = fly
		Snd.sfx("star", 2.0, 0.5, 0.05)
		return true
	if ph != "explosion":
		return false
	var s := _flying("comete")
	if s.is_empty():
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	s["hit"] = s["t"]
	ground(84, pos, Vector2.ONE * r * 2.5, 2.1, Color("ff8a2a"), Color("a8e4ff"))
	_slam(pos, r, 1.0, SNOW, "feu", [HEAT[0], FROST[1], HEAT[1]])
	fx.feel._flash_next = 0.4 * fx.feel._veil(Color("ffd8a0"))
	fx._light(SpellSig.w3(pos, 1.2), Color("ffb060"), r * 3.0, 8.0, 0.9)
	for i in range(9):
		var d := Vector2.from_angle(TAU * float(i) / 9.0 + 0.2)
		_fling("star7", SpellSig.w3(pos, 0.6), pos + d * r * _r(1.0, 1.5), _r(0.4, 0.65), _r(0.7, 1.3), _r(1.4, 3.0), [Color("ffffff"), Color("ffd45a") if i % 2 == 0 else Color("8fdcff"), Color(1.0, 0.4, 0.1, 0.0)])
	Snd.sfx("feu_boom", 4.0, 0.65, 0.1)
	Snd.sfx("sw_glass", 0.0, 0.7, 0.1)
	return true


func _orbit(s: Dictionary, k: float) -> Vector3:
	var far := pow(1.0 - k, 0.75)
	var a := 1.1 + 8.2 * k
	return SpellSig.w3((s["pos"] as Vector2) + Vector2(cos(a), sin(a) * 0.9) * 5.6 * far, 0.35 + 3.4 * far)


func _u_comete(s: Dictionary, t: float, _delta: float) -> void:
	if float(s["hit"]) >= 0.0:
		var n := _held(s["head"])
		if n != null:
			n.visible = false
		return
	var k := pow(minf(1.0, t / float(s["fly"])), 1.25)
	var at := _orbit(s, k)
	_turn(_held(s["head"]), at, t * 9.0, Vector2.ONE * (0.75 + 0.75 * k))
	for i in range(3):
		fx.feel._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-1.5, 1.5), _r(-1.0, 1.5), _r(-1.0, 1.0)), HEAT[0] if i == 0 else FROST[i % 2], _r(0.1, 0.2), _r(0.4, 0.8), -1.0, 0.4)


func _d_comete(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var hit := float(s["hit"])
	var k := 1.0 if hit >= 0.0 else pow(minf(1.0, t / float(s["fly"])), 1.25)
	# Double queue, or et glace ; après l'impact elle est avalée par le cratère.
	var eaten := clampf((t - hit) / 0.45, 0.0, 1.0) if hit >= 0.0 else 0.0
	if eaten >= 1.0:
		return n
	var left := 0.92 * (1.0 - eaten)
	for j in range(96):
		var u := float(j) / 96.0
		var q := k - u * left
		if q < 0.0 or u * left > 0.92:
			break
		var p := _orbit(s, q)
		var thick := 0.42 * (1.0 - u) * (1.0 - eaten * 0.6)
		n = _dot(mm, n, cap, p + Vector3(0.0, 0.16 * (1.0 - u), 0.0), thick, Color(2.4, 2.1, 1.5).lerp(Color(1.7, 0.45, 0.12), minf(1.0, u * 1.6)))
		if j % 2 == 0:
			n = _dot(mm, n, cap, p - Vector3(0.0, 0.24 + 0.3 * u, 0.0), thick * 0.8, Color(1.6, 2.2, 2.5).lerp(Color(0.2, 0.5, 1.3), u))
	return n


## Pluie de météores : les sept étoiles de la Grande Ourse s'allument au ciel et tombent une à une ;
## leurs points de chute se relient en constellation, qui s'embrase.
const DIPPER := [Vector2(-3.1, 0.75), Vector2(-2.0, 0.95), Vector2(-1.1, 0.45), Vector2(-0.1, 0.1), Vector2(0.25, -0.95), Vector2(1.75, -0.85), Vector2(1.7, 0.35)]


func s_pluie_meteores(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var stars: Array = []
		for i in range(7):
			stars.append(_blade("star7", 0.95, 2.6))
		_start("pluie_meteores", e, 4.0, {"stars": stars, "sky": SpellSig.w3(e["pos"], 1.0) + _cam().y * 3.1, "shot": 0, "falls": []})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = 2.3
		Snd.sfx("star", 2.0, 0.8, 0.05)
		return false
	var s := _last("pluie_meteores")
	if s.is_empty():
		return false
	if ph == "meteor":
		var i := int(s["shot"]) % 7
		s["shot"] = int(s["shot"]) + 1
		var n := _held(s["stars"][i])
		if n != null:
			n.visible = false
		fx._flash(_star_at(s, i), 2.2, Color("fff6d0"), 0.12)
		sig.mover(NecroArt.get_tex("star7"), _star_at(s, i), SpellSig.w3(e["to"], 0.3), float(e["dur"]), {"scale": 2.3, "trail": [Color("ffffff"), Color("ffd060"), Color("ff6a1e"), Color(0.5, 0.1, 0.1, 0.0)], "trail_n": 46, "trail_life": 0.5, "trail_size": 0.24, "trail_v": 0.3})
		Snd.sfx("feu_proj", -3.0, 0.8 + 0.08 * float(i), 0.03)
		return true
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var k := (s["falls"] as Array).size()
	(s["falls"] as Array).append([pos, float(s["t"]), _blade("star7", 0.9, 4.0 - float(s["t"]))])
	ground(80, pos, Vector2.ONE * float(e["r"]) * 2.5, 4.0 - float(s["t"]), FIRE, GOLD, float(k) + 1.0)
	_slam(pos, float(e["r"]), 0.5, GOLD, "feu", HEAT)
	Snd.sfx("feu_boom", -2.0, 0.85 + 0.07 * float(k), 0.05)
	return true


func _star_at(s: Dictionary, i: int) -> Vector3:
	var b := _cam()
	var q: Vector2 = DIPPER[i]
	return (s["sky"] as Vector3) + (b.x * q.x + b.y * q.y) * 0.85


func _u_pluie_meteores(s: Dictionary, t: float, _delta: float) -> void:
	for i in range(7):
		if i >= int(s["shot"]):
			_turn(_held(s["stars"][i]), _star_at(s, i), 0.25 * sin(t * 3.0 + float(i)), Vector2.ONE * _pop(t - 0.035 * float(i), 16.0) * (1.0 + 0.2 * sin(t * 15.0 + float(i) * 2.0)))
	var falls: Array = s["falls"]
	var blaze := t - float(falls[-1][1]) - 0.3 if falls.size() >= int(s["shot"]) and falls.size() > 1 else -1.0
	for c: Array in falls:
		var k := t - float(c[1])
		_turn(_held(c[2]), SpellSig.w3(c[0], 0.55 + 0.1 * sin(k * 5.0)), k * 2.0, Vector2.ONE * (1.0 + 1.6 * exp(-k * 10.0) + 1.3 * exp(-absf(blaze) * 9.0)) * clampf((3.9 - t) / 0.3, 0.0, 1.0))
	if blaze > 0.0 and not s.has("blaze"):
		s["blaze"] = t
		for c: Array in falls:
			_drops(c[0], 12, 6.0, HEAT, 0.16)
			_ring_puffs(c[0], 0.2, 6, "feu", 0.7, 3.0)
			fx._flash(SpellSig.w3(c[0], 0.6), 2.0, GOLD, 0.14)
			_jolt(c[0], 1.4, 0.7)
		fx.feel._shock_cam(0.8, 0.0, 0.7)
		fx.feel._flash_next = 0.25 * fx.feel._veil(FIRE)
		Snd.sfx("surge_full", 2.0, 0.8, 0.05)


func _d_pluie_meteores(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	for i in range(int(s["shot"]), 6): # au ciel, les étoiles restantes restent liées
		n = _thread(mm, n, cap, _star_at(s, i), _star_at(s, i + 1), (t - 0.15 - 0.04 * float(i)) / 0.1, 0.0, 0.1, Color(1.3, 1.2, 0.9), Color(2.3, 2.1, 1.6), t)
	var falls: Array = s["falls"]
	var wide := 0.17 + (0.3 * exp(-(t - float(s["blaze"])) * 3.0) if s.has("blaze") else 0.0)
	for i in range(1, falls.size()):
		n = _thread(mm, n, cap, SpellSig.w3(falls[i - 1][0], 0.25), SpellSig.w3(falls[i][0], 0.25), (t - float(falls[i][1])) / 0.12, 0.0, wide * clampf((3.9 - t) / 0.4, 0.0, 1.0), Color(2.0, 0.8, 0.2), Color(2.4, 2.1, 1.3), t)
	return n


## Soleil noir : la pierre du soleil descend, ses anneaux tournent et se verrouillent ; le visage s'éveille et crache un feu noir.
func s_soleil_noir(ph: String, e: Dictionary) -> bool:
	if ph == "meteor":
		var fly := float(e["dur"])
		var r := float(e["r"])
		ground(87, e["to"], Vector2.ONE * r * 2.1, fly + 2.3, Color("e8a030"), GOLD, fly)
		_start("soleil_noir", {"pos": e["to"], "r": r}, fly + 2.3, {"fly": fly, "hit": -1.0, "disc": _panel(86, SpellSig.w3(e["to"], 14.0), Vector2.ONE * r * 1.7, fly + 1.5, Color("e8a030"), Color("fff0b8"), fly), "breath": null})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = fly + 1.0
		Snd.sfx("gong_day", 3.0, 0.5, 0.05)
		return true
	if ph != "explosion":
		return false
	var s := _flying("soleil_noir")
	if s.is_empty():
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	s["hit"] = s["t"]
	s["breath"] = _panel(85, SpellSig.w3(pos, 0.0), Vector2(r * 2.0, r * 1.2), 1.0, Color("ffb040"), Color("12030c"))
	_slam(pos, r, 1.0, GOLD, "feu", [HEAT[0], Color(0.08, 0.02, 0.06), HEAT[2]])
	fx.feel._flash_next = 0.45 * fx.feel._veil(Color("ff5a2a"))
	fx._light(SpellSig.w3(pos, 1.5), Color("ff5a2a"), r * 3.0, 8.0, 1.2)
	_ring_puffs(pos, r * 0.5, 26, "feu", 1.3, 7.0)
	Snd.sfx("feu_boom", 4.0, 0.5, 0.1)
	Snd.sfx("roar_demon", 2.0, 0.6, 0.05)
	return true


func _u_soleil_noir(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var fly := float(s["fly"])
	var hit := float(s["hit"])
	var b := _cam()
	var hang := SpellSig.w3(pos, 0.4) + b.y * r * 0.98 + b.z * 0.9
	var h := t - hit if hit >= 0.0 else -1.0
	var down := 1.0 - pow(1.0 - minf(1.0, t / (fly * 0.55)), 3.0)
	var shake := b.x * 0.07 * sin(t * 85.0) * float(h > 0.0 and h < 0.75)
	_aim(s["disc"], hang + b.y * 6.5 * (1.0 - down) + shake, (1.0 + 0.1 * exp(-absf(h) * 8.0)) * (1.0 - smoothstep(0.95, 1.4, h)))
	for i in range(3):
		if _once(s, "lock%d" % i, fly * (0.35 + 0.18 * float(i))):
			f._shock_cam(0.2 + 0.08 * float(i), 0.0, 0.16)
			Snd.sfx("forge_strike", -3.0, 0.55 + 0.14 * float(i), 0.02)
	if h < 0.0:
		for i in range(2):
			var d := Vector2.from_angle(_rng.randf() * TAU)
			f._spark(pos + d * r * _r(0.4, 1.0), 0.05, Vector3(-d.x, _r(2.0, 5.0), d.y), HEAT[1 + i % 2], _r(0.08, 0.17), 0.6, 0.0, 0.0)
		return
	if is_instance_valid(s["breath"]):
		# Feu noir ourlé d'or : il jaillit de la bouche et s'évase sur le sol.
		var mouth := hang - b.y * r * 0.1 + b.z * 0.1 + shake
		var foot := SpellSig.w3(pos - Vector2(0.0, r * 0.4), 0.0) + b.z * 0.3
		(s["breath"] as MeshInstance3D).global_transform = Transform3D(Basis(b.x, b.z, (foot - mouth) / (r * 1.2)), (mouth + foot) * 0.5)
	if h < 0.8:
		for i in range(4):
			var d := Vector2.from_angle(_rng.randf() * TAU)
			f._puff(pos + d * 0.5, 0.1, Vector3(d.x * _r(3.0, 7.0), _r(0.2, 1.5), -d.y * _r(3.0, 7.0)), _r(0.7, 1.3), _r(0.4, 0.6), 0.0, 0.3)
		if int(h * 7.0) != int(s.get("tick", -1)):
			s["tick"] = int(h * 7.0)
			f._shock_cam(0.4, _r(-0.4, 0.4), 0.3)
			_jolt(pos, r, 0.6)
	if _once(s, "shut", hit + 0.95):
		Snd.sfx("gong_day", 0.0, 0.7, 0.05)
		sig.line("shock", {"pos": pos, "r": r * 1.3, "dur": 0.6, "color": Color("ffb84a")})


## Terre brûlée : un petit volcan crève le sol, tonne, crache ses bombes, et sa lave coule jusqu'au bord.
func s_terre_brulee(ph: String, e: Dictionary) -> bool:
	if ph != "ground":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var lava := ground(88, pos, Vector2.ONE * r * 2.15, 3.2, FIRE, GOLD, 0.38)
	lava.position.y = 0.13 # au-dessus des braises du terrain, qui prennent le relais ensuite
	(lava.material_override as ShaderMaterial).render_priority = 0
	_start("terre_brulee", e, 3.2, {"cone": _blade("volcano", 0.56, 2.6, Vector2(0.0, 25.0))})
	fx._light(SpellSig.w3(pos, 1.6), FIRE, r * 2.6, 7.0, 2.6, 7.0)
	fx.feel._rumble_left = 0.9
	Snd.sfx("quake", 0.0, 1.2, 0.05)
	return true


func _u_terre_brulee(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var b := _cam()
	var boom := 0.38
	var up := _pop(t, 9.0) * (1.0 - smoothstep(2.1, 2.55, t))
	var shake := 0.05 * sin(t * 88.0) * (1.0 if t < 1.7 else 0.0)
	var cone := _held(s["cone"])
	_turn(cone, SpellSig.w3(pos, -0.02) + b.x * shake, 0.0, Vector2(1.0 + 0.1 * exp(-absf(t - boom) * 12.0), up * (1.0 + 0.16 * exp(-absf(t - boom) * 12.0))))
	var mouth := SpellSig.w3(pos, 0.0) + b.y * 45.0 * 0.56 * SpellFx.TEXEL * up
	if _once(s, "rise", 0.0):
		_ring_puffs(pos, 0.7, 14, "physique", 0.8, 3.0)
		_drops(pos, 16, 5.0, DIRT, 0.16)
	if _once(s, "boom", boom):
		_slam(pos, r, 0.85, GOLD, "feu", HEAT)
		fx._flash(mouth, 3.4, GOLD, 0.14)
		s["jet"] = _fire(mouth - b.y * 0.15 + b.z * 0.08, Vector2(1.5, 2.7), 1.4, 4.0)
		Snd.sfx("feu_boom", 3.0, 0.6, 0.1)
	if t > boom and t < 1.7:
		for i in range(3):
			f._spark(Vector2(mouth.x, -mouth.z), mouth.y, Vector3(_r(-2.6, 2.6), _r(4.0, 9.0), _r(-2.0, 2.0)), HEAT[_rng.randi() % 3], _r(0.12, 0.26), _r(0.7, 1.1), -13.0, 0.2)
	for i in range(7):
		var a := TAU * float(i) * 0.382 + 0.5
		var to := pos + Vector2(cos(a), sin(a)) * r * (0.62 + 0.3 * float(i % 2))
		if _once(s, "bomb%d" % i, boom + 0.05 + 0.13 * float(i)):
			_fling("bomb", mouth, to, 0.5, 0.55, 2.2, [Color("ffd060"), Color("ff6a1e"), Color(0.25, 0.15, 0.15, 0.0)])
			Snd.sfx("feu_proj", -6.0, 0.7 + 0.05 * float(i), 0.03)
		if _once(s, "land%d" % i, boom + 0.55 + 0.13 * float(i)):
			_ring_puffs(to, 0.1, 7, "feu", 0.7, 2.6)
			_drops(to, 10, 5.0, [HEAT[1], DIRT[0], HEAT[0]], 0.15)
			_jolt(to, 1.0, 0.7)
			f._shock_cam(0.22, 0.3 * cos(a), 0.18)
			Snd.sfx("feu_hit", -3.0, _r(0.7, 0.9), 0.03)


# ================================================================ Givre

## Éclat de givre : une hirondelle de glace fond sur la cible et s'y brise en rosace ; trois petites s'en envolent.
func s_eclat_givre(ph: String, e: Dictionary) -> bool:
	if ph == "fireball":
		_start("eclat_givre", {"pos": e["to"], "r": e["r"]}, float(e["dur"]) + 1.5, {"from": _tip(e), "fly": float(e["dur"]), "hit": -1.0, "bird": _blade("swallow0", 0.72, 2.0), "brood": []})
		Snd.sfx("givre_proj", -2.0, 1.3, 0.05)
		return true
	if ph != "explosion":
		return false
	var s := _flying("eclat_givre")
	if s.is_empty():
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	s["hit"] = s["t"]
	ground(89, pos, Vector2.ONE * r * 2.6, 1.5, ICE, SNOW)
	_slam(pos, r, 0.45, SNOW, "givre", FROST)
	fx._flash(SpellSig.w3(pos, 0.6), 2.2, SNOW, 0.12)
	for i in range(7):
		var d := Vector2.from_angle(TAU * float(i) / 7.0)
		_fling("feather", SpellSig.w3(pos, 0.7), pos + d * r * _r(0.6, 1.1), _r(0.5, 0.85), 0.55, _r(0.7, 1.4))
	for i in range(3):
		(s["brood"] as Array).append(_blade("swallow0", 0.34, 1.5))
	Snd.sfx("sw_glass", 1.0, 1.2, 0.05)
	return true


func _u_eclat_givre(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var bird := _held(s["bird"])
	var hit := float(s["hit"])
	if hit < 0.0:
		var k := minf(1.0, t / float(s["fly"]))
		var a: Vector3 = s["from"]
		var b := SpellSig.w3(pos, 0.4)
		var at := a.lerp(b, k) + Vector3(0.7 * sin(k * PI), 0.9 * sin(k * PI), 0.0)
		if bird != null:
			bird.texture = NecroArt.get_tex("swallow%d" % (1 if k > 0.45 else 0))
			_turn(bird, at, _screen_angle(a, b) - PI * 0.5 - 0.5 * cos(k * PI))
		for i in range(3):
			fx.feel._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-0.8, 0.8), _r(-0.6, 0.6), 0.0), FROST[i], _r(0.08, 0.16), 0.4, -1.0, 0.4)
		return
	if bird != null:
		bird.visible = false
	var h := t - hit
	for i in range((s["brood"] as Array).size()):
		var n := _held(s["brood"][i])
		var k := h / 1.35
		if n == null or k >= 1.0:
			continue
		var a := TAU * float(i) / 3.0 + 6.5 * k
		var at := SpellSig.w3(pos + Vector2(cos(a), sin(a)) * float(s["r"]) * (0.3 + 1.3 * k), 0.5 + 4.2 * k * k)
		var ahead := SpellSig.w3(pos + Vector2(cos(a + 0.2), sin(a + 0.2)) * float(s["r"]) * (0.33 + 1.3 * k), 0.6 + 4.2 * k * k)
		n.texture = NecroArt.get_tex("swallow%d" % (int(h * 14.0 + float(i)) % 2))
		_turn(n, at, _screen_angle(at, ahead) - PI * 0.5, Vector2.ONE * minf(1.0, h * 8.0) * (1.0 - smoothstep(0.8, 1.0, k)))
		fx.feel._spark(Vector2(at.x, -at.z), at.y, Vector3(0.0, -0.4, 0.0), FROST[i], 0.1, 0.45, -1.0, 0.2)


## Pluie de givre : un nuage s'installe et la pluie gèle ; les stalactites qui pendent dessous tombent à chaque seconde.
func s_pluie_de_givre(ph: String, e: Dictionary) -> bool:
	if ph != "rain":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	ground(90, e["pos"], Vector2.ONE * r * 2.15, dur + 0.3, ICE, SNOW, dur - 0.7)
	var teeth: Array = []
	for i in range(5):
		teeth.append(_blade("icicle", 0.5, dur + 0.3, Vector2(0.0, -24.0)))
	_start("pluie_de_givre", e, dur + 0.3, {"cloud": _blade("cloud", 0.42 * r, dur + 0.3), "teeth": teeth, "end": dur})
	Snd.sfx("givre_cast", 0.0, 0.8, 0.05)
	return true


func _u_pluie_de_givre(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var b := _cam()
	var beat := fposmod(t, 1.0)
	var cy := int(t)
	var sky := SpellSig.w3(pos, 0.6) + b.y * 3.7 + b.x * 0.12 * sin(t * 1.7)
	var puff := _pop(t, 9.0) * (1.0 - smoothstep(end - 0.05, end + 0.25, t))
	_turn(_held(s["cloud"]), sky + b.z * 0.2, 0.0, Vector2(puff * (1.0 + 0.05 * sin(t * 6.0)), puff * (1.0 - 0.13 * exp(-beat * 8.0) * float(cy > 0))))
	for i in range(5):
		var n := _held(s["teeth"][i])
		if n == null:
			continue
		var x := (float(i) - 2.0) * 0.38 * r
		var at := pos + Vector2(x, r * 0.5 * sin(float(i) * 2.4 + float(cy) * 1.7))
		var root := sky + b.x * x - b.y * 0.42 * r * 0.75
		# Pousse pendant 0,7 s, tremble, puis tombe.
		var drop := clampf((beat - 0.72 - 0.03 * float(i)) / 0.16, 0.0, 1.0)
		var tip := SpellSig.w3(at, 1.35)
		n.visible = t < end - 0.05 and drop < 1.0
		if n.visible:
			_turn(n, root.lerp(tip, drop * drop) + b.x * 0.03 * sin(t * 80.0) * float(beat > 0.55 and drop <= 0.0), 0.0, Vector2(minf(1.0, beat * 2.5), smoothstep(0.0, 0.7, beat)))
		if _once(s, "fall%d_%d" % [cy, i], float(cy) + 0.88 + 0.03 * float(i)) and t < end:
			_ring_puffs(at, 0.1, 5, "givre", 0.55, 2.4)
			_drops(at, 9, 5.0, FROST, 0.13)
			_jolt(at, 0.9, 0.7)
			f._shock_cam(0.17, 0.08 * float(i - 2), 0.14)
			if i % 2 == 0:
				Snd.sfx("givre_hit", -4.0, 1.0 + 0.1 * float(i), 0.03)


func _d_pluie_de_givre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var r := float(s["r"])
	var pos: Vector2 = s["pos"]
	var frozen := smoothstep(0.4, float(s["end"]) - 0.6, t)
	if t > float(s["end"]) or t < 0.15:
		return n
	for i in range(64):
		var a := float(i) * 2.399
		var p := pos + Vector2(cos(a), sin(a)) * r * sqrt((float(i) + 0.5) / 64.0)
		var k := fposmod(t * (1.7 - 0.6 * frozen) + float(i) * 0.377, 1.0)
		var h := 3.6 * (1.0 - k)
		n = _dot(mm, n, cap, SpellSig.w3(p, h), 0.09 + 0.05 * frozen, FROST[0] if i % 3 == 0 else FROST[1])
		if frozen < 0.6: # gouttes filantes, puis grésil
			n = _dot(mm, n, cap, SpellSig.w3(p, h + 0.13), 0.06, FROST[2])
	return n


## Prison de glace : une boule à neige se referme sur le groupe ; on la secoue deux fois, puis le verre éclate.
func s_prison_glace(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(93, pos, Vector2.ONE * r * 2.1, 2.6, ICE, SNOW)
	_start("prison_glace", e, 2.6, {"ball": _panel(91, SpellSig.w3(pos, -9.0), Vector2.ONE * r * 2.5, 2.05, Color("a8e0ff"), Color("4a9ad8"), 2.0), "foot": _blade("plinth", r * 0.46, 2.3)})
	Snd.sfx("givre_cast", 1.0, 1.1, 0.05)
	return true


func _u_prison_glace(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var b := _cam()
	var sway := 0.0
	for at: float in [0.6, 1.15]:
		if t > at and t < at + 0.4:
			sway = 0.3 * sin((t - at) / 0.4 * TAU * 2.0) * (1.0 - (t - at) / 0.4)
	var mid := SpellSig.w3(pos, 0.0) + b.y * r * 0.62 + b.z * r * 1.05 + b.x * sway * r
	_aim(s["ball"], mid, 1.0 + 0.05 * exp(-absf(t - 0.12) * 16.0))
	var foot := _held(s["foot"])
	if foot != null:
		foot.modulate = Color.WHITE
		_turn(foot, mid - b.y * r * 1.28 + b.z * 0.1, 0.0, Vector2(1.0, _pop(t, 15.0) * (1.0 - smoothstep(2.05, 2.25, t))))
	if _once(s, "shut", 0.1):
		_slam(pos, r, 0.45, SNOW, "givre", FROST)
		Snd.sfx("sw_ping", 2.0, 0.8, 0.05)
	for i in range(2):
		if _once(s, "shake%d" % i, 0.6 + 0.55 * float(i)):
			_jolt(pos, r + 0.2, 0.9)
			f._shock_cam(0.3, 0.6 if i == 0 else -0.6, 0.0)
			Snd.sfx("sw_rattle", -3.0, 1.3, 0.05)
	if _once(s, "crack", 1.5):
		Snd.sfx("givre_hit", 0.0, 1.5, 0.05)
	if _once(s, "burst", 2.0):
		_slam(pos, r * 1.1, 0.75, SNOW, "givre", FROST)
		fx._flash(mid, 3.4, SNOW, 0.12)
		_shatter(mid, 12, r * 1.7)
		for i in range(40):
			var d := Vector2.from_angle(_rng.randf() * TAU)
			var p := mid + (b.x * d.x + b.y * d.y) * r * 1.2
			f._spark(Vector2(p.x, -p.z), maxf(0.1, p.y), (b.x * d.x + b.y * d.y) * _r(1.0, 5.0), FROST[i % 2], _r(0.1, 0.22), _r(0.5, 0.9), -8.0, 0.4)
		Snd.sfx("sw_glass", 4.0, 0.9, 0.05)


## Lance de glace : elle se forge en l'air, enfile cinq anneaux de givre d'un trait et se plante au fond de la colonne.
func s_lance_glace(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	_start("lance_glace", {"pos": Vector2(x, (y0 + y1) * 0.5), "r": float(e["w"])}, 1.95, {"x": x, "y0": y0, "y1": y1, "stop": maxf(y0 + 3.0, minf(y1, BattleSim.H) - 3.6), "lance": _blade("icelance", 0.5, 1.95, Vector2(0.0, -52.0)), "at": y0})
	for i in range(12):
		var d := Vector2.from_angle(TAU * float(i) / 12.0)
		fx.feel._spark(Vector2(x, y0 + 0.4) + d * 1.6, 0.9 + d.y * 0.8, Vector3(-d.x, -d.y * 0.5, 0.0) * 1.6 / 0.2, FROST[i % 2], 0.16, 0.2, 0.0, 0.0)
	Snd.sfx("givre_cast", 0.0, 1.3, 0.05)
	return true


const FORGE := 0.2
const DASH := 0.3


func _ring_y(s: Dictionary, i: int) -> float:
	return lerpf(float(s["y0"]) + 1.6, float(s["stop"]) - 0.6, float(i) / 4.0)


func _u_lance_glace(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var x := float(s["x"])
	var y0 := float(s["y0"])
	var y1 := float(s["y1"])
	var w := float(s["r"])
	var lance := _held(s["lance"])
	var go := clampf((t - FORGE) / DASH, 0.0, 1.0)
	var y := lerpf(y0 + 1.6, float(s["stop"]), go * go)
	s["at"] = y if t > FORGE else y0 - 9.0
	if go < 1.0:
		_lay(lance, SpellSig.w3(Vector2(x, y - 0.35 * sin(minf(1.0, t / FORGE) * PI * 0.5) * float(go <= 0.0)), 0.95), Vector2(0.0, 1.0), Vector2.ONE * _pop(t, 16.0) * Vector2(1.0, 1.0 + 0.3 * go))
	else:
		var h := t - FORGE - DASH
		_turn(lance, SpellSig.w3(Vector2(x, float(s["stop"])), 0.05), PI + 0.35 + 0.22 * sin(h * 42.0) * exp(-h * 6.0), Vector2.ONE * (1.0 - smoothstep(1.2, 1.35, h)))
	if _once(s, "go", FORGE):
		ground(92, Vector2(x, (y0 + y1) * 0.5), Vector2(w * 2.1, y1 - y0), 1.75, ICE, SNOW, DASH)
		f._shock_cam(0.4, 0.0, -0.5)
		Snd.sfx("givre_proj", 3.0, 0.7, 0.05)
	if go > 0.0 and go < 1.0:
		for i in range(5):
			f._spark(Vector2(x + _r(-0.4, 0.4), y - _r(0.0, 1.4)), _r(0.3, 1.3), Vector3(_r(-2.5, 2.5), _r(0.0, 2.5), 2.0), FROST[i % 3], _r(0.1, 0.2), 0.5, -4.0, 0.3)
	for i in range(5):
		if y >= _ring_y(s, i) and go > 0.0 and not s.has("ring%d" % i):
			s["ring%d" % i] = t
			var p := Vector2(x, _ring_y(s, i))
			_drops(p, 9, 5.0, FROST, 0.14)
			_jolt(p, 1.4, 1.0)
			f._shock_cam(0.22 + 0.06 * float(i), 0.0, 0.2)
			Snd.sfx("sw_ping", -3.0, 0.9 + 0.16 * float(i), 0.02)
	if _once(s, "stuck", FORGE + DASH):
		_slam(Vector2(x, float(s["stop"])), 1.6, 0.8, SNOW, "givre", FROST)
		Snd.sfx("givre_boom", 1.0, 0.8, 0.05)
	if _once(s, "break", FORGE + DASH + 1.2):
		_shatter(SpellSig.w3(Vector2(x, float(s["stop"])), 1.4), 8, 1.7)
		Snd.sfx("sw_glass", 0.0, 1.1, 0.05)


func _d_lance_glace(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	# Anneaux dressés en travers de la colonne : ils attendent la lance, puis s'ouvrent en grand.
	for i in range(5):
		var born_ := t - 0.03 * float(i)
		var hit := t - float(s["ring%d" % i]) if s.has("ring%d" % i) else -1.0
		if born_ < 0.0 or hit > 0.55:
			continue
		var rad := 0.72 * _pop(born_, 16.0) + (2.6 * hit * exp(-hit * 1.5) if hit > 0.0 else 0.0)
		var size := 0.17 * (1.0 - maxf(0.0, hit) / 0.55)
		for j in range(26):
			var a := TAU * float(j) / 26.0 + t * 2.0
			var y := 0.95 + sin(a) * rad
			if y > 0.05:
				n = _dot(mm, n, cap, SpellSig.w3(Vector2(float(s["x"]) + cos(a) * rad, _ring_y(s, i) + maxf(0.0, hit) * 1.5), y), size * (1.4 if j % 5 == 0 else 1.0), FROST[0] if j % 5 == 0 or hit > 0.0 else FROST[1])
	return n


## Blizzard : Borée, le visage du vent du nord des vieilles cartes, gonfle ses joues et souffle ; la neige s'amoncelle.
func s_blizzard(ph: String, e: Dictionary) -> bool:
	if ph != "rain":
		return false
	var dur := float(e["dur"])
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(93, pos, Vector2.ONE * r * 2.1, dur + 0.3, ICE, SNOW)
	_start("blizzard", e, dur + 0.3, {"face": _blade("boreas0", 0.24 * r, dur + 0.3), "end": dur, "blow": 0.0})
	Snd.sfx("tempete_cast", 1.0, 0.7, 0.05)
	return true


const BREATH := 1.2 ## un souffle de Borée : 0,42 s d'inspiration, puis il expire


func _boreas_at(s: Dictionary, t: float) -> Vector3:
	var b := _cam()
	return SpellSig.w3((s["pos"] as Vector2) + Vector2(0.45 * sin(t * 0.9), float(s["r"]) * 0.75), 1.2) + b.y * 1.5 + b.z * 0.3


func _u_blizzard(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var b := _cam()
	var q := fposmod(t, BREATH)
	var blowing := q > 0.42 and t < end - 0.1
	s["blow"] = smoothstep(0.42, 0.55, q) * (1.0 - smoothstep(1.05, 1.2, q)) if t < end - 0.1 else 0.0
	var face := _held(s["face"])
	if face != null:
		face.texture = NecroArt.get_tex("boreas1" if blowing else "boreas0")
		var swell := 1.0 + (0.2 * smoothstep(0.0, 0.4, q) if not blowing else 0.12 * exp(-(q - 0.42) * 5.0))
		var on := _pop(t, 8.0) * (1.0 - smoothstep(end - 0.1, end + 0.25, t))
		_turn(face, _boreas_at(s, t) + b.x * 0.05 * sin(t * 70.0) * float(s["blow"]) - b.y * 0.16 * float(s["blow"]), 0.05 * sin(t * 1.7), Vector2(on * swell, on * (2.0 - swell if blowing else swell)))
	var c := int(t / BREATH)
	if _once(s, "in%d" % c, float(c) * BREATH + 0.02):
		Snd.sfx("sw_air", -2.0, 0.6, 0.05)
	if t < end - 0.3 and _once(s, "out%d" % c, float(c) * BREATH + 0.43):
		f._shock_cam(0.42, 0.0, 0.5)
		f._gust(pos, 1.0)
		_jolt(pos, r + 0.2, 0.9)
		_ring_puffs(pos, r * 0.6, 16, "givre", 0.8, 4.0)
		Snd.sfx("tempete_boom", 0.0, 1.0 + 0.06 * float(c), 0.05)
	if _once(s, "end", end):
		_ring_puffs(pos, r * 0.7, 18, "givre", 0.9, 3.4)
		_drops(pos, 20, 5.0, FROST, 0.15)


func _d_blizzard(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	if t > end:
		return n
	var b := _cam()
	var mouth := _boreas_at(s, t) - b.y * 0.24 * r * SpellFx.TEXEL * 15.0
	var blow := float(s["blow"])
	# Le souffle : un cône de traits qui part de la bouche et balaie la zone.
	if blow > 0.05:
		for i in range(96):
			var k := fposmod(t * 2.3 + float(i) * 0.618, 1.0)
			var side := sin(float(i) * 12.9)
			var to := SpellSig.w3(pos + Vector2(side * r, -r * (0.35 + 0.6 * absf(cos(float(i) * 7.1)))), 0.25)
			var p := mouth.lerp(to, k) + b.x * 0.18 * sin(k * 9.0 + float(i))
			n = _dot(mm, n, cap, p, (0.14 + 0.2 * k) * blow, FROST[0] if i % 3 != 0 else FROST[1])
			n = _dot(mm, n, cap, mouth.lerp(to, maxf(0.0, k - 0.04)) + b.x * 0.18 * sin(k * 9.0 + float(i)), (0.1 + 0.12 * k) * blow, FROST[1])
	# Flocons en tourbillon dans toute la zone.
	for i in range(72):
		var u := float(i) / 72.0
		var a := float(i) * 2.399 + t * (2.6 - 1.2 * u)
		var h := fposmod(2.6 * u * 3.0 - t * (0.9 + u), 2.6)
		n = _dot(mm, n, cap, SpellSig.w3(pos + Vector2(cos(a), sin(a)) * r * sqrt(u) * 1.02, h + 0.1), (0.09 + 0.06 * float(i % 3)) * minf(1.0, t * 3.0), FROST[0])
	return n


## Hiver éternel : un palais de glace s'élève tour après tour sur sa rosace, une aurore boréale se déploie, puis tout vole en neige.
func s_hiver_eternel(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var b := _cam()
	ground(95, pos, Vector2.ONE * r * 2.1, 3.3, Color("3f9ae0"), Color("a8e8ff"))
	var towers: Array = [[_blade("spire2", 0.6, 3.1, Vector2(0.0, 57.0)), pos + Vector2(0.0, r * 0.18), 0.42]]
	for i in range(8):
		var a := PI * 0.5 + TAU * (float(i) + 0.5) / 8.0
		towers.append([_blade("spire%d" % (i % 2), 0.52, 3.1, Vector2(0.0, 27.0 if i % 2 == 1 else 38.0)), pos + Vector2(cos(a), sin(a) * 0.92) * r * 0.8, 0.05 * float(i)])
	_start("hiver_eternel", e, 3.3, {"towers": towers, "sky": _panel(94, SpellSig.w3(pos, 0.5) + b.y * r * 1.75 - b.z * 0.5, Vector2(r * 3.0, r * 1.5), 3.0, Color("4af0c0"), Color("7a6af8"))})
	_slam(pos, r, 0.75, SNOW, "givre", FROST)
	fx.feel._flash_next = 0.3 * fx.feel._veil(ICE)
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = 2.6
	fx._light(SpellSig.w3(pos, 2.5), Color("7ae0ff"), r * 2.8, 6.0, 2.7, 2.0)
	Snd.sfx("givre_boom", 3.0, 0.6, 0.05)
	return true


func _u_hiver_eternel(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var down := 2.62
	var i := 0
	for c: Array in s["towers"]:
		var k := t - float(c[2])
		if k > 0.0:
			var n := _held(c[0])
			if n != null:
				n.modulate = Color.WHITE * (1.0 + 0.8 * exp(-k * 5.0) + 0.6 * smoothstep(down - 0.35, down, t))
				n.modulate.a = 1.0
			_turn(n, SpellSig.w3(c[1], -0.05), 0.03 * exp(-k * 5.0) * sin(k * 45.0), Vector2(1.0, _pop(k, 11.0)))
			if n != null and t >= down:
				n.visible = false
			if _once(s, "up%d" % i, float(c[2])):
				_ring_puffs(c[1], 0.2, 6, "givre", 0.6, 2.4)
				_drops(c[1], 7, 5.0, FROST, 0.13)
				f._shock_cam(0.3 if i > 0 else 0.7, 0.2 if i % 2 == 0 else -0.2, 0.2)
				Snd.sfx("sw_ping" if i > 0 else "givre_boom", -3.0, 0.7 + 0.1 * float(i), 0.02)
		i += 1
	if _once(s, "aurora", 0.7):
		Snd.sfx("purif_cast", 0.0, 0.7, 0.05)
	if t > 0.6 and t < down and _rng.randf() < 0.5:
		var d := Vector2.from_angle(_rng.randf() * TAU) * r * _rng.randf()
		f._spark(pos + d, 3.4, Vector3(_r(-0.3, 0.3), -1.1, 0.0), FROST[0], _r(0.08, 0.15), 2.0, 0.0, 0.0)
	if _once(s, "fall", down):
		_slam(pos, r, 0.95, SNOW, "givre", FROST)
		f._flash_next = 0.3 * f._veil(SNOW)
		for c: Array in s["towers"]:
			_shatter(SpellSig.w3(c[1], 1.6), 4, 1.6)
			_drops(c[1], 12, 6.0, FROST, 0.17)
		Snd.sfx("sw_glass", 4.0, 0.6, 0.05)
		Snd.sfx("avalanche", 0.0, 1.2, 0.1)


## Tombeau de glace : l'arène devient un lac gelé ; un glacier en jaillit, le mammouth qui y dort ouvre l'œil, et tout éclate.
func s_tombeau_glace(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(96, pos, Vector2.ONE * r * 2.0, 3.9, ICE, SNOW)
	_start("tombeau_glace", e, 3.9, {"berg": _blade("glacier0", 0.66, 2.6, Vector2(0.0, 52.0)), "base": Vector2(clampf(pos.x, 2.4, 6.6), minf(pos.y + 1.5, BattleSim.H - 4.5)), "teeth": []})
	_slam(pos, r * 0.6, 0.8, SNOW, "givre", FROST)
	fx.feel._flash_next = 0.35 * fx.feel._veil(ICE)
	fx.feel._rumble_left = 1.0
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = 2.3
	Snd.sfx("givre_boom", 4.0, 0.45, 0.1)
	return true


func _u_tombeau_glace(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var base: Vector2 = s["base"]
	var r := float(s["r"])
	var b := _cam()
	var wake := 1.45
	var burst_ := 2.15
	var berg := _held(s["berg"])
	if berg != null:
		var angry := smoothstep(wake, burst_, t)
		berg.texture = NecroArt.get_tex("glacier1" if t > wake else "glacier0")
		_turn(berg, SpellSig.w3(base, -0.05) + b.x * (0.05 * exp(-t * 3.0) + 0.09 * angry) * sin(t * 90.0), 0.0, Vector2(1.0 + 0.05 * angry * sin(t * 40.0), _pop(t - 0.2, 7.5)))
		berg.visible = t > 0.2 and t < burst_
	if _once(s, "rise", 0.2):
		_ring_puffs(base, 1.4, 22, "givre", 1.1, 4.5)
		_drops(base, 34, 8.0, FROST, 0.2)
		f._shock_cam(0.9, 0.0, 0.9)
		Snd.sfx("quake", 2.0, 0.8, 0.1)
	if _once(s, "wake", wake):
		fx._flash(SpellSig.w3(base, 0.0) + b.y * 2.0 - b.x * 0.75, 2.2, Color("ffd060"), 0.2)
		f._shock_cam(0.6, 0.0, -0.4)
		Snd.sfx("roar_bear", 4.0, 0.5, 0.05)
	for i in range(5):
		if _once(s, "stomp%d" % i, wake + 0.14 * float(i)):
			f._shock_cam(0.2 + 0.08 * float(i), 0.4 if i % 2 == 0 else -0.4, 0.15)
			_shatter(SpellSig.w3(base, 0.8 + 0.3 * float(i)) + b.x * (1.7 if i % 2 == 0 else -2.0) + b.z * 0.4, 3, 1.5)
			Snd.sfx("givre_hit", -1.0, 0.6 + 0.12 * float(i), 0.03)
	if _once(s, "burst", burst_):
		_slam(base, r * 0.8, 1.0, SNOW, "givre", FROST)
		f._flash_next = 0.5 * f._veil(SNOW)
		_shatter(SpellSig.w3(base, 1.8), 18, 4.2)
		fx._light(SpellSig.w3(base, 2.0), ICE, 12.0, 8.0, 0.9)
		_ring_puffs(base, 1.0, 26, "givre", 1.4, 8.0)
		Snd.sfx("sw_glass", 5.0, 0.45, 0.05)
		Snd.sfx("avalanche", 3.0, 0.8, 0.1)
		# Trois vagues de pics partent vers les bords.
		for k in range(3):
			for i in range(9):
				var a := TAU * (float(i) + 0.5 * float(k % 2)) / 9.0
				var p := base + Vector2(cos(a), sin(a)) * (1.7 + 1.35 * float(k))
				if p.x > 0.2 and p.x < BattleSim.W - 0.2 and p.y > BattleSim.BARRIER_Y + 0.5 and p.y < BattleSim.H - 0.3:
					(s["teeth"] as Array).append([_blade("icicle", 0.5 + 0.12 * float(k), 1.7, Vector2(0.0, -24.0)), p, burst_ + 0.09 * float(k + 1), 0.35 * cos(a)])
	for c: Array in s["teeth"]:
		var k := t - float(c[2])
		if k > 0.0:
			_turn(_held(c[0]), SpellSig.w3(c[1], -0.05), PI - float(c[3]), Vector2(1.0, _pop(k, 17.0) * (1.0 - smoothstep(3.35, 3.65, t))))
			if k - delta <= 0.0:
				_drops(c[1], 4, 4.5, FROST, 0.13)
				_jolt(c[1], 0.9, 0.6)


## Banquise : les plaques montent et s'emboîtent ; trois manchots traversent sur le ventre, se redressent, saluent et plongent.
func s_banquise(ph: String, e: Dictionary) -> bool:
	if ph != "ground":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(97, pos, Vector2.ONE * r * 2.1, 3.3, ICE, SNOW)
	var birds: Array = []
	for i in range(3):
		var dir := 1.0 if i % 2 == 0 else -1.0
		var y := pos.y + r * (0.42 - 0.42 * float(i))
		var half := r * sqrt(1.0 - pow(0.42 - 0.42 * float(i), 2.0)) * 0.82
		birds.append([_blade("penguin0", 0.62, 3.3, Vector2(0.0, 11.0)), Vector2(pos.x - dir * half, y), Vector2(pos.x + dir * half * 0.72, y - 0.25), dir, 0.55 + 0.17 * float(i)])
	_start("banquise", e, 3.3, {"birds": birds})
	_slam(pos, r, 0.4, SNOW, "givre", FROST)
	Snd.sfx("givre_boom", 0.0, 0.9, 0.05)
	return true


func _u_banquise(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	for i in range(6):
		if _once(s, "floe%d" % i, 0.08 + 0.09 * float(i)):
			var d := Vector2.from_angle(float(i) * 2.4) * r * (0.2 + 0.13 * float(i))
			_drops(pos + d, 6, 4.0, FROST, 0.13)
			_ring_puffs(pos + d, 0.2, 5, "givre", 0.5, 1.8)
			f._shock_cam(0.12, 0.0, 0.12)
			Snd.sfx("givre_hit", -7.0, 0.7 + 0.1 * float(i), 0.03)
	for c: Array in s["birds"]:
		var n := _held(c[0])
		var k := (t - float(c[4])) / 0.75
		if n == null or k < 0.0:
			continue
		var a: Vector2 = c[1]
		var b: Vector2 = c[2]
		var dir := float(c[3])
		var key := str(c[4])
		n.flip_h = dir < 0.0
		if k < 1.0:
			# Il jaillit d'un bond, retombe à plat ventre et file.
			var go := 1.0 - (1.0 - k) * (1.0 - k)
			var hop := maxf(0.0, sin(minf(1.0, k / 0.3) * PI)) * 0.9
			var at := a.lerp(b, go)
			n.texture = NecroArt.get_tex("penguin%d" % (int(t * 9.0) % 2))
			_turn(n, SpellSig.w3(at, hop), (0.55 * cos(minf(1.0, k / 0.3) * PI)) * dir * float(k < 0.3), Vector2(1.0 + 0.12 * (1.0 - k), 1.0))
			if k > 0.3:
				f._spark(at - Vector2(dir * 0.7, 0.0), 0.08, Vector3(-dir * _r(1.0, 3.0), _r(0.8, 2.2), 0.0), FROST[0], _r(0.08, 0.15), 0.35, -8.0, 0.2)
			if _once(s, "in" + key, float(c[4])):
				_drops(a, 10, 5.5, [FROST[2], FROST[0], FROST[1]], 0.14)
				Snd.sfx("wave_swoosh", -9.0, 1.7, 0.05)
		else:
			var h := t - float(c[4]) - 0.75
			var leap := h - 0.95
			n.texture = NecroArt.get_tex("penguin2" if leap < 0.12 else "penguin0")
			if leap < 0.0:
				# Debout : il se balance, un petit bond pour saluer.
				_turn(n, SpellSig.w3(b, 0.35 * maxf(0.0, sin((h - 0.35) * 9.0)) * float(h > 0.35 and h < 0.7)), 0.16 * sin(h * 13.0), Vector2(1.0, _pop(h, 14.0)))
			else:
				var up := 3.4 * leap - 9.5 * leap * leap
				_turn(n, SpellSig.w3(b + Vector2(dir * 0.9 * leap, 0.0), up), -dir * 4.2 * leap)
				n.visible = up > -0.15
				if _once(s, "dive" + key, float(c[4]) + 0.75 + 0.95 + 0.37):
					_drops(b + Vector2(dir * 0.3, 0.0), 14, 5.0, [FROST[2], FROST[0], FROST[1]], 0.15)
					sig.line("shock", {"pos": b + Vector2(dir * 0.3, 0.0), "r": 0.7, "dur": 0.35, "color": SNOW})
					Snd.sfx("wave_crash", -10.0, 1.6, 0.05)


func _d_banquise(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	for c: Array in s["birds"]: # rayures laissées dans la glace
		var k := clampf((t - float(c[4])) / 0.75, 0.0, 1.0)
		var go := 1.0 - (1.0 - k) * (1.0 - k)
		var left := clampf((3.0 - t) / 0.4, 0.0, 1.0)
		if go < 0.3 or left <= 0.0:
			continue
		for j in range(int(26.0 * (go - 0.3) / 0.7)):
			n = _dot(mm, n, cap, SpellSig.w3((c[1] as Vector2).lerp(c[2], 0.3 + 0.7 * float(j) / 26.0), 0.07), 0.1 * left, Color(0.5, 0.95, 1.6))
	return n
