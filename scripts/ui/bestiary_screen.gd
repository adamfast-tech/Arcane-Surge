class_name BestiaryScreen
extends Control
## Archives : le Bestiaire de Valdrune (docs/design/49-bestiaire-cauchemars-familiers.md). Chaque ennemi rencontré
## a sa fiche : figurine en volume (son sprite en pixel art, extrudé, qu'on fait tourner), histoire, faiblesses,
## compteur d'ennemis vaincus et paliers (bronze, argent, or). Les boss ouvrent leur Cauchemar.

signal back
signal nightmare(level_id: String)

const COL := Color("c8b48a")
const TIER_COL := [Color("8fa3b3"), Color("d08a4a"), Color("d8e0f0"), Color("f2c46b")]
const ROLE := {"sbire": "Sbire", "coureur": "Coureur", "tireur": "Tireur", "brute": "Brute", "bouclier": "Bouclier",
	"lanceur": "Lanceur de sorts", "soigneur": "Soigneur", "boss": "Boss", "banniere": "Bannière", "tete": "Tête",
	"rune": "Rune", "miroir": "Miroir", "oeuf": "Œuf"}
## Boss qui ont un portrait (cinématiques).
const PORTRAIT := {"stag": "cerf", "sylvarche": "sylvarche", "varg": "varg", "gharok": "gharok", "glass_sphinx": "sphinx",
	"ash_wyrm": "wyrm", "leviathan": "leviathan"}
const ELEMS := ["feu", "givre", "foudre", "nature", "lumiere", "ombre"]

var kind := "" ## fiche ouverte ("" : la liste)
var _scroll_y := 0
var _scroll: ScrollContainer


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiTheme.backdrop(self, 0.66, 0.0, "arcane", "bestiaire")
	_rebuild()


func _rebuild() -> void:
	for ch in get_children():
		if ch is ScrollContainer:
			# La fiche s'ouvre en haut ; la liste reprend où on l'avait laissée (voir plus bas).
			(ch as ScrollContainer).scroll_vertical = 0
			ch.queue_free()
	var col := UiTheme.scroll_column(self, 680.0, 16.0)
	col.add_theme_constant_override("separation", 14)
	_scroll = col.get_parent().get_parent().get_parent() as ScrollContainer
	if kind == "":
		_list(col)
		if _scroll != null and _scroll_y > 0:
			var sc := _scroll
			var y := _scroll_y
			var bar := sc.get_v_scroll_bar()
			var apply := func() -> void:
				if is_instance_valid(sc):
					sc.scroll_vertical = y
			bar.changed.connect(apply)
			get_tree().create_timer(0.6).timeout.connect(func() -> void:
				if is_instance_valid(bar) and bar.changed.is_connected(apply):
					bar.changed.disconnect(apply))
	else:
		_detail(col)


static func elem_color(el: String) -> Color:
	var pal: Array = SpriteAtlas.ELEM.get(el, SpriteAtlas.ELEM["physique"])
	return Color(str(pal[2]))


static func unit_name(k: String) -> String:
	return str((GameData.units().get(k, {}) as Dictionary).get("name", k))


# ---------------------------------------------------------------- la liste

