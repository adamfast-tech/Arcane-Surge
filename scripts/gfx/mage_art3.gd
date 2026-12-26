class_name MageArt3
extends MageArt2
## Images des sorts d'Ombre et d'Arcane du Mage (MageSig3) : même palette et mêmes outils que MageArt.

const ROWS3 := {
	"plume": ["....R....", "...RRR...", "..RRRRR..", "..RQRQR..", ".RRQRQRR.", ".RQQRQQR.", ".RRQRQRR.", ".RQQRQQR.", ".RRQRQRR.", ".RQQRQQR.", "..RQRQR..", "..RQRQR..", "..RQRQR..", "...RRR...", "...yRy...", "....y....", "....y....", "....o...."],
	"evil0": ["....QQQQ....", "..QQRRRRQQ..", ".QRRRRRRRRQ.", ".QRnnRRnnRQ.", "QRRnnRRnnRRQ", "QRRnRRRRnRRQ", "QRRRRRRRRRRQ", ".QRRnnnnRRQ.", ".QRnnnnnnRQ.", "..QRnnnnRQ..", "...QRnnRQ...", "....QQQQ...."],
	"evil1": ["....QQQQ....", "..QQRRRRQQ..", ".QRRRRRRRRQ.", ".QRRnRRnRRQ.", "QRRnnRRnnRRQ", "QRRRRRRRRRRQ", "QRRRnnnnRRRQ", ".QRRnnnnRRQ.", ".QRRnnnnRRQ.", "..QRnnnnRQ..", "..QRRnnRRQ..", "...QRRRRQ...", "....QQQQ...."],
	"pitholid": ["......yo......", ".....yyoo.....", "......oo......", "...ooooo33o...", ".kooookkoo333.", "kkkkkkkkkkkkkk"],
	"mshard0": ["......5.....", ".....556....", ".....5566...", "....556667..", "....5566677.", "...55666777.", "...556667778", "..5566677788", "..55666777..", ".5566677....", ".55667......", "5567........", "56.........."],
	"mshard1": ["5555........", "5566666.....", ".5566667777.", ".55666677788", "..556667778.", "..55666778..", "...556677...", "...55667....", "....567.....", "....56......", ".....6......"],
	"mshard2": ["...55....", "...566...", "..5566...", "..55667..", ".556667..", ".5566677.", "55666777.", "556667778", ".5667778.", "..67778..", "...778...", "....8...."],
	"planet0": ["....7777....", "..77666788..", ".7665667788.", ".7665666888.", "766gg6667888", "76gggg667788", "7gggg6677888", "766gg6777888", ".766677gg88.", ".87777ggg89.", "..887788g9..", "....8899...."],
	"planet1": ["....oooo....", "..oo2222rr..", ".oy22222rr3.", ".yyyyy222r3.", "oooooo22r333", "22222222r333", "yyyyooo22r33", "2222222rr333", ".2oooo22r33.", ".r2222rr333.", "..rrrr3333..", "....3333...."],
}


static func draw(name: String) -> Image:
	var k := int(name.right(1)) if name.right(1).is_valid_int() else 0
	match name:
		"ronin0": return _ronin_run()
		"ronin1": return _ronin_end()
		"galleon": return _galleon()
		"streetlamp": return _streetlamp()
		"jack0", "jack1": return _jack(k == 1)
		"kraken": return _kraken()
		"orsun": return _orsun()
		"blackmoon": return _blackmoon()
		"planet2": return _ringed()
		"orbase": return _orbase()
		"anubis": return _anubis()
		"scalebeam": return _scalebeam()
		"scalepan": return _scalepan()
		"pithos0", "pithos1": return _pithos(k == 1)
		"tarot0", "tarot1": return _tarot(k == 1)
		"tuning": return _tuning()
		"prism": return _prism()
		"bob": return _bob()
		"titanfist": return _titanfist()
		"leg0", "leg1": return _leg(k == 1)
	return _rows(ROWS3[name]) if ROWS3.has(name) else null


## Polygone plein.
static func _poly(img: Image, pts: Array, ch: String) -> void:
	var poly := PackedVector2Array(pts)
	var box := Rect2(poly[0], Vector2.ZERO)
	for p in poly:
		box = box.expand(p)
	for y in range(int(box.position.y), int(box.end.y) + 1):
		for x in range(int(box.position.x), int(box.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), poly):
				_dot(img, x, y, ch)


# ---------------------------------------------------------------- ombre

