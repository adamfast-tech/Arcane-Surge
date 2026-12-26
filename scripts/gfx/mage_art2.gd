class_name MageArt2
extends MageArt
## Images des sorts de Foudre et de Nature du Mage (MageSig2) : même palette et mêmes outils que MageArt.

const ROWS2 := {
	"key": ["..yyyy..", ".y1..yo.", ".y....o.", ".y....o.", ".yy..oo.", "..yyoo..", "...yo...", "...yo...", "...yo...", "...yo...", "...yo...", "...yo1..", "...yyoo.", "...yo...", "...yy1..", "...yooo."],
	"lid": [".HHHHHHHHHHH.", "HhhhhhhhhhhWW", "WWWWWWWWWWWWw", ".wwwwwwwwwww."],
	"mush": ["....QQQQ....", "..QQQRRQQP..", ".QQRQQQQQPP.", ".QQQQQRRQPP.", "QQQRQQRRQQPP", "PPPPPPPPPPPP", "..bbBbbBbB..", "....bbBB....", "....bbB.....", "....bbB.....", "...bbbBB...."],
	"pearl": ["...5555...", "..511556..", ".51155566.", ".51555667.", ".55556677.", ".55566677.", ".55666778.", "..667778..", "...7788..."],
}
const CANOPIES := [["f", "p", "F"], ["J", "j", "a"], ["3", "2", "o"], ["o", "y", "1"]] ## printemps, été, automne, sève d'or


static func draw(name: String) -> Image:
	var k := int(name.right(1)) if name.right(1).is_valid_int() else 0
	match name:
		"kite": return _kite()
		"wolf0", "wolf1", "wolf2": return _wolf(k)
		"godarm": return _godarm()
		"keraunos": return _keraunos()
		"taiko0", "taiko1": return _taiko(k == 1)
		"raijin0", "raijin1": return _raijin(k == 1)
		"loong": return _loong()
		"loongseg": return _loongseg()
		"loongleg": return _loongleg()
		"loongtail": return _loongtail()
		"mjolnir": return _mjolnir()
		"tbird0", "tbird1": return _tbird(k == 1)
		"tesla": return _tesla()
		"hedgeball0", "hedgeball1", "hedgeball2", "hedgeball3": return _hedgeball(k)
		"hedgehog": return _hedgehog()
		"briar": return _briar()
		"mandrake0", "mandrake1": return _mandrake(k == 1)
		"rootclaw": return _rootclaw()
		"jar": return _jar()
		"cactus0", "cactus1", "cactus2": return _cactus(k)
		"cactusflower": return _cactusflower()
		"ent0", "ent1": return _ent(k == 1)
		"woodhand": return _woodhand()
		"trunk": return _trunk()
		"canopy0", "canopy1", "canopy2", "canopy3": return _canopy(CANOPIES[k])
		"arum0", "arum1", "arum2": return _arum(k)
		"toad0", "toad1", "toad2": return _toad(k)
		"lily0", "lily1": return _lily(k == 1)
		"reed": return _reed()
	return _rows(ROWS2[name]) if ROWS2.has(name) else null


static func _path(img: Image, pts: Array, w0: float, w1: float, col: String) -> void:
	for i in range(1, pts.size()):
		_seg(img, pts[i - 1], pts[i], lerpf(w0, w1, float(i - 1) / maxf(1.0, float(pts.size() - 2))), col)


# ---------------------------------------------------------------- foudre

static func _kite() -> Image:
	var img := _new(47, 61)
	var top := Vector2(23, 1)
	var bot := Vector2(23, 59)
	var l := Vector2(1, 21)
	var r := Vector2(45, 21)
	var c := Vector2(23, 21)
	_tri(img, top, l, c, "r")
	_tri(img, top, r, c, "y")
	_tri(img, bot, l, c, "y")
	_tri(img, bot, r, c, "r")
	_tri(img, Vector2(12, 21), Vector2(23, 21), Vector2(23, 34), "1")
	_tri(img, Vector2(34, 21), Vector2(23, 21), Vector2(23, 34), "E")
	_seg(img, top, bot, 2.0, "W")
	_seg(img, l, r, 2.0, "W")
	_path(img, [Vector2(27, 8), Vector2(20, 19), Vector2(27, 20), Vector2(19, 36)], 3.0, 2.0, "5")
	return img


