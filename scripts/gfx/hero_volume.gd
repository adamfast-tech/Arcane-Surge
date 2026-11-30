class_name HeroVolume
extends RefCounted
## Le héros sculpté en volume d'après la planche du joueur (docs/design/54-heros-en-volume.md) : le même
## personnage sous tous les angles, rendu en pixel art (un cube = un pixel de la planche).
##
## Les données (assets/hero/encapuchonne/volume.json) sont fabriquées par tools/hero_vox/carve.py : pour chaque
## cube de surface, la couleur que lui donne chacune des 8 vues de la planche (tous les 45°) qui le voit bien en
## face. Sous un angle donné, chaque cube prend la couleur de la vue la plus proche qui le voit ; au-delà de 100° de
## la face, le visage, le regard et l'or s'effacent sous le bord de la capuche (étoffe sombre), sauf les oreilles.

const PATH := "res://assets/hero/encapuchonne/volume.json"
const W := 72 ## image : celle de HeroSprite (HeroModel.W, H × 2)
const H := 88
const OUTLINE := Color8(9, 3, 15)

static var _loaded := false
static var _x := PackedInt32Array()
static var _y := PackedInt32Array()
static var _z := PackedInt32Array()
static var _ear := PackedByteArray()
static var _cols := PackedInt32Array() ## 8 par cube : indice de palette vue par vue, -1 si la vue ne le voit pas
static var _pal := PackedColorArray()
static var _front := PackedByteArray() ## couleur propre à l'avant (peau, regard, or)
static var _fill := Color.BLACK
static var _cache: Dictionary = {}


static func available() -> bool:
	return FileAccess.file_exists(PATH)


static func _load() -> void:
	if _loaded:
		return
	_loaded = true
	var d: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(PATH))
	_fill = Color("#" + str(d["fill"]))
	for hx in d["palette"]:
		var c := Color("#" + str(hx))
		_pal.append(c)
		var r := c.r8
		var g := c.g8
		var b := c.b8
		var skin := r > 120 and r > b + 15 and g > 90 and absi(r - g) < 60
		var gold := r > 150 and g > 100 and b < 110
		var glow := b > 180 and r > 120 and g < r
		_front.append(1 if (skin or gold or glow) else 0)
	for row in d["cubes"]:
		var a: Array = row
		_x.append(int(a[0]))
		_y.append(int(a[1]))
		_z.append(int(a[2]))
		_ear.append(int(a[3]))
		var cs := [-1, -1, -1, -1, -1, -1, -1, -1]
		var i := 4
		while i + 1 < a.size():
			cs[int(a[i])] = int(a[i + 1])
			i += 2
		for c in cs:
			_cols.append(int(c))


## Image du héros sous l'angle yaw (PI : de face), pieds sur la rangée H − 3 ; gardée en cache par pas de 7,5°.
static func frame(yaw: float) -> Image:
	_load()
	var step := posmod(int(round(yaw / TAU * 48.0)), 48)
	if _cache.has(step):
		return _cache[step]
	var y2 := float(step) / 48.0 * TAU
	var img := Image.create_empty(W, H, false, Image.FORMAT_RGBA8)
	var fx := -sin(y2)
	var fz := -cos(y2)
	var rx := cos(y2)
	var rz := -sin(y2)
	var off := absf(fposmod(y2 - PI + PI, TAU) - PI) ## écart à la face
	var order: Array = [] ## vues de la plus proche à la plus lointaine
	var dist: Array = []
	for k in range(8):
		dist.append(absf(fposmod(y2 - PI - float(k) * PI / 4.0 + PI, TAU) - PI))
	for k in range(8):
		order.append(k)
	order.sort_custom(func(a: int, b: int) -> bool: return float(dist[a]) < float(dist[b]))
	var depth := PackedFloat32Array()
	depth.resize(W * H)
	depth.fill(1e9)
	var buf := PackedColorArray()
	buf.resize(W * H)
	buf.fill(Color(0, 0, 0, 0))
	var base := H - 3
	var hide_front := off > deg_to_rad(100.0)
	for i in range(_x.size()):
		var px := float(_x[i]) + 0.5
		var pz := float(_z[i]) + 0.5
		var u := int(floor(px * rx + pz * rz + float(W) * 0.5))
		var r := base - _y[i]
		if u < 0 or u >= W or r < 0 or r >= H:
			continue
		var dep := px * fx + pz * fz
		var j := r * W + u
		if dep >= depth[j]:
			continue
		var c := _fill
		for k in order:
			var p := _cols[i * 8 + int(k)]
			if p >= 0:
				c = _pal[p]
				if hide_front and _ear[i] == 0 and _front[p] == 1:
					c = _fill
				break
		depth[j] = dep
		buf[j] = c
	for j in range(W * H):
		if buf[j].a > 0.0:
			img.set_pixel(j % W, j / W, buf[j])
	# Contour d'un pixel.
	var edge: Array[Vector2i] = []
	for r in range(H):
		for u in range(W):
			if buf[r * W + u].a > 0.0:
				continue
			for dd: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q := Vector2i(u, r) + dd
				if q.x >= 0 and q.y >= 0 and q.x < W and q.y < H and buf[q.y * W + q.x].a > 0.0:
					edge.append(Vector2i(u, r))
					break
	for e in edge:
		img.set_pixelv(e, OUTLINE)
	_cache[step] = img
	return img