## Rônin en plein élan : chapeau de paille, écharpe rouge au vent, lame tirée derrière lui.
static func _ronin_run() -> Image:
	var img := _new(66, 44)
	_path(img, [Vector2(30, 14), Vector2(20, 10), Vector2(11, 12), Vector2(2, 7)], 4.0, 1.0, "r") # écharpe
	_path(img, [Vector2(30, 16), Vector2(20, 14), Vector2(12, 17)], 3.0, 1.0, "3")
	_seg(img, Vector2(27, 25), Vector2(12, 33), 7.0, "S") # jambe arrière
	_seg(img, Vector2(12, 33), Vector2(4, 40), 4.0, "k")
	_seg(img, Vector2(33, 27), Vector2(47, 32), 8.0, "S") # jambe avant
	_seg(img, Vector2(47, 32), Vector2(46, 41), 5.0, "k")
	_seg(img, Vector2(44, 41), Vector2(52, 41), 3.0, "k")
	_poly(img, [Vector2(26, 13), Vector2(41, 12), Vector2(42, 24), Vector2(35, 32), Vector2(22, 30), Vector2(17, 33), Vector2(21, 22)], "S")
	_poly(img, [Vector2(33, 13), Vector2(41, 12), Vector2(42, 24), Vector2(36, 27)], "T")
	_seg(img, Vector2(24, 26), Vector2(40, 23), 2.0, "P") # ceinture
	_seg(img, Vector2(37, 16), Vector2(46, 24), 5.0, "T") # bras
	_seg(img, Vector2(46, 24), Vector2(38, 27), 4.0, "S")
	_seg(img, Vector2(39, 27), Vector2(33, 28), 2.0, "y")
	_seg(img, Vector2(33, 28), Vector2(1, 23), 2.0, "m") # lame
	_seg(img, Vector2(31, 29), Vector2(4, 24), 1.0, "5")
	_seg(img, Vector2(39, 9), Vector2(44, 12), 4.0, "k") # visage dans l'ombre
	_dot(img, 45, 11, "Q")
	_dot(img, 44, 11, "R")
	_poly(img, [Vector2(27, 9), Vector2(40, 0), Vector2(54, 10), Vector2(41, 10)], "H") # chapeau
	_poly(img, [Vector2(27, 9), Vector2(40, 0), Vector2(39, 10)], "h")
	_seg(img, Vector2(27, 10), Vector2(54, 11), 1.0, "W")
	return img


## Rônin arrivé, de dos, droit : il rengaine.
static func _ronin_end() -> Image:
	var img := _new(44, 54)
	_path(img, [Vector2(20, 15), Vector2(11, 17), Vector2(5, 13), Vector2(1, 18)], 4.0, 1.0, "r")
	_poly(img, [Vector2(13, 14), Vector2(31, 14), Vector2(33, 34), Vector2(36, 51), Vector2(8, 51), Vector2(12, 34)], "S")
	_poly(img, [Vector2(23, 14), Vector2(31, 14), Vector2(33, 34), Vector2(36, 51), Vector2(26, 51)], "T")
	_seg(img, Vector2(22, 34), Vector2(21, 51), 1.0, "k") # plis
	_seg(img, Vector2(16, 36), Vector2(13, 51), 1.0, "k")
	_seg(img, Vector2(29, 36), Vector2(31, 51), 1.0, "S")
	_seg(img, Vector2(12, 32), Vector2(32, 32), 3.0, "P")
	_seg(img, Vector2(12, 31), Vector2(32, 31), 1.0, "Q")
	_seg(img, Vector2(14, 17), Vector2(8, 27), 6.0, "S") # bras
	_seg(img, Vector2(8, 27), Vector2(14, 31), 5.0, "S")
	_seg(img, Vector2(30, 17), Vector2(36, 26), 6.0, "T")
	_seg(img, Vector2(36, 26), Vector2(28, 31), 5.0, "T")
	_seg(img, Vector2(3, 45), Vector2(16, 32), 3.0, "n") # fourreau
	_seg(img, Vector2(4, 44), Vector2(14, 34), 1.0, "P")
	_seg(img, Vector2(17, 31), Vector2(26, 23), 2.0, "m")
	_seg(img, Vector2(25, 25), Vector2(29, 28), 2.0, "y")
	_seg(img, Vector2(28, 26), Vector2(34, 20), 3.0, "r")
	_poly(img, [Vector2(6, 13), Vector2(22, 0), Vector2(38, 13), Vector2(22, 16)], "H")
	_poly(img, [Vector2(6, 13), Vector2(22, 0), Vector2(21, 16)], "h")
	_seg(img, Vector2(22, 1), Vector2(13, 13), 1.0, "W")
	_seg(img, Vector2(22, 1), Vector2(30, 14), 1.0, "b")
	return img


