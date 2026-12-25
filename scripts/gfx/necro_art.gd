class_name NecroArt
extends RefCounted
## Images des grands sorts du Nécromancien (NecroSig) : petites images écrites en lignes, grandes images dessinées
## par le code, puis détourées. Gardées en mémoire après la première demande.

const INK := Color("0e0a16")
const PAL := {"S": "3a3550", "T": "5c5678", "U": "8a84a8", "V": "bcb6d6", "P": "5a24b0", "Q": "b070ff", "R": "ecd8ff", "b": "ece2c8", "B": "a89c80",
	"w": "3a2a2a", "W": "5e4438", "y": "ffd060", "o": "ff9a2a", "r": "c8323a", "E": "6a0f20", "s": "7a1a34", "p": "ff5aa8", "t": "46e0cc", "m": "d4dcea", "M": "7a8298", "n": "050308", "k": "0e0a16"}
const ROWS := {
	"tomb_cross": ["...UV...", "...TU...", "...TU...", "TUUUUUUV", "STTTTTTU", "...TU...", "...TU...", "...TU...", "...SU...", "...ST...", "..STTU..", ".SSTTTU."],
	"tomb_slab": ["..UUUUUV..", ".TTTTTTTU.", "TTTTTTTTTU", "TTSSTSSSTU", "TTTTTTTTTU", "TTSSSSTSTU", "TTTTTTTTTU", "STTTTTTTTU", "STTTTTTTTU", "STTTTTTTTU", "SSTTTTTTTT", "SSSSTTTTTT"],
	"tomb_broken": ["..UUU.......", ".TTTTU..U...", "TTTTTTUTTU..", "TTSSTTTTTU..", "TTTTTSTTU...", "TTSSSTTTU...", "STTTTSTTTU..", "STTTTTTTTU..", "SSTTTTTTTT.."],
	"tomb_stele": ["...V...", "..TUV..", "..TUV..", "..TTU..", ".TTTTU.", ".TTQTU.", ".TQQQU.", ".TTQTU.", ".STTTU.", ".STTTU.", ".STTTU.", ".SSTTT.", "SSSTTTU", "SSSSTTT"],
	"fence": [".M...M...M...M.", "mM..mM..mM..mM.", ".M...M...M...M.", "MMMMMMMMMMMMMMM", ".M...M...M...M.", ".M...M...M...M.", ".M...M...M...M.", ".M...M...M...M.", "SSSSSSSSSSSSSSS", ".M...M...M...M.", ".M...M...M...M."],
	"crow0": ["U.........U", "TT.......TT", ".TST...TST.", "..SSSTSSS..", "...SSSSrSo.", "....SSSSS..", "......S...."],
	"crow1": ["...........", "...........", "....SSSrSo.", "..SSSSSSS..", ".TTT.S.TTT.", "TT.......TT", "U.........U"],
	"dancer0": ["....rrrrr....", "....yyyyy....", "..ooooooooo..", ".....bbb.....", "....bbbbb....", "....nbnbb....", "b...bbbbb....", "b....bnb....b", ".b....b....b.", "..bb.bbb.bb..", "....b.b.b....", ".....bbb.....",
		"....b.b.b....", "......b......", "....ppppp....", "...ptptptp...", "...b....b....", "..bb.....bb.."],
	"dancer1": ["....rrrrr....", "....yyyyy....", "..ooooooooo..", ".....bbb.....", "....bbbbb....", "....bbnbn....", "....bbbbb...b", "b....bnb....b", ".b....b....b.", "..bb.bbb.bb..", "....b.b.b....", ".....bbb.....",
		"....b.b.b....", "......b......", "....ppppp....", "...ptptptp...", "....b....b...", "..bb.....bb.."],
	"candle": ["..R..", ".yRy.", ".oyo.", "..o..", "..n..", ".bbb.", ".bbb.", ".bbB.", ".bbB.", ".bbB.", "MmmmM", ".MMM."],
	"skullmark": [".bbbbb.", "bbbbbbb", "bnnbnnb", "bnQbQnb", "bbbnbbb", ".bbbbb.", ".b.b.b."],
	"dagger": ["....rrr....", "....rRr....", "....rrr....", ".....w.....", "....WwW....", "....wWw....", "....WwW....", "....wWw....", "yy...y...yy", "yyyyyyyyyyy", ".y..yRy..y.", "....MmR....", "....MmR....", "....MmR....", "....MmR....",
		"....MmR....", "....MmR....", "....MmR....", "....MmR....", "....MmR....", "....MmR....", "....MmR....", ".....mR....", ".....mR....", ".....m....."],
	"cultist": [".......SS......", "......SSSS.....", ".....SSSSSs....", ".....SnnnSs....", "....SnnnnnSs...", "....SnrnrnSs...", "....SSnnnSSs...", "...SSSSSSSSss..", "..SSSkSSSkSSss.", "..SSSkSSSkSSss.", ".SSSbbbbbbbSss.", ".SSkSbbbbbSkss.",
		".SSkSSSSSSSkss.", ".SSkSSkSkSSkss.", "..SSSSkSkSSSss.", "..SSSSkSkSSSss.", "..SSSkSSSkSSss.", "..SSSkSSSkSSss.", ".SSSSkSSSkSSsss", ".SSSkSSSSSkSsss", ".SSSkSSSSSkSsss", "SSSkSSSSSSSkSss", "SSSkSSSkSSSkSss"],
	"plate": ["....R....", "...RpE...", "...RprE..", "..RpprE..", "..RprrE..", ".RpprrrE.", ".RprrrEE.", ".RprrEE..", "..prrEE..", "..prEE...", "...rEE...", "...rE....", "....E...."],
	"link": [".mmm.", "mM..m", "m...m", "M...m", "m...M", ".MMM."],
}

