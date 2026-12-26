class_name MageArt
extends NecroArt
## Images des sorts du Mage (MageSig) : mêmes outils et même palette que NecroArt, qui les demande ici
## quand ni lui ni NecroArt2 ne connaissent le nom.

const MORE := {
	"cracker": ["......1.", ".....y..", "....w...", "..oooo..", "..yyyy..", ".rrrrr3.", ".r1rrr3.", ".r1rrr3.", ".r1rrr3.", ".yyyyyo.", ".r1rrr3.", ".r1rrr3.", ".rrrrr3.", "..yyyo..", "..33334."],
	"star7": [".......1.......", ".......1.......", "......y1y......", "......y1y......", ".....oy1yo.....", "...ooyy1yyoo...", "..yyyy111yyyy..", "111111111111111", "..yyyy111yyyy..", "...ooyy1yyoo...", ".....oy1yo.....", "......y1y......", "......y1y......", ".......1.......", ".......1......."],
	"feather": ["...5...", "..565..", "..565..", ".56567.", ".56567.", "5655677", "5655677", "5655678", "5665678", "5665678", "5665678", ".665678", ".66578.", ".66578.", "..6578.", "..6578.", "..678..", "...78..", "...7...", "...8...", "...8..."],
	"flake": ["...5...", ".5.5.5.", "..565..", "5566655", "..565..", ".5.5.5.", "...5..."],
}


static func draw(name: String) -> Image:
	var k := int(name.right(1)) if name.right(1).is_valid_int() else 0
	match name:
		"match0", "match1": return _match(k == 1)
		"log": return _log()
		"newt0", "newt1": return _newt(k == 1)
		"torii": return _torii()
		"comet": return _comet()
		"volcano": return _volcano()
		"bomb": return _bomb()
		"chunk0", "chunk1", "chunk2", "chunk3": return _chunk(k)
		"swallow0", "swallow1": return _swallow(k == 1)
		"cloud": return _cloud()
		"icicle": return _icicle()
		"plinth": return _plinth()
		"icelance": return _icelance()
		"boreas0", "boreas1": return _boreas(k == 1)
		"spire0": return _spire(25, 74, 3)
		"spire1": return _spire(19, 52, 2)
		"spire2": return _spire(41, 112, 5)
		"glacier0", "glacier1": return _glacier(k == 1)
		"penguin0", "penguin1", "penguin2": return _penguin(k)
	return _rows(MORE[name]) if MORE.has(name) else null


## Cristal taillé de « a » (base) à « b » (pointe) : facette claire, facette sombre, arête blanche.
static func _crystal(img: Image, a: Vector2, b: Vector2, wide: float, lit: String = "6", mid: String = "7", dark: String = "8") -> void:
	var up := (b - a).normalized()
	var side := -up.orthogonal() * wide * 0.5
	var neck := a.lerp(b, 0.72)
	_tri(img, a - side * 0.8, a + side * 0.8, neck + side, dark)
	_tri(img, a - side * 0.8, neck + side, neck - side, dark)
	_tri(img, neck - side, neck + side, b, dark)
	_tri(img, a - side * 0.8, a, neck, mid)
	_tri(img, a - side * 0.8, neck, neck - side, mid)
	_tri(img, neck - side, neck, b, lit)
	_seg(img, a, neck, 1.0, "5")
	_seg(img, neck, b, 1.0, "5")
	_seg(img, a - side * 0.6, neck - side * 0.8, 1.0, lit)


# ---------------------------------------------------------------- feu

static func _match(lit: bool) -> Image:
	var img := _new(13, 60)
	for y in range(13, 60):
		_rect(img, 4, y, 2, 1, "H" if not lit or y > 30 else "h")
		_rect(img, 6, y, 2, 1, "h" if not lit or y > 30 else "W")
		_rect(img, 8, y, 1, 1, "W")
		if lit and y < 26:
			_rect(img, 4, y, 5, 1, "4" if y < 20 else "w")
	_ball(img, Vector2(6, 9), 5.4, "4" if lit else "3", "3" if lit else "r", "2" if lit else "p")
	_ball(img, Vector2(6, 6), 4.0, "3" if lit else "3", "2" if lit else "r", "y" if lit else "F")
	return img


