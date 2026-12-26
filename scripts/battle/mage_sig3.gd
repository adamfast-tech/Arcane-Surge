class_name MageSig3
extends MageSig2
## Suite des sorts du Mage animés sur mesure : Ombre et Arcane. Mêmes règles que MageSig.
## Images : MageArt3 ; décors : shaders/spell_ground5.gdshader.

const ART5 := {"trait_ombre": ["ronin0", "ronin1"], "vortex_ombre": [], "brume_funeste": ["streetlamp", "jack0", "jack1"], "maree_ombre": ["kraken"], "puits_neant": [],
	"eclipse": ["orsun", "blackmoon", "planet0", "planet1", "planet2", "orbase"], "moisson_ames": ["anubis", "scalebeam", "scalepan", "plume"], "miasme": ["pithos0", "pithos1", "pitholid", "evil0", "evil1"],
	"projectile_arcanique": ["tarot0", "tarot1"], "onde_arcanique": ["tuning"], "bouclier_arcanique": [], "rayon_arcanique": ["prism"], "distorsion": ["bob"], "nova_arcanique": [],
	"dechirure": ["titanfist", "mshard0", "mshard1", "mshard2"], "rune_piege": ["leg0", "leg1"]}
const NIGHT := [Color(0.05, 0.01, 0.1), Color(0.75, 0.4, 1.5), Color(0.2, 0.08, 0.4)]
const SPELL := [Color(2.2, 1.9, 2.6), Color(1.3, 0.75, 2.3), Color(0.6, 0.3, 1.4)]
const BRASS := [Color(1.7, 1.2, 0.45), Color(1.0, 0.6, 0.2)]
const VIOLET := Color("7a3cf0")
const LILAC := Color("e2ccff")
const ORCHID := Color("b07cff")


func _prepare() -> void:
	super()
	_warm(ART5, 120)


# ================================================================ outils

func _rainbow(k: float) -> Color:
	return Color.from_hsv(k * 0.83, 0.72, 1.0) * 1.7


## Rapproche un sprite de la caméra pour qu'il passe devant ce qui l'entoure.
func _near(at: Vector3, k: float) -> Vector3:
	return at + _cam().z * k


func _skin(n: Sprite3D, art: String) -> void:
	if n != null:
		n.texture = NecroArt.get_tex(art)


# ================================================================ Ombre

const SHEATHE := 0.42

