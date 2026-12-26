class_name NecroArt2
extends NecroArt
## Images des sorts du Nécromancien, suite (NecroSig2) : mêmes outils et même palette que NecroArt, qui les demande ici
## quand il ne connaît pas le nom.

const MORE := {
	"weakmark": ["....RR.....", "...RVVR....", "...RVUR....", "...RVR..R..", "....R..RVR.", "......RVUR.", ".....RVUR..", "...y.RUR...", "....yyR....", "....Wyy....", "...W..yy..."],
	"eyemark": ["....RRR....", "..RRQQQRR..", ".RbbQPQbbR.", "RbbQPnPQbbR", ".RbbQPQbbR.", "..RRQQQRR..", "....RrR....", ".....r.....", "....rrr....", ".....r....."],
	"bubble": ["..rrr..", ".rR..r.", "rR....r", "r.....r", "r.....r", ".r...r.", "..rrr.."],
	"nskull0": [".BBBBBBB.", "BBBBBBBBh", "BBBBBBBBh", "BnnBBnnBh", "BnnBBnnBh", "BBBnnBBhh", ".BBBBBBh.", ".BhBhBh..", ".BhBhBh.."],
	"nskull1": [".bbbbbbb.", "bRbbbbbbB", "bbbbbbbbB", "bPPbbPPbB", "bRQbbRQbB", "bbbnnbbBB", ".bbbbbbB.", ".bBbBbB..", ".bBbBbB.."],
}


## Image du lot, ou null si ce nom n'est pas d'ici.
static func draw(name: String) -> Image:
	var k := int(name.right(1)) if name.right(1).is_valid_int() else 0
	match name:
		"star": return _star()
		"tusk": return _tusk()
		"bar0", "bar1", "bar2": return _bar([28, 17, 0][k])
		"lock0", "lock1": return _lock(k == 1)
		"puppet": return _puppet()
		"doll0", "doll1": return _doll(k == 1)
		"pin": return _pin()
		"rose0", "rose1", "rose2": return _rose(k)
		"stamp": return _stamper()
		"digger0", "digger1", "digger2": return _digger(k)
		"headstone": return _headstone()
		"bloom0", "bloom1": return _bloom(k == 1)
		"wall": return _wall()
		"cauldron": return _cauldron()
		"syringe0", "syringe1", "syringe2", "syringe3": return _syringe(k)
		"grail": return _grail()
		"bigdrop": return _bigdrop(["p", "r", "E", "R"])
		"tear": return _bigdrop(["Q", "P", "k", "R"])
		"gate": return _gate()
		"leaf": return _leaf()
		"rider0", "rider1": return _rider(k == 1)
		"drum": return _drum()
		"mallet": return _mallet()
		"altar": return _altar()
		"scream0", "scream1": return _scream(k == 1)
		"crown0", "crown1", "crown2": return _crown(k)
		"whale": return _whale()
		"quill": return _quill()
		"wave0", "wave1", "wave2": return _great_wave(k)
		"spike": return _spike()
		"core": return _core()
	return _rows(MORE[name]) if MORE.has(name) else null


static func _bone(img: Image, a: Vector2, b: Vector2, wide: float, lit: String = "b", dark: String = "B") -> void:
	var side := (b - a).normalized().orthogonal()
	_seg(img, a, b, wide, dark)
	_seg(img, a - side * 0.6, b - side * 0.6, maxf(1.0, wide - 1.0), lit)
	for e: Vector2 in [a, b]:
		for sd: float in [-1.0, 1.0]:
			_ball(img, e + side * sd * wide * 0.55, wide * 0.72, dark, lit, lit)


# ---------------------------------------------------------------- os

## Étoile de lancer : trois fémurs croisés, un crâne au moyeu.
static func _star() -> Image:
	var img := _new(47, 47)
	var c := Vector2(23, 23)
	for i in range(6):
		var d := Vector2.from_angle(TAU * float(i) / 6.0 + 0.3)
		_tri(img, c + d.rotated(0.42) * 9.0, c + d.rotated(0.2) * 20.0, c + d * 8.0, "V")
	for i in range(3):
		var d := Vector2.from_angle(PI * float(i) / 3.0 + 0.3)
		_bone(img, c - d * 18.5, c + d * 18.5, 3.0)
	_ball(img, c, 8.6, "S", "P", "Q")
	_big_skull(img, 16, 16, 2, "R")
	return img


## Défense d'ivoire courbe, cerclée, pointe en sang.
static func _tusk() -> Image:
	var img := _new(25, 72)
	for y in range(72):
		var u := float(y) / 71.0
		var c := 4.0 + 13.0 * sin(u * 1.5)
		var hw := 0.7 + 6.3 * pow(u, 0.75)
		for x in range(25):
			var d := (float(x) - c) / hw
			if absf(d) > 1.0:
				continue
			var ch := "b" if d < 0.15 else ("H" if d < 0.6 else "B")
			if d < -0.35 and d > -0.7:
				ch = "R"
			if y > 14 and (y + int(d * 2.0)) % 11 == 0:
				ch = "h"
			if y < 15 + int(3.0 * sin(float(x) * 2.1)):
				ch = "r" if d < 0.2 else "E"
			elif y > 62 + int(2.0 * sin(float(x) * 1.3)):
				ch = "w"
			img.set_pixel(x, y, _c(ch))
	return img


## Barreau de la cage : une côte qui monte, puis se courbe de « lean » pixels vers le sommet.
static func _bar(lean: int) -> Image:
	var img := _new(lean + 9, 56)
	var last := Vector2(4, 55)
	for i in range(1, 29):
		var a := PI * 0.5 * float(i) / 28.0
		var p := Vector2(4.0 + float(lean) * (1.0 - cos(a)), 55.0 - 53.0 * sin(a))
		_seg(img, last, p, 5.0 - 2.0 * float(i) / 28.0, "B")
		_seg(img, last + Vector2(-1, 0), p + Vector2(-1, 0), 3.0 - 1.5 * float(i) / 28.0, "b")
		if i % 7 == 3:
			_seg(img, p + Vector2(-2, 1), p + Vector2(2, -1), 1.0, "h")
		last = p
	return img


## Cadenas à tête de mort : fermé ou ouvert.
static func _lock(open: bool) -> Image:
	var img := _new(23, 30)
	var up := 0.0 if open else 4.0
	for i in range(23):
		var a := PI * float(i) / 22.0
		var p := Vector2(11.0 - cos(a) * 6.5 + (3.0 if open else 0.0), 7.0 + up - sin(a) * 6.0)
		_seg(img, p, p, 3.0, "M")
		_dot(img, int(p.x), int(p.y), "m")
	_rect(img, 3, 6 + int(up), 3, 7, "M")
	if not open:
		_rect(img, 16, 10, 3, 6, "M")
	for y in range(13, 30):
		var hw := 10.0 if y < 23 else 10.0 - float(y - 23) * 0.8
		for x in range(23):
			var dx := float(x) - 11.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("m" if dx < -hw + 1.5 or y == 13 else ("M" if dx < hw - 2.0 else "S")))
	_big_skull(img, 4, 15, 2, "r")
	return img