## Galion noir, voiles en lambeaux, fanaux allumés.
static func _galleon() -> Image:
	var img := _new(84, 78)
	_seg(img, Vector2(24, 8), Vector2(24, 54), 2.0, "W") # mâts
	_seg(img, Vector2(44, 2), Vector2(44, 54), 3.0, "W")
	_seg(img, Vector2(62, 12), Vector2(62, 54), 2.0, "W")
	_seg(img, Vector2(66, 52), Vector2(82, 40), 2.0, "W") # beaupré
	for c: Array in [[24, 14, 9, 13], [24, 29, 11, 13], [44, 7, 11, 14], [44, 23, 14, 17], [62, 17, 8, 12], [62, 31, 10, 12]]:
		var x := float(c[0])
		var y := float(c[1])
		var w := float(c[2])
		var h := float(c[3])
		_poly(img, [Vector2(x - w, y), Vector2(x + w, y), Vector2(x + w + 4.0, y + h * 0.6), Vector2(x + w - 1.0, y + h), Vector2(x + w * 0.4, y + h - 3.0), Vector2(x, y + h), Vector2(x - w * 0.5, y + h - 4.0), Vector2(x - w + 1.0, y + h)], "T")
		_poly(img, [Vector2(x - w * 0.2, y), Vector2(x + w, y), Vector2(x + w + 4.0, y + h * 0.6), Vector2(x + w - 1.0, y + h - 1.0), Vector2(x + w * 0.5, y + h - 4.0)], "U")
		_seg(img, Vector2(x + w * 0.6, y + 2.0), Vector2(x + w + 1.0, y + h * 0.6), 1.0, "V")
		_seg(img, Vector2(x - w - 1.0, y), Vector2(x + w + 1.0, y), 2.0, "w")
		_dot(img, int(x - w * 0.4), int(y + h * 0.5), "k")
		_dot(img, int(x - w * 0.4) + 1, int(y + h * 0.5) + 1, "k")
	_poly(img, [Vector2(44, 2), Vector2(56, 4), Vector2(44, 7)], "P") # flamme
	_poly(img, [Vector2(4, 42), Vector2(18, 44), Vector2(20, 52), Vector2(64, 53), Vector2(74, 48), Vector2(68, 64), Vector2(58, 74), Vector2(20, 74), Vector2(9, 62)], "w")
	_poly(img, [Vector2(5, 44), Vector2(18, 46), Vector2(20, 54), Vector2(66, 55), Vector2(66, 60), Vector2(12, 60)], "W")
	_seg(img, Vector2(8, 55), Vector2(68, 57), 1.0, "o")
	_seg(img, Vector2(12, 65), Vector2(64, 65), 1.0, "k")
	_seg(img, Vector2(17, 70), Vector2(60, 70), 1.0, "k")
	for i in range(6): # sabords
		_rect(img, 20 + i * 7, 59, 4, 4, "k")
		_rect(img, 21 + i * 7, 60, 2, 2, "Q")
	for i in range(3): # fenêtres du château arrière
		_rect(img, 7 + i * 4, 48, 3, 4, "y")
	_ball(img, Vector2(4, 38), 3.0, "o", "y", "1")
	_ball(img, Vector2(74, 45), 2.0, "o", "y", "1")
	return img


## Réverbère à gaz.
static func _streetlamp() -> Image:
	var img := _new(25, 88)
	_seg(img, Vector2(12, 24), Vector2(12, 84), 3.0, "S")
	_seg(img, Vector2(13, 24), Vector2(13, 84), 1.0, "U")
	_rect(img, 8, 26, 9, 2, "T")
	_rect(img, 9, 44, 7, 3, "T")
	_rect(img, 8, 70, 9, 3, "T")
	_poly(img, [Vector2(8, 73), Vector2(17, 73), Vector2(20, 87), Vector2(5, 87)], "S")
	_seg(img, Vector2(14, 74), Vector2(16, 86), 1.0, "U")
	_seg(img, Vector2(4, 30), Vector2(20, 30), 1.0, "T") # barre d'échelle
	_poly(img, [Vector2(4, 9), Vector2(21, 9), Vector2(17, 25), Vector2(8, 25)], "o")
	_poly(img, [Vector2(6, 10), Vector2(19, 10), Vector2(16, 24), Vector2(9, 24)], "y")
	_poly(img, [Vector2(10, 12), Vector2(15, 12), Vector2(14, 23), Vector2(11, 23)], "1")
	_seg(img, Vector2(12, 9), Vector2(12, 24), 1.0, "S")
	_seg(img, Vector2(3, 9), Vector2(8, 25), 1.0, "S")
	_seg(img, Vector2(21, 9), Vector2(17, 25), 1.0, "S")
	_poly(img, [Vector2(2, 9), Vector2(23, 9), Vector2(16, 3), Vector2(9, 3)], "T")
	_seg(img, Vector2(12, 0), Vector2(12, 4), 2.0, "S")
	return img