func _list(col: VBoxContainer) -> void:
	var head := HBoxContainer.new()
	col.add_child(head)
	var b := UiTheme.back_button("Havre-Aube")
	b.pressed.connect(func() -> void: back.emit())
	head.add_child(b)
	head.add_child(UiTheme.spacer())
	head.add_child(UiTheme.currencies())
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 0)
	col.add_child(tv)
	tv.add_child(UiTheme.title("ARCHIVES", 46, COL))
	tv.add_child(UiTheme.title("BESTIAIRE DE VALDRUNE", 20, UiTheme.TEXT))
	var all := Profile.bestiary_list()
	var c: Array = UiTheme.card(Color(COL, 0.45), 12)
	col.add_child(c[0])
	var v: VBoxContainer = c[1]
	var seen := Profile.bestiary_count_seen()
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 12)
	v.add_child(h)
	h.add_child(UiTheme.icon_rect("book", 26, COL))
	var l := UiTheme.label("Fiches %d / %d" % [seen, all.size()], 20, UiTheme.TEXT)
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	h.add_child(l)
	var names: Array = Profile.bestiary_db()["tier_names"]
	for t in range(3):
		h.add_child(GearUi.pill("%s %d" % [str(names[t]), Profile.bestiary_count_tier(t + 1) - Profile.bestiary_count_tier(t + 2) if t < 2 else Profile.bestiary_count_tier(3)], TIER_COL[t + 1], 13))
	var bar := UiTheme.bar(COL, 8)
	bar.max_value = all.size()
	bar.value = seen
	v.add_child(bar)
	v.add_child(UiTheme.wrap("Chaque ennemi rencontré a sa fiche. Vaincs-en pour monter de palier : faiblesses au premier, conseil au bronze, cadre d'or au dernier.", 14, UiTheme.MUTED))
	var zones := {}
	for z in GameData.level_index()["zones"]:
		zones[int(z["id"])] = str(z["name"])
	var cur := -1
	var grid: GridContainer
	for e in all:
		var z := int(e["zone"])
		if z != cur:
			cur = z
			var n := 0
			var tot := 0
			for e2 in all:
				if int(e2["zone"]) == z:
					tot += 1
					if Profile.bestiary_seen(str(e2["kind"])):
						n += 1
			col.add_child(UiTheme.section("Zone %d · %s   %d / %d" % [z, str(zones.get(z, "")), n, tot], COL))
			grid = GridContainer.new()
			grid.columns = 4
			grid.add_theme_constant_override("h_separation", 8)
			grid.add_theme_constant_override("v_separation", 8)
			col.add_child(grid)
		grid.add_child(_cell(str(e["kind"])))


func _cell(k: String) -> Button:
	var seen := Profile.bestiary_seen(k)
	var tier := Profile.bestiary_tier(k)
	var boss := Profile.bestiary_rank(k) == "boss"
	var bt := Button.new()
	bt.custom_minimum_size = Vector2(0, 128)
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bt.focus_mode = Control.FOCUS_NONE
	var border: Color = TIER_COL[tier] if tier > 0 else (Color(UiTheme.MAGENTA, 0.6) if boss and seen else UiTheme.BORDER)
	var bg := Color(0.05, 0.04, 0.06, 0.9) if seen else Color(0.03, 0.03, 0.05, 0.85)
	bt.add_theme_stylebox_override("normal", UiTheme.box(bg, border, 10, 3 if tier == 3 else 2, 4))
	bt.add_theme_stylebox_override("hover", UiTheme.box(bg.lightened(0.06), border.lightened(0.2), 10, 3 if tier == 3 else 2, 4))
	bt.add_theme_stylebox_override("pressed", UiTheme.box(bg.lightened(0.1), border.lightened(0.3), 10, 3 if tier == 3 else 2, 4))
	bt.add_theme_stylebox_override("disabled", UiTheme.box(bg, border, 10, 2, 4))
	var v := VBoxContainer.new()
	v.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	v.offset_left = 4
	v.offset_right = -4
	v.offset_top = 6
	v.offset_bottom = -4
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bt.add_child(v)
	var tr := TextureRect.new()
	tr.texture = SpriteAtlas.single(str((GameData.units().get(k, {}) as Dictionary).get("sprite", k)))
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.custom_minimum_size = Vector2(0, 74)
	tr.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not seen:
		tr.modulate = Color(0.0, 0.0, 0.02, 0.8)
	v.add_child(tr)
	var l := UiTheme.label(unit_name(k) if seen else "???", 12, (TIER_COL[tier] if tier > 0 else UiTheme.TEXT) if seen else UiTheme.MUTED)
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(10, 0)
	l.max_lines_visible = 2
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	v.add_child(l)
	bt.disabled = not seen
	bt.pressed.connect(func() -> void:
		Snd.click()
		if _scroll != null:
			_scroll_y = _scroll.scroll_vertical
		kind = k
		_rebuild.call_deferred())
	return bt


# ---------------------------------------------------------------- la fiche