# ---------------------------------------------------------------- maléfices

## La croix d'attelle du marionnettiste, tenue par deux mains d'os sorties de leurs manches.
static func _puppet() -> Image:
	var img := _new(79, 50)
	for sd: float in [-1.0, 1.0]:
		var hx := 39.0 + sd * 22.0
		for y in range(26):
			var hw := 9.0 - float(y) * 0.12
			var c := hx + sd * (9.0 - float(y) * 0.32)
			for x in range(int(c - hw), int(c + hw) + 1):
				var ch := "P" if y > 22 else ("k" if absf(sin(float(x) * 0.8 + float(y) * 0.1)) < 0.25 else ("S" if x > int(c) else "T"))
				if y < 23 + int(2.0 * sin(float(x) * 1.7)):
					_dot(img, x, y, ch)
		_bone(img, Vector2(hx + sd * 2.0, 24), Vector2(hx, 31), 3.0)
	for y in range(37, 41):
		for x in range(3, 76):
			_dot(img, x, y, "W" if y < 39 else "w")
	for x in range(37, 42):
		for y in range(29, 49):
			_dot(img, x, y, "W" if x < 40 else "w")
	for x in range(3, 76, 9):
		_dot(img, x, 41, "R")
	_ball(img, Vector2(39, 39), 5.0, "E", "r", "p")
	for sd: float in [-1.0, 1.0]:
		var hx := 39.0 + sd * 22.0
		_ball(img, Vector2(hx, 33), 5.0, "B", "b", "b")
		for i in range(4):
			var x := hx - 6.0 + 4.0 * float(i)
			_seg(img, Vector2(x, 34), Vector2(x - 1.0, 42), 2.0, "B")
			_seg(img, Vector2(x, 34), Vector2(x - 1.0, 41), 1.0, "b")
	return img


## Poupée vaudou de toile cousue ; ses boutons s'allument.
static func _doll(lit: bool) -> Image:
	var img := _new(53, 62)
	for sd: float in [-1.0, 1.0]:
		_seg(img, Vector2(26.0 + sd * 8.0, 32), Vector2(26.0 + sd * 22.0, 27), 8.0, "H" if sd < 0.0 else "h")
		_seg(img, Vector2(26.0 + sd * 6.0, 46), Vector2(26.0 + sd * 9.0, 58), 9.0, "H" if sd < 0.0 else "h")
		_seg(img, Vector2(26.0 + sd * 18.0, 24), Vector2(26.0 + sd * 19.0, 32), 1.0, "r")
		_seg(img, Vector2(26.0 + sd * 13.0, 53), Vector2(26.0 + sd * 5.0, 54), 1.0, "r")
	for y in range(28, 52):
		var hw := 9.0 + float(y - 28) * 0.17
		for x in range(53):
			var dx := float(x) - 26.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("h" if dx > hw * 0.45 or (x + y) % 4 == 0 else "H"))
	for y in range(30):
		for x in range(53):
			var p := Vector2(float(x) - 26.0, (float(y) - 15.0) * 1.08)
			if p.length() < 14.5 + 0.7 * sin(p.angle() * 9.0):
				img.set_pixel(x, y, _c("h" if p.x > 6.0 or (x * 3 + y) % 7 == 0 else ("b" if p.x < -6.0 and p.y < -3.0 else "H")))
	for i in range(9): # crinière de laine
		_seg(img, Vector2(15.0 + 2.7 * float(i), 4.0 - 2.0 * sin(float(i) * 0.4)), Vector2(12.0 + 3.4 * float(i), 7.0 * float(i % 2) - 1.0), 2.0, "s" if i % 2 == 0 else "E")
	for sd: float in [-1.0, 1.0]:
		var e := Vector2(26.0 + sd * 6.0, 14)
		_ball(img, e, 4.4, "n", "k", "S")
		if lit:
			_ball(img, e, 3.4, "r", "p", "R")
		_seg(img, e + Vector2(-2, -2), e + Vector2(2, 2), 1.0, "R" if lit else "r")
		_seg(img, e + Vector2(2, -2), e + Vector2(-2, 2), 1.0, "R" if lit else "r")
	_seg(img, Vector2(17, 22), Vector2(35, 22), 1.0, "k")
	for x in range(18, 36, 3):
		_seg(img, Vector2(x, 20), Vector2(x, 24), 1.0, "k")
	# Le cœur rapiécé, cible des aiguilles.
	for y in range(33, 47):
		for x in range(17, 36):
			var q := Vector2((float(x) - 26.0) / 8.0, (38.0 - float(y)) / 8.0)
			if pow(q.x * q.x + q.y * q.y - 0.6, 3.0) - q.x * q.x * pow(q.y, 3.0) < 0.0:
				img.set_pixel(x, y, _c("p" if lit and q.length() < 0.5 else ("r" if q.x < 0.3 else "E")))
	for i in range(4):
		_seg(img, Vector2(18.0 + 5.0 * float(i), 48), Vector2(20.0 + 5.0 * float(i), 51), 1.0, "k")
	return img


## Aiguille à tête de perle, pointe à gauche.
static func _pin() -> Image:
	var img := _new(56, 11)
	for x in range(48):
		_dot(img, x, 5, "R" if x < 30 else "m")
		if x > 5:
			_dot(img, x, 6, "M")
	_ball(img, Vector2(50, 5), 5.0, "E", "r", "p")
	_dot(img, 48, 3, "R")
	return img


## Rose noire sur sa tige d'épines : en bouton, ouverte, fanée.
static func _rose(k: int) -> Image:
	var img := _new(33, 46)
	var c := [Vector2(16, 15), Vector2(16, 13), Vector2(22, 20)][k] as Vector2
	var last := Vector2(16, 45)
	for i in range(1, 15):
		var u := float(i) / 14.0
		var p := Vector2(16, 45).lerp(c, u) + Vector2(3.0 * sin(u * 5.0) - (6.0 * sin(u * PI) if k == 2 else 0.0), -5.0 * sin(u * PI) * float(k == 2))
		_seg(img, last, p, 2.0, "J" if k == 2 else "v")
		if i % 3 == 1:
			_dot(img, int(p.x) + (3 if i % 2 == 0 else -2), int(p.y), "R" if k < 2 else "h")
		last = p
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(16, 36), Vector2(16.0 + sd * 12.0, 30.0 + 7.0 * float(k == 2)), Vector2(16.0 + sd * 6.0, 38.0), "g" if k < 2 and sd < 0.0 else ("v" if k < 2 else "J"))
	if k == 0:
		_ball(img, c, 5.5, "k", "P", "Q")
		_tri(img, c + Vector2(-4, 1), c + Vector2(4, 1), c + Vector2(1, -9), "P")
		_seg(img, c + Vector2(0, -7), c + Vector2(-1, 3), 1.0, "R")
		return img
	# Trois rangs de pétales, du plus large au cœur, chacun bordé de clair en haut à gauche.
	var big := 1.0 if k == 1 else 0.62
	for ring: Array in [[6, 8.0, 5.0, "S", "P", "Q", 0.3], [5, 4.8, 4.2, "S", "P", "Q", 0.95], [3, 2.3, 3.0, "P", "Q", "R", 0.2]]:
		for i in range(int(ring[0])):
			var d := Vector2.from_angle(TAU * float(i) / float(ring[0]) + float(ring[6]))
			var at := c + d * float(ring[1]) * big
			_ball(img, at, float(ring[2]) * big + 1.0, "n", "n", "n")
			_ball(img, at, float(ring[2]) * big, ring[3] if k == 1 else "k", ring[4] if k == 1 else "S", ring[5] if k == 1 else "T")
	_ball(img, c, 2.0 * big, "k", "k", "S")
	return img