## Silhouette au haut-de-forme : immobile dans sa cape, puis lame dehors.
static func _jack(cut: bool) -> Image:
	var img := _new(62, 66)
	var x := 26.0
	if cut:
		_poly(img, [Vector2(x - 7, 22), Vector2(x + 7, 22), Vector2(x + 13, 40), Vector2(x + 10, 64), Vector2(x - 12, 64), Vector2(x - 25, 52), Vector2(x - 20, 42), Vector2(x - 24, 34)], "k")
		_poly(img, [Vector2(x - 7, 24), Vector2(x - 22, 36), Vector2(x - 17, 43), Vector2(x - 21, 51), Vector2(x - 9, 60)], "s") # doublure
		_seg(img, Vector2(x + 4, 26), Vector2(x + 19, 21), 5.0, "S")
		_seg(img, Vector2(x + 19, 21), Vector2(x + 22, 20), 4.0, "V")
		_seg(img, Vector2(x + 23, 21), Vector2(x + 35, 9), 3.0, "m")
		_seg(img, Vector2(x + 24, 19), Vector2(x + 35, 8), 1.0, "5")
	else:
		_poly(img, [Vector2(x - 6, 22), Vector2(x + 6, 22), Vector2(x + 12, 32), Vector2(x + 14, 64), Vector2(x - 14, 64), Vector2(x - 12, 32)], "k")
		_poly(img, [Vector2(x + 3, 23), Vector2(x + 6, 22), Vector2(x + 12, 32), Vector2(x + 14, 64), Vector2(x + 7, 64)], "S")
		_seg(img, Vector2(x - 3, 30), Vector2(x - 5, 62), 1.0, "S")
	_poly(img, [Vector2(x - 9, 28), Vector2(x - 6, 19), Vector2(x, 25), Vector2(x + 6, 19), Vector2(x + 9, 28), Vector2(x, 30)], "S") # col relevé
	_ball(img, Vector2(x, 18), 5.0, "k", "k", "n")
	_rect(img, int(x) - 3, 17, 2, 2, "R")
	_rect(img, int(x) + 2, 17, 2, 2, "R")
	_dot(img, int(x) - 3, 18, "Q")
	_dot(img, int(x) + 3, 18, "Q")
	_rect(img, int(x) - 11, 12, 23, 2, "S") # chapeau
	_poly(img, [Vector2(x - 7, 12), Vector2(x - 8, 0), Vector2(x + 9, 0), Vector2(x + 8, 12)], "k")
	_poly(img, [Vector2(x + 4, 12), Vector2(x + 5, 0), Vector2(x + 9, 0), Vector2(x + 8, 12)], "S")
	_rect(img, int(x) - 7, 9, 15, 2, "s")
	return img


## Tête du kraken d'encre, vue de face.
static func _kraken() -> Image:
	var img := _new(58, 66)
	for y in range(66):
		var v := float(y) / 65.0
		var w := 27.0 * sqrt(maxf(0.0, 1.0 - pow((v - 0.36) / 0.38, 2.0))) if v < 0.36 else lerpf(27.0, 17.0, smoothstep(0.36, 0.72, v))
		if v > 0.72:
			w = lerpf(17.0, 26.0, (v - 0.72) / 0.28)
		if v < 0.1:
			w = maxf(w, 60.0 * v)
		for x in range(int(29.0 - w), int(29.0 + w)):
			var u := (float(x) - 29.0) / maxf(1.0, w)
			var l := -u * 0.55 - (v - 0.4) * 0.9
			_dot(img, x, y, "Q" if l > 0.5 or (l > 0.36 and (x + y) % 2 == 0) else ("P" if l > -0.45 or (l > -0.6 and (x + y) % 2 == 0) else "S"))
	for c: Array in [[17, 12, 2.4], [26, 7, 1.6], [12, 22, 1.8], [36, 14, 2.0], [22, 23, 1.4], [42, 24, 1.6]]: # taches
		_ball(img, Vector2(c[0], c[1]), c[2], "Q", "Q", "R")
	for sd in [-1.0, 1.0]:
		var e := Vector2(29.0 + sd * 12.0, 42.0)
		_ball(img, e, 7.0, "k", "k", "k")
		_ball(img, e, 5.6, "o", "y", "1")
		_rect(img, int(e.x) - 4, int(e.y), 9, 2, "n") # pupille couchée
		_seg(img, e + Vector2(-sd * 7.0, -3.0), e + Vector2(sd * 8.0, -9.0), 5.0, "P") # sourcil
		_seg(img, e + Vector2(-sd * 6.0, -1.0), e + Vector2(sd * 7.0, -6.0), 1.0, "k")
	_seg(img, Vector2(23, 53), Vector2(35, 53), 1.0, "k")
	return img


## Soleil de laiton du planétaire.
static func _orsun() -> Image:
	var img := _new(43, 43)
	var c := Vector2(21, 21)
	for i in range(16):
		var d := Vector2.from_angle(TAU * float(i) / 16.0)
		var l := 20.0 if i % 2 == 0 else 15.5
		_tri(img, c + d.orthogonal() * 3.4 + d * 10.0, c - d.orthogonal() * 3.4 + d * 10.0, c + d * l, "o" if i % 2 == 0 else "y")
	_ball(img, c, 12.0, "2", "o", "y")
	_ball(img, c - Vector2(2, 2), 8.0, "o", "y", "1")
	return img


