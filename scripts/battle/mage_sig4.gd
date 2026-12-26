class_name MageSig4
extends MageSig3
## Fin des sorts du Mage animés sur mesure : Terre, et Purifier. Mêmes règles que MageSig.
## Images : MageArt4 ; décors : shaders/spell_ground6.gdshader.

const ART6 := {"jet_pierres": ["pebble0", "pebble1", "pebble2", "pebble3", "pebble4"], "pic_rocheux": ["basalt0", "basalt1", "basalt2"], "mur_pierre": ["moai0", "moai1", "moai2", "ahu", "boulder0", "boulder1", "boulder2"],
	"eboulement": ["boulder0", "boulder1", "boulder2", "gleg", "gtorso", "garm", "ghead0", "ghead1"], "seisme": ["samson0", "samson1", "drumcol", "capital"], "faille_tellurique": ["geo0", "geo1", "geo2"],
	"cataclysme": ["peak0", "peak1", "peak2", "peaksnow0", "peaksnow1", "peaksnow2", "orsun", "moon"], "purifier": ["pharos"]}
const STONE := [Color(0.62, 0.52, 0.42), Color(0.95, 0.82, 0.64), Color(0.28, 0.22, 0.2)]
const MARBLE := [Color(1.15, 1.1, 1.0), Color(0.75, 0.72, 0.82), Color(0.42, 0.38, 0.45)]
const GEM := [Color(2.2, 1.8, 2.6), Color(1.35, 0.8, 2.3), Color(0.6, 0.28, 1.3)]
const LAVA := [Color(2.4, 1.9, 0.9), Color(2.0, 0.75, 0.2), Color(0.8, 0.16, 0.06)]
const SAND := Color("d8bc8c")
const AMBER := Color("ffc060")
const DUST := Color(1.1, 0.95, 0.78)
const PENTA := [0.6, 0.675, 0.75, 0.9, 1.0, 1.2, 1.35, 1.5] ## gamme pentatonique


func _prepare() -> void:
	super()
	_warm(ART6, 150)


# ================================================================ outils

## Pan de poussière au ras du sol.
func _dusty(pos: Vector2, wide: float, n: int, size: float = 0.9) -> void:
	for i in range(n):
		fx.feel._puff(pos + Vector2(_r(-wide, wide), _r(-0.15, 0.15)), 0.0, Vector3(_r(-1.4, 1.4), _r(0.4, 1.8), _r(-0.4, 1.2)), size * _r(0.7, 1.3), _r(0.45, 0.8), 0.06 * _rng.randf(), 0.05, "physique", DUST)


## Quartiers de roche projetés en cloche.
func _rubble(at: Vector3, n: int, force: float, size: float) -> void:
	for i in range(n):
		var d := Vector2.from_angle(TAU * float(i) / float(n) + _r(-0.3, 0.3))
		sig.mover(NecroArt.get_tex("boulder%d" % (i % 3)), at, SpellSig.w3(Vector2(at.x, -at.z) + d * force * _r(0.5, 1.1), 0.08), _r(0.35, 0.6), {"scale": size * _r(0.6, 1.3), "arc": _r(0.7, 1.9), "linger": 0.12})


# ================================================================ Terre

const CAIRN := [0.22, 0.62, 0.97, 1.27, 1.53] ## hauteur du centre de chaque galet empilé

## Jet de pierres : des galets ricochent sur le sol comme sur l'eau, puis s'empilent en cairn sur la cible, et tout s'écroule.
func s_jet_pierres(ph: String, e: Dictionary) -> bool:
	match ph:
		"fireball":
			var stones: Array = []
			for i in range(5):
				stones.append(_blade("pebble%d" % i, 0.62, 2.7))
			_start("jet_pierres", {"pos": e["to"], "r": 1.0}, 2.7, {"from": e["from"], "fly": maxf(0.05, float(e["dur"])), "hit": -1.0, "stones": stones})
			Snd.sfx("wave_swoosh", -6.0, 1.7, 0.05)
			return true
		"explosion":
			var s := _flying("jet_pierres")
			if s.is_empty():
				return false
			s["hit"] = s["t"]
			s["pos"] = e["pos"]
			s["r"] = e["r"]
			ground(151, e["pos"], Vector2.ONE * float(e["r"]) * 2.5, 2.1, Color("c8a878"), Color("f0dcb4"))
			return true
	return false


