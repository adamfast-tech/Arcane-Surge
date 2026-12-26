class_name NecroSig
extends RefCounted
## Sorts du Nécromancien animés sur mesure (docs/design/55-ressenti-des-sorts.md). Même contrat que SpellSig :
## s_<sort>(phase, e) renvoie vrai quand la méthode remplace l'animation générique. Les scènes qui durent
## vivent dans _scenes ; BattleFeel appelle update() et draw() à chaque image.

const GROUND := preload("res://shaders/spell_ground.gdshader")
const GROUND2 := preload("res://shaders/spell_ground2.gdshader") ## modes 40 à 79
const GROUND3 := preload("res://shaders/spell_ground3.gdshader") ## modes 80 à 99 (MageSig)
const GROUND4 := preload("res://shaders/spell_ground4.gdshader") ## modes 100 à 119 (MageSig2)
const GROUND5 := preload("res://shaders/spell_ground5.gdshader") ## modes 120 à 149 (MageSig3)
const GROUND6 := preload("res://shaders/spell_ground6.gdshader") ## modes 150 et plus (MageSig4)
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
var _ready := false
var _taken: Array[Vector2] = [] ## lieux des invocations sacrifiées (moissons) ou levées (armées) par le sort en cours

const ART := {"cimetiere": ["moon", "tree", "fence", "tomb_cross", "tomb_slab", "tomb_stele", "tomb_broken", "crow0", "crow1"], "necropole": ["crypt0", "crypt1", "pylon"],
	"royaume_morts": ["boat"], "jour_des_morts": ["calavera", "candle", "dancer0", "dancer1"], "malediction_mort": ["reaper", "scythe", "skullmark"],
	"malediction_eternelle": ["skullmark"], "condamnation": ["post", "blade", "skullmark"],
	"lances_os": ["lance"], "pluie_os": ["wyrm0", "wyrm1", "wyrm2"], "ossuaire_infini": ["pile", "skullmark"], "colonne_vertebrale": ["vertebra", "ribs_open", "ribs_shut", "wyrm_head"],
	"recolte_ames": ["lantern"], "moisson_sanglante": ["heart"], "grande_moisson": ["wheat", "stubble", "scythe"],
	"relever_morts": ["coffin_shut", "coffin_open", "coffin_lid"], "archers_squelettes": ["bow0", "bow1", "farrow"], "goules": ["mound"], "spectres": ["bell"],
	"gardien_necropole": ["sword"], "legion_morts": ["hand0", "hand1", "hand2"], "abomination": ["cocoon0", "cocoon1", "cocoon2"],
	"siphon_ame": ["hook"], "drain_ame": ["glass0", "glass1", "glass2", "glass3"], "chaine_ames": ["bead"], "ames_damnees": ["wail0", "wail1", "wail2"],
	"contagion": ["jelly0", "jelly1"], "peste": ["doctor", "censer", "rat0", "rat1"], "pestilence": ["locust0", "locust1", "skullmark"], "pandemie": ["virus0", "virus1", "virus2", "germ0", "germ1"],
	"pacte_sang": ["deed0", "deed1", "deed2", "seal"], "armure_sang": ["crest", "plate"], "rituel_sang": ["cultist", "candle", "dagger"]}
const TINT := {"moisson_sanglante": "D8283C"} ## couleur de rendu, quand la scène n'est pas de celle du sort


func _init(owner: SpellSig) -> void:
	sig = owner
	fx = owner.fx
	_rng.seed = 6661


# ================================================================ outils