## Loup de foudre vers la droite : 0 bond étiré, 1 ramassé, 2 assis qui hurle.
static func _wolf(k: int) -> Image:
	if k == 2:
		var h := _new(53, 62)
		_path(h, [Vector2(14, 55), Vector2(5, 53), Vector2(8, 46), Vector2(0, 38)], 6.0, 2.0, "y") # queue en éclair
		_ball(h, Vector2(18, 49), 10.0, "8", "7", "6")
		_seg(h, Vector2(27, 34), Vector2(29, 59), 5.0, "9")
		_path(h, [Vector2(18, 46), Vector2(25, 33), Vector2(30, 21)], 15.0, 10.0, "7")
		_path(h, [Vector2(27, 45), Vector2(32, 33), Vector2(34, 23)], 5.0, 4.0, "6") # poitrail
		_seg(h, Vector2(33, 34), Vector2(36, 59), 5.0, "7")
		_seg(h, Vector2(15, 59), Vector2(25, 59), 4.0, "7")
		_seg(h, Vector2(36, 59), Vector2(39, 59), 4.0, "6")
		_ball(h, Vector2(33, 17), 7.0, "8", "7", "6")
		_tri(h, Vector2(37, 17), Vector2(43, 4), Vector2(49, 11), "E") # gueule ouverte vers le ciel
		_path(h, [Vector2(35, 14), Vector2(40, 8), Vector2(43, 2)], 7.0, 3.0, "7")
		_path(h, [Vector2(37, 19), Vector2(43, 16), Vector2(48, 11)], 4.0, 2.0, "8")
		_rect(h, 43, 1, 2, 2, "n")
		_tri(h, Vector2(27, 14), Vector2(32, 10), Vector2(19, 3), "8")
		_tri(h, Vector2(26, 18), Vector2(29, 12), Vector2(16, 10), "7")
		for i in range(5): # crinière d'éclairs
			_tri(h, Vector2(26.0 - float(i) * 2.2, 18 + i * 6), Vector2(24.0 - float(i) * 2.2, 25 + i * 6), Vector2(14.0 - float(i) * 2.2, 17 + i * 6), "y" if i % 2 == 0 else "1")
		_seg(h, Vector2(34, 13), Vector2(37, 11), 1.0, "0")
		return h
	var img := _new(71, 41)
	var tuck := k == 1
	_path(img, [Vector2(18, 17), Vector2(9, 9), Vector2(11, 16), Vector2(0, 11)], 5.0, 2.0, "7") # queue en éclair
	if tuck:
		_path(img, [Vector2(21, 21), Vector2(32, 27), Vector2(27, 37)], 6.0, 3.5, "8")
		_path(img, [Vector2(45, 21), Vector2(36, 28), Vector2(42, 37)], 5.0, 3.0, "8")
		_path(img, [Vector2(19, 21), Vector2(27, 29), Vector2(21, 38)], 6.0, 3.5, "7")
		_path(img, [Vector2(48, 21), Vector2(41, 30), Vector2(48, 38)], 5.0, 3.0, "7")
	else:
		_path(img, [Vector2(21, 20), Vector2(13, 24), Vector2(4, 35)], 6.0, 3.0, "8")
		_path(img, [Vector2(45, 20), Vector2(56, 25), Vector2(65, 34)], 5.0, 3.0, "8")
		_path(img, [Vector2(19, 20), Vector2(9, 21), Vector2(0, 28)], 6.0, 3.0, "7")
		_path(img, [Vector2(48, 19), Vector2(60, 21), Vector2(70, 28)], 5.0, 3.0, "7")
	_ball(img, Vector2(21, 18), 8.0, "8", "7", "6")
	_ball(img, Vector2(44, 17), 9.5, "8", "7", "6")
	_seg(img, Vector2(20, 18), Vector2(44, 17), 12.0, "7")
	_seg(img, Vector2(22, 23), Vector2(40, 23), 2.5, "8")
	_seg(img, Vector2(18, 13), Vector2(42, 11), 2.0, "6")
	_path(img, [Vector2(46, 14), Vector2(54, 10)], 10.0, 9.0, "7")
	_ball(img, Vector2(56, 10), 6.5, "8", "7", "6")
	_tri(img, Vector2(59, 6), Vector2(58, 14), Vector2(70, 11), "7")
	_tri(img, Vector2(57, 14), Vector2(62, 13), Vector2(67, 17), "8") # gueule ouverte
	_tri(img, Vector2(52, 6), Vector2(57, 5), Vector2(49, -2), "7")
	_tri(img, Vector2(55, 5), Vector2(59, 6), Vector2(55, -2), "6")
	for i in range(5): # crinière d'éclairs
		_tri(img, Vector2(52 - i * 5, 5 + i), Vector2(47 - i * 5, 9 + i), Vector2(42 - i * 5, 1 + i), "y")
	_rect(img, 58, 8, 3, 2, "y")
	_dot(img, 60, 8, "E")
	_dot(img, 69, 11, "E")
	return img


## Bras de marbre d'un dieu, poing en haut.
static func _godarm() -> Image:
	var img := _new(45, 96)
	for y in range(26, 96):
		var hw := 9.0 + 6.0 * sin(PI * clampf(float(y - 26) / 62.0, 0.0, 1.0)) + float(y - 26) * 0.03
		for x in range(45):
			var dx := (float(x) - 22.0) / hw
			if absf(dx) <= 1.0:
				img.set_pixel(x, y, _c("5" if dx < -0.55 else ("m" if dx < 0.25 else ("V" if dx < 0.7 else "U"))))
	_seg(img, Vector2(25, 46), Vector2(21, 78), 1.0, "V") # veines du marbre
	_seg(img, Vector2(21, 60), Vector2(28, 70), 1.0, "V")
	for y in range(28, 37): # bracelet d'or
		_rect(img, 10, y, 25, 1, "o" if y in [28, 36] else "y")
	for x in range(12, 34, 4):
		_rect(img, x, 31, 2, 3, "3")
	_rect(img, 11, 29, 4, 7, "1")
	_ball(img, Vector2(22, 15), 13.0, "U", "m", "5")
	for i in range(4): # doigts repliés
		var x0 := 11 if i in [0, 3] else 8
		_rect(img, x0, 3 + i * 6, 29 - x0, 5, "m")
		_rect(img, x0 + 1, 3 + i * 6, 26 - x0, 2, "5")
		_rect(img, x0, 8 + i * 6, 29 - x0, 1, "U")
		_rect(img, x0 - 1, 4 + i * 6, 1, 3, "5")
	_seg(img, Vector2(31, 23), Vector2(17, 13), 6.0, "5")
	_seg(img, Vector2(31, 25), Vector2(19, 16), 1.5, "V")
	return img


## Foudre antique, pointe en haut.
static func _keraunos() -> Image:
	var img := _new(33, 108)
	var pts: Array = [Vector2(17, 106), Vector2(9, 82), Vector2(22, 76), Vector2(9, 52), Vector2(24, 46), Vector2(12, 24), Vector2(21, 20), Vector2(16, 0)]
	_path(img, pts, 9.0, 4.0, "o")
	_path(img, pts, 6.0, 2.5, "y")
	_path(img, pts, 3.0, 1.0, "5")
	for sd: float in [-1.0, 1.0]: # ailes et volutes au milieu
		for i in range(3):
			_seg(img, Vector2(16.0 + sd * 3.0, 58 + i * 4), Vector2(16.0 + sd * 15.0, 48 + i * 7), 3.0, "1" if i == 0 else "y")
	return img


static func _taiko(lit: bool) -> Image:
	var img := _new(29, 29)
	var c := Vector2(14, 14)
	_ball(img, c, 13.6, "3", "r", "2")
	_ball(img, c, 10.4, "1" if lit else "B", "5" if lit else "b", "5" if lit else "b")
	for i in range(12):
		var d := Vector2.from_angle(TAU * float(i) / 12.0) * 12.2
		_dot(img, int(round(14.0 + d.x)), int(round(14.0 + d.y)), "y")
	for i in range(3): # tomoe
		var a := TAU * float(i) / 3.0
		_ball(img, c + Vector2.from_angle(a) * 4.4, 2.7, "8" if lit else "E", "8" if lit else "E", "8" if lit else "E")
		for j in range(8):
			var q := c + Vector2.from_angle(a + 0.25 + float(j) * 0.17) * (5.4 + float(j) * 0.35)
			_dot(img, int(round(q.x)), int(round(q.y)), "8" if lit else "E")
	return img