func _u_jet_pierres(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var foot := SpellSig.w3(pos, 0.0)
	var c := _cam()
	if float(s["hit"]) < 0.0:
		var from: Vector2 = s["from"]
		var side := (pos - from).normalized().orthogonal()
		for i in range(3): # trois galets à plat, en éventail
			var k := clampf(t / float(s["fly"]) + 0.05 * float(1 - i), 0.0, 1.0)
			var p := from.lerp(pos, k) + side * 0.45 * float(i - 1) * sin(k * PI)
			_turn(_held(s["stones"][i + 1]), SpellSig.w3(p, 0.12 + absf(sin(k * PI * 3.0)) * (1.15 - 0.6 * k)), 0.25 * sin(k * 19.0 + float(i)), Vector2.ONE * 1.05)
			for b in range(1, 3):
				if k >= float(b) / 3.0 and not s.has("b%d%d" % [i, b]):
					s["b%d%d" % [i, b]] = true
					ground(150, p, Vector2.ONE * (1.9 if i == 1 else 1.4), 0.75, Color("7fb8d8"), Color("f0fbff"))
					_drops(p, 4, 3.2, [Color(1.3, 1.7, 2.0), Color(0.6, 0.9, 1.2)], 0.09)
					Snd.sfx("sw_ping", -5.0, 0.8 + 0.3 * float(b) + 0.1 * float(i), 0.02)
		return
	var h := t - float(s["hit"])
	var fall := h - 1.3
	var sway := 0.075 * sin(h * 8.0) * smoothstep(0.5, 1.3, h) * (1.0 + smoothstep(1.0, 1.3, h))
	for i in range(5):
		var n := _held(s["stones"][i])
		var land := 0.105 * float(i)
		if n == null:
			continue
		if h < land - 0.12:
			n.visible = false
			continue
		var y: float = CAIRN[i]
		if _once(s, "l%d" % i, float(s["hit"]) + land):
			sig.line("vring", {"pos": pos, "h": y - 0.15, "r": 1.1 - 0.13 * float(i), "r0": 0.2, "dur": 0.28, "color": SAND})
			_drops(pos, 9 if i == 0 else 4, 5.0 if i == 0 else 3.2, STONE, 0.13)
			_jolt(pos, float(s["r"]) + 0.3, 1.0 if i == 0 else 0.45)
			fx.feel._shock_cam(0.35 if i == 0 else 0.16, 0.12 if i % 2 == 0 else -0.12, 0.3 if i == 0 else 0.12)
			if i == 0:
				_dusty(pos, 0.7, 9, 0.8)
			Snd.sfx("terre_hit", 0.0 if i == 0 else -4.0, 0.75 + 0.2 * float(i), 0.02)
		if fall < 0.0:
			var k := clampf((h - land + 0.12) / 0.12, 0.0, 1.0)
			var tap := 0.0 # chaque galet posé tasse la pile
			for j in range(i, 5):
				var q := h - 0.105 * float(j)
				if q > 0.0:
					tap += exp(-q * 22.0) * 0.28
			_turn(n, foot + c.x * sway * y * 1.6 + c.y * (y + 2.6 * (1.0 - k * k) - 0.09 * tap * float(i)), (1.0 - k) * 1.4 - sway * 1.3, Vector2(1.0 + tap * 0.6, 1.0 - tap * 0.6))
		else: # le cairn s'écroule
			var d: float = [-0.35, 0.9, -1.25, 1.55, -1.9][i]
			var up := y + (1.4 + 0.25 * float(i)) * fall - 7.0 * fall * fall
			var on := up < 0.16
			var out_ := smoothstep(0.75, 0.95, fall)
			_turn(n, foot + c.x * d * minf(1.0, fall * 2.1) + c.y * maxf(0.16, up), 0.3 * sin(d) if on else d * fall * 6.0, Vector2.ONE * (1.0 - out_))
			if on and not s.has("d%d" % i):
				s["d%d" % i] = true
				_dusty(pos + Vector2(d * 0.7, 0.0), 0.2, 2, 0.5)
				Snd.sfx("terre_hit", -10.0, 1.1 + 0.15 * float(i), 0.05)


const CHORD := 0.92 ## instant où tous les tuyaux sonnent ensemble

## Pic rocheux : des orgues basaltiques jaillissent rang après rang le long de la colonne, chacun sa note, puis l'accord final.
func s_pic_rocheux(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	var w := float(e["w"])
	ground(152, Vector2(x, (y0 + y1) * 0.5), Vector2(w * 1.7, y1 - y0), 2.3, Color("6a6a92"), AMBER, CHORD)
	var rows: Array = []
	var many := int((y1 - y0) / 0.92)
	for i in range(many):
		var n := _blade("basalt%d" % (i % 3), 0.56 * w / 0.9, 2.0, Vector2(0.0, 36.0))
		n.flip_h = i % 2 == 1
		rows.append([n, Vector2(x + 0.1 * sin(float(i) * 2.3), y0 + 0.4 + 0.92 * float(i)), 0.03 * float(i), 1.15 + 0.45 * sin(float(i) * 1.1) + 0.2 * _h(float(i) * 3.3)])
	_start("pic_rocheux", {"pos": Vector2(x, y0), "r": w}, 2.0, {"rows": rows})
	fx.feel._rumble_left = 0.7
	Snd.sfx("summon_rise", -2.0, 0.9, 0.03)
	return true


func _u_pic_rocheux(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var rows: Array = s["rows"]
	var ring := t - CHORD
	for i in range(rows.size()):
		var q: Array = rows[i]
		var n := _held(q[0])
		var k := t - float(q[2])
		if n == null or k < 0.0:
			continue
		var at: Vector2 = q[1]
		if _once(s, "r%d" % i, float(q[2])):
			_jolt(at, 0.95, 0.9)
			_drops(at, 4, 5.0, [STONE[2], Color(0.5, 0.5, 0.68), STONE[0]], 0.13)
			_dusty(at, 0.5, 2, 0.6)
			Snd.sfx("sw_ping", -5.0, PENTA[(i * 3) % 8] * 0.75, 0.0)
			if i % 3 == 0:
				fx.feel._shock_cam(0.24, 0.15 if i % 6 == 0 else -0.15, 0.15)
				Snd.sfx("terre_hit", -5.0, 0.6 + 0.04 * float(i), 0.03)
		var down := smoothstep(1.35 + 0.027 * float(i), 1.62 + 0.027 * float(i), t)
		var tall := float(q[3]) * _pop(k, 15.0) * (1.0 - down) + 0.14 * exp(-maxf(0.0, ring) * 7.0) * float(ring > 0.0)
		n.visible = down < 1.0
		_turn(n, SpellSig.w3(at, 0.0) + c.y * (tall - 71.0 * n.pixel_size) + c.x * (0.05 * sin(t * 90.0 + float(i)) * exp(-ring * 6.0) if ring > 0.0 else 0.0), 0.0)
		n.modulate = Color.WHITE.lerp(Color(1.0, 0.74, 0.3), clampf(exp(-k * 9.0) + (exp(-maxf(0.0, ring - 0.12) * 5.0) if ring > 0.0 else 0.0), 0.0, 1.0))
	if _once(s, "chord", CHORD): # l'accord
		var a: Vector2 = s["pos"]
		var b: Vector2 = (rows[-1] as Array)[1]
		fx.feel._shock_cam(0.65, 0.0, 0.6)
		fx.feel._flash_next = 0.2 * fx.feel._veil(AMBER)
		for i in range(5):
			var p := a.lerp(b, (float(i) + 0.5) / 5.0)
			sig.line("vring", {"pos": p, "h": 0.7, "r": 1.5, "r0": 0.3, "dur": 0.4, "color": AMBER})
			_jolt(p, 1.3, 0.5)
		for k: float in [0.6, 0.9, 1.2]:
			Snd.sfx("sacre_cast", -4.0, k, 0.0)
		Snd.sfx("terre_boom", 0.0, 0.7, 0.03)


func _d_pic_rocheux(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var k := (t - CHORD) / 0.8
	if k < 0.0 or k > 1.0:
		return n
	var c := _cam()
	var rows: Array = s["rows"]
	for i in range(rows.size()): # une note de lumière monte de chaque tuyau
		var q: Array = rows[i]
		for j in range(4):
			n = _dot(mm, n, cap, SpellSig.w3(q[1], 0.0) + c.y * (float(q[3]) - 0.05 - 0.13 * float([2, 0, 1, 3][j])) + c.x * (-0.45 + 0.3 * float(j)) + c.z * 0.25, 0.3 * exp(-k * 5.0), Color(2.5, 1.8, 0.7))
		var at := SpellSig.w3(q[1], 0.0) + c.y * (float(q[3]) + 1.3 * k) + c.x * 0.16 * sin(k * 9.0 + float(i) * 1.7) + c.z * 0.4
		n = _dot(mm, n, cap, at, 0.16 * (1.0 - k), Color(2.6, 2.1, 1.1))
		n = _dot(mm, n, cap, at - c.y * 0.16, 0.09 * (1.0 - k), Color(1.9, 1.1, 0.4))
	return n


## Mur vu par la simulation ; vide s'il est tombé.
func _wall(id: int) -> Dictionary:
	for w: Dictionary in fx.feel.arena.sim.terrain.walls:
		if int(w["id"]) == id:
			return w
	return {}


const WAKE := 0.5

## Mur de pierre : quatre moaï se dressent au coude à coude ; leurs yeux de corail s'ouvrent, et ils tiennent jusqu'au bout.
func s_mur_pierre(ph: String, e: Dictionary) -> bool:
	if ph != "wall":
		return false
	var hw := float(e["hw"])
	var dur := float(_wall(int(e["id"])).get("t", 10.0)) + 1.4
	var heads: Array = []
	for i in range(4):
		var n := _blade("moai0", 0.46 * hw / 1.3 * [1.0, 1.08, 0.96, 1.04][i], dur, Vector2(0.0, 31.0))
		n.flip_h = i == 2
		heads.append(n)
	_start("mur_pierre", {"pos": e["pos"], "r": hw}, dur, {"wall": int(e["id"]), "heads": heads, "ahu": _blade("ahu", 0.4 * hw / 1.3, dur, Vector2(0.0, 8.0)), "hp": 1.0, "hurt": 0.0, "left": dur, "end": -1.0, "broken": false})
	_scenes[-1]["yard"] = ground(153, e["pos"], Vector2(hw * 2.0 + 1.5, 2.1), dur - 0.9, Color("8a6a4a"), Color("ff9a4a"), WAKE)
	Snd.sfx("summon_rise", 0.0, 0.7, 0.03)
	return true


func _moai_at(s: Dictionary, i: int) -> Vector3:
	return SpellSig.w3((s["pos"] as Vector2) + Vector2((float(i) - 1.5) * float(s["r"]) * 0.52, 0.0), 0.24)


func _u_mur_pierre(s: Dictionary, t: float, delta: float) -> void:
	var c := _cam()
	var pos: Vector2 = s["pos"]
	var hw := float(s["r"])
	var end := float(s["end"])
	if end < 0.0:
		var w := _wall(int(s["wall"]))
		if w.is_empty():
			end = t
			s["end"] = t
			s["broken"] = float(s["left"]) > 0.25
			if is_instance_valid(s["yard"]):
				_cut((s["yard"] as MeshInstance3D).material_override, 0.5)
			if bool(s["broken"]): # brisé par les ennemis
				for i in range(4):
					_rubble(_moai_at(s, i) + c.y * 0.6, 4, 1.3, 0.42)
				_slam(pos, hw, 0.5, SAND, "physique", STONE)
				Snd.sfx("rubble", 2.0, 0.8, 0.05)
			else:
				Snd.sfx("sw_sub", -4.0, 0.8, 0.03)
		else:
			var hp := float(w["hp"]) / maxf(1.0, float(w["max_hp"]))
			if hp < float(s["hp"]) - 0.0001:
				s["hurt"] = 1.0
			s["hp"] = hp
			s["left"] = w["t"]
	s["hurt"] = maxf(0.0, float(s["hurt"]) - delta * 5.0)
	var hurt := float(s["hurt"])
	var gone := t - end if end >= 0.0 else -1.0
	for i in range(4):
		var n := _held(s["heads"][i])
		if n == null:
			continue
		var due := 0.07 * float([1, 0, 0, 1][i]) + 0.03 * float(i)
		if _once(s, "up%d" % i, due):
			var p := pos + Vector2((float(i) - 1.5) * hw * 0.52, 0.0)
			_drops(p, 7, 5.0, STONE, 0.14)
			_dusty(p, 0.35, 4, 0.7)
			fx.feel._shock_cam(0.3, 0.0, 0.22)
			Snd.sfx("terre_hit", -2.0, 0.55 + 0.06 * float(i), 0.03)
		var wake := WAKE + 0.07 * float(i)
		if _once(s, "eye%d" % i, wake):
			Snd.sfx("rune_glow", -6.0, 0.55 + 0.09 * float(i), 0.0)
		n.visible = not (gone >= 0.0 and bool(s["broken"])) and gone < 0.8
		if not n.visible:
			continue
		var up := _pop(t - due, 11.0) * (1.0 - smoothstep(0.1 + 0.08 * float(i), 0.6 + 0.08 * float(i), gone))
		_turn(n, _moai_at(s, i) - c.y * 1.6 * (1.0 - up) + c.x * 0.03 * hurt * sin(t * 80.0 + float(i) * 2.0), 0.0)
		var awake := t > wake and gone < 0.08 and fposmod(t + float(i) * 1.7, 4.6) > 0.13 # ils clignent
		_skin(n, "moai2" if float(s["hp"]) < 0.45 else ("moai1" if awake else "moai0"))
	var base := _held(s["ahu"])
	if base != null:
		base.visible = gone < 0.7
		_turn(base, SpellSig.w3(pos, 0.0) + c.z * 0.18 - c.y * 0.5 * (1.0 - _pop(t, 14.0) * (1.0 - smoothstep(0.25, 0.7, gone))), 0.0)
	if _once(s, "gaze", WAKE + 0.3): # leur regard fige le terrain
		sig.line("shock", {"pos": pos, "r": hw * 1.5, "dur": 0.5, "color": AMBER})
		fx._light(SpellSig.w3(pos + Vector2(0.0, -0.4), 1.2), Color("ff9a4a"), 2.6, 2.2, 0.9, 0.4)
		fx.feel._shock_cam(0.35, 0.0, -0.3)
		Snd.sfx("roar_golem", -6.0, 0.6, 0.02)


func _d_mur_pierre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	for i in range(4):
		var k := t - WAKE - 0.07 * float(i)
		if k < 0.0 or k > 0.9 or float(s["end"]) >= 0.0:
			continue
		for sd: float in [-1.0, 1.0]: # l'éclat des yeux qui s'ouvrent
			var at := _moai_at(s, i) + c.y * 1.15 + c.x * 0.13 * sd + c.z * 0.3
			var z := 0.5 * exp(-k * 5.0)
			n = _dot(mm, n, cap, at, z * 0.45, Color(2.6, 2.2, 1.4))
			for j in range(1, 4):
				n = _dot(mm, n, cap, at + c.x * sd * 0.14 * float(j) * exp(-k * 2.0), z * (0.34 - 0.08 * float(j)), LAVA[1])
	return n


const PARTS := ["gleg", "gleg", "gtorso", "garm", "garm", "ghead0"]
const BODY := [Vector2(-13.0, 13.0), Vector2(13.0, 13.0), Vector2(0.0, 46.0), Vector2(-30.0, 62.0), Vector2(30.0, 62.0), Vector2(0.0, 76.0)] ## en pixels ; pour les bras, l'épaule
const COLOSSUS := 0.5

## Éboulement : six rochers s'abattent, puis s'assemblent en un colosse qui rugit, frappe le sol des deux poings et retourne en gravats.
func s_eboulement(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var parts: Array = []
		for i in range(6):
			parts.append(_blade("boulder%d" % (i % 3), COLOSSUS * 1.05, 4.7))
		_start("eboulement", e, 4.7, {"parts": parts, "from": [], "falls": [], "join": -1.0})
		fx.feel._rumble_left = 1.6
		Snd.sfx("avalanche", -3.0, 0.9, 0.03)
		return false
	var s := _last("eboulement")
	if s.is_empty():
		return false
	if ph == "meteor":
		(s["from"] as Array).append([e["to"], float(s["t"]), float(e["dur"])])
		return true
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var k := (s["falls"] as Array).size()
	(s["falls"] as Array).append([pos, float(s["t"])])
	ground(154, pos, Vector2.ONE * r * 2.3, 4.7 - float(s["t"]), Color("8a6a4c"), AMBER, float(k) + 1.0)
	_slam(pos, r, 0.5, SAND, "physique", STONE)
	_rubble(SpellSig.w3(pos, 0.3), 4, r * 1.1, 0.24)
	Snd.sfx("terre_boom", -2.0, 0.75 + 0.06 * float(k), 0.04)
	if k == 5:
		s["join"] = float(s["t"]) + 0.28
	return true


## Position et angle d'un bloc du colosse debout ; « lift » lève les bras, « low » le fait ployer.
func _limb_at(s: Dictionary, i: int, lift: float, low: float) -> Array:
	var c := _cam()
	var px := SpellFx.TEXEL * COLOSSUS
	var q: Vector2 = BODY[i]
	var a := 0.0
	if i in [3, 4]:
		var sd := -1.0 if i == 3 else 1.0
		a = sd * lerpf(0.12, 2.75, lift)
		q += Vector2(sin(a), -cos(a)) * 22.0
	if i > 1:
		q.y -= 13.0 * low
	return [SpellSig.w3(s["pos"], 0.0) + (c.x * q.x + c.y * q.y) * px + c.z * [0.3, 0.3, 0.36, 0.5, 0.5, 0.45][i], a]


func _u_eboulement(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var join := float(s["join"])
	var u := t - join if join >= 0.0 else -1.0
	var falls: Array = s["falls"]
	var lift := smoothstep(0.95, 1.22, u) * (1.0 - smoothstep(1.3, 1.38, u))
	var low := smoothstep(1.3, 1.38, u) * (1.0 - 0.5 * smoothstep(1.45, 1.7, u))
	for i in range((s["from"] as Array).size()):
		var n := _held(s["parts"][i])
		var f: Array = s["from"][i]
		var to := SpellSig.w3(f[0], 0.42)
		if n == null:
			continue
		if i >= falls.size(): # il tombe
			var k := clampf((t - float(f[1])) / float(f[2]), 0.0, 1.0)
			_turn(n, to + Vector3(0.6 * (1.0 - k) * (1.0 if i % 2 == 0 else -1.0), 8.5 * (1.0 - k * k), 0.0), t * 9.0 * (1.0 if i % 2 == 0 else -1.0), Vector2.ONE * 1.25)
			continue
		var go := 0.045 * float(i)
		if u < go:
			var h := t - float(falls[i][1])
			_turn(n, to + c.x * (0.05 * sin(t * 75.0 + float(i)) if u > -0.12 else 0.0) + Vector3(0.0, 0.35 * absf(sin(minf(h, 0.3) * 10.5)) * exp(-h * 5.0), 0.0), float(i) * 1.3, Vector2(1.0, 1.0) * (1.0 + 0.2 * exp(-h * 14.0)))
			continue
		var home := _limb_at(s, i, lift, low)
		var fly := clampf((u - go) / 0.3, 0.0, 1.0)
		if u < 1.62:
			if fly < 1.0: # il s'arrache et vole à sa place
				_turn(n, to.lerp(home[0], fly * fly * (3.0 - 2.0 * fly)) + c.y * 0.9 * sin(fly * PI), lerpf(float(i) * 1.3, float(home[1]) + TAU, fly))
				continue
			if _once(s, "lock%d" % i, join + go + 0.3):
				_skin(n, PARTS[i])
				n.flip_h = i in [1, 4]
				n.pixel_size = SpellFx.TEXEL * COLOSSUS
				fx._flash(home[0], 1.0, AMBER, 0.1)
				fx.feel._shock_cam(0.22, 0.0, 0.15)
				for j in range(4):
					fx.feel._spark(Vector2((home[0] as Vector3).x, -(home[0] as Vector3).z), (home[0] as Vector3).y, Vector3(_r(-2.5, 2.5), _r(0.0, 3.0), 0.0), STONE[j % 3], 0.12, 0.4, -9.0, 0.4)
				Snd.sfx("forge_place", -2.0, 0.6 + 0.07 * float(i), 0.02)
			var roar := exp(-absf(u - 0.85) * 7.0)
			_turn(n, (home[0] as Vector3) + c.x * 0.035 * roar * sin(t * 85.0) + c.y * (0.06 * roar if i > 1 else 0.0), float(home[1]))
			continue
		var d := u - 1.62 - 0.03 * float(5 - i) # il se défait
		var side: float = [-0.5, 0.6, 0.15, -1.5, 1.5, -0.8][i]
		if d < 0.0:
			_turn(n, home[0], float(home[1]))
			continue
		var at: Vector3 = home[0]
		var y := at.y + 1.2 * d - 8.0 * d * d
		n.visible = d < 0.95
		_turn(n, Vector3(at.x + side * minf(d, 0.5) * 1.4, maxf(0.3, y), at.z), float(home[1]) + side * minf(d, 0.55) * 3.2, Vector2.ONE * (1.0 - smoothstep(0.7, 0.95, d)))
		if y < 0.3 and not s.has("dn%d" % i):
			s["dn%d" % i] = true
			_dusty(Vector2(at.x + side * 0.5, -at.z), 0.4, 4, 0.8)
			_drops(Vector2(at.x + side * 0.5, -at.z), 4, 3.0, STONE, 0.14)
			Snd.sfx("terre_hit", -5.0, 0.7 + 0.08 * float(i), 0.04)
	if join < 0.0:
		return
	var pos: Vector2 = s["pos"]
	if _once(s, "roar", join + 0.74): # ses yeux s'allument
		_skin(_held(s["parts"][5]), "ghead1")
		fx.feel._shock_cam(0.55, 0.0, -0.4)
		fx._light(SpellSig.w3(pos, 1.6) + c.z, Color("ff8a3a"), 3.0, 3.0, 0.9, 0.3)
		Snd.sfx("roar_golem", 2.0, 0.75, 0.02)
	if _once(s, "fists", join + 1.37):
		_slam(pos, 1.9, 1.0, AMBER, "physique", STONE)
		ground(154, pos + Vector2(0.0, -0.3), Vector2.ONE * 3.6, 1.9, Color("7a5a40"), Color("ffb050"), 9.0)
		_dusty(pos, 1.6, 12, 1.0)
		fx.feel._flash_next = 0.25 * fx.feel._veil(AMBER)
		Snd.sfx("seisme_boom", 1.0, 0.85, 0.03)
	if _once(s, "crumble", join + 1.62):
		Snd.sfx("rubble", 0.0, 0.85, 0.04)


func _d_eboulement(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	for i in range((s["falls"] as Array).size(), (s["from"] as Array).size()): # traînée de poussière et ombre qui grandit
		var f: Array = s["from"][i]
		var k := clampf((t - float(f[1])) / float(f[2]), 0.0, 1.0)
		for j in range(7):
			var q := maxf(0.0, k - 0.05 * float(j + 1))
			n = _dot(mm, n, cap, SpellSig.w3(f[0], 0.5 + 8.5 * (1.0 - q * q)) + Vector3(0.6 * (1.0 - q) * (1.0 if i % 2 == 0 else -1.0) + 0.2 * sin(float(j) * 2.2), 0.0, 0.0) - c.z * 0.3, 0.34 - 0.035 * float(j), STONE[j % 3])
	var u := t - float(s["join"])
	if float(s["join"]) >= 0.0 and u > 0.0 and u < 0.45: # la magie les rassemble
		var heart: Vector3 = SpellSig.w3(s["pos"], 0.0) + c.y * 1.3 + c.z * 0.6
		for i in range(26):
			var a := float(i) * 2.399 + u * 9.0
			var d := 1.7 * (1.0 - u / 0.45) * (0.5 + 0.5 * _h(float(i)))
			n = _dot(mm, n, cap, heart + (c.x * cos(a) + c.y * sin(a) * 0.8) * d, 0.12, LAVA[0] if i % 3 == 0 else STONE[1])
	return n


const CRASH := 0.56

## Séisme : Samson, enchaîné entre deux colonnes, les écarte ; elles s'abattent sur toute la largeur et la terre se fend.
func s_seisme(ph: String, e: Dictionary) -> bool:
	if ph != "quake":
		return false
	var pos := Vector2(4.5, (e["pos"] as Vector2).y)
	var band := float(e["band"])
	var cols: Array = []
	for i in range(10):
		cols.append(_blade("capital" if i % 5 == 4 else "drumcol", 0.5, 2.5))
	_start("seisme", {"pos": pos, "r": band}, 2.5, {"cols": cols, "man": _blade("samson0", 0.6, 2.0, Vector2(0.0, 33.0))})
	ground(155, pos, Vector2(9.0, band * 2.0 + 0.3), 2.5, Color("c8a070"), Color("ffc860"), CRASH)
	fx.feel._rumble_left = 1.4
	fx.feel._shock_cam(0.6, 0.0, 0.5)
	for i in range(8):
		_dusty(pos + Vector2(float(i) - 3.5, _r(-band, band) * 0.6), 0.6, 2, 0.8)
	Snd.sfx("quake", 0.0, 0.9, 0.03)
	return true


func _u_seisme(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var pos: Vector2 = s["pos"]
	var foot := SpellSig.w3(pos, 0.0)
	var up := _pop(t, 17.0)
	var step := 22.0 * SpellFx.TEXEL * 0.5
	var lean := 0.13 * smoothstep(0.18, 0.34, t) + (PI * 0.5 - 0.13) * pow(clampf((t - 0.34) / (CRASH - 0.34), 0.0, 1.0), 2.0)
	for i in range(10):
		var n := _held(s["cols"][i])
		if n == null:
			continue
		var sd := -1.0 if i < 5 else 1.0
		var j := i % 5
		var along := c.x * sin(lean) * sd + c.y * cos(lean)
		var at := foot + c.x * sd * 1.62 - c.y * 3.3 * (1.0 - up) + along * step * (float(j) + 0.5) + c.y * 0.42 * sin(lean) + c.z * 0.25
		var h := t - CRASH
		if h < 0.0:
			_turn(n, at + c.x * 0.02 * sin(t * 90.0) * float(t > 0.16), -sd * lean)
			continue
		var hop := maxf(0.0, (1.5 + 0.5 * float(j)) * h - 7.0 * h * h) # les tambours rebondissent et roulent
		var roll := sd * minf(h, 0.7) * (0.3 + 0.32 * _h(float(i) * 4.1)) * (1.0 - 0.5 * minf(h, 0.7))
		var sink := smoothstep(1.15 + 0.04 * float(j), 1.65 + 0.04 * float(j), h)
		n.visible = sink < 1.0
		_turn(n, at + c.x * roll + c.y * (hop - 0.95 * sink) - Vector3(0.0, 0.0, 0.35 * (_h(float(i) * 7.7) - 0.5) * minf(1.0, h * 3.0)), -sd * (PI * 0.5) - roll * 1.9)
	var man := _held(s["man"])
	if man != null:
		man.visible = t < 1.75
		var push := smoothstep(0.14, 0.2, t)
		if push > 0.5:
			_skin(man, "samson1")
		var gone := smoothstep(1.35, 1.75, t)
		_turn(man, foot - c.y * 2.2 * (1.0 - _pop(t, 19.0)) + c.x * 0.025 * sin(t * 80.0) * float(t < CRASH) + c.z * 0.5, 0.0, Vector2(1.0, 1.0 + 0.1 * exp(-absf(t - 0.22) * 14.0) - 0.96 * gone))
	if _once(s, "push", 0.17):
		fx.feel._shock_cam(0.4, 0.0, -0.3)
		Snd.sfx("roar_orc", -2.0, 0.7, 0.02)
		Snd.sfx("tree_fall", -3.0, 0.7, 0.03)
	if _once(s, "crash", CRASH):
		for sd: float in [-1.0, 1.0]:
			_slam(pos + Vector2(sd * 2.9, 0.0), 1.9, 0.9, SAND, "physique", MARBLE)
			_dusty(pos + Vector2(sd * 2.9, 0.0), 1.7, 9, 1.1)
		_jolt(pos, 6.0, 0.9)
		sig.line("shock", {"pos": pos, "r": 4.8, "dur": 0.55, "color": AMBER})
		fx.feel._flash_next = 0.3 * fx.feel._veil(SAND)
		fx.feel._rumble_left = 1.2
		Snd.sfx("seisme_boom", 3.0, 0.7, 0.02)
		Snd.sfx("rubble", 0.0, 0.7, 0.04)


func _d_seisme(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var h := (t - CRASH) / 0.75
	var pos: Vector2 = s["pos"]
	if h > 0.0 and h < 1.0: # le front du séisme court dans les deux sens
		for i in range(44):
			var sd := 1.0 if i % 2 == 0 else -1.0
			var x := sd * minf(4.4, (h * 6.5 + 0.8 * _h(float(i))))
			n = _dot(mm, n, cap, SpellSig.w3(pos + Vector2(x, (_h(float(i) * 2.7) - 0.5) * float(s["r"]) * 1.8), 0.1 + 1.1 * _h(float(i) * 5.1) * sin(h * PI)), 0.17 * (1.0 - h * 0.7), STONE[i % 3])
	var g := (t - 1.35) / 0.6
	if g > 0.0 and g < 1.0: # Samson retourne au sable
		var c := _cam()
		for i in range(60):
			var y := 1.9 * _h(float(i) * 3.3)
			var p := SpellSig.w3(pos, 0.0) + c.x * (_h(float(i) * 1.9) - 0.5) * (2.4 if y > 1.2 else 1.0) + c.y * maxf(0.05, y - 2.6 * g * g) + c.x * 0.5 * g * (_h(float(i)) - 0.3) + c.z * 0.6
			n = _dot(mm, n, cap, p, 0.12 * (1.0 - g), STONE[1] if i % 3 != 0 else STONE[0])
	return n


## Faille tellurique : la colonne se fend comme une géode ; bordée d'agate, elle crache des améthystes géantes qui volent en éclats.
func s_faille_tellurique(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	var w := float(e["w"])
	_above(ground(156, Vector2(x, (y0 + y1) * 0.5), Vector2(w * 2.3, y1 - y0), 2.6, Color("8a48e8"), Color("e6c8ff")))
	var gems: Array = []
	for i in range(14):
		var sd := 1.0 if i % 2 == 0 else -1.0
		var n := _blade("geo%d" % (i % 3), 0.36 + 0.2 * _h(float(i) * 2.1), 2.0, Vector2(0.0, 38.0))
		n.flip_h = sd < 0.0
		gems.append([n, Vector2(x + sd * w * 0.3, lerpf(y0 + 0.5, y1 - 0.4, float(i) / 13.0)), 0.2 + 0.025 * float(i), -sd * (0.3 + 0.35 * _h(float(i) * 5.3))])
	_start("faille_tellurique", {"pos": Vector2(x, y0), "r": w * 0.5}, 2.4, {"gems": gems, "y1": y1})
	fx.feel._rumble_left = 1.0
	fx.feel._shock_cam(0.5, 0.0, 0.4)
	Snd.sfx("seisme_hit", 1.0, 0.8, 0.03)
	Snd.sfx("sw_glass", -6.0, 0.4, 0.02)
	return true


func _u_faille_tellurique(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var gems: Array = s["gems"]
	for i in range(gems.size()):
		var q: Array = gems[i]
		var n := _held(q[0])
		var at: Vector2 = q[1]
		var k := t - float(q[2])
		if n == null or k < 0.0:
			continue
		if _once(s, "g%d" % i, float(q[2])):
			_jolt(at, 1.1, 1.0)
			_drops(at, 5, 6.0, [GEM[0], GEM[1], STONE[2]], 0.13)
			if i % 3 == 0:
				fx.feel._shock_cam(0.32, 0.2 if i % 2 == 0 else -0.2, 0.2)
				fx._light(SpellSig.w3(at, 0.8), Color("b080ff"), 2.4, 2.2, 1.1, 0.3)
				Snd.sfx("summon_crystal", -5.0, 0.7 + 0.04 * float(i), 0.03)
		var burst := 1.24 + 0.029 * float(i)
		if t < burst:
			var charge := smoothstep(burst - 0.3, burst, t)
			_turn(n, SpellSig.w3(at, -0.05) - c.y * 0.35 + c.x * 0.03 * charge * sin(t * 95.0 + float(i)), float(q[3]), Vector2(0.75 + 0.25 * _pop(k, 14.0), _pop(k, 14.0)))
		else:
			n.visible = false
			if _once(s, "x%d" % i, burst):
				_drops(at, 6, 7.0, GEM, 0.15)
				fx._flash(SpellSig.w3(at, 0.9), 1.1, Color("e6d0ff"), 0.09)
				if i % 4 == 0:
					Snd.sfx("sw_glass", -1.0, 0.8 + 0.05 * float(i), 0.03)
					fx.feel._shock_cam(0.3, 0.0, 0.2)


func _d_faille_tellurique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var gems: Array = s["gems"]
	for i in range(gems.size()):
		var q: Array = gems[i]
		var b := (t - 1.24 - 0.029 * float(i)) / 0.65
		if b > 0.0 and b < 1.0: # les éclats, en gerbe
			for j in range(9):
				var a := float(i * 9 + j) * 2.399
				var v := 0.7 + 1.5 * _h(float(i * 13 + j) * 1.3)
				var p := SpellSig.w3(q[1], 0.75) + c.x * cos(a) * v * b * 0.8 + c.y * (sin(a) * 0.5 + 0.9) * v * b - c.y * 1.5 * b * b
				n = _dot(mm, n, cap, p, 0.16 * (1.0 - b), GEM[(i + j) % 3])
		elif b <= 0.0 and t > float(q[2]) + 0.15: # reflets
			var z := pow(maxf(0.0, sin(t * 7.0 + float(i) * 2.1)), 6.0)
			var top := SpellSig.w3(q[1], 0.0) + (c.y * cos(float(q[3])) - c.x * sin(float(q[3]))) * 1.35 + c.z * 0.4
			for d: Vector3 in [Vector3.ZERO, c.x, -c.x, c.y, -c.y]:
				n = _dot(mm, n, cap, top + d * 0.12 * z, (0.13 if d == Vector3.ZERO else 0.07) * z, GEM[0])
	return n


const CLOSE := 1.72 ## les plaques se referment (même valeur dans le shader)

## Cataclysme : les plaques se fendent sur le feu, se heurtent, et une chaîne de montagnes pousse, vieillit, s'enneige, puis tout se referme d'un bloc.
func s_cataclysme(ph: String, e: Dictionary) -> bool:
	if ph not in ["quake", "explosion"]:
		return false
	var s := _last("cataclysme")
	if s.is_empty() or float(s["t"]) > 0.05:
		s = _start("cataclysme", {"pos": Vector2(4.5, 8.0), "r": 9.0}, 3.0, {"vents": [], "peaks": [], "sky": [_blade("orsun", 0.5, 1.6), _blade("moon", 0.4, 1.6)]})
	if ph == "explosion":
		(s["vents"] as Array).append([e["pos"], 0.12 + 0.13 * float((s["vents"] as Array).size())])
		return true
	var mid := clampf((e["pos"] as Vector2).y, 5.0, 10.5)
	s["pos"] = Vector2(4.5, mid)
	for i in range(7):
		var k := absf(float(i) - 3.0)
		var tall := 0.92 - 0.11 * k + 0.06 * _h(float(i) * 3.7)
		var n := _blade("peak%d" % (i % 3), tall, 2.4, Vector2(0.0, 36.0))
		n.flip_h = i > 3
		(s["peaks"] as Array).append([n, Vector2(0.55 + 1.32 * float(i), mid + 0.22 * (float(i) - 3.0) + (0.3 if i % 2 == 0 else -0.2)), 0.34 + 0.06 * k])
	ground(157, Vector2(4.5, 8.6), Vector2(9.0, 15.0), 3.0, Color("d83a10"), Color("ffb03a"), mid - 8.6)
	var f := fx.feel
	f._rumble_left = 2.0
	f._shock_cam(1.0, 0.0, 0.9)
	f._dim_to = 0.55
	f._dim_left = 1.7
	for i in range(14):
		_dusty(Vector2(_r(0.5, 8.5), _r(2.0, 14.0)), 0.5, 2, 1.0)
	Snd.sfx("quake", 3.0, 0.7, 0.02)
	Snd.sfx("seisme_boom", 2.0, 0.6, 0.02)
	return true


func _u_cataclysme(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var f := fx.feel
	for i in range((s["vents"] as Array).size()): # cratères : la lave jaillit
		var q: Array = s["vents"][i]
		if _once(s, "v%d" % i, float(q[1])):
			var p: Vector2 = q[0]
			_fire(SpellSig.w3(p, 0.0), Vector2(0.9, 1.3), 0.8, float(i) * 2.3, Color("e8481a"), Color("ffe08a"))
			_slam(p, 1.3, 0.55, AMBER, "feu", LAVA)
			Snd.sfx("feu_boom", -3.0, 0.65 + 0.06 * float(i), 0.04)
	var age := clampf((t - 0.4) / 0.85, 0.0, 1.0) # le temps s'emballe : jours et nuits défilent
	var night := (0.5 - 0.5 * cos(age * TAU * 4.0)) * smoothstep(0.0, 0.15, age) * (1.0 - smoothstep(0.85, 1.0, age))
	for i in range((s["peaks"] as Array).size()):
		var q: Array = s["peaks"][i]
		var n := _held(q[0])
		var at: Vector2 = q[1]
		var due := float(q[2])
		var k := t - due
		if n == null or k < 0.0:
			continue
		if _once(s, "p%d" % i, due):
			_drops(at, 12, 7.0, STONE, 0.2)
			_dusty(at, 0.9, 5, 1.1)
			_jolt(at, 1.6, 1.0)
			Snd.sfx("terre_boom", -3.0, 0.5 + 0.05 * float(i), 0.03)
		var snow := 1.0 + 0.035 * absf(float(i) - 3.0)
		if _once(s, "s%d" % i, snow):
			_skin(n, "peaksnow%d" % (i % 3))
			for j in range(6):
				f._spark(at, _r(1.0, 2.2), Vector3(_r(-1.6, 1.6), _r(-0.4, 0.9), 0.0), Color(2.0, 2.1, 2.3), _r(0.08, 0.15), _r(0.4, 0.7), -1.5, 0.6)
			if i == 3:
				Snd.sfx("givre_cast", -6.0, 0.8, 0.02)
		var grow := 1.0 - exp(-k * 3.6)
		var down := pow(clampf((t - 1.5 - 0.02 * absf(float(i) - 3.0)) / 0.22, 0.0, 1.0), 2.0)
		var shake := (1.0 - grow) + 1.5 * smoothstep(1.35, 1.5, t)
		n.visible = down < 1.0
		_turn(n, SpellSig.w3(at, 0.0) - c.y * n.pixel_size * 72.0 * (1.0 - grow * (1.0 - down)) + c.x * 0.05 * shake * sin(t * 77.0 + float(i) * 2.0), 0.0, Vector2(0.7 + 0.3 * grow, 1.0))
		n.modulate = Color.WHITE.lerp(Color(0.42, 0.46, 0.85), night)
	var crest := SpellSig.w3(s["pos"], 0.0) + c.y * 1.4 - c.z * 0.8
	for j in range(2): # soleil et lune se poursuivent par-dessus la chaîne
		var a := age * TAU * 2.0 + PI * float(j)
		var n := _held(s["sky"][j])
		if n != null:
			n.visible = age > 0.0 and age < 1.0 and sin(a) > -0.25
			if n.visible:
				_turn(n, crest - c.x * cos(a) * 3.7 + c.y * sin(a) * 3.3, a * 0.5 if j == 0 else 0.0)
	if _once(s, "shut", CLOSE): # tout se referme d'un bloc
		for i in range(4):
			var p := Vector2([2.2, 6.8, 2.2, 6.8][i], [4.0, 5.5, 10.0, 11.5][i])
			_slam(p, 2.4, 1.2, AMBER, "physique", STONE if i % 2 == 0 else LAVA)
		_jolt(Vector2(4.5, 8.0), 12.0, 1.2)
		sig.line("shock", {"pos": s["pos"], "r": 8.0, "dur": 0.6, "color": Color("fff0d0")})
		f._shock_cam(1.0, 0.0, 1.3)
		f._flash_next = 0.6 * f._veil(AMBER)
		f._rumble_left = 1.0
		Snd.sfx("seisme_boom", 5.0, 0.5, 0.02)
		Snd.sfx("rubble", 2.0, 0.6, 0.03)


func _d_cataclysme(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var age := (t - 0.4) / 0.85
	var crest := SpellSig.w3(s["pos"], 0.0) + c.y * 1.4 - c.z * 0.9
	if age > 0.0 and age < 1.0: # traînées du temps qui file
		for j in range(2):
			for i in range(1, 10):
				var a := age * TAU * 2.0 + PI * float(j) - 0.09 * float(i)
				if sin(a) > -0.1:
					n = _dot(mm, n, cap, crest - c.x * cos(a) * 3.7 + c.y * sin(a) * 3.3, 0.34 - 0.03 * float(i), Color(1.9, 1.2, 0.35) if j == 0 else Color(0.7, 0.8, 1.5))
	for q: Array in s["vents"]: # fontaines de lave
		var h := t - float(q[1])
		if h < 0.0 or h > 1.15:
			continue
		for i in range(26):
			var k := h - 0.35 * _h(float(i) * 1.9)
			if k < 0.0:
				continue
			var y := 0.1 + (4.2 + 2.6 * _h(float(i) * 3.1)) * k - 7.5 * k * k
			if y > 0.0:
				n = _dot(mm, n, cap, SpellSig.w3(q[0], y) + Vector3((_h(float(i) * 5.7) - 0.5) * 2.6 * k, 0.0, (_h(float(i) * 7.3) - 0.5) * 2.0 * k), 0.24 * (1.0 - k * 0.7), LAVA[0] if k < 0.18 else LAVA[1 + i % 2])
	if t < CLOSE: # braises qui montent des failles
		for i in range(50):
			var k := fposmod(t * (0.6 + 0.5 * _h(float(i) * 2.2)) + _h(float(i)), 1.0)
			if k < t * 3.0:
				n = _dot(mm, n, cap, SpellSig.w3(Vector2(9.0 * _h(float(i) * 1.7), 1.5 + 13.5 * _h(float(i) * 4.3)), 0.1 + 2.4 * k) + c.x * 0.2 * sin(k * 9.0 + float(i)), 0.15 * (1.0 - k), LAVA[i % 2])
	return n


# ================================================================ Lumière

const LIT := 0.34 ## allumage du phare
const SWEEP := 5.0 ## rad/s, comme dans le shader

## Purifier : le phare d'Alexandrie sort de la brume ; ses deux rayons la balaient, et laissent derrière eux une mer calme et dorée.
func s_purifier(ph: String, e: Dictionary) -> bool:
	if ph != "pillar":
		return false
	var pos: Vector2 = e["pos"]
	var r := float((GameData.spells()["purifier"] as Dictionary).get("radius", 2.5))
	ground(158, pos, Vector2.ONE * r * 2.2, 2.6, Color("8a7ab8"), Color("ffe08a"), LIT)
	var rays: Array = []
	for i in range(2):
		rays.append(ground(159, pos, Vector2(r * 1.3, 1.5), 2.05, AMBER, Color("ffe9a8")))
	_start("purifier", {"pos": pos, "r": r, "color": "FFF6C8"}, 2.6, {"tower": _blade("pharos", 0.4, 2.6, Vector2(0.0, 59.0)), "rays": rays})
	fx.feel._shock_cam(0.35, 0.0, 0.3)
	fx._light(SpellSig.w3(pos, 2.2), Color("ffe6a0"), r * 1.8, 2.8, 2.0, 0.4)
	Snd.sfx("purif_cast", 0.0, 0.9, 0.03)
	return true


func _lamp(s: Dictionary) -> Vector3:
	return SpellSig.w3(s["pos"], 0.0) + _cam().y * 106.0 * SpellFx.TEXEL * 0.4


func _u_purifier(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var tower := _held(s["tower"])
	var gone := smoothstep(2.05, 2.5, t)
	if tower != null:
		tower.visible = gone < 1.0
		_turn(tower, SpellSig.w3(pos, 0.0) - c.y * 2.9 * (1.0 - _pop(t, 10.0) * (1.0 - gone)), 0.0)
	var a := (t - LIT) * SWEEP - PI * 0.5
	var lamp := _lamp(s)
	for i in range(2):
		var mi: Variant = s["rays"][i]
		if not is_instance_valid(mi):
			continue
		var ray := mi as MeshInstance3D
		ray.visible = t > LIT and t < 2.0
		var to := SpellSig.w3(pos + Vector2.from_angle(a + PI * float(i)) * r * 1.02, 0.1)
		var dx := (to - lamp).normalized()
		var up := (c.z - dx * c.z.dot(dx)).normalized()
		ray.global_transform = Transform3D(Basis(dx * lamp.distance_to(to) / (r * 1.3), up, dx.cross(up)), (lamp + to) * 0.5)
		if t > LIT and t < 1.9:
			fx.feel._spark(pos + Vector2.from_angle(a + PI * float(i)) * r * _r(0.4, 1.0), 0.1, Vector3(0.0, _r(0.8, 2.4), 0.0), [Color(2.4, 2.1, 1.2), Color(1.2, 1.9, 2.2)][i], _r(0.06, 0.13), _r(0.4, 0.7), 0.0, 0.8)
	if _once(s, "lit", LIT):
		fx._flash(lamp, 2.4, Color("fff0c0"), 0.16)
		sig.line("shock", {"pos": pos, "r": r, "dur": 0.5, "color": Color("ffe9a8")})
		fx.feel._shock_cam(0.3, 0.0, 0.2)
		Snd.sfx("lumiere_boom", -2.0, 0.9, 0.03)
	if _tick(s, t, LIT + PI / SWEEP, PI / SWEEP, 2.0): # chaque passage
		sig.line("vring", {"pos": pos, "h": 0.1, "r": r, "r0": r * 0.3, "dur": 0.45, "color": Color("bff4ff")})
		Snd.sfx("sw_ping", -5.0, 0.9 + 0.2 * float(s["tk"]), 0.02)
	if _once(s, "clear", 2.02):
		fx._flash(lamp, 3.2, Color.WHITE, 0.2)
		sig.line("rays", {"pos": pos, "r": r * 1.1, "n": 14, "dur": 0.5, "color": Color("fff6c8"), "rot": 0.2})
		_drops(pos, 16, 5.0, [Color(2.4, 2.1, 1.3), Color(1.2, 1.9, 2.2)], 0.12)
		Snd.sfx("purif_boom", 0.0, 1.0, 0.03)


func _d_purifier(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t < LIT:
		return n
	var c := _cam()
	var lamp := _lamp(s) + c.z * 0.3
	var on := 1.0 - smoothstep(2.0, 2.2, t)
	var z := 0.34 * on * (1.0 + 0.2 * sin(t * 26.0))
	n = _dot(mm, n, cap, lamp, z, Color(2.8, 2.6, 2.0))
	for i in range(8): # la lanterne rayonne
		var a := TAU * float(i) / 8.0 + t * 1.5
		for j in range(1, 4):
			n = _dot(mm, n, cap, lamp + (c.x * cos(a) + c.y * sin(a)) * (0.2 * float(j) + 0.03 * sin(t * 20.0 + float(i))), z * (0.4 - 0.1 * float(j)), Color(2.4, 1.7, 0.7))
	var g := (t - 2.05) / 0.5
	if g > 0.0 and g < 1.0: # il s'envole en étincelles
		for i in range(50):
			var p := SpellSig.w3(s["pos"], 0.2 + 2.0 * _h(float(i) * 1.3)) + c.x * (_h(float(i) * 2.9) - 0.5) * 1.1 + c.y * g * (0.6 + 1.2 * _h(float(i) * 4.7))
			n = _dot(mm, n, cap, p, 0.12 * (1.0 - g), Color(2.4, 2.1, 1.2) if i % 2 == 0 else Color(1.3, 1.9, 2.2))
	return n
