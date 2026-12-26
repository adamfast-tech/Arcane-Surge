class_name NecroArt
extends RefCounted
## Images des grands sorts du Nécromancien (NecroSig) : petites images écrites en lignes, grandes images dessinées
## par le code, puis détourées. Gardées en mémoire après la première demande.

const INK := Color("0e0a16")
const PAL := {"S": "3a3550", "T": "5c5678", "U": "8a84a8", "V": "bcb6d6", "P": "5a24b0", "Q": "b070ff", "R": "ecd8ff", "b": "ece2c8", "B": "a89c80",
	"w": "3a2a2a", "W": "5e4438", "y": "ffd060", "o": "ff9a2a", "r": "c8323a", "E": "6a0f20", "s": "7a1a34", "p": "ff5aa8", "t": "46e0cc", "f": "b86478", "F": "eab0b4", "g": "3cd07c", "G": "d4ffd8", "v": "17604a", "a": "b4e03c", "A": "f0ffa8", "j": "6c9a2c", "J": "2e4a1c", "h": "8a7264", "H": "c8b098", "m": "d4dcea", "M": "7a8298", "n": "050308", "k": "0e0a16",
	"1": "fff6d0", "2": "ff6a1e", "3": "b02a1a", "4": "3a1414", "5": "f4fdff", "6": "bfeaff", "7": "6cc0f0", "8": "2f74c0", "9": "173a78", "0": "0c1c3c"} ## chiffres : feu (1 à 4), glace (5 à 0)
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
	"farrow": ["...g.....", ".g.G..g..", ".gGG.gg..", "..gGgGg..", ".gGGGGg..", "..gGRGg..", "...gRg...", "...bRb...", "..bbRbb..", "....R....", "...bRb...", "..bbRbb..", "....R....", "....b....", "....b....", "....b....", "....B....", "....b....", "....b....", "....B....", "....b....", "...gGg...",
		"..gGRGg..", "..gGRGg..", "...GRG...", "...gRg...", "....G....", "....g...."],
	"hook": ["...bb....", "..b..B...", "...bB....", "...bB....", "...bB....", "...bB....", "...bB....", "...bB...b", "...bB..bb", "b..bB...B", "bb.bB...B", ".b.bBB.BB", ".bbbbBBB.", "..bbBBB.."],
	"censer": ["....MyM....", "....yyy....", "...yyyoo...", "..yynynoo..", ".yyyyyyyoo.", ".oaoaoaoao.", "yyyyyyyyooo", ".yyanyanoo.", ".yyAayAaoo.", ".yyaayaaoo.", "..yyyyooo..", "...yyooo...", "....yoo....", "...yyooo..."],
	"rat0": ["...........h....", ".....hhhh.hhh...", "...hhHHhhhhhhh..", "..hhHhhhhhhhrhh.", ".hhhhhhhhhhhhhhF", "Fhhhhhhhhhhh.b..", "F..kk...kk......", ".F.k.....k......"],
	"rat1": ["...........h....", ".....hhhh.hhh...", "...hhHHhhhhhhh..", "..hhHhhhhhhhrhh.", ".hhhhhhhhhhhhhhF", ".hhhhhhhhhhh.b..", "F..k.k.k.k......", "FF.....k........"],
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
		"coffin_shut", "coffin_open", "coffin_lid": img = _coffin(name.trim_prefix("coffin_"))
		"bow0", "bow1": img = _bow(name == "bow1")
		"mound": img = _mound()
		"bell": img = _bell()
		"sword": img = _sword()
		"hand0", "hand1", "hand2": img = _hand(int(name.right(1)))
		"cocoon0", "cocoon1", "cocoon2": img = _cocoon(int(name.right(1)))
		"glass0", "glass1", "glass2", "glass3": img = _glass(float(name.right(1)) / 3.0)
		"bead": img = _bead()
		"wail0", "wail1", "wail2": img = _wail(int(name.right(1)))
		"jelly0", "jelly1": img = _jelly(name == "jelly1")
		"doctor": img = _doctor()
		"locust0", "locust1": img = _locust(name == "locust1")
		"virus0", "virus1", "virus2": img = _virus(14.0, 12, float(name.right(1)) / 3.0)
		"germ0", "germ1": img = _virus(5.0, 8, 0.5 * float(name.right(1)))
		_:
			img = NecroArt2.draw(name)
			if img == null:
				img = MageArt.draw(name)
			if img == null:
				img = MageArt2.draw(name)
			if img == null:
				img = MageArt3.draw(name)
			if img == null:
				img = MageArt4.draw(name)
			if img == null:
				img = _rows(ROWS[name])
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