## Tampon de notaire des enfers : pommeau à tête de mort, socle encré.
static func _stamper() -> Image:
	var img := _new(67, 76)
	for y in range(14, 50):
		var u := float(y - 14) / 36.0
		var hw := 5.0 + 4.5 * absf(sin(u * PI * 1.5 + 0.4)) + 8.0 * pow(u, 5.0)
		for x in range(67):
			var dx := float(x) - 33.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("H" if dx < -hw * 0.5 else ("W" if dx < hw * 0.45 else "w")))
	for y in [27, 45]:
		_rect(img, 23, y, 21, 3, "y")
		_rect(img, 23, y + 2, 21, 1, "o")
	_ball(img, Vector2(33, 11), 11.0, "B", "b", "b")
	_big_skull(img, 23, 3, 3, "Q")
	# Socle rond : ses bords bas suivent l'ellipse du sceau.
	for x in range(67):
		var dx := (float(x) - 33.0) / 32.0
		if absf(dx) > 1.0:
			continue
		var bow := 9.0 * sqrt(1.0 - dx * dx)
		for y in range(int(56.0 - bow * 0.8), int(66.0 + bow) + 1):
			var v := float(y) - 57.0 - bow
			var ch := "T" if dx < -0.6 else ("S" if dx < 0.6 else "k")
			if v < -1.0: # dessus
				ch = "V" if v > -2.2 else ("U" if dx < 0.2 else "T")
			elif v < 0.5 or absf(v - 5.0) < 0.6:
				ch = "y" if dx < 0.3 else "o"
			elif v > 6.0:
				ch = "Q" if (x + y) % 5 < 2 else "P"
			elif x % 8 < 2:
				ch = "R"
			img.set_pixel(x, y, _c(ch))
	for y in range(44, 53): # pied du manche, posé sur le dessus
		var hw := 9.0 + 0.5 * float(y - 44)
		for x in range(int(33.0 - hw), int(33.0 + hw) + 1):
			_dot(img, x, y, "o" if y > 50 else ("H" if float(x) < 33.0 - hw * 0.5 else ("W" if float(x) < 33.0 + hw * 0.45 else "w")))
	return img


# ---------------------------------------------------------------- nécropole

## Fossoyeur en capuche : il plante sa pelle, il la lève pleine, il jette.
static func _digger(k: int) -> Image:
	var img := _new(61, 56)
	var lean: float = [5.0, 1.0, -2.0][k]
	var a := [Vector2(28, 20), Vector2(17, 38), Vector2(20, 36)][k] as Vector2
	var b := [Vector2(47, 51), Vector2(49, 31), Vector2(47, 10)][k] as Vector2
	var d := (b - a).normalized()
	for y in range(20, 56):
		var u := float(y - 20) / 35.0
		var hw := 7.0 + 6.0 * u + (1.5 * sin(float(y) * 2.0) if y > 52 else 0.0)
		var c := 19.0 + lean * (1.0 - u)
		for x in range(61):
			var dx := float(x) - c
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("U" if dx < -hw + 1.5 else ("k" if absf(sin(dx * 0.7 + u * 2.0)) < 0.24 else ("T" if dx < 0.0 else "S"))))
	_rect(img, int(12.0 + lean * 0.5), 37, 17, 2, "W")
	_ball(img, Vector2(19.0 + lean, 37), 1.5, "o", "y", "y")
	# Pelle : manche, lame, et la terre qu'elle porte.
	_seg(img, a, b, 2.0, "W")
	var side := d.orthogonal()
	for i in range(11):
		var hw := 4.5 if i < 7 else 4.5 - float(i - 6) * 1.1
		_seg(img, b + d * float(i) - side * hw, b + d * float(i) + side * hw, 1.0, "m" if i % 5 != 4 else "M")
	if k == 1:
		_ball(img, b + d * 4.0 + Vector2(0, -4), 5.5, "w", "W", "h")
	_seg(img, Vector2(20.0 + lean, 24), a.lerp(b, 0.28), 5.0, "S")
	_seg(img, Vector2(23.0 + lean, 25), a.lerp(b, 0.62), 5.0, "T")
	_ball(img, a.lerp(b, 0.28), 2.6, "B", "b", "b")
	_ball(img, a.lerp(b, 0.62), 2.6, "B", "b", "b")
	# Capuche et crâne tourné vers l'ouvrage.
	var h := Vector2(20.0 + lean * 1.4, 12.0 + maxf(0.0, lean) * 0.6)
	_ball(img, h, 10.0, "k", "S", "T")
	_tri(img, h + Vector2(-9, -3), h + Vector2(-2, -10), h + Vector2(-13, 6), "S")
	_ball(img, h + Vector2(3, 1), 7.2, "n", "n", "n")
	_ball(img, h + Vector2(4, 1), 5.4, "B", "b", "b")
	_rect(img, int(h.x) + 3, int(h.y) + 5, 6, 3, "b")
	for x in [4, 6, 8]:
		_rect(img, int(h.x) + x, int(h.y) + 6, 1, 2, "n")
	for x in [2, 6]:
		_rect(img, int(h.x) + x, int(h.y), 3, 3, "n")
		_dot(img, int(h.x) + x + 1, int(h.y) + 1, "g")
	return img


static func _headstone() -> Image:
	var img := _new(35, 46)
	for y in range(46):
		for x in range(35):
			var dx := float(x) - 17.0
			var hw := 14.0 * sqrt(maxf(0.0, 1.0 - pow((14.0 - float(y)) / 14.0, 2.0))) if y < 14 else 14.0
			if y > 40:
				hw = 17.0
			if absf(dx) > hw:
				continue
			var ch := "V" if dx < -hw + 2.0 or y == 41 else ("S" if dx > hw - 3.0 else ("U" if (x * 5 + y * 7) % 13 < 2 else "T"))
			if y > 34 and y < 41 and (x * 3 + y) % 7 < 3:
				ch = "v"
			img.set_pixel(x, y, _c(ch))
	_big_skull(img, 10, 7, 2, "g")
	for y in [25, 29, 33]:
		_rect(img, 9 + y % 4, y, 16 - y % 5, 1, "S")
	_seg(img, Vector2(27, 8), Vector2(23, 17), 1.0, "k")
	_seg(img, Vector2(23, 17), Vector2(27, 24), 1.0, "k")
	return img