## Raijin, démon du tonnerre, buste sur son nuage ; 0 baguettes levées, 1 baguettes abattues.
static func _raijin(hit: bool) -> Image:
	var img := _new(93, 81)
	for p: Array in [[17, 68, 11.0], [76, 68, 11.0], [32, 71, 11.0], [61, 71, 11.0], [46, 69, 13.0]]:
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "S", "T", "U")
	for sd: float in [-1.0, 1.0]: # bras et baguettes
		var sh := Vector2(46.0 + sd * 17.0, 37)
		var el := Vector2(46.0 + sd * 31.0, 46.0 if hit else 34.0)
		var ha := Vector2(46.0 + sd * (29.0 if hit else 34.0), 60.0 if hit else 16.0)
		_seg(img, sh, el, 11.0, "r")
		_seg(img, el, ha, 8.0, "2" if sd < 0.0 else "r")
		_seg(img, sh + Vector2(-2, -3), el + Vector2(-2, -3), 2.0, "2")
		_seg(img, el.lerp(ha, 0.55), el.lerp(ha, 0.75), 9.0, "y")
		_seg(img, ha - Vector2(sd * 4.0, 0), ha + Vector2(sd * 8.0, 9.0 if hit else -15.0), 3.0, "H")
		_ball(img, ha + Vector2(sd * 8.0, 9.0 if hit else -15.0), 3.0, "B", "b", "5")
		_ball(img, ha, 5.0, "3", "r", "2")
	_ball(img, Vector2(46, 48), 18.0, "3", "r", "2")
	_ball(img, Vector2(37, 42), 9.0, "3", "r", "2") # pectoraux
	_ball(img, Vector2(55, 42), 9.0, "3", "r", "2")
	for y: int in [52, 57]:
		_rect(img, 40, y, 12, 1, "3")
	_rect(img, 45, 47, 1, 14, "3")
	for x in range(28, 65): # pagne de tigre
		_rect(img, x, 61, 1, 6, "n" if (x + int(2.0 * sin(float(x)))) % 6 < 2 else "y")
	for i in range(9): # crinière blanche
		var a := PI + PI * float(i) / 8.0
		_tri(img, Vector2(46, 22) + Vector2.from_angle(a - 0.25) * 9.0, Vector2(46, 22) + Vector2.from_angle(a + 0.25) * 9.0, Vector2(46, 23) + Vector2.from_angle(a) * (22.0 if i % 2 == 0 else 17.0), "m" if i % 2 == 0 else "5")
	_ball(img, Vector2(46, 25), 12.0, "3", "r", "2")
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(46.0 + sd * 4.0, 15), Vector2(46.0 + sd * 10.0, 17), Vector2(46.0 + sd * 10.0, 3), "b")
		_seg(img, Vector2(46.0 + sd * 2.0, 21), Vector2(46.0 + sd * 9.0, 18), 2.5, "4") # sourcils
		_ball(img, Vector2(46.0 + sd * 5.0, 24), 2.6, "y", "1", "5")
		_dot(img, int(46.0 + sd * 4.0), 24, "n")
	_ball(img, Vector2(46, 28), 2.4, "3", "2", "2")
	_rect(img, 38, 31, 17, 4, "n" if not hit else "5")
	for x in range(38, 55, 3):
		_rect(img, x, 31, 2, 1, "5")
	for x: int in [39, 52]:
		_rect(img, x, 29, 2, 6, "5")
	return img


## Tête du dragon d'orage, vers la droite.
static func _loong() -> Image:
	var img := _new(65, 53)
	for i in range(8): # crinière violette qui file en arrière
		var y := 12.0 + float(i) * 4.4
		_tri(img, Vector2(26, y), Vector2(24, y + 6.0), Vector2(1.0 + 3.0 * float(i % 3), y - 3.0 + float(i) * 1.6), "Q" if i % 2 == 0 else "P")
	for off: float in [0.0, 5.0]: # bois de cerf
		var base := Vector2(29.0 + off, 14)
		_path(img, [base, Vector2(22.0 + off, 6), Vector2(12.0 + off, 2)], 3.0, 1.5, "b")
		_seg(img, Vector2(22.0 + off, 6), Vector2(23.0 + off, 0), 2.0, "b")
	_ball(img, Vector2(30, 24), 13.0, "o", "y", "1")
	_seg(img, Vector2(34, 22), Vector2(53, 24), 12.0, "y")
	_ball(img, Vector2(54, 22), 6.0, "o", "y", "1")
	_seg(img, Vector2(34, 17), Vector2(50, 17), 2.0, "1")
	_tri(img, Vector2(28, 34), Vector2(36, 28), Vector2(56, 38), "o") # mâchoire
	_seg(img, Vector2(34, 33), Vector2(55, 37), 3.0, "y")
	_tri(img, Vector2(37, 29), Vector2(54, 29), Vector2(46, 33), "E")
	for x in range(40, 58, 4):
		_tri(img, Vector2(x, 28), Vector2(x + 3, 28), Vector2(x + 1, 32), "5")
	_seg(img, Vector2(33, 15), Vector2(41, 18), 3.0, "Q")
	_ball(img, Vector2(37, 20), 3.0, "5", "5", "5")
	_rect(img, 38, 19, 2, 3, "3")
	_dot(img, 57, 20, "4")
	_path(img, [Vector2(55, 26), Vector2(62, 32), Vector2(59, 40), Vector2(64, 47)], 2.0, 1.0, "1") # moustaches
	_path(img, [Vector2(31, 37), Vector2(27, 43), Vector2(33, 51)], 4.0, 1.5, "Q")
	return img