# ---------------------------------------------------------------- lot 4 : invocations

## Cercueil debout : fermé, ouvert, ou le couvercle seul.
static func _coffin(kind: String) -> Image:
	var img := _new(29, 46)
	for y in range(46):
		var hw := lerpf(7.0, 13.0, float(y) / 12.0) if y < 12 else lerpf(13.0, 7.0, float(y - 12) / 33.0)
		for x in range(29):
			var dx := float(x) - 14.0
			if absf(dx) > hw:
				continue
			var rim := absf(dx) > hw - 2.0 or y < 2 or y > 43
			var ch := "W" if (x + y / 9) % 5 != 0 else "w"
			if rim:
				ch = "o" if dx > 0.0 else "y"
			elif kind == "open":
				ch = "k" if absf(dx) < hw - 5.0 and y > 5 and y < 40 else ("s" if (x + y) % 6 != 0 else "E")
				if absf(dx) < hw - 7.0 and y > 9 and y < 37:
					ch = "P" if (y + x * 3) % 4 != 0 else "Q"
			elif dx > hw - 5.0:
				ch = "w"
			img.set_pixel(x, y, _c(ch))
	if kind != "open":
		_rect(img, 13, 17, 3, 18, "y")
		_rect(img, 8, 22, 13, 3, "y")
		_rect(img, 15, 18, 1, 17, "o")
		_stamp(img, "skullmark", 11, 7)
	return img


## Arc géant fait d'une échine, tendu vers le ciel ; bandé, il porte quatre flèches de feu vert.
static func _bow(drawn: bool) -> Image:
	var img := _new(97, 62)
	var nock := 58.0 if drawn else 27.0
	var tip_y := 29.0 if drawn else 24.0
	for sd: float in [-1.0, 1.0]:
		_seg(img, Vector2(48.0 + sd * 45.0, tip_y), Vector2(48, nock), 1.0, "G" if drawn else "g")
		var last := Vector2(48, 9)
		for i in range(1, 27):
			var k := float(i) / 26.0
			var p := Vector2(48.0 + sd * 45.0 * sin(k * PI * 0.5), 9.0 + (27.0 if drawn else 22.0) * k * k - 7.0 * maxf(0.0, k - 0.8) * 5.0)
			_seg(img, last, p, 4.6 - 2.8 * k, "b" if sd < 0.0 else "B")
			if i % 3 == 0:
				_seg(img, p, p + Vector2(sd * 1.5, -4.0 + 2.0 * k), 1.0, "b")
				_dot(img, int(p.x), int(p.y) + 1, "w")
			last = p
	if drawn:
		for x: float in [-15.0, -5.0, 5.0, 15.0]:
			var foot := Vector2(48.0 + x * 0.3, nock - 1.0)
			var tip := Vector2(48.0 + x * 1.5, 7.0)
			_seg(img, foot, tip, 1.0, "b")
			_seg(img, tip.lerp(foot, 0.16), tip, 3.0, "g")
			_seg(img, tip.lerp(foot, 0.1), tip, 1.0, "G")
	for i in range(7):
		for j in range(7):
			var s := str(ROWS["skullmark"][i])[j]
			if s != ".":
				_rect(img, 41 + j * 2, 3 + i * 2, 2, 2, "G" if s == "Q" else s)
	return img


## Terre soulevée par ce qui creuse dessous ; deux yeux percent.
static func _mound() -> Image:
	var img := _new(27, 12)
	for y in range(12):
		var hw := 13.0 * sqrt(clampf(float(y + 1) / 11.0, 0.0, 1.0)) - (1.5 if y % 3 == 0 else 0.0)
		for x in range(27):
			if absf(float(x) - 13.0) <= hw:
				img.set_pixel(x, y, _c("B" if (x * 7 + y * 5) % 13 == 0 else ("W" if x < 14 + (y % 3) else "w")))
	_rect(img, 5, 6, 17, 4, "n")
	for x in [8, 16]:
		_rect(img, x, 7, 3, 2, "r")
		_dot(img, x + 1, 7, "y")
	return img