## Fleur carnivore : un crâne au cœur des pétales, gueule close ou béante.
static func _bloom(open: bool) -> Image:
	var img := _new(41, 41)
	var c := Vector2(20, 19)
	for ring in range(2):
		for i in range(9):
			var a := TAU * (float(i) + 0.5 * float(ring)) / 9.0
			var d := Vector2.from_angle(a)
			var far := (20.0 if ring == 0 else 15.0) * (1.0 if open else 0.88)
			var ch := ("s" if ring == 0 else "P") if (d.x + d.y) > 0.0 else ("E" if ring == 0 else "Q")
			_tri(img, c + d * far, c + d.rotated(0.36) * 9.0, c + d.rotated(-0.36) * 9.0, ch)
			_seg(img, c + d * 8.0, c + d * (far - 4.0), 1.0, "p" if ring == 0 else "R")
	var top := -4 if open else 0
	if open:
		_ball(img, c + Vector2(0, 5), 7.0, "n", "E", "E")
	_ball(img, c + Vector2(0, -2 + top), 8.6, "B", "b", "b")
	for sd: float in [-1.0, 1.0]:
		_ball(img, c + Vector2(sd * 4.0, -1 + top), 2.8, "n", "n", "n")
		_dot(img, int(c.x + sd * 4.0), int(c.y) - 1 + top, "p")
		_dot(img, int(c.x + sd * 4.0), int(c.y) - 2 + top, "R")
	_rect(img, 19, 21 + top, 3, 2, "n")
	var jaw := 28 if open else 24
	_rect(img, 15, 24 + top, 11, 2, "b")
	_rect(img, 15, jaw + 2, 11, 3, "B")
	for x in range(15, 26, 2):
		_rect(img, x, 26 + top, 1, 2, "R")
		_rect(img, x + 1 if x < 25 else x, jaw, 1, 2, "R")
	return img


## Mur des catacombes : dix niches sur deux rangs, corniche de crânes et de fémurs, cierges.
static func _wall() -> Image:
	var img := _new(107, 62)
	for y in range(8, 62):
		for x in range(3, 104):
			var row := (y - 8) / 6
			var q := x + (4 if row % 2 == 0 else 0)
			var ch := "S" if (y - 8) % 6 == 0 or q % 9 == 0 else ("T" if hash(Vector2i(q / 9, row)) % 3 != 0 else "U")
			if (y - 8) % 6 == 1 and ch != "S":
				ch = "U"
			img.set_pixel(x, y, _c(ch))
	for i in range(13):
		_ball(img, Vector2(6.0 + 7.9 * float(i), 5), 3.6, "B", "b", "b")
		_dot(img, int(5.0 + 7.9 * float(i)), 5, "n")
		_dot(img, int(7.0 + 7.9 * float(i)), 5, "n")
	_rect(img, 1, 9, 105, 3, "b")
	_rect(img, 1, 11, 105, 1, "B")
	_rect(img, 0, 57, 107, 5, "U")
	_rect(img, 0, 57, 107, 1, "V")
	_rect(img, 0, 60, 107, 2, "S")
	for i in range(10):
		var c := niche(i)
		for y in range(-9, 8):
			for x in range(-8, 9):
				var e := 8.0 if y > -2 else 8.0 * sqrt(maxf(0.0, 1.0 - pow(float(y + 2) / 7.5, 2.0)))
				if absf(float(x)) <= e:
					img.set_pixel(int(c.x) + x, int(c.y) + y, _c("b" if absf(float(x)) > e - 1.2 else ("n" if y < 5 else "k")))
	for i in range(4):
		for y0 in [27, 48]:
			var x := 24 + 19 * i
			_rect(img, x, y0, 2, 5, "R")
			_rect(img, x, y0 - 3, 2, 3, "o")
			_dot(img, x, y0 - 4, "y")
	return img


## Centre de la niche i dans l'image du mur.
static func niche(i: int) -> Vector2:
	return Vector2(15.0 + 19.0 * float(i % 5), 24.0 + 21.0 * float(i / 5))


# ---------------------------------------------------------------- sang

static func _cauldron() -> Image:
	var img := _new(61, 54)
	for x in [10, 46]:
		_tri(img, Vector2(x, 40), Vector2(x + 6, 40), Vector2(x + (1 if x < 30 else 5), 54), "S")
	for y in range(9, 48):
		var u := (float(y) - 28.0) / 20.0
		var hw := 28.0 * sqrt(maxf(0.0, 1.0 - u * u)) if y > 20 else 22.0 + 3.0 * absf(float(y) - 15.0) * 0.4
		for x in range(61):
			var dx := float(x) - 30.0
			if absf(dx) > hw:
				continue
			var lit := -dx / hw * 0.7 - u * 0.5
			img.set_pixel(x, y, _c("T" if lit > 0.55 else ("S" if lit > -0.1 else "k")))
			if dx < -hw + 3.0 and y > 22 and y < 36:
				img.set_pixel(x, y, _c("U"))
	for y in range(3, 13):
		for x in range(61):
			var q := Vector2((float(x) - 30.0) / 27.0, (float(y) - 8.0) / 4.8)
			if q.length() < 1.0:
				img.set_pixel(x, y, _c("U" if q.length() > 0.86 and y < 9 else ("T" if q.length() > 0.86 else ("p" if (x * 3 + y * 5) % 11 < 2 else ("r" if y < 9 else "E")))))
	for x in [10, 22, 41, 47]: # coulures
		_rect(img, x, 11, 2, 6 + (x * 7) % 9, "r")
	for sd: float in [-1.0, 1.0]:
		for i in range(12):
			var a := TAU * float(i) / 12.0
			_rect(img, int(30.0 + sd * 27.0 + cos(a) * 3.0), int(24.0 + sin(a) * 4.5), 2, 2, "M")
	_big_skull(img, 20, 20, 3, "p")
	return img


## Seringue de verre, aiguille en bas : de vide (0) à pleine (3).
static func _syringe(k: int) -> Image:
	var img := _new(33, 86)
	_seg(img, Vector2(16, 85), Vector2(16, 64), 1.0, "R")
	_rect(img, 17, 64, 1, 19, "M")
	_tri(img, Vector2(10, 62), Vector2(23, 62), Vector2(16.5, 71), "M")
	_rect(img, 6, 59, 21, 3, "y")
	_rect(img, 6, 61, 21, 1, "o")
	var level := 57 - k * 11 # haut du sang, et bas du piston
	for y in range(20, 59):
		for x in range(7, 26):
			var ch := "S"
			if x == 7 or x == 25:
				ch = "V"
			elif y >= level:
				ch = "p" if x < 11 else ("r" if x < 20 else "E")
				if y == level:
					ch = "R"
			elif y >= level - 3:
				ch = "b"
			elif x > 13 and x < 19:
				ch = "b" if x < 17 else "B"
			if x == 10 and y < level - 3:
				ch = "R"
			img.set_pixel(x, y, _c(ch))
	for y in range(24, 58, 5):
		_rect(img, 20, y, 5, 1, "V")
	_rect(img, 4, 18, 25, 3, "y")
	var top := maxi(0, level - 47)
	_rect(img, 14, top + 10, 5, maxi(0, 9 - top), "b")
	_rect(img, 3, top + 7, 27, 3, "b")
	_rect(img, 3, top + 9, 27, 1, "B")
	_big_skull(img, 13, top, 1, "p")
	return img