static func _blackmoon() -> Image:
	var img := _new(31, 31)
	_ball(img, Vector2(15, 15), 14.5, "n", "n", "k")
	for c: Array in [[9, 9, 3.0], [18, 7, 2.0], [21, 17, 3.6], [11, 20, 2.4], [6, 15, 1.4]]:
		_ball(img, Vector2(c[0], c[1]), c[2], "S", "k", "k")
	return img


static func _ringed() -> Image:
	var img := _new(33, 21)
	_ball(img, Vector2(16, 10), 7.5, "P", "Q", "R")
	_seg(img, Vector2(9, 9), Vector2(22, 7), 1.0, "R")
	for i in range(80):
		var a := TAU * float(i) / 80.0
		var p := Vector2(16, 10) + Vector2(cos(a) * 15.5, sin(a) * 4.0).rotated(-0.25)
		if sin(a) > -0.15 or absf(cos(a)) > 0.55:
			_dot(img, int(p.x), int(p.y), "y")
			_dot(img, int(p.x), int(p.y) + 1, "o")
	return img


## Socle à engrenages du planétaire.
static func _orbase() -> Image:
	var img := _new(45, 52)
	_seg(img, Vector2(22, 0), Vector2(22, 40), 3.0, "o")
	_seg(img, Vector2(21, 0), Vector2(21, 40), 1.0, "1")
	for g: Array in [[22, 30, 10.0, 12], [34, 38, 6.0, 8], [11, 38, 6.0, 8]]:
		var c := Vector2(g[0], g[1])
		for i in range(int(g[3])):
			var d := Vector2.from_angle(TAU * float(i) / float(g[3]))
			_seg(img, c + d * float(g[2]) * 0.7, c + d * (float(g[2]) + 1.5), 3.0, "W")
		_ball(img, c, float(g[2]), "W", "o", "y")
		_ball(img, c, float(g[2]) * 0.55, "w", "w", "w")
		_ball(img, c, float(g[2]) * 0.25, "o", "y", "y")
	_poly(img, [Vector2(6, 51), Vector2(39, 51), Vector2(33, 43), Vector2(12, 43)], "W")
	_seg(img, Vector2(12, 44), Vector2(33, 44), 1.0, "y")
	_seg(img, Vector2(5, 51), Vector2(40, 51), 2.0, "o")
	return img


## Anubis, de face, buste d'obsidienne et d'or, sceptre en main.
static func _anubis() -> Image:
	var img := _new(92, 118)
	var x := 46.0
	_poly(img, [Vector2(x - 22, 58), Vector2(x + 22, 58), Vector2(x + 34, 66), Vector2(x + 30, 117), Vector2(x - 30, 117), Vector2(x - 34, 66)], "k") # buste
	_poly(img, [Vector2(x - 18, 70), Vector2(x - 2, 72), Vector2(x - 3, 88), Vector2(x - 17, 84)], "S")
	_poly(img, [Vector2(x + 2, 72), Vector2(x + 16, 70), Vector2(x + 14, 83), Vector2(x + 3, 87)], "S")
	for i in range(3): # abdominaux
		_seg(img, Vector2(x - 8, 93 + i * 6), Vector2(x - 2, 94 + i * 6), 2.0, "S")
		_seg(img, Vector2(x + 2, 94 + i * 6), Vector2(x + 8, 93 + i * 6), 2.0, "S")
	for sd in [-1.0, 1.0]: # bras, bracelets
		_seg(img, Vector2(x + sd * 31, 68), Vector2(x + sd * 37, 88), 11.0, "k")
		_seg(img, Vector2(x + sd * 37, 88), Vector2(x + sd * 36, 104), 9.0, "k")
		_seg(img, Vector2(x + sd * 30, 68), Vector2(x + sd * 34, 84), 2.0, "S")
		_seg(img, Vector2(x + sd * 32, 80), Vector2(x + sd * 41, 78), 4.0, "y")
		_seg(img, Vector2(x + sd * 32, 82), Vector2(x + sd * 41, 80), 1.0, "8")
		_seg(img, Vector2(x + sd * 32, 100), Vector2(x + sd * 40, 100), 4.0, "y")
	for i in range(5): # collier ousekh
		var w := 25.0 - float(i) * 3.0
		_path(img, [Vector2(x - w, 58 + i), Vector2(x - w * 0.6, 69 - i), Vector2(x, 73 - i * 2), Vector2(x + w * 0.6, 69 - i), Vector2(x + w, 58 + i)], 2.0, 2.0, ["y", "8", "o", "r", "y"][i])
	for sd in [-1.0, 1.0]: # némès rayé
		_poly(img, [Vector2(x + sd * 9, 24), Vector2(x + sd * 18, 34), Vector2(x + sd * 21, 62), Vector2(x + sd * 9, 60)], "8")
		for i in range(6):
			_seg(img, Vector2(x + sd * 10, 30 + i * 6), Vector2(x + sd * (17 + i * 0.7), 32 + i * 6), 2.0, "y")
		_tri(img, Vector2(x + sd * 3, 22), Vector2(x + sd * 14, 26), Vector2(x + sd * 13, 0), "k") # oreilles
		_tri(img, Vector2(x + sd * 6, 21), Vector2(x + sd * 11, 23), Vector2(x + sd * 12, 6), "s")
		_seg(img, Vector2(x + sd * 13, 1), Vector2(x + sd * 14, 24), 1.0, "S")
	_poly(img, [Vector2(x - 11, 22), Vector2(x + 11, 22), Vector2(x + 11, 36), Vector2(x + 5, 47), Vector2(x + 4, 58), Vector2(x - 4, 58), Vector2(x - 5, 47), Vector2(x - 11, 36)], "k") # tête
	_poly(img, [Vector2(x - 4, 26), Vector2(x + 1, 26), Vector2(x + 1, 52), Vector2(x - 3, 52)], "S")
	for sd in [-1.0, 1.0]:
		_seg(img, Vector2(x + sd * 4, 34), Vector2(x + sd * 9, 31), 3.0, "R")
		_dot(img, int(x + sd * 6), 32, "Q")
		_seg(img, Vector2(x + sd * 3, 36), Vector2(x + sd * 10, 35), 1.0, "y")
		_seg(img, Vector2(x + sd * 9, 35), Vector2(x + sd * 11, 40), 1.0, "y")
	_rect(img, int(x) - 3, 53, 7, 3, "n")
	_seg(img, Vector2(x - 3, 58), Vector2(x + 3, 58), 1.0, "U")
	_rect(img, int(x) - 11, 21, 23, 3, "y")
	_ball(img, Vector2(x, 21), 2.5, "r", "r", "p")
	return img