## Cloche fantôme : tête de mort en relief, bande d'âmes, battant.
static func _bell() -> Image:
	var img := _new(49, 54)
	for i in range(18):
		var a := TAU * float(i) / 18.0
		_rect(img, int(24.0 + cos(a) * 4.0), int(5.0 + sin(a) * 4.0), 2, 2, "U")
	_rect(img, 21, 44, 7, 7, "T")
	_rect(img, 22, 44, 4, 6, "V")
	for y in range(9, 46):
		var u := float(y - 9) / 36.0
		var hw := 7.0 + 8.0 * sqrt(u) + 8.0 * pow(u, 5.0)
		for x in range(49):
			var dx := (float(x) - 24.0) / hw
			if absf(dx) > 1.0:
				continue
			var ch := "V"
			if dx > 0.62:
				ch = "S"
			elif dx > 0.22:
				ch = "T"
			elif dx > -0.35:
				ch = "U"
			elif dx > -0.62:
				ch = "R"
			if y in [12, 13, 39]:
				ch = "S"
			elif y > 39 and y < 43:
				ch = "Q" if (x + y) % 4 < 2 else "P"
			img.set_pixel(x, y, _c(ch))
	for i in range(7):
		for j in range(7):
			var s := str(ROWS["skullmark"][i])[j]
			if s != ".":
				_rect(img, 14 + j * 3, 16 + i * 3, 3, 3, "R" if s == "b" else ("V" if s == "B" else ("t" if s == "Q" else s)))
	return img


## Épée runique géante, pointe en bas.
static func _sword() -> Image:
	var img := _new(33, 90)
	for y in range(28, 90):
		var hw := 6.0 if y < 74 else 6.0 * (90.0 - float(y)) / 16.0
		for x in range(33):
			var dx := float(x) - 16.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("m" if dx < -hw + 1.5 else ("M" if dx > hw - 1.5 else ("T" if dx < 0.0 else "S"))))
	for i in range(5):
		# Runes : cinq signes dans la gouttière.
		var y := 34 + i * 8
		for q: Vector2i in [[Vector2i(0, 0), Vector2i(1, 1), Vector2i(0, 2), Vector2i(-1, 1), Vector2i(0, 4)], [Vector2i(-1, 0), Vector2i(0, 1), Vector2i(1, 2), Vector2i(0, 3), Vector2i(-1, 4)], [Vector2i(0, 0), Vector2i(0, 1), Vector2i(0, 2), Vector2i(1, 2), Vector2i(-1, 4)], [Vector2i(-1, 0), Vector2i(1, 0), Vector2i(0, 2), Vector2i(0, 3), Vector2i(0, 4)], [Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 2), Vector2i(0, 3), Vector2i(1, 4)]][i]:
			_rect(img, 16 + q.x, y + q.y, 1, 1, "R")
			_dot(img, 17 + q.x, y + q.y, "Q")
	_rect(img, 14, 9, 5, 14, "w")
	for y in range(10, 22, 3):
		_rect(img, 14, y, 5, 1, "y")
	for sd: float in [-1.0, 1.0]:
		_seg(img, Vector2(16, 25), Vector2(16.0 + sd * 13.0, 25), 4.0, "b" if sd < 0.0 else "B")
		_seg(img, Vector2(16.0 + sd * 13.0, 25), Vector2(16.0 + sd * 15.0, 17), 2.0, "b" if sd < 0.0 else "B")
	_stamp(img, "skullmark", 13, 22)
	_stamp(img, "skullmark", 13, 2)
	return img