## Graal d'or serti de rubis, plein de sang.
static func _grail() -> Image:
	var img := _new(55, 62)
	for y in range(5, 34):
		var u := float(y - 5) / 29.0
		var hw := 25.0 * sqrt(maxf(0.0, 1.0 - pow(u, 2.4)))
		for x in range(55):
			var dx := float(x) - 27.0
			if absf(dx) <= hw:
				var ch := "A" if dx < -hw * 0.66 else ("y" if dx < hw * 0.2 else ("o" if dx < hw * 0.75 else "W"))
				if y in [12, 13, 25]:
					ch = "W" if ch != "A" else "o"
				img.set_pixel(x, y, _c(ch))
	for y in range(0, 10):
		for x in range(55):
			var q := Vector2((float(x) - 27.0) / 26.5, (float(y) - 5.0) / 4.6)
			if q.length() < 1.0:
				img.set_pixel(x, y, _c("y" if q.length() > 0.85 else ("p" if y < 4 and x % 7 < 4 else "r")))
	for i in range(5):
		var c := Vector2(8.0 + 9.5 * float(i), 19)
		_ball(img, c, 3.0, "E", "r", "p")
	for y in range(33, 50):
		var hw := 3.0 + 3.5 * exp(-pow(float(y - 40) / 2.4, 2.0))
		for x in range(int(27.0 - hw), int(27.0 + hw) + 1):
			_dot(img, x, y, "A" if float(x) < 27.0 - hw * 0.4 else ("y" if float(x) < 27.0 + hw * 0.3 else "o"))
	_ball(img, Vector2(27, 40), 2.6, "E", "r", "p")
	for y in range(50, 62):
		var hw := 5.0 + 1.3 * float(y - 50)
		for x in range(int(27.0 - hw), int(27.0 + hw) + 1):
			_dot(img, x, y, "o" if y > 59 else ("A" if float(x) < 27.0 - hw * 0.5 else ("y" if float(x) < 27.0 + hw * 0.4 else "W")))
	return img


static func _bigdrop(pal: Array) -> Image:
	var img := _new(19, 30)
	for y in range(30):
		var hw := 8.6 * pow(float(y) / 19.0, 1.4) if y < 19 else 8.6 * sqrt(maxf(0.0, 1.0 - pow(float(y - 19) / 10.0, 2.0)))
		for x in range(19):
			var dx := float(x) - 9.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c(pal[0] if dx < -hw * 0.45 and y > 10 else (pal[1] if dx < hw * 0.5 else pal[2])))
	_rect(img, 4, 17, 2, 5, pal[3])
	return img


## Couronne d'éclaboussure : elle jaillit, se dresse en pointes, retombe en perles.
static func _crown(k: int) -> Image:
	var img := _new(59, 40)
	var tall: float = [13.0, 27.0, 18.0][k]
	var wide: float = [17.0, 22.0, 25.0][k]
	for back in [true, false]:
		for i in range(10):
			var a := PI * (float(i) + 0.5) / 10.0
			var s := -1.0 if back else 1.0
			var base := Vector2(29.0 + cos(a) * wide * 0.82, 33.0 + s * sin(a) * 4.0)
			var top := base + Vector2(cos(a) * tall * 0.36, -tall * (0.72 + 0.28 * sin(float(i) * 2.6)) + (0.0 if back else 3.0))
			if k < 2:
				_tri(img, base + Vector2(-3.4, 0), base + Vector2(3.4, 0), top, "E" if back else ("p" if i > 8 else ("r" if i > 3 else "s")))
			else:
				_ball(img, base.lerp(top, 0.4), 1.6, "E", "r", "p")
			_ball(img, top + Vector2(0, -1), 2.3 if k > 0 else 1.5, "E", "r" if not back else "E", "p")
		if back:
			for x in range(int(29.0 - wide), int(29.0 + wide) + 1):
				var q := (float(x) - 29.0) / wide
				var h := 4.5 * sqrt(maxf(0.0, 1.0 - q * q))
				_seg(img, Vector2(x, 33.0 - h), Vector2(x, 33.0 + h), 1.0, "E")
	for x in range(int(29.0 - wide), int(29.0 + wide) + 1):
		var q := (float(x) - 29.0) / wide
		var h := 4.5 * sqrt(maxf(0.0, 1.0 - q * q))
		var lip := 6.0 if k < 2 else 2.5
		_seg(img, Vector2(x, 33.0 + h - lip), Vector2(x, 33.0 + h), 1.0, "p" if q < -0.8 else ("r" if q < 0.4 else "s"))
	return img


## Baleine d'os, de profil vers la droite : la chair n'est plus qu'un voile de sang.
static func _whale() -> Image:
	var img := _new(138, 66)
	for x in range(138):
		var u := float(x) / 137.0
		var top := 30.0 - 21.0 * sin(clampf(u * 1.06, 0.0, 1.0) * PI * 0.72) + 8.0 * pow(maxf(0.0, u - 0.7) / 0.3, 2.0)
		var low := 34.0 + 27.0 * pow(sin(clampf(u, 0.0, 1.0) * PI * 0.9), 1.4) * smoothstep(0.1, 0.55, u) - 10.0 * pow(maxf(0.0, u - 0.8) / 0.2, 2.0)
		if x < 12:
			continue
		for y in range(int(top), int(low) + 1):
			var v := (float(y) - top) / maxf(1.0, low - top)
			img.set_pixel(x, y, _c("s" if v < 0.16 else ("E" if (x * 3 + y * 5) % 9 < 7 or v < 0.6 else "s")))
	# Nageoire caudale, dorsale et pectorale.
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(17, 32), Vector2(0, 32.0 + sd * 20.0), Vector2(9, 32.0 + sd * 3.0), "s")
		for i in range(3):
			_seg(img, Vector2(15, 32), Vector2(1.0 + 3.0 * float(i), 32.0 + sd * (19.0 - 5.0 * float(i))), 1.0, "b")
	_tri(img, Vector2(44, 17), Vector2(33, 6), Vector2(32, 21), "s")
	# Échine, côtes.
	var last := Vector2(14, 32)
	for i in range(1, 25):
		var u := float(i) / 24.0
		var p := Vector2(14.0 + 78.0 * u, 32.0 - 15.0 * sin(u * PI * 0.62))
		_seg(img, last, p, 2.0, "B")
		_ball(img, p, 1.6 + 1.6 * u, "B", "b", "b")
		_seg(img, p, p + Vector2(-2, -3.0 - 3.0 * u), 1.0, "b")
		if i > 9 and i % 2 == 0:
			var len := 32.0 * sin((u - 0.3) * PI * 0.95)
			var q := p
			for j in range(1, 11):
				var v := float(j) / 10.0
				var r := p + Vector2(-9.0 * sin(v * 2.4), len * v)
				_seg(img, q, r, 2.0, "b" if v < 0.6 else "B")
				q = r
		last = p
	var hand := Vector2(88, 44)
	for i in range(4):
		_seg(img, hand, hand + Vector2(-20.0 + 5.0 * float(i), 11.0 + 3.0 * float(i)), 2.0, "b" if i % 2 == 0 else "B")
	# Crâne : long rostre arqué, orbite en feu, mâchoire en berceau et fanons.
	for i in range(30):
		var u := float(i) / 29.0
		var p := Vector2(90.0 + 46.0 * u, 18.0 + 9.0 * u * u + 8.0 * pow(u, 6.0))
		_seg(img, p, p + Vector2(0, 9.0 * (1.0 - u) + 2.0), 2.0, "b" if i % 9 != 8 else "B")
		var m := Vector2(90.0 + 46.0 * u, 41.0 + 13.0 * sin(u * PI * 0.8) - 6.0 * u)
		_seg(img, m, m + Vector2(0, 3), 2.0, "b")
		_dot(img, int(m.x), int(m.y) + 4, "B")
		if i > 3 and i % 2 == 0:
			_seg(img, p + Vector2(0, 9.0 * (1.0 - u) + 3.0), Vector2(p.x, lerpf(p.y + 12.0, m.y - 2.0, 0.55)), 1.0, "H")
	_ball(img, Vector2(94, 28), 8.0, "B", "b", "b")
	_ball(img, Vector2(96, 29), 4.0, "n", "n", "n")
	_ball(img, Vector2(96, 29), 2.0, "r", "p", "R")
	return img


