class_name NecroSig2
extends NecroSig
## Sorts du Nécromancien animés sur mesure, suite : os, maléfices, nécropole, sang et ténèbres. Mêmes règles que NecroSig,
## avec une fonction de plus par scène : _d_<sort> dessine ses petits éléments (fils, tiges, os en vol) dans le MultiMesh commun.
## Images : NecroArt2 ; décors de sol et panneaux : shaders/spell_ground2.gdshader.

const ART2 := {"eclat_os": ["star", "tusk"], "pique_os": ["tusk"], "prison_os": ["bar0", "bar1", "bar2", "lock0", "lock1", "nskull1"], "tempete_os": [],
	"affaiblissement": ["puppet", "weakmark"], "malediction": ["doll0", "doll1", "pin", "skullmark"], "fletrissure": ["rose0", "rose1", "rose2"], "sceau_faiblesse": ["stamp", "weakmark"],
	"tombe_ouverte": ["digger0", "digger1", "digger2", "headstone", "lantern"], "terre_morts": ["bloom0", "bloom1"], "ossuaire": ["wall", "nskull0", "nskull1"],
	"sang_bouillant": ["cauldron", "bubble"], "transfusion": ["syringe0", "syringe1", "syringe2", "syringe3", "bigdrop"], "calice_sang": ["grail", "bigdrop", "crown0", "crown1", "crown2"],
	"ocean_sang": ["whale", "crown0", "crown1", "crown2"], "trait_tenebreux": ["quill"], "vague_ombre": ["wave0", "wave1", "wave2"], "orbe_neant": [], "nova_ombre": ["core", "spike"], "nuit_eternelle": []}
const DIRT := [Color(0.3, 0.22, 0.22), Color(0.46, 0.34, 0.3), Color(0.2, 0.15, 0.17)]
const IVORY := [Color(1.5, 1.42, 1.2), Color(1.1, 1.0, 0.85), Color(0.32, 0.28, 0.32)]
const RED := [Color(1.6, 0.16, 0.24), Color(0.9, 0.05, 0.12), Color(2.0, 0.7, 0.7)]
const DARK := [Color(1.3, 0.75, 2.2), Color(0.1, 0.06, 0.16), Color(2.1, 1.9, 2.4)]


func _prepare() -> void:
	super()
	var any := false
	for c in fx.feel.arena.sim.casters:
		for id in c.spells:
			for art: String in ART2.get(str(id), []):
				NecroArt.get_tex(art)
			any = any or ART2.has(str(id))
	if any:
		ground(40, Vector2(4.5, 8.0), Vector2.ONE * 0.02, 0.2, Color.BLACK, Color.BLACK)


func draw(mm: MultiMesh, n: int, cap: int) -> int:
	n = super(mm, n, cap)
	for s in _scenes:
		var m := "_d_" + str(s["id"])
		if has_method(m):
			n = int(call(m, mm, n, cap, s, float(s["t"])))
	return n


# ================================================================ outils

func _cam() -> Basis:
	return fx.feel.arena.cam.global_transform.basis


## Rebond amorti de 0 à 1.
func _pop(t: float, stiff: float = 12.0) -> float:
	return 0.0 if t <= 0.0 else 1.0 - exp(-t * stiff) * cos(t * stiff * 1.35)


## Panneau animé par le shader de sol, mais face caméra.
func _panel(mode: int, at: Vector3, size: Vector2, dur: float, c1: Color, c2: Color, power: float = 1.0) -> MeshInstance3D:
	var mi := ground(mode, Vector2.ZERO, size, dur, c1, c2, power)
	(mi.material_override as ShaderMaterial).render_priority = 1
	_aim(mi, at, 1.0)
	return mi


func _aim(mi: Variant, at: Vector3, k: float) -> void:
	if is_instance_valid(mi):
		var b := _cam()
		(mi as MeshInstance3D).global_transform = Transform3D(Basis(b.x, b.z, -b.y) * maxf(0.01, k), at)


## Sprite libre que _turn oriente dans le plan de l'écran ; « pivot » en pixels depuis le milieu de l'image.
func _blade(art: String, scale: float, dur: float, pivot: Vector2 = Vector2.ZERO) -> Sprite3D:
	var spr := _float_sprite(art, scale, dur)
	spr.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	spr.double_sided = true
	spr.offset = pivot
	return spr


func _turn(n: Sprite3D, at: Vector3, a: float, k: Vector2 = Vector2.ONE) -> void:
	if n == null:
		return
	var b := _cam()
	n.visible = true
	n.global_transform = Transform3D(Basis((b.x * cos(a) + b.y * sin(a)) * maxf(0.01, k.x), (b.y * cos(a) - b.x * sin(a)) * maxf(0.01, k.y), b.z), at)


## La scène de ce sort dont le projectile vole encore.
func _flying(id: String) -> Dictionary:
	for s in _scenes:
		if str(s["id"]) == id and float(s["hit"]) < 0.0:
			return s
	return {}


## Coup sourd : secousse, sursaut, onde et volutes.
func _slam(pos: Vector2, r: float, force: float, col: Color, pal: String, cols: Array) -> void:
	fx.feel._shock_cam(force, 0.0, force)
	fx.feel._boost = maxf(fx.feel._boost, force * 0.8)
	fx.feel._gust(pos, force)
	_jolt(pos, r + 0.3, force * 1.2)
	sig.line("shock", {"pos": pos, "r": r * 1.1, "dur": 0.45, "color": col})
	_ring_puffs(pos, r * 0.25, 8 + int(14.0 * force), pal, 0.6 + 0.5 * force, 3.0 + 4.0 * force)
	_drops(pos, 10 + int(20.0 * force), 4.0 + 4.0 * force, cols, 0.15)


func _dot(mm: MultiMesh, n: int, cap: int, p: Vector3, size: float, c: Color) -> int:
	return fx.feel._put(mm, n, SpriteAtlas.frame("px")["uv"], p, size, c, 0) if n < cap else n


# ================================================================ Os

## Éclat d'os : une étoile de fémurs file en tournoyant, scie sa proie sur place, puis éclate en couronne de défenses.
func s_eclat_os(ph: String, e: Dictionary) -> bool:
	if ph == "shot":
		_start("eclat_os", e, 2.3, {"from": _tip(e), "fly": float(e["dur"]), "hit": -1.0, "star": _blade("star", 1.0, 2.3), "shards": []})
		Snd.sfx("hache_proj", -4.0, 1.2, 0.05)
		return true
	if ph != "explosion":
		return false
	var s := _flying("eclat_os")
	if not s.is_empty():
		s["hit"] = s["t"]
	ground(40, e["pos"], Vector2.ONE * float(e["r"]) * 2.4, 1.9, Color("b8b0a0"), Color("ffc890"))
	fx._flash(SpellSig.w3(e["pos"], 0.7), 2.0, Color("fff0d8"), 0.12)
	return true


func _u_eclat_os(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var to := SpellSig.w3(pos, 0.8)
	var star := _held(s["star"])
	var hit := float(s["hit"])
	if hit < 0.0:
		var k := minf(1.0, t / float(s["fly"]))
		var at := (s["from"] as Vector3).lerp(to, k) + Vector3(0.0, sin(k * PI) * 1.1, 0.0)
		_turn(star, at, -t * 36.0, Vector2.ONE * (0.55 + 0.45 * k))
		for i in range(2):
			f._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-1.0, 1.0), _r(-0.5, 1.0), 0.0), IVORY[i], _r(0.08, 0.15), 0.3, 0.0, 0.5)
		return
	var h := t - hit
	if h < 0.5:
		# Elle scie : gerbe d'esquilles à la tangente, et la proie tressaute.
		_turn(star, to + Vector3(0.07 * sin(h * 95.0), 0.1 * absf(sin(h * 47.0)), 0.0), -t * 46.0, Vector2.ONE * (1.15 + 0.4 * exp(-h * 12.0) + 0.3 * smoothstep(0.35, 0.5, h)))
		for i in range(4):
			f._spark(pos + Vector2(_r(-0.5, 0.5), -0.1), _r(0.3, 0.9), Vector3(_r(2.0, 7.0) * (1.0 if i % 2 == 0 else -0.6), _r(1.0, 6.0), _r(0.0, 2.0)), [Color(2.2, 1.6, 0.7), IVORY[0], IVORY[1], Color(2.2, 2.0, 1.6)][i], _r(0.06, 0.14), _r(0.3, 0.5), -12.0, 0.4)
		if int(h * 12.0) != int(s.get("bite", -1)):
			s["bite"] = int(h * 12.0)
			_jolt(pos, float(s["r"]), 0.5)
			f._shock_cam(0.22, 0.3 if int(s["bite"]) % 2 == 0 else -0.3, 0.12)
			Snd.sfx("os_hit", -8.0, 1.3 + 0.08 * float(s["bite"]), 0.02)
		return
	if not s.has("burst"):
		s["burst"] = true
		if star != null:
			star.visible = false
		_slam(pos, float(s["r"]), 0.55, Color("fff4dc"), "physique", IVORY)
		Snd.sfx("os_boom", 0.0, 1.0, 0.1)
		for i in range(9):
			var a := TAU * float(i) / 9.0 + 0.2
			(s["shards"] as Array).append([_blade("tusk", _r(0.3, 0.42), 1.8, Vector2(0.0, 37.0)), Vector2.from_angle(a), a])
	for c: Array in s["shards"]:
		var n := _held(c[0])
		var d: Vector2 = c[1]
		var k := clampf((h - 0.5) / 0.15, 0.0, 1.0)
		var out := clampf((float(s["dur"]) - t) / 0.25, 0.0, 1.0)
		if n != null:
			n.flip_h = d.x < 0.0
		var at := pos + d * float(s["r"]) * k
		_turn(n, SpellSig.w3(at, 1.1 * sin(k * PI) - 0.1), -d.x * 0.75 - t * 30.0 * float(k < 1.0) + 0.18 * sin(h * 60.0) * exp(-(h - 0.65) * 9.0) * float(k >= 1.0), Vector2(1.0, out))