static func _log() -> Image:
	var img := _new(61, 15)
	for y in range(1, 14):
		for x in range(6, 56):
			var v := sin(float(x) * 0.35 + float(y) * 1.7) + sin(float(y) * 1.1)
			img.set_pixel(x, y, _c("H" if y < 3 else ("h" if v > 0.7 else ("W" if y < 9 else "w"))))
	for x in range(10, 54, 7): # braises dans les gerçures
		_seg(img, Vector2(x, 8 + x % 3), Vector2(x + 4, 10 + x % 2), 1.0, "2")
		_dot(img, x + 2, 9, "y")
	_ball(img, Vector2(55, 7), 6.8, "h", "H", "H")
	for r: float in [4.6, 2.4]:
		for i in range(40):
			var d := Vector2.from_angle(TAU * float(i) / 40.0) * r
			_dot(img, int(round(55.0 + d.x)), int(round(7.0 + d.y)), "W")
	_ball(img, Vector2(6, 7), 6.4, "4", "w", "W")
	return img


## Salamandre vue de dessus (noire tachée d'or, comme la vraie), tête en haut, deux temps de marche.
static func _newt(step: bool) -> Image:
	var img := _new(29, 53)
	var sw := 1.0 if step else -1.0
	var last := Vector2(14, 12)
	for i in range(1, 27): # échine et queue qui ondulent
		var u := float(i) / 26.0
		var p := Vector2(14.0 + sw * 4.6 * sin(u * 6.0) * u, 12.0 + 40.0 * u)
		_seg(img, last, p, 9.5 * (1.0 - u) + 1.5 if u > 0.42 else 10.0, "4")
		last = p
	for lg: Array in [[17, 1.0], [30, -1.0]]:
		for sd: float in [-1.0, 1.0]:
			var fwd := -5.0 * sw * sd * float(lg[1])
			var knee := Vector2(14.0 + sd * 9.0, float(lg[0]) + fwd * 0.5)
			_seg(img, Vector2(14.0 + sd * 3.0, lg[0]), knee, 3.0, "n")
			_seg(img, knee, Vector2(14.0 + sd * 12.0, float(lg[0]) + fwd - 3.0), 3.0, "4")
			for t in range(-1, 2):
				_dot(img, int(14.0 + sd * 12.0) + t, int(float(lg[0]) + fwd - 5.0) - absi(t) % 2, "y")
	_ball(img, Vector2(14, 8), 7.0, "n", "4", "4")
	_tri(img, Vector2(8, 5), Vector2(20, 5), Vector2(14, -1), "4")
	for p: Array in [[14, 16, 2.4], [12, 23, 2.0], [16, 28, 2.2], [13, 34, 1.8], [14, 8, 1.6]]: # taches de braise
		_ball(img, Vector2(p[0], p[1]), float(p[2]) + 0.6, "o", "y", "1")
	for x in [9, 18]:
		_rect(img, x, 5, 2, 2, "1")
		_dot(img, x, 5, "1")
	return img


## Portique (torii) charbonneux, ourlé de braise.
static func _torii() -> Image:
	var img := _new(57, 52)
	for sd: float in [-1.0, 1.0]:
		for y in range(9, 52):
			var x := 28.0 + sd * (17.0 + 2.6 * float(y - 9) / 43.0)
			_rect(img, int(x) - 2, y, 6, 1, "3")
			_dot(img, int(x) - 2, y, "o" if y % 5 != 0 else "y")
			_dot(img, int(x) + 3, y, "4")
			if hash(Vector2i(int(sd), y)) % 4 == 0:
				_rect(img, int(x), y, 2, 1, "2")
		_rect(img, int(28.0 + sd * 19.6) - 3, 47, 8, 5, "4")
	for x in range(57): # linteau relevé aux bouts
		var up := int(round(5.0 * pow(absf(float(x) - 28.0) / 28.0, 2.4)))
		_rect(img, x, 7 - up, 1, 6, "3")
		_rect(img, x, 5 - up, 1, 2, "4")
		_dot(img, x, 4 - up, "o" if x % 6 != 0 else "1")
		_dot(img, x, 12 - up, "2")
	_rect(img, 6, 18, 45, 5, "3")
	_rect(img, 6, 18, 45, 1, "o")
	_rect(img, 6, 22, 45, 1, "4")
	_rect(img, 25, 11, 7, 9, "4")
	_rect(img, 26, 12, 5, 7, "y")
	_rect(img, 28, 13, 1, 5, "3")
	_rect(img, 27, 15, 3, 1, "3")
	return img