static func _loongseg() -> Image:
	var img := _new(27, 29)
	_tri(img, Vector2(5, 9), Vector2(20, 9), Vector2(1, -1), "Q") # crête
	_tri(img, Vector2(9, 9), Vector2(18, 9), Vector2(7, 3), "R")
	for y in range(7, 27):
		var v := (float(y) - 16.5) / 10.0
		var hw := 12.5 * sqrt(maxf(0.0, 1.0 - v * v * 0.8))
		for x in range(27):
			if absf(float(x) - 13.0) <= hw:
				img.set_pixel(x, y, _c("1" if y < 10 else ("y" if y < 17 else ("o" if y < 21 else ("b" if x % 5 != 0 else "B")))))
	for y: int in [11, 15]: # écailles
		for x in range(3 + (y % 4), 25, 5):
			_rect(img, x, y, 3, 1, "o")
			_dot(img, x + 1, y + 1, "2")
	return img


static func _loongleg() -> Image:
	var img := _new(23, 27)
	_path(img, [Vector2(6, 1), Vector2(13, 10), Vector2(9, 18)], 7.0, 5.0, "y")
	_seg(img, Vector2(6, 3), Vector2(10, 9), 2.0, "1")
	for i in range(4):
		_seg(img, Vector2(9, 18), Vector2(2 + i * 6, 25), 2.0, "b")
	return img


static func _loongtail() -> Image:
	var img := _new(33, 27)
	_tri(img, Vector2(32, 7), Vector2(32, 20), Vector2(8, 14), "y")
	for i in range(5):
		_tri(img, Vector2(16, 9 + i), Vector2(16, 14 + i), Vector2(float(i % 2) * 4.0, 1 + i * 6), "Q" if i % 2 == 0 else "R")
	return img


static func _mjolnir() -> Image:
	var img := _new(51, 63)
	for y in range(24, 58):
		_rect(img, 22, y, 7, 1, "w" if y % 5 == 0 else "W")
		_rect(img, 22, y, 2, 1, "h" if y % 5 != 0 else "W")
	_ball(img, Vector2(25, 59), 4.0, "o", "y", "1")
	for y in range(1, 26): # tête biseautée
		var cut := maxi(0, 5 - mini(y - 1, 25 - y))
		for x in range(cut, 51 - cut):
			img.set_pixel(x, y, _c("5" if y < 5 else ("m" if x < 8 else ("U" if x > 42 else ("M" if y > 20 else "V")))))
	_rect(img, 9, 5, 33, 1, "M")
	_rect(img, 9, 20, 33, 1, "S")
	for x: int in [9, 41]:
		_rect(img, x, 5, 1, 16, "M")
	_path(img, [Vector2(28, 7), Vector2(21, 13), Vector2(29, 13), Vector2(22, 19)], 2.0, 2.0, "8")
	for x: int in [12, 36]:
		_seg(img, Vector2(x, 8), Vector2(x, 18), 1.0, "7")
		_seg(img, Vector2(x, 9), Vector2(x + 3, 12), 1.0, "7")
	_rect(img, 20, 25, 11, 3, "y")
	return img


## Oiseau-tonnerre à la manière des totems, ailes hautes (0) ou abattues (1).
static func _tbird(down: bool) -> Image:
	var img := _new(151, 89)
	var c := Vector2(75, 38)
	for sd: float in [-1.0, 1.0]:
		for i in range(8): # rémiges
			var u := float(i) / 7.0
			var a := lerpf(-0.62, 1.05, u) if not down else lerpf(0.12, 1.32, u)
			var ln := lerpf(72.0, 34.0, pow(u, 1.2))
			var root := c + Vector2(sd * (10.0 + 14.0 * (1.0 - u)), -6.0 + 10.0 * u)
			var tip := c + Vector2(sd * cos(a) * ln, sin(a) * ln)
			_seg(img, root, tip, 8.5, "9" if i % 2 == 0 else "0")
			_seg(img, root.lerp(tip, 0.62), root.lerp(tip, 0.74), 8.5, "y")
			_seg(img, root.lerp(tip, 0.8), tip, 7.5, "5" if i % 2 == 0 else "6")
		var elbow := c + Vector2(sd * 36.0, -16.0 if not down else 2.0)
		_path(img, [c + Vector2(sd * 8.0, -4.0), elbow, c + Vector2(sd * 58.0, -32.0 if not down else 10.0)], 12.0, 6.0, "8")
		_path(img, [c + Vector2(sd * 8.0, -7.0), elbow + Vector2(0, -3), c + Vector2(sd * 58.0, -34.0 if not down else 8.0)], 3.0, 2.0, "7")
		_ball(img, c + Vector2(sd * 24.0, -10.0 if not down else -1.0), 5.0, "2", "o", "y") # œil peint sur l'aile
		_ball(img, c + Vector2(sd * 24.0, -10.0 if not down else -1.0), 2.0, "0", "0", "0")
	for i in range(5): # queue
		_seg(img, c + Vector2(0, 18), c + Vector2(float(i - 2) * 9.0, 48), 7.0, "9" if i % 2 == 0 else "8")
		_seg(img, c + Vector2(float(i - 2) * 7.6, 42), c + Vector2(float(i - 2) * 9.0, 49), 6.0, "5")
	_ball(img, c + Vector2(0, 6), 17.0, "0", "9", "8")
	for i in range(3): # plastron en zigzag
		_path(img, [c + Vector2(-10, 1 + i * 6), c + Vector2(-5, 5 + i * 6), c + Vector2(0, 1 + i * 6), c + Vector2(5, 5 + i * 6), c + Vector2(10, 1 + i * 6)], 2.0, 2.0, "y" if i % 2 == 0 else "2")
	for i in range(5): # huppe
		_tri(img, c + Vector2(-8 + i * 4, -18), c + Vector2(-4 + i * 4, -18), c + Vector2(float(i - 2) * 7.0, -36.0 + absf(float(i - 2)) * 4.0), "2" if i % 2 == 0 else "y")
	_ball(img, c + Vector2(0, -14), 11.0, "9", "8", "7")
	for sd: float in [-1.0, 1.0]:
		_ball(img, c + Vector2(sd * 5.0, -16), 4.0, "5", "5", "5")
		_ball(img, c + Vector2(sd * 4.0, -15), 1.7, "2", "2", "2")
		_seg(img, c + Vector2(sd * 1.0, -19), c + Vector2(sd * 10.0, -22), 2.5, "0")
	_tri(img, c + Vector2(-5, -12), c + Vector2(5, -12), c + Vector2(0, 5), "y")
	_tri(img, c + Vector2(0, -12), c + Vector2(5, -12), c + Vector2(0, 5), "o")
	return img


