class_name NecroSig
extends RefCounted
## Sorts du Nécromancien animés sur mesure (docs/design/55-ressenti-des-sorts.md). Même contrat que SpellSig :
## s_<sort>(phase, e) renvoie vrai quand la méthode remplace l'animation générique. Les scènes qui durent
## vivent dans _scenes ; BattleFeel appelle update() et draw() à chaque image.

const GROUND := preload("res://shaders/spell_ground.gdshader")
## Le crâne que forment les mouches : K creux, L os, B ombre, o braise ; en minuscules, la mâchoire.
const SWARM := ["....KKKKKKK....", "..KKLLLLLLLKK..", ".KLLLLLLLLLBBK.", "KLLLLLLLLLLLBBK", "KLLLLLLLLLLLBBK", "KLKKKKLLLKKKKBK", "KKKKKKKLKKKKKKK",
	"KKKooKKLKKooKKK", "KLKooKKLKKooKBK", "KLKKKKLKLKKKKBK", ".KBBBLKKKLBBBK.", "..KKBBLLLBBKK..", "...KLKLKLKLK...", "...KKLKLKLKK...",
	"..klklklklklk..", "..kllllllllbk..", "...kbbbbbbbk...", "....kkkkkkk...."]
const SWARM_COL := {"K": Color(0.03, 0.04, 0.02), "L": Color(1.05, 1.1, 0.72), "B": Color(0.55, 0.64, 0.34), "o": Color(1.4, 2.3, 0.3)}
const SWARM_CYCLE := 2.7

var sig: SpellSig
var fx: SpellFx
var _rng := RandomNumberGenerator.new()
var _scenes: Array[Dictionary] = []


func _init(owner: SpellSig) -> void:
	sig = owner
	fx = owner.fx
	_rng.seed = 6661


# ================================================================ outils

## Décor au sol (shaders/spell_ground.gdshader), animé par son âge.
func ground(mode: int, pos: Vector2, size: Vector2, dur: float, c1: Color, c2: Color, power: float = 1.0) -> void:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = GROUND
	for p: Array in [["mode", mode], ["size", size], ["dur", dur], ["c1", c1], ["c2", c2], ["power", power], ["t", 0.0]]:
		m.set_shader_parameter(p[0], p[1])
	m.render_priority = -1 # sous les murs et les sprites translucides
	mi.material_override = m
	mi.position = SpellSig.w3(pos, 0.045 + 0.004 * float(_scenes.size() % 5))
	fx.add_child(mi)
	fx._nodes.append({"kind": "ground_art", "node": mi, "mat": m, "age": 0.0, "dur": dur})


## Sprite tenu par une scène, debout, base au sol ; la scène l'anime, SpellFx le libère.
func _stand(tex: Texture2D, pos: Vector2, scale: float, dur: float) -> Sprite3D:
	var spr := sig.sprite3(tex, scale)
	spr.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	spr.offset = Vector2(0.0, tex.get_height() * 0.5)
	spr.position = SpellSig.w3(pos, 0.0)
	spr.scale = Vector3(1.0, 0.01, 1.0)
	fx.add_child(spr)
	fx._nodes.append({"kind": "held", "node": spr, "age": 0.0, "dur": dur})
	return spr


## Le sprite s'il existe encore (SpellFx le libère à la fin de sa durée).
func _held(n: Variant) -> Sprite3D:
	return n if is_instance_valid(n) else null


func _start(id: String, e: Dictionary, dur: float, more: Dictionary = {}) -> Dictionary:
	var s := {"id": id, "pos": e.get("pos", Vector2.ZERO), "r": float(e.get("r", 1.0)), "t": 0.0, "dur": dur, "col": Color(str(e.get("color", "FFFFFF"))), "next": 0.0, "acc": 0.0}
	s.merge(more, true)
	_scenes.append(s)
	return s


func _r(a: float, b: float) -> float:
	return _rng.randf_range(a, b)