func _detail(col: VBoxContainer) -> void:
	var u: Dictionary = GameData.units().get(kind, {})
	var entry: Dictionary = (Profile.bestiary_db()["entries"] as Dictionary).get(kind, {})
	var tier := Profile.bestiary_tier(kind)
	var kills := Profile.bestiary_kills(kind)
	var boss := Profile.bestiary_rank(kind) == "boss"
	var el := str(u.get("element", "physique"))
	var head := HBoxContainer.new()
	col.add_child(head)
	var b := UiTheme.back_button("Bestiaire")
	b.pressed.connect(func() -> void:
		Snd.click()
		kind = ""
		_rebuild.call_deferred())
	head.add_child(b)
	head.add_child(UiTheme.spacer())
	# Vitrine : la figurine en volume sur son socle, éclairée à la lanterne.
	var stage := PanelContainer.new()
	stage.add_theme_stylebox_override("panel", UiTheme.box(Color(0.04, 0.03, 0.05, 0.85), Color(TIER_COL[tier] if tier > 0 else COL, 0.55), 14, 3 if tier == 3 else 2, 0))
	col.add_child(stage)
	var area := Control.new()
	area.custom_minimum_size = Vector2(0, 330)
	area.clip_contents = true
	stage.add_child(area)
	var glow := _Plinth.new()
	glow.col = elem_color(el)
	glow.gold = tier == 3
	glow.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(glow)
	var img := SpriteAtlas.single(str(u.get("sprite", kind))).get_image()
	var tt := HeroTurntable.new()
	tt.light = "lampe"
	tt.idle = ""
	tt.react = false
	tt.yaw = 0.35
	tt.px_scale = clampi(int(210.0 / float(maxi(img.get_height(), img.get_width() * 3 / 4))), 3, 12)
	tt.setup_model(HeroModel.from_icon(img, 3))
	tt.custom_minimum_size = Vector2.ZERO ## la vitrine décide de la place
	area.add_child(tt)
	tt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tt.offset_bottom = -44
	var cap := UiTheme.label("Glisse pour la faire tourner", 13, Color(UiTheme.MUTED, 0.8))
	cap.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cap.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_WIDE)
	cap.offset_top = -26
	cap.offset_bottom = -6
	cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(cap)
	# Nom, rang, élément, lieu ; portrait pour les boss qui en ont un.
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 12)
	col.add_child(nh)
	if PORTRAIT.has(kind):
		var pf := PanelContainer.new()
		pf.add_theme_stylebox_override("panel", UiTheme.box(UiTheme.PANEL2, UiTheme.MAGENTA, 10, 2, 3))
		var pr := TextureRect.new()
		pr.texture = PortraitArt.texture(str(PORTRAIT[kind]), "colere")
		pr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		pr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pr.custom_minimum_size = Vector2(84, 84)
		pf.add_child(pr)
		nh.add_child(pf)
	var nv := VBoxContainer.new()
	nv.add_theme_constant_override("separation", 4)
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nh.add_child(nv)
	nv.add_child(UiTheme.title(unit_name(kind).to_upper(), 30, TIER_COL[tier] if tier > 0 else UiTheme.TEXT))
	var tags := HBoxContainer.new()
	tags.add_theme_constant_override("separation", 6)
	nv.add_child(tags)
	tags.add_child(GearUi.pill(str(ROLE.get(str(u.get("role", "")), "Créature")), UiTheme.MAGENTA if boss else UiTheme.TEAL, 14))
	tags.add_child(GearUi.pill(str(BattleSim.ELEM_NAMES.get(el, el)), elem_color(el), 14))
	var zname := ""
	var zid := 0
	for e in Profile.bestiary_list():
		if str(e["kind"]) == kind:
			zid = int(e["zone"])
	for z in GameData.level_index()["zones"]:
		if int(z["id"]) == zid:
			zname = str(z["name"])
	tags.add_child(GearUi.pill(zname, COL, 14))
	# Paliers.
	col.add_child(_tiers_card(tier, kills))
	if not boss:
		col.add_child(_stats_row(u))
	col.add_child(UiTheme.section("Histoire", COL))
	col.add_child(UiTheme.wrap(str(entry.get("lore", "")), 18, UiTheme.TEXT))
	col.add_child(UiTheme.section("Faiblesses", COL))
	if kills > 0:
		for line in weaknesses(kind):
			var row := HBoxContainer.new()
			row.add_theme_constant_override("separation", 8)
			row.add_child(UiTheme.icon_rect(str(line[0]), 20, line[2]))
			var wl := UiTheme.wrap(str(line[1]), 16, UiTheme.TEXT)
			wl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(wl)
			col.add_child(row)
	else:
		col.add_child(UiTheme.wrap("Abats-en un pour découvrir ses faiblesses.", 16, UiTheme.MUTED))
	if entry.has("tip"):
		col.add_child(UiTheme.section("Conseil du chroniqueur", COL))
		if tier >= 1:
			col.add_child(UiTheme.wrap(str(entry["tip"]), 17, UiTheme.GOLD))
		else:
			col.add_child(UiTheme.wrap("Atteins le palier Bronze pour le lire.", 16, UiTheme.MUTED))
	if boss:
		_nightmare_block(col)