static func _tesla() -> Image:
	var img := _new(57, 81)
	for y in range(60, 81): # socle de bois et cadrans
		_rect(img, 10, y, 37, 1, "W" if y % 7 != 0 else "w")
		_rect(img, 10, y, 3, 1, "h")
	for x: int in [18, 38]:
		_ball(img, Vector2(x, 70), 5.0, "o", "y", "1")
		_ball(img, Vector2(x, 70), 3.2, "5", "5", "5")
		_seg(img, Vector2(x, 71), Vector2(x + 2, 68), 1.0, "3")
	_rect(img, 26, 64, 5, 12, "3")
	_rect(img, 27, 65, 2, 5, "p")
	for i in range(3): # bobine primaire
		var w := 33 - i * 6
		_rect(img, 28 - w / 2, 57 - i * 3, w, 3, "o")
		_rect(img, 28 - w / 2, 57 - i * 3, w, 1, "y")
	for y in range(19, 51): # enroulement de cuivre
		_rect(img, 22, y, 13, 1, "2" if y % 3 == 0 else "o")
		_rect(img, 24, y, 3, 1, "y")
		_rect(img, 33, y, 2, 1, "3")
	for y in range(19): # tore
		for x in range(57):
			var q := Vector2((float(x) - 28.0) / 27.0, (float(y) - 9.0) / 8.6)
			if q.length() < 1.0:
				img.set_pixel(x, y, _c("5" if q.y < -0.45 else ("m" if q.y < 0.0 else ("V" if q.y < 0.45 else "M"))))
	_rect(img, 14, 9, 29, 1, "M")
	return img


# ---------------------------------------------------------------- nature

static func _hedgeball(k: int) -> Image:
	var img := _new(39, 39)
	var c := Vector2(19, 19)
	var a0 := TAU / 14.0 * float(k) / 4.0
	for i in range(14):
		var d := Vector2.from_angle(a0 + TAU * float(i) / 14.0)
		_tri(img, c + d.orthogonal() * 3.0 + d * 10.0, c - d.orthogonal() * 3.0 + d * 10.0, c + d * (19.0 if i % 2 == 0 else 16.0), "b" if i % 2 == 0 else "B")
	_ball(img, c, 13.0, "J", "j", "a")
	for i in range(4): # ronces enroulées
		var last := c
		for j in range(1, 9):
			var q := c + Vector2.from_angle(a0 * 3.5 + TAU * float(i) / 4.0 + float(j) * 0.28) * (1.5 * float(j))
			_seg(img, last, q, 2.0, "J")
			last = q
	for i in range(7):
		var q := c + Vector2.from_angle(a0 + float(i) * 2.4) * (3.0 + float(i) * 1.3)
		_dot(img, int(q.x), int(q.y), "b")
	return img


## Le hérisson déroulé, museau à droite.
static func _hedgehog() -> Image:
	var img := _new(51, 33)
	for i in range(13):
		var a := PI + PI * float(i) / 12.0
		var d := Vector2(cos(a), sin(a) * 0.9)
		_tri(img, Vector2(21, 22) + d * 12.0 + Vector2(-2, 0), Vector2(21, 22) + d * 12.0 + Vector2(3, 0), Vector2(20, 22) + d * (22.0 if i % 2 == 0 else 19.0), "b" if i % 2 == 0 else "B")
	_ball(img, Vector2(21, 20), 12.5, "J", "j", "a")
	for i in range(9):
		_seg(img, Vector2(12 + (i * 7) % 20, 12 + (i * 5) % 12), Vector2(9 + (i * 7) % 20, 9 + (i * 5) % 12), 1.0, "b")
	_ball(img, Vector2(35, 22), 7.5, "h", "H", "b")
	_tri(img, Vector2(38, 18), Vector2(38, 27), Vector2(50, 23), "H")
	_ball(img, Vector2(48, 23), 2.0, "n", "n", "S")
	_ball(img, Vector2(32, 15), 3.4, "h", "H", "F")
	_rect(img, 38, 18, 2, 3, "n")
	_dot(img, 38, 18, "5")
	for x: int in [13, 20, 29, 35]:
		_rect(img, x, 29, 4, 3, "h")
	return img


## Arceau de ronce, fleur au sommet.
static func _briar() -> Image:
	var img := _new(43, 33)
	var last := Vector2(4, 32)
	for i in range(1, 17):
		var a := PI - PI * float(i) / 16.0
		var q := Vector2(21.0 + cos(a) * 17.0, 32.0 - sin(a) * 25.0)
		_seg(img, last, q, 5.0, "J")
		_seg(img, last + Vector2(-1, -1), q + Vector2(-1, -1), 2.0, "j")
		if i % 2 == 0:
			var o := (q - Vector2(21, 32)).normalized()
			_tri(img, q - o.orthogonal() * 2.0, q + o.orthogonal() * 2.0, q + o * 6.5, "b")
			_tri(img, q - o.orthogonal() * 1.5, q + o.orthogonal() * 1.5, q - o * 5.0, "B")
		last = q
	for i in range(5):
		_ball(img, Vector2(27, 9) + Vector2.from_angle(TAU * float(i) / 5.0) * 3.0, 2.4, "f", "p", "F")
	_ball(img, Vector2(27, 9), 1.8, "o", "y", "1")
	return img