static func _scalebeam() -> Image:
	var img := _new(83, 17)
	_seg(img, Vector2(3, 9), Vector2(79, 9), 3.0, "o")
	_seg(img, Vector2(3, 8), Vector2(79, 8), 1.0, "1")
	_ball(img, Vector2(41, 8), 7.0, "o", "y", "1")
	_ball(img, Vector2(41, 8), 3.5, "P", "Q", "R")
	for sd in [-1.0, 1.0]:
		_ball(img, Vector2(41.0 + sd * 38.0, 9), 3.0, "o", "y", "1")
	return img


static func _scalepan() -> Image:
	var img := _new(33, 30)
	_seg(img, Vector2(16, 0), Vector2(2, 20), 1.0, "o")
	_seg(img, Vector2(16, 0), Vector2(30, 20), 1.0, "y")
	_seg(img, Vector2(16, 0), Vector2(16, 20), 1.0, "o")
	_poly(img, [Vector2(0, 20), Vector2(33, 20), Vector2(26, 28), Vector2(7, 28)], "o")
	_poly(img, [Vector2(0, 20), Vector2(20, 20), Vector2(15, 28), Vector2(7, 28)], "y")
	_seg(img, Vector2(1, 20), Vector2(31, 20), 2.0, "1")
	return img


## Jarre de Pandore : terre cuite à figures noires ; fêlée, elle luit de l'intérieur.
static func _pithos(split: bool) -> Image:
	var img := _new(56, 66)
	for y in range(5, 65):
		var v := float(y - 5) / 59.0
		var w := 11.0 if v < 0.1 else lerpf(10.0, 26.0, sin(clampf((v - 0.1) / 0.55, 0.0, 1.0) * PI * 0.5))
		if v > 0.6:
			w = lerpf(26.0, 8.0, pow((v - 0.6) / 0.4, 1.3))
		for x in range(int(28.0 - w), int(28.0 + w)):
			var u := (float(x) - 28.0) / w
			_dot(img, x, y, "o" if u < -0.35 and u > -0.75 else ("2" if u < 0.45 else "3"))
	_rect(img, 15, 3, 26, 4, "2")
	_rect(img, 16, 3, 14, 2, "o")
	for sd in [-1.0, 1.0]: # anses
		_path(img, [Vector2(28 + sd * 10, 10), Vector2(28 + sd * 22, 10), Vector2(28 + sd * 24, 22)], 4.0, 3.0, "3")
	for i in range(13): # frise grecque
		var x := 5 + i * 4
		_rect(img, x, 24, 4, 1, "k")
		_rect(img, x, 24, 1, 4, "k")
		_rect(img, x + 1, 27, 2, 1, "k")
	for c in [31, 44]:
		_seg(img, Vector2(3, c), Vector2(53, c), 1.0, "k")
	for i in range(5): # figures noires qui dansent
		var x := 9.0 + float(i) * 9.5
		_ball(img, Vector2(x, 34), 1.6, "k", "k", "k")
		_seg(img, Vector2(x, 35), Vector2(x, 39), 2.0, "k")
		_seg(img, Vector2(x, 36), Vector2(x + 3, 34 if i % 2 == 0 else 38), 1.0, "k")
		_seg(img, Vector2(x, 36), Vector2(x - 3, 38 if i % 2 == 0 else 34), 1.0, "k")
		_seg(img, Vector2(x, 39), Vector2(x - 2, 42), 1.0, "k")
		_seg(img, Vector2(x, 39), Vector2(x + 2, 42), 1.0, "k")
	for x in range(img.get_width()): # rien hors de la panse
		for y in range(24, 45):
			if absf(float(x) - 28.0) > 25.0:
				img.set_pixel(x, y, Color(0, 0, 0, 0))
	if split:
		_path(img, [Vector2(30, 6), Vector2(25, 18), Vector2(33, 28), Vector2(26, 40), Vector2(31, 54)], 3.0, 1.0, "Q")
		_path(img, [Vector2(30, 6), Vector2(25, 18), Vector2(33, 28), Vector2(26, 40), Vector2(31, 54)], 1.0, 1.0, "R")
		_path(img, [Vector2(33, 28), Vector2(42, 33), Vector2(46, 42)], 2.0, 1.0, "Q")
		_path(img, [Vector2(25, 18), Vector2(14, 24), Vector2(10, 35)], 2.0, 1.0, "Q")
		_rect(img, 17, 3, 22, 2, "R")
	return img