static func _comet() -> Image:
	var img := _new(39, 39)
	var c := Vector2(19, 19)
	for i in range(8): # huit branches
		var d := Vector2.from_angle(TAU * float(i) / 8.0)
		_tri(img, c + d.orthogonal() * 5.0, c - d.orthogonal() * 5.0, c + d * (19.0 if i % 2 == 0 else 14.0), "7" if i % 2 == 0 else "o")
		_tri(img, c + d.orthogonal() * 2.6, c - d.orthogonal() * 2.6, c + d * (16.0 if i % 2 == 0 else 11.0), "5" if i % 2 == 0 else "y")
	_ball(img, c, 10.0, "o", "y", "1")
	_ball(img, c - Vector2(1.5, 2.0), 6.2, "1", "5", "5")
	return img


static func _volcano() -> Image:
	var img := _new(91, 50)
	for y in range(6, 50):
		var u := float(y - 6) / 44.0
		var hw := 12.0 + 33.0 * pow(u, 1.35)
		for x in range(91):
			var dx := (float(x) - 45.0) / hw
			if absf(dx) > 1.0 + 0.05 * sin(float(y) * 1.3 + float(x)):
				continue
			var n := sin(float(x) * 0.5 + float(y) * 0.3) + sin(float(x) * 0.23 - float(y) * 0.7)
			img.set_pixel(x, y, _c("h" if dx < -0.45 and n > 0.2 else ("W" if dx < 0.05 else ("w" if dx < 0.55 or n > 0.8 else "4"))))
	for st: Array in [[-6, -26, 3.0], [2, 3, 4.0], [8, 27, 3.0]]: # coulées
		var last := Vector2(45 + int(st[0]), 7)
		for i in range(1, 15):
			var u := float(i) / 14.0
			var p := Vector2(lerpf(45.0 + float(st[0]), 45.0 + float(st[1]), pow(u, 1.2)) + 2.2 * sin(u * 8.0 + float(st[1])), 7.0 + 42.0 * u)
			_seg(img, last, p, float(st[2]) + 2.0, "3")
			_seg(img, last, p, float(st[2]), "2")
			_seg(img, last, p, 1.0, "y")
			last = p
	for x in range(32, 59):
		var q := (float(x) - 45.0) / 13.0
		var h := 3.4 * sqrt(maxf(0.0, 1.0 - q * q))
		_seg(img, Vector2(x, 6.0 - h), Vector2(x, 6.0 + h), 1.0, "o" if absf(q) > 0.7 else "1")
		_dot(img, x, int(6.0 - h) - 1, "4")
	return img


static func _bomb() -> Image:
	var img := _new(17, 17)
	_ball(img, Vector2(8, 8), 7.6, "3", "2", "o")
	for p: Array in [[4, 4, 2.6], [11, 3, 2.4], [13, 9, 2.6], [8, 9, 2.8], [3, 11, 2.4], [10, 14, 2.4]]: # croûte qui se fend
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "4", "w", "W")
	return img


## Éclat de glace anguleux, quatre orientations pour qu'il tournoie.
static func _chunk(k: int) -> Image:
	var img := _new(17, 17)
	var d := Vector2.from_angle(-1.2 + PI * 0.25 * float(k)) * 8.0
	_crystal(img, Vector2(8, 8) - d * 0.8, Vector2(8, 8) + d, 8.0)
	return img


# ---------------------------------------------------------------- givre

## Hirondelle de glace vue de dessus, bec en haut ; ailes déployées ou rabattues.
static func _swallow(swept: bool) -> Image:
	var img := _new(63, 53)
	for sd: float in [-1.0, 1.0]:
		var tip := Vector2(31.0 + sd * (19.0 if swept else 30.0), 40.0 if swept else 15.0)
		var elbow := Vector2(31.0 + sd * 13.0, 10.0 if swept else 11.0)
		_tri(img, Vector2(31.0 + sd * 3.0, 14), elbow, Vector2(31.0 + sd * 3.0, 27), "7")
		_tri(img, elbow, tip, Vector2(31.0 + sd * 5.0, 25), "8")
		_tri(img, elbow, tip, Vector2(31.0 + sd * 11.0, 18), "6")
		_seg(img, Vector2(31.0 + sd * 3.0, 14), elbow, 1.5, "5")
		_seg(img, elbow, tip, 1.5, "5")
		for i in range(3):
			var u := 0.25 + 0.25 * float(i)
			_seg(img, elbow.lerp(tip, u), Vector2(31.0 + sd * 5.0, 25).lerp(tip, u * 0.8), 1.0, "9")
		_tri(img, Vector2(31, 32), Vector2(31.0 + sd * 4.0, 31), Vector2(31.0 + sd * 10.0, 52), "8") # queue fourchue
		_seg(img, Vector2(31.0 + sd * 2.0, 32), Vector2(31.0 + sd * 10.0, 51), 1.0, "6")
	for y in range(8, 36):
		var hw := 5.0 * sin(PI * (float(y) - 4.0) / 34.0)
		for x in range(-6, 7):
			if absf(float(x)) <= hw:
				_dot(img, 31 + x, y, "5" if x < -1 else ("6" if x < 2 else "7"))
	_ball(img, Vector2(31, 8), 4.2, "8", "7", "6")
	_tri(img, Vector2(29, 5), Vector2(33, 5), Vector2(31, 0), "5")
	return img