## Main squelettique géante, paume vers nous : 0 poing, 1 entrouverte, 2 ouverte.
static func _hand(k: int) -> Image:
	var img := _new(73, 88)
	_seg(img, Vector2(31, 87), Vector2(32, 62), 5.0, "b")
	_seg(img, Vector2(43, 87), Vector2(42, 62), 5.0, "B")
	if k > 0:
		for y in range(36, 60):
			for x in range(20, 54):
				var g := Vector2(float(x) - 37.0, float(y) - 48.0).length()
				if g < 11.0:
					img.set_pixel(x, y, _c("R" if g < 4.0 else ("Q" if g < 7.5 else "P")))
	for i in range(4):
		var c := "b" if i < 2 else "B"
		var root := Vector2(29.0 + float(i) * 5.4, 60)
		var kn := Vector2(21.0 + float(i) * 10.5, [41.0, 37.0, 37.0, 42.0][i])
		_seg(img, root, kn, 3.0, c)
		var a: float = [-0.42, -0.13, 0.14, 0.42][i]
		var parts: Array = [[Vector2(sin(a) * 4.0, -5.0), Vector2(0.0, 12.0), Vector2(0.0, 7.0)], [Vector2(sin(a) * 9.0, -11.0), Vector2(sin(a) * 2.0, -7.0), Vector2(-sin(a) * 8.0, 3.0)], [Vector2(sin(a), -cos(a)) * 13.0, Vector2(sin(a), -cos(a)) * 11.0, Vector2(sin(a), -cos(a)) * 8.0]][k]
		var p := kn
		for j in range(3):
			var q: Vector2 = p + (parts[j] as Vector2)
			_seg(img, p, q, 4.0 if j == 0 else 3.0, c)
			_rect(img, int(p.x) - 2, int(p.y) - 1, 5, 3, "b")
			_dot(img, int(p.x) + 1, int(p.y) + 1, "w")
			p = q
		_seg(img, p, p + (parts[2] as Vector2).normalized() * 4.0, 1.0, "R")
	var th: Array = [[Vector2(20, 52), Vector2(24, 44), Vector2(36, 45)], [Vector2(18, 50), Vector2(11, 41), Vector2(17, 32)], [Vector2(17, 52), Vector2(8, 43), Vector2(2, 34)]][k]
	var t0 := Vector2(30, 59)
	for q: Vector2 in th:
		_seg(img, t0, q, 4.0, "b")
		_rect(img, int(t0.x) - 1, int(t0.y) - 1, 4, 3, "B")
		t0 = q
	for i in range(3):
		_rect(img, 29 + i * 6, 58, 5, 5, "b" if i < 2 else "B")
	return img


## Cocon de chair cousu : 0 fermé, 1 la couture cède, 2 éventré.
static func _cocoon(k: int) -> Image:
	var img := _new(69, 68)
	for y in range(68):
		for x in range(69):
			var p := Vector2(float(x) - 34.0, float(y) - 36.0)
			var a := p.angle()
			var rr := 28.0 + 2.2 * sin(a * 3.0 + 0.6) + 1.6 * sin(a * 7.0 + 1.0) + (2.0 if k == 1 else 0.0)
			var d := p.length() * (1.0 if p.y < 0.0 else 0.95) / rr
			var top := -6.0 + 11.0 * absf(sin(p.x * 0.23)) - 0.35 * absf(p.x)
			if d > 1.0 or (k == 2 and p.y < top):
				continue
			var lit := -p.x * 0.6 - p.y * 0.8
			var ch := "F" if lit > 17.0 and d < 0.9 else ("f" if lit > -9.0 else ("s" if lit > -21.0 else "E"))
			if absf(sin(p.x * 0.21 + 2.2 * sin(p.y * 0.13)) + 0.4 * sin(p.y * 0.31)) < 0.09:
				ch = "r" # veines
			var seam := p.x - 5.0 * sin(p.y * 0.11)
			var gap := 0.8 if k == 0 else 7.0 * (1.0 - pow(absf(p.y) / 27.0, 2.0))
			if k < 2 and absf(p.y) < 25.0:
				if absf(seam) < gap:
					ch = "n" if k == 0 else ("R" if absf(seam) < gap * 0.4 else "p")
				if k == 1 and absf(seam) > gap - 1.5 and absf(seam) < gap + 1.5 and posmod(int(p.y), 4) < 2:
					ch = "b" # crocs le long de la plaie
				if posmod(int(p.y), 7) == 0 and absf(seam) < (6.0 if k == 0 else gap + 5.0) and (k == 0 or absf(seam) > gap):
					ch = "k"
			if k == 2 and p.y < top + 9.0:
				ch = "E" if p.y > top + 3.0 else "p"
			img.set_pixel(x, y, _c(ch))
	for q: Vector2 in ([Vector2(17, 27), Vector2(51, 45)] if k < 2 else [Vector2(18, 50)]):
		# Des yeux où il n'en faut pas.
		for y in range(-4, 5):
			for x in range(-5, 6):
				if Vector2(float(x) * 0.8, float(y)).length() < 3.9:
					_dot(img, int(q.x) + x, int(q.y) + y, "n" if absi(x) < 1 else ("y" if absi(x) < 3 else "b"))
	for sd: float in [-1.0, 1.0]:
		for i in range(2):
			var p0 := Vector2(34.0 + sd * 24.0, 44.0 + float(i) * 8.0)
			_seg(img, p0, p0 + Vector2(sd * 9.0, -5.0), 2.0, "b" if sd < 0.0 else "B")
	return img