# ---------------------------------------------------------------- arcane

## Carte de tarot : dos à losanges, ou l'Étoile.
static func _tarot(face: bool) -> Image:
	var img := _new(29, 45)
	_rect(img, 1, 0, 27, 45, "b")
	_rect(img, 0, 1, 29, 43, "b")
	_rect(img, 2, 2, 25, 41, "y")
	_rect(img, 3, 3, 23, 39, "9" if face else "P")
	if face:
		var c := Vector2(14, 15)
		for i in range(8):
			var d := Vector2.from_angle(TAU * float(i) / 8.0 - PI * 0.5)
			_tri(img, c + d.orthogonal() * 2.6, c - d.orthogonal() * 2.6, c + d * (11.0 if i % 2 == 0 else 7.0), "y" if i % 2 == 0 else "R")
		_ball(img, c, 3.4, "y", "1", "1")
		for q: Array in [[6, 6], [22, 6], [7, 24], [21, 25]]:
			_dot(img, q[0], q[1], "R")
			_dot(img, q[0] + 1, q[1], "Q")
		for i in range(4): # l'eau versée
			_seg(img, Vector2(4, 33 + i * 2), Vector2(24, 33 + i * 2), 1.0, "7" if i % 2 == 0 else "8")
		_ball(img, Vector2(14, 35), 5.0, "J", "j", "a")
		_rect(img, 3, 39, 23, 3, "J")
	else:
		for y in range(3, 42):
			for x in range(3, 26):
				if (x + y) % 6 == 0 or (x - y + 60) % 6 == 0:
					_dot(img, x, y, "Q")
		_poly(img, [Vector2(14, 11), Vector2(22, 22), Vector2(14, 34), Vector2(6, 22)], "y")
		_poly(img, [Vector2(14, 14), Vector2(20, 22), Vector2(14, 31), Vector2(8, 22)], "k")
		_ball(img, Vector2(14, 22), 3.0, "Q", "R", "R")
	return img


## Diapason d'argent.
static func _tuning() -> Image:
	var img := _new(37, 104)
	for sd in [-1.0, 1.0]:
		_seg(img, Vector2(18 + sd * 12, 2), Vector2(18 + sd * 12, 48), 7.0, "M")
		_seg(img, Vector2(16 + sd * 12, 2), Vector2(16 + sd * 12, 48), 2.0, "5")
		_seg(img, Vector2(20 + sd * 12, 2), Vector2(20 + sd * 12, 48), 2.0, "T")
	_path(img, [Vector2(6, 46), Vector2(8, 57), Vector2(18, 63), Vector2(28, 57), Vector2(30, 46)], 7.0, 7.0, "M")
	_path(img, [Vector2(4, 46), Vector2(7, 57), Vector2(17, 62)], 2.0, 2.0, "5")
	_seg(img, Vector2(18, 62), Vector2(18, 94), 7.0, "M")
	_seg(img, Vector2(16, 62), Vector2(16, 94), 2.0, "5")
	_seg(img, Vector2(20, 64), Vector2(20, 94), 2.0, "T")
	for y in [68, 73, 78]:
		_rect(img, 13, y, 11, 2, "Q")
	_ball(img, Vector2(18, 97), 6.0, "T", "M", "5")
	return img


static func _prism() -> Image:
	var img := _new(71, 64)
	var a := Vector2(33, 1)
	var b := Vector2(1, 56)
	var c := Vector2(57, 62)
	var d := Vector2(69, 44)
	_tri(img, a, c, d, "7") # tranche
	_tri(img, a, b, c, "6")
	_tri(img, a, b, Vector2(29, 40), "5")
	_tri(img, Vector2(29, 40), b, c, "R")
	_tri(img, a, Vector2(29, 40), c, "6")
	_tri(img, Vector2(24, 30), Vector2(14, 50), Vector2(27, 42), "V")
	for l: Array in [[a, b], [b, c], [c, a], [a, d], [d, c]]:
		_seg(img, l[0], l[1], 2.0, "5")
	_seg(img, a, Vector2(29, 40), 1.0, "5")
	_seg(img, Vector2(29, 40), b, 1.0, "Q")
	_seg(img, Vector2(29, 40), c, 1.0, "Q")
	_seg(img, Vector2(38, 18), Vector2(47, 42), 2.0, "5")
	return img