## Mandragore ; 1 : elle hurle.
static func _mandrake(scream: bool) -> Image:
	var img := _new(57, 79)
	for i in range(7): # feuilles
		var a := -PI * 0.5 + (float(i) - 3.0) * 0.42
		var tip := Vector2(28, 27) + Vector2(cos(a), sin(a)) * (25.0 if i % 2 == 1 else 21.0)
		_seg(img, Vector2(28, 28), tip, 7.0, "J" if i % 2 == 0 else "j")
		_seg(img, Vector2(28, 28), tip, 1.0, "a")
	for i in range(5):
		_ball(img, Vector2(28, 11) + Vector2.from_angle(TAU * float(i) / 5.0 - 0.3) * 4.0, 3.0, "P", "Q", "R")
	_ball(img, Vector2(28, 11), 2.4, "o", "y", "1")
	for sd: float in [-1.0, 1.0]: # bras et jambes en racines
		var up := -14.0 if scream else 8.0
		_path(img, [Vector2(28.0 + sd * 11.0, 48), Vector2(28.0 + sd * 21.0, 50.0 + up * 0.4), Vector2(28.0 + sd * 26.0, 50.0 + up)], 6.0, 3.0, "H")
		_seg(img, Vector2(28.0 + sd * 25.0, 50.0 + up), Vector2(28.0 + sd * 28.0, 46.0 + up), 1.5, "H")
		_seg(img, Vector2(28.0 + sd * 25.0, 50.0 + up), Vector2(28.0 + sd * 21.0, 45.0 + up), 1.5, "H")
		_path(img, [Vector2(28.0 + sd * 6.0, 60), Vector2(28.0 + sd * 10.0, 70), Vector2(28.0 + sd * 8.0, 78)], 8.0, 3.0, "H")
	_ball(img, Vector2(28, 55), 13.0, "h", "H", "b")
	_ball(img, Vector2(28, 39), 14.0, "h", "H", "b")
	for y: int in [51, 57, 63]:
		_seg(img, Vector2(18, y), Vector2(26, y + 1), 1.0, "h")
		_seg(img, Vector2(32, y + 2), Vector2(38, y + 1), 1.0, "h")
	if scream:
		for sd: float in [-1.0, 1.0]:
			_seg(img, Vector2(28.0 + sd * 4.0, 34), Vector2(28.0 + sd * 10.0, 31), 1.5, "n")
			_seg(img, Vector2(28.0 + sd * 4.0, 34), Vector2(28.0 + sd * 10.0, 36), 1.5, "n")
			_rect(img, int(28.0 + sd * 11.0), 37, 2, 5, "6")
		_ball(img, Vector2(28, 45), 7.0, "n", "n", "n")
		_ball(img, Vector2(28, 48), 3.6, "E", "r", "p")
	else:
		for sd: float in [-1.0, 1.0]:
			_ball(img, Vector2(28.0 + sd * 6.0, 37), 3.0, "5", "5", "5")
			_rect(img, int(28.0 + sd * 6.0), 36, 2, 3, "n")
		_seg(img, Vector2(24, 45), Vector2(32, 45), 1.5, "n")
	return img


static func _rootclaw() -> Image:
	var img := _new(29, 53)
	var pts: Array = [Vector2(9, 53), Vector2(6, 38), Vector2(9, 23), Vector2(17, 11), Vector2(27, 3)]
	_path(img, pts, 13.0, 3.0, "W")
	var pts2: Array = []
	for p: Vector2 in pts:
		pts2.append(p + Vector2(-2, -1))
	_path(img, pts2, 5.0, 1.0, "h")
	for p: Array in [[4, 42, 0, 36], [12, 30, 20, 27], [10, 20, 4, 14]]:
		_seg(img, Vector2(p[0], p[1]), Vector2(p[2], p[3]), 2.0, "W")
	for p: Array in [[5, 34], [11, 25], [8, 47], [19, 10]]:
		_rect(img, p[0], p[1], 3, 2, "j")
	return img


static func _jar() -> Image:
	var img := _new(39, 47)
	for y in range(5, 47):
		var hw := 11.0 if y < 11 else minf(18.0, 11.0 + float(y - 10) * 1.6)
		hw -= maxf(0.0, float(y - 42)) * 1.0
		for x in range(39):
			var dx := (float(x) - 19.0) / hw
			if absf(dx) <= 1.0:
				img.set_pixel(x, y, _c("6" if absf(dx) > 0.86 or y > 44 else ("5" if dx < -0.55 and dx > -0.74 and y > 13 and y < 36 else ("0" if y < 20 else "9"))))
	for i in range(16):
		var p := Vector2(9 + hash(Vector2i(i, 1)) % 21, 16 + hash(Vector2i(i, 2)) % 26)
		_ball(img, p, 1.5, "o", "y", "1")
	_rect(img, 7, 5, 25, 2, "5")
	_rect(img, 7, 9, 25, 1, "7")
	return img


static func _limb(img: Image, a: Vector2, b: Vector2, w: float) -> void:
	var e := b - (b - a).normalized() * w * 0.42 # bout arrondi
	_ball(img, e, w * 0.5, "v", "j", "a")
	_seg(img, a, e, w, "v")
	_seg(img, a + Vector2(-w * 0.1, 0), e + Vector2(-w * 0.1, 0), w * 0.66, "j")
	_seg(img, a + Vector2(-w * 0.28, 0), e + Vector2(-w * 0.28, 0), w * 0.24, "a")


static func _cactus(k: int) -> Image:
	var img := _new(57, 77)
	if k == 1: # tonneau
		_ball(img, Vector2(28, 54), 22.0, "v", "j", "a")
		for x in range(12, 46, 6):
			_seg(img, Vector2(28.0 + (float(x) - 28.0) * 0.6, 34), Vector2(x, 54), 1.0, "J")
			_seg(img, Vector2(x, 54), Vector2(28.0 + (float(x) - 28.0) * 0.6, 74), 1.0, "J")
	else:
		var hi := 24.0 if k == 0 else 38.0
		_limb(img, Vector2(28, 76), Vector2(28, 9), 17.0)
		_limb(img, Vector2(28, 52), Vector2(9, 52), 9.0)
		_limb(img, Vector2(9, 52), Vector2(9, hi), 10.0)
		_limb(img, Vector2(28, 44), Vector2(48, 44), 9.0)
		_limb(img, Vector2(48, 44), Vector2(48, 62.0 - hi), 10.0)
		for x: int in [25, 31]:
			_seg(img, Vector2(x, 8), Vector2(x, 76), 1.0, "J")
	for y in range(4, 75, 6): # aiguilles
		for x in range(4, 54, 6):
			var q := Vector2i(x + (y / 6) % 2 * 3, y)
			if q.x < 56 and img.get_pixel(q.x, q.y).a > 0.5:
				_rect(img, q.x, q.y, 1, 2, "5")
	return img


static func _cactusflower() -> Image:
	var img := _new(25, 17)
	for i in range(7):
		var a := PI + PI * float(i) / 6.0
		_tri(img, Vector2(9, 14), Vector2(15, 14), Vector2(12, 14) + Vector2(cos(a), sin(a)) * 13.0, "p" if i % 2 == 0 else "F")
	_ball(img, Vector2(12, 12), 3.5, "o", "y", "1")
	return img