## Couronne de volutes chassées du centre.
func _ring_puffs(pos: Vector2, r: float, n: int, pal: String, size: float, speed: float, tint: Color = Color.WHITE) -> void:
	for i in range(n):
		var d := Vector2.from_angle(TAU * (float(i) + _rng.randf() * 0.5) / float(n))
		fx.feel._puff(pos + d * r, 0.0, Vector3(d.x, 0.0, -d.y) * speed * _r(0.7, 1.2) + Vector3(0.0, _r(0.2, 1.4), 0.0), size * _r(0.7, 1.2), _r(0.45, 0.75), 0.05 * _rng.randf(), 0.05, pal, tint)


func _drops(pos: Vector2, n: int, v: float, cols: Array, size: float) -> void:
	for i in range(n):
		var d := Vector2.from_angle(_rng.randf() * TAU)
		fx.feel._spark(pos + d * 0.12, 0.25, Vector3(d.x, 0.0, -d.y) * _r(0.3, 1.0) * v * 0.6 + Vector3(0.0, _r(0.6, 1.3) * v, 0.0), cols[i % cols.size()], size * _r(0.7, 1.4), _r(0.5, 0.9), -13.0, 0.4)


## Les ennemis d'un cercle sursautent (rendu seul).
func _jolt(pos: Vector2, r: float, force: float) -> void:
	for u in fx.feel.arena.sim.enemies:
		if u.alive and u.pos.distance_to(pos) < r:
			var d := (u.pos - pos).normalized()
			fx.feel._react[u.id] = [d, force * (0.35 if u.role == "boss" else 1.0), -0.02 * u.pos.distance_to(pos), false]


# ================================================================ Ténèbres