static var _cache: Dictionary = {}


static func get_tex(name: String) -> ImageTexture:
	if not _cache.has(name):
		_cache[name] = ImageTexture.create_from_image(image(name))
	return _cache[name]


static func image(name: String) -> Image:
	var img: Image
	match name:
		"tree": img = _tree()
		"moon": img = _moon()
		"crypt0", "crypt1": img = _crypt(name == "crypt1")
		"pylon": img = _pylon()
		"boat": img = _boat()
		"calavera": img = _calavera()
		"reaper": img = _reaper()
		"scythe": img = _scythe()
		"blade": img = _blade()
		"post": img = _post()
		"lance": img = _lance()
		"wyrm0", "wyrm1", "wyrm2": img = _wyrm(int(name.right(1)))
		"pile": img = _pile()
		"vertebra": img = _vertebra()
		"ribs_open", "ribs_shut": img = _ribs(name == "ribs_shut")
		"wyrm_head": img = _wyrm_head()
		"lantern": img = _lantern()
		"heart": img = _heart()
		"wheat", "stubble": img = _wheat(name == "stubble")
		"deed0", "deed1", "deed2": img = _deed(int(name.right(1)))
		"seal": img = _seal()
		"crest": img = _crest()
		_: img = _rows(ROWS[name])
	return _outline(img)


static func _c(ch: String) -> Color:
	return Color(str(PAL[ch]))


static func _new(w: int, h: int) -> Image:
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	return img


static func _rows(rows: Array) -> Image:
	var img := _new(str(rows[0]).length(), rows.size())
	for y in range(rows.size()):
		for x in range(str(rows[y]).length()):
			if str(rows[y])[x] != ".":
				img.set_pixel(x, y, _c(str(rows[y])[x]))
	return img