# ---------------------------------------------------------------- ténèbres

## Plume de corbeau taillée : le bec d'or est au milieu du bord bas.
static func _quill() -> Image:
	var img := _new(33, 96)
	for y in range(0, 74):
		var u := float(y) / 73.0
		var c := 16.0 + 8.0 * pow(1.0 - u, 2.0)
		var hw := 11.0 * pow(sin(clampf(u * 0.93 + 0.05, 0.0, 1.0) * PI), 0.55)
		for x in range(33):
			var dx := float(x) - c
			var notch := fposmod(float(y) + absf(dx) * 1.3, 13.0) < 1.6 and absf(dx) > 3.0
			if absf(dx) > hw or notch:
				continue
			var ch := "k" if dx > 0.0 else "S"
			if fposmod(float(y) + absf(dx) * 1.3, 4.0) < 1.0:
				ch = "P" if dx < 0.0 else "S"
			if dx < -hw + 2.0:
				ch = "Q"
			img.set_pixel(x, y, _c(ch))
	for y in range(3, 84):
		var u := minf(1.0, float(y) / 73.0)
		_rect(img, int(16.0 + 8.0 * pow(1.0 - u, 2.0)), y, 2 if y > 40 else 1, 1, "V")
	for y in range(82, 96):
		var hw := 3.5 * (1.0 - float(y - 82) / 14.0)
		for x in range(int(16.5 - hw), int(16.5 + hw) + 1):
			_dot(img, x, y, "y" if x < 17 else "o")
	_rect(img, 16, 87, 1, 8, "k")
	return img


## La Grande Vague : elle se cabre, s'enroule vers la droite, et son écume se change en serres.
static func _great_wave(k: int) -> Image:
	var img := _new(84, 70)
	var rise: float = [0.55, 1.0, 0.86][k]
	var over: float = [0.0, 0.0, 9.0][k] # la crête plonge
	var fix := func(p: Vector2) -> Vector2: return Vector2(p.x + 6.0 + over * 0.5 * clampf(p.x / 50.0 - 0.4, 0.0, 1.0), 69.0 - (65.0 - p.y) * rise + over * 1.3 * clampf(p.x / 40.0 - 0.7, 0.0, 1.0))
	var out: Array[Vector2] = []
	for i in range(25):
		out.append(fix.call(Vector2(0, 65).bezier_interpolate(Vector2(20, 54), Vector2(18, 10), Vector2(44, 9), float(i) / 24.0)))
	for i in range(1, 17):
		out.append(fix.call(Vector2(44, 9).bezier_interpolate(Vector2(60, 8), Vector2(68, 20), Vector2(61, 32), float(i) / 16.0)))
	var under: Array[Vector2] = []
	for i in range(1, 21):
		under.append(fix.call(Vector2(61, 32).bezier_interpolate(Vector2(56, 18), Vector2(34, 20), Vector2(40, 44), float(i) / 20.0)))
	for i in range(1, 11):
		under.append(fix.call(Vector2(40, 44).bezier_interpolate(Vector2(42, 56), Vector2(52, 62), Vector2(68, 65), float(i) / 10.0)))
	var poly := PackedVector2Array(out + under)
	for y in range(70):
		for x in range(84):
			var p := Vector2(float(x) + 0.5, float(y) + 0.5)
			if not Geometry2D.is_point_in_polygon(p, poly):
				continue
			# Les bandes suivent le dos de la vague.
			var far := 999.0
			for q in out:
				far = minf(far, p.distance_to(q))
			var ch: String = "R" if far < 1.8 else ("Q" if far < 3.6 else (["k", "S", "P", "k", "P", "S", "k", "Q"][int(far / 2.1) % 8]))
			img.set_pixel(x, y, _c(ch))
	# Serres d'écume : sur le dos de la crête, puis sous la lèvre.
	for i in range(15, out.size(), 3):
		var a: Vector2 = out[i]
		var way := (out[mini(i + 1, out.size() - 1)] - out[i - 1]).normalized()
		var long := (4.0 + 3.0 * absf(sin(float(i) * 1.9))) * rise
		var mid := a + way.rotated(-0.75) * long
		_seg(img, a, mid, 3.0, "Q")
		_seg(img, a, mid, 2.0, "R")
		for fork: float in [-0.5, 0.5]:
			_seg(img, mid, mid + way.rotated(fork) * long * 0.75, 1.5, "R")
	for i in range(0, 12, 3):
		var a: Vector2 = under[i]
		var long := (5.0 + 4.0 * absf(sin(float(i) * 1.3 + 1.0))) * rise
		var mid := a + Vector2(0.25, 1.0) * long * 0.7
		_seg(img, a, mid, 3.0, "Q")
		_seg(img, a, mid, 1.5, "R")
		_seg(img, mid, mid + Vector2(-0.7, 0.8) * long * 0.5, 1.5, "R")
	for i in range(9): # embruns
		_ball(img, (out[out.size() - 1] as Vector2) + Vector2(3.0 + 7.0 * absf(sin(float(i) * 2.7)), -16.0 + 3.6 * float(i)), 1.0, "Q", "R", "R")
	return img


## Lame de ténèbres cristallisées, base au milieu du bord bas.
static func _spike() -> Image:
	var img := _new(17, 88)
	for y in range(88):
		var u := float(y) / 87.0
		var hw := 7.8 * (pow(u / 0.8, 0.8) if u < 0.8 else 1.0 - (u - 0.8) * 1.6)
		for x in range(17):
			var dx := float(x) - 8.0
			if absf(dx) > hw:
				continue
			var ch := "S" if dx < -hw * 0.25 else ("n" if dx < hw * 0.4 else "k")
			if dx < -hw + 1.3:
				ch = "R"
			elif dx > hw - 1.3:
				ch = "Q"
			elif absf(dx + hw * 0.25) < 0.7:
				ch = "P"
			img.set_pixel(x, y, _c(ch))
	return img