## Abîme : le sol s'ouvre sur un gouffre qui tournoie ; un œil s'y ouvre, des mains s'agrippent au bord.
func s_abime(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(0, pos, Vector2.ONE * r * 2.7, dur, Color("6a2cc8"), Color("d8b0ff"))
	fx._light(SpellSig.w3(pos, 0.8), Color("a05cff"), r * 2.4, 7.0, dur, 5.0)
	for i in range(9):
		var a := TAU * (float(i) + _r(-0.25, 0.25)) / 9.0
		sig.riser(FxArt.sprite("hand", Color("8a5ce0")), pos + Vector2(cos(a), sin(a)) * r * 0.93, 1.7, dur - 0.9 - 0.12 * _rng.randf(), 0.35 + 0.06 * float(i), 0.2)
	_ring_puffs(pos, r * 0.7, 18, "ombre", 0.8, 3.6)
	_drops(pos, 26, 6.0, [Color(0.26, 0.2, 0.3), Color(0.4, 0.34, 0.42), Color(1.2, 0.7, 1.9)], 0.17)
	fx.feel._shock_cam(0.6, 0.0, 0.7)
	_start("abime", e, dur)
	return true


## Néant absolu : une sphère noire remonte la colonne, et le monde se déchire derrière elle.
func s_neant_absolu(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	var w := float(e["w"])
	var mid := Vector2(x, (y0 + y1) * 0.5)
	ground(1, mid, Vector2(w * 1.16, y1 - y0), 1.5, Color("4a1a9a"), Color("d8b4ff"))
	sig.sphere(SpellSig.w3(Vector2(x, y0), 0.9), SpellSig.w3(Vector2(x, y1), 0.9), w * 0.36, Color(0.0, 0.0, 0.02), 0.36)
	sig.sphere(SpellSig.w3(Vector2(x, y0), 0.9), SpellSig.w3(Vector2(x, y1), 0.9), w * 0.46, Color(0.5, 0.2, 1.0, 0.5), 0.36, true)
	var f := fx.feel
	f._dim = 1.0
	f._dim_to = 1.0
	f._dim_left = 0.95
	f._rumble_left = 0.9
	f._shock_cam(0.9, 0.0, 1.0)
	_start("neant_absolu", {"pos": mid, "r": w * 0.5, "color": "4A1A8A"}, 1.5, {"x": x, "y0": y0, "y1": y1})
	return true


# ================================================================ Fléaux

## Nuée de mouches : elles jaillissent du sol, forment un crâne géant qui mord, puis grouillent de proie en proie.
func s_nuee_mouches(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(3, pos, Vector2.ONE * r * 2.0, dur, Color("4a5a24"), Color("b8d85a"), 0.55)
	fx._light(SpellSig.w3(pos, 1.6), Color("b8d85a"), r * 2.0, 3.5, dur, 9.0)
	var flies: Array = []
	for y in range(SWARM.size()):
		for x in range(15):
			var ch := str(SWARM[y])[x]
			if ch != ".":
				# [cellule, couleur, angle, rayon, vitesse, retard, hauteur, phase, mâchoire]
				flies.append([Vector2(float(x) - 7.0, 8.5 - float(y)) * 0.17, SWARM_COL.get(ch.to_upper(), SWARM_COL["o"]) if ch != "o" else SWARM_COL["o"], _rng.randf() * TAU, _r(0.12, 1.0), _r(5.0, 11.0) * (1.0 if flies.size() % 2 == 0 else -1.0), _r(0.0, 0.3), _r(0.2, 1.4), _rng.randf() * TAU, ch == ch.to_lower() and ch != "o"])
	var path: Array = []
	path.resize(40)
	path.fill(pos)
	_start("nuee_mouches", e, dur, {"flies": flies, "path": path, "goal": pos, "head": pos, "v": Vector2.ZERO, "hop": 0.0, "form": 0.0, "jaw": 0.0, "lunge": 0.0, "bitten": true})
	_drops(pos, 22, 5.0, [Color(0.1, 0.12, 0.05), Color(0.7, 0.85, 0.35)], 0.1)
	return true


## Grande peste : la terre pourrit, des pustules géantes gonflent et crèvent l'une après l'autre.
func s_grande_peste(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(3, pos, Vector2.ONE * r * 2.0, dur, Color("5a7a2a"), Color("c8f05a"))
	fx._light(SpellSig.w3(pos, 1.0), Color("a8e050"), r * 2.2, 5.0, dur, 3.0)
	var boils: Array = []
	for i in range(9):
		var q := pos + Vector2.from_angle(float(i) * 2.4) * r * 0.86 * sqrt((float(i) + 0.4) / 9.0)
		boils.append({"node": _stand(_boil(0), q, _r(1.25, 1.9), dur), "pos": q, "t": -0.13 * float(i), "life": _r(1.3, 2.1)})
	_ring_puffs(pos, r * 0.3, 16, "nature", 0.9, 5.0)
	_start("grande_peste", e, dur, {"boils": boils})
	return true


## Fin des temps : un cadran d'os s'inscrit dans la pourriture, ses aiguilles s'emballent ; à chaque glas, tout tressaute.
func s_fin_des_temps(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(2, pos, Vector2.ONE * r * 2.0, dur, Color("4a5c1e"), Color("b4e03c"))
	fx._light(SpellSig.w3(pos, 1.4), Color("a4d83c"), r * 2.2, 6.0, dur, 4.0)
	var skull := _stand(FxArt.sprite("great_skull", Color("a8c83c")), pos + Vector2(0.0, -0.35), 2.1, dur)
	_start("fin_des_temps", e, dur, {"next": 0.4, "gap": 1.75, "skull": skull, "bite": 0.0})
	return true


# ================================================================ Sang

## Festin de sang : un calice d'os surgit et déborde ; un jet de sang part vers chaque invocation, qui bondit.
func s_festin_sang(ph: String, e: Dictionary) -> bool:
	if ph != "rally":
		return ph == "ring"
	# Devant la Barrière : aucun rempart ne le cache.
	var c := Vector2((e["from"] as Vector2).x, BattleSim.BARRIER_Y + 1.7)
	ground(4, c, Vector2.ONE * 4.6, 3.4, Color("c01c30"), Color("ffc0b8"))
	fx._light(SpellSig.w3(c, 1.4), Color("ff4050"), 6.0, 8.0, 3.2, 7.0)
	var cup := _stand(FxArt.sprite("chalice", Color("d02038")), c, 2.5, 3.2)
	var f := fx.feel
	f._cheer_pos = c
	f._cheer_t = -0.62
	f._shock_cam(0.45, 0.0, 0.4)
	_drops(c, 24, 6.0, [Color(0.3, 0.22, 0.24), Color(1.5, 0.2, 0.28), Color(1.2, 1.1, 0.95)], 0.15)
	_ring_puffs(c, 0.5, 14, "sang", 0.75, 4.2)
	_start("festin_sang", {"pos": c, "color": "D02038"}, float(e.get("dur", 8.0)), {"cup": cup, "poured": false})
	return true


# ================================================================ mise à jour

func update(delta: float) -> void:
	for i in range(_scenes.size() - 1, -1, -1):
		var s := _scenes[i]
		s["t"] = float(s["t"]) + delta
		call("_u_" + str(s["id"]), s, float(s["t"]), delta)
		if float(s["t"]) >= float(s["dur"]):
			_scenes.remove_at(i)


func _u_abime(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var f := fx.feel
	var dur := float(s["dur"])
	if t < dur - 0.5:
		s["acc"] = float(s["acc"]) + delta * 34.0
		while float(s["acc"]) >= 1.0:
			# Terre et lueurs arrachées au bord, qui plongent au centre.
			s["acc"] = float(s["acc"]) - 1.0
			var d := Vector2.from_angle(_rng.randf() * TAU)
			var turn := (d.orthogonal() * 0.9 - d) * r * 1.5
			f._spark(pos + d * r * _r(1.0, 1.5), _r(0.05, 0.5), Vector3(turn.x, _r(0.0, 1.2), -turn.y), [Color(0.3, 0.24, 0.32), Color(1.3, 0.75, 2.0), Color(1.9, 1.6, 2.2)][_rng.randi() % 3], _r(0.07, 0.17), 0.62, -1.5, 0.0)
	elif not s.has("shut"):
		# Il se referme d'un coup.
		s["shut"] = true
		f._shock_cam(0.6, 0.0, 0.6)
		f._boost = maxf(f._boost, 0.5)
		_jolt(pos, r, 0.9)
		_ring_puffs(pos, r * 0.2, 20, "ombre", 1.0, 6.5)
		_drops(pos, 34, 8.0, [Color(1.2, 0.7, 1.9), Color(0.3, 0.22, 0.36), Color(2.0, 1.8, 2.2)], 0.15)
		Snd.sfx("terre_boom", -6.0, 0.6, 0.2)


func _u_neant_absolu(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var x := float(s["x"])
	var y0 := float(s["y0"])
	var y1 := float(s["y1"])
	var hw := float(s["r"])
	if t < 1.05:
		s["acc"] = float(s["acc"]) + delta * 95.0
		while float(s["acc"]) >= 1.0:
			# Des lambeaux du monde montent du vide, droits, sans poids.
			s["acc"] = float(s["acc"]) - 1.0
			var p := Vector2(x + _r(-hw, hw), lerpf(y0, y1, minf(1.0, t / 0.28) * _rng.randf()))
			var k := _rng.randi() % 5
			f._spark(p, 0.05, Vector3(0.0, _r(2.0, 7.0), 0.0), [Color(0.02, 0.0, 0.06), Color(0.02, 0.0, 0.06), Color(0.3, 0.1, 0.6), Color(0.9, 0.5, 1.8), Color(2.2, 2.0, 2.4)][k], _r(0.14, 0.34) if k < 3 else _r(0.05, 0.11), _r(0.35, 0.7), 0.0, 0.0)
	if t >= 1.12 and not s.has("shut"):
		# La faille claque : plus rien, puis le bruit.
		s["shut"] = true
		f._shock_cam(1.0, 0.0, 1.0)
		f._boost = 1.0
		f._flash_next = 0.3 * f._veil(Color("8a4aff"))
		f.flash_col = Color("b890ff")
		f._gust(Vector2(x, lerpf(y0, y1, 0.4)), 1.0)
		for i in range(26):
			var p := Vector2(x, lerpf(y0 + 0.3, y1, float(i) / 25.0))
			var sd := -1.0 if i % 2 == 0 else 1.0
			f._puff(p, 0.05, Vector3(sd * _r(3.5, 8.5), _r(0.3, 2.0), 0.0), _r(0.7, 1.25), _r(0.45, 0.8), 0.0, 0.0, "ombre")
			f._spark(p, 0.3, Vector3(sd * _r(2.0, 7.0), _r(1.0, 6.0), 0.0), Color(2.1, 1.8, 2.4), _r(0.07, 0.15), _r(0.4, 0.8), -11.0, 0.4)
		Snd.sfx("terre_boom", 0.0, 0.5, 0.2)


func _u_nuee_mouches(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var c := fmod(t, SWARM_CYCLE)
	var shaped := float(s["dur"]) - (t - c) > 1.9 # reste-t-il le temps d'une morsure ?
	if shaped and c < 1.62:
		s["form"] = smoothstep(0.1, 0.75, c)
		s["jaw"] = 0.05 * sin(t * 20.0) + 0.55 * smoothstep(0.95, 1.3, c) * (1.0 - smoothstep(1.52, 1.6, c))
		s["lunge"] = -0.25 * smoothstep(1.0, 1.35, c) + 1.25 * smoothstep(1.38, 1.6, c)
		if c < 1.3:
			s["goal"] = _prey(pos, r, pos)
			s["bitten"] = false
	else:
		s["form"] = maxf(0.0, float(s["form"]) - delta * 5.0)
		if not bool(s["bitten"]):
			# Le crâne mord, puis éclate en essaim.
			s["bitten"] = true
			var g: Vector2 = s["goal"]
			s["head"] = g
			(s["path"] as Array).fill(g)
			s["hop"] = t + 0.4
			_jolt(g, 1.5, 1.0)
			fx.feel._shock_cam(0.42, 0.0, 0.35)
			_ring_puffs(g, 0.2, 14, "nature", 0.7, 5.0, Color(0.75, 0.8, 0.5))
			_drops(g, 22, 6.5, [Color(0.08, 0.1, 0.04), Color(1.2, 1.7, 0.5), Color(0.9, 0.12, 0.16)], 0.13)
			Snd.sfx("poison_hit", -4.0, 0.7, 0.12)
	if t >= float(s["hop"]):
		s["hop"] = t + _r(0.35, 0.55)
		if float(s["form"]) <= 0.0:
			s["goal"] = _prey(pos, r, s["head"])
			_jolt(s["goal"], 0.6, 0.4)
	var head: Vector2 = s["head"]
	var v: Vector2 = s["v"]
	v = (v + ((s["goal"] as Vector2) - head) * 42.0 * delta) * maxf(0.0, 1.0 - 4.6 * delta)
	head += v * delta
	s["v"] = v
	s["head"] = head
	var path: Array = s["path"]
	path.push_front(head)
	path.resize(40)


## L'ennemi de la zone le plus éloigné de « from ».
func _prey(pos: Vector2, r: float, from: Vector2) -> Vector2:
	var best := pos
	var far := -1.0
	for u in fx.feel.arena.sim.enemies:
		if u.alive and u.pos.distance_to(pos) < r and u.pos.distance_to(from) > far:
			far = u.pos.distance_to(from)
			best = u.pos
	return best


func _u_grande_peste(s: Dictionary, t: float, delta: float) -> void:
	var left := float(s["dur"]) - t
	for b: Dictionary in s["boils"]:
		b["t"] = float(b["t"]) + delta
		var bt := float(b["t"])
		var spr := _held(b["node"])
		if spr == null or bt < 0.0:
			continue
		var life := float(b["life"])
		var k := bt / life
		if k < 1.0:
			# Elle gonfle, bat de plus en plus vite, se tend.
			var beat := sin(bt * (7.0 + 16.0 * k)) * (0.04 + 0.09 * k)
			var g := (1.0 - exp(-6.0 * bt)) * (0.7 + 0.45 * k) * clampf(left / 0.3, 0.0, 1.0)
			spr.texture = _boil(1 if k > 0.6 else 0)
			spr.scale = Vector3(g * (1.0 - beat), maxf(0.02, g * (1.0 + beat)), 1.0)
		elif not b.has("open"):
			b["open"] = true
			spr.texture = _boil(2)
			spr.scale = Vector3(1.25, 0.8, 1.0)
			var p: Vector2 = b["pos"]
			_ring_puffs(p, 0.15, 8, "nature", 0.75, 3.2)
			_drops(p, 13, 6.0, [Color(1.0, 1.7, 0.4), Color(0.5, 0.9, 0.25), Color(1.7, 1.9, 0.9)], 0.13)
			fx._flash(SpellSig.w3(p, 0.5), 2.0, Color("c8f05a"), 0.16)
			_jolt(p, 1.1, 0.7)
			fx.feel._shock_cam(0.24, 0.0, 0.16)
			Snd.sfx("poison_hit", -8.0, _r(0.7, 0.95), 0.12)
		elif bt > life + 0.55 and left > 1.2:
			b.erase("open")
			b["t"] = 0.0
			b["life"] = _r(1.1, 1.9)
		else:
			spr.scale = Vector3(1.1, maxf(0.05, 0.7 * minf(1.0, left / 0.4)), 1.0)


func _u_fin_des_temps(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var f := fx.feel
	var left := float(s["dur"]) - t
	s["bite"] = maxf(0.0, float(s["bite"]) - delta * 2.6)
	var spr := _held(s["skull"])
	if spr != null:
		var up := (1.0 - exp(-7.0 * t) * cos(t * 15.0)) * clampf(left / 0.25, 0.0, 1.0)
		var b := float(s["bite"])
		spr.scale = Vector3(up * (1.0 + 0.22 * b), maxf(0.02, up * (1.0 - 0.18 * b + 0.03 * sin(t * 3.0))), 1.0)
	if t < float(s["next"]) or left < 0.05:
		return
	var last := left < 0.6
	s["next"] = t + float(s["gap"]) if not last else 999.0
	# Le glas : de plus en plus rapproché.
	s["gap"] = maxf(0.55, float(s["gap"]) * 0.82)
	if not last and float(s["dur"]) - float(s["next"]) < 0.5:
		s["next"] = float(s["dur"]) - 0.5
	s["bite"] = 1.0
	var force := 0.5 + 0.5 * t / float(s["dur"])
	f._shock_cam(0.34 + 0.3 * force if not last else 1.0, 0.0, 0.4 * force if not last else 1.0)
	f._boost = maxf(f._boost, 0.35 * force if not last else 1.0)
	f._gust(pos, 0.5 + 0.5 * force)
	_jolt(pos, r, 0.4 + 0.5 * force)
	sig.line("shock", {"pos": pos, "r": r * 1.05, "dur": 0.55, "color": Color("c8f05a")})
	_ring_puffs(pos, r * 0.25, 14 if not last else 34, "nature", 0.85 if not last else 1.4, 7.0 if not last else 11.0)
	if last:
		_drops(pos, 40, 9.0, [Color(1.2, 1.9, 0.5), Color(1.2, 1.15, 0.95), Color(0.3, 0.32, 0.18)], 0.17)
		f._flash_next = 0.26 * f._veil(Color("a8d83c"))
		f.flash_col = Color("c8f05a")
		Snd.sfx("terre_boom", -2.0, 0.55, 0.2)
	Snd.sfx("gong_day", -5.0 if not last else 0.0, 0.62 - 0.12 * force, 0.2)


func _u_festin_sang(s: Dictionary, t: float, delta: float) -> void:
	var c: Vector2 = s["pos"]
	var f := fx.feel
	var cup := _held(s["cup"])
	if cup != null and t < 3.2:
		var up := (1.0 - exp(-8.0 * t) * cos(t * 16.0)) * clampf((3.2 - t) / 0.3, 0.0, 1.0)
		cup.scale = Vector3(up, maxf(0.02, up * (1.0 + 0.05 * sin(t * 12.0))), 1.0)
	if t < 2.7:
		# Il déborde.
		s["acc"] = float(s["acc"]) + delta * 34.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			var sd := -1.0 if _rng.randf() < 0.5 else 1.0
			f._spark(c + Vector2(sd * _r(0.5, 0.95), -0.05), 2.5, Vector3(sd * _r(0.1, 0.9), _r(0.0, 1.4), 0.3), [Color(1.5, 0.16, 0.24), Color(0.8, 0.06, 0.14), Color(2.0, 0.8, 0.8)][_rng.randi() % 3], _r(0.07, 0.14), 0.75, -9.0, 0.0)
	if t >= 0.36 and not bool(s["poured"]):
		s["poured"] = true
		_drops(c, 20, 8.0, [Color(1.6, 0.2, 0.28), Color(1.0, 0.08, 0.16)], 0.15)
		var pts: Array = []
		for u in f.arena.sim.allies:
			if u.alive and u.buff_t > 0.0:
				pts.append(u.pos)
		for i in range(mini(14, pts.size())):
			var b: Vector2 = pts[i]
			for j in range(13):
				var k := float(j) / 12.0
				f._spark(c.lerp(b, k), lerpf(2.6, 0.35, k) + sin(k * PI) * 1.1, Vector3.ZERO, Color(1.6, 0.18, 0.26) if j % 3 != 0 else Color(2.0, 0.85, 0.85), 0.27 - 0.1 * k, 0.36, 0.0, 0.0, 0.24 * k)
	s["next"] = float(s["next"]) - delta
	if t > 0.7 and float(s["next"]) <= 0.0:
		# Tant que le festin dure, les invocations saignent de fureur.
		s["next"] = 0.35
		for u in f.arena.sim.allies:
			if u.alive and u.buff_t > 0.0 and _rng.randf() < 0.6:
				f._spark(u.pos + Vector2(_r(-0.2, 0.2), 0.0), _r(0.1, 0.5), Vector3(0.0, _r(0.8, 1.8), 0.0), Color(1.6, 0.2, 0.28), _r(0.06, 0.1), 0.55, 0.0, 0.8)


# ================================================================ dessin (MultiMesh des unités)

func draw(mm: MultiMesh, n: int, cap: int) -> int:
	for s in _scenes:
		if str(s["id"]) == "nuee_mouches":
			n = _draw_flies(mm, n, cap, s)
	return n


func _draw_flies(mm: MultiMesh, n: int, cap: int, s: Dictionary) -> int:
	var feel := fx.feel
	var px: Rect2 = SpriteAtlas.frame("px")["uv"]
	var cam := feel.arena.cam.global_transform.basis
	var t := float(s["t"])
	var path: Array = s["path"]
	var out := clampf((float(s["dur"]) - t) / 0.5, 0.0, 1.0)
	var spread := 0.62 + 0.14 * sin(t * 5.0) + 2.4 * (1.0 - out)
	var form := float(s["form"])
	var jaw := float(s["jaw"])
	var lunge := float(s["lunge"])
	var mid := (SpellSig.w3(s["pos"], 0.0) + cam.y * 2.3).lerp(SpellSig.w3(s["goal"], 0.0) + cam.y * 1.0, maxf(0.0, lunge)) + cam.y * 0.5 * maxf(0.0, -lunge * 4.0) * 0.6
	var big := 1.0 + 0.3 * maxf(0.0, lunge)
	var i := 0
	for fl: Array in s["flies"]:
		i += 1
		if n + 2 > cap:
			return n
		var ph := float(fl[7])
		var born := clampf((t - float(fl[5])) / 0.35, 0.0, 1.0)
		if born <= 0.0:
			continue
		var k := clampf(form * 1.4 - 0.4 * float(fl[3]), 0.0, 1.0)
		var p := Vector3.ZERO
		if k < 1.0:
			var a := float(fl[2]) + t * float(fl[4])
			var rad := spread * float(fl[3]) * (1.0 + 0.3 * sin(t * 9.0 + ph))
			var q := (path[int(float(fl[5]) / 0.3 * 26.0)] as Vector2) + Vector2(cos(a), sin(a) * 0.7) * rad
			p = SpellSig.w3(q, maxf(0.05, (0.15 + float(fl[6]) + 0.22 * sin(a * 1.3 + ph)) * born))
		var tone: Color = fl[1]
		var beat := int(t * 30.0 + float(i)) % 2 == 0
		if k > 0.0:
			var cell: Vector2 = fl[0]
			cell.y += -jaw if bool(fl[8]) else jaw * 0.25
			p = p.lerp(mid + cam.x * (cell.x * big + 0.035 * sin(t * 37.0 + ph * 5.0)) + cam.y * (cell.y * big + 0.035 * cos(t * 31.0 + ph * 3.0)), k)
		n = feel._put(mm, n, px, p, lerpf(0.12, 0.2 * big, k), Color(0.05, 0.06, 0.03).lerp(tone * (1.0 if beat else 0.8), k * k), 0)
		if i % 3 == 0 or k < 0.5 and i % 3 == 1:
			# Une aile battante, et parfois un œil rouge.
			n = feel._put(mm, n, px, p + cam.x * (0.06 if beat else -0.06) + cam.y * 0.06 + cam.z * 0.03, 0.09, Color(0.95, 1.15, 0.55) if i % 9 != 0 else Color(2.0, 0.3, 0.2), 0)
	return n


# ================================================================ images

static var _boils: Array[ImageTexture] = []

## Pustule : 0 calme, 1 tendue, 2 crevée.
static func _boil(i: int) -> ImageTexture:
	if _boils.is_empty():
		for k in range(3):
			_boils.append(ImageTexture.create_from_image(_gen_boil(k)))
	return _boils[i]


static func _gen_boil(kind: int) -> Image:
	var w := 21
	var h := 15
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ramp := [Color("26351a"), Color("4a6a26"), Color("7aa030"), Color("aed048"), Color("e4f59a")]
	if kind == 1:
		ramp = [Color("4a2a1e"), Color("8a6a26"), Color("c0b030"), Color("eae05a"), Color("fffbd0")]
	for y in range(h):
		for x in range(w):
			var p := Vector2((float(x) + 0.5) / float(w) * 2.0 - 1.0, 1.0 - (float(y) + 0.5) / float(h))
			var top := 1.0 if kind < 2 else 0.42 + 0.16 * sin(p.x * 14.0)
			var d := Vector2(p.x, p.y / top).length() if kind < 2 else maxf(absf(p.x), p.y / top)
			if d > 1.0:
				continue
			var lit := clampf(0.55 - p.x * 0.35 + p.y * 0.55 - d * 0.35, 0.0, 0.999)
			var c: Color = ramp[int(lit * 5.0)]
			if d > 0.87:
				c = Color("120e1a")
			elif kind < 2 and absf(sin(p.x * 5.0 + p.y * 3.0 + sin(p.y * 9.0))) < 0.13:
				c = Color("8a3a5a") if kind == 0 else Color("c83a3a")
			elif kind < 2 and Vector2(p.x + 0.36, p.y - 0.62).length() < 0.14:
				c = Color("ffffff")
			elif kind == 2 and p.y > top * 0.45:
				c = Color("120e1a") if absf(p.x) < 0.55 else ramp[1]
			img.set_pixel(x, y, c)
	return img