# ---------------------------------------------------------------- lot 5 : âmes et fléaux

static func _ball(img: Image, c: Vector2, r: float, dark: String, mid: String, lit: String) -> void:
	for y in range(int(c.y - r) - 1, int(c.y + r) + 2):
		for x in range(int(c.x - r) - 1, int(c.x + r) + 2):
			var q := Vector2(float(x), float(y)) - c
			if q.length() <= r:
				var l := -(q.x * 0.6 + q.y * 0.8) / maxf(1.0, r)
				_dot(img, x, y, lit if l > 0.45 else (mid if l > -0.3 else dark))


static func _big_skull(img: Image, x0: int, y0: int, k: int, eye: String) -> void:
	for i in range(7):
		for j in range(7):
			var s := str(ROWS["skullmark"][i])[j]
			if s != ".":
				_rect(img, x0 + j * k, y0 + i * k, k, k, eye if s == "Q" else ("B" if s == "b" and j > 4 else s))


## Sablier d'os : 0 tout le sable en haut, 1 tout en bas.
static func _glass(k: float) -> Image:
	var img := _new(39, 58)
	for y in range(8, 50):
		var d := absf(float(y) - 28.5) / 20.5
		var hw := 1.2 + 12.5 * smoothstep(0.0, 0.72, d)
		for x in range(39):
			var dx := float(x) - 19.0
			if absf(dx) > hw:
				continue
			var ch := "S"
			if absf(dx) > hw - 1.4:
				ch = "V" if dx < 0.0 else "U"
			elif dx < -hw + 4.0 and d > 0.35:
				ch = "T"
			var top := 28.0 - 18.0 * (1.0 - k) + absf(dx) * 0.0 + (2.5 - absf(dx) * 0.25) * float(k > 0.0)
			var low := 49.0 - 19.0 * k + absf(dx) * 0.45
			if absf(dx) <= hw - 1.4 and ((y < 29 and float(y) > top) or (y > 29 and float(y) > low)):
				ch = "R" if (x * 5 + y * 3) % 7 == 0 else ("Q" if dx < 3.0 else "P")
			if k > 0.0 and k < 1.0 and absf(dx) < 0.6 and y > 26:
				ch = "R"
			img.set_pixel(x, y, _c(ch))
	for sd: float in [-1.0, 1.0]:
		var x := 19.0 + sd * 16.0
		_seg(img, Vector2(x, 7), Vector2(x, 50), 2.0, "b" if sd < 0.0 else "B")
		for y in [16, 28, 40]:
			_rect(img, int(x) - 2, y, 4, 2, "b")
	for y0 in [2, 50]:
		_rect(img, 0, y0, 39, 5, "b")
		_rect(img, 0, y0 + 3, 39, 2, "B")
		for x in range(3, 38, 5):
			_rect(img, x, y0 + 1, 2, 2, "w")
	_big_skull(img, 16, 0, 1, "Q")
	_big_skull(img, 16, 50, 1, "Q")
	return img


## Grain du chapelet : un crâne d'âme coiffé d'une flamme.
static func _bead() -> Image:
	var img := _new(17, 23)
	for y in range(11):
		var hw := 0.8 + float(y) * 0.62 + 1.2 * sin(float(y) * 1.4)
		for x in range(17):
			if absf(float(x) - 8.0 - 1.4 * sin(float(y) * 0.8)) < hw:
				img.set_pixel(x, y, _c("P" if absf(float(x) - 8.0) > hw * 0.5 else "Q"))
	_ball(img, Vector2(8, 13), 7.2, "Q", "R", "R")
	_rect(img, 4, 18, 9, 5, "R")
	for x in [5, 8, 11]:
		_rect(img, x, 20, 1, 3, "P")
	for x in [3, 9]:
		_rect(img, x, 11, 5, 4, "n")
		_rect(img, x + 1, 12, 2, 2, "t")
	_rect(img, 8, 16, 1, 2, "n")
	return img