static func _bark(img: Image, x: int, y: int, dx: float) -> void:
	var v := sin(float(y) * 0.32 + float(x) * 1.9) + sin(float(x) * 0.9 - float(y) * 0.11)
	img.set_pixel(x, y, _c("w" if dx > 0.6 or v < -1.0 else ("h" if dx < -0.55 or v > 1.35 else "W")))


## Visage de l'arbre-géant ; 1 : les yeux s'allument.
static func _ent(awake: bool) -> Image:
	var img := _new(85, 89)
	for p: Array in [[18, 26, 14.0], [66, 26, 14.0], [42, 15, 16.0], [30, 17, 12.0], [55, 17, 12.0], [9, 36, 8.0], [76, 36, 8.0]]: # feuillage
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "J", "j", "a")
	for y in range(24, 89):
		var hw := 25.0 + 6.0 * pow(absf(float(y) - 56.0) / 32.0, 2.0)
		for x in range(85):
			var dx := (float(x) - 42.0) / hw
			if absf(dx) <= 1.0:
				_bark(img, x, y, dx)
	for sd: float in [-1.0, 1.0]:
		_seg(img, Vector2(42.0 + sd * 5.0, 41), Vector2(42.0 + sd * 21.0, 34), 5.0, "h")
		_ball(img, Vector2(42.0 + sd * 12.0, 45), 6.5, "n", "n", "n")
		if awake:
			_ball(img, Vector2(42.0 + sd * 12.0, 45), 4.2, "g", "a", "A")
			_rect(img, int(42.0 + sd * 11.0), 44, 2, 3, "5")
		else:
			_seg(img, Vector2(42.0 + sd * 7.0, 46), Vector2(42.0 + sd * 17.0, 46), 2.0, "W")
	_tri(img, Vector2(36, 58), Vector2(48, 58), Vector2(42, 40), "h")
	_tri(img, Vector2(42, 58), Vector2(48, 58), Vector2(42, 40), "w")
	_path(img, [Vector2(28, 64), Vector2(35, 67), Vector2(42, 65), Vector2(49, 67), Vector2(56, 64)], 4.0, 4.0, "n")
	for i in range(9): # barbe de mousse
		var x := 24.0 + float(i) * 4.5
		_seg(img, Vector2(x, 70), Vector2(x + 1.0, 78.0 + 6.0 * sin(float(i) * 0.4)), 4.0, "j" if i % 2 == 0 else "J")
		_dot(img, int(x), 71, "a")
	for i in range(8): # feuilles sur le front
		_ball(img, Vector2(19 + i * 6, 27 + (i * 3) % 5), 5.0, "J", "j", "a")
	return img


## Main d'écorce ouverte, doigts en haut, paume tournée vers la droite.
static func _woodhand() -> Image:
	var img := _new(69, 101)
	for y in range(46, 101):
		var hw := 10.0 + 4.0 * float(y - 46) / 54.0
		for x in range(69):
			var dx := (float(x) - 26.0 - 3.0 * sin(float(y) * 0.06)) / hw
			if absf(dx) <= 1.0:
				_bark(img, x, y, dx)
	_ball(img, Vector2(28, 42), 16.0, "w", "W", "h")
	for f: Array in [[[17, 34], [9, 18], [15, 3]], [[25, 30], [22, 12], [33, 0]], [[34, 31], [37, 14], [49, 5]], [[41, 37], [51, 24], [62, 19]], [[40, 48], [54, 47], [63, 38]]]: # doigts
		var pts: Array = []
		var lit: Array = []
		for q: Array in f:
			pts.append(Vector2(q[0], q[1]))
			lit.append(Vector2(float(q[0]) - 1.5, float(q[1]) - 1.0))
		_path(img, pts, 9.0, 5.0, "W")
		_path(img, lit, 3.0, 1.5, "h")
		_ball(img, pts[1], 4.4, "w", "W", "h")
	for p: Array in [[14, 60, 5.0], [36, 70, 4.0], [16, 82, 5.0], [31, 52, 4.0], [17, 40, 4.0]]:
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "J", "j", "a")
	return img


static func _trunk() -> Image:
	var img := _new(77, 71)
	for y in range(71):
		var u := float(y) / 70.0
		var hw := 8.0 + 26.0 * pow(maxf(0.0, u - 0.55) / 0.45, 2.4) + 3.0 * (1.0 - u)
		for x in range(77):
			var dx := (float(x) - 38.0) / hw
			if absf(dx) <= 1.0:
				_bark(img, x, y, dx)
	for sg: Array in [[38, 28, 16, 6], [38, 24, 60, 4], [30, 18, 26, 0], [46, 15, 50, 0]]:
		_seg(img, Vector2(sg[0], sg[1]), Vector2(sg[2], sg[3]), 6.0, "W")
		_seg(img, Vector2(sg[0] - 1, sg[1] - 1), Vector2(sg[2] - 1, sg[3] - 1), 1.5, "h")
	for pts: Array in [[Vector2(38, 14), Vector2(35, 28), Vector2(40, 40), Vector2(36, 54), Vector2(27, 70)], [Vector2(37, 46), Vector2(44, 58), Vector2(55, 70)]]: # sève
		_path(img, pts, 3.0, 3.0, "o")
		_path(img, pts, 1.0, 1.0, "1")
	return img


static func _canopy(cols: Array) -> Image:
	var img := _new(119, 77)
	for p: Array in [[22, 46, 18.0], [97, 46, 18.0], [40, 28, 21.0], [79, 28, 21.0], [59, 21, 20.0], [59, 48, 22.0], [36, 55, 16.0], [84, 55, 16.0]]:
		_ball(img, Vector2(p[0], p[1]), float(p[2]), cols[0], cols[1], cols[2])
	for i in range(34): # touffes
		var p := Vector2(12 + hash(Vector2i(i, 1)) % 96, 8 + hash(Vector2i(i, 2)) % 60)
		if img.get_pixelv(Vector2i(p)).a > 0.5:
			_ball(img, p, 4.0, cols[0], cols[1], cols[2])
	return img