func _tiers_card(tier: int, kills: int) -> PanelContainer:
	var c: Array = UiTheme.card(Color(TIER_COL[tier] if tier > 0 else UiTheme.BORDER, 0.5), 12)
	var v: VBoxContainer = c[1]
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 10)
	v.add_child(h)
	var steps := Profile.bestiary_steps(kind)
	var names: Array = Profile.bestiary_db()["tier_names"]
	for t in range(3):
		var on := tier > t
		var m := VBoxContainer.new()
		m.add_theme_constant_override("separation", 0)
		m.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		h.add_child(m)
		var ic := UiTheme.icon_rect("star_fill" if on else "star", 28, TIER_COL[t + 1] if on else Color(UiTheme.MUTED, 0.5))
		ic.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		m.add_child(ic)
		var ml := UiTheme.label("%s · %d" % [str(names[t]), int(steps[t])], 13, TIER_COL[t + 1] if on else UiTheme.MUTED)
		ml.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		m.add_child(ml)
	var nxt := -1
	for s in steps:
		if kills < int(s):
			nxt = int(s)
			break
	var line := "Vaincus : %d" % kills
	if nxt > 0:
		line += " · prochain palier à %d" % nxt
	else:
		line += " · maîtrisé"
	v.add_child(UiTheme.label(line, 17, TIER_COL[tier] if tier > 0 else UiTheme.TEXT))
	var bar := UiTheme.bar(TIER_COL[mini(tier + 1, 3)], 8)
	var lo := 0 if tier == 0 else int(steps[tier - 1])
	bar.min_value = lo
	bar.max_value = nxt if nxt > 0 else maxi(1, kills)
	bar.value = kills
	v.add_child(bar)
	return c[0]


func _stats_row(u: Dictionary) -> HBoxContainer:
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 6)
	var hp := float(u.get("hp", 0))
	var atk := float(u.get("atk", 0))
	var spd := float(u.get("speed", 0))
	h.add_child(GearUi.pill("Vie : %s" % ("fragile" if hp < 25.0 else ("robuste" if hp < 80.0 else ("coriace" if hp < 250.0 else "colossale"))), UiTheme.GOOD, 14))
	h.add_child(GearUi.pill("Coups : %s" % ("légers" if atk < 11.0 else ("solides" if atk < 20.0 else ("lourds" if atk < 30.0 else "dévastateurs"))), UiTheme.DANGER, 14))
	h.add_child(GearUi.pill(("immobile" if spd <= 0.0 else ("lent" if spd < 0.8 else ("allure moyenne" if spd < 1.6 else ("rapide" if spd < 2.6 else "très rapide")))).capitalize(), UiTheme.CYAN, 14))
	return h


## Ce qui le blesse, ce qui lui résiste, et ses particularités : [icône, texte, couleur].
static func weaknesses(k: String) -> Array:
	var u: Dictionary = GameData.units().get(k, {})
	var el := str(u.get("element", "physique"))
	var out: Array = []
	var strong: Array[String] = []
	var resist: Array[String] = []
	for e in ELEMS:
		var a := BattleSim.affinity(e, el)
		if a > 1.0:
			strong.append(str(BattleSim.ELEM_NAMES[e]))
		elif a < 1.0:
			resist.append(str(BattleSim.ELEM_NAMES[e]))
	if not strong.is_empty():
		out.append(["target", "Sensible : %s (dégâts ×1,5)" % ", ".join(strong), UiTheme.GOOD])
	if not resist.is_empty():
		out.append(["shield", "Résiste : %s (dégâts ×0,75)" % ", ".join(resist), UiTheme.DANGER])
	if strong.is_empty() and resist.is_empty():
		out.append(["target", "Aucune affinité : tous les éléments le blessent autant.", UiTheme.MUTED])
	var traits := {
		"front_block": "Bloque les coups de face : les sorts de zone et les tirs le contournent.",
		"range": "Attaque à distance : il vise tes invocations avant qu'elles ne l'atteignent.",
		"heal_units": "Soigne ses alliés : abats-le en priorité.",
		"heal_boss": "Soigne le boss tant qu'il est debout.",
		"heal_nexus": "Régénère le Nexus.",
		"reflect": "Renvoie une partie des coups qu'il reçoit.",
		"death_pool": "Laisse une flaque de poison en mourant.",
		"fire_pool": "Laisse une flaque de feu en mourant.",
		"rebirth": "Renaît de ses cendres, sauf si le Givre l'achève.",
		"solar": "Plus fort le jour.",
		"aquatic": "Créature des eaux : à l'aise dans les courants.",
		"blink": "Se téléporte sans prévenir.",
		"cast_chill": "Ses sorts glacent et ralentissent.",
		"ignite": "Ses sorts embrasent le sol.",
		"hatch": "Éclot si on le laisse couver.",
		"lifesteal": "Se soigne en frappant.",
		"siege": "Frappe les remparts sans relâche.",
	}
	for t in traits.keys():
		if u.has(t):
			out.append(["lightning" if t in ["range", "blink", "cast_chill", "ignite"] else "moon", str(traits[t]), UiTheme.TEXT])
	return out