static func _cloud() -> Image:
	var img := _new(91, 38)
	for p: Array in [[16, 23, 13.0], [32, 16, 15.0], [50, 14, 14.0], [67, 18, 14.0], [79, 25, 11.0], [45, 25, 12.0], [28, 27, 10.0], [62, 27, 10.0]]:
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "8", "7", "6")
	for p: Array in [[32, 14, 9.0], [51, 11, 8.0], [68, 15, 7.0], [17, 20, 7.0]]:
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "7", "6", "5")
	for x in range(91): # ventre sombre
		for y in range(27, 38):
			if img.get_pixel(x, y).a > 0.5:
				img.set_pixel(x, y, _c("9" if y > 30 + int(2.0 * sin(float(x) * 0.4)) else "8"))
	return img


static func _icicle() -> Image:
	var img := _new(15, 48)
	for y in range(48):
		var hw := 7.0 * pow(1.0 - float(y) / 48.0, 0.8) + (0.9 if y % 9 < 4 else 0.0)
		for x in range(15):
			var dx := float(x) - 7.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("5" if dx < -hw * 0.45 else ("6" if dx < hw * 0.1 else ("7" if dx < hw * 0.6 else "8"))))
	return img


static func _plinth() -> Image:
	var img := _new(73, 21)
	for y in range(21):
		var hw := 26.0 + 10.0 * pow(float(y) / 20.0, 2.0) + (2.0 if y < 3 or y > 16 else 0.0)
		for x in range(73):
			var dx := (float(x) - 36.0) / hw
			if absf(dx) <= 1.0:
				img.set_pixel(x, y, _c("5" if y in [0, 17] else ("M" if dx > 0.55 else ("m" if dx < -0.3 else "V")) if y < 3 or y > 16 else ("9" if dx > 0.4 else "8")))
	for x: int in [16, 36, 56]:
		_stamp_rows(img, MORE["flake"], x - 3, 6)
	return img


static func _stamp_rows(img: Image, rows: Array, x0: int, y0: int) -> void:
	for y in range(rows.size()):
		for x in range(str(rows[y]).length()):
			if str(rows[y])[x] != ".":
				_dot(img, x0 + x, y0 + y, str(rows[y])[x])


## Lance de tournoi en glace, pointe en haut : fût torsadé, garde en étoile.
static func _icelance() -> Image:
	var img := _new(33, 128)
	for y in range(0, 100):
		var hw := 0.7 + 6.4 * pow(float(y) / 100.0, 0.85)
		for x in range(33):
			var dx := float(x) - 16.0
			if absf(dx) <= hw:
				var tw := fposmod(float(y) * 0.075 + dx * 0.06, 1.0)
				img.set_pixel(x, y, _c("5" if dx < -hw * 0.55 or tw < 0.14 else ("8" if dx > hw * 0.5 else ("6" if tw < 0.6 else "7"))))
	for i in range(5): # garde
		var a := PI * (0.02 + 0.24 * float(i))
		_crystal(img, Vector2(16, 101), Vector2(16, 101) + Vector2(cos(a), sin(a) * 0.55 - 0.42) * 16.0, 6.0)
	for y in range(103, 126):
		_rect(img, 13, y, 6, 1, "8" if y % 5 == 0 else "7")
		_rect(img, 13, y, 2, 1, "6")
	_ball(img, Vector2(16, 124), 4.0, "8", "7", "5")
	return img