## Arum titan : 0 bouton, 1 entrouvert, 2 épanoui.
static func _arum(k: int) -> Image:
	var img := _new(101, 113)
	var wide: float = [11.0, 26.0, 48.0][k]
	var rim: float = [46.0, 54.0, 62.0][k]
	_seg(img, Vector2(50, 112), Vector2(50, 96), 9.0, "j")
	if k > 0:
		for y in range(int(rim) - 10, int(rim) + 11): # intérieur pourpre
			for x in range(101):
				var q := Vector2((float(x) - 50.0) / wide, (float(y) - rim) / (6.0 + 4.0 * float(k - 1)))
				q.x *= 1.0 + 0.06 * sin(float(x) * 0.8)
				if q.length() < 1.0:
					img.set_pixel(x, y, _c("E" if q.length() < 0.55 else ("s" if q.length() < 0.86 else "f")))
	for y in range(6, int(rim) + 26): # spadice
		var hw := 2.0 + 6.0 * pow(clampf(float(y - 4) / 40.0, 0.0, 1.0), 0.6)
		if k == 0 and y > 30:
			break
		for x in range(-9, 10):
			if absf(float(x)) <= hw:
				_dot(img, 50 + x, y, "1" if float(x) < -hw * 0.35 else ("y" if float(x) < hw * 0.35 else "o"))
		if y % 5 == 0:
			_rect(img, 50 - int(hw * 0.4), y, int(hw), 1, "o")
	for y in range(int(rim) if k > 0 else 20, 100): # cornet plissé
		var u := (float(y) - rim) / (100.0 - rim)
		var hw := lerpf(wide, 6.0, pow(clampf(u, 0.0, 1.0), 0.62)) if k > 0 else 12.0 * sin(PI * clampf((float(y) - 14.0) / 92.0, 0.0, 1.0))
		for x in range(101):
			var dx := (float(x) - 50.0) / hw
			if absf(dx) <= 1.0:
				var lip := 9.0 * sqrt(maxf(0.0, 1.0 - dx * dx)) * (0.5 + 0.35 * float(k)) if k > 0 else 0.0
				if float(y) < rim + lip and k > 0:
					continue
				var fold := sin(dx * 13.0)
				img.set_pixel(x, y, _c("a" if fold > 0.55 and dx < 0.5 else ("j" if fold > -0.5 else "J")))
				if k > 0 and float(y) < rim + lip + 3.0:
					img.set_pixel(x, y, _c("f"))
	return img


## Crapaud : 0 assis, 1 il coasse, 2 en plein bond.
static func _toad(k: int) -> Image:
	var img := _new(71, 55)
	if k == 2:
		_path(img, [Vector2(26, 30), Vector2(10, 38), Vector2(16, 47), Vector2(1, 52)], 8.0, 4.0, "J")
		_path(img, [Vector2(48, 30), Vector2(60, 36), Vector2(68, 45)], 6.0, 3.0, "J")
	else:
		_ball(img, Vector2(13, 42), 11.0, "J", "j", "a")
		_ball(img, Vector2(57, 42), 11.0, "J", "j", "a")
		for sd: float in [-1.0, 1.0]:
			_path(img, [Vector2(35.0 + sd * 17.0, 40), Vector2(35.0 + sd * 20.0, 51)], 6.0, 6.0, "j")
			for i in range(3):
				_seg(img, Vector2(35.0 + sd * 20.0, 51), Vector2(35.0 + sd * (14.0 + 6.0 * float(i)), 54), 2.0, "a")
	_ball(img, Vector2(35, 35), 19.0, "J", "j", "a")
	_ball(img, Vector2(35, 41), 13.0, "B", "b", "b")
	if k == 1:
		_ball(img, Vector2(35, 42), 15.5, "f", "F", "b")
	_ball(img, Vector2(35, 23), 16.0, "J", "j", "a")
	for sd: float in [-1.0, 1.0]:
		_ball(img, Vector2(35.0 + sd * 12.0, 11), 7.0, "J", "j", "a")
		_ball(img, Vector2(35.0 + sd * 12.0, 11), 4.8, "o", "y", "1")
		_rect(img, int(35.0 + sd * 12.0) - 3, 11, 7, 2, "n")
		_dot(img, int(35.0 + sd * 3.0), 22, "J")
	_path(img, [Vector2(19, 27), Vector2(27, 31), Vector2(35, 32), Vector2(43, 31), Vector2(51, 27)], 2.0, 2.0, "J")
	for p: Array in [[24, 18, 2.4], [46, 19, 2.0], [35, 14, 2.4], [28, 24, 1.6], [52, 38, 2.4], [17, 38, 2.4]]: # verrues
		_ball(img, Vector2(p[0], p[1]), float(p[2]), "J", "a", "A")
	return img


## Nénuphar vu de dessus, avec ou sans lotus.
static func _lily(flower: bool) -> Image:
	var img := _new(35, 35)
	_ball(img, Vector2(17, 17), 16.4, "v", "g", "g")
	for i in range(9):
		_seg(img, Vector2(17, 17), Vector2(17, 17) + Vector2.from_angle(TAU * float(i) / 9.0 + 0.3) * 14.0, 1.0, "G" if i % 3 == 0 else "v")
	for y in range(17, 35): # encoche
		for x in range(17 - (y - 17) / 3, 17 + (y - 17) / 3 + 1):
			img.set_pixel(x, y, Color(0, 0, 0, 0))
	if flower:
		for i in range(8):
			var d := Vector2.from_angle(TAU * float(i) / 8.0)
			_tri(img, Vector2(17, 15) + d.orthogonal() * 3.0, Vector2(17, 15) - d.orthogonal() * 3.0, Vector2(17, 15) + d * 10.0, "p" if i % 2 == 0 else "F")
		_ball(img, Vector2(17, 15), 3.4, "o", "y", "1")
	return img


static func _reed() -> Image:
	var img := _new(25, 61)
	for l: Array in [[12, 60, 3, 22], [12, 60, 22, 28], [12, 60, 7, 34], [12, 60, 18, 40]]:
		_path(img, [Vector2(l[0], l[1]), Vector2((l[0] + l[2]) / 2.0 + 1.0, (l[1] + l[3]) / 2.0), Vector2(l[2], l[3])], 3.0, 1.5, "j")
	_seg(img, Vector2(12, 60), Vector2(12, 4), 2.0, "J")
	_seg(img, Vector2(12, 8), Vector2(12, 22), 6.0, "W")
	_seg(img, Vector2(11, 8), Vector2(11, 22), 2.0, "h")
	return img
