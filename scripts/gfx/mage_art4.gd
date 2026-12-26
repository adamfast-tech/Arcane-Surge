class_name MageArt4
extends MageArt3
## Images des sorts de Terre du Mage (MageSig4) : même palette et mêmes outils que MageArt.


static func draw(name: String) -> Image:
	var k := int(name.right(1)) if name.right(1).is_valid_int() else 0
	match name:
		"pebble0", "pebble1", "pebble2", "pebble3", "pebble4": return _pebble(k)
		"basalt0", "basalt1", "basalt2": return _basalt(k)
		"moai0", "moai1", "moai2": return _moai(k)
		"ahu": return _ahu()
		"boulder0", "boulder1", "boulder2": return _boulder(k)
		"gtorso": return _gtorso()
		"ghead0", "ghead1": return _ghead(k == 1)
		"garm": return _garm()
		"gleg": return _gleg()
		"samson0", "samson1": return _samson(k == 1)
		"drumcol": return _drumcol()
		"capital": return _capital()
		"geo0", "geo1", "geo2": return _geode(k)
		"peak0", "peak1", "peak2": return _peak(k, false)
		"peaksnow0", "peaksnow1", "peaksnow2": return _peak(k, true)
		"pharos": return _pharos()
	return null


static func _luck(seed_: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_
	return rng


## Bloc de roche : un polygone éclairé d'en haut à gauche, éclats et fissures. « tones » va du sombre au clair.
static func _rock(img: Image, pts: Array, tones: String, seed_: int) -> void:
	_poly(img, pts, tones[1])
	var poly := PackedVector2Array(pts)
	var mid := Vector2.ZERO
	for p in poly:
		mid += p / float(poly.size())
	var rng := _luck(seed_)
	for i in range(poly.size()): # facettes
		var a := poly[i]
		var b := poly[(i + 1) % poly.size()]
		var out := ((a + b) * 0.5 - mid).normalized()
		var l := -(out.x * 0.55 + out.y * 0.85)
		var tone := tones[3] if l > 0.55 else (tones[2] if l > -0.05 else (tones[1] if l > -0.6 else tones[0]))
		_poly(img, [a, b, b.lerp(mid, 0.42), a.lerp(mid, 0.42)], tone)
	for i in range(int(poly.size() * 1.5)):
		var p := mid.lerp(poly[rng.randi() % poly.size()], rng.randf_range(0.1, 0.8))
		_seg(img, p, p + Vector2(rng.randf_range(-3.0, 3.0), rng.randf_range(1.0, 4.0)), 1.0, tones[0] if i % 2 == 0 else tones[2])


# ---------------------------------------------------------------- jet de pierres, pic rocheux

## Galets du cairn, du plus large au plus petit : polis, avec une veine de quartz.
static func _pebble(k: int) -> Image:
	var w: float = [34.0, 28.0, 23.0, 16.0, 10.0][k]
	var h: float = [13.0, 12.0, 10.0, 9.0, 8.0][k]
	var tones: String = ["wWhH", "STUV", "WhHb", "STUV", "hHb5"][k]
	var img := _new(int(w) + 2, int(h) + 2)
	var c := Vector2(w, h) * 0.5 + Vector2.ONE * 0.5
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var q := (Vector2(float(x), float(y)) - c) / Vector2(w, h) * 2.0
			q.x += 0.12 * q.y * (1.0 if k % 2 == 0 else -1.0)
			if absf(q.x) ** 2.4 + absf(q.y) ** 2.4 > 1.0:
				continue
			var l := -(q.x * 0.45 + q.y * 0.9)
			var tone := tones[3] if l > 0.62 else (tones[2] if l > 0.05 else (tones[1] if l > -0.6 else tones[0]))
			if k < 3 and absf(q.x - 0.3 - q.y * 0.35) < 0.09:
				tone = "b" if l > -0.2 else "B"
			_dot(img, x, y, tone)
	return img


## Orgues basaltiques : un faisceau de prismes hexagonaux, jointés, au sommet clair.
static func _basalt(k: int) -> Image:
	var img := _new(38, 72)
	var tops: Array = [[14, 4, 20, 30], [22, 9, 3, 26], [6, 17, 11, 34]][k]
	var order := [[2.0, 0], [20.0, 2], [11.0, 1], [28.0, 3]]
	for o: Array in order:
		var x := float(o[0]) - 1.0
		var y := float(tops[int(o[1])])
		var w := 11.0
		_poly(img, [Vector2(x, y + 3), Vector2(x + 3.5, y + 6), Vector2(x + 3.5, 72), Vector2(x, 72)], "T") # trois faces
		_poly(img, [Vector2(x + 3.5, y + 6), Vector2(x + 8, y + 6), Vector2(x + 8, 72), Vector2(x + 3.5, 72)], "U")
		_poly(img, [Vector2(x + 8, y + 6), Vector2(x + w, y + 3), Vector2(x + w, 72), Vector2(x + 8, 72)], "S")
		_poly(img, [Vector2(x, y + 3), Vector2(x + 3, y), Vector2(x + 8, y), Vector2(x + w, y + 3), Vector2(x + 8, y + 6), Vector2(x + 3, y + 6)], "V") # dessus
		_seg(img, Vector2(x + 3, y + 1), Vector2(x + 7, y + 1), 1.0, "5")
		var j := y + 14.0 + float((int(o[1]) * 7 + k * 5) % 11)
		while j < 72.0: # joints
			_seg(img, Vector2(x, j - 2), Vector2(x + 3.5, j), 1.0, "S")
			_seg(img, Vector2(x + 4, j), Vector2(x + 7.5, j), 1.0, "T")
			_seg(img, Vector2(x + 8, j), Vector2(x + w - 1, j - 2), 1.0, "k")
			j += 19.0
		_seg(img, Vector2(x + 4, y + 7), Vector2(x + 4, 71), 1.0, "V")
	var deep := {_c("V"): _c("U"), _c("U"): _c("T"), _c("T"): _c("S"), _c("S"): _c("0"), _c("5"): _c("V")} # le pied des tuyaux reste dans l'ombre
	for o: Array in order:
		for y in range(int(tops[int(o[1])]) + 19, 72):
			for x in range(int(o[0]) - 1, int(o[0]) + 11):
				var ink := img.get_pixel(x, y)
				if deep.has(ink) and not (y < int(tops[int(o[1])]) + 23 and (x + y) % 2 == 0):
					img.set_pixel(x, y, deep[ink])
	return img


# ---------------------------------------------------------------- mur de pierre

## Moaï : 0 endormi, 1 éveillé (yeux de corail), 2 éveillé et fendu.
static func _moai(k: int) -> Image:
	var img := _new(30, 62)
	_poly(img, [Vector2(3, 61), Vector2(4, 47), Vector2(9, 42), Vector2(22, 42), Vector2(27, 47), Vector2(28, 61)], "W") # épaules
	_poly(img, [Vector2(5, 48), Vector2(10, 43), Vector2(17, 43), Vector2(15, 61), Vector2(4, 61)], "h")
	_poly(img, [Vector2(6, 12), Vector2(8, 4), Vector2(13, 2), Vector2(20, 2), Vector2(24, 6), Vector2(25, 14), Vector2(25, 34), Vector2(22, 44), Vector2(10, 44), Vector2(6, 36)], "h") # tête
	_poly(img, [Vector2(19, 3), Vector2(24, 6), Vector2(25, 14), Vector2(25, 34), Vector2(22, 44), Vector2(18, 44), Vector2(20, 30)], "W")
	_poly(img, [Vector2(8, 5), Vector2(13, 2), Vector2(18, 3), Vector2(17, 11), Vector2(8, 12)], "H") # front
	_seg(img, Vector2(4, 16), Vector2(4, 31), 3.0, "h") # oreilles
	_seg(img, Vector2(3, 16), Vector2(3, 28), 1.0, "H")
	_seg(img, Vector2(26, 16), Vector2(26, 31), 3.0, "w")
	_seg(img, Vector2(7, 13), Vector2(24, 13), 2.0, "H") # arcade
	_poly(img, [Vector2(8, 15), Vector2(23, 15), Vector2(22, 21), Vector2(9, 21)], "w") # orbites
	_poly(img, [Vector2(13, 13), Vector2(17, 13), Vector2(19, 29), Vector2(17, 31), Vector2(12, 31), Vector2(11, 29)], "h") # nez
	_poly(img, [Vector2(13, 13), Vector2(15, 13), Vector2(15, 30), Vector2(12, 30)], "H")
	_seg(img, Vector2(12, 31), Vector2(18, 31), 1.0, "w")
	_seg(img, Vector2(10, 35), Vector2(21, 35), 1.0, "H") # bouche pincée
	_seg(img, Vector2(10, 36), Vector2(21, 36), 2.0, "w")
	_seg(img, Vector2(11, 38), Vector2(20, 38), 1.0, "H")
	_poly(img, [Vector2(9, 40), Vector2(16, 40), Vector2(16, 44), Vector2(10, 44)], "H") # menton
	if k > 0:
		for x: int in [9, 19]:
			_rect(img, x, 16, 4, 4, "5")
			_rect(img, x + 1, 16, 2, 3, "2")
			_dot(img, x + 1, 17, "1")
			_dot(img, x + 2, 17, "1")
	var rng := _luck(9)
	for i in range(16): # pierre volcanique, grêlée
		var p := Vector2i(rng.randi_range(6, 24), rng.randi_range(4, 59))
		if img.get_pixelv(p).a > 0.5 and not (p.y > 14 and p.y < 22):
			img.set_pixelv(p, _c("W" if i % 3 != 0 else "H"))
	if k == 2:
		_path(img, [Vector2(20, 2), Vector2(17, 8), Vector2(20, 13), Vector2(15, 20), Vector2(18, 28), Vector2(13, 34), Vector2(16, 43)], 2.0, 1.0, "k")
		_path(img, [Vector2(5, 50), Vector2(12, 52), Vector2(10, 58), Vector2(18, 60)], 1.0, 1.0, "k")
		_poly(img, [Vector2(23, 3), Vector2(26, 3), Vector2(26, 14), Vector2(22, 10)], "w")
	return img


## Plateforme de blocs ajustés sous les moaï.
static func _ahu() -> Image:
	var img := _new(116, 17)
	for r in range(2):
		var x := 0
		var i := 0
		while x < 116:
			var w: int = [13, 17, 11, 15][(i + r * 2) % 4]
			var y := r * 8 + 1
			_rect(img, x, y, mini(w, 116 - x) - 1, 7, "W")
			_rect(img, x, y, mini(w, 116 - x) - 1, 2, "H" if r == 0 else "h")
			_rect(img, x, y, 1, 7, "h")
			_rect(img, x + mini(w, 116 - x) - 2, y + 2, 1, 5, "w")
			x += w
			i += 1
	return img


# ---------------------------------------------------------------- éboulement

static func _boulder(k: int) -> Image:
	var img := _new(34, 32)
	var rng := _luck(31 + k)
	var pts: Array = []
	for i in range(9):
		var a := TAU * float(i) / 9.0
		pts.append(Vector2(17, 16) + Vector2(cos(a) * 16.0, sin(a) * 15.0) * rng.randf_range(0.78, 1.0))
	_rock(img, pts, "wWhH", 40 + k)
	_path(img, [Vector2(9, 9), Vector2(14, 14), Vector2(12, 20), Vector2(18, 25)], 1.0, 1.0, "w")
	if k == 1: # mousse
		_poly(img, [Vector2(6, 9), Vector2(12, 3), Vector2(20, 3), Vector2(16, 8), Vector2(9, 11)], "j")
		_seg(img, Vector2(10, 5), Vector2(16, 4), 1.0, "a")
	return img


## Le colosse, en six blocs : torse, tête, deux bras, deux jambes.
static func _gtorso() -> Image:
	var img := _new(58, 48)
	_rock(img, [Vector2(14, 34), Vector2(44, 34), Vector2(41, 47), Vector2(17, 47)], "wWhH", 4) # bassin
	_rock(img, [Vector2(1, 12), Vector2(10, 2), Vector2(24, 0), Vector2(34, 0), Vector2(48, 2), Vector2(57, 12), Vector2(52, 30), Vector2(42, 38), Vector2(16, 38), Vector2(6, 30)], "wWhH", 5)
	for sd in [-1.0, 1.0]: # pectoraux
		_poly(img, [Vector2(29 + sd * 2, 10), Vector2(29 + sd * 19, 9), Vector2(29 + sd * 18, 20), Vector2(29 + sd * 8, 25), Vector2(29 + sd * 2, 23)], "h" if sd < 0.0 else "W")
		_seg(img, Vector2(29 + sd * 3, 10), Vector2(29 + sd * 18, 9), 2.0, "H" if sd < 0.0 else "h")
	_poly(img, [Vector2(3, 10), Vector2(10, 2), Vector2(20, 1), Vector2(15, 5), Vector2(8, 11)], "j") # mousse des épaules
	_seg(img, Vector2(8, 5), Vector2(15, 2), 1.0, "a")
	_poly(img, [Vector2(44, 2), Vector2(52, 6), Vector2(50, 10), Vector2(42, 5)], "j")
	_path(img, [Vector2(29, 12), Vector2(26, 18), Vector2(31, 23), Vector2(28, 30), Vector2(31, 37)], 3.0, 2.0, "3") # cœur en fusion
	_path(img, [Vector2(29, 12), Vector2(26, 18), Vector2(31, 23), Vector2(28, 30), Vector2(31, 37)], 1.0, 1.0, "y")
	_path(img, [Vector2(27, 19), Vector2(20, 22), Vector2(15, 29)], 1.0, 1.0, "2")
	_path(img, [Vector2(31, 23), Vector2(38, 26), Vector2(43, 24)], 1.0, 1.0, "2")
	return img


static func _ghead(lit: bool) -> Image:
	var img := _new(30, 26)
	_rock(img, [Vector2(3, 9), Vector2(8, 2), Vector2(16, 0), Vector2(23, 2), Vector2(28, 9), Vector2(26, 20), Vector2(20, 25), Vector2(10, 25), Vector2(4, 20)], "wWhH", 8)
	_poly(img, [Vector2(3, 8), Vector2(28, 8), Vector2(27, 12), Vector2(16, 14), Vector2(4, 12)], "H") # arcade
	_seg(img, Vector2(4, 12), Vector2(27, 12), 1.0, "h")
	_poly(img, [Vector2(6, 13), Vector2(13, 14), Vector2(12, 17), Vector2(7, 17)], "k")
	_poly(img, [Vector2(18, 14), Vector2(25, 13), Vector2(24, 17), Vector2(19, 17)], "k")
	_rect(img, 9, 21, 13, 2, "k")
	_dot(img, 12, 21, "h")
	_dot(img, 18, 22, "h")
	_poly(img, [Vector2(8, 3), Vector2(15, 0), Vector2(22, 2), Vector2(17, 4), Vector2(12, 6)], "j")
	if lit:
		for x: int in [8, 19]:
			_rect(img, x, 14, 5, 3, "2")
			_rect(img, x + 1, 14, 3, 2, "1")
		_rect(img, 10, 21, 11, 2, "2")
		_seg(img, Vector2(12, 21), Vector2(18, 21), 1.0, "y")
	return img


## Bras, épaule en haut, poing en bas.
static func _garm() -> Image:
	var img := _new(26, 54)
	_rock(img, [Vector2(5, 3), Vector2(13, 0), Vector2(21, 3), Vector2(22, 16), Vector2(17, 23), Vector2(8, 23), Vector2(3, 15)], "wWhH", 12)
	_rock(img, [Vector2(7, 21), Vector2(18, 21), Vector2(21, 34), Vector2(5, 34)], "wWhh", 13)
	_rock(img, [Vector2(3, 33), Vector2(22, 33), Vector2(25, 43), Vector2(21, 53), Vector2(5, 53), Vector2(1, 43)], "wWhH", 14)
	for i in range(3):
		_seg(img, Vector2(7 + i * 6, 44), Vector2(7 + i * 6, 52), 1.0, "w")
	_path(img, [Vector2(13, 6), Vector2(10, 13), Vector2(14, 20), Vector2(12, 30)], 1.0, 1.0, "2")
	return img


static func _gleg() -> Image:
	var img := _new(24, 28)
	_rock(img, [Vector2(5, 0), Vector2(19, 0), Vector2(20, 15), Vector2(4, 15)], "wWhH", 21)
	_rock(img, [Vector2(3, 13), Vector2(21, 13), Vector2(23, 27), Vector2(1, 27)], "wWhH", 22)
	return img


# ---------------------------------------------------------------- séisme

## Samson, chaînes brisées, entre ses deux colonnes : 0 arc-bouté, 1 bras tendus, tête renversée.
static func _samson(wide: bool) -> Image:
	var img := _new(96, 66)
	var x := 48.0
	var y := 20.0 if wide else 23.0
	for sd in [-1.0, 1.0]: # jambes arquées
		_seg(img, Vector2(x + sd * 6, 42), Vector2(x + sd * 14, 52), 8.0, "H" if sd < 0.0 else "h")
		_seg(img, Vector2(x + sd * 14, 52), Vector2(x + sd * 13, 62), 6.0, "H" if sd < 0.0 else "h")
		_rect(img, int(x + sd * 14) - 4, 61, 9, 4, "w")
		_seg(img, Vector2(x + sd * 13 - 2, 54), Vector2(x + sd * 13 + 2, 57), 1.0, "o") # lanières
	for sd in [-1.0, 1.0]: # bras
		var sh := Vector2(x + sd * 12, y + 3)
		var el := Vector2(x + sd * 25, y - 1) if wide else Vector2(x + sd * 22, y + 12)
		var ha := Vector2(x + sd * 41, y - 5) if wide else Vector2(x + sd * 33, y - 1)
		_seg(img, sh, el, 9.0, "H" if sd < 0.0 else "h")
		_seg(img, el, ha, 7.0, "H" if sd < 0.0 else "h")
		_seg(img, sh - Vector2(0, 3), el - Vector2(0, 3), 2.0, "b" if sd < 0.0 else "H")
		_seg(img, el - Vector2(0, 2), ha - Vector2(0, 2), 2.0, "b" if sd < 0.0 else "H")
		_ball(img, ha + Vector2(sd * 3, 0), 4.5, "h", "H", "b")
		var wr := el.lerp(ha, 0.75) # fers et maillons
		_seg(img, wr + Vector2(0, -4), wr + Vector2(0, 4), 3.0, "M")
		_seg(img, wr + Vector2(-1, -4), wr + Vector2(-1, 3), 1.0, "m")
		for i in range(4):
			_ball(img, wr + Vector2(-sd * float(i) * 1.6, 7.0 + float(i) * 3.4), 1.6, "T", "M", "m")
	_poly(img, [Vector2(x - 15, y), Vector2(x + 15, y), Vector2(x + 9, y + 20), Vector2(x - 9, y + 20)], "H") # torse
	_poly(img, [Vector2(x + 2, y + 1), Vector2(x + 15, y), Vector2(x + 9, y + 20), Vector2(x + 2, y + 20)], "h")
	for sd in [-1.0, 1.0]:
		_poly(img, [Vector2(x + sd, y + 2), Vector2(x + sd * 11, y + 2), Vector2(x + sd * 9, y + 8), Vector2(x + sd, y + 9)], "b" if sd < 0.0 else "H")
		_seg(img, Vector2(x + sd * 2, y + 9), Vector2(x + sd * 9, y + 8), 1.0, "W")
		for i in range(3):
			_rect(img, int(x + sd * 3) - 1, int(y) + 11 + i * 3, 3, 2, "b" if sd < 0.0 else "H")
	_poly(img, [Vector2(x - 10, y + 19), Vector2(x + 10, y + 19), Vector2(x + 13, y + 32), Vector2(x, y + 29), Vector2(x - 13, y + 32)], "r") # pagne
	_poly(img, [Vector2(x + 2, y + 21), Vector2(x + 10, y + 21), Vector2(x + 13, y + 32), Vector2(x + 3, y + 29)], "E")
	_rect(img, int(x) - 10, int(y) + 18, 21, 3, "o")
	_rect(img, int(x) - 3, int(y) + 17, 6, 5, "y")
	var hy := y - 8.0
	for i in range(7): # les sept tresses
		var a := -1.0 + float(i) / 3.0
		var tip := Vector2(x + a * (24.0 if wide else 15.0), hy + (3.0 + 7.0 * absf(a) if wide else 16.0 - 3.0 * absf(a)))
		_path(img, [Vector2(x + a * 5, hy - 4), Vector2(x + a * 13, hy - (2 if wide else -3)), tip], 4.0, 2.0, "w")
		_path(img, [Vector2(x + a * 5, hy - 5), Vector2(x + a * 13, hy - (3 if wide else -2)), tip - Vector2(0, 1)], 1.0, 1.0, "W")
		_ball(img, tip, 1.5, "o", "y", "y")
	_poly(img, [Vector2(x - 6, hy - 5), Vector2(x + 6, hy - 5), Vector2(x + 6, hy + 5), Vector2(x + 3, hy + 9), Vector2(x - 3, hy + 9), Vector2(x - 6, hy + 5)], "H") # tête
	_poly(img, [Vector2(x - 6, hy - 5), Vector2(x, hy - 5), Vector2(x - 1, hy + 4), Vector2(x - 5, hy + 4)], "b")
	_poly(img, [Vector2(x - 6, hy + 3), Vector2(x + 6, hy + 3), Vector2(x + 4, hy + 11), Vector2(x, hy + 14), Vector2(x - 4, hy + 11)], "w") # barbe
	_poly(img, [Vector2(x - 7, hy - 4), Vector2(x - 5, hy - 9), Vector2(x + 5, hy - 9), Vector2(x + 7, hy - 4)], "w")
	_seg(img, Vector2(x - 6, hy - 4), Vector2(x + 6, hy - 4), 2.0, "y") # bandeau
	for sd in [-1.0, 1.0]:
		_rect(img, int(x + sd * 3) - 1, int(hy) - 1, 2, 2, "1" if wide else "k")
	_rect(img, int(x) - 2, int(hy) + 5, 4, 3 if wide else 1, "r" if wide else "k")
	return img


## Tambour de colonne cannelée, vu de côté.
static func _drumcol() -> Image:
	var img := _new(30, 22)
	for x in range(30):
		var q := (float(x) - 14.5) / 15.0
		var flute := posmod(x, 5)
		var tone := "b" if q < -0.3 else ("V" if q < 0.4 else "U")
		if flute == 0:
			tone = "U" if q < 0.4 else "T"
		elif flute == 1 and q < 0.2:
			tone = "5"
		_rect(img, x, 1, 1, 20, tone)
	_rect(img, 0, 0, 30, 1, "5")
	_rect(img, 0, 21, 30, 1, "T")
	_path(img, [Vector2(20, 0), Vector2(17, 7), Vector2(21, 12), Vector2(18, 21)], 1.0, 1.0, "T")
	return img


static func _capital() -> Image:
	var img := _new(42, 20)
	_poly(img, [Vector2(7, 19), Vector2(35, 19), Vector2(38, 7), Vector2(4, 7)], "V")
	_poly(img, [Vector2(24, 19), Vector2(35, 19), Vector2(38, 7), Vector2(27, 7)], "U")
	for i in range(6): # acanthes
		var x := 8.0 + float(i) * 5.2
		_seg(img, Vector2(x, 19), Vector2(x, 12), 3.0, "b" if i < 3 else "V")
		_seg(img, Vector2(x, 12), Vector2(x + (1.0 if i > 2 else -1.0) * 2.0, 10), 2.0, "5" if i < 3 else "b")
		_seg(img, Vector2(x + 2, 19), Vector2(x + 2, 13), 1.0, "T")
	for sd in [-1.0, 1.0]: # volutes
		_ball(img, Vector2(21 + sd * 15, 9), 3.8, "o", "y", "1")
		_dot(img, int(21 + sd * 15), 9, "W")
	_rect(img, 1, 1, 40, 5, "V")
	_rect(img, 1, 1, 40, 2, "5")
	_rect(img, 29, 3, 12, 3, "U")
	return img


# ---------------------------------------------------------------- faille tellurique, cataclysme

## Grappe d'améthystes géantes, base au bas de l'image.
static func _geode(k: int) -> Image:
	var img := _new(46, 78)
	var spars: Array = [[[23, 76, 32, 3, 13], [18, 76, 4, 30, 10], [30, 77, 43, 38, 9], [25, 77, 24, 46, 8]],
		[[22, 76, 9, 6, 13], [28, 76, 40, 20, 11], [17, 77, 3, 47, 8]],
		[[23, 76, 23, 2, 14], [16, 76, 5, 34, 9], [30, 76, 42, 28, 10], [36, 77, 45, 58, 6]]][k]
	spars.reverse()
	for i in range(spars.size()):
		var q: Array = spars[i]
		var front := i == spars.size() - 1
		_crystal(img, Vector2(q[0], q[1]), Vector2(q[2], q[3]), float(q[4]), "R" if front else "Q", "Q" if front else "P", "P" if front else "S")
	return img


## Sommet de la chaîne : contreforts en écharpe, versant clair à gauche ; neige et glaciers si « snow ».
static func _peak(k: int, snow: bool) -> Image:
	var img := _new(84, 72)
	var rng := _luck(77 + k)
	var spurs: Array = [ # sommet x, y, largeur à gauche, à droite, du fond vers l'avant
		[[41, 2, 33, 36], [22, 24, 22, 20], [62, 21, 20, 22], [35, 36, 20, 17], [52, 43, 17, 20], [16, 50, 16, 15], [69, 51, 15, 14]],
		[[34, 9, 32, 30], [55, 4, 30, 28], [20, 31, 20, 18], [44, 33, 18, 19], [68, 38, 17, 15], [31, 50, 17, 17], [56, 52, 16, 17]],
		[[48, 5, 36, 32], [27, 16, 26, 22], [65, 30, 19, 18], [42, 34, 19, 18], [15, 42, 15, 17], [55, 50, 17, 16], [30, 53, 16, 17]]][k]
	for q: Array in spurs:
		var top := Vector2(float(q[0]), float(q[1]))
		var a := 0.0
		var b := 0.0
		var mid := top.x
		var lean := rng.randf_range(-0.25, 0.35)
		for y in range(int(top.y), 72):
			var u := (float(y) - top.y) / (72.0 - top.y)
			a = maxf(a - 0.5, float(q[2]) * pow(u, 0.85)) + rng.randf_range(-1.1, 1.1)
			b = maxf(b - 0.5, float(q[3]) * pow(u, 0.85)) + rng.randf_range(-1.1, 1.1)
			if y % 4 == 0:
				lean = rng.randf_range(-0.8, 1.1)
			mid += lean
			for x in range(int(top.x - a), int(top.x + b) + 1):
				var d := float(x) - mid
				var lit := d < 0.0
				var tone := "H" if lit else "W"
				var rib := posmod(int(float(y) * 0.9 + absf(d) * 1.3), 9) # ravines
				if lit and (rib < 3 or d < -a * 0.72):
					tone = "h"
				elif not lit and (rib < 3 or d > b * 0.72):
					tone = "w"
				if snow:
					var cold := float(y) + 5.0 * sin(float(x) * 0.7 + float(k)) + 3.0 * sin(float(x) * 1.9) - (4.0 if lit else 0.0)
					if cold < 27.0 or cold < 44.0 and rib < 2 and u < 0.6:
						tone = "5" if lit and rib > 2 else ("V" if lit or rib > 2 else "U")
				_dot(img, x, y, tone)
	return img


# ---------------------------------------------------------------- purifier

## Le phare d'Alexandrie : base carrée, étage octogonal, tour ronde, feu au sommet.
static func _pharos() -> Image:
	var img := _new(50, 118)
	_poly(img, [Vector2(5, 58), Vector2(45, 58), Vector2(48, 117), Vector2(2, 117)], "H") # base
	_poly(img, [Vector2(30, 58), Vector2(45, 58), Vector2(48, 117), Vector2(32, 117)], "h")
	for i in range(7):
		_seg(img, Vector2(4, 66 + i * 8), Vector2(46, 66 + i * 8), 1.0, "B" if i % 2 == 0 else "h")
	for i in range(3):
		for j in range(2):
			_rect(img, 11 + i * 12, 70 + j * 16, 3, 7, "w" if i < 2 else "k")
			_rect(img, 11 + i * 12, 70 + j * 16, 3, 1, "b")
	_poly(img, [Vector2(20, 117), Vector2(20, 105), Vector2(25, 100), Vector2(30, 105), Vector2(30, 117)], "w") # porte
	_seg(img, Vector2(20, 105), Vector2(25, 100), 1.0, "y")
	_seg(img, Vector2(25, 100), Vector2(30, 105), 1.0, "y")
	_rect(img, 2, 55, 46, 4, "b")
	_rect(img, 31, 57, 17, 2, "B")
	for x: int in [3, 45]: # tritons d'angle
		_seg(img, Vector2(x, 49), Vector2(x, 55), 2.0, "o")
		_dot(img, x, 48, "y")
	_poly(img, [Vector2(13, 32), Vector2(37, 32), Vector2(38, 55), Vector2(12, 55)], "H") # étage octogonal
	_poly(img, [Vector2(19, 32), Vector2(30, 32), Vector2(31, 55), Vector2(18, 55)], "b")
	_poly(img, [Vector2(30, 32), Vector2(37, 32), Vector2(38, 55), Vector2(31, 55)], "h")
	_rect(img, 23, 38, 3, 8, "w")
	_rect(img, 10, 30, 30, 3, "b")
	_poly(img, [Vector2(18, 18), Vector2(32, 18), Vector2(33, 30), Vector2(17, 30)], "B") # tour ronde
	_rect(img, 19, 18, 5, 12, "b")
	_rect(img, 15, 16, 20, 3, "y")
	for x: int in [17, 24, 31]: # lanterne
		_rect(img, x, 7, 2, 10, "o")
	_ball(img, Vector2(25, 12), 4.5, "2", "y", "1")
	_poly(img, [Vector2(15, 8), Vector2(35, 8), Vector2(25, 1)], "o")
	_seg(img, Vector2(17, 7), Vector2(25, 1), 1.0, "y")
	_seg(img, Vector2(25, 0), Vector2(25, 3), 1.0, "1")
	return img