## Trait d'ombre : un rônin traverse la colonne d'un trait ; il rengaine, et la coupure s'ouvre derrière lui.
func s_trait_ombre(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var a := Vector2(float(e["x"]), float(e["y0"]))
	var b := Vector2(a.x, float(e["y1"]))
	ground(120, (a + b) * 0.5, Vector2(2.4, b.y - a.y), 1.05, VIOLET, LILAC, SHEATHE)
	var trail: Array = []
	for i in range(6):
		trail.append(_blade("ronin0", 0.6, 0.6, Vector2(0.0, 20.0)))
	_start("trait_ombre", {"pos": a, "r": 0.6}, 1.2, {"b": b, "stop": Vector2(a.x, minf(b.y - 1.2, 11.6)), "trail": trail, "end": _blade("ronin1", 0.62, 1.2, Vector2(0.0, 27.0))})
	Snd.sfx("lame_proj", 0.0, 1.5, 0.04)
	return true


func _u_trait_ombre(s: Dictionary, t: float, _delta: float) -> void:
	var a: Vector2 = s["pos"]
	var stop: Vector2 = s["stop"]
	for i in range(6): # images rémanentes, la dernière est lui
		var n := _held(s["trail"][i])
		if n == null:
			continue
		var k := float(i + 1) / 6.0
		var on := t >= 0.1 * k and t < 0.12 + 0.2 * k
		n.visible = on
		if on:
			_turn(n, SpellSig.w3(a.lerp(stop, k) + Vector2(0.1 * sin(k * 9.0), 0.0), 0.0), 0.35, Vector2.ONE * (0.8 + 0.2 * k))
			n.modulate = Color(0.75, 0.45, 1.6) if i < 5 else Color.WHITE
	var end := _held(s["end"])
	if t > 0.32 and t < 0.86:
		var clack := exp(-absf(t - SHEATHE) * 24.0)
		_turn(end, SpellSig.w3(stop, 0.0), 0.0, Vector2(1.0 + 0.1 * clack, 1.0 - 0.08 * clack))
	elif end != null:
		end.visible = false
	if _once(s, "clack", SHEATHE): # la lame rentre : la coupure s'ouvre
		var f := fx.feel
		f._shock_cam(0.5, 0.3, 0.45)
		Snd.sfx("trap_snap", -4.0, 1.9, 0.02)
		Snd.sfx("lame_boom", 1.0, 0.8, 0.04)
		fx._flash(SpellSig.w3(stop, 0.7), 1.2, LILAC, 0.1)
		for i in range(9):
			var p := a.lerp(s["b"], (float(i) + 0.5) / 9.0)
			_jolt(p, 0.95, 0.9)
			_drops(p, 5, 5.0, [NIGHT[0], NIGHT[1], SPELL[0]], 0.13)
			f._puff(p, 0.2, Vector3(_r(-1.6, 1.6), _r(0.4, 1.4), 0.0), _r(0.4, 0.7), _r(0.4, 0.7), 0.0, 0.05, "ombre")


func _d_trait_ombre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t < 0.84:
		return n
	var k := (t - 0.84) / 0.36
	var c := _cam()
	for i in range(40): # il se défait en pétales noirs
		var h := _h(float(i) * 1.7)
		var p := SpellSig.w3(s["stop"], 0.1 + 1.7 * _h(float(i) * 3.1)) + c.x * (0.5 * (h - 0.5) + 1.4 * k * (h - 0.2)) + c.y * 0.9 * k * k
		n = _dot(mm, n, cap, p, 0.17 * (1.0 - k), NIGHT[1] if i % 5 == 0 else NIGHT[0])
	return n


const GLASS := Vector2(2.7, 3.1) ## tornade-sablier : largeur, hauteur

## Vortex d'ombre : un trou noir étrangle une tornade en son milieu ; le bas avale le sol, le haut tourne à l'envers de l'autre côté, puis tout s'effondre dans le trou.
func s_vortex_ombre(ph: String, e: Dictionary) -> bool:
	if ph != "vortex":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	ground(121, pos, Vector2.ONE * r * 2.25, dur + 0.45, VIOLET, LILAC, dur)
	_start("vortex_ombre", e, dur + 0.45, {"end": dur, "mid": _near(SpellSig.w3(pos, 0.0) + _cam().y * 0.95, 0.5)})
	_panel(140, (_scenes[-1]["mid"] as Vector3) + _cam().y * GLASS.y * 0.13, GLASS, dur + 0.45, VIOLET, LILAC, dur)
	fx._light(SpellSig.w3(pos, 1.3), ORCHID, r * 1.6, 2.4, dur, 0.3)
	fx.feel._rumble_left = 0.8
	fx.feel._shock_cam(0.4, 0.0, -0.4)
	Snd.sfx("whirlpool", 0.0, 0.7, 0.03)
	Snd.sfx("sw_sub", 2.0, 0.7, 0.03)
	return true


func _u_vortex_ombre(s: Dictionary, t: float, _delta: float) -> void:
	var end := float(s["end"])
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if _tick(s, t, 0.4, 0.5, end - 0.1): # le trou avale : tout est tiré vers lui
		sig.line("vring", {"pos": pos, "h": 0.1, "r": r * 0.2, "r0": r, "dur": 0.4, "color": ORCHID})
		_jolt(pos, r, -0.35)
		Snd.sfx("sw_air", -7.0, _r(0.55, 0.7), 0.05)
	if _once(s, "fall", end): # la tornade s'effondre dans le trou
		sig.line("vring", {"pos": pos, "h": 0.1, "r": 0.1, "r0": r * 1.05, "dur": 0.36, "color": Color.WHITE})
		_jolt(pos, r, -0.9)
		fx.feel._shock_cam(0.35, 0.0, -0.4)
		Snd.sfx("sw_whisper", 2.0, 0.5, 0.02)
	if _once(s, "pop", end + 0.4):
		fx._flash(s["mid"], 2.6, Color.WHITE, 0.12)
		_slam(pos, r * 0.8, 0.75, ORCHID, "ombre", [SPELL[0], NIGHT[1], NIGHT[2]])
		Snd.sfx("astral_boom", 1.0, 0.6, 0.03)


## Trajet d'un débris (u de 0 à 1) : spirale au sol, montée dans l'entonnoir, passage du trou, sortie à l'envers.
func _swallowed(s: Dictionary, i: int, u: float) -> Vector3:
	var c := _cam()
	var foot := SpellSig.w3(s["pos"], 0.08)
	var a := float(i) * 2.399
	if u < 0.4:
		var k := u / 0.4
		var d := float(s["r"]) * lerpf(0.95, 0.4, k * k)
		a -= 5.0 * k * k
		return foot + Vector3(cos(a) * d, 0.12 * k, -sin(a) * d)
	var v := (u - 0.4) / 0.6 * 2.0 - 1.0 # -1 en bas, 0 au trou, 1 en haut
	a -= 5.0 + 9.0 * (1.0 - absf(v)) * signf(-v) + (0.0 if v < 0.0 else 18.0)
	var wide := 0.1 + (0.7 * v * v if v < 0.0 else 1.0 * pow(v, 1.25))
	return (s["mid"] as Vector3) + c.x * cos(a) * wide + c.y * (v * (0.95 if v < 0.0 else 1.62) + 0.24 * sin(a) * wide) - c.z * sin(a) * wide


func _d_vortex_ombre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var fall := t - float(s["end"])
	var c := _cam()
	if fall > 0.0: # derniers débris étirés en fils vers le trou
		if fall < 0.36:
			for i in range(16):
				var a := TAU * float(i) / 16.0 + 0.4 * _h(float(i))
				for j in range(6):
					var k := clampf(1.0 - fall / 0.36 * 1.5 + 0.09 * float(j), 0.0, 1.0)
					n = _dot(mm, n, cap, (s["mid"] as Vector3) + (c.x * cos(a) + c.y * sin(a)) * (0.45 + 1.6 * k * k), 0.05 + 0.07 * k, SPELL[0] if j < 2 else SPELL[1])
		return n
	var in_ := minf(1.0, t * 4.0)
	for i in range(64):
		var u := fposmod(_h(float(i) * 2.1) + t * (0.34 + 0.14 * _h(float(i))), 1.0)
		if u > 0.6 and u < 0.78: # derrière l'horizon : on ne voit plus rien
			continue
		var pull := exp(-maxf(0.0, absf(u - 0.69) - 0.09) * 14.0) # près du trou, il s'étire en fil
		var size := (0.09 + 0.1 * _h(float(i) * 5.0)) * in_ * (1.0 - smoothstep(0.9, 1.0, u)) * (1.0 - 0.55 * pull)
		var col: Color = (Color(0.46, 0.38, 0.75) if i % 3 != 0 else SPELL[1]) if u < 0.7 else (Color(0.04, 0.0, 0.08) if i % 3 != 0 else SPELL[0])
		for j in range(1 + int(4.0 * pull)):
			n = _dot(mm, n, cap, _swallowed(s, i, maxf(0.0, u - 0.012 * float(j))), size, col)
	return n


## Brume funeste : un réverbère s'allume dans la brume ; une silhouette en haut-de-forme y paraît, frappe et se dissout, à chaque seconde.
func s_brume_funeste(ph: String, e: Dictionary) -> bool:
	if ph != "vortex":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var pos: Vector2 = e["pos"]
	var life := dur + 0.5
	ground(122, pos, Vector2.ONE * r * 2.3, life, VIOLET, Color("ffc868"))
	for i in range(3):
		_panel(136, SpellSig.w3(pos + Vector2(0.0, r * [0.75, 0.05, -0.65][i]), 0.55), Vector2(r * 2.9, 2.0), life, Color("2c2348"), Color("a89cc8"), float(i) * 4.0)
	_start("brume_funeste", e, life, {"end": dur, "lamp": _blade("streetlamp", 0.56, life, Vector2(0.0, 44.0)), "jack": _blade("jack0", 0.52, life, Vector2(0.0, 33.0)), "spot": pos, "cut": -9.0})
	Snd.sfx("sw_whisper", 1.0, 0.7, 0.05)
	return true


func _u_brume_funeste(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var f := fx.feel
	var gone := smoothstep(end + 0.05, end + 0.4, t)
	var lamp := pos + Vector2(0.5, 0.36) * r * 1.15
	_turn(_held(s["lamp"]), SpellSig.w3(lamp, 0.0), 0.03 * exp(-t * 3.0) * sin(t * 40.0), Vector2(1.0, _pop(t, 9.0) * (1.0 - gone)))
	if _once(s, "lit", 0.35):
		var glow := SpellSig.w3(lamp, 0.0) + _cam().y * 2.3
		fx._light(glow, Color("ffb648"), 4.5, 3.2, end - 0.35, 0.25)
		fx._flash(glow, 2.4, Color("ffd890"), 0.2)
		Snd.sfx("sw_spark", -3.0, 0.8, 0.05)
	var beat := fposmod(t - 0.1, 1.0)
	var jack := _held(s["jack"])
	if _tick(s, t, 0.3, 1.0, end - 0.5): # il choisit sa proie
		var prey := _caught(pos, r * 0.8, 9).filter(func(c: Array) -> bool: return (c[0] as Unit).alive)
		s["spot"] = prey[_rng.randi() % prey.size()][1] if not prey.is_empty() else pos + Vector2.from_angle(_rng.randf() * TAU) * r * 0.5
		s["side"] = -s.get("side", 1.0)
		_ring_puffs(s["spot"], 0.2, 5, "ombre", 0.7, 0.9, Color(0.4, 0.36, 0.6))
		Snd.sfx("sw_whisper", -2.0, _r(0.8, 1.1), 0.05)
	var spot: Vector2 = s["spot"]
	var sd := float(s.get("side", 1.0))
	if jack != null:
		jack.visible = beat > 0.2 and beat < 0.92 and t > 0.3 and t < end
		if jack.visible:
			var strike := beat > 0.56
			_skin(jack, "jack1" if strike else "jack0")
			jack.flip_h = sd < 0.0
			var k := smoothstep(0.2, 0.32, beat)
			var lunge := exp(-(beat - 0.56) * 7.0) * float(strike)
			_turn(jack, SpellSig.w3(spot + Vector2(-0.75 * sd + 0.4 * sd * lunge, -0.1), 0.0), -sd * 0.16 * lunge, Vector2(k * (1.0 + 0.15 * lunge), 1.0) * (1.0 if beat < 0.82 else 1.0 - (beat - 0.82) * 4.0))
	if t > 0.5 and t < end - 0.05 and beat > 0.58 and beat < 0.9 and t - float(s["cut"]) > 0.5: # l'éclair de la lame
		s["cut"] = t
		sig.line("slash", {"a": spot + Vector2(-1.0 * sd, 0.45), "b": spot + Vector2(1.0 * sd, -0.4), "h": 0.7, "dur": 0.24, "color": Color("ffffff")})
		sig.line("slash", {"a": spot + Vector2(-0.8 * sd, -0.4), "b": spot + Vector2(0.9 * sd, 0.4), "h": 0.6, "dur": 0.3, "color": Color("e04a6a")})
		_jolt(spot, 1.0, 0.8)
		_drops(spot, 9, 5.0, [Color(1.6, 0.15, 0.3), Color(0.7, 0.05, 0.15), SPELL[0]], 0.12)
		f._shock_cam(0.3, 0.25 * sd, 0.2)
		Snd.sfx("lame_hit", 0.0, 1.25, 0.05)
	if _rng.randf() < 0.12 and t < end - 0.2:
		var q := pos + Vector2.from_angle(_rng.randf() * TAU) * r * _r(0.3, 0.95)
		f._puff(q, 0.1, Vector3(_r(0.2, 0.7), _r(0.05, 0.3), 0.0), _r(0.7, 1.2), _r(0.9, 1.4), 0.0, 0.03, "ombre", Color(0.5, 0.46, 0.7))


const ARMS := 8

## Marée d'ombre : un kraken d'encre crève le sol ; ses huit bras claquent en étoile et repoussent tout.
func s_maree_ombre(ph: String, e: Dictionary) -> bool:
	if ph != "wave":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(123, pos, Vector2.ONE * r * 2.3, 1.9, VIOLET, LILAC)
	_start("maree_ombre", e, 1.75, {"head": _blade("kraken", 0.56, 1.75, Vector2(0.0, 33.0))})
	_slam(pos, r, 0.9, ORCHID, "ombre", NIGHT)
	Snd.sfx("roar_kraken", 0.0, 1.25, 0.04)
	Snd.sfx("wave_crash", 1.0, 0.9, 0.05)
	return true


func _u_maree_ombre(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var down := smoothstep(1.25, 1.7, t)
	var hit := exp(-absf(t - 0.2) * 9.0)
	_turn(_held(s["head"]), _near(SpellSig.w3(pos, 0.15 - 3.8 * down * down), 0.9), 0.05 * sin(t * 9.0), Vector2(1.0 + 0.16 * hit, _pop(t, 11.0) * (1.0 - 0.14 * hit)))
	if _once(s, "slap", 0.17): # les bras frappent
		for i in range(ARMS):
			var p := pos + Vector2.from_angle(TAU * (float(i) + 0.5) / float(ARMS)) * r * 0.9
			_ring_puffs(p, 0.12, 4, "ombre", 0.55, 2.4)
			_drops(p, 6, 5.5, [NIGHT[0], NIGHT[1], LILAC], 0.14)
		_jolt(pos, r + 0.4, 1.3)
		sig.line("shock", {"pos": pos, "r": r * 1.25, "dur": 0.4, "color": LILAC})
		fx.feel._shock_cam(0.75, 0.0, 0.6)
		Snd.sfx("tentacle", 3.0, 0.8, 0.04)
	if _once(s, "dive", 1.45):
		_drops(pos, 22, 6.0, NIGHT, 0.17)
		sig.line("shock", {"pos": pos, "r": 1.4, "dur": 0.4, "color": ORCHID})
		Snd.sfx("wave_swoosh", -1.0, 0.8, 0.05)


func _d_maree_ombre(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var up := smoothstep(0.0, 0.1, t)
	var slap := smoothstep(0.08, 0.18, t) # dressés, puis abattus
	var back := smoothstep(0.95, 1.55, t)
	var c := _cam()
	for i in range(ARMS):
		var d := Vector2.from_angle(TAU * (float(i) + 0.5) / float(ARMS))
		var side := d.orthogonal() * (1.0 if i % 2 == 0 else -1.0)
		var long := r * 1.02 * up * (1.0 - back)
		if long < 0.1:
			continue
		for j in range(17):
			var u := float(j) / 16.0
			var curl := pow(u, 2.2) * (0.35 + 0.22 * sin(t * 8.0 + float(i) * 1.3)) * smoothstep(0.2, 0.55, t)
			var high := lerpf(2.7 * sin(u * 1.5), 0.85 * sin(u * PI) * (1.0 - 0.75 * u) + 0.12, slap) + 0.16 * sin(u * 7.0 - t * 12.0) * u * slap
			var p := SpellSig.w3(pos + d * long * lerpf(0.4 * u, 0.16 + 0.84 * u, slap) + side * curl * 0.9, high)
			var size := 0.46 * (1.0 - 0.74 * u)
			n = _dot(mm, n, cap, p - c.z * 0.1, size + 0.12, NIGHT[0])
			n = _dot(mm, n, cap, p, size, Color(0.42, 0.18, 0.85) if j % 2 == 0 else Color(0.34, 0.13, 0.72))
			if j % 2 == 1:
				n = _dot(mm, n, cap, p + c.z * 0.1 - c.y * size * 0.22, size * 0.4, Color(1.35, 0.95, 1.7))
	return n


## Puits du néant : un puits initiatique s'ouvre, ses galeries à torches descendent sans fin vers une étoile qui appelle, puis il se referme.
func s_puits_neant(ph: String, e: Dictionary) -> bool:
	if ph != "vortex":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var mi := ground(124, e["pos"], Vector2.ONE * r * 2.3, dur + 0.4, Color("ff9a3c"), LILAC, 0.0)
	_start("puits_neant", e, dur + 0.4, {"end": dur, "well": mi, "toll": -9.0})
	fx._light(SpellSig.w3(e["pos"], 0.6), Color("b48cff"), r * 1.7, 2.0, dur, 0.2)
	fx.feel._rumble_left = 1.0
	Snd.sfx("quake", 0.0, 0.8, 0.04)
	return true


func _u_puits_neant(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	if _once(s, "open", 0.05):
		_ring_puffs(pos, r * 0.8, 22, "physique", 0.8, 2.6, Color(0.6, 0.55, 0.8))
		_drops(pos, 26, 7.0, [Color(0.5, 0.45, 0.7), Color(0.3, 0.26, 0.45)], 0.2)
	if _tick(s, t, 0.8, 1.0, end - 0.2): # l'étoile du fond appelle
		s["toll"] = t
		sig.line("vring", {"pos": pos, "h": 0.1, "r": r * 0.2, "r0": r, "dur": 0.4, "color": LILAC})
		sig.line("shock", {"pos": pos, "r": r * 0.95, "dur": 0.5, "color": ORCHID})
		_jolt(pos, r + 0.2, -0.7)
		fx._flash(SpellSig.w3(pos, 0.2), 2.6, LILAC, 0.2)
		fx.feel._shock_cam(0.3, 0.0, -0.25)
		Snd.sfx("gong_day", -3.0, 0.62, 0.02)
	if is_instance_valid(s["well"]):
		((s["well"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("power", exp(-(t - float(s["toll"])) * 2.6))
	if _once(s, "shut", end + 0.22): # la dalle retombe
		_slam(pos, r * 0.7, 0.8, LILAC, "physique", [Color(0.5, 0.45, 0.7), SPELL[1]])
		Snd.sfx("rubble", 0.0, 0.8, 0.05)
		Snd.sfx("terre_boom", 1.0, 0.7, 0.04)


func _d_puits_neant(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if t > float(s["end"]) + 0.1:
		return n
	var in_ := minf(1.0, t * 3.0)
	for i in range(96): # pierres et braises qui tombent en spirale
		var u := fposmod(_h(float(i) * 1.9) + t * (0.32 + 0.16 * _h(float(i) * 4.0)), 1.0)
		var a := float(i) * 2.399 + t * 0.5 + u * u * 5.0
		var stone := i % 3 == 0
		var p := pos + Vector2(cos(a), sin(a)) * r * lerpf(1.0, 0.1, pow(u, 0.8))
		var high := (0.5 if stone else 0.9) * sin(minf(1.0, u * 2.2) * PI) * _h(float(i) * 7.0) + 0.09
		n = _dot(mm, n, cap, SpellSig.w3(p, high), (0.2 if stone else 0.1) * (1.0 - u * 0.75) * in_, Color(0.5, 0.45, 0.68) if stone else (SPELL[1] if i % 2 == 0 else Color(2.0, 1.2, 0.5)))
	return n


const ORBITS := [["planet0", 0.95, 1.7, 0.62], ["planet1", 1.5, -1.3, 0.74], ["planet2", 2.1, 1.0, 0.86]] ## image, rayon, tours, instant où l'astre se cale

## Éclipse : un planétaire de laiton tourne, ses astres se calent un à un ; la lune noire couvre le soleil et l'ombre s'abat.
func s_eclipse(ph: String, e: Dictionary) -> bool:
	match ph:
		"spell":
			var balls: Array = []
			for o: Array in ORBITS:
				balls.append(_blade(o[0], 0.85, 2.6))
			_start("eclipse", e, 2.6, {"hit": -1.0, "base": _blade("orbase", 0.7, 2.6, Vector2(0.0, 26.0)), "sun": _blade("orsun", 0.66, 2.6), "moon": _blade("blackmoon", 0.62, 2.6), "balls": balls})
			fx.feel._dim_to = 1.0
			fx.feel._dim_left = 1.7
			Snd.sfx("forge_goggles", 0.0, 0.8, 0.03)
			return true
		"meteor":
			return true
		"explosion":
			var s := _flying("eclipse")
			var pos: Vector2 = e["pos"]
			var r := float(e["r"])
			if s.is_empty():
				s = _start("eclipse", e, 2.6, {"base": null, "sun": null, "moon": null, "balls": [null, null, null], "t": 1.0})
			s["hit"] = s["t"]
			ground(126, pos, Vector2.ONE * r * 2.1, 2.0, VIOLET, LILAC)
			_panel(125, _near(_sun(s), 0.5), Vector2.ONE * 5.4, 1.0, ORCHID, Color("fff4e0"))
			_slam(pos, r, 1.15, LILAC, "ombre", NIGHT)
			fx.feel._flash_next = 0.5 * fx.feel._veil(LILAC)
			Snd.sfx("ombre_boom", 3.0, 0.7, 0.03)
			Snd.sfx("gong_day", 1.0, 0.7, 0.02)
			return true
	return false


func _sun(s: Dictionary) -> Vector3:
	return SpellSig.w3(s["pos"], 1.0) + _cam().y * 2.6


func _dial(i: int, t: float) -> float:
	var o: Array = ORBITS[i]
	return -PI * 0.5 + float(o[2]) * TAU * pow(1.0 - clampf(t / float(o[3]), 0.0, 1.0), 1.7)


func _u_eclipse(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var sun := _sun(s)
	var pop := _pop(t, 10.0)
	var fall := maxf(0.0, t - 1.95) # la machine se défait
	var away := smoothstep(1.7, 1.95, t)
	var drop := 5.0 * fall * fall * 3.0
	_turn(_held(s["base"]), SpellSig.w3(s["pos"], 0.0) - c.y * drop * 0.6, 0.0, Vector2(1.0, pop))
	_turn(_held(s["sun"]), sun - c.y * drop, t * 0.7, Vector2.ONE * pop * (1.0 + 0.2 * exp(-absf(t - 1.95) * 7.0)))
	var moon := _held(s["moon"])
	if moon != null:
		moon.visible = t > 0.45
		if moon.visible:
			_turn(moon, _near(sun, 0.6) + (c.x * -1.0 + c.y * 0.55) * 3.0 * (1.0 - smoothstep(0.45, 0.95, t)) + (c.x * 1.1 - c.y * 0.4) * 2.6 * away - c.y * drop, 0.0, Vector2.ONE * smoothstep(0.45, 0.6, t))
	for i in range(3):
		var a := _dial(i, t)
		var rad := float(ORBITS[i][1]) * pop
		_turn(_held(s["balls"][i]), sun + c.x * cos(a) * rad + c.y * sin(a) * rad * 0.42 - c.z * sin(a) * rad * 0.35 - c.y * drop * (1.0 + 0.3 * float(i)) + c.x * fall * (float(i) - 1.0) * 2.0, 0.1 * sin(t * 3.0) + fall * 6.0, Vector2.ONE * pop)
		if _once(s, "lock%d" % i, float(ORBITS[i][3])): # cran
			fx._flash(sun + c.y * -rad * 0.42, 1.3, GOLD, 0.1)
			fx.feel._shock_cam(0.12, 0.0, 0.1)
			Snd.sfx("rune_set", -2.0, 0.9 + 0.18 * float(i), 0.02)
	if _once(s, "dawn", 1.92): # le soleil reparaît
		fx._flash(sun, 5.0, Color("fff0c0"), 0.22)
		sig.line("rays", {"pos": s["pos"], "r": float(s["r"]), "n": 14, "dur": 0.35, "color": Color("ffe6a0")})
		Snd.sfx("star", 2.0, 0.9, 0.03)
		Snd.sfx("rubble", -5.0, 1.5, 0.05)


func _d_eclipse(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var sun := _sun(s)
	if t < 1.95:
		for i in range(3): # bras de laiton et orbites
			var a := _dial(i, t)
			var rad := float(ORBITS[i][1]) * _pop(t, 10.0)
			n = _thread(mm, n, cap, sun - c.z * 0.2, sun + c.x * cos(a) * rad + c.y * sin(a) * rad * 0.42 - c.z * sin(a) * rad * 0.35, 1.0, 0.0, 0.07, BRASS[1], BRASS[0], t)
			for j in range(30):
				var b := TAU * float(j) / 30.0
				n = _dot(mm, n, cap, sun + c.x * cos(b) * rad + c.y * sin(b) * rad * 0.42 - c.z * sin(b) * rad * 0.35, 0.045, BRASS[1])
	var k := t - float(s["hit"])
	if float(s["hit"]) >= 0.0 and k < 0.45: # cône d'ombre
		for i in range(14):
			var d := Vector2.from_angle(TAU * float(i) / 14.0 + 0.3 * k)
			n = _thread(mm, n, cap, sun, SpellSig.w3((s["pos"] as Vector2) + d * float(s["r"]) * 0.92, 0.05), 1.0, 0.0, 0.13 * (1.0 - k / 0.45), NIGHT[2], SPELL[1], t)
	return n


## Moisson des âmes : Anubis se dresse ; les âmes arrachées s'entassent sur sa balance face à la plume de Maât, elle bascule, et il les rend au héros.
func s_moisson_ames(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(127, pos, Vector2.ONE * r * 2.05, 3.0, VIOLET, LILAC)
	var souls := _caught(pos, r, 14)
	for i in range(8 - souls.size()): # peu d'ennemis : des âmes errantes montent du sol
		souls.append([null, pos + Vector2.from_angle(float(i) * 2.4) * r * 0.55])
	_start("moisson_ames", e, 3.1, {"god": _blade("anubis", 0.64, 3.1, Vector2(0.0, 59.0)), "beam": _blade("scalebeam", 0.74, 3.1), "pans": [_blade("scalepan", 0.74, 3.1, Vector2(0.0, -15.0)), _blade("scalepan", 0.74, 3.1, Vector2(0.0, -15.0))],
		"plume": _blade("plume", 0.8, 3.1), "souls": souls, "tip": _tip(e), "tilt": 0.0, "v": 0.0, "a": Vector3.ZERO})
	_slam(pos, r, 1.2, Color("ffd890"), "ombre", [BRASS[0], SPELL[1], NIGHT[1]])
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = 2.2
	fx._light(SpellSig.w3(pos, 2.0), Color("d8a0ff"), r * 1.6, 2.2, 2.4)
	Snd.sfx("ames_boom", 3.0, 0.8, 0.03)
	Snd.sfx("gong_day", 0.0, 0.5, 0.02)
	return true


func _soul_due(i: int) -> float:
	return 0.75 + 0.055 * float(i)


func _u_moisson_ames(s: Dictionary, t: float, delta: float) -> void:
	var c := _cam()
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var souls: Array = s["souls"]
	var gone := smoothstep(2.65, 3.0, t)
	_turn(_held(s["god"]), SpellSig.w3(pos + Vector2(0.0, r * 0.2), -0.1 - 4.2 * gone * gone), 0.0, Vector2(1.0, _pop(t, 9.0)))
	var in_ := 0
	for i in range(souls.size()):
		if t >= _soul_due(i):
			in_ += 1
			if _once(s, "in%d" % i, 0.0):
				s["v"] = float(s["v"]) + 0.55
				Snd.sfx("ames_hit", -9.0, 0.8 + 0.05 * float(i), 0.03)
	# La balance est un vrai fléau : chaque âme lui donne un coup.
	var want := -0.1 + 0.5 * float(in_) / float(souls.size()) if t < 1.95 else -0.1
	s["v"] = (float(s["v"]) + (want - float(s["tilt"])) * 60.0 * delta) * exp(-5.0 * delta)
	s["tilt"] = float(s["tilt"]) + float(s["v"]) * delta
	var a := float(s["tilt"])
	var up := _pop(t - 0.12, 9.0) * (1.0 - gone)
	var mid := SpellSig.w3(pos + Vector2(0.0, r * 0.2), 0.0) + c.y * (1.75 * minf(1.0, up)) + c.z * 0.6
	_turn(_held(s["beam"]), mid, a, Vector2.ONE * up)
	var arm := (c.x * cos(a) + c.y * sin(a)) * 38.0 * 0.74 * SpellFx.TEXEL * up
	for i in range(2):
		var at := mid + arm * (-1.0 if i == 0 else 1.0)
		_turn(_held(s["pans"][i]), at, 0.5 * float(s["v"]) * 0.2, Vector2.ONE * up)
		if i == 0:
			s["a"] = at - c.y * 0.85 * up + c.z * 0.1
		else:
			_turn(_held(s["plume"]), at - c.y * 0.6 * up + c.z * 0.1, -0.5 + 0.1 * sin(t * 4.0), Vector2.ONE * up)
	if _once(s, "verdict", 1.72):
		fx._flash(s["a"], 4.5, Color("ffe0a0"), 0.25)
		sig.line("rays", {"pos": pos, "r": r * 1.1, "n": 18, "dur": 0.4, "color": Color("ffd890")})
		fx.feel._shock_cam(0.6, 0.0, 0.5)
		Snd.sfx("justice_boom", 1.0, 0.8, 0.03)
	if _once(s, "paid", 2.3): # le héros reçoit les âmes
		fx._flash(s["tip"], 2.6, ORCHID, 0.25)
		fx._light(s["tip"], ORCHID, 3.0, 3.0, 0.7)
		Snd.sfx("surge_full", -5.0, 1.1, 0.03)


func _d_moisson_ames(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var souls: Array = s["souls"]
	var pan: Vector3 = s["a"]
	for i in range(souls.size()):
		var due := _soul_due(i)
		var from := SpellSig.w3(souls[i][1], 0.55)
		var u: Unit = souls[i][0]
		var heap := pan + c.x * (0.17 * (float(i % 5) - 2.0) + 0.05 * float(i / 5)) + c.y * (0.12 + 0.17 * float(i / 5))
		var k := clampf((t - 0.2 - 0.03 * float(i)) / (due - 0.2 - 0.03 * float(i)), 0.0, 1.0)
		if t < due: # arrachée du corps, elle monte vers le plateau
			var p := from.lerp(heap, k * k) + c.y * (0.8 * sin(k * PI)) + c.x * 0.3 * sin(k * 9.0 + float(i)) * (1.0 - k)
			if u != null and n < cap:
				n = _shade(mm, n, u, p, 1.0 - 0.5 * k, 1.0 + 0.35 * sin(k * PI), Color(1.5, 1.0, 2.3), 0.9 - 0.4 * k)
			for j in range(5):
				n = _dot(mm, n, cap, p - (heap - from).normalized() * 0.2 * float(j) + c.x * 0.06 * sin(t * 20.0 + float(j)), 0.17 - 0.026 * float(j), SPELL[0] if j == 0 else SPELL[1])
		elif t < 1.95 + 0.02 * float(i): # sur le plateau : une flamme
			n = _dot(mm, n, cap, heap, 0.26, SPELL[1])
			n = _dot(mm, n, cap, heap + c.y * 0.12 + c.z * 0.04, 0.15 + 0.03 * sin(t * 18.0 + float(i)), SPELL[0])
		else: # rendue au héros
			var v := (t - 1.95 - 0.02 * float(i)) / 0.42
			if v < 1.0:
				for j in range(7):
					var w := maxf(0.0, v - 0.035 * float(j))
					n = _dot(mm, n, cap, pan.lerp(s["tip"], w * w) + c.y * 1.5 * sin(w * PI) + c.x * (float(i % 5) - 2.0) * 0.5 * sin(w * PI), 0.24 - 0.028 * float(j), SPELL[0] if j < 2 else SPELL[1])
	return n


## Miasme : la jarre de Pandore se fend, son couvercle saute ; les maux s'en échappent en rubans et imprègnent le sol. Au fond ne reste que l'espoir.
func s_miasme(ph: String, e: Dictionary) -> bool:
	if ph != "ground":
		return false
	var r := float(e["r"])
	_above(ground(128, e["pos"], Vector2.ONE * r * 2.1, 3.9, VIOLET, Color("d8a8ff")))
	var heads: Array = []
	for i in range(7):
		heads.append(_blade("evil0", 0.62, 3.9))
	_start("miasme", e, 3.9, {"jar": _blade("pithos0", 0.56, 3.9, Vector2(0.0, 33.0)), "lid": _blade("pitholid", 0.66, 1.3), "heads": heads})
	_ring_puffs(e["pos"], 0.4, 8, "physique", 0.6, 2.2)
	Snd.sfx("sw_rattle", 2.0, 0.8, 0.04)
	return true


## Chemin d'un des maux : il jaillit du col, retombe et rampe en spirale jusqu'au bord.
func _evil(s: Dictionary, i: int, t: float) -> Vector3:
	var go := clampf((t - 0.5 - 0.07 * float(i)) / 2.5, 0.0, 1.0)
	var a := TAU * float(i) / 7.0 + go * 4.2 + 0.25 * sin(go * 14.0 + float(i))
	var p := (s["pos"] as Vector2) + Vector2(cos(a), sin(a)) * float(s["r"]) * 0.86 * smoothstep(0.03, 0.8, go)
	return SpellSig.w3(p, 0.35 + 0.12 * sin(t * 9.0 + float(i) * 2.0)) + _cam().y * (1.55 * (1.0 - smoothstep(0.12, 0.5, go)) + 1.3 * sin(minf(1.0, go * 4.0) * PI))


func _u_miasme(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var c := _cam()
	var foot := SpellSig.w3(pos, 0.12)
	var rage := smoothstep(0.1, 0.5, t) * float(t < 0.5)
	var gone := smoothstep(3.3, 3.75, t)
	var kick := exp(-(t - 0.5) * 6.0) * float(t >= 0.5)
	_skin(_held(s["jar"]), "pithos1" if t > 0.3 else "pithos0")
	_turn(_held(s["jar"]), foot - c.y * 2.6 * gone * gone, 0.09 * rage * sin(t * 70.0), Vector2(1.0 + 0.14 * kick, _pop(t, 12.0) * (1.0 - 0.12 * kick)))
	var mouth := foot + c.y * 2.0
	var lid := _held(s["lid"])
	if t < 0.5:
		_turn(lid, mouth + c.y * 0.05 * absf(sin(t * 50.0)) * rage, 0.12 * rage * sin(t * 60.0), Vector2.ONE * _pop(t, 12.0))
	else:
		var k := t - 0.5
		_turn(lid, mouth + c.x * 2.6 * k + c.y * (6.0 * k - 9.0 * k * k), -13.0 * k)
	if _once(s, "burst", 0.5):
		fx._flash(mouth, 3.0, LILAC, 0.18)
		fx.feel._shock_cam(0.5, 0.0, -0.35)
		_drops(pos, 18, 7.5, [SPELL[0], SPELL[1], NIGHT[0]], 0.14)
		sig.line("shock", {"pos": pos, "r": r, "dur": 0.5, "color": ORCHID})
		_jolt(pos, r, 0.6)
		Snd.sfx("sw_glass", 0.0, 0.6, 0.03)
		Snd.sfx("malefice_boom", 2.0, 0.8, 0.04)
	for i in range(7):
		var n := _held(s["heads"][i])
		var go := t - 0.5 - 0.07 * float(i)
		if n == null:
			continue
		n.visible = go > 0.0 and go < 2.6
		if n.visible:
			_skin(n, "evil1" if int(t * 7.0 + float(i)) % 2 == 0 else "evil0")
			var p := _evil(s, i, t)
			var v := _evil(s, i, t + 0.03) - p
			n.flip_h = v.dot(c.x) < 0.0
			_turn(n, _near(p, 0.15), clampf(-v.dot(c.x) * 4.0, -0.5, 0.5), Vector2.ONE * minf(1.0, go * 7.0) * (1.0 - smoothstep(2.25, 2.55, go)))
	if _tick(s, t, 0.9, 0.55, 3.0):
		Snd.sfx("sw_whisper", -4.0, _r(0.7, 1.3), 0.1)


func _d_miasme(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	for i in range(7):
		for j in range(15): # rubans
			var q := t - 0.035 * float(j + 1)
			var go := q - 0.5 - 0.07 * float(i)
			if go < 0.0 or go > 2.5:
				continue
			var size := 0.34 * (1.0 - float(j) / 16.0) * (1.0 - smoothstep(2.1, 2.5, go))
			var p := _evil(s, i, q) + c.y * 0.05 * sin(float(j) * 1.4 - t * 14.0)
			n = _dot(mm, n, cap, p, size, Color(0.52, 0.24, 1.0) if j % 3 != 2 else Color(0.9, 0.6, 1.5))
	if t > 2.3 and t < 3.6: # l'espoir
		var k := smoothstep(2.3, 2.8, t)
		var p := SpellSig.w3(s["pos"], 0.12) + c.y * (1.7 + 0.75 * k + 0.07 * sin(t * 6.0)) + c.z * 0.2
		var tw := 0.5 + 0.5 * absf(sin(t * 8.0))
		n = _dot(mm, n, cap, p, 0.2 * k, Color(2.6, 2.3, 1.3))
		for d: Vector3 in [c.x, -c.x, c.y, -c.y]:
			n = _dot(mm, n, cap, p + d * 0.2, 0.11 * k * tw, Color(2.2, 1.6, 0.5))
			n = _dot(mm, n, cap, p + d * 0.33, 0.07 * k * tw, Color(2.0, 1.3, 0.3))
	return n


# ================================================================ Arcane

## Projectile arcanique : une carte de tarot fend l'air, se plante, se retourne : l'Étoile, qui éclate.
func s_projectile_arcanique(ph: String, e: Dictionary) -> bool:
	match ph:
		"fireball":
			_start("projectile_arcanique", {"pos": e["to"], "r": 0.9}, 1.3, {"from": _tip(e), "fly": maxf(0.05, float(e["dur"])), "hit": -1.0, "card": _blade("tarot0", 0.62, 1.3)})
			Snd.sfx("lame_proj", -4.0, 1.7, 0.05)
			return true
		"explosion":
			var s := _flying("projectile_arcanique")
			if s.is_empty():
				return false
			s["hit"] = s["t"]
			var pos: Vector2 = e["pos"]
			s["pos"] = pos
			fx._flash(SpellSig.w3(pos, 0.5), 1.4, LILAC, 0.1)
			_jolt(pos, 1.0, 0.7)
			_drops(pos, 8, 4.0, SPELL, 0.11)
			fx.feel._shock_cam(0.2, 0.15, 0.18)
			Snd.sfx("arcane_hit", -2.0, 1.3, 0.05)
			return true
	return false


func _u_projectile_arcanique(s: Dictionary, t: float, _delta: float) -> void:
	var card := _held(s["card"])
	var pos: Vector2 = s["pos"]
	if card == null:
		return
	if float(s["hit"]) < 0.0:
		var k := minf(1.0, t / float(s["fly"]))
		_turn(card, (s["from"] as Vector3).lerp(SpellSig.w3(pos, 0.7), k) + Vector3(0.0, 0.5 * sin(k * PI), 0.0), -t * 42.0, Vector2(0.55, 1.0))
		return
	var h := t - float(s["hit"])
	var up := smoothstep(0.0, 0.16, h)
	var face := cos(clampf((h - 0.1) / 0.2, 0.0, 1.0) * PI) # elle se retourne
	_skin(card, "tarot1" if face < 0.0 else "tarot0")
	card.visible = h < 0.62
	if card.visible:
		var glow := smoothstep(0.3, 0.4, h)
		card.modulate = Color.WHITE * (1.0 + 0.9 * glow * smoothstep(0.42, 0.6, h))
		card.modulate.a = 1.0
		_turn(card, SpellSig.w3(pos, 0.75 + 0.35 * up + 0.3 * glow), 0.35 * (1.0 - up), Vector2(maxf(0.06, absf(face)), 1.0) * (1.0 + 0.25 * exp(-absf(h - 0.34) * 14.0)) * (1.0 - smoothstep(0.5, 0.62, h) * 0.7))
	if _once(s, "star", float(s["hit"]) + 0.34):
		ground(135, pos, Vector2.ONE * 2.3, 0.75, ORCHID, Color("ffe9a8"))
		sig.line("rays", {"pos": pos, "r": 1.2, "n": 8, "dur": 0.3, "color": Color("ffe9a8")})
		fx._flash(SpellSig.w3(pos, 1.1), 2.0, Color("ffe9a8"), 0.14)
		_jolt(pos, 1.1, 0.7)
		Snd.sfx("star", 0.0, 1.3, 0.04)


func _d_projectile_arcanique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var c := _cam()
	if float(s["hit"]) < 0.0:
		for j in range(12):
			var k := clampf(t / float(s["fly"]) - 0.045 * float(j), 0.0, 1.0)
			n = _dot(mm, n, cap, (s["from"] as Vector3).lerp(SpellSig.w3(pos, 0.7), k) + Vector3(0.0, 0.5 * sin(k * PI), 0.0) - c.z * 0.1, 0.2 - 0.013 * float(j), SPELL[mini(2, j / 4)])
		return n
	var h := t - float(s["hit"]) - 0.36
	if h > 0.0 and h < 0.5: # étoiles qui s'égaillent
		for i in range(14):
			var a := TAU * float(i) / 14.0
			var p := SpellSig.w3(pos, 1.1) + (c.x * cos(a) + c.y * sin(a)) * (2.6 * h - 1.7 * h * h) * (1.0 if i % 2 == 0 else 0.65)
			var z := 0.13 * (1.0 - h / 0.5)
			n = _dot(mm, n, cap, p, z, Color(2.4, 2.1, 1.2) if i % 2 == 0 else SPELL[0])
			for d: Vector3 in [c.x, -c.x, c.y, -c.y]:
				n = _dot(mm, n, cap, p + d * z, z * 0.55, Color(2.0, 1.4, 0.5) if i % 2 == 0 else SPELL[1])
	return n


const FIGURE := 0.42 ## durée d'une figure de Chladni

## Onde arcanique : un diapason géant frappe le sol et vibre ; le sable dessine les figures de Chladni, et l'onde repousse tout.
func s_onde_arcanique(ph: String, e: Dictionary) -> bool:
	if ph != "wave":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(129, pos, Vector2.ONE * r * 2.2, 2.1, VIOLET, LILAC, FIGURE)
	_start("onde_arcanique", e, 2.1, {"fork": _blade("tuning", 0.6, 2.1, Vector2(0.0, 52.0))})
	_slam(pos, r, 0.85, LILAC, "ombre", [Color(1.6, 1.4, 0.9), SPELL[0], SPELL[1]])
	Snd.sfx("forge_strike", 1.0, 1.5, 0.02)
	Snd.sfx("arcane_boom", 1.0, 1.1, 0.03)
	return true


func _u_onde_arcanique(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var c := _cam()
	var hum := exp(-fposmod(t, FIGURE) * 4.0) * exp(-t * 0.5)
	var gone := smoothstep(1.7, 2.0, t)
	_turn(_held(s["fork"]), SpellSig.w3(pos, 0.0) + c.y * (1.2 * pow(1.0 - minf(1.0, t / 0.04), 2.0) + 5.0 * gone * gone) + c.x * 0.09 * hum * sin(t * 130.0), 0.02 * hum * sin(t * 97.0), Vector2(1.0 + 0.09 * hum * sin(t * 110.0), 1.0 + 0.1 * exp(-t * 14.0)))
	for i in range(4):
		if _once(s, "ring%d" % i, 0.1 * float(i)):
			sig.line("shock", {"pos": pos, "r": r * (1.25 + 0.06 * float(i)), "dur": 0.5, "color": LILAC if i % 2 == 0 else ORCHID})
	if _tick(s, t, FIGURE, FIGURE, 1.7): # la note monte, la figure change
		_jolt(pos, r + 0.2, 0.35)
		sig.line("shock", {"pos": pos, "r": r * 1.05, "dur": 0.4, "color": ORCHID})
		fx.feel._shock_cam(0.16, 0.0, 0.12)
		Snd.sfx("sw_ping", -2.0, 0.7 + 0.22 * float(s["tk"]), 0.01)


func _d_onde_arcanique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if t > 1.75:
		return n
	var top := SpellSig.w3(pos, 0.0) + c.y * 2.9
	for side: float in [-1.0, 1.0]: # le son qui s'échappe des deux branches
		for i in range(4):
			var u := fposmod(t * 1.9 + float(i) * 0.25, 1.0)
			for j in range(9):
				var a := (float(j) / 8.0 - 0.5) * 1.7
				n = _dot(mm, n, cap, top + (c.x * side * cos(a) + c.y * sin(a)) * (0.6 + 1.5 * u), 0.17 * (1.0 - u * u), SPELL[0] if u < 0.4 else SPELL[1])
	var hop := exp(-fposmod(t, FIGURE) * 7.0)
	for i in range(110): # le sable saute à chaque note
		var a := float(i) * 2.399
		var p := pos + Vector2(cos(a), sin(a)) * r * sqrt((float(i) + 0.5) / 110.0)
		n = _dot(mm, n, cap, SpellSig.w3(p, 0.06 + 0.75 * hop * _h(float(i) * 1.3 + floorf(t / FIGURE)) * (1.0 - hop * 0.4)), 0.085 * minf(1.0, hop * 3.0), Color(1.9, 1.6, 0.95))
	return n


const LEADING := 1.05 ## durée de l'assemblage du vitrail

## Bouclier arcanique : un vitrail de cathédrale s'assemble verre par verre sur la Barrière ; la lumière le traverse et colore le sol.
func s_bouclier_arcanique(ph: String, e: Dictionary) -> bool:
	if ph == "ring":
		return true
	if ph != "shield":
		return false
	var y := BattleSim.BARRIER_Y
	var panel := _panel(130, SpellSig.w3(Vector2(4.5, y + 0.15), 0.0) + _cam().y * 1.45, Vector2(8.9, 2.9), 3.3, ORCHID, LILAC, LEADING)
	(panel.material_override as ShaderMaterial).render_priority = 2
	ground(131, Vector2(4.5, y + 2.1), Vector2(8.9, 3.6), 3.3, ORCHID, LILAC, LEADING)
	_start("bouclier_arcanique", {"pos": Vector2(4.5, y), "r": 4.0}, 3.3, {})
	Snd.sfx("sw_glass", -4.0, 1.4, 0.03)
	Snd.sfx("anges_cast", -1.0, 1.1, 0.03)
	return true


func _u_bouclier_arcanique(s: Dictionary, t: float, _delta: float) -> void:
	if _tick(s, t, 0.12, 0.13, LEADING):
		Snd.sfx("sw_ping", -10.0, 1.0 + 0.11 * float(s["tk"]), 0.02)
	if _once(s, "whole", LEADING):
		fx._shield(ORCHID)
		fx._flash(SpellSig.w3(s["pos"], 1.4), 5.0, Color("fff0ff"), 0.22)
		fx.feel._shock_cam(0.3, 0.0, 0.25)
		for i in range(5):
			fx._light(SpellSig.w3(Vector2(0.9 + 1.8 * float(i), BattleSim.BARRIER_Y + 0.8), 0.9), _rainbow(float(i) / 4.6), 2.6, 1.8, 1.9)
		Snd.sfx("shield_up", 1.0, 1.0, 0.02)
		Snd.sfx("sacre_boom", -4.0, 1.2, 0.02)
	if _once(s, "free", 2.75):
		Snd.sfx("sw_glass", -6.0, 1.8, 0.03)


func _d_bouclier_arcanique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var c := _cam()
	var foot := SpellSig.w3(s["pos"], 0.0)
	for i in range(120):
		var h := _h(float(i) * 1.7)
		var spot := foot + c.x * (h - 0.5) * 8.6 + c.y * (0.2 + 2.1 * _h(float(i) * 4.1)) + c.z * 0.25
		var col := _rainbow(0.62 + 0.38 * _h(float(i) * 2.9)) if i % 4 != 0 else Color(2.2, 1.6, 0.7)
		var k := (t - LEADING * _h(float(i) * 6.3) + 0.3) / 0.3
		if k > 0.0 and k < 1.0: # les verres volent à leur place
			var w := 1.0 - k
			n = _dot(mm, n, cap, spot + c.y * 3.4 * w * w + c.x * (h - 0.5) * 3.0 * w, 0.2, col)
			n = _dot(mm, n, cap, spot + c.y * 3.4 * w * w + c.x * (h - 0.5) * 3.0 * w + c.z * 0.05, 0.09, Color(2.4, 2.4, 2.4))
		var out_ := (t - 2.75 - 0.4 * h) / 0.4
		if out_ > 0.0 and out_ < 1.0: # il se défait en poussière de lumière
			n = _dot(mm, n, cap, spot + c.y * 0.9 * out_, 0.15 * (1.0 - out_), col)
	return n


## Rayon arcanique : un prisme géant se cale dans la colonne ; le rayon blanc du héros y entre et en ressort en sept couleurs.
func s_rayon_arcanique(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y1 := float(e["y1"])
	var at := Vector2(x, float(e["y0"]) + 1.7)
	ground(132, Vector2(x, (at.y + y1) * 0.5), Vector2(float(e["w"]) * 2.5, y1 - at.y), 1.5, ORCHID, LILAC)
	_start("rayon_arcanique", {"pos": at, "r": float(e["w"])}, 1.75, {"b": Vector2(x, y1), "prism": _blade("prism", 0.46, 1.75), "tip": _tip(e)})
	var f := fx.feel
	f._dim_to = 1.0
	f._dim_left = 0.9
	f._shock_cam(0.8, 0.0, 0.6)
	fx._light(SpellSig.w3(at, 1.0), LILAC, 4.0, 3.0, 1.1)
	for i in range(3):
		fx._light(SpellSig.w3(Vector2(x, lerpf(at.y + 1.5, y1 - 1.0, float(i) / 2.0)), 0.8), _rainbow(float(i) / 2.4), 3.0, 1.1, 1.0)
	Snd.sfx("beam", 2.0, 1.15, 0.02)
	Snd.sfx("sw_glass", -4.0, 1.2, 0.03)
	return true


func _u_rayon_arcanique(s: Dictionary, t: float, _delta: float) -> void:
	var at: Vector2 = s["pos"]
	var b: Vector2 = s["b"]
	var gone := smoothstep(1.35, 1.5, t)
	var prism := _held(s["prism"])
	if prism != null:
		prism.modulate = Color.WHITE * (1.0 + 0.35 * absf(sin(t * 22.0)) * float(t < 1.1))
		prism.modulate.a = 1.0
		prism.visible = gone < 1.0
	if gone < 1.0:
		_turn(prism, _near(_glassy(s), 0.2), 0.07 * sin(t * 6.0), Vector2.ONE * (1.0 + 0.3 * exp(-t * 14.0)) * (1.0 + 0.3 * gone))
	if _tick(s, t, 0.12, 0.13, 1.05): # les couleurs balaient les ennemis
		var k := int(s["tk"])
		var p := at.lerp(b, fposmod(float(k) * 0.37, 1.0))
		_jolt(p, 1.6, 0.45)
		_drops(p + Vector2(_r(-0.6, 0.6), 0.0), 8, 5.0, [_rainbow(_rng.randf()), _rainbow(_rng.randf()), SPELL[0]], 0.12)
	if _once(s, "break", 1.4):
		var q := _glassy(s)
		fx._flash(q, 3.0, Color.WHITE, 0.15)
		for i in range(28):
			var d := Vector2.from_angle(TAU * float(i) / 28.0)
			fx.feel._spark(Vector2(q.x, -q.z), q.y, _cam().x * d.x * _r(2.0, 5.0) + _cam().y * d.y * _r(2.0, 5.0), _rainbow(float(i) / 28.0), _r(0.1, 0.2), _r(0.5, 0.8), -7.0, 0.5)
		Snd.sfx("sw_glass", 1.0, 1.5, 0.03)


func _glassy(s: Dictionary) -> Vector3:
	return SpellSig.w3(s["pos"], 0.0) + _cam().y * (0.95 + 0.06 * sin(float(s["t"]) * 5.0))


func _d_rayon_arcanique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var left := clampf((1.35 - t) / 0.3, 0.0, 1.0)
	if left <= 0.0:
		return n
	var c := _cam()
	var q := _glassy(s)
	var at: Vector2 = s["pos"]
	var b: Vector2 = s["b"]
	var pulse := 1.0 + 0.2 * sin(t * 50.0) + 0.9 * exp(-t * 12.0)
	var tip: Vector3 = s["tip"]
	var side := (q - tip).cross(c.z).normalized()
	for j in range(34): # le rayon blanc : cœur plein, gaine violette
		var p := tip.lerp(q, float(j) / 33.0)
		for w in range(-3, 4):
			var rim := absi(w) == 3
			n = _dot(mm, n, cap, p + side * 0.062 * float(w) * pulse * left - c.z * (0.1 if rim else 0.0), 0.095 * left, Color(1.1, 0.7, 2.2) if rim or (absi(w) == 2 and (j + int(t * 40.0)) % 4 == 0) else Color(2.8, 2.8, 2.8))
	var reach := minf(1.0, t / 0.1)
	for i in range(7):
		var x := (float(i) - 3.0) / 3.0
		for j in range(40):
			var u := (float(j) + float(i * 3 % 7) / 7.0) / 40.0
			if u > reach:
				break
			var wide := x * float(s["r"]) * 1.12 * smoothstep(0.0, 0.75, u) * (1.0 + 0.1 * sin(t * 9.0))
			if fposmod(u * 3.0 - t * 5.0 + float(i) * 0.17, 1.0) < 0.6: # seulement les salves, la route colorée fait le reste
				continue
			var p := q.lerp(SpellSig.w3(b, 0.75), u) + c.x * wide + c.y * 0.05 * sin(u * 30.0 - t * 26.0 + float(i))
			n = _dot(mm, n, cap, p, 0.22 * left, _rainbow(float(i) / 6.0) * 1.3)
	return n


## Distorsion : un pendule de Foucault se balance de plus en plus lentement ; sa masse courbe l'espace-temps, son sillage dessine une rosace d'or.
func s_distorsion(ph: String, e: Dictionary) -> bool:
	if ph != "vortex":
		return false
	var dur := float(e["dur"])
	var r := float(e["r"])
	var mi := ground(133, e["pos"], Vector2.ONE * r * 2.1, dur + 0.45, VIOLET, LILAC, 0.0)
	_start("distorsion", e, dur + 0.45, {"end": dur, "net": mi, "bob": _blade("bob", 0.62, dur + 0.45, Vector2(0.0, 28.0)), "side": 0.0})
	Snd.sfx("astral_cast", 0.0, 0.7, 0.03)
	return true


## Écart du pendule sur son axe, et direction de cet axe (la même que dans le décor 133).
func _swing(s: Dictionary, t: float) -> float:
	return float(s["r"]) * 0.8 * cos(4.6 * t - 0.34 * t * t) * smoothstep(0.0, 0.25, t)


func _bob_at(s: Dictionary, t: float) -> Vector2:
	return (s["pos"] as Vector2) + Vector2.from_angle(0.5 + 0.42 * t) * _swing(s, t)


func _u_distorsion(s: Dictionary, t: float, _delta: float) -> void:
	var end := float(s["end"])
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var c := _cam()
	var t0 := minf(t, end)
	var p := _bob_at(s, t0)
	var off := (p - pos) / (r * 0.8)
	var lift := smoothstep(end, end + 0.4, t)
	var at := SpellSig.w3(p, 0.12 + 0.45 * off.length_squared()) + c.y * (6.0 * pow(1.0 - minf(1.0, t / 0.22), 2.0) + 8.0 * lift * lift)
	_turn(_held(s["bob"]), at, 0.32 * off.x, Vector2.ONE)
	s["top"] = at + c.y * 1.95 - c.x * sin(0.32 * off.x) * 1.95
	if is_instance_valid(s["net"]):
		((s["net"] as MeshInstance3D).material_override as ShaderMaterial).set_shader_parameter("power", _swing(s, t0) * (1.0 - lift))
	var side := signf(_swing(s, t0))
	if side != float(s["side"]) and t > 0.2 and t < end: # il passe au plus bas : tic, tac
		s["side"] = side
		sig.line("shock", {"pos": pos, "r": r * 0.95, "dur": 0.7, "color": ORCHID})
		_jolt(pos, r * 0.8, -0.25)
		Snd.sfx("rune_set", -3.0, 0.75 if side > 0.0 else 0.6, 0.01)
	if _once(s, "land", 0.22):
		_slam(pos, r * 0.7, 0.55, LILAC, "ombre", [BRASS[0], SPELL[1]])
		Snd.sfx("gong_day", -5.0, 1.2, 0.02)
	if _once(s, "snap", end + 0.02): # le temps repart
		sig.line("shock", {"pos": pos, "r": r * 1.3, "dur": 0.35, "color": LILAC})
		_jolt(pos, r, 0.8)
		fx._flash(SpellSig.w3(pos, 0.5), 3.0, LILAC, 0.15)
		fx.feel._shock_cam(0.35, 0.0, 0.3)
		Snd.sfx("astral_boom", 0.0, 1.3, 0.03)


func _d_distorsion(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if not s.has("top"):
		return n
	var end := float(s["end"])
	var c := _cam()
	var left := 1.0 - smoothstep(end, end + 0.35, t)
	for j in range(110): # le fil
		n = _dot(mm, n, cap, (s["top"] as Vector3).lerp(SpellSig.w3(s["pos"], 9.0) + c.y * 2.0, float(j) / 109.0), 0.085, BRASS[j % 2])
	for j in range(170): # sillage d'or
		var q := minf(t, end) - 0.02 * float(j)
		if q < 0.25:
			break
		var k := 1.0 - float(j) / 170.0
		n = _dot(mm, n, cap, SpellSig.w3(_bob_at(s, q), 0.09), (0.07 + 0.1 * k * k) * left, Color(2.3, 1.8, 0.8) if j < 24 else Color(1.5, 0.95, 0.3) * (0.45 + 0.55 * k))
	var slow := 0.25 / (1.0 + t * 0.6)
	for i in range(44): # poussières presque arrêtées
		var a := float(i) * 2.399 + t * slow
		var p := (s["pos"] as Vector2) + Vector2(cos(a), sin(a)) * float(s["r"]) * 0.92 * sqrt((float(i) + 0.5) / 44.0)
		n = _dot(mm, n, cap, SpellSig.w3(p, 0.4 + 1.3 * _h(float(i) * 2.7) + 0.1 * sin(t + float(i))), 0.08 * left * minf(1.0, t * 3.0), SPELL[0] if i % 3 == 0 else SPELL[1])
	return n


## Nova arcanique : une étoile éclate ; la nébuleuse s'ouvre en galaxie spirale au-dessus de la zone, puis ses étoiles tombent une à une.
func s_nova_arcanique(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(134, pos, Vector2.ONE * r * 2.2, 2.7, VIOLET, Color("fff0ff"))
	var stars: Array = [] # rayon, angle, hauteur, taille, instant de chute, couleur
	for i in range(300):
		var u := pow(_h(float(i) * 1.31), 0.75)
		stars.append([u, TAU * (-0.25 + 0.31 * log(u + 0.06) + 0.5 * float(i % 2)) + (_h(float(i) * 3.3) - 0.5) * 1.5 * (1.0 - 0.45 * u), 0.45 + 1.1 * (1.0 - u) * (1.0 - u) * _h(float(i) * 9.1),
			0.07 + 0.13 * pow(_h(float(i) * 5.9), 4.0), 1.2 + _h(float(i) * 7.7), [SPELL[0], Color(1.5, 1.8, 2.6), Color(2.3, 1.0, 1.7), Color(2.4, 2.1, 1.4)][i % 4]])
	_start("nova_arcanique", e, 2.7, {"stars": stars})
	_slam(pos, r, 1.2, Color.WHITE, "ombre", SPELL)
	for i in range(3):
		sig.line("shock", {"pos": pos, "r": r * (1.3 - 0.22 * float(i)), "dur": 0.45 + 0.16 * float(i), "color": [Color.WHITE, Color("ff8ac8"), Color("8ab4ff")][i]})
	sig.line("rays", {"pos": pos, "r": r * 1.2, "n": 20, "dur": 0.4, "color": LILAC})
	fx._flash(SpellSig.w3(pos, 0.9), r * 1.7, Color.WHITE, 0.2)
	fx._light(SpellSig.w3(pos, 1.6), LILAC, r * 1.8, 3.5, 2.2)
	fx.feel._flash_next = 0.6 * fx.feel._veil(LILAC)
	Snd.sfx("astral_boom", 3.0, 0.85, 0.02)
	Snd.sfx("arcane_boom", 1.0, 0.7, 0.03)
	return true


func _u_nova_arcanique(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	if _tick(s, t, 1.25, 0.11, 2.2): # pluie d'étoiles
		var p := pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.85
		_drops(p, 5, 4.0, SPELL, 0.1)
		_jolt(p, 0.9, 0.4)
		sig.line("shock", {"pos": p, "r": 0.6, "dur": 0.25, "color": LILAC})
		Snd.sfx("star", -10.0, _r(1.0, 1.8), 0.05)
	if _once(s, "core", 2.2): # le cœur s'éteint
		fx._flash(SpellSig.w3(pos, 0.8), 3.6, LILAC, 0.2)
		sig.line("shock", {"pos": pos, "r": r * 0.8, "dur": 0.4, "color": ORCHID})
		Snd.sfx("arcane_hit", 0.0, 0.7, 0.03)


func _d_nova_arcanique(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"]) * 1.05
	var grow := 1.0 - exp(-t * 5.5)
	var stars: Array = s["stars"]
	for i in range(stars.size()):
		var st: Array = stars[i]
		var fall := t - float(st[4])
		if fall > 0.22:
			continue
		var p := pos + Vector2.from_angle(TAU * t * 0.175 + float(st[1])) * r * float(st[0]) * grow
		var high := float(st[2]) * grow
		var size := float(st[3])
		var col: Color = st[5]
		if fall > 0.0:
			high *= 1.0 - fall / 0.22
			n = _dot(mm, n, cap, SpellSig.w3(p, high + 0.3), size * 0.7, col * 0.7)
		n = _dot(mm, n, cap, SpellSig.w3(p, high), size * (0.8 + 0.4 * sin(t * 9.0 + float(i))), col)
	var c := _cam()
	var heart := SpellSig.w3(pos, 0.55)
	var core := (2.6 * exp(-t * 3.0) + 0.75) * (1.0 + 0.12 * sin(t * 14.0)) * (1.0 - smoothstep(2.1, 2.3, t))
	for q in range(8): # une étoile à huit branches
		var a := TAU * float(q) / 8.0 + 0.4 * t
		for j in range(9):
			var u := float(j) / 9.0
			n = _dot(mm, n, cap, heart + (c.x * cos(a) + c.y * sin(a)) * core * u * (1.0 if q % 2 == 0 else 0.55), 0.24 * (1.0 - u) + 0.03, Color(3.0, 3.0, 3.0) if u < 0.45 else SPELL[0])
	return n


const GLASS_BREAK := 0.6

## Déchirure : le réel se fend comme un miroir ; un poing de titan cogne derrière, passe au travers et s'abat, puis les éclats se recollent.
func s_dechirure(ph: String, e: Dictionary) -> bool:
	match ph:
		"spell":
			var shards: Array = []
			for i in range(16):
				shards.append(_blade("mshard%d" % (i % 3), _r(0.6, 1.1), 2.75))
			var s := _start("dechirure", e, 2.75, {"hit": -1.0, "fist": _blade("titanfist", 0.8, 2.75), "shards": shards})
			_panel(137, _gate(s), Vector2(5.6, 4.4), 2.75, VIOLET, LILAC, GLASS_BREAK)
			fx.feel._dim_to = 1.0
			fx.feel._dim_left = 2.0
			Snd.sfx("sw_sub", 0.0, 0.9, 0.02)
			return true
		"meteor":
			return true
		"explosion":
			var s := _flying("dechirure")
			var pos: Vector2 = e["pos"]
			var r := float(e["r"])
			if not s.is_empty():
				s["hit"] = s["t"]
			ground(138, pos, Vector2.ONE * r * 2.1, 2.2, ORCHID, Color("f6ecff"))
			_slam(pos, r, 1.4, LILAC, "ombre", [SPELL[0], SPELL[1], NIGHT[0]])
			fx.feel._flash_next = 0.6 * fx.feel._veil(LILAC)
			fx._light(SpellSig.w3(pos, 1.4), ORCHID, r * 1.8, 3.4, 1.4)
			Snd.sfx("sw_glass", 4.0, 0.6, 0.02)
			Snd.sfx("seisme_boom", 2.0, 0.8, 0.03)
			return true
	return false


func _gate(s: Dictionary) -> Vector3:
	return SpellSig.w3((s["pos"] as Vector2) + Vector2(0.0, 0.9), 0.0) + _cam().y * 2.9


func _u_dechirure(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var mid := _gate(s)
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var fist := _held(s["fist"])
	for i in range(2): # il cogne derrière la vitre
		var k: float = [0.12, 0.36][i]
		if _once(s, "knock%d" % i, k):
			f._shock_cam(0.3 + 0.2 * float(i), 0.0, 0.3)
			fx._flash(mid, 1.8 + float(i), LILAC, 0.1)
			_jolt(pos, float(s["r"]), 0.35)
			Snd.sfx("sw_glass", -4.0 + 2.0 * float(i), 1.0 - 0.15 * float(i), 0.02)
			Snd.sfx("hit_2", 0.0, 0.6, 0.03)
	if fist != null:
		var out_ := smoothstep(0.5, 0.6, t)
		var back := smoothstep(1.05, 1.4, t)
		fist.visible = t < 1.4
		if t < 0.5:
			var hit := maxf(exp(-absf(t - 0.12) * 16.0), exp(-absf(t - 0.36) * 16.0))
			fist.modulate = Color(0.55, 0.45, 0.8)
			fist.modulate.a = 1.0
			_turn(fist, mid - c.z * 0.5 + c.y * (0.2 - 0.5 * (1.0 - hit)), 0.1 * sin(t * 13.0), Vector2.ONE * (0.55 + 0.45 * hit))
		elif t < 1.4:
			fist.modulate = Color.WHITE
			var way := out_ * (1.0 - back)
			var at := mid.lerp(SpellSig.w3(pos, 0.0) + c.y * 1.55 + c.z * 0.8, way)
			s["wrist"] = at + c.y * 1.4 * way
			s["way"] = way
			_turn(fist, at, PI, Vector2.ONE * (0.7 + 0.42 * way) * (1.0 + 0.12 * exp(-absf(t - 0.62) * 20.0)))
	for i in range(16):
		var n := _held(s["shards"][i])
		if n == null:
			continue
		var k := t - GLASS_BREAK
		n.visible = k > 0.0 and t < 2.12
		if n.visible: # les éclats jaillissent, flottent, puis reviennent à leur place
			var a := TAU * (float(i) + 0.4) / 16.0
			var home := (c.x * cos(a) * 1.9 + c.y * sin(a) * 1.5) * (0.55 + 0.4 * _h(float(i)))
			var fly := (1.0 - exp(-k * 5.0)) * (1.0 - smoothstep(1.6, 2.08, t))
			_turn(n, mid + home + home * 1.15 * fly + c.z * 1.6 * fly * _h(float(i) * 3.0) - c.y * 0.5 * fly * k, a + 5.0 * fly * (_h(float(i) * 2.0) - 0.5) * (1.0 + k), Vector2(0.35 + 0.65 * absf(cos(k * 5.0 * fly + float(i))), 1.0))
	if _once(s, "rewind", 1.6):
		Snd.sfx("sw_air", 0.0, 0.7, 0.03)
	if _once(s, "whole", 2.12):
		fx._flash(mid, 4.0, Color.WHITE, 0.18)
		f._shock_cam(0.3, 0.0, -0.3)
		Snd.sfx("sw_ping", 2.0, 0.8, 0.02)


func _d_dechirure(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var way := float(s.get("way", 0.0))
	if t < 0.5 or t > 1.4 or way < 0.05:
		return n
	var a: Vector3 = _gate(s) + _cam().y * 0.3
	var b: Vector3 = s["wrist"]
	for j in range(12): # l'avant-bras, un morceau de nuit étoilée
		var p := a.lerp(b, float(j) / 11.0)
		n = _dot(mm, n, cap, p - _cam().z * 0.25, 1.5, NIGHT[0])
		n = _dot(mm, n, cap, p - _cam().z * 0.2, 1.3, Color(0.35, 0.14, 0.7))
	for j in range(26):
		n = _dot(mm, n, cap, a.lerp(b, _h(float(j) * 1.7)) + _cam().x * (_h(float(j) * 3.1) - 0.5) * 1.1 - _cam().z * 0.1, 0.06 + 0.06 * absf(sin(t * 8.0 + float(j))), SPELL[0])
	return n


const RUNE_T := 0.75 ## durée du tracé des cercles ; l'étoile suit

## Rune piège : un compas d'or trace la rune au sol. Au passage d'un ennemi, elle se dresse en polyèdre et éclate.
func s_rune_piege(ph: String, e: Dictionary) -> bool:
	match ph:
		"ground":
			var mark := ground(139, e["pos"], Vector2.ONE * 2.3, 2.3, ORCHID, LILAC, RUNE_T)
			_above(mark)
			_start("rune_piege", {"pos": e["pos"], "r": 1.15 * 0.82}, 2.0, {"mark": mark, "legs": [_blade("leg0", 0.42, 2.0, Vector2(0.0, -41.0)), _blade("leg1", 0.42, 2.0, Vector2(0.0, -41.0))]})
			Snd.sfx("engrave_scratch", 2.0, 1.0, 0.03)
			return true
		"explosion":
			var r := float(e["r"])
			for s in _scenes: # déclenchée pendant le tracé : le compas s'écarte
				if str(s["id"]) == "rune_piege" and (s["pos"] as Vector2).distance_to(e["pos"]) < 0.3 and is_instance_valid(s["mark"]):
					s["t"] = maxf(float(s["t"]), 1.45)
					_cut((s["mark"] as MeshInstance3D).material_override as ShaderMaterial, 0.1)
			ground(139, e["pos"], Vector2.ONE * r * 2.1, 1.15, ORCHID, Color.WHITE, 0.1)
			_start("rune_eclat", e, 1.15, {})
			_slam(e["pos"], r, 0.8, LILAC, "ombre", [SPELL[2], NIGHT[2]])
			fx._flash(SpellSig.w3(e["pos"], 0.8), r * 0.9, LILAC, 0.1)
			Snd.sfx("arcane_boom", 2.0, 1.1, 0.03)
			Snd.sfx("rune_set", 2.0, 1.3, 0.02)
			return true
	return false


## Où passe la plume : le cercle, puis les sept branches de l'étoile (même calcul que le décor 139).
func _pen(s: Dictionary, t: float) -> Vector2:
	var pos: Vector2 = s["pos"]
	var rad := 1.15
	var front := t / RUNE_T
	if front < 1.0:
		return pos + Vector2.from_angle(PI * 0.5 + TAU * front) * rad * 0.82
	var k := minf(6.999, (front - 1.0) * 9.0)
	var i := floorf(k)
	var a := Vector2.from_angle((i * 3.0 / 7.0 + 0.25) * TAU - PI)
	var b := Vector2.from_angle(((i + 1.0) * 3.0 / 7.0 + 0.25) * TAU - PI)
	return pos + a.lerp(b, k - i) * rad * 0.74


func _u_rune_piege(s: Dictionary, t: float, _delta: float) -> void:
	var c := _cam()
	var done := RUNE_T * (1.0 + 7.0 / 9.0)
	var lift := smoothstep(done, done + 0.4, t)
	var rise := c.y * 6.0 * lift * lift
	var a := SpellSig.w3(s["pos"], 0.12) + rise
	var pen := _pen(s, minf(t, done))
	var b := SpellSig.w3(pen, 0.12) + rise
	var in_ := 1.0 - minf(1.0, t / 0.1)
	var long := 87.0 * 0.42 * SpellFx.TEXEL
	var gap := b - a
	var mid := (a + b) * 0.5
	var flat := Vector2(gap.dot(c.x), gap.dot(c.y)).length() * 0.5
	var up := Vector2(-gap.dot(c.y), gap.dot(c.x)).normalized()
	if up.y < 0.15: # la charnière reste en haut
		up = Vector2(up.x, 0.15).normalized() if up.y > -0.15 else -up
	var hinge := mid + (c.x * up.x * 0.25 + c.y * maxf(0.85, up.y)) * sqrt(maxf(0.1, long * long - flat * flat)) + c.y * 3.0 * in_ + c.z * 0.4
	for i in range(2):
		var foot := a if i == 0 else b
		_turn(_held(s["legs"][i]), hinge + c.z * 0.05 * float(i), _screen_angle(hinge, foot + c.y * 3.0 * in_) + PI * 0.5, Vector2(1.0, hinge.distance_to(foot) / long))
	if t < done and _rng.randf() < 0.7:
		fx.feel._spark(pen, 0.15, Vector3(_r(-1.0, 1.0), _r(0.8, 2.2), _r(-0.6, 0.6)), SPELL[0] if _rng.randf() < 0.5 else SPELL[1], _r(0.06, 0.11), 0.4, -7.0, 0.4)
	if _once(s, "star", RUNE_T):
		Snd.sfx("engrave_scratch", 0.0, 1.5, 0.03)
	if _once(s, "sealed", done):
		sig.line("shock", {"pos": s["pos"], "r": 1.4, "dur": 0.4, "color": LILAC})
		fx._flash(SpellSig.w3(s["pos"], 0.3), 1.8, ORCHID, 0.16)
		Snd.sfx("rune_glow", 2.0, 1.1, 0.02)


const PHI := 1.618
const ICO := [Vector3(-1, PHI, 0), Vector3(1, PHI, 0), Vector3(-1, -PHI, 0), Vector3(1, -PHI, 0), Vector3(0, -1, PHI), Vector3(0, 1, PHI), Vector3(0, -1, -PHI), Vector3(0, 1, -PHI), Vector3(PHI, 0, -1), Vector3(PHI, 0, 1), Vector3(-PHI, 0, -1), Vector3(-PHI, 0, 1)]


func _u_rune_eclat(s: Dictionary, t: float, _delta: float) -> void:
	if _once(s, "burst", 0.66):
		var pos: Vector2 = s["pos"]
		fx._flash(SpellSig.w3(pos, 1.4), 3.4, Color.WHITE, 0.12)
		sig.line("rays", {"pos": pos, "r": float(s["r"]) * 1.1, "n": 12, "dur": 0.3, "color": LILAC})
		_jolt(pos, float(s["r"]), 0.8)
		fx.feel._shock_cam(0.4, 0.0, 0.3)
		Snd.sfx("sw_glass", -1.0, 1.4, 0.03)


func _d_rune_eclat(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var k := maxf(0.0, t - 0.66) / 0.49
	var turn := Basis(Vector3(0.3, 1.0, 0.2).normalized(), 5.0 * t)
	var back := _cam().z
	var size := float(s["r"]) * 0.46 * _pop(t, 14.0) * (1.0 + 0.12 * sin(t * 40.0) * float(t > 0.5))
	var mid := SpellSig.w3(s["pos"], 0.4) + _cam().y * 1.5 * minf(1.0, t * 6.0) + _cam().z * 0.8
	for i in range(12):
		for j in range(i + 1, 12):
			var a: Vector3 = ICO[i]
			var b: Vector3 = ICO[j]
			if a.distance_squared_to(b) > 4.1: # seules les arêtes, longues de 2
				continue
			var out_ := (a + b) * 0.5 * 1.7 * k
			for q in range(13):
				var p := (a.lerp(b, float(q) / 12.0) * 0.62 + out_) * size
				p = turn * p
				var front := p.dot(back) > 0.0 # les arêtes du fond, plus sombres, donnent le volume
				n = _dot(mm, n, cap, mid + p, (0.1 if front else 0.07) * (1.0 - k), SPELL[0] if front else SPELL[2])
	return n