## Contour sombre d'un pixel tout autour (l'image grandit d'autant).
static func _outline(src: Image) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var img := _new(w + 2, h + 2)
	for y in range(h + 2):
		for x in range(w + 2):
			var a := 0.0
			for d: Vector2i in [Vector2i(0, 0), Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(x - 1, y - 1) + d
				if q.x >= 0 and q.y >= 0 and q.x < w and q.y < h and src.get_pixelv(q).a > 0.5:
					if d == Vector2i.ZERO:
						img.set_pixel(x, y, src.get_pixelv(q))
						a = 2.0
						break
					a = 1.0
			if a == 1.0:
				img.set_pixel(x, y, INK)
	return img


static func _rect(img: Image, x: int, y: int, w: int, h: int, ch: String) -> void:
	img.fill_rect(Rect2i(x, y, w, h), _c(ch))


static func _dot(img: Image, x: int, y: int, ch: String) -> void:
	if x >= 0 and y >= 0 and x < img.get_width() and y < img.get_height():
		img.set_pixel(x, y, _c(ch))


## Arbre mort, noueux, aux branches griffues.
static func _tree() -> Image:
	var img := _new(43, 46)
	var rng := RandomNumberGenerator.new()
	rng.seed = 23
	_branch(img, rng, Vector2(21.0, 45.0), -PI * 0.5 + 0.08, 13.0, 5.0)
	for i in range(3):
		_rect(img, 15 + i * 5, 43 + i % 2, 5, 3 - i % 2, "w")
	return img


static func _branch(img: Image, rng: RandomNumberGenerator, p: Vector2, a: float, len: float, wide: float) -> void:
	var n := int(len * 1.6)
	for i in range(n):
		a += rng.randf_range(-0.12, 0.12)
		p += Vector2.from_angle(a) * 0.65
		var w := maxf(1.0, wide * (1.0 - 0.35 * float(i) / float(n)))
		for x in range(int(ceil(w))):
			_dot(img, int(p.x - w * 0.5) + x, int(p.y), "W" if x > int(w * 0.5) or w < 1.6 else "w")
	if len < 3.6:
		return
	var k := 3 if wide > 3.0 else 2
	for i in range(k):
		var turn := lerpf(-0.95, 0.95, float(i) / float(k - 1)) + rng.randf_range(-0.2, 0.2)
		_branch(img, rng, p, clampf(a + turn, -PI + 0.15, -0.15), len * rng.randf_range(0.62, 0.78), wide * 0.6)


## Pleine lune : elle passe derrière l'arbre mort.
static func _moon() -> Image:
	var img := _new(45, 45)
	for y in range(45):
		for x in range(45):
			var p := Vector2(float(x) - 22.0, float(y) - 22.0)
			if p.length() > 22.3:
				continue
			var ch := "R" if (p - Vector2(-3.0, -3.0)).length() < 18.0 else "V"
			for c: Vector3 in [Vector3(-8, -7, 4.6), Vector3(7, -10, 2.8), Vector3(9, 4, 5.2), Vector3(-5, 9, 3.4), Vector3(-14, 3, 2.4), Vector3(3, 15, 2.2)]:
				var d := (p - Vector2(c.x, c.y)).length()
				if d < c.z:
					ch = "V" if d < c.z - 1.0 or p.x < c.x else "U"
			img.set_pixel(x, y, _c(ch))
	return img


## Mausolée : fronton au crâne, colonnes, porte close (0) ou ouverte sur une lumière violette (1).
static func _crypt(open: bool) -> Image:
	var img := _new(53, 47)
	_rect(img, 0, 44, 53, 3, "T")
	_rect(img, 0, 44, 53, 1, "U")
	_rect(img, 3, 41, 47, 3, "U")
	_rect(img, 3, 41, 47, 1, "V")
	_rect(img, 6, 20, 41, 21, "S")
	for x in [7, 14, 34, 41]:
		_rect(img, x, 19, 5, 22, "U")
		_rect(img, x, 19, 1, 22, "V")
		_rect(img, x + 4, 19, 1, 22, "T")
		_rect(img, x + 2, 22, 1, 17, "T")
		_rect(img, x - 1, 39, 7, 2, "V")
		_rect(img, x - 1, 18, 7, 2, "V")
	_rect(img, 4, 14, 45, 4, "T")
	_rect(img, 4, 14, 45, 1, "V")
	for x in range(6, 48, 4):
		_rect(img, x, 16, 2, 1, "Q" if open else "P")
	for y in range(3, 14):
		var hw := (y - 2) * 2 + 1
		_rect(img, 26 - hw, y, hw * 2 + 1, 1, "T")
		_rect(img, 26 - hw, y, 2, 1, "V")
		_rect(img, 25 + hw, y, 2, 1, "U")
	# Crâne du fronton, pointe.
	for i in range(7):
		for j in range(7):
			if str(ROWS["skullmark"][i])[j] != ".":
				_dot(img, 23 + j, 6 + i, str(ROWS["skullmark"][i])[j])
	_rect(img, 26, 0, 1, 3, "y")
	_rect(img, 25, 1, 3, 1, "y")
	# Porte en arc.
	for y in range(21, 41):
		for x in range(20, 33):
			var d := Vector2(float(x) - 26.0, minf(0.0, float(y) - 27.0)).length()
			if d > 6.4:
				continue
			var ch := "n"
			if d > 5.4:
				ch = "y"
			elif open:
				var g := absf(float(x) - 26.0) * 0.9 + (float(40 - y)) * 0.18
				ch = "R" if g < 2.2 else ("Q" if g < 4.4 else "P")
			elif x == 26:
				ch = "S"
			elif (y - 24) % 5 == 0:
				ch = "M"
			img.set_pixel(x, y, _c(ch))
	return img


## Obélisque gravé d'or.
static func _pylon() -> Image:
	var img := _new(13, 36)
	for y in range(36):
		var hw := 0 if y == 0 else (y if y < 3 else 3 + int(float(y) / 14.0))
		if y > 31:
			hw = 6
		_rect(img, 6 - hw, y, hw * 2 + 1, 1, "T")
		_rect(img, 6 - hw, y, maxi(1, hw / 2), 1, "S")
		_rect(img, 6 + hw - 1 if hw > 0 else 6, y, 1, 1, "V")
	for y in range(6, 30, 4):
		_rect(img, 5, y, 3, 1, "y")
		_rect(img, 6, y + 1, 1, 1, "o")
	return img


## La barque des morts et son passeur, lanterne à la proue.
static func _boat() -> Image:
	var img := _new(47, 44)
	for x in range(47):
		var k := (float(x) - 23.0) / 23.0
		var top := 34.0 - 9.0 * pow(absf(k), 3.0)
		var bot := 42.0 - 11.0 * pow(absf(k), 2.4)
		for y in range(int(top), int(bot) + 1):
			_dot(img, x, y, "V" if y == int(top) else ("W" if (y - int(top)) % 3 != 0 else "w"))
	# Proue : crâne et lanterne.
	for i in range(7):
		for j in range(7):
			if str(ROWS["skullmark"][i])[j] != ".":
				_dot(img, 40 + j, 18 + i, str(ROWS["skullmark"][i])[j])
	_rect(img, 38, 14, 1, 12, "W")
	_rect(img, 34, 14, 5, 1, "W")
	_rect(img, 32, 16, 4, 5, "t")
	_rect(img, 33, 17, 2, 3, "R")
	_rect(img, 33, 15, 2, 1, "M")
	# Passeur : robe, capuche, deux yeux.
	for y in range(4, 36):
		var hw := 3.0 + float(y - 4) * 0.55 if y < 12 else 6.0 + float(y - 12) * 0.12
		for x in range(int(18.0 - hw), int(18.0 + hw) + 1):
			_dot(img, x, y, "P" if float(x) > 18.0 + hw * 0.45 else ("k" if (x + y / 5) % 5 == 0 else "S"))
	for y in range(7, 13):
		for x in range(17, 23):
			if Vector2(float(x) - 19.6, (float(y) - 9.6) * 0.9).length() < 3.0:
				_dot(img, x, y, "n")
	_dot(img, 19, 9, "t")
	_dot(img, 21, 9, "t")
	# Perche et main d'os.
	for y in range(0, 44):
		_dot(img, 28 - y / 12, y, "W")
	_rect(img, 24, 19, 4, 2, "b")
	return img


## Crâne en sucre du Jour des morts.
static func _calavera() -> Image:
	var img := _new(41, 42)
	for y in range(42):
		for x in range(41):
			var dx := absf(float(x) - 20.0)
			var fy := float(y)
			var skull := Vector2(dx / 20.3, (fy - 15.0) / 15.4).length() < 1.0
			var cheek := fy >= 15.0 and fy < 31.0 and dx < 18.0 - (fy - 15.0) * 0.45
			var jaw := fy >= 29.0 and fy < 42.0 and dx < 12.5 - maxf(0.0, fy - 37.0) * 1.4
			if not (skull or cheek or jaw):
				continue
			var ch := "b"
			if float(x) - 20.0 < -13.0 or fy > 36.0:
				ch = "B"
			# Orbites : une fleur, un puits, une braise.
			var e := Vector2(dx - 9.0, fy - 19.0)
			var el := e.length()
			var petal := 6.4 + 1.1 * cos(e.angle() * 8.0)
			if el < 1.6:
				ch = "y"
			elif el < 4.2:
				ch = "n"
			elif el < petal:
				ch = "p" if int((e.angle() + PI) / TAU * 8.0) % 2 == 0 else "o"
			# Nez en cœur renversé.
			elif Vector2(dx - 1.6, (fy - 28.0) * 0.8).length() < 1.9 and fy < 30.0:
				ch = "n"
			# Sourire cousu.
			elif absf(fy - 34.5) < 0.6 and dx < 13.0:
				ch = "n"
			elif absf(fy - 34.5) < 3.2 and dx < 12.0 and int(dx) % 3 == 1:
				ch = "k"
			# Front : fleur, volutes, points.
			elif Vector2(dx, fy - 6.5).length() < 1.7:
				ch = "y"
			elif Vector2(dx, fy - 6.5).length() < 4.0 + 0.8 * cos(Vector2(dx, fy - 6.5).angle() * 6.0):
				ch = "t"
			elif absf(Vector2(dx - 9.5, fy - 7.5).length() - 2.8) < 0.55:
				ch = "Q"
			elif Vector2(dx - 16.0, fy - 27.5).length() < 1.4:
				ch = "r"
			elif Vector2(dx - 13.5, fy - 29.0).length() < 1.1:
				ch = "t"
			elif int(dx) == 0 and fy > 11.0 and fy < 16.0:
				ch = "p"
			img.set_pixel(x, y, _c(ch))
	return img


## La Faucheuse, à mi-corps, en lambeaux.
static func _reaper() -> Image:
	var img := _new(47, 50)
	var rng := RandomNumberGenerator.new()
	rng.seed = 5
	for x in range(47):
		var frag := rng.randi_range(0, 11)
		for y in range(50 - frag):
			var fy := float(y)
			var hw := 4.0 + sqrt(maxf(0.0, fy)) * 2.1 if y < 15 else minf(22.0, 12.0 + (fy - 15.0) * 1.1 if y < 23 else 20.8 + (fy - 23.0) * 0.08)
			var dx := float(x) - 23.0
			if absf(dx) > hw:
				continue
			var ch := "S"
			if dx > hw - 2.0:
				ch = "Q"
			elif dx > hw * 0.55:
				ch = "P"
			elif int(absf(dx) * 0.9 + fy * 0.12) % 5 == 0:
				ch = "k"
			# Visage dans la capuche.
			var f := Vector2(dx, (fy - 11.0) * 0.8)
			if f.length() < 6.6:
				ch = "n"
				if Vector2(dx, (fy - 11.0) * 0.86).length() < 4.7 and fy < 16.0:
					ch = "b" if dx < 2.0 else "B"
					if Vector2(absf(dx) - 2.0, fy - 11.0).length() < 1.6:
						ch = "r" if fy > 10.0 and absf(dx) > 1.0 and absf(dx) < 3.0 else "n"
					elif absf(dx) < 1.0 and fy > 12.0 and fy < 14.0:
						ch = "n"
					elif fy > 14.0 and int(absf(dx)) % 2 == 1:
						ch = "n"
			img.set_pixel(x, y, _c(ch))
	return img


## Faux tenue par le bout gauche du manche (pivot en bas à gauche).
static func _scythe() -> Image:
	var img := _new(66, 40)
	for x in range(0, 60):
		var y := 32 - int(3.0 * sin(float(x) / 60.0 * PI))
		_rect(img, x, y, 1, 3, "W")
		_dot(img, x, y, "B")
	_rect(img, 55, 26, 5, 9, "M")
	for y in range(40):
		for x in range(66):
			var p := Vector2(float(x), float(y))
			var out := (p - Vector2(38.0, 30.0)).length()
			var ins := (p - Vector2(34.0, 38.0)).length()
			if out < 28.5 and ins > 28.0 and y < 30 and x > 8:
				img.set_pixel(x, y, _c("R" if ins < 29.4 else ("m" if out < 26.5 else "M")))
	return img


## Couperet : tranchant en biais, arête claire, œil au centre.
static func _blade() -> Image:
	var img := _new(71, 40)
	for x in range(71):
		var edge := 25.0 + 14.0 * float(x) / 70.0
		for y in range(int(edge) + 1):
			var ch := "M"
			if y < 5:
				ch = "w" if (x / 6) % 2 == 0 else "W"
			elif float(y) > edge - 2.0:
				ch = "R"
			elif float(y) > edge - 6.0:
				ch = "m"
			elif (x + y) % 23 < 3:
				ch = "m"
			img.set_pixel(x, y, _c(ch))
	for i in range(7):
		for j in range(7):
			var s := str(ROWS["skullmark"][i])[j]
			if s != ".":
				_rect(img, 28 + j * 2, 8 + i * 2, 2, 2, "r" if s == "Q" else s)
	return img


## Montant de l'échafaud.
static func _post() -> Image:
	var img := _new(9, 88)
	_rect(img, 0, 0, 9, 88, "w")
	_rect(img, 5, 0, 3, 88, "W")
	_rect(img, 3, 0, 1, 88, "n")
	for y in range(4, 88, 14):
		_rect(img, 0, y, 9, 2, "M")
		_rect(img, 6, y, 2, 1, "m")
	return img


# ---------------------------------------------------------------- lot 3 : os, âmes, sang

static func _seg(img: Image, a: Vector2, b: Vector2, wide: float, ch: String) -> void:
	var n := maxi(1, int(a.distance_to(b) * 1.5))
	for i in range(n + 1):
		var p := a.lerp(b, float(i) / float(n))
		for y in range(int(floor(-wide * 0.5 + 0.5)), int(ceil(wide * 0.5 + 0.5))):
			for x in range(int(floor(-wide * 0.5 + 0.5)), int(ceil(wide * 0.5 + 0.5))):
				_dot(img, int(p.x) + x, int(p.y) + y, ch)


static func _tri(img: Image, a: Vector2, b: Vector2, c: Vector2, ch: String) -> void:
	var box := Rect2(a, Vector2.ZERO).expand(b).expand(c)
	for y in range(int(box.position.y), int(box.end.y) + 1):
		for x in range(int(box.position.x), int(box.end.x) + 1):
			if Geometry2D.is_point_in_polygon(Vector2(float(x) + 0.5, float(y) + 0.5), PackedVector2Array([a, b, c])):
				_dot(img, x, y, ch)


static func _stamp(img: Image, name: String, ox: int, oy: int, dark: bool = false) -> void:
	var rows: Array = ROWS[name]
	for y in range(rows.size()):
		for x in range(str(rows[y]).length()):
			var ch := str(rows[y])[x]
			if ch != ".":
				_dot(img, ox + x, oy + y, {"b": "B", "B": "T", "Q": "n"}.get(ch, ch) if dark else ch)


## Lance d'os, pointe en bas : hampe de vertèbres, garde de côtes, fanion déchiré.
static func _lance() -> Image:
	var img := _new(17, 70)
	for y in range(0, 46):
		var w := 2 if y % 5 != 0 else 4
		_rect(img, 8 - w / 2, y, w + 1, 1, "b")
		_dot(img, 8 + w / 2, y, "B")
	for i in range(4):
		_seg(img, Vector2(8, 40 + i * 2), Vector2(2 + i, 34 + i * 3), 1.0, "b")
		_seg(img, Vector2(8, 40 + i * 2), Vector2(14 - i, 34 + i * 3), 1.0, "B")
	for y in range(44, 70):
		var hw := maxi(0, int((70.0 - float(y)) * 0.2))
		_rect(img, 8 - hw, y, hw * 2 + 1, 1, "b")
		_dot(img, 8 - hw, y, "R")
		_dot(img, 8 + hw, y, "B")
	for y in range(5, 22):
		for x in range(0, 6 - (y % 4)):
			_dot(img, 9 + x + (1 if y > 12 else 0), y, "E" if (x + y) % 4 == 0 else "r")
	return img


## Dragon d'os en vol, de profil : ailes hautes, à plat, basses.
static func _wyrm(k: int) -> Image:
	var img := _new(94, 62)
	var up: float = [-24.0, -6.0, 20.0][k]
	var far := Vector2(50, 30)
	for side in range(2):
		# Aile du fond, sombre, puis aile proche : doigts d'os et voile en lambeaux.
		var o := Vector2(5.0, -2.0) if side == 0 else Vector2.ZERO
		var wrist := far + o + Vector2(-10.0, up * 0.62)
		var tips := [Vector2(-40.0, up * 0.35 + 4.0), Vector2(-33.0, up * 0.85), Vector2(-20.0, up * 1.12), Vector2(-4.0, up * 1.18)]
		if side == 0:
			tips = tips.map(func(v: Vector2) -> Vector2: return v + Vector2(9.0, -2.0))
		for i in range(3):
			_tri(img, wrist, far + tips[i], far + tips[i + 1], "k" if side == 0 else ("S" if i % 2 == 0 else "P"))
		_tri(img, wrist, far + tips[0], far + Vector2(-8.0, 2.0), "k" if side == 0 else "S")
		if side == 1:
			_body(img)
		for v: Vector2 in tips:
			_seg(img, wrist, far + v, 1.0, "B" if side == 0 else "b")
		_seg(img, far + o, wrist, 2.0, "B" if side == 0 else "b")
	return img


static func _body(img: Image) -> void:
	var line := [Vector2(2, 38), Vector2(12, 34), Vector2(26, 33), Vector2(40, 31), Vector2(54, 30), Vector2(64, 26), Vector2(71, 20), Vector2(77, 17)]
	for i in range(9):
		# Cage thoracique.
		var x := 34.0 + float(i) * 2.6
		_seg(img, Vector2(x, 31), Vector2(x - 2.0, 38.0 + 3.0 * sin(float(i) / 8.0 * PI)), 1.0, "b" if i % 2 == 0 else "B")
	for i in range(line.size() - 1):
		_seg(img, line[i], line[i + 1], 1.0 if i == 0 else 2.0, "b")
		var m: Vector2 = (line[i] as Vector2).lerp(line[i + 1], 0.5)
		_seg(img, m, m + Vector2(-1.0, -3.0), 1.0, "b")
	_seg(img, Vector2(40, 34), Vector2(36, 42), 1.0, "b")
	_seg(img, Vector2(36, 42), Vector2(40, 45), 1.0, "b")
	# Tête : crâne allongé, corne, mâchoire ouverte, œil violet.
	_tri(img, Vector2(74, 11), Vector2(93, 19), Vector2(75, 21), "b")
	_tri(img, Vector2(75, 21), Vector2(89, 26), Vector2(75, 25), "B")
	_seg(img, Vector2(76, 13), Vector2(67, 6), 1.0, "b")
	_seg(img, Vector2(78, 13), Vector2(72, 4), 1.0, "B")
	_rect(img, 79, 15, 3, 2, "n")
	_dot(img, 80, 15, "Q")
	_dot(img, 81, 15, "R")
	for i in range(4):
		_dot(img, 82 + i * 3, 21, "R")


## Montagne d'os et de crânes.
static func _pile() -> Image:
	var img := _new(110, 62)
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	for y in range(0, 62):
		var hw := int(52.0 * pow(float(y) / 61.0, 0.72))
		_rect(img, 55 - hw, y, hw * 2, 1, "S" if y % 3 != 0 else "k")
	for row in range(13):
		var y := 3 + row * 4
		var hw := 52.0 * pow(float(y + 4) / 61.0, 0.72) - 3.0
		var n := maxi(1, int(hw / 3.1))
		for i in range(n):
			var x := 55.0 + lerpf(-hw, hw, (float(i) + 0.5) / float(n)) + rng.randf_range(-1.5, 1.5)
			var dark := x > 55.0 + hw * 0.35 or rng.randf() < 0.18
			if rng.randf() < 0.55:
				_stamp(img, "skullmark", int(x) - 3, y - 2 + rng.randi_range(-1, 1), dark)
			else:
				var a := rng.randf_range(-0.8, 0.8)
				var d := Vector2.from_angle(a) * 5.0
				_seg(img, Vector2(x, float(y)) - d, Vector2(x, float(y)) + d, 1.0, "B" if dark else "b")
				for e: Vector2 in [Vector2(x, float(y)) - d, Vector2(x, float(y)) + d]:
					_rect(img, int(e.x) - 1, int(e.y) - 1, 2, 3, "B" if dark else "b")
	return img


## Vertèbre géante : corps, apophyses, canal.
static func _vertebra() -> Image:
	var img := _new(31, 21)
	_tri(img, Vector2(15.5, 0), Vector2(19, 11), Vector2(12, 11), "b")
	_tri(img, Vector2(0, 7), Vector2(13, 9), Vector2(12, 15), "b")
	_tri(img, Vector2(31, 7), Vector2(18, 9), Vector2(19, 15), "B")
	for y in range(8, 21):
		for x in range(8, 23):
			var d := Vector2(float(x) - 15.0, (float(y) - 14.0) * 1.1).length()
			if d < 7.4:
				img.set_pixel(x, y, _c("n" if d < 2.2 else ("R" if d > 5.8 and x < 13 else ("B" if x > 18 or y > 18 else "b"))))
	return img


## Paire de côtes : ouvertes comme des griffes, ou refermées en cage.
static func _ribs(shut: bool) -> Image:
	var img := _new(61, 42)
	for sd: float in [-1.0, 1.0]:
		var last := Vector2(30.5 + sd * 4.0, 41.0)
		for i in range(1, 25):
			var k := float(i) / 24.0
			var x := 25.0 * sin(k * PI * (0.86 if shut else 0.55)) + 4.0 * (1.0 - k)
			var p := Vector2(30.5 + sd * x, 41.0 - 40.0 * pow(k, 0.8 if shut else 1.0))
			_seg(img, last, p, 3.0 - 2.2 * k, "b" if sd < 0.0 else "B")
			if i % 2 == 0 and k < 0.8:
				_dot(img, int(p.x - 1.0), int(p.y), "R" if sd < 0.0 else "b")
			last = p
	return img


## Crâne de dragon, de face.
static func _wyrm_head() -> Image:
	var img := _new(51, 50)
	for sd: float in [-1.0, 1.0]:
		var c := "b" if sd < 0.0 else "B"
		_seg(img, Vector2(25.5 + sd * 11.0, 15), Vector2(25.5 + sd * 20.0, 7), 4.0, c)
		_seg(img, Vector2(25.5 + sd * 20.0, 7), Vector2(25.5 + sd * 22.0, 0), 2.0, c)
		_seg(img, Vector2(25.5 + sd * 13.0, 21), Vector2(25.5 + sd * 23.0, 20), 2.0, c)
	for y in range(8, 50):
		for x in range(51):
			var dx := absf(float(x) - 25.0)
			var fy := float(y)
			var hw := 13.0 * sqrt(clampf((fy - 7.0) / 8.0, 0.0, 1.0)) if fy < 20.0 else lerpf(13.0, 7.5, clampf((fy - 20.0) / 13.0, 0.0, 1.0))
			if fy > 40.0:
				hw = 6.5 - (fy - 40.0) * 0.3
			if dx > hw or (fy > 35.0 and fy < 40.0 and dx < 7.5 and int(dx) % 3 != 0):
				if fy > 35.0 and fy < 40.0 and dx < 7.5:
					img.set_pixel(x, y, _c("n"))
				continue
			var ch := "B" if float(x) > 25.0 + hw * 0.45 else "b"
			var e := Vector2(dx - 6.5, (fy - 20.0) - (dx - 6.5) * -0.45)
			if e.length() < 3.9:
				ch = "R" if e.length() < 1.0 else ("Q" if e.length() < 2.1 else "n")
			elif Vector2(dx - 2.4, fy - 31.0).length() < 1.5:
				ch = "n"
			elif dx < 0.9 and fy < 28.0:
				ch = "R"
			img.set_pixel(x, y, _c(ch))
	return img


## Lanterne des âmes : cage de fer, anneau, flamme captive.
static func _lantern() -> Image:
	var img := _new(33, 52)
	for i in range(16):
		var a := TAU * float(i) / 16.0
		_rect(img, int(16.0 + cos(a) * 4.0), int(4.0 + sin(a) * 4.0), 1, 1, "m")
	_tri(img, Vector2(16.5, 7), Vector2(30, 17), Vector2(3, 17), "M")
	_tri(img, Vector2(16.5, 7), Vector2(16, 17), Vector2(3, 17), "m")
	_rect(img, 2, 16, 29, 2, "S")
	for y in range(18, 44):
		for x in range(5, 28):
			var p := Vector2(float(x) - 16.0, float(y) - 34.0)
			var fl := p.length() / (8.5 + minf(0.0, p.y) * 0.32) if p.y > -16.0 else 9.0
			var ch := "P"
			if fl < 0.45:
				ch = "R"
			elif fl < 0.85:
				ch = "t"
			elif fl < 1.15:
				ch = "Q"
			img.set_pixel(x, y, _c(ch))
	_stamp(img, "skullmark", 13, 32)
	for x in [4, 11, 21, 28]:
		_rect(img, x, 18, 1, 26, "m")
		_rect(img, x + 1, 18, 1, 26, "S")
	_rect(img, 4, 30, 25, 1, "M")
	_rect(img, 2, 44, 29, 3, "M")
	_rect(img, 2, 44, 29, 1, "m")
	_tri(img, Vector2(6, 47), Vector2(27, 47), Vector2(16.5, 52), "S")
	return img


## Cœur arraché, artères et reflets.
static func _heart() -> Image:
	var img := _new(43, 48)
	_seg(img, Vector2(19, 14), Vector2(17, 1), 5.0, "r")
	_seg(img, Vector2(17, 1), Vector2(17, 4), 5.0, "E")
	_seg(img, Vector2(25, 13), Vector2(31, 3), 4.0, "E")
	_seg(img, Vector2(31, 15), Vector2(40, 11), 3.0, "r")
	_seg(img, Vector2(10, 15), Vector2(4, 8), 3.0, "E")
	for y in range(9, 48):
		for x in range(43):
			var p := Vector2(float(x) - 21.0, float(y) - 22.0)
			var q := Vector2(p.x + maxf(0.0, p.y) * 0.16, p.y)
			var hw := 17.5 * sqrt(clampf(1.0 - pow(minf(0.0, q.y) / 13.0, 2.0), 0.0, 1.0)) if q.y < 0.0 else 17.5 * pow(clampf(1.0 - q.y / 26.0, 0.0, 1.0), 0.62)
			if absf(q.x) > hw or (q.y < -9.0 and absf(q.x) < 2.5):
				continue
			var ch := "r"
			if q.x > hw * 0.5 or q.y > 17.0:
				ch = "E"
			elif Vector2(q.x + 8.0, q.y + 5.0).length() < 3.4:
				ch = "R"
			elif Vector2(q.x + 7.0, q.y + 4.0).length() < 5.6:
				ch = "p"
			elif absf(q.x - 3.0 - 3.0 * sin(q.y * 0.35)) < 0.8 or (absf(q.y - 4.0 - q.x * 0.5) < 0.7 and q.x > 2.0) or (absf(q.y - 9.0 + q.x * 0.6) < 0.7 and q.x < 2.0):
				ch = "s"
			img.set_pixel(x, y, _c(ch))
	return img


## Blé des âmes : épis à têtes de mort ; ou chaume coupé.
static func _wheat(cut: bool) -> Image:
	var img := _new(49, 30)
	var rng := RandomNumberGenerator.new()
	rng.seed = 12
	for i in range(13):
		var x := 2.0 + float(i) * 3.7 + rng.randf_range(-0.8, 0.8)
		var top := 23.0 if cut else rng.randf_range(4.0, 11.0)
		var lean := rng.randf_range(-3.0, 3.0) * (0.2 if cut else 1.0)
		_seg(img, Vector2(x, 29), Vector2(x + lean, top), 1.0, "Q" if i % 3 == 0 else "P")
		if cut:
			_dot(img, int(x + lean), int(top), "R")
			continue
		for j in range(5):
			_dot(img, int(x + lean) - 1, int(top) + j * 2, "y")
			_dot(img, int(x + lean) + 1, int(top) + j * 2 + 1, "o")
			_dot(img, int(x + lean), int(top) + j * 2, "R")
		_dot(img, int(x + lean), int(top) - 2, "y")
	return img


## Le pacte : parchemin roulé en haut et en bas ; 0 vierge de signature, 1 en cours, 2 signé de sang.
static func _deed(k: int) -> Image:
	var img := _new(53, 62)
	_rect(img, 5, 4, 43, 54, "b")
	_rect(img, 44, 4, 4, 54, "B")
	for y in range(4, 58):
		if (y * 7) % 11 < 2:
			_dot(img, 5, y, "B")
	for y in [1, 57]:
		_rect(img, 1, y, 51, 4, "B")
		_rect(img, 1, y, 51, 1, "b")
		_rect(img, 0, y, 2, 4, "W")
		_rect(img, 51, y, 2, 4, "W")
	_stamp(img, "skullmark", 23, 8)
	for row in range(8):
		var x := 10
		while x < 42:
			var w := 2 + (row * 5 + x * 3) % 5
			_rect(img, x, 19 + row * 3, mini(w, 43 - x), 1, "w")
			x += w + 2
	_rect(img, 10, 53, 20, 1, "B")
	if k > 0:
		var last := Vector2(11, 50)
		for i in range(1, 25 if k == 2 else 12):
			var p := Vector2(11.0 + float(i) * 0.85, 49.0 + 3.6 * sin(float(i) * 0.95) * (1.0 - float(i) * 0.02))
			_seg(img, last, p, 1.0, "r")
			last = p
	return img


## Sceau de cire à tête de mort.
static func _seal() -> Image:
	var img := _new(21, 21)
	for y in range(21):
		for x in range(21):
			var p := Vector2(float(x) - 10.0, float(y) - 10.0)
			if p.length() < 9.2 + 0.9 * sin(p.angle() * 7.0):
				img.set_pixel(x, y, _c("E" if p.x + p.y > 6.0 else ("r" if p.length() < 7.0 or p.x + p.y > -4.0 else "p")))
	_stamp(img, "skullmark", 7, 7)
	return img


## Écu de sang cristallisé, hérissé d'épines.
static func _crest() -> Image:
	var img := _new(59, 64)
	for i in range(9):
		var a := PI + PI * float(i) / 8.0
		var c := Vector2(29.5, 28.0)
		var d := Vector2.from_angle(a if i % 8 != 0 else a + (-0.35 if i == 0 else 0.35))
		_tri(img, c + d * 30.0, c + d.rotated(0.17) * 19.0, c + d.rotated(-0.17) * 19.0, "p" if i < 4 else "E")
	for sd: float in [-1.0, 1.0]:
		_tri(img, Vector2(29.5 + sd * 29.0, 42), Vector2(29.5 + sd * 16.0, 34), Vector2(29.5 + sd * 13.0, 44), "r" if sd < 0.0 else "E")
	for y in range(8, 64):
		for x in range(59):
			var dx := float(x) - 29.0
			var fy := float(y)
			var hw := 21.0 if fy < 34.0 else 21.0 * sqrt(clampf(1.0 - pow((fy - 34.0) / 29.0, 2.0), 0.0, 1.0))
			if absf(dx) > hw or fy < 10.0 + 2.5 * absf(sin(dx * 0.15)):
				continue
			var ch := "r"
			if absf(dx) > hw - 2.5 or fy < 14.0:
				ch = "R" if dx < 0.0 else "p"
			elif dx > 0.0 and (fy - 14.0) * 0.6 > 20.0 - dx:
				ch = "E"
			elif dx < 0.0 and -dx + (fy - 14.0) * 0.5 < 12.0:
				ch = "p"
			elif absf(dx) < 1.0:
				ch = "s"
			img.set_pixel(x, y, _c(ch))
	for i in range(7):
		for j in range(7):
			var s := str(ROWS["skullmark"][i])[j]
			if s != ".":
				_rect(img, 19 + j * 3, 22 + i * 3, 3, 3, "R" if s == "Q" else s)
	return img