## Borée : 0 il gonfle les joues, 1 il souffle.
static func _boreas(blow: bool) -> Image:
	var img := _new(89, 78)
	for i in range(13): # chevelure et barbe de nuages
		var a := TAU * float(i) / 13.0 + 0.2
		var d := Vector2(cos(a) * 34.0, sin(a) * 28.0)
		_ball(img, Vector2(44, 38) + d, 9.5 + 2.0 * float(i % 3), "7", "6", "5")
	for i in range(7):
		var a := PI * float(i) / 6.0
		_ball(img, Vector2(44.0 + cos(a) * 24.0, 58.0 + sin(a) * 13.0), 7.0, "7", "6", "5")
	for y in range(78): # visage
		for x in range(89):
			var q := Vector2((float(x) - 44.0) / 25.0, (float(y) - 38.0) / 24.0)
			if q.length() < 1.0:
				img.set_pixel(x, y, _c("6" if q.x * 0.5 + q.y < 0.05 else "7"))
	var puff := 8.5 if blow else 11.5
	for sd: float in [-1.0, 1.0]:
		_ball(img, Vector2(44.0 + sd * 15.0, 46), puff, "7", "6", "5")
		_ball(img, Vector2(44.0 + sd * 17.0, 47), puff * 0.45, "7", "7", "6")
		_seg(img, Vector2(44.0 + sd * 5.0, 26), Vector2(44.0 + sd * 19.0, 21.0 if blow else 24.0), 4.0, "5") # sourcils
		_ball(img, Vector2(44.0 + sd * 21.0, 22.0 if blow else 25.0), 3.0, "6", "5", "5")
		if blow:
			_ball(img, Vector2(44.0 + sd * 11.0, 32), 4.4, "5", "5", "5")
			_ball(img, Vector2(44.0 + sd * 10.0, 33), 2.2, "9", "9", "8")
			_seg(img, Vector2(44.0 + sd * 5.0, 28), Vector2(44.0 + sd * 17.0, 28), 2.0, "8")
		else:
			_seg(img, Vector2(44.0 + sd * 6.0, 32), Vector2(44.0 + sd * 16.0, 32), 2.0, "9")
			_seg(img, Vector2(44.0 + sd * 7.0, 34), Vector2(44.0 + sd * 15.0, 34), 1.0, "8")
	_tri(img, Vector2(40, 42), Vector2(49, 42), Vector2(44, 28), "5")
	_tri(img, Vector2(44, 42), Vector2(49, 42), Vector2(44, 28), "8")
	if blow:
		_ball(img, Vector2(44, 54), 6.6, "8", "8", "8")
		_ball(img, Vector2(44, 54), 4.6, "0", "0", "9")
	else:
		_seg(img, Vector2(40, 54), Vector2(48, 54), 2.5, "9")
		_dot(img, 44, 55, "0")
	return img


## Tour du palais : fût de cristal, fenêtres éclairées, flèche.
static func _spire(w: int, h: int, floors: int) -> Image:
	var img := _new(w, h)
	var c := float(w / 2)
	var body := int(float(h) * 0.42)
	for sd: float in [-1.0, 1.0]: # contreforts
		_crystal(img, Vector2(c + sd * c * 0.62, h - 1), Vector2(c + sd * c * 0.78, float(h) * 0.5), c * 0.55)
	for y in range(body, h):
		var hw := c * (0.44 + 0.12 * float(y - body) / float(h - body))
		for x in range(w):
			var dx := (float(x) - c) / hw
			if absf(dx) <= 1.0:
				img.set_pixel(x, y, _c("5" if dx < -0.72 else ("6" if dx < -0.1 else ("7" if dx < 0.55 else "8"))))
	_crystal(img, Vector2(c, body + 2), Vector2(c, 0), c * 1.15)
	_rect(img, int(c - c * 0.6), body, int(c * 1.2) + 1, 2, "5")
	for i in range(floors): # fenêtres en ogive
		var y := body + 6 + i * int(float(h - body - 8) / float(floors))
		var ww := maxi(2, w / 9)
		_rect(img, int(c) - ww / 2, y, ww, 6, "y" if i % 2 == 0 else "1")
		_dot(img, int(c), y - 1, "1")
	return img


