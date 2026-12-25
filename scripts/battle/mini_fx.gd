class_name MiniFx
extends SpellFx
## Un sort de la Liche : la scène du Nécromancien, rejouée telle quelle dans un espace réduit (Undead.MINI)
## autour de son point d'impact. Tout ce qu'elle dessine est ramené à l'échelle ; la caméra, la pénombre et les
## voiles de lumière du grand sort sont ignorés.

const HUSH := -9.0 ## ses sons, en retrait (dB)

var at := Vector2.ZERO
var k := Undead.MINI
var idle := 0.0


## Ressenti d'un sort miniature : volutes et éclats ramenés à l'échelle, le reste sans effet.
class Echo extends BattleFeel:
	var real: BattleFeel
	var c := Vector2.ZERO
	var k := 1.0

	func _puff(pos: Vector2, y: float, v: Vector3, size: float, life: float, delay: float, heat: float = 0.0, pal: String = "feu", tint: Color = Color.WHITE) -> void:
		if real._debris.size() < MAX_DEBRIS * 0.6 and _rng.randf() < 0.6: # part laissée aux sorts du héros
			real._puff(c + (pos - c) * k, y * k, v * k, size * k * 1.2, life * 0.8, delay, heat, pal, tint)

	func _spark(pos: Vector2, y: float, v: Vector3, col: Color, size: float, life: float, g: float, drag: float, delay: float = 0.0) -> void:
		if real._debris.size() < MAX_DEBRIS * 0.6 and _rng.randf() < 0.6:
			real._spark(c + (pos - c) * k, y * k, v * k, col, size * k * 1.3, life * 0.8, g * k, drag, delay)


func open(center: Vector2, main: BattleFeel) -> void:
	at = center
	transform = Transform3D(Basis.from_scale(Vector3.ONE * k), w3(center) * (1.0 - k))
	var e := Echo.new(main.arena)
	e.real = main
	e.c = center
	e.k = k
	feel = e


## Évènement de la simulation, ramené à la taille d'origine : la scène ignore qu'elle est réduite.
func play(e: Dictionary) -> void:
	var o := e.duplicate()
	for key: String in ["pos", "to", "from"]:
		if o.has(key):
			o[key] = at + ((o[key] as Vector2) - at) / k
	if o.has("r"):
		o["r"] = float(o["r"]) / k
	Snd.soft = HUSH
	if not feel.before(o):
		handle(o)
	Snd.soft = 0.0
	idle = 0.0


func _process(delta: float) -> void:
	super(delta)
	sig.necro._ready = true # images déjà prêtes
	Snd.soft = HUSH
	sig.necro.update(delta)
	Snd.soft = 0.0
	idle = idle + delta if _nodes.is_empty() and _line_fx.is_empty() and sig.necro._scenes.is_empty() else 0.0


func _light(p: Vector3, col: Color, reach: float, energy: float, dur: float, pulse := 0.0) -> void:
	var main := feel.arena.spell_fx()
	if main._lights < MAX_LIGHTS - 4:
		main._light(w3(at) + (p - w3(at)) * k, col, reach * k * 1.3, energy * 0.6, dur, pulse)


func shrink(p: Vector3) -> Vector3:
	var o := w3(at)
	return o + (p - o) * k


func collect(lines: Array, points: Array) -> void:
	var a := lines.size()
	var b := points.size()
	super(lines, points)
	for i in range(a, lines.size()):
		lines[i][0] = shrink(lines[i][0])
		lines[i][1] = shrink(lines[i][1])
	for i in range(b, points.size()):
		points[i][0] = shrink(points[i][0])


func draw(mm: MultiMesh, n: int, cap: int) -> int:
	var m := sig.necro.draw(mm, n, cap)
	for i in range(n, m):
		var tr := mm.get_instance_transform(i)
		mm.set_instance_transform(i, Transform3D(tr.basis * k, shrink(tr.origin)))
	return m