static func _core() -> Image:
	var img := _new(35, 35)
	for y in range(35):
		for x in range(35):
			var p := Vector2(float(x) - 17.0, float(y) - 17.0)
			var r := p.length()
			if r < 16.5:
				img.set_pixel(x, y, _c("R" if r > 14.8 else ("Q" if r > 12.8 else ("P" if r > 11.0 else "n"))))
	return img


# ---------------------------------------------------------------- arbre et ultime

## Porte des Enfers : arche d'ossements et de crânes, clé de voûte cornue ; l'ouverture (45 × 62) reste vide.
static func _gate() -> Image:
	var img := _new(101, 98)
	var c := Vector2(50, 58)
	for y in range(20, 98):
		for x in range(101):
			var dx := absf(float(x) - 50.0)
			var inside := (dx < 22.5 and y >= 58) or Vector2(dx, float(y) - 58.0).length() < 22.5
			var hull := (dx < 40.0 and y >= 58) or Vector2(dx, (float(y) - 58.0) * 1.06).length() < 40.0
			if y > 90:
				hull = dx < 46.0
			if inside or not hull:
				continue
			var row := y / 7
			var q := x + (5 if row % 2 == 0 else 0)
			var ch := "k" if y % 7 == 0 or q % 11 == 0 else ("S" if hash(Vector2i(q / 11, row)) % 3 != 0 else "T")
			if y > 90:
				ch = "U" if y == 91 else ("T" if y < 95 else "S")
			img.set_pixel(x, y, _c(ch))
	# Piliers : fémurs empilés entre deux chapelets de crânes.
	for sd: float in [-1.0, 1.0]:
		for i in range(3):
			_bone(img, Vector2(50.0 + sd * 31.0, 88.0 - 12.0 * float(i)), Vector2(50.0 + sd * 31.0, 79.0 - 12.0 * float(i)), 4.0)
		for i in range(4):
			_ball(img, Vector2(50.0 + sd * 38.0, 87.0 - 9.0 * float(i)), 4.2, "B", "b", "b")
			_rect(img, int(48.0 + sd * 38.0), int(86.0 - 9.0 * float(i)), 2, 2, "n")
			_rect(img, int(51.0 + sd * 38.0), int(86.0 - 9.0 * float(i)), 2, 2, "n")
	# Voussoirs : une couronne de crânes, sans un regard vers nous.
	for i in range(9):
		var a := PI * (float(i) + 0.5) / 9.0
		if i == 4:
			continue
		var p := c + Vector2(cos(a), -sin(a)) * 31.0
		_ball(img, p, 6.0, "B", "b", "b")
		for e in [-2, 1]:
			_rect(img, int(p.x) + e, int(p.y), 2, 2, "g")
		_rect(img, int(p.x) - 2, int(p.y) + 4, 5, 1, "n")
	for sd: float in [-1.0, 1.0]: # cornes et flammes des piliers
		var last := Vector2(50.0 + sd * 9.0, 20)
		for i in range(1, 15):
			var u := float(i) / 14.0
			var p := Vector2(50.0 + sd * (9.0 + 27.0 * sin(u * 1.9)), 20.0 - 17.0 * u * u + 5.0 * sin(u * PI))
			_seg(img, last, p, 6.0 * (1.0 - u) + 1.0, "W" if i % 3 != 0 else "w")
			last = p
	_ball(img, Vector2(50, 22), 14.0, "B", "b", "b")
	_big_skull(img, 36, 11, 4, "g")
	return img


## Battant gauche : gonds à gauche, demi-tête de mort à droite ; deux battants clos forment le crâne entier.
static func _leaf() -> Image:
	var img := _new(23, 62)
	for y in range(62):
		for x in range(23):
			var top := 22.5 - sqrt(maxf(0.0, 22.5 * 22.5 - pow(22.5 - float(x), 2.0)))
			if float(y) < top:
				continue
			var ch := "k" if x % 6 == 0 else ("w" if (x / 6) % 2 == 0 else "W")
			if x == 22 or float(y) < top + 2.0:
				ch = "M"
			img.set_pixel(x, y, _c(ch))
	for y in [30, 52]:
		_rect(img, 0, y, 23, 3, "M")
		_rect(img, 0, y, 23, 1, "m")
		for x in range(2, 23, 5):
			_dot(img, x, y + 1, "k")
	var skull := _new(23, 62)
	_ball(skull, Vector2(23, 36), 11.0, "B", "b", "b")
	_rect(skull, 16, 44, 7, 7, "b")
	for y in range(62):
		for x in range(23):
			if skull.get_pixel(x, y).a > 0.5:
				img.set_pixel(x, y, skull.get_pixel(x, y))
	_ball(img, Vector2(18, 36), 3.4, "n", "n", "n")
	_rect(img, 17, 35, 2, 2, "g")
	_rect(img, 21, 41, 2, 3, "n")
	for x in [18, 21]:
		_rect(img, x, 46, 1, 5, "n")
	return img


## Cavalier spectral lancé droit sur nous, deux temps de galop.
static func _rider(up: bool) -> Image:
	var img := _new(35, 46)
	var j := -2 if up else 0
	_seg(img, Vector2(30, 0), Vector2(27, 34), 1.5, "W")
	_tri(img, Vector2(28, 2), Vector2(32, 2), Vector2(31, -3), "m")
	_tri(img, Vector2(29, 5), Vector2(29, 14), Vector2(18 if up else 20, 8), "g") # fanion
	for sd: float in [-1.0, 1.0]: # cape
		_tri(img, Vector2(17, 10 + j), Vector2(17.0 + sd * 15.0, 27 + j), Vector2(17, 30 + j), "v")
	_ball(img, Vector2(17, 17 + j), 6.0, "S", "T", "U")
	_ball(img, Vector2(17, 8 + j), 5.0, "B", "b", "b")
	for sd: float in [-1.0, 1.0]:
		_seg(img, Vector2(17.0 + sd * 4.0, 6 + j), Vector2(17.0 + sd * 8.0, 1 + j), 2.0, "M")
	_rect(img, 12, 3 + j, 11, 3, "M")
	for x in [14, 19]:
		_rect(img, x, 8 + j, 2, 2, "g")
	# Le cheval : poitrail de côtes, crâne allongé, jambes alternées.
	_ball(img, Vector2(17, 32 + j), 7.5, "k", "S", "T")
	for i in range(3):
		_seg(img, Vector2(11, 31 + j + 3 * i), Vector2(23, 31 + j + 3 * i), 1.0, "b")
	_seg(img, Vector2(13, 36 + j), Vector2(11, 45 if up else 39), 3.0, "b")
	_seg(img, Vector2(21, 36 + j), Vector2(23, 39 if up else 45), 3.0, "b")
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(17.0 + sd * 2.0, 19 + j), Vector2(17.0 + sd * 6.0, 20 + j), Vector2(17.0 + sd * 6.0, 14 + j), "b")
	for y in range(18, 34):
		var hw := 5.0 - 0.17 * float(y - 18) + (0.9 if y > 30 else 0.0)
		_seg(img, Vector2(17.0 - hw, y + j), Vector2(17.0 + hw, y + j), 1.0, "b" if y % 7 != 6 else "B")
	for x in [13, 19]:
		_rect(img, x, 21 + j, 3, 3, "n")
		_dot(img, x + 1, 22 + j, "G")
	for x in [15, 19]:
		_dot(img, x, 31 + j, "n")
	return img