## Décor au sol (shaders/spell_ground.gdshader), animé par son âge.
func ground(mode: int, pos: Vector2, size: Vector2, dur: float, c1: Color, c2: Color, power: float = 1.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = size
	mi.mesh = pm
	var m := ShaderMaterial.new()
	m.shader = GROUND if mode < 40 else (GROUND2 if mode < 80 else (GROUND3 if mode < 100 else (GROUND4 if mode < 120 else (GROUND5 if mode < 150 else GROUND6))))
	for p: Array in [["mode", mode], ["size", size], ["dur", dur], ["c1", c1], ["c2", c2], ["power", power], ["t", 0.0]]:
		m.set_shader_parameter(p[0], p[1])
	m.render_priority = -1 # sous les murs et les sprites translucides
	mi.material_override = m
	mi.position = SpellSig.w3(pos, 0.045 + 0.004 * float(_scenes.size() % 5))
	fx.add_child(mi)
	fx._nodes.append({"kind": "ground_art", "node": mi, "mat": m, "age": 0.0, "dur": dur})
	return mi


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


## Comme _stand, mais bien face à la caméra : la perspective n'écrase pas les objets qui flottent.
func _face(art: String, pos: Vector2, scale: float, dur: float) -> Sprite3D:
	var spr := _stand(NecroArt.get_tex(art), pos, scale, dur)
	spr.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	return spr


## Le sprite s'il existe encore (SpellFx le libère à la fin de sa durée).
func _held(n: Variant) -> Sprite3D:
	return n if is_instance_valid(n) else null


func _start(id: String, e: Dictionary, dur: float, more: Dictionary = {}) -> Dictionary:
	var s := {"id": id, "pos": e.get("pos", Vector2.ZERO), "r": float(e.get("r", 1.0)), "t": 0.0, "dur": dur, "col": Color(str(e.get("color", "FFFFFF"))), "next": 0.0, "acc": 0.0}
	s.merge(more, true)
	_scenes.append(s)
	return s


## La scène la plus récente de ce sort (les pluies d'impacts envoient un évènement par projectile).
func _last(id: String) -> Dictionary:
	for i in range(_scenes.size() - 1, -1, -1):
		if str(_scenes[i]["id"]) == id:
			return _scenes[i]
	return {}


## Vrai une seule fois par scène, quand « when » est atteint.
func _once(s: Dictionary, key: String, when: float) -> bool:
	if float(s["t"]) < when or s.has(key):
		return false
	s[key] = true
	return true


## Invocations renforcées, « most » au plus.
func _buffed(most: int) -> Array:
	var l := fx.feel.arena.sim.allies.filter(func(u: Unit) -> bool: return u.alive and u.buff_t > 0.0 and u.shot == "")
	return l.slice(0, most)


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


## Décor d'une scène : sort de terre avec un rebond après « delay », tremble quand on le secoue, rentre à la fin.
func _prop(s: Dictionary, art: String, pos: Vector2, scale: float, delay: float, grow: float = 0.3) -> Dictionary:
	var p := {"node": _stand(NecroArt.get_tex(art), pos, scale, float(s["dur"])), "pos": pos, "delay": delay, "grow": grow, "shake": 0.0, "out": false}
	if not s.has("props"):
		s["props"] = []
	(s["props"] as Array).append(p)
	return p


func _props(s: Dictionary, t: float, delta: float) -> void:
	var left := float(s["dur"]) - t
	for p: Dictionary in s["props"]:
		var n := _held(p["node"])
		var k := t - float(p["delay"])
		if n == null or k < 0.0:
			continue
		if not bool(p["out"]):
			p["out"] = true
			_drops(p["pos"], 5, 3.4, [Color(0.24, 0.2, 0.24), Color(0.38, 0.32, 0.34)], 0.12)
		var g := float(p["grow"])
		var up := minf(1.0, k / g) if g > 0.5 else 1.0 - exp(-k * 5.0 / g) * cos(k * 9.0 / g)
		p["shake"] = maxf(0.0, float(p["shake"]) - delta * 2.4)
		n.scale = Vector3(minf(1.0, 0.7 + 0.3 * up), maxf(0.01, up * clampf(left / 0.35, 0.0, 1.0)), 1.0)
		var jit := float(p["shake"]) if g <= 0.5 or k > g else 0.6
		n.position = SpellSig.w3(p["pos"], 0.0) + Vector3(sin(t * 70.0) * 0.07 * jit, 0.0, 0.0)


## Sprite libre, face caméra, placé à chaque image par sa scène.
func _float_sprite(art: String, scale: float, dur: float) -> Sprite3D:
	var spr := sig.sprite3(NecroArt.get_tex(art), scale)
	spr.visible = false
	fx.add_child(spr)
	fx._nodes.append({"kind": "held", "node": spr, "age": 0.0, "dur": dur})
	return spr


## Un grand décor s'estompe tant qu'un ennemi est caché derrière lui (vérifié dix fois par seconde).
func _see_through(n: Sprite3D, base: Vector2, delta: float) -> void:
	if n == null or not n.visible:
		return
	var wait := float(n.get_meta("wait", 0.0)) - delta
	if wait <= 0.0:
		wait = 0.1
		var cam := fx.feel.arena.cam
		var half := n.texture.get_size() * n.pixel_size * 0.45
		var mid := n.global_position + Vector3.UP * n.offset.y * n.pixel_size
		var a := cam.unproject_position(mid - cam.global_transform.basis.x * half.x - Vector3.UP * half.y)
		var b := cam.unproject_position(mid + cam.global_transform.basis.x * half.x + Vector3.UP * half.y)
		var box := Rect2(a, Vector2.ZERO).expand(b)
		n.set_meta("hides", fx.feel.arena.sim.enemies.any(func(u: Unit) -> bool:
			return u.alive and u.pos.y > base.y and box.has_point(cam.unproject_position(SpellSig.w3(u.pos, 0.35)))))
	n.set_meta("wait", wait)
	var k := move_toward(n.modulate.a, 0.45 if bool(n.get_meta("hides", false)) else 1.0, delta * 2.2)
	if k != n.modulate.a:
		n.modulate.a = k
		n.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD if k > 0.98 else SpriteBase3D.ALPHA_CUT_DISABLED


## Une invocation vient de sortir de terre : la scène qui la contient réagit. Renvoie le temps à attendre avant de
## la montrer (rendu seul : elle se bat déjà).
func born(u: Unit) -> float:
	for s in _scenes:
		if has_method("_b_" + str(s["id"])) and u.pos.distance_to(s["pos"]) <= float(s["r"]):
			call("_b_" + str(s["id"]), s, u.pos)
		if s.has("spots") and float(s["t"]) < 0.1:
			var units: Array = s["units"]
			if units.size() < (s["spots"] as Array).size() and u.pos.distance_to(s["spots"][units.size()]) < 0.7:
				units.append(u)
				return float(s["late"]) + float(s["step"]) * float(units.size() - 1)
	return 0.0


## Un petit crâne (ou l'image « mark_art » de la scène) s'imprime au-dessus de chaque ennemi de la zone, à l'instant « when ».
func _mark(s: Dictionary, pos: Vector2, r: float, when: float) -> void:
	s["mark_at"] = when
	s["marks"] = []
	s["mark_r"] = r
	s["mark_pos"] = pos


func _marks(s: Dictionary, t: float) -> void:
	var k := t - float(s["mark_at"])
	if k < 0.0:
		return
	if not s.has("marked"):
		s["marked"] = true
		for u in fx.feel.arena.sim.enemies:
			if u.alive and u.pos.distance_to(s["mark_pos"]) < float(s["mark_r"]) and (s["marks"] as Array).size() < 16:
				var spr := _float_sprite(str(s.get("mark_art", "skullmark")), 1.0, 1.6)
				(s["marks"] as Array).append([u, spr, 0.05 * _rng.randf()])
	for m: Array in s["marks"]:
		var spr := _held(m[1])
		var u: Unit = m[0]
		if spr == null:
			continue
		var a := k - float(m[2])
		spr.visible = a > 0.0 and u.alive
		var big := 1.0 + 2.2 * exp(-a * 16.0)
		spr.scale = Vector3.ONE * big * clampf((1.5 - a) / 0.25, 0.01, 1.0)
		spr.position = SpellSig.w3(u.pos, SpriteAtlas.height_m(u.sprite) * u.scale + 0.45 + 0.06 * sin(a * 7.0))


## Bouquet d'artifice : une étoile, un anneau ou une gerbe, au-dessus de l'arène.
func _firework(at: Vector2, y: float, kind: int, delay: float) -> void:
	var cols: Array = [[Color(2.2, 1.1, 0.3), Color(2.2, 1.8, 0.6)], [Color(2.2, 0.5, 1.2), Color(2.0, 1.4, 1.8)], [Color(0.4, 1.9, 1.7), Color(1.7, 0.8, 2.3)]][posmod(kind, 3)]
	for j in range(5):
		fx.feel._spark(at, 0.4 + (y - 0.4) * float(j) / 5.0, Vector3(0.0, 1.0, 0.0), Color(2.0, 1.6, 1.0), 0.08, 0.16, 0.0, 0.0, maxf(0.0, delay - 0.2 + 0.04 * float(j)))
	var right := fx.feel.arena.cam.global_transform.basis.x
	var up := fx.feel.arena.cam.global_transform.basis.y
	for i in range(26):
		var a := TAU * float(i) / 26.0
		var v := [3.4 if i % 2 == 0 else 2.0, 3.0, 1.2 + 2.6 * _rng.randf()][posmod(kind, 3)] as float
		var d := (right * cos(a) + up * sin(a)) * v
		fx.feel._spark(at, y, d, cols[i % 2], _r(0.09, 0.15), _r(0.6, 0.95), -2.4, 1.6, delay)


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


# ================================================================ Nécropole

## Cimetière : un enclos sort de terre ; les stèles poussent une à une sous un arbre mort où tournent des corbeaux.
func s_cimetiere(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(5, pos, Vector2.ONE * r * 2.12, dur, Color("7a4ae0"), Color("b8b0d8"))
	fx._light(SpellSig.w3(pos, 1.6), Color("b8a8ff"), r * 2.4, 4.0, dur, 2.0)
	var s := _start("cimetiere", e, dur, {"next": 0.9})
	# La lune se lève derrière, l'arbre et les corbeaux s'y découpent.
	s["moon"] = _float_sprite("moon", 1.25, dur)
	for i in range(8):
		var a := lerpf(-0.12, PI + 0.12, float(i) / 7.0)
		_prop(s, "fence", pos + Vector2(cos(a), sin(a)) * r * 1.02, 1.05, 0.05 + 0.035 * absf(float(i) - 3.5))
	_prop(s, "tree", pos + Vector2(0.1, r * 0.62), 1.3, 0.12)
	var kinds := ["tomb_cross", "tomb_stele", "tomb_slab", "tomb_broken", "tomb_slab", "tomb_cross"]
	for i in range(6):
		var a := 0.42 + TAU * float(i) / 6.0
		_prop(s, kinds[i], pos + Vector2(cos(a), sin(a)) * r * 0.68, 1.5, 0.25 + 0.1 * float(i))
	var crows: Array = []
	for i in range(6):
		crows.append(_float_sprite("crow0", 1.15, dur))
	s["crows"] = crows
	_ring_puffs(pos, r * 0.5, 14, "physique", 0.7, 3.4, Color(0.62, 0.56, 0.66))
	_drops(pos, 26, 5.5, [Color(0.2, 0.17, 0.2), Color(0.34, 0.28, 0.3)], 0.16)
	return true


## Nécropole : dallage incrusté d'or, obélisques à flamme violette, mausolée dont la porte s'ouvre à chaque archer.
func s_necropole(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(6, pos, Vector2.ONE * r * 2.0, dur, Color("6a2cc8"), Color("d8b0ff"))
	fx._light(SpellSig.w3(pos, 1.6), Color("a86cff"), r * 2.2, 4.5, dur, 2.6)
	var s := _start("necropole", e, dur, {"gate": 0.0})
	var crypt := _prop(s, "crypt0", pos + Vector2(0.0, r * 0.5), 1.45, 0.1, 0.75)
	s["crypt"] = crypt["node"]
	var tips: Array = []
	for i in range(4):
		var q := pos + Vector2(-1.0 if i % 2 == 0 else 1.0, 0.62 if i < 2 else -0.62) * Vector2(r * 0.74, r)
		_prop(s, "pylon", q, 1.25, 0.3 + 0.12 * float(i))
		tips.append(q)
	s["tips"] = tips
	fx.feel._rumble_left = 0.8
	fx.feel._shock_cam(0.45, 0.0, 0.5)
	_ring_puffs(pos + Vector2(0.0, r * 0.45), 1.2, 18, "physique", 0.85, 3.6, Color(0.62, 0.56, 0.66))
	_drops(pos, 26, 7.0, [Color(0.36, 0.33, 0.46), Color(0.2, 0.18, 0.28), Color(1.4, 1.0, 0.4)], 0.17)
	return true


## Royaume des morts : le fleuve des âmes encercle la zone ; le passeur y mène sa barque, les âmes en bondissent.
func s_royaume_morts(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(7, pos, Vector2.ONE * r * 2.1, dur, Color("1f8f9a"), Color("9af5e0"))
	fx._light(SpellSig.w3(pos, 1.4), Color("5af0d8"), r * 2.4, 5.0, dur, 2.2)
	var boat := _float_sprite("boat", 1.35, dur)
	boat.offset = Vector2(0.0, 18.0)
	_start("royaume_morts", e, dur, {"boat": boat, "next": 0.8, "from": pos})
	_ring_puffs(pos, r * 0.75, 16, "givre", 0.8, 2.6, Color(0.6, 1.0, 0.85))
	_drops(pos, 30, 6.5, [Color(0.4, 1.7, 1.5), Color(1.2, 2.0, 1.8), Color(0.2, 0.14, 0.34)], 0.14)
	return true


## Jour des morts : la fête. Mandala de fleurs, crâne en sucre, bougies, farandole de squelettes, feux d'artifice.
func s_jour_des_morts(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(8, pos, Vector2.ONE * r * 2.0, dur, Color("7a2cc0"), Color("ffd0f0"))
	fx._light(SpellSig.w3(pos, 1.8), Color("ffa04a"), r * 2.2, 6.0, dur, TAU)
	var s := _start("jour_des_morts", e, dur, {"next": 0.75, "beat": 0.0})
	for i in range(14):
		var a := TAU * (float(i) + 0.5) / 14.0
		_prop(s, "candle", pos + Vector2(cos(a), sin(a)) * r * 0.965, 1.3, 0.2 + 0.06 * float(i), 0.16)
	s["skull"] = _prop(s, "calavera", pos + Vector2(0.0, r * 0.42), 1.5, 0.12, 0.45)
	var dancers: Array = []
	for i in range(9):
		dancers.append(_float_sprite("dancer0", 1.35, dur))
		(dancers[i] as Sprite3D).offset = Vector2(0.0, 10.0)
	s["dancers"] = dancers
	for i in range(3):
		_firework(pos + Vector2(float(i - 1) * r * 0.55, r * 0.2), 4.2 + 0.5 * float(i % 2), i, 0.35 + 0.18 * float(i))
	_ring_puffs(pos, r * 0.3, 16, "feu", 0.8, 6.0)
	return true


# ================================================================ Maléfices

## Malédiction de mort : la Faucheuse se dresse et sa faux balaie toute la zone.
func s_malediction_mort(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return ph in ["ring", "wave"]
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(10, pos, Vector2.ONE * r * 2.05, 2.6, Color("7a3ae0"), Color("e0c8ff"))
	fx._light(SpellSig.w3(pos, 1.6), Color("b080ff"), r * 2.4, 8.0, 0.9)
	var s := _start("malediction_mort", e, 2.6)
	s["reaper"] = _stand(NecroArt.get_tex("reaper"), pos + Vector2(0.0, r * 0.42), 1.6, 1.75)
	var blade := sig.sprite3(NecroArt.get_tex("scythe"), 1.0)
	blade.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	blade.double_sided = true
	blade.centered = false
	blade.offset = Vector2(-2.0, -7.0)
	blade.pixel_size = r * 1.04 / 60.0
	fx.add_child(blade)
	fx._nodes.append({"kind": "held", "node": blade, "age": 0.0, "dur": 1.5})
	s["blade"] = blade
	_mark(s, pos, r, 0.3)
	return true


## Malédiction éternelle : l'ouroboros d'os se mord la queue, tourne de plus en plus vite et se resserre.
func s_malediction_eternelle(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return ph in ["ring", "wave"]
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(9, pos, Vector2.ONE * r * 2.1, 3.3, Color("5a34c8"), Color("a8e8ff"))
	fx._light(SpellSig.w3(pos, 1.4), Color("9a90ff"), r * 2.3, 6.0, 3.2, 5.0)
	_mark(_start("malediction_eternelle", e, 3.3), pos, r, 2.9)
	return true


## Condamnation : l'échafaud géant se dresse, le couperet tombe et fend le sol en deux ; des chaînes tiennent les condamnés.
func s_condamnation(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return ph in ["ring", "wave"]
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(11, pos, Vector2.ONE * r * 2.0, 3.0, Color("c8203a"), Color("ffd8d0"))
	fx._light(SpellSig.w3(pos, 1.8), Color("ff4a5a"), r * 2.2, 9.0, 1.8, 6.0)
	var s := _start("condamnation", e, 3.0)
	var posts: Array = []
	for sd: float in [-1.0, 1.0]:
		posts.append(_stand(NecroArt.get_tex("post"), pos + Vector2(sd * 2.95, 0.05), 1.25, 1.7))
	s["posts"] = posts
	var blade := _stand(NecroArt.get_tex("blade"), pos, 1.3, 1.75)
	blade.scale = Vector3.ONE
	blade.position.y = 5.2
	s["blade"] = blade
	var held: Array = []
	for u in fx.feel.arena.sim.enemies:
		if u.alive and u.pos.distance_to(pos) < r and held.size() < 12:
			held.append([u, pos + (u.pos - pos).normalized().rotated(_r(-0.5, 0.5)) * r * 0.95])
	# L'échafaud lui-même est haubané au bord du sceau.
	for q: Vector2 in [Vector2(-0.93, -0.32), Vector2(0.93, -0.32), Vector2(-0.93, 0.36), Vector2(0.93, 0.36)]:
		held.append([null, pos + q * r, SpellSig.w3(pos + Vector2(signf(q.x) * 2.95, 0.05), 5.6)])
	s["chained"] = held
	var f := fx.feel
	f._dim = 1.0
	f._dim_to = 1.0
	f._dim_left = 0.9
	_mark(s, pos, r, 0.35)
	return true


# ================================================================ Os

## Lances d'os : cinq lances géantes se plantent en vibrant, un pentacle de lumière les relie, puis elles éclatent.
func s_lances_os(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		_start("lances_os", e, 3.0, {"lances": []})
		return false
	var s := _last("lances_os")
	if s.is_empty() or ph not in ["shot", "explosion"]:
		return false
	var all: Array = s["lances"]
	if ph == "shot":
		var n := _stand(NecroArt.get_tex("lance"), e["to"], 1.12, 3.0)
		n.scale = Vector3.ONE
		n.position.y = 12.0
		all.append({"node": n, "pos": e["to"], "born": s["t"], "fall": float(e["dur"]), "hit": -1.0})
		return true
	var pos: Vector2 = e["pos"]
	for l: Dictionary in all:
		if float(l["hit"]) < 0.0 and (l["pos"] as Vector2).distance_to(pos) < 0.05:
			l["hit"] = float(s["t"])
			break
	ground(12, pos, Vector2.ONE * float(e["r"]) * 2.5, 2.5 - 0.1 * float(all.size()), Color("8a4af0"), Color("f0e4ff"), float(all.size()))
	sig.line("shock", {"pos": pos, "r": float(e["r"]) * 1.15, "dur": 0.35, "color": Color("fff4dc")})
	_drops(pos, 14, 7.5, [Color(1.5, 1.42, 1.2), Color(0.34, 0.28, 0.32), Color(0.24, 0.2, 0.24)], 0.15)
	fx._flash(SpellSig.w3(pos, 0.6), 2.4, Color("fff0d8"), 0.12)
	Snd.sfx("forge_strike", -5.0, _r(0.55, 0.75), 0.04)
	return true


## Pluie d'os : un dragon d'os traverse le ciel et crache ses volées en passant.
func s_pluie_os(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var fly := _float_sprite("wyrm1", 1.3, 2.3)
		var mi := ground(13, Vector2(-9.0, 0.0), Vector2(7.0, 4.4), 2.3, Color.BLACK, Color.BLACK)
		_start("pluie_os", e, 2.3, {"fly": fly, "shade": mi, "mouth": SpellSig.w3(e["pos"], 6.0)})
		Snd.sfx("dragon_pass", 0.0, 1.0, 0.2)
		return false
	var s := _last("pluie_os")
	if s.is_empty() or ph not in ["shot", "explosion"]:
		return false
	if ph == "shot":
		var o := {"scale": 2.3, "frames": sig.spin_frames("bone", Color("e8e4d8")), "spin": 0.045, "trail": [Color("fffbe8"), Color("b8a8d8"), Color(0.35, 0.2, 0.5, 0.0)], "trail_n": 10, "trail_size": 0.1}
		sig.mover(FxArt.sprite("bone", Color("e8e4d8")), s["mouth"], SpellSig.w3(e["to"], 0.3), float(e["dur"]), o)
		for i in range(2):
			o["scale"] = 1.4
			sig.mover(FxArt.sprite("bone", Color("d8d0c0")), s["mouth"], SpellSig.w3((e["to"] as Vector2) + Vector2(_r(-0.7, 0.7), _r(-0.6, 0.6)), 0.2), float(e["dur"]) * _r(0.9, 1.15), o)
		return true
	var pos: Vector2 = e["pos"]
	_ring_puffs(pos, 0.2, 7, "physique", 0.7, 3.4, Color(1.0, 0.92, 0.84))
	_drops(pos, 12, 6.5, [Color(1.5, 1.42, 1.2), Color(1.1, 1.0, 0.85), Color(0.3, 0.26, 0.3)], 0.17)
	sig.line("shock", {"pos": pos, "r": float(e["r"]), "dur": 0.3, "color": Color("fff4dc")})
	for i in range(2):
		sig.riser(FxArt.sprite("bone", Color("e8e4d8"), 0), pos + Vector2(_r(-0.6, 0.6), _r(-0.5, 0.5)), _r(1.3, 1.8), 1.1, 0.04 * float(i), 0.12)
	Snd.sfx("terre_boom", -12.0, _r(1.1, 1.5), 0.05)
	return true


## Ossuaire infini : la terre devient un charnier, une montagne de crânes s'y élève, puis s'écroule jusqu'au Nexus.
func s_ossuaire_infini(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var pos: Vector2 = e["pos"]
		ground(21, pos, Vector2.ONE * 9.4, 3.2, Color("a060ff"), Color("fff0d0"))
		fx._light(SpellSig.w3(pos, 2.0), Color("d8c0ff"), 9.0, 5.0, 3.0, 4.0)
		_start("ossuaire_infini", e, 3.2, {"pile": _stand(NecroArt.get_tex("pile"), pos + Vector2(0.0, 0.7), 1.15, 3.2), "h": 0.0, "goal": 0.0, "hits": 0})
		var f := fx.feel
		f._dim = 1.0
		f._dim_to = 1.0
		f._dim_left = 2.2
		f._rumble_left = 1.9
		return false
	var s := _last("ossuaire_infini")
	if s.is_empty() or ph not in ["shot", "explosion"]:
		return false
	if ph == "shot":
		var skull := _rng.randf() < 0.6
		var o := {"scale": _r(2.2, 3.4) if skull else 2.2, "trail": [Color("ffffff"), Color("b890ff"), Color(0.3, 0.1, 0.6, 0.0)], "trail_n": 8, "trail_size": 0.12}
		if not skull:
			o["frames"] = sig.spin_frames("bone", Color("e8e4d8"))
			o["spin"] = 0.04
		sig.mover(NecroArt.get_tex("skullmark") if skull else FxArt.sprite("bone", Color("e8e4d8")), SpellSig.w3((e["to"] as Vector2) + Vector2(_r(-1.0, 1.0), 2.0), 11.0), SpellSig.w3(e["to"], 0.35), float(e["dur"]), o)
		return true
	var at: Vector2 = e["pos"]
	s["hits"] = int(s["hits"]) + 1
	s["goal"] = minf(1.0, float(s["hits"]) / 27.0)
	_drops(at, 7, 6.0, [Color(1.5, 1.42, 1.2), Color(1.0, 0.9, 0.78), Color(1.3, 0.8, 2.1)], 0.16)
	if int(s["hits"]) % 3 == 0:
		_ring_puffs(at, 0.2, 6, "physique", 0.75, 3.0, Color(0.9, 0.82, 0.86))
		sig.line("shock", {"pos": at, "r": float(e["r"]), "dur": 0.3, "color": Color("f0e0ff")})
		Snd.sfx("os_hit", -9.0, _r(0.7, 1.1), 0.05)
	return true


## Colonne vertébrale : l'échine d'un dragon enterré crève le sol sur toute la colonne ; ses côtes se referment en cages.
func s_colonne_vertebrale(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	var w := float(e["w"])
	ground(14, Vector2(x, (y0 + y1) * 0.5), Vector2(w * 1.35, y1 - y0), 2.5, Color("7a3ae0"), Color("e0c8ff"))
	var s := _start("colonne_vertebrale", {"pos": Vector2(x, y0 + 0.5), "r": w}, 2.5)
	var bones: Array = []
	for i in range(17):
		var q := Vector2(x, y0 + 1.5 + 0.8 * float(i))
		if q.y > y1 - 0.2:
			break
		bones.append([_stand(NecroArt.get_tex("vertebra"), q, 1.0, 2.5), q, null])
		if i % 2 == 1:
			bones[i][2] = _stand(NecroArt.get_tex("ribs_open"), q + Vector2(0.0, -0.12), 0.8, 2.5)
	s["bones"] = bones
	s["skull"] = _face("wyrm_head", Vector2(x, y0 + 0.75), 1.0, 2.5)
	fx._light(SpellSig.w3(Vector2(x, y0 + 1.0), 1.6), Color("b080ff"), 6.0, 6.0, 2.2, 8.0)
	fx.feel._rumble_left = 0.6
	Snd.sfx("terre_boom", 0.0, 0.6, 0.2)
	return true


# ================================================================ Moissons

## Récolte d'âmes : une lanterne géante aspire les âmes offertes, déborde de lumière, puis s'envole avec elles.
func s_recolte_ames(ph: String, e: Dictionary) -> bool:
	if not _reaped(ph, e):
		return ph == "puff"
	var pos: Vector2 = e["pos"]
	ground(15, pos, Vector2.ONE * float(e["r"]) * 2.1, 2.2, Color("8a5cf0"), Color("8af5e0"))
	var s := _start("recolte_ames", e, 2.2, {"lamp": _face("lantern", pos, 1.0, 2.2), "due": [], "got": 0})
	fx._light(SpellSig.w3(pos, 1.6), Color("7af0e0"), 6.0, 7.0, 1.9, 7.0)
	for i in range(_taken.size()):
		var fly := 0.42 + 0.07 * float(i % 9)
		var p := _taken[i]
		sig.mover(FxArt.sprite("ghost", Color("9af5e4")), SpellSig.w3(p, 0.4), SpellSig.w3(pos, 1.25), fly, {"scale": 1.5, "arc": _r(0.8, 2.2), "sway": 0.5, "delay": 0.1,
			"trail": [Color("f4fffb"), Color("7af0dc"), Color(0.35, 0.2, 0.8, 0.0)], "trail_n": 16, "trail_size": 0.12})
		(s["due"] as Array).append(fly + 0.1)
	_taken.clear()
	Snd.sfx("ames_cast", -2.0, 0.8, 0.2)
	return true


## Moisson sanglante : un cœur géant boit le sang des sacrifiés par ses artères, bat de plus en plus vite, et explose.
func s_moisson_sanglante(ph: String, e: Dictionary) -> bool:
	if not _reaped(ph, e):
		return ph == "puff"
	var pos: Vector2 = e["pos"]
	ground(16, pos, Vector2.ONE * float(e["r"]) * 2.1, 2.7, Color("d8203a"), Color("ffb0a8"))
	fx._light(SpellSig.w3(pos, 2.0), Color("ff3048"), 8.0, 7.0, 1.7, 9.0)
	_start("moisson_sanglante", e, 2.7, {"heart": _float_sprite("heart", 1.15, 1.75), "veins": _taken.duplicate(), "beats": [0.22, 0.58, 0.86, 1.08, 1.25, 1.38, 1.48], "pump": 0.0})
	_taken.clear()
	return true


## Grande moisson : un champ de blé des morts lève d'un coup ; une faux colossale le fauche en deux passages, les âmes filent à la Barrière.
func s_grande_moisson(ph: String, e: Dictionary) -> bool:
	if not _reaped(ph, e):
		return ph == "puff"
	_taken.clear()
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(17, pos, Vector2.ONE * r * 2.0, 3.0, Color("d8a040"), Color("e8c8ff"))
	fx._light(SpellSig.w3(pos, 2.4), Color("ffd080"), r * 2.2, 6.0, 2.6, 3.0)
	var s := _start("grande_moisson", e, 3.0)
	var crop: Array = []
	for row in range(6):
		var y := lerpf(-0.8, 0.8, float(row) / 5.0)
		var half := sqrt(1.0 - y * y) * 0.92
		var n := maxi(2, int(half * r * 2.0 / 1.75))
		for i in range(n):
			var q := pos + Vector2(lerpf(-half, half, (float(i) + 0.5) / float(n)), y) * r
			if q.x < -0.6 or q.x > BattleSim.W + 0.6 or q.y < BattleSim.BARRIER_Y + 0.2:
				continue
			crop.append({"node": _stand(NecroArt.get_tex("wheat"), q, _r(0.62, 0.76), 3.0), "pos": q, "delay": 0.02 + 0.03 * absf(float(row) - 2.5) + 0.06 * _rng.randf(), "pass": row % 2, "cut": -1.0})
	s["crop"] = crop
	var blade := sig.sprite3(NecroArt.get_tex("scythe"), 1.0)
	blade.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	blade.double_sided = true
	blade.centered = false
	blade.offset = Vector2(-2.0, -7.0)
	blade.pixel_size = 0.108
	blade.visible = false
	fx.add_child(blade)
	fx._nodes.append({"kind": "held", "node": blade, "age": 0.0, "dur": 2.2})
	s["blade"] = blade
	Snd.sfx("ames_cast", -3.0, 0.7, 0.2)
	return true


## Moissons : « puff » par invocation sacrifiée, puis « ring » quand tout est pris (vrai à ce moment-là).
func _reaped(ph: String, e: Dictionary) -> bool:
	if ph == "puff":
		_taken.append(e["pos"])
		_drops(e["pos"], 5, 4.0, [Color(1.4, 1.32, 1.1), Color(0.9, 0.84, 0.72)], 0.12)
	return ph == "ring"


# ================================================================ Renforts de sang

## Devant la Barrière, là où aucun rempart ne cache la scène.
func _front(e: Dictionary, ahead: float) -> Vector2:
	return Vector2(clampf((e["from"] as Vector2).x, 2.6, BattleSim.W - 2.6), BattleSim.BARRIER_Y + ahead)


## Pacte de sang : un contrat se déroule, la signature s'y trace en sang, le sceau tombe ; un fil rouge lie chaque signataire.
func s_pacte_sang(ph: String, e: Dictionary) -> bool:
	if ph != "rally":
		return ph == "ring"
	var c := _front(e, 1.6)
	ground(18, c, Vector2.ONE * 4.4, 2.9, Color("d0203a"), Color("ffd0c0"))
	fx._light(SpellSig.w3(c, 1.6), Color("ff6a5a"), 5.0, 5.0, 2.6, 4.0)
	var seal := _float_sprite("seal", 1.1, 2.9)
	seal.render_priority = 1
	_start("pacte_sang", {"pos": c, "color": "D02038"}, 2.9, {"deed": _face("deed0", c, 0.86, 2.9), "seal": seal, "bound": []})
	Snd.sfx("forge_whoosh", -6.0, 0.8, 0.1)
	return true


## Armure de sang : un écu cristallise devant la Barrière, éclate, et ses plaques viennent blinder chaque invocation.
func s_armure_sang(ph: String, e: Dictionary) -> bool:
	if ph != "rally":
		return ph == "ring"
	var c := _front(e, 1.6)
	ground(19, c, Vector2.ONE * 4.6, 2.6, Color("d8283c"), Color("ffd8d4"))
	fx._light(SpellSig.w3(c, 1.6), Color("ff4a5a"), 6.0, 7.0, 2.0, 5.0)
	_start("armure_sang", {"pos": c, "color": "C83A4A"}, 2.7, {"crest": _face("crest", c, 0.9, 0.85), "plates": []})
	for i in range(26):
		# Le sang converge et se fige.
		var d := Vector2.from_angle(_rng.randf() * TAU)
		fx.feel._spark(c + d * _r(1.6, 2.8), _r(0.1, 2.4), Vector3(-d.x, 0.2, d.y) * 6.5, [Color(1.7, 0.2, 0.3), Color(0.9, 0.06, 0.14)][i % 2], _r(0.1, 0.2), 0.34, 0.0, 0.0, 0.12 * _rng.randf())
	return true


## Rituel de sang : cinq cultistes chantent autour d'un pentacle ; la dague tombe, le sang jaillit et gagne les invocations.
func s_rituel_sang(ph: String, e: Dictionary) -> bool:
	if ph != "rally":
		return ph == "ring"
	var c := _front(e, 2.5)
	ground(20, c, Vector2.ONE * 4.6, 3.2, Color("d81a34"), Color("ffd0c0"))
	fx._light(SpellSig.w3(c, 1.4), Color("ff3a48"), 6.0, 6.0, 3.0, 6.0)
	var s := _start("rituel_sang", {"pos": c, "color": "D02038"}, 3.2, {"dagger": _float_sprite("dagger", 1.9, 2.6), "bound": []})
	for i in range(5):
		var a := PI * 0.5 + TAU * float(i) / 5.0
		_prop(s, "cultist", c + Vector2(cos(a), sin(a)) * 2.05, 1.45, 0.05 * float(i), 0.24)
	for i in range(5):
		var a := PI * 1.5 + TAU * float(i) / 5.0
		_prop(s, "candle", c + Vector2(cos(a), sin(a)) * 2.0, 1.3, 0.1 + 0.05 * float(i), 0.14)
	var f := fx.feel
	f._dim = 0.8
	f._dim_to = 0.8
	f._dim_left = 1.3
	Snd.sfx("morts_cast", -2.0, 0.6, 0.2)
	return true


# ================================================================ Invocations

## Armées : un « puff » par créature, puis « ring ». La scène commence là ; chaque créature se montre après « late »
## secondes, puis « step » de plus par créature.
func _raise(id: String, ph: String, e: Dictionary, dur: float, late: float, step: float = 0.0) -> Dictionary:
	if ph == "puff":
		_taken.append(e["pos"])
	if ph != "ring":
		return {}
	var s := _start(id, e, dur, {"spots": _taken.duplicate(), "units": [], "late": late, "step": step})
	_taken.clear()
	return s


## Où se trouve la i-ème créature (elle a pu bouger depuis son apparition).
func _spot(s: Dictionary, i: int) -> Vector2:
	var units: Array = s["units"]
	return (units[i] as Unit).pos if i < units.size() and (units[i] as Unit).alive else s["spots"][i]


## Vrai une fois par créature, à l'instant où elle se montre.
func _shown(s: Dictionary, i: int) -> bool:
	return _once(s, "show%d" % i, float(s["late"]) + float(s["step"]) * float(i))


## Relever les morts : un cercueil debout crève le sol, son couvercle saute, le squelette en sort.
func s_relever_morts(ph: String, e: Dictionary) -> bool:
	var s := _raise("relever_morts", ph, e, 1.75, 0.38, 0.12)
	if s.is_empty():
		return ph == "puff"
	var boxes: Array = []
	for p: Vector2 in s["spots"]:
		ground(22, p + Vector2(0.0, 0.1), Vector2(2.0, 1.9), 1.75, Color("7a3ae0"), Color("e0c8ff"))
		var n := _face("coffin_shut", p + Vector2(0.0, 0.28), 0.86, 1.75)
		n.scale = Vector3.ONE
		n.position.y = -4.0
		boxes.append(n)
	s["boxes"] = boxes
	Snd.sfx("terre_boom", -7.0, 1.2, 0.1)
	return true


## Archers squelettes : un arc géant fait d'une échine se bande devant la Barrière ; là où ses flèches tombent, un archer se lève.
func s_archers_squelettes(ph: String, e: Dictionary) -> bool:
	var s := _raise("archers_squelettes", ph, e, 1.9, 0.74, 0.05)
	if s.is_empty():
		return ph == "puff"
	var c := Vector2(clampf(fx.feel.arena.sim.casters[int(e.get("by", 0))].x, 2.6, BattleSim.W - 2.6), BattleSim.BARRIER_Y + 1.2)
	s["bow_at"] = c
	s["fly"] = []
	s["bow"] = _face("bow0", c, 0.92, 1.25)
	fx._light(SpellSig.w3(c, 1.6), Color("6fdc8a"), 5.0, 5.0, 0.9, 5.0)
	Snd.sfx("fleche_cast", -2.0, 0.6, 0.1)
	return true


## Goules : des monticules foncent sous terre depuis les bords, le sol se déchire sous leurs griffes et elles bondissent.
func s_goules(ph: String, e: Dictionary) -> bool:
	var s := _raise("goules", ph, e, 1.9, 0.56, 0.1)
	if s.is_empty():
		return ph == "puff"
	var digs: Array = []
	for i in range((s["spots"] as Array).size()):
		var p: Vector2 = s["spots"][i]
		var sd := -1.0 if i % 2 == 0 else 1.0
		digs.append([_face("mound", p, 1.0, 1.0), Vector2(4.5 + sd * 5.4, p.y + _r(-1.6, 1.0)), 0.0])
	s["digs"] = digs
	fx.feel._rumble_left = 0.5
	Snd.sfx("terre_loop", -4.0, 1.3, 0.2)
	return true


## Spectres : une cloche fantôme sonne le glas ; à chaque coup, un spectre s'en échappe.
func s_spectres(ph: String, e: Dictionary) -> bool:
	var s := _raise("spectres", ph, e, 2.1, 0.5, 0.3)
	if s.is_empty():
		return ph == "puff"
	var pos: Vector2 = e["pos"]
	ground(25, pos, Vector2.ONE * 6.4, 2.1, Color("a080f0"), Color("f4ecff"))
	fx._light(SpellSig.w3(pos, 2.4), Color("c8b0ff"), 7.0, 5.0, 1.8, 6.0)
	var bell := _float_sprite("bell", 1.15, 2.1)
	bell.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	bell.double_sided = true
	bell.alpha_cut = SpriteBase3D.ALPHA_CUT_DISABLED
	s["bell"] = bell
	return true


## Golem d'os : tous les os du champ de bataille s'envolent et s'empilent ; le crâne tombe en dernier et la terre se brise.
func s_golem_os(ph: String, e: Dictionary) -> bool:
	var s := _raise("golem_os", ph, e, 2.4, 0.7)
	if s.is_empty():
		return ph == "puff"
	var p: Vector2 = s["spots"][0]
	for i in range(30):
		var a := float(i) * 2.4
		var from := p + Vector2(cos(a), sin(a)) * _r(3.6, 5.6)
		var row := i / 5
		var goal := Vector3(p.x, 0.0, -p.y) + Vector3(_r(-0.75, 0.75) * (1.0 - 0.09 * float(row)), 0.2 + 0.32 * float(row), 0.05 * float(i % 3))
		var wait := 0.055 * float(row) + 0.05 * _rng.randf()
		var fly := _r(0.24, 0.32)
		sig.mover(FxArt.sprite("bone", Color("e8e4d8"), i % 2) if i % 4 != 0 else NecroArt.get_tex("skullmark"), SpellSig.w3(from, 0.1), goal, fly, {"scale": _r(1.5, 2.1), "arc": _r(0.6, 2.4), "delay": wait, "linger": maxf(0.02, 0.7 - wait - fly),
			"frames": sig.spin_frames("bone", Color("e8e4d8")) if i % 4 != 0 else [], "spin": 0.05, "trail": [Color("ffffff"), Color("d8c8a8"), Color(0.5, 0.4, 0.5, 0.0)], "trail_n": 8, "trail_size": 0.1})
	var skull := sig.sprite3(FxArt.sprite("great_skull", Color("e8e4d8")), 1.5)
	skull.visible = false
	fx.add_child(skull)
	fx._nodes.append({"kind": "held", "node": skull, "age": 0.0, "dur": 0.9})
	s["skull"] = skull
	Snd.sfx("os_cast", 0.0, 0.7, 0.2)
	return true


## Chevalier de la mort : une épée runique colossale tombe du ciel ; ses runes s'allument, et le chevalier la tire du sol.
func s_gardien_necropole(ph: String, e: Dictionary) -> bool:
	var s := _raise("gardien_necropole", ph, e, 2.4, 0.72)
	if s.is_empty():
		return ph == "puff"
	var p: Vector2 = s["spots"][0]
	var n := _face("sword", p + Vector2(0.0, 0.2), 0.92, 1.5)
	n.scale = Vector3.ONE
	n.position.y = 13.0
	s["sword"] = n
	fx._light(SpellSig.w3(p, 1.6), Color("b04ae0"), 6.0, 6.0, 1.9, 5.0)
	return true


## Légion des morts : une main de titan sort de terre, s'ouvre, et sème huit âmes ; un soldat se lève où chacune tombe.
func s_legion_morts(ph: String, e: Dictionary) -> bool:
	var s := _raise("legion_morts", ph, e, 2.3, 0.72, 0.045)
	if s.is_empty():
		return ph == "puff"
	var pos: Vector2 = e["pos"]
	ground(12, pos + Vector2(0.0, 0.5), Vector2.ONE * 6.6, 2.3, Color("8a4af0"), Color("f0e4ff"), 2.0)
	fx._light(SpellSig.w3(pos, 2.4), Color("b07cff"), 8.0, 7.0, 2.0, 5.0)
	var n := _face("hand0", pos + Vector2(0.0, 0.6), 0.98, 2.3)
	n.scale = Vector3.ONE
	n.position.y = -7.0
	s["hand"] = n
	fx.feel._rumble_left = 0.45
	Snd.sfx("terre_boom", 0.0, 0.55, 0.2)
	return true


## Liche : un grimoire géant s'ouvre au sol, ses pages défilent, ses runes s'envolent en hélice et la foudre verte appelle la liche.
func s_liche(ph: String, e: Dictionary) -> bool:
	var s := _raise("liche", ph, e, 2.5, 0.92)
	if s.is_empty():
		return ph == "puff"
	var p: Vector2 = s["spots"][0]
	s["pos"] = p
	ground(28, p + Vector2(0.0, -0.15), Vector2(6.0, 3.9), 2.5, Color("2fc878"), Color("d8ffe0"))
	fx._light(SpellSig.w3(p, 1.8), Color("6fdc8a"), 7.0, 7.0, 2.2, 7.0)
	var f := fx.feel
	f._dim = 0.9
	f._dim_to = 0.9
	f._dim_left = 1.0
	Snd.sfx("forge_whoosh", -3.0, 0.6, 0.1)
	return true


## Abomination : un cocon de chair cousu crève le sol, enchaîné ; ses coutures lâchent une à une, il se déchire, et la chose en sort.
func s_abomination(ph: String, e: Dictionary) -> bool:
	if ph == "explosion":
		return true
	var s := _raise("abomination", ph, e, 3.0, 1.0)
	if s.is_empty():
		return ph == "puff"
	var p: Vector2 = s["spots"][0]
	s["pos"] = p
	ground(29, p, Vector2.ONE * 6.4, 3.0, Color("c8566e"), Color("ffd040"))
	fx._light(SpellSig.w3(p, 1.8), Color("ff5a7a"), 7.0, 7.0, 2.6, 6.0)
	s["cocoon"] = _face("cocoon0", p, 0.98, 1.9)
	var held: Array = []
	for q: Vector2 in [Vector2(-3.5, -1.0), Vector2(3.5, -1.0), Vector2(-3.3, 1.6), Vector2(3.3, 1.6)]:
		held.append([null, p + q, SpellSig.w3(p + Vector2(signf(q.x) * 1.55, -0.3), 1.9 + 0.8 * signf(q.y))])
	s["chained"] = held
	s["snap"] = 0.96
	fx.feel._shock_cam(0.7, 0.0, 0.7)
	_drops(p, 30, 8.5, [Color(1.5, 0.35, 0.5), Color(0.9, 0.06, 0.16), Color(0.3, 0.24, 0.26)], 0.18)
	_ring_puffs(p, 0.4, 16, "sang", 0.9, 5.5)
	Snd.sfx("sang_boom", 0.0, 0.6, 0.2)
	return true


# ================================================================ Âmes

## Ennemis touchés par une zone à cet instant, morts compris : [unité, endroit].
func _caught(pos: Vector2, r: float, most: int) -> Array:
	var sim := fx.feel.arena.sim
	var l: Array = []
	for u: Unit in sim.deaths + sim.enemies:
		if l.size() < most and u.pos.distance_to(pos) <= r + 0.3 and (u.alive or u in sim.deaths):
			l.append([u, u.pos])
	return l


## Le bout du bâton du lanceur.
func _tip(e: Dictionary) -> Vector3:
	var by := int(e.get("by", 0))
	return fx.feel.arena.staff_tip() if by == 0 else SpellSig.w3(Vector2(fx.feel.arena.sim.casters[by].x, BattleSim.CASTER_Y + 0.3), 1.0)


## Copie fantôme d'un ennemi : son âme a sa silhouette. « left » de 0 à 1 : part encore visible.
func _shade(mm: MultiMesh, n: int, u: Unit, p: Vector3, wide: float, tall: float, c: Color, left: float) -> int:
	var fr := SpriteAtlas.frame(u.sprite)
	var h := SpriteAtlas.height_m(u.sprite) * u.scale
	var uv: Rect2 = fr["uv"]
	mm.set_instance_transform(n, Transform3D(Basis.from_scale(Vector3(h * float(fr["w"]) / float(fr["h"]) * wide, h * tall, 1.0)), p))
	mm.set_instance_color(n, Color(c.r, c.g, c.b, clampf(left, 0.03, 1.0)))
	mm.set_instance_custom_data(n, Color(uv.position.x, uv.position.y, uv.size.x, uv.size.y))
	return n + 1


## Siphon d'âme : des hameçons d'os ferrent les ennemis ; leur âme s'étire, résiste, cède, et la ligne la ramène au héros.
func s_siphon_ame(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	ground(37, pos, Vector2.ONE * float(e["r"]) * 2.7, 1.5, Color("6a4ad0"), Color("e8dcff"))
	fx._light(SpellSig.w3(pos, 1.0), Color("b89aff"), 5.0, 5.0, 1.0, 6.0)
	var souls: Array = []
	for c: Array in _caught(pos, float(e["r"]), 7):
		souls.append({"u": c[0], "from": c[1], "pos": SpellSig.w3(c[1], 0.0), "cut": 0.4 + 0.07 * float(souls.size()), "hook": _float_sprite("hook", 0.62, 1.7), "k": 0.0})
	_start("siphon_ame", e, 1.7, {"souls": souls, "tip": _tip(e)})
	fx.feel._shock_cam(0.3, 0.0, -0.4)
	Snd.sfx("forge_whoosh", -4.0, 1.5, 0.1)
	return true


## Drain d'âme : un sablier géant boit la vie des ennemis grain à grain, se retourne, se brise, et le sable file à la Barrière.
func s_drain_ame(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(30, pos, Vector2.ONE * r * 2.2, 2.3, Color("7a4ae0"), Color("ecdcff"))
	fx._light(SpellSig.w3(pos, 2.0), Color("b07cff"), 7.0, 6.0, 1.9, 5.0)
	var g := _float_sprite("glass0", 1.05, 2.3)
	g.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	g.double_sided = true
	_start("drain_ame", e, 2.3, {"glass": g, "souls": _caught(pos, r, 8)})
	Snd.sfx("ames_cast", -2.0, 0.75, 0.1)
	return true


## Chaîne d'âmes : un chapelet géant de crânes s'abat, tourne comme un fléau, s'embrase grain par grain et se referme.
func s_chaine_ames(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(31, pos, Vector2.ONE * r * 2.3, 2.3, Color("7a3cf0"), Color("e8d8ff"))
	fx._light(SpellSig.w3(pos, 1.8), Color("b07cff"), 8.0, 7.0, 1.9, 6.0)
	var beads: Array = []
	for i in range(18):
		beads.append(_float_sprite("bead", 0.95, 1.6))
	_start("chaine_ames", e, 2.3, {"beads": beads, "at": [], "turn": 0.0})
	sig.line("shock", {"pos": pos, "r": r * 1.2, "dur": 0.4, "color": Color("d8c0ff")})
	_ring_puffs(pos, r * 0.9, 20, "ombre", 0.8, 3.0)
	Snd.sfx("ames_boom", -1.0, 0.7, 0.1)
	Snd.sfx("forge_strike", -5.0, 0.7, 0.1)
	return true


## Âmes damnées : un visage immense se lève au fond de l'arène et hurle ; les damnés jaillissent de sa bouche en torrent.
func s_ames_damnees(ph: String, e: Dictionary) -> bool:
	if ph == "shot":
		var pos: Vector2 = e["pos"]
		var base := pos + Vector2(0.0, 1.8)
		var n := _face("wail0", base, 1.06, 3.1)
		n.scale = Vector3.ONE
		n.position.y = -7.0
		_start("ames_damnees", e, 3.1, {"face": n, "base": base, "next": 0.4, "swirl": []})
		fx._light(SpellSig.w3(pos, 2.6), Color("a89aff"), 9.0, 8.0, 2.8, 8.0)
		fx.feel._rumble_left = 0.6
		Snd.sfx("ames_loop", 0.0, 0.55, 0.2)
		return true
	if ph == "explosion":
		var pos: Vector2 = e["pos"]
		ground(32, pos, Vector2.ONE * float(e["r"]) * 2.1, 2.3, Color("7a68d8"), Color("e4dcff"))
		sig.line("shock", {"pos": pos, "r": float(e["r"]) * 1.1, "dur": 0.55, "color": Color("dccfff")})
		_ring_puffs(pos, 0.6, 26, "ombre", 1.1, 7.0, Color(1.1, 1.1, 1.5))
		_drops(pos, 30, 8.5, [Color(1.8, 1.7, 2.4), Color(1.0, 0.7, 2.1), Color(0.5, 1.9, 1.8)], 0.17)
		return true
	return false


# ================================================================ Fléaux du chaudron

## Contagion : une goutte à tête de mort s'écrase, se divise en deux, quatre, huit ; chacune saute sur un ennemi et crève.
func s_contagion(ph: String, e: Dictionary) -> bool:
	if ph == "shot":
		sig.mover(NecroArt.get_tex("jelly0"), _tip(e), SpellSig.w3(e["to"], 0.5), float(e["dur"]), {"scale": 1.2, "arc": 2.2,
			"trail": [Color("f4ffc0"), Color("a8dc3c"), Color(0.2, 0.4, 0.08, 0.0)], "trail_n": 26, "trail_size": 0.15})
		return true
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(33, pos, Vector2.ONE * r * 2.9, 1.9, Color("8ac83c"), Color("ecffa8"))
	fx._light(SpellSig.w3(pos, 1.0), Color("b4e84a"), 5.0, 5.0, 1.5, 6.0)
	var prey := _caught(pos, r + 0.7, 8)
	var cells: Array = []
	for i in range(8):
		# Trois divisions : le chemin de chaque goutte passe par celles dont elle est née.
		var way: Array[Vector2] = [pos]
		for g in range(1, 3):
			way.append(way[g - 1] + Vector2.from_angle(1.1 * float(g) + PI * float((i >> (3 - g)) & 1)) * r * [0.0, 0.62, 0.46][g])
		way.append(prey[i % prey.size()][1] if i < prey.size() else way[2] + Vector2.from_angle(float(i) * 2.4) * 0.6)
		cells.append({"way": way, "u": prey[i][0] if i < prey.size() else null, "node": _face("jelly0", pos, 1.02, 1.8), "pop": 1.02 + 0.05 * float(i)})
	_start("contagion", e, 1.9, {"cells": cells})
	_drops(pos, 18, 6.0, [Color(1.2, 1.8, 0.4), Color(0.5, 0.9, 0.2), Color(1.9, 2.1, 1.0)], 0.14)
	_ring_puffs(pos, 0.2, 10, "nature", 0.7, 3.8)
	return true


## Peste : un médecin au bec d'os se dresse et balance son encensoir ; les rats sortent des égouts et courent partout.
func s_peste(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(34, pos, Vector2.ONE * r * 2.15, dur, Color("86b02c"), Color("e8ff8a"))
	fx._light(SpellSig.w3(pos, 1.2), Color("a8d83c"), r * 2.4, 4.5, dur, 3.0)
	var doc := _face("doctor", pos + Vector2(-0.3, 0.8), 0.8, dur)
	doc.scale = Vector3.ONE
	doc.position.y = -4.0
	var rats: Array = []
	for i in range(11):
		rats.append({"node": _float_sprite("rat0", 0.92, dur), "pos": pos + Vector2(_r(-0.2, 0.2), _r(-0.2, 0.2)), "goal": pos + Vector2.from_angle(float(i) * 2.4) * r * 0.9, "v": _r(2.4, 3.9), "delay": 0.05 * float(i)})
	_start("peste", e, dur, {"doc": doc, "censer": _float_sprite("censer", 0.95, dur), "rats": rats, "toll": 0, "hand": SpellSig.w3(pos, 1.6), "bowl": SpellSig.w3(pos, 0.8)})
	_ring_puffs(pos, 0.4, 14, "nature", 0.8, 4.0, Color(0.9, 0.95, 0.6))
	return true


## Pestilence : un criquet géant à tête de mort bondit de proie en proie, mord, et marque chacune.
func s_pestilence(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = e["pts"]
	e["pos"] = pts[1]
	var bug := _float_sprite("locust0", 0.82, 0.13 * float(pts.size() - 1) + 0.75)
	_start("pestilence", e, 0.13 * float(pts.size() - 1) + 1.9, {"pts": pts, "bug": bug, "hop": 0, "mark_at": 0.0, "marked": true, "marks": []})
	Snd.sfx("betes_cast", -3.0, 1.3, 0.1)
	return true


## Pandémie : un virus couronné surgit ; l'infection court d'ennemi en ennemi, tout le réseau bat, puis tout éclate.
func s_pandemie(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = e["pts"]
	var pos: Vector2 = pts[1]
	e["pos"] = pos
	ground(36, pos, Vector2.ONE * 6.8, 2.5, Color("e02a50"), Color("d8ff5a"))
	fx._light(SpellSig.w3(pos, 2.0), Color("ff5a7a"), 9.0, 7.0, 2.1, 8.0)
	var nodes: Array = []
	for i in range(1, pts.size()):
		nodes.append({"u": _nearest(pts[i]), "pos": pts[i], "node": _float_sprite("germ0", 1.15, 1.9), "at": 0.1 + 0.06 * float(i)})
	_start("pandemie", e, 2.5, {"big": _float_sprite("virus0", 0.98, 1.9), "nodes": nodes, "beat": 0.0})
	fx.feel._shock_cam(0.6, 0.0, 0.6)
	_ring_puffs(pos, 0.4, 18, "nature", 0.9, 5.0)
	_drops(pos, 22, 7.0, [Color(1.8, 0.4, 0.7), Color(1.3, 1.9, 0.4), Color(0.4, 0.3, 0.3)], 0.16)
	Snd.sfx("poison_boom", 0.0, 0.6, 0.1)
	return true


## L'ennemi (vivant, ou mort à l'instant) qui se trouvait là.
func _nearest(p: Vector2) -> Unit:
	var best: Unit = null
	for c: Array in _caught(p, 0.2, 9):
		if best == null or p.distance_to(c[1]) < p.distance_to(best.pos):
			best = c[0]
	return best


# ================================================================ mise à jour

## Images et décor de sol des sorts équipés, prêts avant le premier lancer (sinon un à-coup sur téléphone).
func _prepare() -> void:
	var any := false
	for c in fx.feel.arena.sim.casters:
		for id in c.spells:
			if has_method("s_" + str(id)):
				any = true
				for art: String in ART.get(str(id), []):
					NecroArt.get_tex(art)
	if any:
		ground(4, Vector2(4.5, 8.0), Vector2.ONE * 0.02, 0.2, Color.BLACK, Color.BLACK)


func update(delta: float) -> void:
	if not _ready:
		_ready = true
		_prepare()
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


func _u_cimetiere(s: Dictionary, t: float, delta: float) -> void:
	_props(s, t, delta)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var left := float(s["dur"]) - t
	var moon := _held(s["moon"])
	if moon != null:
		var up := (1.0 - exp(-4.5 * t)) * clampf(left / 0.5, 0.0, 1.0)
		moon.visible = true
		moon.position = SpellSig.w3(pos + Vector2(0.15, r * 1.15), lerpf(-1.6, 2.5, up))
		_see_through(moon, pos + Vector2(0.0, r * 1.15), delta)
	var crows: Array = s["crows"]
	for i in range(crows.size()):
		var c := _held(crows[i])
		if c == null:
			continue
		# Ils jaillissent de l'arbre, tournent au-dessus, puis s'enfuient quand l'enclos s'enfonce.
		var k := clampf((t - 0.4 - 0.08 * float(i)) / 0.6, 0.0, 1.0)
		c.visible = k > 0.0
		var sp := (1.5 + 0.35 * float(i % 3)) * (1.0 if i % 2 == 0 else -1.0)
		var a := float(i) * 1.7 + t * sp
		var away := maxf(0.0, 0.8 - left) * 6.0
		var rr := (0.35 + 0.5 * k) * r * (0.75 + 0.12 * float(i % 4)) + away
		c.position = SpellSig.w3(pos + Vector2(0.0, r * 0.4) + Vector2(cos(a), sin(a) * 0.6) * rr, 2.1 + 0.35 * float(i % 3) + 0.25 * sin(t * 2.3 + float(i)) + away * 0.6)
		c.flip_h = -sin(a) * sp < 0.0
		c.texture = NecroArt.get_tex("crow1" if fmod(t * 5.0 + float(i) * 0.37, 1.0) < 0.5 else "crow0")
	if t > float(s["next"]) and left > 0.6:
		s["next"] = t + 0.16
		fx.feel._haze(pos, r * 0.9, Color("b8b0d8"), "physique")


func _b_cimetiere(s: Dictionary, at: Vector2) -> void:
	var best: Dictionary = {}
	for p: Dictionary in s["props"]:
		if (p["node"] != null) and (best.is_empty() or (p["pos"] as Vector2).distance_to(at) < (best["pos"] as Vector2).distance_to(at)):
			best = p
	best["shake"] = 1.0
	_drops(at, 12, 5.0, [Color(0.24, 0.2, 0.24), Color(0.38, 0.32, 0.34), Color(0.9, 0.6, 1.8)], 0.14)
	_ring_puffs(at, 0.15, 6, "physique", 0.5, 2.2, Color(0.6, 0.54, 0.62))


func _u_necropole(s: Dictionary, t: float, delta: float) -> void:
	_props(s, t, delta)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var left := float(s["dur"]) - t
	var f := fx.feel
	if not s.has("opened") and t > 0.95:
		s["opened"] = true
		s["gate"] = 1.0
		f._shock_cam(0.4, 0.0, 0.3)
		Snd.sfx("morts_boom", -4.0, 0.7, 0.2)
	s["gate"] = maxf(0.0, float(s["gate"]) - delta * 0.9)
	var crypt := _held(s["crypt"])
	if crypt != null and t > 0.9:
		crypt.texture = NecroArt.get_tex("crypt1" if float(s["gate"]) > 0.0 else "crypt0")
		_see_through(crypt, pos + Vector2(0.0, r * 0.5), delta)
	if left < 0.5:
		return
	s["acc"] = float(s["acc"]) + delta * 26.0
	while float(s["acc"]) >= 1.0:
		s["acc"] = float(s["acc"]) - 1.0
		# Flammes violettes à la pointe des obélisques.
		var i := _rng.randi() % 4
		if t > 0.7 + 0.12 * float(i):
			var q: Vector2 = (s["tips"] as Array)[i]
			f._puff(q + Vector2(_r(-0.08, 0.08), 0.0), 2.65, Vector3(_r(-0.2, 0.2), _r(1.0, 2.4), 0.0), _r(0.28, 0.5), 0.42, 0.0, 0.1, "ombre", Color(1.5, 1.2, 1.7))
		if float(s["gate"]) > 0.25:
			# Le souffle de la porte ouverte.
			f._spark(pos + Vector2(_r(-0.35, 0.35), r * 0.45), _r(0.4, 1.5), Vector3(_r(-0.7, 0.7), _r(0.0, 0.8), _r(1.6, 3.6)), Color(1.7, 1.1, 2.4), _r(0.07, 0.13), 0.6, 0.0, 0.8)


func _b_necropole(s: Dictionary, at: Vector2) -> void:
	# L'âme sort par la porte et file jusqu'au lieu où l'archer se lève.
	s["gate"] = maxf(float(s["gate"]), 0.7)
	var door := (s["pos"] as Vector2) + Vector2(0.0, float(s["r"]) * 0.45)
	for j in range(12):
		var k := float(j) / 11.0
		fx.feel._spark(door.lerp(at, k), 0.7 + sin(k * PI) * 0.8 - 0.4 * k, Vector3.ZERO, Color(1.8, 1.1, 2.5) if j % 3 != 0 else Color(2.3, 2.1, 2.5), 0.24 - 0.1 * k, 0.34, 0.0, 0.0, 0.22 * k)
	_ring_puffs(at, 0.15, 6, "ombre", 0.5, 2.4)


func _u_royaume_morts(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var left := float(s["dur"]) - t
	var f := fx.feel
	var boat := _held(s["boat"])
	if boat != null and t > 0.55:
		var k := clampf((t - 0.55) / 0.5, 0.0, 1.0) * clampf(left / 0.5, 0.0, 1.0)
		var a := 2.7 - (t - 0.55) * 0.62
		var q := pos + Vector2(cos(a), sin(a)) * r * 0.77
		boat.visible = true
		boat.position = SpellSig.w3(q, -1.6 * (1.0 - k) + 0.07 * sin(t * 3.1))
		boat.flip_h = sin(a) < 0.0
		boat.scale = Vector3.ONE * (0.6 + 0.4 * k) * lerpf(0.75, 1.0, 0.5 + 0.5 * sin(a)) # plus petite devant : elle cache moins le combat
		s["acc"] = float(s["acc"]) + delta * 30.0
		while float(s["acc"]) >= 1.0:
			# Sillage et lueur de la lanterne.
			s["acc"] = float(s["acc"]) - 1.0
			var back := Vector2(-sin(a), cos(a))
			if _rng.randf() < 0.65:
				f._spark(q + back * _r(0.2, 1.3) + Vector2(0.0, -0.2), 0.08, Vector3(_r(-0.7, 0.7), _r(0.4, 1.6), _r(-0.3, 0.6)), Color(0.9, 2.0, 1.8), _r(0.06, 0.12), 0.5, -4.0, 0.5)
			else:
				f._spark(q + Vector2(-0.9 if boat.flip_h else 0.9, 0.0), 1.5, Vector3(_r(-0.3, 0.3), _r(0.2, 1.0), 0.0), Color(0.6, 2.1, 1.8), _r(0.05, 0.1), 0.7, 0.0, 0.4)
	if t > float(s["next"]) and left > 1.0:
		s["next"] = t + _r(0.28, 0.5)
		var a0 := _rng.randf() * TAU
		_soul(pos + Vector2(cos(a0), sin(a0)) * r * 0.77, pos + Vector2(cos(a0 + 0.8), sin(a0 + 0.8)) * r * 0.77, 1.7, 0.75)


## Une âme bondit hors du fleuve et retombe.
func _soul(a: Vector2, b: Vector2, arc: float, fly: float) -> void:
	sig.mover(FxArt.sprite("ghost", Color("7af0dc")), SpellSig.w3(a, 0.2), SpellSig.w3(b, 0.2), fly, {"scale": 1.25, "arc": arc,
		"trail": [Color("e8fff8"), Color("5af0d8"), Color(0.1, 0.4, 0.5, 0.0)], "trail_n": 14, "trail_size": 0.1})
	_drops(a, 5, 3.6, [Color(0.9, 2.0, 1.8), Color(0.3, 1.2, 1.2)], 0.1)


func _b_royaume_morts(s: Dictionary, at: Vector2) -> void:
	var d := (at - (s["pos"] as Vector2)).normalized()
	_soul((s["pos"] as Vector2) + (d if d != Vector2.ZERO else Vector2.RIGHT) * float(s["r"]) * 0.77, at, 1.4, 0.35)
	_ring_puffs(at, 0.15, 6, "givre", 0.5, 2.4, Color(0.6, 1.0, 0.85))


func _u_jour_des_morts(s: Dictionary, t: float, delta: float) -> void:
	_props(s, t, delta)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var left := float(s["dur"]) - t
	var f := fx.feel
	# Tout danse sur le même temps (deux par seconde).
	var beat := absf(sin(t * TAU))
	var skull := _held((s["skull"] as Dictionary)["node"])
	if skull != null and t > 0.7 and left > 0.4:
		skull.scale = Vector3(1.0 + 0.05 * beat, 1.06 - 0.1 * beat, 1.0)
		_see_through(skull, pos + Vector2(0.0, r * 0.42), delta)
	var dancers: Array = s["dancers"]
	for i in range(dancers.size()):
		var n := _held(dancers[i])
		if n == null:
			continue
		var k := clampf((t - 0.45 - 0.07 * float(i)) / 0.25, 0.0, 1.0) * clampf(left / 0.3, 0.0, 1.0)
		var a := TAU * float(i) / float(dancers.size()) + t * 0.75
		n.visible = k > 0.0
		n.scale = Vector3(1.0, maxf(0.01, k), 1.0)
		n.position = SpellSig.w3(pos + Vector2(cos(a), sin(a)) * r * 0.8, 0.34 * absf(sin(t * TAU + float(i % 2) * PI * 0.5)))
		n.texture = NecroArt.get_tex("dancer%d" % (int(t * 4.0 + float(i)) % 2))
		n.flip_h = int(t * 2.0) % 2 == 0
	if left < 0.5:
		return
	s["acc"] = float(s["acc"]) + delta * 24.0
	while float(s["acc"]) >= 1.0:
		# Pluie de pétales de souci.
		s["acc"] = float(s["acc"]) - 1.0
		f._spark(pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()), _r(2.6, 4.2), Vector3(_r(-0.9, 0.9), _r(-2.2, -1.2), 0.0), [Color(1.7, 0.85, 0.15), Color(1.8, 1.3, 0.3), Color(1.7, 0.45, 0.95)][_rng.randi() % 3], _r(0.09, 0.15), 1.5, 0.0, 0.0)
	if t > float(s["next"]):
		s["next"] = t + _r(0.9, 1.4)
		_firework(pos + Vector2(_r(-0.8, 0.8), _r(-0.1, 0.7)) * r, _r(3.4, 5.0), _rng.randi() % 3, 0.2)


func _b_jour_des_morts(s: Dictionary, at: Vector2) -> void:
	_firework(at, 2.6, _rng.randi() % 3, 0.1)
	_ring_puffs(at, 0.2, 9, "feu", 0.6, 3.4)
	fx.feel._shock_cam(0.25, 0.0, 0.2)


func _u_malediction_mort(s: Dictionary, t: float, _delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var f := fx.feel
	var reaper := _held(s["reaper"])
	if reaper != null:
		var up := 1.0 - exp(-t * 26.0)
		var out := clampf((1.7 - t) / 0.4, 0.0, 1.0)
		reaper.scale = Vector3((0.75 + 0.25 * up) * (0.6 + 0.4 * out), maxf(0.02, up * out), 1.0)
		reaper.position = SpellSig.w3(pos + Vector2(0.35 * sin(minf(t, 0.4) * 7.0), r * 0.42), 0.25 + 0.08 * sin(t * 3.0) + 1.2 * (1.0 - out))
	var blade := _held(s["blade"])
	var sweep := smoothstep(0.02, 0.26, t)
	if blade != null:
		# La faux rase le sol, manche au centre, d'un seul grand geste.
		var a := 0.6 - 4.3 * sweep - 0.12 * minf(1.0, maxf(0.0, t - 0.26) * 5.0)
		var x := Vector3(cos(a), 0.0, -sin(a))
		var y := Vector3(sin(a), 0.0, cos(a)) * -1.0
		blade.global_transform = Transform3D(Basis(x, -y, x.cross(-y)), SpellSig.w3(pos, 0.75))
		blade.modulate = Color(1.0, 1.0, 1.0, 1.0)
		blade.scale = Vector3.ONE * clampf((1.25 - t) / 0.2, 0.01, 1.0)
		if sweep > 0.02 and sweep < 1.0:
			for j in range(5):
				var q := pos + Vector2(cos(a + 0.09 * float(j)), sin(a + 0.09 * float(j))) * r * _r(0.6, 1.0)
				f._spark(q, _r(0.2, 0.9), Vector3(sin(a) * 6.0, _r(0.5, 4.0), cos(a) * 6.0) * _r(0.4, 1.1), [Color(2.2, 2.1, 2.4), Color(1.2, 0.7, 2.2)][j % 2], _r(0.07, 0.16), _r(0.3, 0.6), -7.0, 1.2)
	if t > 0.26 and not s.has("cut"):
		s["cut"] = true
		f._shock_cam(0.7, -0.6, 0.8)
		_jolt(pos, r, 1.1)
		_ring_puffs(pos, r * 0.85, 22, "ombre", 0.8, 3.0)
		Snd.sfx("malefice_boom", -2.0, 0.7, 0.2)
	if t > 1.35 and not s.has("gone"):
		s["gone"] = true
		for i in range(16):
			f._puff(pos + Vector2(_r(-1.4, 1.4), r * 0.42), _r(0.3, 3.4), Vector3(_r(-0.8, 0.8), _r(1.0, 3.0), 0.0), _r(0.6, 1.1), _r(0.5, 0.8), 0.18 * _rng.randf(), 0.1, "ombre")


func _u_malediction_eternelle(s: Dictionary, t: float, delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var f := fx.feel
	var tight := smoothstep(2.25, 3.0, t)
	var ring := r * 0.8 * lerpf(1.0, 0.3, tight)
	var head := PI * 0.5 - TAU * smoothstep(0.0, 0.4, t) - maxf(0.0, t - 0.4) * 1.5 - pow(maxf(0.0, t - 0.4), 2.0) * 0.9
	s["acc"] = float(s["acc"]) + delta * (150.0 if t < 0.4 else 45.0 + 60.0 * tight)
	while float(s["acc"]) >= 1.0:
		# Le serpent laboure la terre gelée.
		s["acc"] = float(s["acc"]) - 1.0
		var a := head + _rng.randf() * (0.35 if t < 0.4 else TAU)
		var d := Vector2(cos(a), sin(a))
		f._spark(pos + d * ring * _r(0.9, 1.12), 0.15, Vector3(sin(a) * 2.6, _r(1.0, 4.2), cos(a) * 2.6) + Vector3(d.x, 0.0, -d.y) * _r(0.0, 1.6), [Color(1.3, 1.8, 2.3), Color(1.1, 0.7, 2.0), Color(1.4, 1.35, 1.2)][_rng.randi() % 3], _r(0.06, 0.14), _r(0.35, 0.7), -9.0, 0.6)
	if t > 0.4 and not s.has("bite"):
		s["bite"] = true
		f._shock_cam(0.6, 0.0, 0.6)
		_jolt(pos, r, 0.8)
		_ring_puffs(pos + Vector2(0.0, ring), 0.2, 12, "givre", 0.8, 4.0, Color(0.85, 0.8, 1.2))
		Snd.sfx("malefice_hit", 0.0, 0.7, 0.15)
	if t > 3.02 and not s.has("shut"):
		s["shut"] = true
		f._shock_cam(0.85, 0.0, 0.9)
		f._boost = maxf(f._boost, 0.8)
		f._gust(pos, 0.9)
		_jolt(pos, r, 1.0)
		sig.line("shock", {"pos": pos, "r": r * 1.1, "dur": 0.5, "color": Color("b8e8ff")})
		_ring_puffs(pos, 0.4, 24, "givre", 1.1, 9.0, Color(0.85, 0.8, 1.25))
		_drops(pos, 44, 8.5, [Color(1.4, 1.9, 2.4), Color(1.7, 1.65, 1.5), Color(1.1, 0.7, 2.0)], 0.17)
		Snd.sfx("malefice_boom", 0.0, 0.6, 0.2)


func _u_condamnation(s: Dictionary, t: float, _delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var f := fx.feel
	var out := clampf((1.7 - t) / 0.25, 0.0, 1.0)
	for i in range(2):
		var n := _held((s["posts"] as Array)[i])
		if n != null:
			n.scale = Vector3(1.0, maxf(0.01, (1.0 - exp(-t * 30.0)) * out), 1.0)
			n.position = SpellSig.w3(pos + Vector2((-1.0 if i == 0 else 1.0) * 2.95, 0.05), 0.0) + Vector3(sin(t * 80.0) * 0.08 * maxf(0.0, 1.0 - absf(t - 0.25) * 5.0), 0.0, 0.0)
	var blade := _held(s["blade"])
	if blade != null:
		var fall := clampf((t - 0.09) / 0.1, 0.0, 1.0)
		var y := lerpf(5.2, 0.0, fall * fall) + 0.16 * maxf(0.0, sin((t - 0.19) * 26.0)) * exp(-maxf(0.0, t - 0.19) * 9.0) * float(fall >= 1.0)
		blade.position = SpellSig.w3(pos, y - 0.25 * float(fall >= 1.0) - 3.0 * (1.0 - out))
		blade.scale = Vector3(1.0, 1.0 + 0.5 * fall * float(fall < 1.0), 1.0)
	if t > 0.19 and not s.has("cut"):
		s["cut"] = true
		f._shock_cam(1.0, 0.0, 1.0)
		f._rumble_left = 0.6
		f._boost = 1.0
		f._flash_next = 0.28 * f._veil(Color("ff4a5a"))
		f.flash_col = Color("ff9aa0")
		f._gust(pos, 1.0)
		_jolt(pos, r, 1.2)
		for i in range(30):
			# La poussière et le sang noir giclent tout le long de l'entaille.
			var x := lerpf(-r * 0.95, r * 0.95, float(i) / 29.0)
			var sd := -1.0 if i % 2 == 0 else 1.0
			f._puff(pos + Vector2(x, 0.0), 0.05, Vector3(_r(-0.6, 0.6), _r(0.8, 4.0), sd * _r(1.8, 5.5)), _r(0.6, 1.15), _r(0.45, 0.8), 0.0, 0.0, "sang" if i % 3 == 0 else "physique", Color.WHITE if i % 3 == 0 else Color(0.6, 0.5, 0.56))
			f._spark(pos + Vector2(x, 0.0), 0.2, Vector3(_r(-1.5, 1.5), _r(3.0, 9.0), sd * _r(0.5, 3.0)), [Color(2.2, 1.9, 1.7), Color(1.9, 0.3, 0.35)][i % 2], _r(0.07, 0.15), _r(0.5, 0.9), -14.0, 0.3)
		Snd.sfx("terre_boom", 2.0, 0.5, 0.2)
		Snd.sfx("justice_boom", -2.0, 0.6, 0.2)
	if t > 1.45 and not s.has("gone"):
		s["gone"] = true
		for i in range(18):
			f._puff(pos + Vector2(_r(-3.0, 3.0), 0.0), _r(0.2, 3.6), Vector3(_r(-0.8, 0.8), _r(0.4, 2.2), 0.0), _r(0.6, 1.1), _r(0.5, 0.8), 0.15 * _rng.randf(), 0.1, "ombre", Color(1.1, 0.75, 0.9))


func _u_lances_os(s: Dictionary, t: float, _delta: float) -> void:
	var all: Array = s["lances"]
	var f := fx.feel
	for i in range(all.size()):
		var l: Dictionary = all[i]
		var n := _held(l["node"])
		if n == null or l.has("gone"):
			continue
		var hit := float(l["hit"])
		var p: Vector2 = l["pos"]
		if hit < 0.0:
			var k := clampf((t - float(l["born"])) / float(l["fall"]), 0.0, 1.0)
			n.position = SpellSig.w3(p, 12.0 * (1.0 - k * k))
			n.scale = Vector3(0.9, 1.25, 1.0)
			f._spark(p + Vector2(_r(-0.1, 0.1), 0.0), n.position.y + _r(1.0, 4.0), Vector3.ZERO, Color(1.7, 1.4, 2.3), _r(0.08, 0.16), 0.2, 0.0, 0.0)
			continue
		# Plantée : elle vibre comme une corde.
		var q := t - hit
		n.position = SpellSig.w3(p, -0.42) + Vector3(0.1 * sin(q * 75.0) * exp(-q * 6.0), 0.0, 0.0)
		n.scale = Vector3(1.0, 1.0 + 0.16 * cos(q * 45.0) * exp(-q * 9.0), 1.0)
		if t > 2.15 + 0.07 * float(i):
			l["gone"] = true
			n.visible = false
			for j in range(16):
				f._spark(p + Vector2(_r(-0.15, 0.15), 0.0), 0.25 * float(j), Vector3(_r(-3.0, 3.0), _r(0.5, 4.5), _r(-2.0, 2.0)), [Color(1.5, 1.42, 1.2), Color(1.1, 1.0, 0.85), Color(1.4, 0.9, 2.2)][j % 3], _r(0.1, 0.2), _r(0.5, 0.9), -13.0, 0.4)
			_jolt(p, 1.2, 0.8)
			Snd.sfx("os_hit", -6.0, 1.0 + 0.1 * float(i), 0.04)
	if all.size() >= 5 and all.all(func(l: Dictionary) -> bool: return float(l["hit"]) >= 0.0) and not s.has("star"):
		# Les cinq sont là : le pentacle s'allume.
		s["star"] = t
		s["tips"] = range(5).map(func(i: int) -> Vector2: return (s["pos"] as Vector2) + Vector2.from_angle(-PI * 0.9 + TAU * float(i) / 5.0) * 2.7)
		all.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return ((a["pos"] as Vector2) - (s["pos"] as Vector2)).angle() < ((b["pos"] as Vector2) - (s["pos"] as Vector2)).angle())
		f._shock_cam(0.55, 0.0, 0.5)
		f._boost = maxf(f._boost, 0.6)
		_jolt(s["pos"], 2.6, 0.9)
		Snd.sfx("ames_boom", -4.0, 1.2, 0.15)


func _u_pluie_os(s: Dictionary, t: float, delta: float) -> void:
	var n := _held(s["fly"])
	if n == null:
		return
	var pos: Vector2 = s["pos"]
	var k := t / 1.9
	# Il ralentit au-dessus de sa cible, puis repart d'un coup d'aile.
	var x := pos.x + (k - 0.42) * 15.0 - 1.6 * sin((k - 0.42) * TAU) * float(k < 0.92 and k > -0.08)
	var beat := t * 2.5
	var at := Vector2(x, pos.y + 1.6 + 1.4 * k)
	n.visible = true
	n.texture = NecroArt.get_tex("wyrm%d" % [0, 1, 2, 1][int(beat * 4.0) % 4])
	n.position = SpellSig.w3(at, 4.3 + 0.35 * sin(beat * TAU) + 1.6 * maxf(0.0, k - 0.6))
	s["mouth"] = n.position + fx.feel.arena.cam.global_transform.basis.x * 2.7 + Vector3(0.0, 0.7, 0.0)
	if is_instance_valid(s["shade"]):
		(s["shade"] as Node3D).position = SpellSig.w3(at + Vector2(0.0, -0.6), 0.05)
	s["acc"] = float(s["acc"]) + delta * 40.0
	while float(s["acc"]) >= 1.0:
		s["acc"] = float(s["acc"]) - 1.0
		fx.feel._spark(at + Vector2(_r(-2.6, 1.6), 0.0), n.position.y + _r(-0.6, 0.4), Vector3(_r(-2.0, 0.0), _r(-1.5, 0.2), 0.0), [Color(1.3, 0.8, 2.2), Color(1.3, 1.25, 1.05)][_rng.randi() % 2], _r(0.06, 0.13), 0.55, -3.0, 0.4)
	if _once(s, "wind", 0.7):
		fx.feel._gust(pos, 0.9)
		fx.feel._shock_cam(0.45, 0.0, 0.4)


func _u_ossuaire_infini(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var n := _held(s["pile"])
	s["h"] = move_toward(float(s["h"]), float(s["goal"]), delta * 1.6)
	var fall := smoothstep(2.12, 2.5, t)
	if n != null:
		var h := float(s["h"])
		# Elle sort de terre par le sommet, secouée par chaque volée.
		n.scale = Vector3((0.8 + 0.2 * h) * (1.0 + 0.55 * fall), 1.0 - 0.4 * fall, 1.0)
		n.position = SpellSig.w3(pos + Vector2(0.0, 0.7), -4.2 * (1.0 - h * (1.0 - fall))) + Vector3(0.05 * sin(t * 63.0), 0.0, 0.0)
		_see_through(n, pos + Vector2(0.0, 0.7), delta)
	if _once(s, "slide", 2.12):
		# La montagne s'écroule : crânes et fémurs dévalent jusqu'au Nexus.
		f._shock_cam(1.0, 0.0, 1.0)
		f._rumble_left = 0.8
		f._boost = 1.0
		f._gust(pos, 1.0)
		f._flash_next = 0.22 * f._veil(Color("d8b8ff"))
		f.flash_col = Color("e8d8ff")
		_jolt(pos, 4.2, 1.1)
		_ring_puffs(pos, 1.2, 26, "physique", 1.3, 7.0, Color(0.9, 0.82, 0.86))
		_drops(pos, 34, 10.0, [Color(1.5, 1.42, 1.2), Color(1.0, 0.92, 0.8), Color(1.4, 0.8, 2.2)], 0.2)
		for i in range(18):
			var to := Vector2(_r(2.4, 6.6), _r(14.6, 15.4)) if i < 11 else pos + Vector2.from_angle(_rng.randf() * TAU) * _r(3.0, 4.6)
			sig.mover(NecroArt.get_tex("skullmark"), SpellSig.w3(pos + Vector2(_r(-1.4, 1.4), 0.8), _r(0.8, 3.2)), SpellSig.w3(to, 0.6), _r(0.4, 0.75), {"scale": _r(1.8, 3.0), "arc": _r(1.2, 3.4), "trail": [Color("ffffff"), Color("b890ff"), Color(0.3, 0.1, 0.6, 0.0)], "trail_n": 10, "trail_size": 0.12})
		Snd.sfx("avalanche", 0.0, 0.9, 0.2)
		Snd.sfx("os_boom", 0.0, 0.6, 0.2)


func _u_colonne_vertebrale(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var bones: Array = s["bones"]
	var end := 1.75
	for i in range(bones.size()):
		var b: Array = bones[i]
		var q: Vector2 = b[1]
		var k := t - 0.02 * float(i)
		var n := _held(b[0])
		if n == null or k < 0.0:
			continue
		if b.size() == 3:
			b.append(true)
			_drops(q, 7, 6.5, [Color(0.3, 0.26, 0.3), Color(1.4, 1.32, 1.1), Color(0.42, 0.36, 0.38)], 0.16)
		# Elle jaillit plus haut qu'il ne faut, ondule, puis retombe à la suite des autres.
		var out := clampf((t - end - 0.022 * float(i)) / 0.22, 0.0, 1.0)
		var up := (1.0 - exp(-k * 16.0) * cos(k * 22.0)) * (1.0 - out)
		var sway := 0.14 * sin(t * 7.0 - float(i) * 0.75) * (1.0 - out)
		var h := 0.55 + 0.32 * sin(float(i) * 0.75 - t * 5.0)
		n.position = SpellSig.w3(q + Vector2(sway, 0.0), (h + 1.3 * exp(-k * 9.0)) * (1.0 - out))
		n.scale = Vector3(1.0, maxf(0.01, up), 1.0)
		var rib := _held(b[2])
		if rib != null:
			var shut := k > 0.34
			rib.texture = NecroArt.get_tex("ribs_shut" if shut else "ribs_open")
			rib.position = n.position - Vector3(0.0, 0.2, 0.0)
			var snap := 1.0 + 0.3 * exp(-(k - 0.34) * 14.0) if shut else 1.15
			rib.scale = Vector3(snap, maxf(0.01, up * (2.0 - snap)), 1.0)
		if out > 0.0 and b.size() == 4:
			b.append(true)
			_drops(q, 6, 5.0, [Color(1.4, 1.32, 1.1), Color(1.0, 0.92, 0.8)], 0.16)
			f._puff(q, 0.1, Vector3(_r(-1.4, 1.4), _r(0.3, 1.6), 0.0), _r(0.6, 1.0), 0.5, 0.0, 0.0, "physique", Color(0.85, 0.78, 0.82))
	if _once(s, "cage", 0.5):
		f._shock_cam(0.6, 0.0, 0.5)
		Snd.sfx("forge_strike", -2.0, 0.5, 0.1)
	var skull := _held(s["skull"])
	if skull != null:
		var out := clampf((t - end) / 0.25, 0.0, 1.0)
		var roar := smoothstep(0.16, 0.26, t) * (1.0 - smoothstep(0.85, 1.05, t))
		var up := (1.0 - exp(-t * 14.0) * cos(t * 18.0)) * (1.0 - out)
		skull.position = SpellSig.w3(pos, 0.25 * roar) + Vector3(0.06 * roar * sin(t * 85.0), 0.0, 0.0)
		skull.scale = Vector3(1.0 + 0.1 * roar, maxf(0.01, up * (1.0 + 0.12 * roar)), 1.0)
		_see_through(skull, pos, _delta)
		if roar > 0.4 and _rng.randf() < 0.8:
			f._spark(pos + Vector2(_r(-0.4, 0.4), 0.0), _r(0.5, 1.1), Vector3(_r(-3.5, 3.5), _r(0.0, 2.5), _r(1.0, 4.0)), Color(1.5, 0.95, 2.3), _r(0.08, 0.16), 0.5, 0.0, 0.8)
	if _once(s, "roar", 0.2):
		sig.line("shock", {"pos": pos, "r": 2.8, "dur": 0.45, "color": Color("d8b8ff")})
		_ring_puffs(pos, 0.5, 14, "ombre", 0.8, 4.4)
		Snd.sfx("roar_dragon", 0.0, 0.7, 0.2)


func _u_recolte_ames(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var got := 0
	var last := 0.5
	for d: float in s["due"]:
		last = maxf(last, d)
		if t >= d:
			got += 1
	if got > int(s["got"]):
		s["got"] = got
		s["pulse"] = t
		_drops(pos + Vector2(0.0, -0.1), 4, 4.5, [Color(0.7, 2.1, 1.9), Color(1.5, 1.0, 2.4)], 0.12)
		Snd.sfx("ames_hit", -9.0, 0.9 + 0.06 * float(got), 0.04)
	var lamp := _held(s["lamp"])
	var full := clampf(float(got) / maxf(1.0, float((s["due"] as Array).size())), 0.0, 1.0)
	var away := maxf(0.0, t - last - 0.42)
	if lamp != null:
		var up := 1.0 - exp(-t * 13.0) * cos(t * 17.0)
		var hop := 0.22 * exp(-(t - float(s.get("pulse", -9.0))) * 12.0)
		lamp.position = SpellSig.w3(pos, 0.4 + 0.1 * sin(t * 4.0) + 16.0 * away * away) + Vector3(0.05 * full * sin(t * 90.0) * float(away <= 0.0), 0.0, 0.0)
		lamp.scale = Vector3(1.0 + hop + 0.12 * full, maxf(0.01, up * (1.0 + hop * 0.6 + 0.12 * full)), 1.0)
		var glow := 1.0 + 0.7 * full + hop * 2.0
		lamp.modulate = Color(glow, glow, glow)
		if away > 0.0:
			f._spark(pos + Vector2(_r(-0.5, 0.5), 0.0), lamp.position.y + _r(-0.3, 0.6), Vector3(_r(-0.5, 0.5), _r(-1.0, 0.6), 0.0), [Color(0.7, 2.1, 1.9), Color(1.6, 1.1, 2.4)][_rng.randi() % 2], _r(0.09, 0.2), 0.7, 0.0, 0.5)
	if _once(s, "burst", last + 0.16):
		f._shock_cam(0.6, 0.0, 0.6)
		f._boost = maxf(f._boost, 0.7)
		f._gust(pos, 0.7)
		_jolt(pos, float(s["r"]) + 0.6, 0.9)
		sig.line("shock", {"pos": pos, "r": float(s["r"]) * 1.1, "dur": 0.5, "color": Color("a8fff0")})
		_ring_puffs(pos, 0.3, 20, "ombre", 0.95, 6.5, Color(0.75, 1.35, 1.4))
		_drops(pos, 26, 7.5, [Color(0.7, 2.1, 1.9), Color(1.5, 1.0, 2.4), Color(2.0, 2.0, 2.2)], 0.14)
		Snd.sfx("ames_boom", 0.0, 0.8, 0.2)


func _u_moisson_sanglante(s: Dictionary, t: float, delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var heart := _held(s["heart"])
	s["pump"] = maxf(0.0, float(s["pump"]) - delta * 5.5)
	var beats: Array = s["beats"]
	if not beats.is_empty() and t >= float(beats[0]):
		beats.pop_front()
		s["pump"] = 1.0
		var force := 0.25 + 0.4 * t / 1.5
		f._shock_cam(force, 0.0, 0.3 * force)
		f._boost = maxf(f._boost, 0.4)
		_jolt(pos, float(s["r"]), 0.3 + 0.3 * force)
		sig.line("shock", {"pos": pos, "r": float(s["r"]) * (0.5 + 0.4 * t), "dur": 0.4, "color": Color("ff4a5a")})
		for i in range(8):
			f._spark(pos + Vector2(_r(-0.5, 0.5), 0.0), _r(1.6, 3.4), Vector3(_r(-3.0, 3.0), _r(1.0, 4.0), _r(0.0, 1.5)), Color(1.5, 0.16, 0.24), _r(0.09, 0.17), 0.6, -11.0, 0.3)
		Snd.sfx("sang_hit", -3.0, 0.45, 0.05)
	if heart != null and not s.has("burst"):
		var up := (1.0 - exp(-t * 9.0) * cos(t * 13.0)) * (0.62 + 0.42 * smoothstep(0.1, 1.5, t))
		var p := float(s["pump"])
		heart.visible = true
		heart.position = SpellSig.w3(pos, 2.35 + 0.1 * sin(t * 5.0)) + Vector3(0.05 * sin(t * 70.0) * smoothstep(1.0, 1.5, t), 0.0, 0.0)
		heart.scale = Vector3(up * (1.0 + 0.26 * p), up * (1.0 + 0.14 * p), 1.0)
		heart.modulate = Color(1.0 + 0.6 * p, 1.0 + 0.2 * p, 1.0 + 0.2 * p)
	if _once(s, "burst", 1.56):
		if heart != null:
			heart.visible = false
		f._shock_cam(0.95, 0.0, 1.0)
		f._boost = 1.0
		f._gust(pos, 1.0)
		f._flash_next = 0.3 * f._veil(Color("ff2a40"))
		f.flash_col = Color("ff8a90")
		_jolt(pos, float(s["r"]), 1.2)
		sig.line("shock", {"pos": pos, "r": float(s["r"]) * 1.15, "dur": 0.5, "color": Color("ff9a9a")})
		_ring_puffs(pos, 0.4, 28, "sang", 1.25, 8.5)
		for i in range(60):
			var d := Vector2.from_angle(_rng.randf() * TAU)
			f._spark(pos, 2.4, Vector3(d.x, 0.0, -d.y) * _r(1.0, 7.0) + Vector3(0.0, _r(-1.0, 7.0), 0.0), [Color(1.6, 0.16, 0.24), Color(0.9, 0.05, 0.12), Color(2.0, 0.7, 0.7)][i % 3], _r(0.1, 0.24), _r(0.6, 1.1), -13.0, 0.3)
		Snd.sfx("sang_boom", 0.0, 0.55, 0.2)
		Snd.sfx("terre_boom", -2.0, 0.7, 0.2)


func _u_grande_moisson(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var left := float(s["dur"]) - t
	# Deux passages : 0,42 à 0,8 s vers la droite, 1,05 à 1,43 s vers la gauche.
	var go := smoothstep(0.42, 0.8, t)
	var back := smoothstep(1.05, 1.43, t)
	var swing := lerpf(-1.25, 1.25, go - back)
	var reach := 6.3
	var tip := pos.x + sin(swing) * reach
	var cam := f.arena.cam.global_transform.basis
	var blade := _held(s["blade"])
	if blade != null:
		var show := smoothstep(0.2, 0.36, t) * (1.0 - smoothstep(1.55, 1.8, t))
		blade.visible = show > 0.01
		var x := cam.x * sin(swing) - cam.y * cos(swing)
		var y := (cam.x * cos(swing) + cam.y * sin(swing)) * (1.0 if back <= 0.0 else -1.0)
		blade.global_transform = Transform3D(Basis(x, y, x.cross(y)).scaled(Vector3.ONE * maxf(0.01, show)), SpellSig.w3(pos + Vector2(0.0, -0.9), 0.9) + cam.y * 5.6)
	var moving := go > 0.02 and go < 0.98 or back > 0.02 and back < 0.98
	var pass_n := 0 if back <= 0.0 else 1
	for c: Dictionary in s["crop"]:
		var n := _held(c["node"])
		var k := t - float(c["delay"])
		if n == null or k < 0.0:
			continue
		var p: Vector2 = c["pos"]
		if float(c["cut"]) < 0.0 and moving and int(c["pass"]) == pass_n and (tip > p.x if pass_n == 0 else tip < p.x):
			c["cut"] = t
			n.texture = NecroArt.get_tex("stubble")
			for i in range(9):
				f._spark(p + Vector2(_r(-0.7, 0.7), 0.0), _r(0.3, 1.0), Vector3((1.0 if pass_n == 0 else -1.0) * _r(1.0, 5.0), _r(2.0, 6.0), _r(-1.0, 1.0)), [Color(2.0, 1.4, 0.4), Color(1.5, 0.9, 2.3), Color(1.7, 1.1, 0.3)][i % 3], _r(0.08, 0.16), _r(0.5, 0.9), -9.0, 0.5)
			if _rng.randf() < 0.62:
				# L'épi rend son âme à la Barrière.
				sig.mover(FxArt.sprite("ghost", Color("e8d0ff")), SpellSig.w3(p, 0.8), SpellSig.w3(Vector2(clampf(p.x + _r(-0.8, 0.8), 0.5, 8.5), BattleSim.BARRIER_Y), 0.5), _r(0.6, 0.95), {"scale": 1.3, "arc": _r(1.4, 2.8), "sway": 0.4,
					"trail": [Color("fffbe8"), Color("e8b85a"), Color(0.6, 0.3, 0.9, 0.0)], "trail_n": 14, "trail_size": 0.11})
		var up := (1.0 - exp(-k * 11.0) * cos(k * 15.0)) * clampf(left / 0.35, 0.0, 1.0)
		var lean := 0.07 * sin(t * 6.0 + p.x * 1.4)
		n.scale = Vector3(1.0, maxf(0.01, up * (1.0 + lean)), 1.0)
	for key: Array in [["one", 0.6], ["two", 1.24]]:
		if _once(s, key[0], key[1]):
			var sd := 1.0 if key[0] == "one" else -1.0
			f._shock_cam(0.8, sd * 0.7, 0.8)
			f._boost = maxf(f._boost, 0.8)
			f._gust(pos, 0.9)
			_jolt(pos, float(s["r"]), 1.0)
			Snd.sfx("forge_whoosh", 2.0, 0.55, 0.1)
			Snd.sfx("ames_boom", -4.0, 0.7, 0.1)
	if moving:
		for i in range(5):
			f._spark(Vector2(tip + _r(-0.5, 0.5), pos.y + _r(-1.6, 1.6)), _r(0.1, 1.3), Vector3((1.0 if pass_n == 0 else -1.0) * _r(2.0, 7.0), _r(0.5, 3.0), 0.0), Color(2.2, 2.0, 2.0) if i % 2 == 0 else Color(1.9, 1.3, 0.5), _r(0.08, 0.17), 0.4, -4.0, 0.6)


func _u_pacte_sang(s: Dictionary, t: float, _delta: float) -> void:
	var c: Vector2 = s["pos"]
	var f := fx.feel
	var deed := _held(s["deed"])
	var burn := smoothstep(2.0, 2.6, t)
	if deed != null:
		var open := (1.0 - exp(-t * 11.0) * cos(t * 14.0))
		var thud := 0.12 * exp(-maxf(0.0, t - 0.86) * 12.0) * float(t > 0.86)
		deed.texture = NecroArt.get_tex("deed%d" % (0 if t < 0.4 else (1 if t < 0.55 else 2)))
		deed.position = SpellSig.w3(c, 0.35 + 0.08 * sin(t * 3.0) + 3.0 * burn - thud)
		deed.scale = Vector3(0.7 + 0.3 * minf(1.0, open), maxf(0.01, open * (1.0 - burn) * (1.0 - thud)), 1.0)
	if t > 0.36 and t < 0.68:
		# La plume invisible écorche le parchemin.
		var k := (t - 0.36) / 0.32
		f._spark(c + Vector2(-1.1 + 1.3 * k, -0.1), 0.95 + 0.2 * sin(k * 20.0), Vector3(_r(-0.6, 0.6), _r(-0.6, 1.8), 0.5), Color(1.9, 0.25, 0.3), _r(0.07, 0.14), 0.5, -8.0, 0.2)
	if _once(s, "pen", 0.38):
		Snd.sfx("engrave_scratch", -2.0, 1.1, 0.1)
	var seal := _held(s["seal"])
	if seal != null and t > 0.72:
		var k := clampf((t - 0.72) / 0.14, 0.0, 1.0)
		seal.visible = burn < 0.35
		seal.position = SpellSig.w3(c + Vector2(0.62, -0.12), 0.8 + 0.08 * sin(t * 3.0) + 2.4 * burn) + f.arena.cam.global_transform.basis.z * (0.3 + 3.0 * (1.0 - k))
		seal.scale = Vector3.ONE * lerpf(3.4, 1.0, k * k)
	if _once(s, "stamp", 0.86):
		f._shock_cam(0.6, 0.0, 0.7)
		f._boost = maxf(f._boost, 0.6)
		f._cheer_pos = c
		f._cheer_t = 0.0
		_ring_puffs(c, 0.4, 16, "sang", 0.75, 4.6)
		_drops(c, 22, 6.5, [Color(1.7, 0.2, 0.28), Color(1.0, 0.08, 0.16), Color(2.0, 0.8, 0.7)], 0.14)
		for u: Unit in _buffed(16):
			var m := _float_sprite("seal", 0.62, 1.9)
			(s["bound"] as Array).append([u, m])
		Snd.sfx("forge_strike", 0.0, 0.7, 0.1)
		Snd.sfx("sang_boom", -5.0, 0.8, 0.2)
	for b: Array in s["bound"]:
		var m := _held(b[1])
		var u: Unit = b[0]
		if m == null:
			continue
		var k := t - 1.05
		m.visible = k > 0.0 and u.alive
		m.position = SpellSig.w3(u.pos, SpriteAtlas.height_m(u.sprite) * u.scale + 0.5 + 0.05 * sin(t * 6.0 + u.pos.x))
		m.scale = Vector3.ONE * (1.0 + 2.4 * exp(-maxf(0.0, k) * 15.0)) * clampf((1.75 - k) / 0.25, 0.01, 1.0)
	if burn > 0.0 and burn < 1.0:
		for i in range(2):
			f._puff(c + Vector2(_r(-1.4, 1.4), -0.05), 0.35 + 3.6 * burn, Vector3(_r(-0.4, 0.4), _r(0.8, 2.4), 0.0), _r(0.35, 0.65), 0.4, 0.0, 0.25, "feu", Color.WHITE)


func _u_armure_sang(s: Dictionary, t: float, _delta: float) -> void:
	var c: Vector2 = s["pos"]
	var f := fx.feel
	var crest := _held(s["crest"])
	if crest != null and not s.has("burst"):
		var up := 1.0 - exp(-t * 12.0) * cos(t * 16.0)
		var tense := smoothstep(0.42, 0.64, t)
		crest.position = SpellSig.w3(c, 0.25) + Vector3(0.09 * tense * sin(t * 95.0), 0.0, 0.0)
		crest.scale = Vector3(up * (1.0 + 0.1 * tense), maxf(0.01, up * (1.0 + 0.06 * tense)), 1.0)
		crest.modulate = Color.WHITE * (1.0 + 0.9 * tense)
	if _once(s, "form", 0.02):
		Snd.sfx("givre_cast", -3.0, 0.7, 0.1)
	if _once(s, "burst", 0.66):
		if crest != null:
			crest.visible = false
		f._shock_cam(0.65, 0.0, 0.7)
		f._boost = maxf(f._boost, 0.7)
		f._gust(c, 0.6)
		f._cheer_pos = c
		f._cheer_t = 0.0
		_ring_puffs(c, 0.4, 14, "sang", 0.7, 5.0)
		_drops(c, 34, 8.0, [Color(1.8, 0.3, 0.4), Color(2.0, 0.9, 0.9), Color(1.0, 0.08, 0.16)], 0.17)
		var team := _buffed(14)
		for i in range(team.size()):
			for j in range(3):
				(s["plates"] as Array).append([team[i], _float_sprite("plate", 1.05, 2.1), float(j), 0.03 * float(i), false])
		Snd.sfx("givre_boom", -2.0, 0.8, 0.2)
	for p: Array in s["plates"]:
		var n := _held(p[1])
		var u: Unit = p[0]
		if n == null:
			continue
		var k := t - 0.66 - float(p[3])
		n.visible = k > 0.0 and u.alive
		if not n.visible:
			continue
		# Elles filent vers l'invocation, tournent autour d'elle, puis se serrent d'un claquement.
		var come := smoothstep(0.0, 0.32, k)
		var lock := smoothstep(0.95, 1.1, k)
		var a := TAU * float(p[2]) / 3.0 + k * 7.5
		var h := SpriteAtlas.height_m(u.sprite) * u.scale
		var goal := SpellSig.w3(u.pos + Vector2(cos(a), sin(a) * 0.5) * 0.62 * (1.0 - 0.72 * lock), h * (0.5 + 0.12 * (float(p[2]) - 1.0)))
		n.position = SpellSig.w3(c, 1.8).lerp(goal, come) + Vector3(0.0, 1.5 * sin(come * PI), 0.0)
		n.scale = Vector3.ONE * lerpf(1.7, 1.0, come) * (1.0 + 0.5 * lock * (1.0 - lock) * 4.0) * clampf((1.3 - k) / 0.12, 0.01, 1.0)
		n.modulate = Color.WHITE * (1.0 + 1.4 * lock)
		if lock > 0.6 and not bool(p[4]):
			p[4] = true
			if float(p[2]) == 0.0:
				fx._flash(SpellSig.w3(u.pos, h * 0.5), 1.1, Color("ff8a90"), 0.14)
				for j in range(6):
					f._spark(u.pos, h * 0.5, Vector3(cos(float(j)), _r(0.3, 1.0), sin(float(j))) * _r(1.5, 3.0), Color(1.9, 0.6, 0.65), _r(0.06, 0.12), 0.35, -6.0, 0.4)
	if _once(s, "lock", 1.7):
		f._shock_cam(0.35, 0.0, 0.3)
		Snd.sfx("forge_strike", -5.0, 1.2, 0.1)


func _u_rituel_sang(s: Dictionary, t: float, delta: float) -> void:
	_props(s, t, delta)
	var c: Vector2 = s["pos"]
	var f := fx.feel
	var chant := sin(t * 11.0)
	var i := 0
	for p: Dictionary in s["props"]:
		var n := _held(p["node"])
		if n == null or i >= 5:
			break
		# Ils se balancent en cadence, puis se prosternent quand la dague tombe.
		var bow := smoothstep(0.86, 0.95, t) * (1.0 - smoothstep(1.35, 1.6, t))
		n.position.y += 0.07 * maxf(0.0, chant * (1.0 if i % 2 == 0 else -1.0))
		n.scale.y *= 1.0 - 0.34 * bow
		i += 1
	var dagger := _held(s["dagger"])
	if dagger != null:
		var fall := clampf((t - 0.8) / 0.07, 0.0, 1.0)
		var y := lerpf(2.7 + 0.12 * sin(t * 6.0) + 0.5 * smoothstep(0.55, 0.8, t), 1.05, fall * fall)
		dagger.visible = t > 0.12
		dagger.position = SpellSig.w3(c, y - 2.6 * smoothstep(2.2, 2.55, t)) + Vector3(0.05 * sin(t * 80.0) * exp(-maxf(0.0, t - 0.87) * 7.0) * float(t > 0.87), 0.0, 0.0)
		dagger.scale = Vector3.ONE * clampf((t - 0.12) / 0.15, 0.01, 1.0) * (1.0 + 0.25 * float(fall > 0.0 and fall < 1.0))
		if t < 0.8:
			f._spark(c + Vector2.from_angle(_rng.randf() * TAU) * _r(0.6, 1.7), 0.05, Vector3(0.0, _r(1.6, 3.4), 0.0), Color(1.7, 0.2, 0.28), _r(0.07, 0.14), 0.6, 0.0, 0.3)
	if _once(s, "stab", 0.87):
		f._shock_cam(0.8, 0.0, 0.8)
		f._boost = 1.0
		f._gust(c, 0.8)
		f._cheer_pos = c
		f._cheer_t = 0.0
		f._flash_next = 0.2 * f._veil(Color("ff2a40"))
		f.flash_col = Color("ff8a90")
		sig.line("shock", {"pos": c, "r": 3.2, "dur": 0.5, "color": Color("ff7a80")})
		_ring_puffs(c, 0.4, 18, "sang", 0.9, 5.4)
		s["bound"] = _buffed(16).map(func(u: Unit) -> Array: return [u])
		Snd.sfx("sang_boom", 0.0, 0.6, 0.2)
		Snd.sfx("morts_boom", -3.0, 0.8, 0.2)
	if t > 0.87 and t < 1.75:
		# Le geyser de sang.
		s["acc"] = float(s["acc"]) + delta * 170.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			f._spark(c + Vector2(_r(-0.22, 0.22), 0.05), 0.2, Vector3(_r(-1.3, 1.3), _r(6.0, 11.5), _r(-1.0, 1.0)), [Color(1.6, 0.16, 0.24), Color(0.95, 0.05, 0.12), Color(2.1, 0.9, 0.85)][_rng.randi() % 3], _r(0.11, 0.24), _r(0.6, 1.0), -14.0, 0.2)


func _u_relever_morts(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	for i in range((s["spots"] as Array).size()):
		var p: Vector2 = s["spots"][i]
		var n := _held(s["boxes"][i])
		var k := t - 0.12 * float(i)
		if n == null or k < 0.0:
			continue
		var up := (1.0 - exp(-k * 15.0) * cos(k * 20.0)) * (1.0 - smoothstep(1.2, 1.5, k))
		var rattle := smoothstep(0.16, 0.36, k) * float(k < 0.38)
		n.position = SpellSig.w3(p + Vector2(0.0, 0.28), -3.4 * (1.0 - up)) + Vector3(0.07 * rattle * sin(t * 95.0), 0.0, 0.0)
		n.texture = NecroArt.get_tex("coffin_shut" if k < 0.38 else "coffin_open")
		if _once(s, "dirt%d" % i, 0.12 * float(i)):
			_drops(p, 12, 5.5, [Color(0.24, 0.18, 0.18), Color(0.4, 0.3, 0.28)], 0.15)
		if _shown(s, i):
			# Le couvercle saute vers nous.
			var sd := -1.0 if i % 2 == 0 else 1.0
			sig.mover(NecroArt.get_tex("coffin_lid"), SpellSig.w3(p, 1.3), SpellSig.w3(p + Vector2(sd * 1.7, -1.0), 0.15), 0.42, {"scale": 0.86, "arc": 1.7, "grow": 0.5})
			f._shock_cam(0.35, sd * 0.4, 0.3)
			_ring_puffs(p, 0.2, 8, "ombre", 0.6, 2.8)
			_drops(p, 9, 5.0, [Color(1.4, 0.9, 2.3), Color(2.0, 1.5, 0.5)], 0.12)
			fx._flash(SpellSig.w3(p, 1.0), 2.2, Color("b07cff"), 0.16)
			Snd.sfx("morts_hit", -1.0, 0.9 + 0.12 * float(i), 0.05)


func _u_archers_squelettes(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var c: Vector2 = s["bow_at"]
	var bow := _held(s["bow"])
	var spots: Array = s["spots"]
	if bow != null:
		var up := (1.0 - exp(-t * 16.0) * cos(t * 20.0)) * clampf((1.15 - t) / 0.2, 0.0, 1.0)
		var pull := smoothstep(0.1, 0.32, t) * float(t < 0.36)
		bow.texture = NecroArt.get_tex("bow1" if t > 0.12 and t < 0.36 else "bow0")
		bow.position = SpellSig.w3(c, 0.7 - 0.35 * pull + 0.5 * exp(-maxf(0.0, t - 0.36) * 12.0) * float(t > 0.36)) + Vector3(0.05 * pull * sin(t * 100.0), 0.0, 0.0)
		bow.scale = Vector3(up, maxf(0.01, up * (1.0 + 0.1 * pull)), 1.0)
	if _once(s, "loose", 0.36):
		f._shock_cam(0.45, 0.0, -0.5)
		_drops(c, 16, 6.0, [Color(0.5, 2.0, 0.9), Color(1.6, 2.2, 1.7)], 0.12)
		for i in range(spots.size()):
			var fly := sig.mover(NecroArt.get_tex("farrow"), SpellSig.w3(c + Vector2(lerpf(-1.0, 1.0, float(i) / maxf(1.0, float(spots.size() - 1))), 0.0), 3.4), SpellSig.w3(spots[i], 0.5), 0.38 + 0.05 * float(i), {"scale": 1.5, "arc": 3.6,
				"trail": [Color("f0fff0"), Color("5ae08a"), Color(0.1, 0.5, 0.3, 0.0)], "trail_n": 26, "trail_size": 0.14})
			fly.flip_v = true # pointe en haut tant qu'elle monte
			(s["fly"] as Array).append(fly)
		Snd.sfx("fleche_boom", 0.0, 0.7, 0.1)
	for i in range((s["fly"] as Array).size()):
		var a := _held(s["fly"][i])
		if a != null and t > 0.36 + 0.5 * (0.38 + 0.05 * float(i)):
			a.flip_v = false
	for i in range(spots.size()):
		if _shown(s, i):
			var p: Vector2 = spots[i]
			ground(23, p, Vector2.ONE * 2.2, 1.0, Color("2fd070"), Color("e0ffe4"))
			sig.riser(NecroArt.get_tex("farrow"), p + Vector2(0.28, 0.12), 1.3, 0.85, 0.0, 0.05)
			for j in range(9):
				f._puff(p + Vector2(_r(-0.35, 0.35), _r(-0.15, 0.15)), 0.1 * float(j), Vector3(_r(-0.4, 0.4), _r(1.6, 4.0), 0.0), _r(0.35, 0.7), _r(0.35, 0.55), 0.02 * float(j), 0.0, "nature", Color(0.75, 1.5, 0.9))
			_drops(p, 9, 6.0, [Color(0.5, 2.1, 0.9), Color(1.7, 2.3, 1.8)], 0.12)
			f._shock_cam(0.25, 0.0, 0.2)
			Snd.sfx("fleche_hit", -2.0, 0.8 + 0.08 * float(i), 0.04)


func _u_goules(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var digs: Array = s["digs"]
	for i in range(digs.size()):
		var d: Array = digs[i]
		var n := _held(d[0])
		var end := float(s["late"]) + float(s["step"]) * float(i)
		var goal := _spot(s, i)
		if n != null and t < end:
			# Le monticule serpente et accélère.
			var k := pow(t / end, 1.5)
			var q := (d[1] as Vector2).lerp(goal, k) + Vector2(0.0, 0.5 * sin(k * 13.0) * (1.0 - k))
			n.position = SpellSig.w3(q, 0.0) + Vector3(0.0, 0.05 * sin(t * 60.0), 0.0)
			n.scale = Vector3(1.0 + 0.12 * sin(t * 45.0), 1.0, 1.0) * lerpf(0.8, 1.3, k)
			for j in range(3):
				f._spark(q + Vector2(_r(-0.4, 0.4), _r(-0.1, 0.1)), 0.15, Vector3(_r(-1.6, 1.6), _r(1.6, 4.2), _r(-0.8, 0.8)), [Color(0.36, 0.27, 0.24), Color(0.22, 0.16, 0.16), Color(0.52, 0.42, 0.36)][j], _r(0.1, 0.2), _r(0.35, 0.6), -13.0, 0.2)
			if t > float(d[2]):
				d[2] = t + 0.03
				f._puff(q, 0.05, Vector3(_r(-0.3, 0.3), 0.5, 0.0), _r(0.5, 0.8), 0.55, 0.0, 0.1, "physique", Color(0.62, 0.5, 0.46))
		if _shown(s, i):
			if n != null:
				n.visible = false
			ground(24, goal, Vector2.ONE * 3.4, 1.3, Color("c02038"), Color("f0d0c8"), 0.6 if i % 2 == 0 else 2.5)
			_drops(goal, 24, 7.5, [Color(0.36, 0.27, 0.24), Color(0.22, 0.16, 0.16), Color(1.5, 0.2, 0.28)], 0.19)
			_ring_puffs(goal, 0.25, 10, "physique", 0.8, 3.6, Color(0.62, 0.5, 0.46))
			_jolt(goal, 1.5, 0.9)
			f._shock_cam(0.5, -0.5 if i % 2 == 0 else 0.5, 0.4)
			Snd.sfx("morts_boom", -3.0, 1.25 - 0.2 * float(i), 0.05)


func _u_spectres(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var cam := f.arena.cam.global_transform.basis
	var bell := _held(s["bell"])
	# Un coup toutes les 0,3 s, aux extrémités du balancier.
	var sway := 0.5 * cos((t - 0.2) / 0.3 * PI) * smoothstep(0.0, 0.12, t) * (1.0 - smoothstep(1.0, 1.7, t))
	var hook := SpellSig.w3(pos + Vector2(0.0, 0.6), 0.0) + cam.y * 5.0
	var mouth := hook - (cam.y * cos(sway) - cam.x * sin(sway)) * 3.3
	if bell != null:
		bell.visible = true
		bell.offset = Vector2(0.0, -bell.texture.get_height() * 0.5)
		var out := smoothstep(1.35, 1.95, t)
		var x := cam.x * cos(sway) + cam.y * sin(sway)
		var y := cam.y * cos(sway) - cam.x * sin(sway)
		bell.global_transform = Transform3D(Basis(x, y, cam.z).scaled(Vector3.ONE * minf(1.0, t * 9.0) * (1.0 + 0.5 * out)), hook + cam.y * out)
		bell.modulate = Color(1.15, 1.1, 1.25, 0.94 * (1.0 - out))
	for i in range((s["spots"] as Array).size()):
		if _once(s, "toll%d" % i, 0.2 + 0.3 * float(i)):
			f._shock_cam(0.38, 0.5 if i % 2 == 0 else -0.5, 0.25)
			_jolt(pos, 3.4, 0.4)
			fx._flash(mouth, 2.6, Color("d8c8ff"), 0.16)
			for j in range(12):
				var a := TAU * float(j) / 12.0
				f._spark(Vector2(mouth.x, -mouth.z), mouth.y, (cam.x * cos(a) + cam.y * sin(a)) * 4.6, Color(1.7, 1.5, 2.3), 0.13, 0.4, 0.0, 1.2)
			sig.mover(FxArt.sprite("ghost", Color("c8b0ff")), mouth, SpellSig.w3(s["spots"][i], 0.4), 0.3, {"scale": 1.9, "arc": 0.9, "sway": 0.6, "trail": [Color("ffffff"), Color("b89aff"), Color(0.3, 0.15, 0.7, 0.0)], "trail_n": 24, "trail_size": 0.15})
			Snd.sfx("gong_day", -5.0, 1.15 - 0.12 * float(i), 0.05)
		if _shown(s, i):
			_ring_puffs(_spot(s, i), 0.2, 8, "ombre", 0.6, 2.6, Color(1.3, 1.2, 1.5))
			_drops(_spot(s, i), 7, 4.5, [Color(1.7, 1.5, 2.4), Color(1.2, 0.8, 2.1)], 0.11)
			Snd.sfx("ames_hit", -4.0, 0.8 + 0.1 * float(i), 0.05)


func _u_golem_os(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var p := _spot(s, 0)
	var skull := _held(s["skull"])
	if skull != null:
		var k := clampf((t - 0.44) / 0.24, 0.0, 1.0)
		skull.visible = t > 0.44 and t < 0.76
		skull.position = SpellSig.w3(p, lerpf(12.0, 2.3, k * k))
		skull.scale = Vector3(1.0, 1.0 + 0.3 * k * float(k < 1.0) - 0.2 * float(k >= 1.0), 1.0)
	if t < 0.6:
		var d := Vector2.from_angle(_rng.randf() * TAU)
		f._spark(p + d * _r(2.0, 4.5), 0.05, Vector3(-d.x * 5.0, _r(1.0, 3.5), d.y * 5.0), Color(1.2, 1.1, 0.95), _r(0.08, 0.16), 0.5, -4.0, 0.0)
	if _shown(s, 0):
		ground(26, p, Vector2.ONE * 6.6, 1.7, Color("ffb060"), Color("fff0d0"))
		f._shock_cam(1.0, 0.0, 1.0)
		f._boost = maxf(f._boost, 0.8)
		f._gust(p, 0.9)
		f._flash_next = 0.18 * f._veil(Color("fff0d8"))
		f.flash_col = Color("fff4e0")
		_jolt(p, 3.4, 1.2)
		sig.line("shock", {"pos": p, "r": 3.6, "dur": 0.5, "color": Color("fff4dc")})
		_ring_puffs(p, 0.4, 22, "physique", 1.1, 6.5, Color(1.0, 0.94, 0.88))
		_drops(p, 30, 8.5, [Color(1.5, 1.42, 1.2), Color(0.5, 0.46, 0.48), Color(1.0, 0.92, 0.8)], 0.19)
		Snd.sfx("os_boom", 0.0, 0.55, 0.2)
		Snd.sfx("terre_boom", 0.0, 0.6, 0.2)


func _u_gardien_necropole(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var p: Vector2 = s["spots"][0]
	var n := _held(s["sword"])
	var draw_k := smoothstep(0.82, 1.08, t)
	if n != null:
		var k := clampf(t / 0.16, 0.0, 1.0)
		var q := maxf(0.0, t - 0.16)
		var y := lerpf(13.0, -0.75, k * k) + 3.2 * draw_k
		n.position = SpellSig.w3(p.lerp(_spot(s, 0), draw_k) + Vector2(0.0, 0.2), y) + Vector3(0.09 * sin(q * 80.0) * exp(-q * 7.0), 0.0, 0.0)
		# Tirée du sol, elle se réduit jusqu'à la main du chevalier.
		var small := lerpf(1.0, 0.12, smoothstep(1.12, 1.36, t))
		n.scale = Vector3(small, small * (1.0 + 0.3 * float(k < 1.0)), 1.0)
		n.position.y -= 2.6 * smoothstep(1.12, 1.36, t)
		var lit := smoothstep(0.2, 0.7, t)
		n.modulate = Color(1.0 + 0.35 * lit, 1.0 + 0.15 * lit, 1.0 + 0.6 * lit)
		n.visible = t < 1.36
	if _once(s, "plant", 0.16):
		ground(27, p, Vector2.ONE * 5.4, 2.2, Color("a040f0"), Color("f4dcff"))
		f._shock_cam(0.85, 0.0, 0.9)
		f._boost = maxf(f._boost, 0.7)
		f._gust(p, 0.8)
		_jolt(p, 2.8, 1.0)
		sig.line("shock", {"pos": p, "r": 3.0, "dur": 0.45, "color": Color("e0b8ff")})
		_ring_puffs(p, 0.3, 18, "ombre", 0.9, 5.5)
		_drops(p, 24, 8.0, [Color(0.36, 0.33, 0.46), Color(1.6, 1.0, 2.4), Color(1.7, 1.7, 1.9)], 0.17)
		Snd.sfx("justice_boom", 0.0, 0.55, 0.2)
		Snd.sfx("forge_strike", 0.0, 0.5, 0.1)
	if t > 0.24 and t < 1.7:
		# Un mur de flammes violettes tourne autour de l'épée.
		s["acc"] = float(s["acc"]) + delta * 62.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			var a := t * 5.0 + TAU * float(_rng.randi() % 3) / 3.0 + _r(-0.4, 0.4)
			f._puff(p + Vector2(cos(a), sin(a)) * 1.75, 0.05, Vector3(-sin(a) * 1.4, _r(1.8, 3.8), -cos(a) * 1.4), _r(0.4, 0.75), 0.42, 0.0, 0.1, "ombre", Color(1.35, 0.95, 1.5))
	if _shown(s, 0):
		var q := _spot(s, 0)
		f._shock_cam(0.45, 0.0, 0.4)
		fx._flash(SpellSig.w3(q, 1.0), 2.6, Color("d090ff"), 0.2)
		_drops(q, 18, 6.0, [Color(1.6, 0.9, 2.5), Color(2.1, 1.9, 2.4)], 0.13)
		Snd.sfx("chevalier_boom", -2.0, 0.6, 0.1)
	if _once(s, "drawn", 1.36):
		fx._flash(SpellSig.w3(_spot(s, 0), 0.9), 2.0, Color("f0dcff"), 0.18)
		_drops(_spot(s, 0), 12, 6.5, [Color(2.0, 1.8, 2.5), Color(1.5, 0.8, 2.4)], 0.12)
		Snd.sfx("chevalier_hit", -3.0, 0.9, 0.1)


func _u_legion_morts(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var n := _held(s["hand"])
	var base := pos + Vector2(0.0, 0.6)
	if n != null:
		var up := (1.0 - exp(-t * 12.0) * cos(t * 15.0)) * (1.0 - smoothstep(1.6, 2.1, t))
		n.texture = NecroArt.get_tex("hand%d" % (0 if t < 0.3 or t > 1.5 else (1 if t < 0.4 or t > 1.38 else 2)))
		n.position = SpellSig.w3(base, -6.2 * (1.0 - up)) + Vector3(0.06 * sin(t * 70.0) * exp(-t * 3.0), 0.0, 0.0)
		n.scale = Vector3(1.0 + 0.12 * exp(-absf(t - 0.42) * 14.0), 1.0, 1.0)
		if t > 1.0:
			_see_through(n, base, _delta)
	if _once(s, "burst", 0.03):
		f._shock_cam(0.85, 0.0, 0.8)
		f._gust(pos, 0.8)
		_jolt(pos, 3.0, 1.0)
		_ring_puffs(base, 0.5, 20, "physique", 1.0, 5.5, Color(0.66, 0.6, 0.68))
		_drops(base, 34, 9.0, [Color(0.3, 0.26, 0.3), Color(0.44, 0.38, 0.4), Color(1.4, 0.9, 2.3)], 0.2)
	if _once(s, "sow", 0.42):
		f._shock_cam(0.4, 0.0, -0.4)
		fx._flash(SpellSig.w3(base, 3.2), 3.4, Color("c89aff"), 0.2)
		var spots: Array = s["spots"]
		for i in range(spots.size()):
			sig.mover(FxArt.sprite("ghost", Color("c8a8ff")), SpellSig.w3(base, 3.0), SpellSig.w3(spots[i], 0.2), 0.3 + 0.045 * float(i), {"scale": 1.2, "arc": _r(1.6, 3.0),
				"trail": [Color("ffffff"), Color("b07cff"), Color(0.3, 0.1, 0.7, 0.0)], "trail_n": 20, "trail_size": 0.15})
		Snd.sfx("ames_boom", -2.0, 0.8, 0.1)
	for i in range((s["spots"] as Array).size()):
		if _shown(s, i):
			var p := _spot(s, i)
			_ring_puffs(p, 0.15, 6, "ombre", 0.55, 2.6)
			_drops(p, 8, 5.5, [Color(1.5, 0.9, 2.4), Color(0.36, 0.3, 0.34)], 0.13)
			f._shock_cam(0.22, 0.0, 0.12)
			Snd.sfx("morts_hit", -6.0, 0.7 + 0.08 * float(i), 0.03)


func _u_liche(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	if t > 0.25 and t < 1.9:
		# Lettres arrachées aux pages.
		s["acc"] = float(s["acc"]) + delta * 40.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			f._spark(pos + Vector2(_r(-2.5, 2.5), _r(-1.4, 1.2)), 0.08, Vector3(_r(-0.4, 0.4), _r(1.2, 3.2), 0.0), [Color(0.5, 2.0, 1.0), Color(1.5, 2.2, 1.7), Color(0.14, 0.12, 0.12)][_rng.randi() % 3], _r(0.07, 0.14), _r(0.5, 0.9), 0.0, 0.4)
	for i in range(3):
		if _once(s, "bolt%d" % i, 0.56 + 0.15 * float(i)):
			var pts: Array = [SpellSig.w3(pos + Vector2(_r(-1.6, 1.6), 1.0), 13.0)]
			for j in range(1, 9):
				pts.append((pts[0] as Vector3).lerp(SpellSig.w3(pos, 0.2), float(j) / 8.0) + (Vector3(_r(-0.75, 0.75), 0.0, 0.0) if j < 8 else Vector3.ZERO))
			s["bolt"] = pts
			s["bolt_t"] = t
			f._shock_cam(0.4 + 0.15 * float(i), _r(-0.6, 0.6), 0.4)
			fx._flash(SpellSig.w3(pos, 0.6), 3.0, Color("a8ffc0"), 0.14)
			_drops(pos, 12, 7.0, [Color(0.6, 2.2, 1.1), Color(1.8, 2.4, 2.0)], 0.13)
			_jolt(pos, 2.4, 0.5)
			Snd.sfx("foudre_hit", -2.0, 0.75 + 0.1 * float(i), 0.05)
	if _shown(s, 0):
		f._shock_cam(0.8, 0.0, 0.8)
		f._boost = maxf(f._boost, 0.8)
		f._gust(pos, 0.8)
		f._flash_next = 0.24 * f._veil(Color("6fdc8a"))
		f.flash_col = Color("c8ffd8")
		sig.line("shock", {"pos": pos, "r": 3.2, "dur": 0.5, "color": Color("a8ffc0")})
		_ring_puffs(pos, 0.3, 20, "nature", 0.95, 6.0, Color(0.7, 1.4, 0.95))
		_drops(pos, 26, 7.5, [Color(0.5, 2.1, 1.0), Color(1.8, 2.4, 2.0), Color(1.4, 1.35, 1.15)], 0.15)
		Snd.sfx("malefice_boom", 0.0, 0.65, 0.2)


func _u_abomination(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var n := _held(s["cocoon"])
	var torn := t >= float(s["late"])
	if n != null:
		var up := 1.0 - exp(-t * 13.0) * cos(t * 17.0)
		# Il bat de plus en plus fort.
		var beat := pow(maxf(0.0, sin(t * (9.0 + 11.0 * t))), 2.0) * (0.05 + 0.13 * t) * float(not torn)
		n.texture = NecroArt.get_tex("cocoon%d" % (2 if torn else (1 if t > 0.62 else 0)))
		n.position = SpellSig.w3(pos, -0.12) + Vector3(0.07 * smoothstep(0.55, 1.0, t) * sin(t * 90.0) * float(not torn), 0.0, 0.0)
		n.scale = Vector3(up * (1.0 + beat), maxf(0.01, up * (1.0 + beat * 0.7) * (1.0 - smoothstep(1.45, 1.85, t))), 1.0)
	for i in range(4):
		if _once(s, "stitch%d" % i, 0.34 + 0.15 * float(i)):
			# Une couture lâche.
			_drops(pos + Vector2(_r(-0.4, 0.4), -0.1), 9, 6.5, [Color(1.6, 0.2, 0.3), Color(0.08, 0.05, 0.08), Color(1.8, 0.7, 0.9)], 0.14)
			f._shock_cam(0.22 + 0.08 * float(i), 0.0, 0.2)
			_jolt(pos, 2.6, 0.35)
			Snd.sfx("sang_hit", -2.0, 0.6 + 0.12 * float(i), 0.05)
	if _shown(s, 0):
		f._shock_cam(1.0, 0.0, 1.0)
		f._rumble_left = 0.6
		f._boost = 1.0
		f._gust(pos, 1.0)
		f._flash_next = 0.3 * f._veil(Color("ff4a6a"))
		f.flash_col = Color("ffa0b0")
		_jolt(pos, 3.6, 1.3)
		sig.line("shock", {"pos": pos, "r": 4.0, "dur": 0.5, "color": Color("ffb0c0")})
		_ring_puffs(pos, 0.4, 28, "sang", 1.25, 8.0)
		_drops(pos, 54, 10.0, [Color(1.6, 0.4, 0.55), Color(0.9, 0.05, 0.14), Color(1.5, 1.3, 1.1)], 0.23)
		Snd.sfx("roar_dragon", -1.0, 0.55, 0.2)
		Snd.sfx("sang_boom", 0.0, 0.5, 0.2)
	if torn and t < 2.4:
		s["acc"] = float(s["acc"]) + delta * 26.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			f._spark(_spot(s, 0) + Vector2(_r(-0.6, 0.6), 0.0), _r(0.2, 1.2), Vector3(_r(-0.8, 0.8), _r(0.2, 1.8), 0.3), Color(1.4, 0.14, 0.24), _r(0.07, 0.15), 0.6, -9.0, 0.2)


func _u_siphon_ame(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var tip: Vector3 = s["tip"]
	for i in range((s["souls"] as Array).size()):
		var c: Dictionary = s["souls"][i]
		var cut := float(c["cut"])
		var out := t - cut
		var base := SpellSig.w3(c["from"], 0.25)
		var pull := (tip - base).normalized()
		var p := base
		if out < 0.0:
			# L'âme sort du corps en tremblant ; la ligne la retient à peine.
			var k := smoothstep(0.03, cut, t)
			p = base + Vector3.UP * 1.25 * k + pull * 0.55 * k * k + Vector3(0.06 * sin(t * 80.0 + float(i)) * k, 0.0, 0.0)
		else:
			if _once(s, "cut%d" % i, cut):
				_drops(c["from"], 8, 5.0, [Color(1.6, 1.2, 2.5), Color(2.1, 2.0, 2.4)], 0.12)
				fx._flash(base + Vector3.UP * 0.7, 1.3, Color("d8c0ff"), 0.12)
				f._shock_cam(0.2, 0.0, -0.25)
				Snd.sfx("ames_hit", -5.0, 0.9 + 0.07 * float(i), 0.04)
			var k := clampf(out / 0.36, 0.0, 1.0)
			var a := base + Vector3.UP * 1.25 + pull * 0.55
			p = a.lerp(tip, k * k) + Vector3(sin(k * PI) * (0.7 if i % 2 == 0 else -0.7), sin(k * PI) * 0.9, 0.0)
			if k < 1.0:
				f._spark(Vector2(p.x, -p.z), p.y + 0.3, Vector3(_r(-0.5, 0.5), _r(-0.3, 0.8), 0.0), Color(1.4, 1.0, 2.4) if i % 2 == 0 else Color(2.0, 1.9, 2.4), _r(0.08, 0.16), 0.4, 0.0, 0.5)
			elif _once(s, "home%d" % i, 0.0):
				fx._flash(tip, 1.5, Color("e0ccff"), 0.14)
				f._boost = maxf(f._boost, 0.35)
				for j in range(6):
					var d := Vector2.from_angle(TAU * float(j) / 6.0 + float(i))
					f._spark(Vector2(tip.x, -tip.z), tip.y, Vector3(d.x, d.y, 0.0) * 2.6, Color(1.7, 1.3, 2.5), 0.1, 0.35, 0.0, 1.0)
				Snd.sfx("ames_cast", -10.0, 1.3 + 0.08 * float(i), 0.03)
		c["pos"] = p
		c["k"] = clampf(out / 0.36, 0.0, 1.0)
		var h := _held(c["hook"])
		if h != null:
			h.visible = float(c["k"]) < 1.0
			h.position = p + Vector3(0.0, SpriteAtlas.height_m((c["u"] as Unit).sprite) * (c["u"] as Unit).scale * (2.2 - 0.4 * float(c["k"])) + 0.22, 0.03)


func _u_drain_ame(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var cam := f.arena.cam.global_transform.basis
	var g := _held(s["glass"])
	var mid := SpellSig.w3(pos + Vector2(0.0, 0.25), 0.0) + cam.y * 1.95
	s["mid"] = mid
	if g != null:
		var up := 1.0 - exp(-t * 14.0) * cos(t * 18.0)
		var turn := smoothstep(0.98, 1.26, t)
		var hop := sin(turn * PI) * 0.7
		var shake := smoothstep(1.26, 1.5, t) * 0.09 * sin(t * 95.0)
		g.visible = t < 1.52
		g.texture = NecroArt.get_tex("glass%d" % (clampi(int((t - 0.12) / 0.8 * 4.0), 0, 3) if turn < 0.5 else 0 if turn < 1.0 else 1))
		var a := PI * turn if turn < 0.5 else PI * (turn - 1.0)
		g.global_transform = Transform3D(Basis(cam.x * cos(a) + cam.y * sin(a), cam.y * cos(a) - cam.x * sin(a), cam.z).scaled(Vector3.ONE * maxf(0.01, up)), mid + cam.y * hop + cam.x * shake)
		var lit := 1.0 + 0.9 * smoothstep(1.26, 1.5, t)
		g.modulate = Color(lit, lit, lit * 1.1)
	for i in range(4):
		if _once(s, "tick%d" % i, 0.14 + 0.2 * float(i)):
			_jolt(pos, float(s["r"]) + 0.3, 0.35)
			f._shock_cam(0.16 + 0.05 * float(i), 0.0, 0.12)
			Snd.sfx("ames_hit", -5.0, 0.7 + 0.12 * float(i), 0.05)
	if _once(s, "flip", 1.0):
		Snd.sfx("forge_whoosh", -3.0, 0.8, 0.1)
	if _once(s, "break", 1.52):
		f._shock_cam(0.7, 0.0, 0.7)
		f._boost = maxf(f._boost, 0.8)
		f._gust(pos, 0.8)
		fx._flash(mid, 4.2, Color("dcc4ff"), 0.22)
		_jolt(pos, float(s["r"]) + 0.6, 0.9)
		sig.line("shock", {"pos": pos, "r": float(s["r"]) * 1.2, "dur": 0.5, "color": Color("dcc4ff")})
		for i in range(34):
			# Éclats de verre, d'os et de sable.
			var d := cam.x * _r(-1.0, 1.0) + cam.y * _r(-0.5, 1.0) + cam.z * _r(-0.3, 0.6)
			f._spark(Vector2(mid.x, -mid.z), mid.y + _r(-0.8, 0.8), d * 5.5, [Color(1.4, 0.9, 2.5), Color(2.2, 2.0, 2.5), Color(1.5, 1.42, 1.2)][i % 3], _r(0.09, 0.2), _r(0.5, 0.9), -8.0, 0.5)
		for i in range(7):
			sig.mover(FxArt.sprite("ghost", Color("d8c0ff")), mid, SpellSig.w3(Vector2(lerpf(0.7, BattleSim.W - 0.7, float(i) / 6.0), BattleSim.BARRIER_Y), 0.3), 0.34 + 0.03 * absf(float(i) - 3.0), {"scale": 0.95, "arc": 0.8,
				"trail": [Color("ffffff"), Color("b890ff"), Color(0.3, 0.1, 0.7, 0.0)], "trail_n": 26, "trail_size": 0.15})
		Snd.sfx("givre_boom", -3.0, 0.9, 0.1)
		Snd.sfx("ames_boom", -2.0, 0.9, 0.1)
	if _once(s, "heal", 1.9):
		f._barrier_glow(Color("c8b0ff"), 0.6)


func _u_chaine_ames(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var beads: Array = s["beads"]
	var n := beads.size()
	var clap := smoothstep(1.22, 1.42, t)
	s["turn"] = float(s["turn"]) + delta * (2.0 + 9.0 * smoothstep(0.05, 0.6, t) * (1.0 - 0.6 * smoothstep(0.7, 1.0, t)))
	var wide := r * (1.0 - 0.28 * smoothstep(0.1, 0.7, t)) * (1.0 - clap * 0.93)
	var fall := clampf(t / 0.08, 0.0, 1.0)
	var at: Array = []
	for i in range(n):
		var a := float(s["turn"]) + TAU * float(i) / float(n)
		var y := lerpf(1.7, 0.35, fall * fall) + 0.55 * smoothstep(0.15, 0.6, t) + 0.16 * sin(a * 3.0 + t * 9.0) * float(t > 0.1) + 1.0 * clap
		at.append(SpellSig.w3(pos + Vector2(cos(a), sin(a)) * wide, y))
		var b := _held(beads[i])
		if b == null:
			continue
		var lit_at := 0.72 + 0.026 * float(i)
		var lit := t >= lit_at
		b.visible = t < 1.42
		b.position = at[i]
		b.flip_h = sin(a) > 0.0
		b.scale = Vector3.ONE * (1.0 + 0.7 * exp(-maxf(0.0, t - lit_at) * 11.0) * float(lit))
		b.modulate = Color(1.75, 1.4, 1.9) if lit else Color.WHITE
		if _once(s, "lit%d" % i, lit_at):
			for j in range(3):
				f._puff(Vector2(at[i].x, -at[i].z), at[i].y, Vector3(_r(-0.5, 0.5), _r(1.0, 2.6), 0.0), _r(0.4, 0.65), 0.4, 0.02 * float(j), 0.0, "ombre", Color(1.4, 1.0, 1.7))
			Snd.sfx("ames_hit", -9.0, 0.7 + 0.05 * float(i), 0.02)
		if t < 0.75 and i % 2 == 0:
			f._spark(Vector2(at[i].x, -at[i].z), at[i].y, Vector3(0.0, _r(0.0, 0.7), 0.0), Color(1.3, 0.8, 2.4), _r(0.1, 0.18), 0.32, 0.0, 0.0)
	s["at"] = at
	for i in range(3):
		if _once(s, "whip%d" % i, 0.12 + 0.2 * float(i)):
			_jolt(pos, r + 0.4, 0.5)
			f._shock_cam(0.3, 0.7 if i % 2 == 0 else -0.7, 0.3)
			Snd.sfx("forge_whoosh", -5.0, 0.9 + 0.15 * float(i), 0.05)
	if _once(s, "clap", 1.42):
		f._shock_cam(0.85, 0.0, 0.9)
		f._boost = maxf(f._boost, 0.9)
		f._gust(pos, 0.9)
		f._flash_next = 0.22 * f._veil(Color("b07cff"))
		f.flash_col = Color("dcc4ff")
		_jolt(pos, r + 0.6, 1.1)
		sig.line("shock", {"pos": pos, "r": r * 1.25, "dur": 0.5, "color": Color("e8d8ff")})
		_ring_puffs(pos, 0.3, 24, "ombre", 1.05, 7.5)
		_drops(pos, 34, 8.5, [Color(1.5, 0.9, 2.5), Color(2.2, 2.0, 2.5), Color(0.5, 1.9, 1.8)], 0.16)
		for i in range(9):
			sig.mover(NecroArt.get_tex("bead"), SpellSig.w3(pos, 1.3), SpellSig.w3(Vector2(lerpf(0.6, BattleSim.W - 0.6, float(i) / 8.0), BattleSim.BARRIER_Y), 0.3), 0.4 + 0.03 * absf(float(i) - 4.0), {"scale": 0.8, "arc": 2.4,
				"trail": [Color("ffffff"), Color("b07cff"), Color(0.3, 0.1, 0.7, 0.0)], "trail_n": 20, "trail_size": 0.14})
		Snd.sfx("ames_boom", 0.0, 0.6, 0.1)
	if _once(s, "heal", 1.85):
		f._barrier_glow(Color("c8a8ff"), 0.8)


func _u_ames_damnees(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var base: Vector2 = s["base"]
	var r := float(s["r"])
	var n := _held(s["face"])
	var cam := f.arena.cam.global_transform.basis
	var cry := smoothstep(0.34, 0.5, t) * (1.0 - smoothstep(1.75, 2.0, t))
	if n != null:
		var up := (1.0 - exp(-t * 9.0) * cos(t * 11.0)) * (1.0 - smoothstep(2.3, 2.95, t))
		n.texture = NecroArt.get_tex("wail%d" % (0 if t < 0.32 or t > 2.0 else (1 if t < 0.42 or t > 1.85 else 2)))
		n.position = SpellSig.w3(base, -6.4 * (1.0 - up)) + Vector3(0.08 * cry * sin(t * 85.0), 0.05 * cry * sin(t * 63.0), 0.0)
		n.scale = Vector3(1.0 - 0.04 * cry, 1.0 + 0.09 * cry, 1.0)
		if t > 0.9:
			_see_through(n, base, delta)
	var mouth := SpellSig.w3(base, 0.0) + cam.y * 1.8 + cam.z * 0.3
	if _once(s, "cry", 0.4):
		f._shock_cam(0.8, 0.0, 0.7)
		f._rumble_left = 1.4
		fx._flash(mouth, 4.0, Color("d8d0ff"), 0.25)
		Snd.sfx("roar_dragon", -2.0, 1.5, 0.2)
		Snd.sfx("ames_boom", 0.0, 0.5, 0.1)
	while t >= float(s["next"]) and float(s["next"]) < 1.7:
		# Le torrent : trois damnés par bouffée.
		var k := float(s["next"])
		s["next"] = k + 0.055
		var to := pos + Vector2.from_angle(_rng.randf() * TAU) * r * sqrt(_rng.randf()) * 0.95
		to.y = maxf(to.y, BattleSim.BARRIER_Y + 0.5)
		sig.mover(FxArt.sprite("ghost", Color(["e4dcff", "a8f0e8", "b89aff"][_rng.randi() % 3])), mouth, SpellSig.w3(to, 0.15), _r(0.2, 0.34), {"scale": _r(1.3, 2.3), "arc": _r(-0.2, 1.0), "sway": 0.5, "grow": 1.3,
			"trail": [Color("ffffff"), Color("b8a8ff"), Color(0.25, 0.12, 0.6, 0.0)], "trail_n": 14, "trail_size": 0.17})
		f._puff(to, 0.1, Vector3(_r(-1.2, 1.2), _r(1.2, 3.0), 0.0), _r(0.6, 1.0), 0.45, 0.26, 0.0, "ombre", Color(1.2, 1.15, 1.6))
		if _rng.randf() < 0.4:
			_jolt(to, 1.0, 0.7)
	for i in range(6):
		if _once(s, "wave%d" % i, 0.62 + 0.19 * float(i)):
			sig.line("shock", {"pos": pos, "r": r * (0.7 + 0.1 * float(i)), "dur": 0.45, "color": Color("cfc4ff")})
			f._shock_cam(0.4, 0.5 if i % 2 == 0 else -0.5, 0.25)
			_jolt(pos, r, 0.45)
			Snd.sfx("ames_hit", -4.0, 0.55 + 0.05 * float(i), 0.05)
	if _once(s, "back", 1.95):
		# Repues, les âmes rejoignent la Barrière.
		for i in range(12):
			var a := TAU * float(i) / 12.0
			sig.mover(FxArt.sprite("ghost", Color("d8ccff")), SpellSig.w3(pos + Vector2(cos(a), sin(a)) * r * 0.7, 0.4), SpellSig.w3(Vector2(lerpf(0.5, BattleSim.W - 0.5, float((i * 5) % 12) / 11.0), BattleSim.BARRIER_Y), 0.3), _r(0.42, 0.62), {"scale": 1.3, "arc": _r(1.0, 2.6), "sway": 0.5,
				"trail": [Color("ffffff"), Color("a890ff"), Color(0.25, 0.1, 0.6, 0.0)], "trail_n": 18, "trail_size": 0.14})
		Snd.sfx("ames_cast", -2.0, 0.8, 0.1)
	if _once(s, "heal", 2.5):
		f._barrier_glow(Color("c8b0ff"), 1.0)


func _u_contagion(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var cells: Array = s["cells"]
	var g := 0 if t < 0.17 else (1 if t < 0.34 else (2 if t < 0.52 else 3))
	var since: float = t - [0.0, 0.17, 0.34, 0.52][g]
	for i in range(3):
		if _once(s, "split%d" % i, [0.17, 0.34, 0.52][i]):
			f._shock_cam(0.2 + 0.08 * float(i), 0.0, 0.15)
			Snd.sfx("poison_hit", -4.0, 0.8 + 0.2 * float(i), 0.03)
	for i in range(cells.size()):
		var c: Dictionary = cells[i]
		var n := _held(c["node"])
		if n == null:
			continue
		var lead: bool = i % ([8, 4, 2, 1][g] as int) == 0 # une seule goutte visible tant qu'elles ne font qu'une
		var way: Array = c["way"]
		var to: Vector2 = way[g]
		if g == 3 and c["u"] != null and (c["u"] as Unit).alive:
			to = (c["u"] as Unit).pos
		var hop := 0.2 if g == 3 else 0.1
		var k := clampf(since / hop, 0.0, 1.0)
		var p := (way[maxi(0, g - 1)] as Vector2).lerp(to, k)
		var size: float = [1.25, 0.95, 0.76, 0.62][g]
		var splitting := g < 3 and since > 0.11
		var pop := float(c["pop"])
		var swell := smoothstep(0.75, pop, t) * 0.75
		n.visible = lead and t < pop
		n.texture = NecroArt.get_tex("jelly1" if splitting else "jelly0")
		n.position = SpellSig.w3(p + Vector2(0.0, -0.08), sin(k * PI) * (1.3 if g == 3 else 0.45) + (0.25 if g == 3 and k >= 1.0 else 0.0))
		var wob := 0.14 * sin(t * 38.0 + float(i)) * exp(-since * 6.0) + 0.05 * sin(t * 26.0 + float(i)) * float(g == 3)
		n.scale = Vector3(1.0 + wob, 1.0 - wob, 1.0) * size * (1.0 + swell)
		if _once(s, "pop%d" % i, pop):
			_ring_puffs(p, 0.15, 7, "nature", 0.65, 3.2, Color(1.0, 1.15, 0.7))
			_drops(p, 10, 5.5, [Color(1.2, 1.9, 0.4), Color(0.5, 0.9, 0.2), Color(1.9, 2.2, 1.0)], 0.13)
			fx._flash(SpellSig.w3(p, 0.5), 1.4, Color("d8ff7a"), 0.12)
			_jolt(p, 0.8, 0.7)
			f._shock_cam(0.22, 0.0, 0.14)
			Snd.sfx("poison_boom", -9.0, 1.1 + 0.08 * float(i), 0.03)


func _u_peste(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var left := float(s["dur"]) - t
	var cam := f.arena.cam.global_transform.basis
	var doc := _held(s["doc"])
	var out := 1.0 - smoothstep(0.05, 0.5, left)
	# Un balancement par seconde : la peste gagne un cran à chaque bout de course.
	var swing := sin(t * PI) * 1.05 * smoothstep(0.1, 0.5, t)
	if doc != null:
		var up := (1.0 - exp(-t * 11.0) * cos(t * 14.0)) * (1.0 - out)
		doc.position = SpellSig.w3(pos + Vector2(-0.3, 0.8), -3.7 * (1.0 - up)) + Vector3(0.07 * swing, 0.05 * absf(sin(t * PI * 2.0)), 0.0)
		if t > 0.6:
			_see_through(doc, pos, delta)
		var px := doc.pixel_size
		s["hand"] = doc.position + cam.x * 17.5 * px + cam.y * 38.0 * px + cam.z * 0.05
	var hand: Vector3 = s["hand"]
	var bowl := hand + (cam.x * sin(swing) - cam.y * cos(swing)) * 1.05
	s["bowl"] = bowl
	var cen := _held(s["censer"])
	if cen != null:
		cen.visible = t > 0.12 and out < 0.6
		cen.position = bowl
	var at := Vector2(bowl.x, -bowl.z)
	s["acc"] = float(s["acc"]) + delta * 26.0
	while float(s["acc"]) >= 1.0 and out < 0.5:
		s["acc"] = float(s["acc"]) - 1.0
		f._puff(at, bowl.y, Vector3(_r(-0.4, 0.4) - cos(t * PI) * 0.9, _r(0.1, 0.9), 0.0), _r(0.3, 0.55), _r(0.5, 0.8), 0.0, 0.25, "nature", Color(1.0, 1.05, 0.6))
	if t >= 0.5 + float(s["toll"]) and left > 0.5:
		s["toll"] = int(s["toll"]) + 1
		_ring_puffs(pos, r * 0.35, 12, "nature", 0.85, 3.6, Color(1.0, 1.0, 0.62))
		sig.line("shock", {"pos": pos, "r": r, "dur": 0.55, "color": Color("d4f06a")})
		_jolt(pos, r, 0.45)
		f._shock_cam(0.2, signf(swing) * 0.5, 0.14)
		Snd.sfx("poison_hit", -7.0, 0.75, 0.1)
	for rat: Dictionary in s["rats"]:
		var n := _held(rat["node"])
		if n == null or t < float(rat["delay"]):
			continue
		var p: Vector2 = rat["pos"]
		var goal: Vector2 = rat["goal"]
		if p.distance_to(goal) < 0.15:
			var prey := f.arena.sim.enemies.filter(func(u: Unit) -> bool: return u.alive and u.pos.distance_to(pos) < r)
			goal = (prey[_rng.randi() % prey.size()] as Unit).pos + Vector2(_r(-0.2, 0.2), -0.12) if not prey.is_empty() and _rng.randf() < 0.3 else pos + Vector2.from_angle(_rng.randf() * TAU) * r * _r(0.6, 1.0)
			if left < 0.8:
				goal = pos + (p - pos).normalized() * r * 1.8
			rat["goal"] = goal
		var step := goal - p
		p += step.normalized() * minf(step.length(), float(rat["v"]) * (1.6 if left < 0.8 else 1.0) * delta)
		rat["pos"] = p
		n.visible = left > 0.12
		n.flip_h = step.x < 0.0
		n.texture = NecroArt.get_tex("rat%d" % (int(t * 14.0 + float(rat["delay"]) * 40.0) % 2))
		n.position = SpellSig.w3(p, 0.24 + 0.05 * absf(sin(t * 24.0 + float(rat["delay"]) * 50.0)))


func _u_pestilence(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pts: Array = s["pts"]
	var last := pts.size() - 1
	var bug := _held(s["bug"])
	var i := mini(int(t / 0.13), last) # saut en cours, de pts[i] à pts[i + 1]
	while int(s["hop"]) < i:
		s["hop"] = int(s["hop"]) + 1
		var h := int(s["hop"])
		var p: Vector2 = pts[h]
		ground(35, p, Vector2.ONE * 2.3, 1.7, Color("7a9a2a"), Color("e8f88a"), float(h) * 0.37)
		_drops(p, 12, 6.0, [Color(1.2, 1.7, 0.4), Color(0.95, 0.12, 0.16), Color(1.5, 1.4, 1.1)], 0.14)
		_ring_puffs(p, 0.15, 7, "nature", 0.6, 3.4, Color(1.0, 1.0, 0.65))
		fx._flash(SpellSig.w3(p, 0.5), 1.5, Color("e0ff8a"), 0.12)
		_jolt(p, 0.7, 1.0)
		f._shock_cam(0.3 + 0.03 * float(h), clampf((p.x - (pts[h - 1] as Vector2).x) * 0.5, -0.8, 0.8), 0.3)
		for j in range(3):
			# Sa nichée essaime à chaque morsure.
			sig.mover(NecroArt.get_tex("locust1"), SpellSig.w3(p, 0.4), SpellSig.w3(p + Vector2(_r(-1.4, 1.4), _r(-0.8, 1.2)), 0.1), _r(0.3, 0.5), {"scale": 0.3, "arc": _r(0.7, 1.5)})
		var u := _nearest(p)
		if u != null:
			(s["marks"] as Array).append([u, _float_sprite("skullmark", 1.0, 1.8), t + 0.06])
		Snd.sfx("betes_hit", -4.0, 1.0 + 0.07 * float(h), 0.03)
	_marks(s, t)
	if bug == null:
		return
	bug.visible = true
	var from: Vector2 = pts[i]
	var to: Vector2 = pts[i + 1] if i < last else from + Vector2(3.6 if from.x < 4.5 else -3.6, 2.5)
	var side := to.x - from.x
	if absf(side) > 0.15:
		bug.flip_h = side < 0.0
	var k := t / 0.13 - float(i)
	if i >= last:
		# Il se ramasse, puis s'envole hors de l'arène.
		var wait := t - 0.13 * float(last)
		k = clampf((wait - 0.22) / 0.42, 0.0, 1.0)
		bug.texture = NecroArt.get_tex("locust0" if wait < 0.22 else "locust1")
		bug.position = SpellSig.w3(from.lerp(to, k * k), 0.95 + 9.0 * k * k)
		bug.scale = Vector3(1.0, 1.0 - 0.22 * sin(clampf(wait / 0.22, 0.0, 1.0) * PI), 1.0)
		return
	bug.texture = NecroArt.get_tex("locust1" if k > 0.12 and k < 0.86 else "locust0")
	bug.position = SpellSig.w3(from.lerp(to, k), 0.8 + sin(k * PI) * 1.2)
	bug.scale = Vector3(1.0 + 0.12 * sin(k * PI), 1.0, 1.0) if k < 0.86 else Vector3(1.15, 0.8, 1.0)
	f._spark(from.lerp(to, k), bug.position.y, Vector3(_r(-0.4, 0.4), _r(-0.4, 0.4), 0.0), Color(1.2, 1.8, 0.4), _r(0.1, 0.18), 0.35, -1.0, 0.0)


func _u_pandemie(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var beat := maxf(0.0, float(s["beat"]) - delta * 4.5)
	for i in range(4):
		if _once(s, "beat%d" % i, [0.95, 1.2, 1.4, 1.55][i]):
			beat = 1.0
			f._shock_cam(0.25 + 0.1 * float(i), 0.0, 0.25)
			sig.line("shock", {"pos": pos, "r": 2.2 + 0.6 * float(i), "dur": 0.4, "color": Color("ff8aa0")})
			for c: Dictionary in s["nodes"]:
				if (c["u"] as Unit) != null:
					_jolt((c["u"] as Unit).pos, 0.4, 0.4)
			Snd.sfx("sang_hit", -3.0, 0.55 + 0.1 * float(i), 0.03)
	s["beat"] = beat
	var big := _held(s["big"])
	if big != null:
		var up := 1.0 - exp(-t * 13.0) * cos(t * 16.0)
		big.visible = t < 1.75
		big.texture = NecroArt.get_tex("virus%d" % (int(t * 13.0) % 3))
		big.position = SpellSig.w3(pos + Vector2(0.0, 0.5), 0.4 + 2.0 * up + 0.08 * sin(t * 6.0)) + Vector3(0.05 * smoothstep(1.3, 1.7, t) * sin(t * 95.0), 0.0, 0.0)
		big.scale = Vector3.ONE * maxf(0.01, up * (1.0 + 0.28 * beat + 0.2 * smoothstep(1.55, 1.75, t)))
		var lit := 1.0 + 0.5 * beat
		big.modulate = Color(lit, lit, lit)
	for i in range((s["nodes"] as Array).size()):
		var c: Dictionary = s["nodes"][i]
		var u: Unit = c["u"]
		if u != null and u.alive:
			c["pos"] = u.pos
		var p: Vector2 = c["pos"]
		var n := _held(c["node"])
		var k := t - float(c["at"])
		var tall := 0.75 + (SpriteAtlas.height_m(u.sprite) * u.scale if u != null and u.alive else 0.2)
		if _once(s, "got%d" % i, float(c["at"])):
			_drops(p, 6, 4.5, [Color(1.8, 0.4, 0.7), Color(1.3, 2.0, 0.4)], 0.12)
			fx._flash(SpellSig.w3(p, 0.6), 1.2, Color("e8ff7a"), 0.12)
			_jolt(p, 0.5, 0.7)
			Snd.sfx("poison_hit", -8.0, 0.9 + 0.06 * float(i), 0.02)
		if n != null and i > 0:
			n.visible = k > 0.0 and t < 1.75
			n.texture = NecroArt.get_tex("germ%d" % (int(t * 9.0 + float(i)) % 2))
			n.position = SpellSig.w3(p, tall + 0.06 * sin(t * 8.0 + float(i)))
			n.scale = Vector3.ONE * maxf(0.01, (1.0 + 1.2 * exp(-maxf(0.0, k) * 12.0)) * (1.0 + 0.5 * beat))
		if _once(s, "end%d" % i, 1.75):
			_ring_puffs(p, 0.2, 7 if i > 0 else 22, "nature" if i % 2 == 0 else "sang", 0.75 if i > 0 else 1.15, 3.6 if i > 0 else 7.5)
			_drops(p, 7 if i > 0 else 30, 6.0 if i > 0 else 9.0, [Color(1.9, 0.35, 0.65), Color(1.4, 2.1, 0.4), Color(2.1, 2.2, 1.3)], 0.15)
			fx._flash(SpellSig.w3(p, 0.8), 1.6 if i > 0 else 4.0, Color("ff9ab0"), 0.18)
			_jolt(p, 1.0, 1.0)
	if _once(s, "burst", 1.75):
		f._shock_cam(0.9, 0.0, 0.9)
		f._boost = 1.0
		f._gust(pos, 1.0)
		f._flash_next = 0.24 * f._veil(Color("ff4a6a"))
		f.flash_col = Color("ffd0c0")
		sig.line("shock", {"pos": pos, "r": 4.4, "dur": 0.55, "color": Color("ffc0c8")})
		Snd.sfx("poison_boom", 0.0, 0.55, 0.1)
		Snd.sfx("sang_boom", -2.0, 0.7, 0.1)


# ================================================================ dessin (MultiMesh des unités)

func draw(mm: MultiMesh, n: int, cap: int) -> int:
	for s in _scenes:
		var t := float(s["t"])
		match str(s["id"]):
			"nuee_mouches":
				n = _draw_flies(mm, n, cap, s)
			"condamnation", "abomination":
				n = _draw_chains(mm, n, cap, s)
			"liche":
				n = _draw_lich(mm, n, cap, s)
			"siphon_ame":
				for c: Dictionary in s["souls"]:
					var k := float(c["k"])
					if k >= 1.0 or n + 2 > cap:
						continue
					var p: Vector3 = c["pos"]
					var h := _held(c["hook"])
					n = _thread(mm, n, cap, s["tip"], (h.position if h != null else p) + Vector3(0.0, 0.3, 0.0), t / 0.05, -0.25 * float(k <= 0.0) * maxf(0.0, 1.0 - t * 3.0), 0.055, Color(0.8, 0.6, 1.6), Color(2.1, 2.0, 2.6), t)
					if n < cap:
						n = _shade(mm, n, c["u"], p, 1.75 - 0.6 * k, 1.75 + 0.45 * smoothstep(0.0, float(c["cut"]), t) - 0.5 * k, Color(1.7, 1.9, 4.2), 1.0)
			"drain_ame":
				if t < 1.02 and s.has("mid"):
					var top := (s["mid"] as Vector3) + fx.feel.arena.cam.global_transform.basis.y * 1.45
					for c: Array in s["souls"]:
						var u: Unit = c[0]
						n = _thread(mm, n, cap, SpellSig.w3(u.pos if u.alive else c[1], 0.4), top, (t - 0.08) / 0.18, 0.7, 0.085 * clampf((1.02 - t) / 0.2, 0.0, 1.0), Color(0.55, 0.22, 1.7), Color(1.9, 1.7, 2.6), t)
			"chaine_ames":
				if t < 1.42:
					var at: Array = s["at"]
					for i in range(at.size()):
						# Trois maillons entre deux grains.
						for j in range(1, 4):
							if n < cap:
								n = fx.feel._put(mm, n, SpriteAtlas.frame("px")["uv"], (at[i] as Vector3).lerp(at[(i + 1) % at.size()], float(j) / 4.0) - Vector3(0.0, 0.1, 0.0), 0.15 if j != 2 else 0.1, Color(1.5, 1.4, 1.8) if j != 2 else Color(0.45, 0.35, 0.7), 0)
			"peste":
				if t > 0.12 and float(s["dur"]) - t > 0.3:
					var a: Vector3 = s["hand"]
					for j in range(8):
						if n < cap:
							n = fx.feel._put(mm, n, SpriteAtlas.frame("px")["uv"], a.lerp(s["bowl"], float(j) / 8.5), 0.09 if j % 2 == 0 else 0.06, Color(1.4, 1.15, 0.4) if j % 2 == 0 else Color(0.6, 0.45, 0.2), 0)
			"pandemie":
				if t < 1.75:
					var all: Array = s["nodes"]
					var hub := SpellSig.w3((s["pos"] as Vector2) + Vector2(0.0, 0.5), 2.3)
					var b := float(s["beat"])
					for i in range(1, all.size()):
						var p := SpellSig.w3(all[i]["pos"], 0.7)
						var k := (t - float(all[i]["at"]) + 0.06) / 0.06
						if k > 0.0:
							n = _thread(mm, n, cap, SpellSig.w3(all[i - 1]["pos"], 0.7) if i > 1 else hub, p, k, 0.5, 0.12 + 0.06 * b, Color(1.0, 1.5, 0.25), Color(2.2, 2.4, 1.2), t)
						if t > 0.9 and i > 1:
							n = _thread(mm, n, cap, hub, p, (t - 0.9) / 0.12, 0.3, 0.08 + 0.07 * b, Color(1.6, 0.12, 0.35), Color(2.4, 0.9, 1.1), t)
			"lances_os":
				if s.has("star"):
					# Le pentacle, tendu de lance en lance.
					var k := (t - float(s["star"])) / 0.22
					var all: Array = s["lances"]
					var glow := clampf((2.3 - t) / 0.25, 0.0, 1.0)
					var tips: Array = s["tips"]
					for i in range(5):
						n = _thread(mm, n, cap, SpellSig.w3(all[i]["pos"], 2.7), SpellSig.w3(tips[i], 0.12), k, 0.0, 0.1 * clampf(2.6 - k, 0.0, 1.0), Color(1.4, 0.8, 2.5), Color(2.3, 2.1, 2.6), t)
						n = _thread(mm, n, cap, SpellSig.w3(tips[i], 0.12), SpellSig.w3(tips[(i + 2) % 5], 0.12), k - 0.7, 0.0, 0.15 * glow, Color(1.4, 0.8, 2.5), Color(2.3, 2.1, 2.6), t)
						n = _thread(mm, n, cap, SpellSig.w3(tips[i], 0.12), SpellSig.w3(tips[(i + 1) % 5], 0.12), k - 1.6, 0.0, 0.1 * glow, Color(1.1, 0.5, 2.2), Color(2.0, 1.6, 2.6), t)
			"moisson_sanglante":
				if t < 1.56:
					for p: Vector2 in s["veins"]:
						n = _thread(mm, n, cap, SpellSig.w3(p, 0.1), SpellSig.w3(s["pos"], 2.0), t / 0.25, 0.7, 0.21 + 0.09 * float(s["pump"]), Color(1.0, 0.06, 0.14), Color(2.1, 0.55, 0.55), t)
			"pacte_sang", "rituel_sang":
				var from := 0.9 if str(s["id"]) == "rituel_sang" else 0.88
				var q := t - from
				if q > 0.0 and q < 0.95:
					for b: Array in s["bound"]:
						var u: Unit = b[0]
						if u.alive:
							n = _thread(mm, n, cap, SpellSig.w3((s["pos"] as Vector2) + Vector2(0.62, -0.12), 1.1) if from < 0.9 else SpellSig.w3(s["pos"], 0.4), SpellSig.w3(u.pos, 0.45), q / 0.24, 0.5 if from < 0.9 else 1.5, 0.12 * clampf((0.95 - q) / 0.3, 0.0, 1.0), Color(1.3, 0.1, 0.18), Color(2.2, 0.8, 0.75), t)
	return n


## Double hélice de runes au-dessus du grimoire, et l'éclair vert qui la descend.
func _draw_lich(mm: MultiMesh, n: int, cap: int, s: Dictionary) -> int:
	var t := float(s["t"])
	var px: Rect2 = SpriteAtlas.frame("px")["uv"]
	var pos: Vector2 = s["pos"]
	var grow := smoothstep(0.28, 0.85, t)
	var out := smoothstep(1.5, 2.1, t)
	for i in range(int(96.0 * grow)):
		if n >= cap:
			return n
		var k := float(i / 2) / 48.0
		var a := t * 5.5 + k * 9.0 + PI * float(i % 2)
		var rr := (1.75 - 0.7 * k) * (1.0 + 1.6 * out)
		# Chaque rune : un bâton et un éclat décalé, trois tailles.
		var p := SpellSig.w3(pos + Vector2(cos(a), sin(a) * 0.75) * rr, 0.15 + 4.6 * k * grow)
		var c := Color(2.0, 2.4, 2.1) if (i * 7 + int(t * 12.0)) % 11 < 2 else Color(0.4, 1.9, 0.9)
		n = fx.feel._put(mm, n, px, p, (0.27 if i % 3 == 0 else 0.18) * (1.0 - out), c, 0)
	if s.has("bolt") and t - float(s["bolt_t"]) < 0.13:
		var pts: Array = s["bolt"]
		for j in range(pts.size() - 1):
			n = _thread(mm, n, cap, pts[j], pts[j + 1], 1.0, 0.0, 0.2, Color(0.5, 2.2, 1.1), Color(2.4, 2.6, 2.5), t)
	return n


## Fil de lumière ou de sang tiré de « a » à « b » : une pulsation claire y court ; « shot » de 0 à 1 le déploie.
func _thread(mm: MultiMesh, n: int, cap: int, a: Vector3, b: Vector3, shot: float, arc: float, size: float, c1: Color, c2: Color, t: float) -> int:
	if size < 0.02:
		return n
	var px: Rect2 = SpriteAtlas.frame("px")["uv"]
	var m := int(clampf(a.distance_to(b) / (size * 0.85), 4.0, 48.0))
	for j in range(int(float(m) * clampf(shot, 0.0, 1.0)) + 1):
		if n >= cap:
			return n
		var k := float(j) / float(m)
		var run := fposmod(k - t * 1.9, 1.0) > 0.8
		n = fx.feel._put(mm, n, px, a.lerp(b, k) + Vector3(0.0, sin(k * PI) * arc, 0.0), size * (1.35 if run else 1.0), c2 if run else c1, 0)
	return n


## Chaînes tendues entre le bord du sceau et chaque condamné : maillons clairs et sombres, puis elles cassent.
func _draw_chains(mm: MultiMesh, n: int, cap: int, s: Dictionary) -> int:
	var t := float(s["t"])
	var snap := float(s.get("snap", 1.4)) # elles cassent à cet instant
	if t > snap + 0.3:
		return n
	var px: Rect2 = SpriteAtlas.frame("px")["uv"]
	var shot := clampf(t / 0.1, 0.0, 1.0)
	var slack := maxf(0.0, t - snap) * 4.0
	for c: Array in s["chained"]:
		if c[0] != null and not (c[0] as Unit).alive and t > 0.4:
			continue
		var a := SpellSig.w3(c[1], 0.05)
		var b: Vector3 = SpellSig.w3((c[0] as Unit).pos, 0.45) if c[0] != null else c[2]
		var m := int(clampf(a.distance_to(b) / 0.17, 4.0, 34.0))
		for j in range(int(float(m) * shot)):
			if n >= cap:
				return n
			var k := float(j) / float(m)
			var p := a.lerp(b, k)
			p.y = maxf(0.05, p.y + 0.05 * sin(t * 60.0 + float(j)) * float(t < 0.7) - slack * sin(k * PI))
			n = fx.feel._put(mm, n, px, p, 0.15 if j % 2 == 0 else 0.1, Color(1.25, 1.2, 1.35) if j % 2 == 0 else Color(0.32, 0.28, 0.4), 0)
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