## Visage géant qui hurle, mains sur les joues : 0 plaintif, 1 il ouvre la bouche, 2 le cri.
static func _wail(k: int) -> Image:
	var img := _new(75, 86)
	var mouth := [Vector2(7.0, 4.0), Vector2(9.0, 11.0), Vector2(11.5, 19.0)][k] as Vector2
	for y in range(86):
		var fy := float(y)
		var hw := 30.0 * sqrt(maxf(0.0, 1.0 - pow((30.0 - fy) / 30.0, 2.0))) if y < 30 else lerpf(30.0, 15.0, pow((fy - 30.0) / 55.0, 1.3))
		for x in range(75):
			var dx := float(x) - 37.0
			var ax := absf(dx)
			var ragged := hw + 1.6 * sin(fy * 0.55 + signf(dx)) + (4.0 * sin(float(x) * 0.9) - 5.0 if y > 78 else 0.0)
			if ax > ragged or (y > 76 and fy > 80.0 + 5.0 * sin(float(x) * 0.7)):
				continue
			var tone := 0.72 - dx / 60.0 - absf(fy - 26.0) / 130.0
			tone -= 0.32 * exp(-pow((ax - 21.0) / 5.0, 2.0) - pow((fy - 52.0) / 13.0, 2.0)) # joues creuses
			tone += 0.05 * sin(float(x) * 1.1 + 2.0 * sin(fy * 0.17))
			var ch := "R" if tone > 0.72 else ("V" if tone > 0.55 else ("U" if tone > 0.38 else "T"))
			var ey := Vector2((ax - 12.5) / (6.5 + float(k)), (fy - 29.0 - 0.16 * ax) / (8.0 + 1.5 * float(k)))
			if ey.length() < 1.25:
				ch = "T"
			if ey.length() < 1.0:
				ch = "n" if ey.length() > 0.3 else "t"
			elif ax > 9.0 and ax < 14.0 and fy > 37.0 and fy < 60.0 and int(ax) % 2 == 0:
				ch = "U" # larmes
			elif absf(fy - 16.0 - ax * 0.35 + 3.0) < 1.2 and ax > 5.0 and ax < 20.0:
				ch = "T"
			var m := Vector2(dx / mouth.x, (fy - 57.0 - 2.0 * float(k)) / mouth.y)
			if m.length() < 1.22:
				ch = "S"
			if m.length() < 1.0:
				ch = "n" if m.length() < 0.72 else "P"
			if ax < 2.5 and absf(fy - 43.0) < 2.5 and ax > 0.8:
				ch = "S"
			img.set_pixel(x, y, _c(ch))
	for sd: float in [-1.0, 1.0]:
		var palm := Vector2(37.0 + sd * 29.0, 68)
		_seg(img, palm + Vector2(sd * 5.0, 18.0), palm, 6.0, "V" if sd < 0.0 else "U")
		for i in range(4):
			var q := palm + Vector2(-sd * (1.0 + 3.4 * float(i)), -13.0 - 3.0 * sin(float(i) * 1.1 + 0.6))
			_seg(img, palm + Vector2(-sd * (2.0 * float(i) + 1.6), 1.0), q + Vector2(-sd * 1.6, 0.0), 3.0, "S")
			_seg(img, palm + Vector2(-sd * 2.0 * float(i), 1.0), q, 2.0, "R" if sd < 0.0 else "V")
			_dot(img, int(q.x), int(q.y) + 5, "S")
	return img