## Tambour de guerre : fût cousu de lanières, peau tendue, crânes en trophée.
static func _drum() -> Image:
	var img := _new(65, 58)
	for sd: float in [-1.0, 1.0]:
		_bone(img, Vector2(32.0 + sd * 26.0, 55), Vector2(32.0 + sd * 10.0, 40), 5.0)
	for y in range(12, 53):
		var u := float(y - 12) / 40.0
		var hw := 29.0 - 8.0 * u * u
		for x in range(65):
			var dx := (float(x) - 32.0) / hw
			if absf(dx) > 1.0 or float(y) > 46.0 + 6.0 * sqrt(1.0 - dx * dx):
				continue
			var ch := "W" if dx < -0.35 else ("w" if dx < 0.55 else "k")
			# Laçage en zigzag.
			var z := absf(fposmod(asin(dx) * 3.2, 1.0) - 0.5) * 2.0
			if absf(z - fposmod(u * 1.15, 1.0)) < 0.11:
				ch = "H" if dx < 0.4 else "h"
			img.set_pixel(x, y, _c(ch))
	for y in range(0, 24):
		for x in range(65):
			var q := Vector2((float(x) - 32.0) / 31.5, (float(y) - 11.5) / 11.0)
			var d := q.length()
			if d < 1.0:
				img.set_pixel(x, y, _c("s" if d > 0.88 and y > 9 else ("r" if d > 0.88 else ("b" if q.x + q.y < 0.35 else "F" if d < 0.6 else "B"))))
	for i in range(8): # soleil de guerre peint sur la peau
		var d := Vector2(cos(TAU * float(i) / 8.0), sin(TAU * float(i) / 8.0) * 0.36)
		_seg(img, Vector2(32, 11.5) + d * 9.0, Vector2(32, 11.5) + d * 21.0, 1.5, "r")
	for y in range(8, 16):
		for x in range(25, 40):
			if Vector2((float(x) - 32.0) / 6.5, (float(y) - 11.5) / 3.0).length() < 1.0:
				img.set_pixel(x, y, _c("E"))
	_big_skull(img, 23, 27, 2, "r")
	for sd: float in [-1.0, 1.0]:
		_ball(img, Vector2(32.0 + sd * 20.0, 35), 4.6, "B", "b", "b")
		for e in [-2, 1]:
			_rect(img, int(32.0 + sd * 20.0) + e, 34, 2, 2, "n")
	return img


## Mailloche : un fémur, tête bandée de cuir rouge en haut.
static func _mallet() -> Image:
	var img := _new(19, 50)
	_bone(img, Vector2(9, 46), Vector2(9, 12), 4.0)
	_ball(img, Vector2(9, 9), 8.5, "E", "s", "r")
	for y in [6, 10, 14]:
		_seg(img, Vector2(2, y), Vector2(16, y - 2), 1.0, "k")
	return img


## Autel d'obsidienne à trois gradins, cornes et coupe.
static func _altar() -> Image:
	var img := _new(71, 46)
	for st: Array in [[36, 45, 34.0], [28, 36, 26.0], [12, 28, 17.0]]:
		for y in range(int(st[0]), int(st[1]) + 1):
			for x in range(71):
				var dx := (float(x) - 35.0) / float(st[2])
				if absf(dx) > 1.0:
					continue
				var facet := int((dx + 1.0) * 4.0 + 0.35 * sin(float(y) * 0.7))
				var ch: String = ["U", "S", "T", "k", "S", "k", "S", "k"][clampi(facet, 0, 7)]
				if y == int(st[0]):
					ch = "R" if dx < 0.2 else "Q"
				elif y == int(st[0]) + 1:
					ch = "V"
				img.set_pixel(x, y, _c(ch))
	for sd: float in [-1.0, 1.0]: # veines et cornes
		_seg(img, Vector2(35.0 + sd * 12.0, 14), Vector2(35.0 + sd * 20.0, 34), 1.0, "Q")
		_seg(img, Vector2(35.0 + sd * 20.0, 34), Vector2(35.0 + sd * 28.0, 44), 1.0, "P")
		_tri(img, Vector2(35.0 + sd * 13.0, 13), Vector2(35.0 + sd * 19.0, 13), Vector2(35.0 + sd * 22.0, 0), "b")
		_tri(img, Vector2(35.0 + sd * 26.0, 36), Vector2(35.0 + sd * 33.0, 36), Vector2(35.0 + sd * 33.0, 25), "S")
	for x in range(23, 48):
		var q := (float(x) - 35.0) / 12.0
		_seg(img, Vector2(x, 9), Vector2(x, 9.0 + 5.0 * sqrt(maxf(0.0, 1.0 - q * q))), 1.0, "y" if q < 0.1 else "o")
	_big_skull(img, 25, 16, 2, "R")
	return img


## Crâne hurlant, cheveux de flammes.
static func _scream(wild: bool) -> Image:
	var img := _new(33, 42)
	for i in range(7):
		var x := 5.0 + 3.8 * float(i)
		var tall := 15.0 + 5.0 * sin(float(i) * 2.1 + (2.0 if wild else 0.0))
		_tri(img, Vector2(x - 3.5, 19), Vector2(x + 3.5, 19), Vector2(x + (3.0 if (i % 2 == 0) == wild else -3.0), 19.0 - tall), "P")
		_tri(img, Vector2(x - 2.0, 19), Vector2(x + 2.0, 19), Vector2(x + (2.0 if (i % 2 == 0) == wild else -2.0), 19.0 - tall * 0.6), "Q")
	_ball(img, Vector2(16, 20), 11.5, "B", "b", "b")
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(16.0 + sd * 1.5, 22), Vector2(16.0 + sd * 9.0, 23), Vector2(16.0 + sd * 8.0, 14), "n")
		_ball(img, Vector2(16.0 + sd * 5.5, 20), 1.6, "Q", "R", "R")
	_tri(img, Vector2(15, 26), Vector2(18, 26), Vector2(16.5, 23), "n")
	_ball(img, Vector2(16, 33), 6.5, "n", "P", "Q") # la gueule
	_seg(img, Vector2(10, 28), Vector2(22, 28), 2.0, "b")
	_seg(img, Vector2(10, 29), Vector2(11, 38), 2.0, "B")
	_seg(img, Vector2(22, 29), Vector2(21, 38), 2.0, "B")
	_rect(img, 11, 38, 11, 3, "b")
	for x in range(11, 22, 2):
		_rect(img, x, 30, 1, 2, "b")
		_rect(img, x, 36, 1, 2, "b")
	return img