## Glacier où dort un mammouth ; 1 : l'œil s'ouvre, la glace se fend.
static func _glacier(awake: bool) -> Image:
	var img := _new(119, 104)
	for cr: Array in [[14, 103, 6, 52, 22.0], [104, 103, 114, 46, 22.0], [30, 103, 22, 24, 30.0], [90, 103, 99, 20, 30.0], [59, 103, 59, 0, 74.0]]:
		_crystal(img, Vector2(cr[0], cr[1]), Vector2(cr[2], cr[3]), float(cr[4]))
	# Silhouette : dos, tête bombée, trompe, défenses.
	var ink := "9"
	_ball(img, Vector2(66, 72), 21.0, ink, ink, ink)
	_ball(img, Vector2(76, 80), 16.0, ink, ink, ink)
	_ball(img, Vector2(45, 58), 14.0, ink, ink, ink)
	_ball(img, Vector2(45, 49), 8.0, ink, ink, ink)
	for x: int in [54, 64, 76, 86]:
		_rect(img, x - 4, 82, 9, 21, ink)
	for x in range(50, 92, 3): # toison
		_seg(img, Vector2(x, 88), Vector2(x - 1, 95 + x % 4), 1.5, ink)
	_tri(img, Vector2(50, 52), Vector2(60, 56), Vector2(56, 72), "0") # oreille
	for i in range(5): # crins
		_seg(img, Vector2(39 + 3 * i, 43), Vector2(41 + 4 * i, 48 + i), 1.0, "0")
	var last := Vector2(37, 64)
	for i in range(1, 13):
		var u := float(i) / 12.0
		var p := Vector2(37.0 - 7.0 * sin(u * 2.6), 64.0 + 32.0 * u)
		_seg(img, last, p, 8.0 - 4.5 * u, ink)
		last = p
	for off: float in [0.0, 7.0]: # défenses
		last = Vector2(41.0 + off, 68)
		for i in range(1, 15):
			var u := float(i) / 14.0
			var p := Vector2(41.0 + off - 24.0 * sin(u * 2.0), 68.0 + 23.0 * sin(u * 2.5) - 8.0 * u)
			_seg(img, last, p, 2.6 * (1.0 - u) + 1.2, "5" if off == 0.0 else "6")
			last = p
	if awake:
		_ball(img, Vector2(41, 56), 3.4, "o", "y", "1")
		_rect(img, 40, 55, 2, 3, "n")
		for sg: Array in [[59, 2, 66, 22], [66, 22, 56, 36], [56, 36, 70, 48], [66, 22, 82, 34], [82, 34, 92, 58], [56, 36, 36, 42], [70, 48, 74, 66], [36, 42, 24, 62], [92, 58, 84, 80]]:
			_seg(img, Vector2(sg[0], sg[1]), Vector2(sg[2], sg[3]), 2.0, "5")
	else:
		_seg(img, Vector2(38, 57), Vector2(44, 57), 1.5, "7")
	for p: Array in [[48, 20], [52, 30], [78, 30], [30, 60], [96, 50]]: # éclats de lumière
		_rect(img, p[0], p[1], 2, 8, "5")
	return img


## Manchot : 0 et 1 glisse sur le ventre (vers la droite), 2 debout.
static func _penguin(k: int) -> Image:
	if k == 2:
		var st := _new(21, 29)
		_ball(st, Vector2(10, 17), 9.0, "0", "9", "9")
		_ball(st, Vector2(10, 19), 6.6, "6", "5", "5")
		_ball(st, Vector2(10, 7), 6.4, "0", "9", "9")
		_ball(st, Vector2(10, 9), 3.6, "5", "5", "5")
		for sd: float in [-1.0, 1.0]:
			_seg(st, Vector2(10.0 + sd * 8.0, 13), Vector2(10.0 + sd * 10.0, 21), 3.0, "0")
			_rect(st, int(10.0 + sd * 3.0), 6, 1, 2, "n")
			_rect(st, int(10.0 + sd * 4.0) - 1, 26, 4, 2, "o")
		_tri(st, Vector2(8, 9), Vector2(12, 9), Vector2(10, 13), "o")
		return st
	var img := _new(41, 23)
	for y in range(23):
		for x in range(41):
			var q := Vector2((float(x) - 18.0) / 15.0, (float(y) - 13.0) / 7.0)
			if q.length() < 1.0:
				img.set_pixel(x, y, _c("5" if q.y > 0.25 else ("9" if q.y < -0.4 else "0")))
	_ball(img, Vector2(32, 10), 6.0, "0", "9", "9")
	_ball(img, Vector2(34, 12), 3.0, "5", "5", "5")
	_tri(img, Vector2(36, 9), Vector2(36, 13), Vector2(41, 11), "o")
	_dot(img, 34, 9, "5")
	_seg(img, Vector2(18, 11), Vector2(8.0 if k == 0 else 12.0, 3.0 if k == 0 else 1.0), 3.0, "0")
	_rect(img, 0, 11, 4, 2, "o")
	_rect(img, 1, 15, 4, 2, "o")
	return img