## Goutte infecte, un crâne dans la gelée : entière, ou en train de se couper en deux.
static func _jelly(split: bool) -> Image:
	var w := 41 if split else 27
	var img := _new(w, 27)
	for y in range(27):
		for x in range(w):
			var p := Vector2(float(x) - float(w - 1) * 0.5, float(y) - 15.0)
			var d := p.length() / 11.5
			if split:
				d = minf((p - Vector2(-9.5, 0)).length(), (p - Vector2(9.5, 0)).length()) / 10.0
				if absf(p.x) < 9.0 and absf(p.y) < 2.5 + absf(p.x) * 0.5:
					d = minf(d, 0.85)
			elif p.y < 0.0:
				d = maxf(d if p.y > -7.0 else 9.0, 0.0) if absf(p.x) > (15.0 + p.y) * 0.62 else minf(d, 0.8)
			if d > 1.0:
				continue
			var ch := "a" if d > 0.86 else ("J" if d < 0.62 else "j")
			if d > 0.72 and p.x * 0.6 + p.y * 0.8 < -4.0:
				ch = "A"
			img.set_pixel(x, y, _c(ch))
	if split:
		_big_skull(img, 7, 12, 1, "A")
		_big_skull(img, 27, 12, 1, "A")
	else:
		_big_skull(img, 6, 9, 2, "A")
	_rect(img, 5 if not split else 6, 10, 2, 3, "R")
	return img


## Médecin de peste : bec d'os, chapeau, long manteau, un bras tendu pour l'encensoir.
static func _doctor() -> Image:
	var img := _new(45, 64)
	for y in range(24, 64):
		var hw := lerpf(8.0, 16.0, pow(float(y - 24) / 39.0, 0.8)) + (1.5 * sin(float(y)) if y > 60 else 0.0)
		for x in range(45):
			var dx := float(x) - 19.0
			if absf(dx) <= hw:
				var ch := "T" if dx < -hw + 2.0 else ("k" if absf(sin(dx * 0.62 + float(y) * 0.03)) < 0.22 else "S")
				img.set_pixel(x, y, _c(ch))
	for y in range(30, 60, 5):
		_rect(img, 19, y, 2, 2, "y")
	# Bras tendu et gant, canne au crâne.
	_seg(img, Vector2(25, 27), Vector2(38, 25), 6.0, "S")
	_seg(img, Vector2(25, 25), Vector2(37, 23), 1.0, "U")
	_rect(img, 37, 22, 5, 6, "W")
	_seg(img, Vector2(4, 30), Vector2(3, 63), 2.0, "W")
	_big_skull(img, 0, 23, 1, "a")
	_seg(img, Vector2(13, 28), Vector2(6, 37), 5.0, "S")
	_rect(img, 2, 35, 5, 4, "W")
	for y in range(19, 32):
		var hw := 5.0 + float(y - 19) * 0.72
		for x in range(45):
			var dx := float(x) - 19.0
			if absf(dx) <= hw:
				img.set_pixel(x, y, _c("U" if y == 31 or dx < -hw + 1.5 else ("T" if (x + y) % 6 != 0 else "S")))
	_ball(img, Vector2(18, 15), 7.0, "k", "S", "T")
	for i in range(18):
		var c := Vector2(20.0 + float(i), 13.5 + float(i * i) * 0.036)
		var hw := 4.6 * (1.0 - float(i) / 19.0)
		for y in range(int(c.y - hw), int(c.y + hw) + 1):
			_dot(img, int(c.x), y, "B" if float(y) > c.y + hw * 0.3 else "b")
		if i % 3 == 1:
			_dot(img, int(c.x), int(c.y), "w")
	_ball(img, Vector2(21, 13), 3.4, "o", "y", "y")
	_ball(img, Vector2(21, 13), 2.0, "r", "a", "A")
	_rect(img, 5, 8, 31, 2, "k")
	_rect(img, 5, 8, 31, 1, "T")
	_rect(img, 11, 0, 16, 8, "S")
	_rect(img, 11, 0, 2, 8, "T")
	_rect(img, 11, 5, 16, 2, "r")
	_rect(img, 17, 4, 4, 4, "y")
	return img