## Lentille de laiton du pendule.
static func _bob() -> Image:
	var img := _new(35, 56)
	_seg(img, Vector2(17, 0), Vector2(17, 12), 5.0, "o")
	_seg(img, Vector2(16, 0), Vector2(16, 12), 1.0, "1")
	_rect(img, 11, 9, 13, 3, "y")
	_ball(img, Vector2(17, 27), 16.5, "W", "o", "y")
	_ball(img, Vector2(12, 20), 5.0, "y", "1", "1")
	_path(img, [Vector2(1, 28), Vector2(9, 32), Vector2(25, 32), Vector2(33, 28)], 3.0, 3.0, "P")
	_path(img, [Vector2(1, 27), Vector2(9, 31), Vector2(25, 31), Vector2(33, 27)], 1.0, 1.0, "Q")
	_tri(img, Vector2(12, 42), Vector2(23, 42), Vector2(17, 55), "M")
	_seg(img, Vector2(16, 43), Vector2(17, 53), 1.0, "5")
	return img


## Poing de titan, de face, fait de nuit étoilée.
static func _titanfist() -> Image:
	var img := _new(72, 76)
	_poly(img, [Vector2(20, 50), Vector2(54, 50), Vector2(60, 75), Vector2(14, 75)], "P") # poignet
	_poly(img, [Vector2(18, 58), Vector2(57, 58), Vector2(58, 66), Vector2(16, 66)], "y")
	_poly(img, [Vector2(18, 60), Vector2(57, 60), Vector2(57, 62), Vector2(17, 62)], "1")
	_poly(img, [Vector2(6, 12), Vector2(66, 12), Vector2(68, 40), Vector2(56, 54), Vector2(16, 54), Vector2(4, 40)], "P")
	for i in range(4): # doigts repliés
		var x := 5.0 + float(i) * 15.5
		_poly(img, [Vector2(x + 2, 3), Vector2(x + 13, 3), Vector2(x + 15, 8), Vector2(x + 15, 28), Vector2(x + 12, 33), Vector2(x + 3, 33), Vector2(x, 28), Vector2(x, 8)], "Q")
		_poly(img, [Vector2(x + 2, 3), Vector2(x + 12, 3), Vector2(x + 12, 11), Vector2(x + 2, 12)], "R")
		_seg(img, Vector2(x + 14, 6), Vector2(x + 14, 30), 2.0, "P")
		_seg(img, Vector2(x + 2, 18), Vector2(x + 13, 18), 1.0, "P")
		_seg(img, Vector2(x + 2, 34), Vector2(x + 13, 34), 2.0, "k")
	_poly(img, [Vector2(9, 36), Vector2(44, 34), Vector2(50, 40), Vector2(46, 48), Vector2(14, 49), Vector2(6, 43)], "Q") # pouce
	_poly(img, [Vector2(34, 35), Vector2(44, 34), Vector2(49, 40), Vector2(40, 42)], "R")
	_seg(img, Vector2(9, 49), Vector2(46, 49), 1.0, "k")
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for i in range(34): # étoiles
		var p := Vector2i(rng.randi_range(6, 64), rng.randi_range(5, 73))
		if img.get_pixelv(p).a > 0.5:
			img.set_pixelv(p, _c("5" if i % 3 == 0 else "R"))
	return img


## Branches d'un compas : pointe sèche, ou plume.
static func _leg(nib: bool) -> Image:
	var img := _new(13, 92)
	_seg(img, Vector2(6, 5), Vector2(6, 62), 5.0, "o")
	_seg(img, Vector2(5, 5), Vector2(5, 62), 1.0, "1")
	_seg(img, Vector2(8, 5), Vector2(8, 62), 1.0, "W")
	_rect(img, 3, 30, 7, 4, "y")
	_rect(img, 2, 60, 9, 5, "y")
	_rect(img, 2, 64, 9, 1, "W")
	if nib:
		_tri(img, Vector2(2, 65), Vector2(11, 65), Vector2(6, 91), "Q")
		_tri(img, Vector2(3, 65), Vector2(6, 65), Vector2(6, 89), "R")
		_seg(img, Vector2(6, 72), Vector2(6, 90), 1.0, "5")
	else:
		_tri(img, Vector2(3, 65), Vector2(10, 65), Vector2(6, 91), "M")
		_seg(img, Vector2(5, 66), Vector2(6, 89), 1.0, "5")
	_ball(img, Vector2(6, 5), 5.0, "o", "y", "1")
	return img