## Pique d'os : des défenses crèvent la colonne en crescendo, chacune plus haute que la précédente.
func s_pique_os(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	ground(41, Vector2(x, (y0 + y1) * 0.5), Vector2(float(e["w"]) * 3.0, y1 - y0), 1.95, Color("8a4af0"), Color("fff0d8"))
	var tusks: Array = []
	for i in range(13):
		var u := float(i) / 12.0
		var n := _blade("tusk", lerpf(0.4, 1.12, u), 1.95, Vector2(0.0, 37.0))
		n.flip_h = i % 2 == 0
		tusks.append([n, Vector2(x + (0.2 if i % 2 == 0 else -0.2), lerpf(y0 + 0.7, y1 - 0.6, pow(u, 0.92))), 0.4 * pow(u, 0.92), 1.0 if i % 2 == 0 else -1.0])
	_start("pique_os", {"pos": Vector2(x, y0), "r": float(e["w"])}, 1.95, {"tusks": tusks})
	fx.feel._rumble_left = 0.45
	return true


func _u_pique_os(s: Dictionary, t: float, _delta: float) -> void:
	var all: Array = s["tusks"]
	for i in range(all.size()):
		var c: Array = all[i]
		var k := t - float(c[2])
		if k < 0.0:
			continue
		var at: Vector2 = c[1]
		if _once(s, "up%d" % i, float(c[2])):
			_drops(at, 7, 4.0 + 0.35 * float(i), [DIRT[0], IVORY[0], DIRT[1]], 0.15)
			_jolt(at, 0.9, 0.7 + 0.04 * float(i))
			fx.feel._shock_cam(0.12 + 0.04 * float(i), 0.25 * float(c[3]), 0.06 + 0.04 * float(i))
			Snd.sfx("os_hit", -8.0 + 0.5 * float(i), 1.75 - 0.09 * float(i), 0.02)
			if i == all.size() - 1:
				_slam(at, 1.6, 0.75, Color("fff4dc"), "physique", IVORY)
				Snd.sfx("os_boom", 0.0, 0.7, 0.1)
		var out := smoothstep(1.35 + 0.02 * float(i), 1.6 + 0.02 * float(i), t)
		_turn(_held(c[0]), SpellSig.w3(at, -0.1), float(c[3]) * (-0.2 + 0.12 * exp(-k * 7.0) * sin(k * 34.0)), Vector2(1.0, _pop(k, 17.0) * (1.0 - out)))


## Prison d'os : dix côtes se referment en cage, deux cercles les lient, un cadenas à tête de mort claque ; les jours se comptent à la craie.
func s_prison_os(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(42, pos, Vector2.ONE * r * 2.25, 3.1, Color("e84a5a"), Color("f4ecd8"))
	var ribs: Array = []
	for i in range(10):
		var a := TAU * (float(i) + 0.5) / 10.0
		var kind := 0 if absf(cos(a)) > 0.8 else (1 if absf(cos(a)) > 0.3 else 2)
		var n := _float_sprite("bar%d" % kind, 1.0, 3.1)
		n.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		n.double_sided = true
		n.pixel_size = r / 30.0
		n.flip_h = cos(a) > 0.0
		n.offset = Vector2((float(n.texture.get_width()) * 0.5 - 5.0) * (-1.0 if n.flip_h else 1.0), 28.0)
		n.modulate = Color.WHITE * (0.72 if sin(a) > 0.2 else 1.0)
		n.modulate.a = 1.0
		ribs.append([n, a])
	_start("prison_os", e, 3.1, {"ribs": ribs, "lock": _float_sprite("lock0", 0.85, 3.1), "top": _float_sprite("nskull1", 1.9, 3.1), "tall": 3.2})
	Snd.sfx("os_cast", 0.0, 0.8, 0.1)
	return true


func _u_prison_os(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var tall := float(s["tall"])
	var fall := smoothstep(2.55, 2.85, t)
	var rattle := absf(sin(t * 5.2)) * float(t > 0.5 and t < 2.4)
	for i in range(10):
		var c: Array = s["ribs"][i]
		var n := _held(c[0])
		var a := float(c[1])
		var up := _pop(t - 0.018 * float(i), 15.0)
		if n == null or up <= 0.0:
			continue
		if _once(s, "rib%d" % i, 0.018 * float(i)):
			_drops(pos + Vector2.from_angle(a) * r, 4, 4.0, DIRT, 0.13)
		var y := Vector3(0.0, tall, r * sin(a)).lerp(Vector3(cos(a) * tall, tall * 0.25, -sin(a) * tall), fall) / (54.0 * n.pixel_size)
		n.visible = t < 2.98
		n.global_transform = Transform3D(Basis(Vector3.RIGHT, y * maxf(0.02, up), Vector3.BACK), SpellSig.w3(pos + Vector2.from_angle(a) * r, 0.0) + Vector3(0.035 * rattle * sin(t * 90.0 + a * 3.0), 0.0, 0.0))
	var top := _held(s["top"])
	if top != null:
		top.visible = t > 0.16
		top.position = SpellSig.w3(pos, tall + 0.15 - 9.0 * maxf(0.0, t - 2.55) * maxf(0.0, t - 2.55) + 2.0 * exp(-(t - 0.16) * 22.0))
	var lock := _held(s["lock"])
	if lock != null:
		var drop := clampf((t - 0.24) / 0.12, 0.0, 1.0)
		var off := maxf(0.0, t - 2.5)
		lock.visible = t > 0.24 and t < 2.95
		lock.texture = NecroArt.get_tex("lock1" if off > 0.0 else "lock0")
		lock.position = SpellSig.w3(pos + Vector2(0.0, -r - 0.05), 1.15 + 3.2 * (1.0 - drop) * (1.0 - drop) + 2.5 * off - 9.0 * off * off) + Vector3(0.06 * rattle * sin(t * 60.0), 0.0, 0.0)
	if _once(s, "shut", 0.36):
		_slam(pos, r, 0.6, Color("fff4dc"), "physique", IVORY)
		Snd.sfx("trap_snap", 2.0, 0.6, 0.1)
		Snd.sfx("forge_strike", -3.0, 0.7, 0.1)
	for k in range(4):
		if _once(s, "shake%d" % k, 0.75 + 0.45 * float(k)):
			_jolt(pos, r, 0.4)
			Snd.sfx("sw_rattle", -7.0, 0.9 + 0.1 * float(k), 0.05)
	if _once(s, "free", 2.55):
		_ring_puffs(pos, r * 0.8, 16, "physique", 0.8, 2.6)
		Snd.sfx("rubble", -3.0, 1.1, 0.1)


func _d_prison_os(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t < 0.3 or t > 2.55:
		return n
	var pos: Vector2 = s["pos"]
	for h: Array in [[0.3, 0.955], [0.62, 0.785]]:
		var k := clampf((t - 0.3) / 0.08, 0.0, 1.0)
		for i in range(int(36.0 * k)):
			var a := TAU * float(i) / 36.0 - PI * 0.5
			n = _dot(mm, n, cap, SpellSig.w3(pos + Vector2(cos(a) * float(h[1]), sin(a) * (1.0 - float(h[0]))) * float(s["r"]), float(s["tall"]) * float(h[0])), 0.17, (Color(0.75, 0.72, 0.85) if i % 3 != 0 else Color(1.6, 1.55, 1.7)) * (0.6 if sin(a) > 0.2 else 1.0))
	return n


## Tempête d'os : une vraie tornade ; fémurs et crânes y tournent en étages, elle erre dans la zone, puis lâche tout.
func s_tempete_os(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var dur := float(e["dur"])
	ground(43, e["pos"], Vector2.ONE * float(e["r"]) * 2.1, dur, Color("9a8a90"), Color("fff0d8"))
	_start("tempete_os", e, dur + 0.5, {"end": dur, "at": e["pos"]})
	Snd.sfx("tempete_boom", -2.0, 0.8, 0.2)
	return true


func _u_tempete_os(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var end := float(s["end"])
	var at := pos + Vector2(sin(t * 1.9), sin(t * 2.7 + 0.6) * 0.7) * r * 0.38 * smoothstep(0.2, 0.9, t)
	s["at"] = at
	if t < end:
		s["acc"] = float(s["acc"]) + delta * 40.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			var d := Vector2.from_angle(_rng.randf() * TAU)
			var v := (d.orthogonal() * 1.3 - d * 0.7) * 5.0
			f._spark(at + d * r * _r(0.5, 1.0), _r(0.05, 0.4), Vector3(v.x, _r(0.5, 3.0), -v.y), DIRT[_rng.randi() % 3] if _rng.randf() < 0.6 else IVORY[0], _r(0.08, 0.17), 0.5, 0.0, 0.3)
		if t >= 0.3 + 0.42 * float(s.get("beat", 0)):
			s["beat"] = int(s.get("beat", 0)) + 1
			_jolt(at, r * 0.7, 0.6)
			f._shock_cam(0.22, 0.4 * sin(t * 5.0), 0.1)
			Snd.sfx("sw_rattle" if int(s["beat"]) % 2 == 0 else "os_hit", -8.0, _r(0.8, 1.2), 0.05)
	elif _once(s, "burst", end):
		_slam(at, r, 0.85, Color("fff4dc"), "physique", IVORY)
		Snd.sfx("os_boom", 1.0, 0.8, 0.1)
		for i in range(8):
			var d := Vector2.from_angle(TAU * float(i) / 8.0 + 0.3)
			sig.mover(FxArt.sprite("bone", Color("e8e4d8")), SpellSig.w3(at, 2.0), SpellSig.w3(at + d * r * 1.15, 0.2), 0.35, {"scale": 2.0, "frames": sig.spin_frames("bone", Color("e8e4d8")), "spin": 0.03, "arc": 1.6})


func _d_tempete_os(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var feel := fx.feel
	var over := maxf(0.0, t - float(s["end"]))
	if over > 0.28:
		return n
	var at: Vector2 = s["at"]
	var r := float(s["r"])
	var grow := smoothstep(0.0, 0.55, t)
	var femur: Rect2 = SpriteAtlas.frame("femur")["uv"]
	var skull: Rect2 = SpriteAtlas.frame("tete_os")["uv"]
	# Le corps de la tornade : volutes de poussière sombre, en entonnoir.
	for i in range(54):
		if n >= cap:
			return n
		var k := float(i) / 53.0
		var a := t * (13.0 - 6.5 * k) + float(i) * 2.4
		var wide := (0.22 + r * 0.62 * pow(k, 1.35)) * (1.0 + over * 6.0)
		var c := at + Vector2(sin(t * 3.1 - k * 3.0), 0.0) * 0.45 * k
		var p := SpellSig.w3(c + Vector2(cos(a), sin(a) * 0.8) * wide * 0.8, 0.15 + 5.6 * k * grow)
		n = feel._put(mm, n, SpriteAtlas.frame("bouffee", "physique", 2 + i % 2)["uv"], p, (0.6 + 1.1 * k) * grow * (1.0 - over * 3.0), Color(0.62, 0.55, 0.62) * (0.55 if sin(a) > 0.0 else 1.0), i * 7 + int(t * 20.0))
	for i in range(64):
		if n >= cap:
			return n
		var k := fposmod(float(i) * 0.0157 + t * 0.09, 1.0)
		var a := t * (14.0 - 7.0 * k) + float(i) * 2.17
		var wide := (0.35 + r * 0.92 * pow(k, 1.25)) * (1.0 + over * 11.0)
		var c := at + Vector2(sin(t * 3.1 - k * 3.0), 0.0) * 0.45 * k
		var p := SpellSig.w3(c + Vector2(cos(a), sin(a) * 0.8) * wide, 0.2 + 5.5 * k * grow)
		var head := i % 7 == 0
		var lit := 0.62 if sin(a) > 0.0 else 1.12
		n = feel._put(mm, n, skull if head else femur, p, ((0.85 if i % 14 == 0 else 0.62) if head else 0.52 + 0.25 * k) * grow, Color(lit, lit, lit), int(t * (5.0 if head else 26.0) + float(i) * 5.0) if not head else int(3.0 * sin(t * 9.0 + float(i))))
	return n


# ================================================================ Maléfices

## Affaiblissement : le Marionnettiste ; des fils tombent sur les ennemis, il les fait danser, puis les coupe.
func s_affaiblissement(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(44, pos, Vector2.ONE * r * 2.3, 2.1, Color("7a3ad8"), Color("e8d0ff"))
	var prey := _caught(pos, r, 7)
	prey.sort_custom(func(a: Array, b: Array) -> bool: return (a[1] as Vector2).x < (b[1] as Vector2).x) # les fils ne se croisent pas
	var s := _start("affaiblissement", e, 2.4, {"hand": _blade("puppet", 0.86, 1.8), "prey": prey, "bar": SpellSig.w3(pos, 9.0), "tilt": 0.0, "mark_art": "weakmark"})
	_mark(s, pos, r + 0.3, 1.0)
	Snd.sfx("malefice_cast", 0.0, 1.2, 0.1)
	return true


func _u_affaiblissement(s: Dictionary, t: float, _delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var play := smoothstep(0.24, 0.32, t) * (1.0 - smoothstep(0.88, 0.96, t))
	var tilt := 0.34 * sin((t - 0.28) * 17.0) * play - 0.5 * smoothstep(0.95, 1.05, t) * (1.0 - smoothstep(1.1, 1.3, t))
	var away := maxf(0.0, t - 1.2)
	var bar := SpellSig.w3(pos, 3.5 + 6.0 * exp(-t * 16.0) + 0.28 * absf(sin((t - 0.28) * 17.0)) * play + 26.0 * away * away)
	s["bar"] = bar
	s["tilt"] = tilt
	_turn(_held(s["hand"]), bar, tilt)
	for i in range(4):
		if _once(s, "pull%d" % i, 0.3 + 0.16 * float(i)):
			# Une main tire, puis l'autre : la moitié des pantins saute à chaque fois.
			for j in range((s["prey"] as Array).size()):
				var u: Unit = s["prey"][j][0]
				if j % 2 == i % 2 and u.alive:
					f._react[u.id] = [Vector2(0.4 if i % 2 == 0 else -0.4, 0.2), 1.1 if u.role != "boss" else 0.3, 0.0, false]
			Snd.sfx("sw_ping", -8.0, 0.7 + 0.12 * float(i), 0.02)
	if _once(s, "cut", 0.96):
		_slam(pos, float(s["r"]), 0.5, Color("e0c0ff"), "ombre", DARK)
		fx._flash(bar - Vector3(0.0, 1.0, 0.0), 3.0, Color("f4e8ff"), 0.1)
		Snd.sfx("lame_hit", 0.0, 1.3, 0.1)


func _d_affaiblissement(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	if t < 0.1 or t > 1.35:
		return n
	var b := _cam()
	var tilt := float(s["tilt"])
	var prey: Array = s["prey"]
	for j in range(prey.size()):
		var u: Unit = prey[j][0]
		var side := (float(j) + 0.5) / float(prey.size()) * 2.0 - 1.0
		var top := (s["bar"] as Vector3) + (b.x * cos(tilt) + b.y * sin(tilt)) * side * 1.75 - b.y * 0.72 * cos(tilt) + b.z * 0.05
		var foot := SpellSig.w3(u.pos if u.alive else prey[j][1], SpriteAtlas.height_m(u.sprite) * u.scale)
		var cutoff := clampf((t - 0.96) / 0.25, 0.0, 1.0)
		if cutoff > 0.0:
			foot = foot.lerp(top - Vector3(0.0, 1.2, 0.0), cutoff) + Vector3(0.3 * sin(t * 22.0 + float(j)), 0.0, 0.0)
		n = _thread(mm, n, cap, top, foot, (t - 0.1) / 0.13, 0.25 * sin(t * 30.0 + float(j)) * float(t < 0.96), 0.075, Color(1.15, 0.95, 1.5), Color(2.3, 2.1, 2.5), t)
	return n


## Malédiction : une poupée vaudou géante ; à chaque aiguille plantée, toute la zone hurle avec elle.
func s_malediction(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(45, pos, Vector2.ONE * r * 2.15, 2.7, Color("c02a4a"), Color("fff0dc"))
	fx._light(SpellSig.w3(pos, 1.8), Color("ff5a80"), r * 2.2, 5.0, 2.2, 6.0)
	var pins: Array = []
	for i in range(3):
		pins.append(_blade("pin", 1.15, 2.3, Vector2(28.0, 0.0)))
	var s := _start("malediction", e, 2.7, {"doll": _face("doll0", pos + Vector2(0.0, 0.2), 0.92, 2.7), "pins": pins, "stab": -9.0})
	_mark(s, pos, r, 0.98)
	Snd.sfx("malefice_cast", 0.0, 0.7, 0.1)
	return true


func _u_malediction(s: Dictionary, t: float, _delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var doll := _held(s["doll"])
	if doll == null:
		return
	var b := _cam()
	var hurt := t - float(s["stab"])
	var jig := exp(-hurt * 9.0) * float(hurt >= 0.0)
	var out := smoothstep(1.95, 2.15, t)
	doll.position = SpellSig.w3(pos + Vector2(0.0, 0.2), -3.8 * (1.0 - _pop(t, 11.0))) + Vector3(0.14 * jig * sin(t * 80.0), 0.0, 0.0)
	doll.scale = Vector3(1.0 + 0.22 * jig + 0.06 * sin(t * 24.0) * float(t > 1.0), maxf(0.01, (1.0 - 0.2 * jig) * (1.0 - out)), 1.0)
	doll.texture = NecroArt.get_tex("doll1" if jig > 0.35 or t > 0.98 else "doll0")
	var ps := doll.pixel_size
	for i in range(3):
		# Cœur, tête, ventre : elles arrivent de droite, de gauche et d'en haut.
		var when: float = [0.42, 0.68, 0.94][i]
		var a: float = [0.45, PI - 0.4, PI * 0.5 - 0.25][i]
		var spot: Vector2 = [Vector2(2, 25), Vector2(-5, 46), Vector2(3, 58)][i]
		var k := clampf((t - when + 0.16) / 0.16, 0.0, 1.0)
		var n := _held(s["pins"][i])
		if n == null or k <= 0.0:
			continue
		var d := b.x * cos(a) + b.y * sin(a)
		var at := doll.position + b.x * spot.x * ps + b.y * spot.y * ps * doll.scale.y + b.z * 0.12
		_turn(n, at + d * 6.0 * (1.0 - k * k) + d * 0.12 * sin(t * 70.0) * exp(-(t - when) * 8.0) * float(k >= 1.0), a, Vector2.ONE * (1.0 - out))
		if _once(s, "stab%d" % i, when):
			s["stab"] = t
			f._shock_cam(0.4 + 0.15 * float(i), [-0.7, 0.7, 0.0][i], 0.35 + 0.15 * float(i))
			f._boost = maxf(f._boost, 0.5)
			_jolt(pos, float(s["r"]) + 0.3, 0.7 + 0.2 * float(i))
			fx._flash(at, 2.6, Color("ff8a9a"), 0.12)
			sig.line("shock", {"pos": pos, "r": float(s["r"]) * (0.7 + 0.2 * float(i)), "dur": 0.4, "color": Color("ff5a78")})
			for j in range(12):
				f._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-3.5, 3.5), _r(0.5, 4.5), 0.5), [RED[0], RED[2], Color(1.3, 1.0, 0.6)][j % 3], _r(0.08, 0.16), 0.55, -11.0, 0.3)
			Snd.sfx("lame_hit", -3.0, 0.9 + 0.2 * float(i), 0.03)
			Snd.sfx("malefice_hit", -2.0, 0.8 + 0.15 * float(i), 0.03)
	if _once(s, "curse", 1.0):
		_slam(pos, float(s["r"]), 0.7, Color("ff6a8a"), "sang", [RED[0], DARK[0], RED[2]])
		Snd.sfx("malefice_boom", 0.0, 0.7, 0.1)
	if _once(s, "straw", 2.0):
		_drops(pos + Vector2(0.0, 0.2), 26, 5.5, [Color(1.3, 1.0, 0.6), Color(0.9, 0.7, 0.45), RED[0]], 0.14)
		_ring_puffs(pos, 0.3, 12, "ombre", 0.8, 3.0)


## Flétrissure : une ronce court de proie en proie ; sur chacune éclot une rose noire, qui fane en emportant sa force.
func s_fletrissure(ph: String, e: Dictionary) -> bool:
	if ph != "lightning":
		return false
	var pts: Array = e["pts"]
	e["pos"] = pts[1]
	var roses: Array = []
	for i in range(1, pts.size()):
		var n := _face("rose0", pts[i], 0.88, 0.1 * float(i) + 2.1)
		n.visible = false
		roses.append({"u": _nearest(pts[i]), "pos": pts[i], "at": 0.1 * float(i), "node": n})
	_start("fletrissure", e, 0.1 * float(pts.size()) + 2.1, {"pts": pts, "roses": roses, "from": _tip(e)})
	Snd.sfx("nature_cast", -2.0, 0.7, 0.1)
	return true


func _u_fletrissure(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var roses: Array = s["roses"]
	for i in range(roses.size()):
		var c: Dictionary = roses[i]
		var k := t - float(c["at"])
		var n := _held(c["node"])
		if n == null or k < 0.0:
			continue
		if c["u"] != null and (c["u"] as Unit).alive:
			c["pos"] = (c["u"] as Unit).pos
		var p: Vector2 = c["pos"]
		if _once(s, "hit%d" % i, float(c["at"])):
			ground(46, p, Vector2.ONE * 2.3, 2.0, Color("9a5ae8"), Color("c890ff"), float(i) + 1.0)
			_jolt(p, 0.6, 0.8)
			_drops(p, 7, 4.0, [Color(0.2, 0.7, 0.45), DARK[0], DARK[1]], 0.12)
			Snd.sfx("nature_hit", -6.0, 0.8 + 0.08 * float(i), 0.03)
		if _once(s, "open%d" % i, float(c["at"]) + 0.2):
			_ring_puffs(p, 0.1, 8, "ombre", 0.55, 2.8)
			fx._flash(SpellSig.w3(p, 1.6), 1.7, Color("d8a8ff"), 0.12)
			f._shock_cam(0.2, 0.0, 0.14)
			Snd.sfx("sw_whisper", -6.0, 0.9 + 0.1 * float(i), 0.03)
		var fade := smoothstep(1.7, 2.0, k)
		var burst := exp(-(k - 0.2) * 9.0) * float(k > 0.2)
		n.visible = true
		n.texture = NecroArt.get_tex("rose0" if k < 0.2 else ("rose1" if k < 1.15 else "rose2"))
		n.position = SpellSig.w3(p + Vector2(0.0, -0.18), 0.0)
		n.scale = Vector3(1.0 + 0.45 * burst, maxf(0.01, _pop(k, 13.0) * (1.0 + 0.2 * burst) * (1.0 - fade)), 1.0)
		if k > 0.95 and k < 1.35 and _rng.randf() < 0.45:
			# Les pétales tombent un à un.
			f._spark(p + Vector2(_r(-0.4, 0.4), -0.2), _r(1.5, 2.2), Vector3(_r(-0.8, 0.8), _r(-0.2, 0.5), 0.0), DARK[0] if _rng.randf() < 0.6 else Color(0.35, 0.2, 0.55), _r(0.12, 0.2), 0.9, -2.0, 1.2)


func _d_fletrissure(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var pts: Array = s["pts"]
	var dead := smoothstep(1.3, 1.9, t)
	for i in range(1, pts.size()):
		var a: Vector2 = pts[i - 1]
		var b: Vector2 = pts[i]
		if i == 1:
			a = a.lerp(b, 0.12)
		var shot := clampf((t - 0.1 * float(i - 1)) / 0.11, 0.0, 1.0)
		var m := clampi(int(a.distance_to(b) / 0.15), 4, 34)
		var side := (b - a).normalized().orthogonal()
		for j in range(int(float(m) * shot * (1.0 - smoothstep(0.75, 1.0, dead)))):
			# Deux brins tressés, une épine tous les quatre nœuds.
			var k := float(j) / float(m)
			var turn := k * float(m) * 0.62
			for sd: float in [-1.0, 1.0]:
				var p := SpellSig.w3(a.lerp(b, k) + side * (sin(k * 11.0 + float(i) * 2.0) * 0.2 * sin(k * PI) + sd * 0.13 * sin(turn)), 0.14 + 0.4 * sin(k * PI) * (1.0 - dead) + sd * 0.07 * cos(turn))
				n = _dot(mm, n, cap, p, 0.24 * (1.0 - 0.5 * dead), (Color(0.07, 0.3, 0.22) if sd < 0.0 else Color(0.15, 0.55, 0.34)).lerp(Color(0.32, 0.27, 0.28), dead))
				if j % 4 == (1 if sd < 0.0 else 3):
					n = _dot(mm, n, cap, p + Vector3(side.x * sd * 0.2, 0.12, -side.y * sd * 0.2), 0.12, Color(1.7, 1.3, 2.2))
	return n


## Sceau de faiblesse : un tampon colossal s'abat, écrase tout, et laisse un sceau à l'épée brisée.
func s_sceau_faiblesse(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(47, pos, Vector2.ONE * r * 2.05, 3.6, Color("7a3af0"), Color("d8b0ff"), 0.2)
	var n := _face("stamp", pos + Vector2(0.0, -0.6), 1.35, 1.2)
	n.scale = Vector3.ONE
	n.position.y = 14.0
	var s := _start("sceau_faiblesse", e, 3.6, {"stamp": n, "mark_art": "weakmark"})
	_mark(s, pos, r, 0.75)
	Snd.sfx("forge_whoosh", 0.0, 0.5, 0.1)
	return true


func _u_sceau_faiblesse(s: Dictionary, t: float, _delta: float) -> void:
	_marks(s, t)
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var n := _held(s["stamp"])
	var land := 0.2
	var h := t - land
	if n != null:
		var lift := maxf(0.0, t - 0.66)
		var squash := exp(-h * 14.0) * cos(h * 30.0) * float(h >= 0.0)
		n.position = SpellSig.w3(pos + Vector2(0.0, -0.6), 13.0 * pow(1.0 - clampf(t / land, 0.0, 1.0), 1.6) + 45.0 * lift * lift) + Vector3(0.05 * sin(t * 60.0) * float(h > 0.12 and lift <= 0.0), 0.0, 0.0)
		n.scale = Vector3(1.0 + 0.2 * squash, 1.0 - 0.28 * squash, 1.0)
		if lift > 0.0:
			for i in range(3): # l'encre goutte du socle
				f._spark(pos + Vector2(_r(-1.0, 1.0) * float(s["r"]) * 0.7, -0.5), n.position.y + 0.2, Vector3(0.0, -1.0, 0.0), DARK[0] if i > 0 else DARK[2], _r(0.1, 0.18), 0.6, -9.0, 0.0)
	if _once(s, "land", land):
		_slam(pos, float(s["r"]), 0.95, Color("e0c0ff"), "ombre", DARK)
		f._flash_next = 0.25 * f._veil(Color("a060ff"))
		_ring_puffs(pos, float(s["r"]) * 0.85, 18, "physique", 1.0, 5.0)
		Snd.sfx("terre_boom", 2.0, 0.6, 0.2)
		Snd.sfx("rune_set", 0.0, 0.7, 0.1)
	if _once(s, "glow", 0.75):
		sig.line("shock", {"pos": pos, "r": float(s["r"]), "dur": 0.5, "color": Color("c8a0ff")})
		_ring_puffs(pos, float(s["r"]) * 0.7, 14, "givre", 0.6, 1.4)
		Snd.sfx("rune_glow", 0.0, 0.7, 0.1)


# ================================================================ Nécropole

## Tombe ouverte : le Fossoyeur creuse en cadence ; à chaque squelette qui sort, il salue le client.
func s_tombe_ouverte(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var dur := float(e["dur"])
	ground(48, pos, Vector2(6.0, 4.0), dur, Color("3cd07c"), Color("d4ffd8"))
	var man := _face("digger0", pos + Vector2(-1.6, 0.0), 1.12, dur)
	var stone := _face("headstone", pos + Vector2(0.15, 1.15), 1.05, dur)
	_start("tombe_ouverte", e, dur, {"man": man, "stone": stone, "lamp": _float_sprite("lantern", 0.5, dur), "step": -1, "hail": -9.0})
	Snd.sfx("morts_cast", -3.0, 0.9, 0.1)
	return true


func _u_tombe_ouverte(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var out := smoothstep(float(s["dur"]) - 0.4, float(s["dur"]) - 0.08, t)
	var beat := fposmod(t + 0.1, 0.9) / 0.9
	var step := 0 if beat < 0.36 or beat > 0.84 else (1 if beat < 0.52 else 2)
	var man := _held(s["man"])
	var hail := t - float(s["hail"])
	if man != null:
		if step != int(s["step"]):
			s["step"] = step
			if step == 0 and beat < 0.5 or step == 1:
				_drops(pos + Vector2(0.0, -0.2), 4, 2.6, DIRT, 0.12)
				if step == 0:
					Snd.sfx("terre_hit", -10.0, _r(0.9, 1.2), 0.05)
			elif step == 2:
				# La pelletée vole par-dessus la fosse.
				for i in range(12):
					f._spark(pos + Vector2(-0.3, 0.0), 2.4, Vector3(_r(1.8, 4.2), _r(1.0, 3.8), _r(-0.4, 0.4)), DIRT[i % 3], _r(0.13, 0.27), 0.85, -9.0, 0.2)
				f._puff(pos + Vector2(1.9, 0.1), 0.1, Vector3(0.0, 0.8, 0.0), 0.9, 0.5, 0.5, 0.2, "physique", Color(0.7, 0.55, 0.5))
		man.texture = NecroArt.get_tex("digger%d" % step)
		man.position = SpellSig.w3(pos + Vector2(-1.6, 0.0), 0.5 * maxf(0.0, sin(minf(hail / 0.35, 1.0) * PI)) * float(hail >= 0.0))
		var sq := 0.06 * sin(beat * TAU)
		man.scale = Vector3(1.0 + sq, maxf(0.01, _pop(t, 10.0) * (1.0 - sq) * (1.0 - out)), 1.0)
	var stone := _held(s["stone"])
	if stone != null:
		stone.position = SpellSig.w3(pos + Vector2(0.15, 1.15), 0.0) + Vector3(0.07 * sin(t * 75.0) * exp(-maxf(0.0, hail) * 6.0) * float(hail >= 0.0), 0.0, 0.0)
		stone.scale = Vector3(1.0, maxf(0.01, _pop(t - 0.08, 9.0) * (1.0 - out)), 1.0)
	var lamp := _held(s["lamp"])
	if lamp != null:
		lamp.visible = t > 0.15 and out < 0.7
		lamp.position = SpellSig.w3(pos + Vector2(-2.5, -0.5), 0.75 + 0.03 * sin(t * 5.0))
		if _rng.randf() < 0.12:
			f._spark(pos + Vector2(-2.5, -0.5), 1.0, Vector3(_r(-0.3, 0.3), _r(0.4, 1.0), 0.0), Color(0.6, 2.0, 1.6), 0.07, 0.6, 0.0, 0.5)


func _b_tombe_ouverte(s: Dictionary, at: Vector2) -> void:
	s["hail"] = s["t"]
	fx._light(SpellSig.w3(at, 0.8), Color("5affa0"), 4.0, 6.0, 0.6)
	sig.line("shock", {"pos": s["pos"], "r": 1.4, "dur": 0.4, "color": Color("8affc0")})
	_drops(at, 14, 6.0, [DIRT[0], Color(0.5, 2.0, 1.0), IVORY[0]], 0.14)
	_ring_puffs(at, 0.15, 9, "ombre", 0.6, 2.8, Color(0.7, 1.4, 0.9))
	for i in range(3): # l'âme sort avant les os
		var side := float(i) - 1.0
		sig.mover(FxArt.sprite("ghost", Color("7affb0")), SpellSig.w3((s["pos"] as Vector2) + Vector2(0.3 * side, 0.1), 0.2), SpellSig.w3((s["pos"] as Vector2) + Vector2(1.5 * side, 0.4), 4.6 - 0.9 * absf(side)), 0.95, {"scale": 1.5, "sway": 0.35, "delay": 0.1 * float(i), "trail": [Color("e0fff0"), Color("5affa0"), Color(0.1, 0.5, 0.3, 0.0)], "trail_n": 18, "trail_size": 0.13})
	fx.feel._shock_cam(0.25, 0.0, 0.2)
	Snd.sfx("summon_bones", -6.0, _r(0.9, 1.1), 0.1)


## Terre des morts : un jardin de fleurs carnivores à tête de mort, qui se penchent sur les ennemis et les mordent.
func s_terre_morts(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(49, pos, Vector2.ONE * r * 2.1, dur, Color("a05af0"), Color("ff8ab8"))
	var flowers: Array = []
	for i in range(9):
		var at := pos + Vector2.from_angle(float(i) * 2.4 + 0.5) * r * (0.22 + 0.62 * sqrt(float(i) / 8.0))
		flowers.append({"node": _float_sprite("bloom0", _r(0.52, 0.68), dur), "at": at, "tall": _r(1.1, 1.9), "delay": 0.1 + 0.05 * float(i), "ph": float(i) * 1.7, "next": 0.7 + 0.13 * float(i), "bite": -9.0, "u": null, "head": SpellSig.w3(at, 0.0)})
	_start("terre_morts", e, dur, {"flowers": flowers})
	Snd.sfx("morts_boom", -3.0, 0.8, 0.1)
	return true


func _u_terre_morts(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var out := smoothstep(float(s["dur"]) - 0.5, float(s["dur"]) - 0.1, t)
	for c: Dictionary in s["flowers"]:
		var n := _held(c["node"])
		var k := t - float(c["delay"])
		if n == null or k < 0.0:
			continue
		var at: Vector2 = c["at"]
		var up := _pop(k, 7.0) * (1.0 - out)
		var rest := SpellSig.w3(at, 0.1 + float(c["tall"]) * up) + Vector3(0.2 * sin(t * 1.9 + float(c["ph"])), 0.07 * sin(t * 3.1 + float(c["ph"])), 0.0)
		if t >= float(c["next"]) and out <= 0.0:
			c["next"] = t + 0.25
			var u := _nearest_in(at, 2.0)
			if u != null:
				c["u"] = u
				c["bite"] = t
				c["next"] = t + 0.95 + 0.4 * _rng.randf()
		var b := t - float(c["bite"])
		var lunge := 0.0
		if b < 0.42 and c["u"] != null:
			# Elle recule, frappe, referme la gueule et se redresse.
			lunge = -0.25 * sin(clampf(b / 0.12, 0.0, 1.0) * PI) if b < 0.12 else sin(clampf((b - 0.12) / 0.3, 0.0, 1.0) * PI)
			var goal := SpellSig.w3((c["u"] as Unit).pos + Vector2(0.0, -0.1), 0.55)
			rest = rest + (goal - rest) * lunge * 0.95
			if b > 0.25 and not bool(c.get("shut", false)):
				c["shut"] = true
				_jolt((c["u"] as Unit).pos, 0.35, 0.6)
				_drops((c["u"] as Unit).pos, 5, 3.6, [RED[0], DARK[0], RED[2]], 0.11)
				Snd.sfx("trap_snap", -12.0, _r(1.3, 1.7), 0.08)
		else:
			c["shut"] = false
		c["head"] = rest
		c["up"] = up
		n.visible = true
		n.texture = NecroArt.get_tex("bloom1" if b < 0.25 or fposmod(t * 0.7 + float(c["ph"]), 2.0) < 0.25 else "bloom0")
		n.position = rest
		n.scale = Vector3.ONE * maxf(0.01, up) * (1.0 + 0.3 * maxf(0.0, lunge))
	if t < 0.6 and _rng.randf() < 0.5:
		_drops((s["pos"] as Vector2) + Vector2.from_angle(_rng.randf() * TAU) * float(s["r"]) * _rng.randf(), 2, 2.5, DIRT, 0.12)


## L'ennemi le plus proche, à moins de r.
func _nearest_in(p: Vector2, r: float) -> Unit:
	var best: Unit = null
	for u in fx.feel.arena.sim.enemies:
		if u.alive and u.pos.distance_to(p) < r:
			r = u.pos.distance_to(p)
			best = u
	return best


func _b_terre_morts(s: Dictionary, at: Vector2) -> void:
	# Le mort repousse : la fleur la plus proche recrache un squelette.
	_drops(at, 14, 5.5, [IVORY[0], Color(1.9, 0.7, 1.2), DARK[0]], 0.13)
	_ring_puffs(at, 0.15, 9, "ombre", 0.65, 3.0)
	fx._flash(SpellSig.w3(at, 0.6), 1.8, Color("ffb0d8"), 0.12)
	Snd.sfx("summon_bones", -8.0, _r(0.9, 1.2), 0.1)


func _d_terre_morts(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	for c: Dictionary in s["flowers"]:
		var up := clampf(float(c.get("up", 0.0)), 0.0, 1.0)
		if up < 0.05:
			continue
		var a := SpellSig.w3(c["at"], 0.0)
		var b: Vector3 = c["head"]
		var mid := a.lerp(b, 0.5) + Vector3(-0.35 * signf(b.x - a.x + 0.01), 0.35, 0.0)
		for j in range(9):
			var k := float(j) / 9.0
			n = _dot(mm, n, cap, a.lerp(mid, k).lerp(mid.lerp(b, k), k) - _cam().z * 0.06, (0.17 - 0.05 * k) * minf(1.0, up * 2.0), Color(0.16, 0.62, 0.36) if j % 3 != 1 else Color(0.35, 1.1, 0.6))
	return n


## Ossuaire : le mur des catacombes sort de terre ; dans ses dix niches, un crâne s'allume, bondit, et devient squelette.
func s_ossuaire(ph: String, e: Dictionary) -> bool:
	if ph != "zonefx":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	var dur := float(e["dur"])
	ground(50, pos, Vector2.ONE * r * 2.1, dur, Color("9a5af0"), Color("e8d0ff"))
	var base := Vector2(clampf(pos.x, 3.2, BattleSim.W - 3.2), pos.y + r * 0.62)
	var wall := _stand(NecroArt.get_tex("wall"), base, 0.95, dur)
	var skulls: Array = []
	for i in range(10):
		var n := _stand(NecroArt.get_tex("nskull0"), base, 0.95, dur)
		var c := NecroArt2.niche(i)
		n.offset = Vector2(c.x + 1.5 - float(wall.texture.get_width()) * 0.5, float(wall.texture.get_height()) - c.y - 2.0)
		skulls.append(n)
	_start("ossuaire", e, dur, {"wall": wall, "skulls": skulls, "base": base, "used": 0, "due": 1.0})
	fx.feel._rumble_left = 0.7
	Snd.sfx("wall_rise", 0.0, 0.7, 0.2)
	return true


func _u_ossuaire(s: Dictionary, t: float, delta: float) -> void:
	var wall := _held(s["wall"])
	if wall == null:
		return
	var f := fx.feel
	var base: Vector2 = s["base"]
	var out := smoothstep(float(s["dur"]) - 0.55, float(s["dur"]) - 0.05, t)
	var up := smoothstep(0.0, 0.5, t) * (1.0 - out)
	var tall := float(wall.texture.get_height()) * wall.pixel_size
	var rough := float(t < 0.55 or out > 0.0)
	wall.scale = Vector3.ONE
	wall.position = SpellSig.w3(base, -tall * (1.0 - up)) + Vector3(0.05 * sin(t * 80.0) * rough, 0.0, 0.0)
	if t > 0.6 and out <= 0.0:
		_see_through(wall, base, delta)
	if rough > 0.0:
		for i in range(2):
			f._puff(base + Vector2(_r(-3.0, 3.0), -0.15), 0.05, Vector3(_r(-0.8, 0.8), _r(0.4, 1.4), 0.0), _r(0.4, 0.8), 0.5, 0.0, 0.1, "physique", Color(0.7, 0.65, 0.75))
	var used := int(s["used"])
	for i in range(10):
		var n := _held(s["skulls"][i])
		if n == null:
			continue
		# Le prochain à partir s'allume et claque des dents.
		var ready := i == used and t > float(s["due"]) - 0.6
		n.visible = i >= used
		n.scale = Vector3.ONE
		n.texture = NecroArt.get_tex("nskull1" if ready else "nskull0")
		n.position = wall.position + Vector3(0.03 * sin(t * 90.0) * float(ready), 0.04 * absf(sin(t * 28.0)) * float(ready), 0.04)
		n.modulate = wall.modulate
		n.alpha_cut = wall.alpha_cut
		if ready and _rng.randf() < 0.4:
			f._spark(base + Vector2(n.offset.x * n.pixel_size, -0.05), n.offset.y * n.pixel_size, Vector3(_r(-0.5, 0.5), _r(0.4, 1.4), 0.0), DARK[0], _r(0.06, 0.12), 0.45, 0.0, 0.4)


func _b_ossuaire(s: Dictionary, at: Vector2) -> void:
	var i := int(s["used"])
	s["used"] = i + 1
	s["due"] = float(s["t"]) + 1.0
	if i < 10 and _held(s["skulls"][i]) != null:
		var n := _held(s["skulls"][i])
		var from := n.position + Vector3(n.offset.x, n.offset.y, 1.0) * n.pixel_size
		sig.mover(NecroArt.get_tex("nskull1"), from, SpellSig.w3(at, 0.5), 0.26, {"scale": 1.5, "arc": 1.3, "trail": [Color("f4e8ff"), Color("b070ff"), Color(0.3, 0.1, 0.6, 0.0)], "trail_n": 22, "trail_size": 0.14})
		fx._flash(from, 1.4, Color("d8b0ff"), 0.12)
	_drops(at, 9, 4.5, IVORY, 0.12)
	_ring_puffs(at, 0.1, 6, "ombre", 0.5, 2.4)
	Snd.sfx("summon_bones", -9.0, 0.85 + 0.04 * float(i), 0.1)


# ================================================================ Sang

## Sang bouillant : un chaudron surgit, bout de plus en plus fort et explose en geyser ; le sang de chaque ennemi bout avec lui.
func s_sang_bouillant(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(51, pos, Vector2.ONE * r * 2.3, 2.5, Color("d82038"), Color("ffc0b8"))
	fx._light(SpellSig.w3(pos, 1.2), Color("ff5040"), r * 2.2, 6.0, 1.6, 9.0)
	var pot := _face("cauldron", pos, 0.78, 1.9)
	var bubbles: Array = []
	var prey := _caught(pos, r, 7)
	for i in range(12):
		bubbles.append([_float_sprite("bubble", _r(0.7, 1.3), 1.4), prey[i % prey.size()][0] if i % 2 == 0 and not prey.is_empty() else null, 0.1 + 0.055 * float(i), _r(-0.9, 0.9)])
	_start("sang_bouillant", e, 2.5, {"pot": pot, "bubbles": bubbles, "prey": prey})
	Snd.sfx("sang_cast", 0.0, 0.7, 0.1)
	return true


func _u_sang_bouillant(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var pot := _held(s["pot"])
	var boom := 0.82
	var heat := smoothstep(0.1, boom, t)
	if pot != null:
		var kick := exp(-(t - boom) * 9.0) * float(t >= boom)
		var out := smoothstep(1.5, 1.8, t)
		var beat := absf(sin(t * (14.0 + 16.0 * heat)))
		pot.position = SpellSig.w3(pos, 0.12 * beat * heat * float(t < boom)) + Vector3(0.1 * heat * sin(t * 75.0) * float(t < boom), 0.0, 0.0)
		pot.scale = Vector3(1.0 + 0.1 * beat * heat * float(t < boom) + 0.3 * kick, maxf(0.01, _pop(t, 13.0) * (1.0 - 0.35 * kick) * (1.0 - out)), 1.0)
		pot.modulate = Color(1.0 + 0.7 * heat * float(t < boom), 1.0, 1.0)
		if t < boom:
			for i in range(2):
				f._puff(pos + Vector2(_r(-1.0, 1.0), -0.25), 0.05, Vector3(_r(-0.4, 0.4), _r(0.8, 2.4), 0.0), _r(0.3, 0.6) * (0.7 + 0.5 * heat), 0.35, 0.0, 0.0, "feu")
			f._spark(pos + Vector2(_r(-1.1, 1.1), 0.0), 2.6, Vector3(_r(-1.5, 1.5), _r(1.0, 3.0 + 3.0 * heat), 0.3), RED[_rng.randi() % 3], _r(0.09, 0.18), 0.6, -11.0, 0.2)
	for b: Array in s["bubbles"]:
		var n := _held(b[0])
		var k := (t - float(b[2])) / 0.55
		if n == null:
			continue
		n.visible = k > 0.0 and k < 1.0
		var u: Unit = b[1]
		var at := SpellSig.w3(u.pos, 0.5) if u != null else SpellSig.w3(pos + Vector2(float(b[3]), 0.0), 2.5)
		n.position = at + Vector3(0.25 * sin(k * 7.0 + float(b[3]) * 5.0), 1.5 * k, 0.1)
		n.scale = Vector3.ONE * (0.4 + 0.7 * k)
	if _once(s, "boom", boom):
		_slam(pos, float(s["r"]), 0.85, Color("ff8a8a"), "sang", RED)
		f._flash_next = 0.25 * f._veil(Color("ff2a40"))
		for i in range(44):
			f._spark(pos + Vector2(_r(-0.5, 0.5), 0.0), 2.4, Vector3(_r(-4.5, 4.5), _r(4.0, 11.0), _r(-1.0, 2.5)), RED[i % 3], _r(0.12, 0.26), _r(0.8, 1.3), -13.0, 0.2)
		Snd.sfx("sang_boom", 1.0, 0.7, 0.1)
	for i in range((s["prey"] as Array).size()):
		if _once(s, "vein%d" % i, boom + 0.06 + 0.05 * float(i)):
			var c: Array = s["prey"][i]
			var p: Vector2 = (c[0] as Unit).pos if (c[0] as Unit).alive else c[1]
			for j in range(5):
				f._puff(p, 0.4, Vector3(_r(-0.4, 0.4), 2.0 + 1.5 * float(j), 0.0), 0.55, 0.5, 0.0, 0.0, "sang")
			_drops(p, 9, 6.5, RED, 0.13)
			_jolt(p, 0.4, 0.9)
			Snd.sfx("sang_hit", -8.0, 1.0 + 0.07 * float(i), 0.03)


## Le geyser : une colonne de bouffées qui monte, s'évase en champignon et retombe.
func _d_sang_bouillant(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var h := t - 0.82
	if h < 0.0 or h > 1.05:
		return n
	var from := SpellSig.w3(s["pos"], 2.2)
	var tall := 5.2 * _pop(h, 9.0) * (1.0 - smoothstep(0.55, 1.05, h))
	for i in range(46):
		if n >= cap:
			return n
		var k := fposmod(float(i) / 46.0 + h * 2.4, 1.0)
		var a := float(i) * 2.4
		var wide := 0.28 + 0.22 * sin(h * 30.0 + k * 9.0) + 1.5 * pow(maxf(0.0, k - 0.7) / 0.3, 1.5)
		n = fx.feel._put(mm, n, SpriteAtlas.frame("bouffee", "sang", 2 + int(k * 2.0))["uv"], from + Vector3(cos(a) * wide, tall * k - 0.7 * maxf(0.0, k - 0.85) * tall, sin(a) * wide * 0.5), (0.75 + 0.75 * k) * minf(1.0, tall * 0.6), Color(0.95, 0.36, 0.42) * (0.75 + 0.2 * float(i % 3)), i * 5 + int(t * 24.0))
	return n


## Transfusion : une seringue géante aspire le sang offert, se retourne et se plante dans la Barrière ; son cœur repart.
func s_transfusion(ph: String, e: Dictionary) -> bool:
	if not _reaped(ph, e):
		return ph == "puff"
	var pos: Vector2 = e["pos"]
	ground(52, pos, Vector2.ONE * 3.4, 1.9, Color("d82038"), Color("ffd0c8"))
	var due: Array = []
	for i in range(_taken.size()):
		var fly := 0.3 + 0.05 * float(i)
		sig.mover(NecroArt.get_tex("bigdrop"), SpellSig.w3(_taken[i], 0.4), SpellSig.w3(pos, 0.75), fly, {"scale": 0.8, "arc": _r(1.0, 2.2), "delay": 0.12, "trail": [Color("ffd0c8"), Color("e02840"), Color(0.4, 0.0, 0.05, 0.0)], "trail_n": 16, "trail_size": 0.13})
		due.append(0.12 + fly)
	_taken.clear()
	_start("transfusion", e, 3.0, {"needle": _blade("syringe0", 0.8, 3.0, Vector2(0.0, 43.0)), "due": due, "full": float(due[-1]) + 0.1 if not due.is_empty() else 0.4, "wall": Vector2(pos.x + (1.5 if absf(pos.x - BattleSim.W * 0.5) < 1.2 else 0.0), BattleSim.BARRIER_Y + 0.1), "got": 0, "gulp": -9.0})
	Snd.sfx("sang_cast", -1.0, 1.1, 0.1)
	return true


func _u_transfusion(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var n := _held(s["needle"])
	var due: Array = s["due"]
	var got := due.filter(func(d: float) -> bool: return t >= d).size()
	if got > int(s["got"]):
		s["got"] = got
		s["gulp"] = t
		_drops(pos, 5, 3.5, RED, 0.12)
		Snd.sfx("sang_hit", -8.0, 0.8 + 0.06 * float(got), 0.03)
	var full := float(s["full"])
	var stab := full + 0.4
	var wall: Vector2 = s["wall"]
	var level := 0
	var at := SpellSig.w3(pos, 0.7 + 6.0 * exp(-t * 15.0))
	var a := 0.0
	var gulp := exp(-(t - float(s["gulp"])) * 12.0)
	if t < full:
		level = int(ceil(3.0 * float(got) / maxf(1.0, float(due.size()))))
	elif t < stab:
		# Elle prend son élan, vire sur elle-même, et fond sur la Barrière.
		var k := (t - full) / 0.4
		level = 3
		at = at.lerp(SpellSig.w3(wall, 0.95), k * k) + Vector3(0.0, 2.4 * sin(k * PI), 0.0)
		a = -TAU * smoothstep(0.0, 0.85, k)
	else:
		level = clampi(3 - int((t - stab) / 0.14), 0, 3)
		at = SpellSig.w3(wall, 0.95) + Vector3(0.05 * sin(t * 70.0) * exp(-(t - stab) * 5.0), 9.0 * pow(maxf(0.0, t - stab - 0.95), 2.0), 0.0)
	if n != null:
		n.texture = NecroArt.get_tex("syringe%d" % level)
		_turn(n, at, a, Vector2(1.0 + 0.18 * gulp, 1.0 - 0.08 * gulp))
	if _once(s, "stab", stab):
		f._shock_cam(0.5, 0.0, 0.45)
		_ring_puffs(wall, 0.2, 12, "sang", 0.7, 3.4)
		_drops(wall, 16, 5.0, RED, 0.14)
		fx._flash(SpellSig.w3(wall, 1.0), 2.8, Color("ff9a9a"), 0.14)
		fx._light(SpellSig.w3(wall + Vector2(0.0, 0.5), 1.2), Color("ff4a5a"), 7.0, 6.0, 1.3, 12.0)
		Snd.sfx("lame_hit", -2.0, 0.8, 0.05)
	for i in range(3):
		if _once(s, "beat%d" % i, stab + 0.2 + 0.36 * float(i)):
			f._shock_cam(0.2, 0.0, 0.16)
			Snd.sfx("sang_hit", -1.0, 0.45, 0.03)
			Snd.sfx("sw_ping", -7.0, 1.3, 0.03)


## Le battement de la Barrière : un tracé de cœur y court depuis l'aiguille, dans les deux sens.
func _d_transfusion(mm: MultiMesh, n: int, cap: int, s: Dictionary, t: float) -> int:
	var k := t - float(s["full"]) - 0.4
	if k < 0.05 or k > 1.5:
		return n
	var wall: Vector2 = s["wall"]
	var fade := 1.0 - smoothstep(1.2, 1.5, k)
	var was := 0.0
	for i in range(118):
		var x := 0.1 + 0.075 * float(i)
		var d := absf(x - wall.x)
		if d > k * 9.0:
			continue
		var u := fposmod(d - k * 5.2, 1.9) # l'onde s'éloigne de la piqûre
		var h := 0.0
		if u < 0.5:
			h = [0.0, 0.2, -0.2, 1.0, 1.5, 0.4, -0.5, -0.2, 0.0, 0.0][mini(9, int(u / 0.055))]
		elif u > 0.75 and u < 1.05:
			h = 0.25 * sin((u - 0.75) / 0.3 * PI)
		var steps := maxi(1, int(absf(h - was) / 0.12))
		for j in range(steps): # trait plein, montées comprises
			n = _dot(mm, n, cap, SpellSig.w3(Vector2(x, wall.y - 0.05), 1.2 + lerpf(h, was, float(j) / float(steps))), 0.15 * fade, Color(2.4, 1.9, 1.9) if absf(h) > 0.2 or steps > 1 else Color(1.9, 0.25, 0.35))
		was = h
	return n


## Calice de sang : un graal d'or se renverse dans le ciel ; chaque goutte géante fait jaillir une couronne.
func s_calice_sang(ph: String, e: Dictionary) -> bool:
	if ph == "spell":
		var hang := (e["pos"] as Vector2) + Vector2(0.0, 0.7)
		_start("calice_sang", e, 2.5, {"cup": _blade("grail", 0.74, 1.9), "hang": SpellSig.w3(hang, 3.9), "crowns": [], "pour": 0.0, "shots": 0})
		return false
	var s := _last("calice_sang")
	if s.is_empty() or ph not in ["shot", "explosion"]:
		return false
	if ph == "shot":
		s["pour"] = 1.0
		s["shots"] = int(s["shots"]) + 1
		var lip := (s["hang"] as Vector3) + _cam().x * 0.95 * (1.0 if int(s["shots"]) % 2 == 0 else -1.0) - _cam().y * 0.3
		sig.mover(NecroArt.get_tex("bigdrop"), lip, SpellSig.w3(e["to"], 0.5), float(e["dur"]), {"scale": 1.0, "arc": 0.6, "trail": [Color("ffc0b8"), Color("d82038"), Color(0.35, 0.0, 0.04, 0.0)], "trail_n": 22, "trail_size": 0.17})
		return true
	var pos: Vector2 = e["pos"]
	var i := (s["crowns"] as Array).size()
	ground(53, pos, Vector2.ONE * float(e["r"]) * 2.3, 1.45, Color("d01c34"), Color("ffb8b0"), float(i) + 1.0)
	(s["crowns"] as Array).append([_face("crown0", pos + Vector2(0.0, -0.2), 0.82, 0.75), float(s["t"])])
	sig.line("shock", {"pos": pos, "r": float(e["r"]), "dur": 0.35, "color": Color("ff9a9a")})
	_drops(pos, 12, 6.5, RED, 0.15)
	_ring_puffs(pos, 0.3, 6, "sang", 0.7, 3.6)
	Snd.sfx("sang_boom", -7.0, 0.9 + 0.07 * float(i), 0.03)
	return true


func _u_calice_sang(s: Dictionary, t: float, delta: float) -> void:
	s["pour"] = maxf(0.0, float(s["pour"]) - delta * 7.0)
	var side := 1.0 if int(s["shots"]) % 2 == 0 else -1.0
	var tip := lerpf(float(s.get("tip", 0.0)), -side * (1.05 + 0.3 * float(s["pour"])) if t < 0.72 else -PI * smoothstep(0.72, 0.9, t), 0.35)
	s["tip"] = tip
	var away := maxf(0.0, t - 1.35)
	var at := (s["hang"] as Vector3) + Vector3(0.0, 0.15 * float(s["pour"]) + 22.0 * away * away, 0.0)
	_turn(_held(s["cup"]), at, tip, Vector2.ONE * _pop(t + 0.05, 16.0) * (1.0 + 0.12 * float(s["pour"])))
	if t > 0.85 and t < 1.3:
		# Il finit retourné : tout le reste tombe d'un coup.
		for i in range(4):
			var p := at - _cam().y * 1.25
			fx.feel._spark(Vector2(p.x + _r(-0.6, 0.6), -p.z), p.y, Vector3(_r(-0.6, 0.6), _r(-3.0, 0.0), 0.0), RED[i % 3], _r(0.14, 0.26), 0.7, -14.0, 0.0)
	for c: Array in s["crowns"]:
		var n := _held(c[0])
		var k := t - float(c[1])
		if n != null:
			n.texture = NecroArt.get_tex("crown%d" % (0 if k < 0.07 else (1 if k < 0.3 else 2)))
			n.scale = Vector3(0.8 + 0.9 * minf(k, 0.5), (1.0 + 0.25 * sin(minf(1.0, k / 0.3) * PI)) * clampf((0.62 - k) / 0.3, 0.02, 1.0), 1.0)


## Océan de sang : la mer monte et recouvre tout ; une baleine d'os en bondit et retombe de tout son poids.
func s_ocean_sang(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(54, pos, Vector2(r * 2.1, r * 1.9), 3.6, Color("b81a30"), Color("ff8a90"), 0.0)
	fx._light(SpellSig.w3(pos, 3.0), Color("ff4050"), r * 2.4, 5.0, 3.0, 4.0)
	var way := 1.0 if pos.x <= BattleSim.W * 0.5 else -1.0
	var whale := _blade("whale", 0.92, 1.7)
	whale.flip_h = way < 0.0
	_start("ocean_sang", e, 3.6, {"whale": whale, "way": way, "crowns": []})
	fx.feel._rumble_left = 0.5
	Snd.sfx("wave_swoosh", 1.0, 0.6, 0.1)
	return true


func _u_ocean_sang(s: Dictionary, t: float, _delta: float) -> void:
	var pos: Vector2 = s["pos"]
	var f := fx.feel
	var way := float(s["way"])
	var rise := 0.38
	var fall := 1.32
	var k := (t - rise) / (fall - rise)
	var from := pos + Vector2(-3.7 * way, -0.3)
	var to := pos + Vector2(2.3 * way, -0.3)
	var whale := _held(s["whale"])
	if whale != null and k > 0.0 and t < fall + 0.3:
		var at := SpellSig.w3(from.lerp(to, k), -2.6 + 4.0 * 7.2 * k * (1.0 - k))
		var a := atan2(28.8 * (1.0 - 2.0 * k), 6.0) * 0.8
		_turn(whale, at, a * way, Vector2.ONE * (1.0 + 0.06 * sin(t * 9.0)))
		for i in range(4):
			var q := at + Vector3(_r(-3.2, 3.2), _r(-0.8, 0.8), 0.2)
			if q.y > 0.3:
				f._spark(Vector2(q.x, -q.z), q.y, Vector3(_r(-0.5, 0.5), _r(-1.5, 1.0), 0.0), RED[i % 3], _r(0.12, 0.24), 0.8, -12.0, 0.0)
	elif whale != null:
		whale.visible = false
	for c: Array in [["up", rise + 0.08, from.lerp(to, 0.12), 1.5], ["down", fall - 0.1, to, 2.9]]:
		if _once(s, c[0], c[1]):
			var p: Vector2 = c[2]
			var big := float(c[3])
			for j in range(3 if c[0] == "down" else 1):
				(s["crowns"] as Array).append([_face("crown0", p + [Vector2(0.0, 0.1), Vector2(-1.5, -0.5), Vector2(1.5, -0.6)][j], [big * 0.72, 1.35, 1.2][j], 1.0), t + 0.05 * float(j)])
			var n := int(18.0 * big)
			for i in range(n):
				f._spark(p + Vector2(_r(-0.9, 0.9), 0.0), 0.3, Vector3(_r(-3.2, 3.2) * big * 0.7, _r(3.0, 6.5) * sqrt(big), _r(-1.0, 2.0)), RED[i % 3], _r(0.14, 0.3), _r(0.8, 1.3), -13.0, 0.2)
			_ring_puffs(p, 0.5, int(8.0 * big), "sang", 0.6 + 0.3 * big, 2.5 * big)
			if c[0] == "up":
				f._shock_cam(0.45, 0.0, 0.35)
				Snd.sfx("wave_crash", -3.0, 1.2, 0.1)
			else:
				_slam(p, float(s["r"]), 1.0, Color("ffb0b0"), "sang", RED)
				f._flash_next = 0.35 * f._veil(Color("ff2a40"))
				sig.line("shock", {"pos": p, "r": float(s["r"]) * 0.65, "dur": 0.6, "color": Color("ff6a78")})
				Snd.sfx("wave_crash", 3.0, 0.65, 0.2)
				Snd.sfx("roar_kraken", -4.0, 0.6, 0.2)
	for c: Array in s["crowns"]:
		var n := _held(c[0])
		var q := t - float(c[1])
		if n != null:
			n.texture = NecroArt.get_tex("crown%d" % (0 if q < 0.08 else (1 if q < 0.45 else 2)))
			n.scale = Vector3(0.7 + 0.7 * clampf(q, 0.0, 0.6), (0.6 + 0.75 * sin(clampf(q / 0.45, 0.0, 1.0) * PI)) * clampf((0.9 - q) / 0.35, 0.02, 1.0), 1.0)


# ================================================================ Ténèbres

## Trait ténébreux : une plume de corbeau géante trace la colonne à l'encre ; l'encre écrit, puis ouvre les yeux.
func s_trait_tenebreux(ph: String, e: Dictionary) -> bool:
	if ph in ["beam", "arrow"]:
		return true
	if ph != "column":
		return false
	var x := float(e["x"])
	var y0 := float(e["y0"])
	var y1 := float(e["y1"])
	ground(55, Vector2(x, (y0 + y1) * 0.5), Vector2(float(e["w"]) * 2.7, y1 - y0), 2.5, Color("7a3af0"), Color("e8d0ff"))
	_start("trait_tenebreux", {"pos": Vector2(x, y0), "r": float(e["w"])}, 2.5, {"y1": y1, "quill": _blade("quill", 0.92, 1.1, Vector2(0.0, 48.0)), "run": 0})
	Snd.sfx("engrave_scratch", 3.0, 0.8, 0.05)
	return true


func _u_trait_tenebreux(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var y1 := float(s["y1"])
	var k := smoothstep(0.0, 0.4, t)
	var at := Vector2(pos.x + 0.16 * sin(t * 48.0) * float(t < 0.4), lerpf(pos.y, y1, k))
	var away := maxf(0.0, t - 0.46)
	_turn(_held(s["quill"]), SpellSig.w3(at, 0.05 + 24.0 * away * away) + Vector3(9.0 * away * away, 0.0, 0.0), -0.5 + 0.16 * sin(t * 48.0) * float(t < 0.4) - 2.2 * smoothstep(0.38, 0.6, t), Vector2.ONE * (1.0 + 0.25 * exp(-t * 14.0)))
	if t < 0.42:
		for i in range(4):
			f._spark(at, 0.1, Vector3(_r(-2.6, 2.6), _r(1.0, 4.5), _r(-0.5, 1.5)), DARK[i % 3] if i < 3 else DARK[1], _r(0.09, 0.2), 0.5, -11.0, 0.3)
		if int(k * 7.0) > int(s["run"]):
			s["run"] = int(k * 7.0)
			_jolt(at, 1.0, 0.7)
			f._shock_cam(0.18, 0.4 if int(s["run"]) % 2 == 0 else -0.4, 0.1)
	if _once(s, "flick", 0.42):
		# Le paraphe : l'encre claque sur toute la longueur.
		f._shock_cam(0.6, 0.5, 0.55)
		f._boost = maxf(f._boost, 0.5)
		for i in range(12):
			var p := Vector2(pos.x, lerpf(pos.y + 0.5, y1, float(i) / 11.0))
			for sd: float in [-1.0, 1.0]:
				f._puff(p, 0.1, Vector3(sd * _r(1.6, 3.6), _r(0.4, 2.2), 0.0), _r(0.5, 0.9), _r(0.4, 0.6), 0.012 * float(i), 0.0, "ombre")
			_jolt(p, 0.8, 0.8)
		Snd.sfx("ombre_boom", -1.0, 1.0, 0.1)
	if _once(s, "eyes", 0.62):
		Snd.sfx("sw_whisper", 0.0, 0.7, 0.05)


## Vague d'ombre : la Grande Vague, en noir ; elle se dresse, l'écume en serres, traverse la zone et s'abat au bout.
func s_vague_ombre(ph: String, e: Dictionary) -> bool:
	if ph != "wave":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(56, pos + Vector2(0.0, 0.2), Vector2(r * 2.2, r * 2.6), 1.6, Color("7a3af0"), Color("e0c0ff"), 0.6)
	var walls: Array = []
	for i in range(2):
		var n := _face("wave0", pos, [1.18, 0.7][i], 1.3)
		n.flip_h = i == 1
		walls.append([n, 0.15 * float(i)])
	_start("vague_ombre", e, 1.6, {"walls": walls, "run": 0})
	Snd.sfx("wave_swoosh", 0.0, 0.8, 0.05)
	return true


func _u_vague_ombre(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	for i in range(2):
		var n := _held(s["walls"][i][0])
		var k := (t - float(s["walls"][i][1])) / 0.6
		if n == null:
			continue
		n.visible = k > 0.0 and k < 1.35
		if not n.visible:
			continue
		var at := pos + Vector2(0.0, lerpf(-r * 0.95, r * 1.05, minf(k, 1.0)))
		var down := smoothstep(1.0, 1.3, k)
		at.x += r * [-0.08, 0.5][i] # la grande, puis sa petite sœur en travers
		n.texture = NecroArt.get_tex("wave%d" % (0 if k < 0.2 else (1 if k < 0.82 else 2)))
		n.position = SpellSig.w3(at, -0.1) + Vector3(0.06 * sin(t * 50.0), 0.0, 0.0)
		n.scale = Vector3(1.0 + 0.12 * down, maxf(0.02, smoothstep(0.0, 0.16, k) * (1.0 + 0.08 * sin(t * 26.0)) * (1.0 - down)), 1.0)
		if k < 1.0:
			for j in range(3 - i):
				f._spark(at + Vector2(_r(-1.0, 1.0) * r * 0.9, 0.0), _r(1.2, 2.9), Vector3(_r(-0.8, 0.8), _r(0.5, 2.5), _r(-3.5, -0.5)), DARK[2] if j == 0 else DARK[0], _r(0.08, 0.18), 0.5, -7.0, 0.3)
			if i == 0 and int(k * 5.0) > int(s["run"]):
				s["run"] = int(k * 5.0)
				_jolt(at, 1.5, 0.9)
				f._shock_cam(0.25, 0.0, 0.2)
	if _once(s, "crash", 0.6):
		var end := pos + Vector2(0.0, r)
		_slam(end, r * 0.8, 0.75, Color("e0c0ff"), "ombre", DARK)
		for i in range(18):
			f._spark(end + Vector2(_r(-1.0, 1.0) * r, 0.0), 0.3, Vector3(_r(-1.0, 1.0), _r(3.0, 8.0), _r(-2.5, 0.5)), DARK[i % 3], _r(0.12, 0.24), 0.8, -12.0, 0.3)
		Snd.sfx("wave_crash", 0.0, 0.8, 0.1)


## Orbe de néant : un trou noir ; l'espace se creuse sous lui, l'ombre des ennemis s'y étire comme un fil, puis il s'effondre.
func s_orbe_neant(ph: String, e: Dictionary) -> bool:
	if ph == "shot":
		_start("orbe_neant", e, float(e["dur"]) + 1.75, {"from": _tip(e), "fly": float(e["dur"]), "hit": -1.0, "prey": [], "hole": _panel(60, _tip(e), Vector2.ONE * 5.4, float(e["dur"]) + 1.75, Color("8a3af0"), Color("ffd8a8"))})
		return true
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var s := _flying("orbe_neant")
	if s.is_empty():
		return false
	s["hit"] = s["t"]
	s["prey"] = _caught(pos, float(e["r"]), 9)
	ground(57, pos, Vector2.ONE * float(e["r"]) * 2.15, 1.5, Color("7a3af0"), Color("ffe0b8"))
	fx._light(SpellSig.w3(pos, 1.8), Color("b070ff"), float(e["r"]) * 2.4, 6.0, 1.1, 10.0)
	Snd.sfx("summon_void", 0.0, 0.8, 0.1)
	return true


func _u_orbe_neant(s: Dictionary, t: float, delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var home := SpellSig.w3(pos, 1.75)
	var hit := float(s["hit"])
	if hit < 0.0:
		var k := minf(1.0, t / float(s["fly"]))
		var at := (s["from"] as Vector3).lerp(home, k) + Vector3(0.0, 0.3 * sin(t * 16.0), 0.0)
		_aim(s["hole"], at, 0.14 + 0.26 * k)
		f._spark(Vector2(at.x, -at.z), at.y, Vector3(_r(-1.0, 1.0), _r(-1.0, 1.0), 0.0), DARK[0], _r(0.1, 0.18), 0.35, 0.0, 0.5)
		return
	var h := t - hit
	var fall := 1.0
	_aim(s["hole"], home + Vector3(0.04 * sin(t * 70.0) * smoothstep(0.6, 1.0, h), 0.0, 0.0), (0.4 + 0.6 * _pop(h, 9.0)) * (1.0 + 0.12 * smoothstep(0.5, 0.9, h)) * (1.0 - smoothstep(fall - 0.12, fall, h)))
	if h < fall - 0.1:
		s["acc"] = float(s["acc"]) + delta * 46.0
		while float(s["acc"]) >= 1.0:
			s["acc"] = float(s["acc"]) - 1.0
			var d := Vector2.from_angle(_rng.randf() * TAU)
			var p := pos + d * float(s["r"]) * _r(0.7, 1.15)
			var v := (home - SpellSig.w3(p, 0.1)) * 2.4
			f._spark(p, 0.1, v + Vector3(d.y, 0.0, d.x) * 2.5, [DIRT[0], DARK[0], Color(2.2, 1.7, 1.0)][_rng.randi() % 3], _r(0.08, 0.2), 0.42, 0.0, 0.0)
		if int(h * 5.0) > int(s.get("run", 0)):
			s["run"] = int(h * 5.0)
			_jolt(pos, float(s["r"]), 0.45)
			f._shock_cam(0.15 + 0.1 * h, 0.0, 0.1)
	elif not s.has("nova"):
		s["nova"] = true
		_slam(pos, float(s["r"]), 0.9, Color("ffe8d0"), "ombre", [DARK[0], DARK[2], Color(2.2, 1.7, 1.0)])
		f._flash_next = 0.3 * f._veil(Color("c090ff"))
		fx._flash(home, 5.5, Color("ffffff"), 0.14)
		for i in range(40):
			var a := TAU * float(i) / 40.0
			var b := _cam()
			f._spark(pos, 1.75, (b.x * cos(a) + b.y * sin(a)) * (8.0 if i % 2 == 0 else 5.5), Color(2.3, 2.1, 2.4) if i % 2 == 0 else DARK[0], _r(0.1, 0.18), 0.45, 0.0, 2.0)
		Snd.sfx("ombre_boom", 2.0, 0.7, 0.1)


func _d_orbe_neant(mm: MultiMesh, n: int, cap: int, s: Dictionary, _t: float) -> int:
	var h := float(s["t"]) - float(s["hit"])
	if float(s["hit"]) < 0.0 or h > 0.95:
		return n
	var home := SpellSig.w3(s["pos"], 1.75)
	var prey: Array = s["prey"]
	for i in range(prey.size()):
		# Spaghettis : chaque ombre s'allonge vers l'horizon et s'amincit.
		var k := clampf((h - 0.08 - 0.05 * float(i)) / 0.42, 0.0, 1.0)
		if k <= 0.0 or k >= 1.0 or n >= cap:
			continue
		var u: Unit = prey[i][0]
		n = _shade(mm, n, u, SpellSig.w3(u.pos if u.alive else prey[i][1], 0.0).lerp(home, k * k), 1.35 * (1.0 - 0.75 * k), 1.35 * (1.0 + 2.6 * sin(k * PI * 0.8)), Color(1.5, 0.8, 2.6), 1.0 - 0.7 * k)
	return n


## Nova d'ombre : toute la lumière s'effondre en un point ; un oursin de lames noires en jaillit, se fige, et vole en éclats.
func s_nova_ombre(ph: String, e: Dictionary) -> bool:
	if ph != "explosion":
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	ground(58, pos, Vector2.ONE * r * 2.15, 2.1, Color("7a3af0"), Color("ecd8ff"), 0.28)
	var spikes: Array = []
	for i in range(17):
		var a := TAU * (float(i) + _r(-0.2, 0.2)) / 17.0
		spikes.append([_blade("spike", r / 5.2 * _r(0.72, 1.12) * (0.82 + 0.18 * absf(cos(a))), 1.3, Vector2(0.0, 44.0)), a - PI * 0.5, 0.012 * _rng.randf()])
	_start("nova_ombre", e, 2.1, {"spikes": spikes, "core": _blade("core", 0.8, 1.3)})
	fx.feel._dim_to = 1.0
	fx.feel._dim_left = 0.3
	for i in range(34):
		# Tout est aspiré.
		var d := Vector2.from_angle(TAU * float(i) / 34.0)
		fx.feel._spark(pos + d * r * 1.15, _r(0.2, 2.2), Vector3(-d.x, 0.0, d.y) * r * 1.15 / 0.27, DARK[2] if i % 2 == 0 else DARK[0], _r(0.1, 0.18), 0.27, 0.0, 0.0)
	Snd.sfx("sw_sub", 2.0, 1.2, 0.05)
	return true


func _u_nova_ombre(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var mid := SpellSig.w3(pos, 1.0)
	var go := 0.28
	var stop := 1.12
	var core := _held(s["core"])
	if core != null:
		_turn(core, mid + _cam().z * 0.3, 0.0, Vector2.ONE * (0.55 * (t / go) * (1.0 + 0.2 * sin(t * 90.0)) if t < go else (0.85 + 0.7 * exp(-(t - go) * 9.0))))
		core.visible = t < stop
	for c: Array in s["spikes"]:
		var k := t - go - float(c[2])
		var n := _held(c[0])
		if n == null or k < 0.0 or t > stop:
			if n != null:
				n.visible = false
			continue
		_turn(n, mid, float(c[1]) + 0.012 * sin(t * 80.0 + float(c[1]) * 9.0) * smoothstep(0.5, 0.8, k), Vector2(1.0, _pop(k, 19.0)))
	if _once(s, "burst", go):
		_slam(pos, r, 0.95, Color("f0e0ff"), "ombre", DARK)
		f._flash_next = 0.35 * f._veil(Color("9a4aff"))
		fx._flash(mid, 5.0, Color("f8f0ff"), 0.12)
		fx._light(mid, Color("a060ff"), r * 2.4, 8.0, 1.0)
		Snd.sfx("ombre_boom", 3.0, 0.75, 0.1)
	if _once(s, "break", stop):
		var b := _cam()
		for c: Array in s["spikes"]:
			var d := b.y * cos(float(c[1])) - b.x * sin(float(c[1]))
			for j in range(4):
				var p := mid + d * r * (0.25 + 0.25 * float(j))
				f._spark(Vector2(p.x, -p.z), maxf(0.1, p.y), d * _r(1.0, 4.0) + Vector3(_r(-1.0, 1.0), _r(0.0, 2.5), 0.0), DARK[j % 3], _r(0.12, 0.26), _r(0.5, 0.9), -10.0, 0.4)
		f._shock_cam(0.5, 0.0, 0.4)
		_jolt(pos, r, 0.7)
		Snd.sfx("sw_glass", 2.0, 0.7, 0.1)


## Nuit éternelle : l'éclipse tombe du ciel ; à l'impact un dôme de nuit engloutit la zone, des regards s'y allument, puis l'aube le brise.
func s_nuit_eternelle(ph: String, e: Dictionary) -> bool:
	if ph == "shot":
		var fly := float(e["dur"])
		_start("nuit_eternelle", e, fly + 2.8, {"fly": fly, "hit": -1.0, "dome": null, "sun": _panel(61, SpellSig.w3(e["to"], 14.0), Vector2.ONE * float(e["r"]) * 2.2, fly + 0.15, Color("5a1ac0"), Color("ffc8f0"))})
		fx.feel._dim_to = 1.0
		fx.feel._dim_left = fly + 1.5
		Snd.sfx("astral_cast", 1.0, 0.5, 0.2)
		return true
	if ph != "explosion":
		return false
	var s := _flying("nuit_eternelle")
	if s.is_empty():
		return false
	var pos: Vector2 = e["pos"]
	var r := float(e["r"])
	s["hit"] = s["t"]
	ground(59, pos, Vector2.ONE * r * 2.1, 2.75, Color("4a1ab0"), Color("e0c8ff"))
	s["dome"] = _panel(62, SpellSig.w3(pos, 0.0), Vector2.ONE * r * 2.0, 1.9, Color("5a20c8"), Color("e8d0ff"))
	_slam(pos, r, 1.0, Color("f0d8ff"), "ombre", DARK)
	fx.feel._flash_next = 0.4 * fx.feel._veil(Color("8a40ff"))
	_ring_puffs(pos, r * 0.7, 26, "ombre", 1.3, 7.0)
	Snd.sfx("ombre_boom", 4.0, 0.5, 0.2)
	Snd.sfx("terre_boom", 0.0, 0.5, 0.2)
	return true


func _u_nuit_eternelle(s: Dictionary, t: float, _delta: float) -> void:
	var f := fx.feel
	var pos: Vector2 = s["pos"]
	var r := float(s["r"])
	var hit := float(s["hit"])
	var b := _cam()
	if hit < 0.0:
		var k := minf(1.0, t / float(s["fly"]))
		var at := SpellSig.w3(pos, 0.9) + b.y * 9.5 * (1.0 - k * k * k) + b.z * r * 0.95
		_aim(s["sun"], at, 0.45 + 0.55 * k)
		for i in range(2):
			var d := Vector2.from_angle(_rng.randf() * TAU)
			f._spark(pos + d * r * _r(0.3, 1.0), 0.05, Vector3(0.0, _r(2.0, 6.0) * k, 0.0), DARK[2 * (i % 2)], _r(0.08, 0.16), 0.5, 0.0, 0.0)
		return
	var h := t - hit
	_aim(s["sun"], SpellSig.w3(pos, 0.9) + b.z * r * 0.95, 1.0 - h * 8.0)
	_aim(s["dome"], SpellSig.w3(pos, 0.0) + b.z * r * 0.95, 0.9)
	if _once(s, "look", hit + 0.35):
		Snd.sfx("sw_whisper", 3.0, 0.6, 0.05)
		_jolt(pos, r, 0.4)
	if _once(s, "crack", hit + 1.35):
		f._shock_cam(0.4, 0.0, 0.2)
		Snd.sfx("sw_glass", 0.0, 0.5, 0.05)
	if _once(s, "dawn", hit + 1.86):
		_slam(pos, r, 0.85, Color("ffffff"), "ombre", [DARK[2], DARK[0], Color(2.3, 2.0, 1.6)])
		f._flash_next = 0.4 * f._veil(Color("f0e0ff"))
		for i in range(60):
			var a := PI * _rng.randf()
			var d := b.x * cos(a) + b.y * sin(a)
			var p := SpellSig.w3(pos, 0.0) + d * r * _r(0.6, 0.95)
			f._spark(Vector2(p.x, -p.z), maxf(0.1, p.y), d * _r(1.5, 5.5), [DARK[2], DARK[0], DARK[1]][i % 3], _r(0.14, 0.32), _r(0.6, 1.1), -8.0, 0.5)
		Snd.sfx("sw_glass", 4.0, 0.8, 0.1)