## Boss : son Cauchemar (à rejouer une fois le boss battu).
func _nightmare_block(col: VBoxContainer) -> void:
	var lid := Profile.boss_level_of(kind)
	if lid == "" or not Profile.nightmare_available(lid):
		return
	col.add_child(UiTheme.section("Cauchemar", UiTheme.MAGENTA))
	var c: Array = UiTheme.card(Color(UiTheme.MAGENTA, 0.6), 12)
	col.add_child(c[0])
	var v: VBoxContainer = c[1]
	var nm: Dictionary = Profile.nightmare_info(lid)
	v.add_child(UiTheme.title(str(nm.get("name", "Cauchemar")).to_upper(), 22, Color("ff8ab0")))
	v.add_child(UiTheme.wrap(str(nm.get("desc", "")), 15, UiTheme.TEXT))
	var rw := Profile.nightmare_reward(lid)
	if rw != "":
		var info := Profile.cosmetic_info(rw)
		var got := Profile.cosmetic_owned(rw)
		v.add_child(UiTheme.wrap(("Trophée gagné : %s" if got else "Trophée à gagner : %s") % str(info.get("name", rw)), 16, UiTheme.GOOD if got else UiTheme.GOLD))
	var rec := Profile.nightmare_record(lid)
	if int(rec.get("wins", 0)) > 0:
		v.add_child(UiTheme.label("Vaincu %d fois · meilleur temps %d s" % [int(rec["wins"]), int(rec.get("best", 0))], 14, UiTheme.MUTED))
	if not Profile.nightmare_unlocked(lid):
		v.add_child(UiTheme.wrap(Profile.nightmare_lock_text(lid), 15, UiTheme.MUTED))
		return
	var go := UiTheme.button("AFFRONTER LE CAUCHEMAR", 18)
	go.custom_minimum_size = Vector2(0, 54)
	go.add_theme_color_override("font_color", Color("ffd0e0"))
	go.add_theme_stylebox_override("normal", UiTheme.box(Color("3a0a1e"), Color("ff4a8a"), 12, 2, 8, Color("ff4a8a")))
	go.pressed.connect(func() -> void:
		Snd.click()
		nightmare.emit(lid))
	v.add_child(go)


## Socle de la vitrine : halo de l'élément, plateau en ellipse, cadre d'or pour une fiche maîtrisée.
class _Plinth extends Control:
	var col := Color.WHITE
	var gold := false

	func _draw() -> void:
		var cx := size.x * 0.5
		var by := size.y - 48.0
		for i in range(10):
			var k := 1.0 - float(i) / 10.0
			draw_circle(Vector2(cx, by - 120.0), 30.0 + 14.0 * float(i), Color(col, 0.035 * k))
		var pts := PackedVector2Array()
		for i in range(33):
			var a := float(i) / 32.0 * TAU
			pts.append(Vector2(cx + cos(a) * 120.0, by + sin(a) * 18.0))
		draw_colored_polygon(pts, Color(0.12, 0.09, 0.08, 0.95))
		draw_polyline(pts, Color(UiTheme.GOLD if gold else col, 0.7), 2.0)
		var pts2 := PackedVector2Array()
		for i in range(33):
			var a := float(i) / 32.0 * TAU
			pts2.append(Vector2(cx + cos(a) * 120.0, by + 14.0 + sin(a) * 18.0))
		draw_polyline(pts2, Color(0, 0, 0, 0.6), 2.0)