## Criquet d'os géant, tête de mort : ramassé, ou ailes ouvertes.
static func _locust(fly: bool) -> Image:
	var img := _new(63, 46)
	if fly:
		for y in range(46):
			for x in range(63):
				var q := Vector2(float(x) - 36.0, float(y) - 22.0)
				var a := rad_to_deg(q.angle())
				if q.y < 0.0 and a > -168.0 and a < -92.0 and q.length() < 33.0 - 9.0 * absf(sin(deg_to_rad(a * 4.5))) and x > 0:
					var vein := absf(fposmod(a, 11.0) - 5.5) < 1.1 or int(q.length()) % 9 == 0
					img.set_pixel(x, y, _c("J" if vein else ("A" if q.length() > 20.0 else "a")))
	for i in range(12):
		var c := Vector2(6, 33).lerp(Vector2(32, 27), float(i) / 11.0)
		_ball(img, c, lerpf(2.4, 6.4, float(i) / 11.0), "J", "j" if i % 2 == 0 else "B", "a" if i % 2 == 0 else "b")
	_ball(img, Vector2(37, 26), 8.0, "J", "j", "a")
	for i in range(3):
		_seg(img, Vector2(31 + i * 4, 19 + i % 2), Vector2(33 + i * 4, 32), 1.0, "J")
	if not fly:
		_seg(img, Vector2(38, 18), Vector2(5, 28), 5.0, "j")
		_seg(img, Vector2(38, 17), Vector2(6, 26), 1.0, "A")
	# Pattes : la grande, pliée ou tendue, hérissée.
	var knee := Vector2(17, 8) if not fly else Vector2(14, 34)
	var foot := Vector2(9, 44) if not fly else Vector2(0, 44)
	_seg(img, Vector2(30, 28), knee, 5.0, "a")
	_seg(img, Vector2(30, 29), knee + Vector2(1, 1), 2.0, "j")
	_seg(img, knee, foot, 2.0, "b")
	for i in range(1, 6):
		var q := knee.lerp(foot, float(i) / 6.0)
		_seg(img, q, q + Vector2(-3, 1), 1.0, "B")
	for x in [35, 41]:
		_seg(img, Vector2(x, 32), Vector2(float(x) + (3.0 if not fly else -6.0), 38), 2.0, "j")
		_seg(img, Vector2(float(x) + (3.0 if not fly else -6.0), 38), Vector2(float(x) + (1.0 if not fly else -3.0), 44), 1.0, "b")
	_ball(img, Vector2(48, 25), 7.2, "B", "b", "b")
	_rect(img, 47, 30, 7, 5, "b")
	for x in [49, 51, 53]:
		_rect(img, x, 32, 1, 4, "w")
	_ball(img, Vector2(50, 24), 3.6, "n", "n", "n")
	_ball(img, Vector2(51, 24), 2.0, "r", "r", "y")
	_seg(img, Vector2(54, 32), Vector2(58, 34), 2.0, "B")
	_seg(img, Vector2(58, 34), Vector2(55, 38), 1.0, "b")
	_seg(img, Vector2(50, 18), Vector2(56, 9), 1.0, "a")
	_seg(img, Vector2(56, 9), Vector2(62, 6), 1.0, "a")
	_seg(img, Vector2(47, 18), Vector2(49, 7), 1.0, "a")
	_seg(img, Vector2(49, 7), Vector2(54, 1), 1.0, "a")
	return img


## Virus couronné : « turn » fait tourner ses pointes ; un crâne au centre s'il est assez grand.
static func _virus(r: float, spikes: int, turn: float) -> Image:
	var long := r * 0.55
	var half := int(ceil(r + long + 2.0))
	var img := _new(half * 2 + 1, half * 2 + 1)
	var c := Vector2(half, half)
	for i in range(spikes):
		var d := Vector2.from_angle(TAU * (float(i) + turn) / float(spikes))
		_seg(img, c + d * (r - 1.0), c + d * (r + long - 1.0), 2.0 if r > 8.0 else 1.0, "j")
		_ball(img, c + d * (r + long - 1.0), 2.6 if r > 8.0 else 1.1, "j", "a", "A")
	_ball(img, c, r, "E", "r", "p")
	if r > 8.0:
		for i in range(9):
			var q := c + Vector2.from_angle(TAU * (float(i) + turn * 1.5) / 9.0) * r * 0.82
			_ball(img, q, 1.7, "s", "j", "a")
		_big_skull(img, half - 10, half - 9, 3, "a")
	else:
		_rect(img, half - 3, half - 1, 2, 3, "n")
		_rect(img, half + 1, half - 1, 2, 3, "n")
		_dot(img, half - 2, half, "A")
		_dot(img, half + 2, half, "A")
	return img
