class_name PetsScreen
extends Control
## Familiers (docs/design/49-bestiaire-cauchemars-familiers.md) : les petites créatures gagnées par les défis et
## la Tour des Échos. Celle qu'on emmène suit le héros à Havre-Aube, dans les cinématiques et sur la carte.

signal back

const COL := Color("8fe08a")

var sel := "" ## familier montré en grand


func _ready() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	UiTheme.backdrop(self, 0.5, 0.0, "campfire", "camp")
	sel = Profile.active_pet()
	if sel == "":
		var order: Array = Profile.pets_db()["order"]
		sel = str(order[0])
	_rebuild()
	# Vus : on retire l'annonce « nouveau ».
	Profile.pets_seen()


func _rebuild() -> void:
	for ch in get_children():
		if ch is ScrollContainer:
			ch.queue_free()
	var col := UiTheme.scroll_column(self, 680.0, 16.0)
	col.add_theme_constant_override("separation", 14)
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
	tv.add_child(UiTheme.title("FAMILIERS", 46, COL))
	tv.add_child(UiTheme.title("COMPAGNONS DE ROUTE", 20, UiTheme.TEXT))
	col.add_child(_showcase())
	var order: Array = Profile.pets_db()["order"]
	col.add_child(UiTheme.section("Ta ménagerie · %d / %d" % [Profile.pets_count(), order.size()], COL))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	col.add_child(grid)
	var fresh := Profile.pets_new()
	for id in order:
		grid.add_child(_card(str(id), fresh.has(str(id))))
	col.add_child(UiTheme.wrap("Les familiers se gagnent en réclamant des défis et en montant dans la Tour des Échos. Celui que tu emmènes te suit partout ; il ne combat pas.", 15, UiTheme.MUTED))


## Le familier choisi, en grand, qu'on fait tourner du doigt ; l'emmener ou le laisser.
func _showcase() -> PanelContainer:
	var info := Profile.pet_info(sel)
	var owned := Profile.pet_owned(sel)
	var c: Array = UiTheme.card(Color(COL, 0.5), 12)
	var v: VBoxContainer = c[1]
	var area := Control.new()
	area.custom_minimum_size = Vector2(0, 260)
	area.clip_contents = true
	v.add_child(area)
	var plinth := _Tuft.new()
	plinth.col = Color(str(info.get("color", "8fe08a")))
	plinth.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	plinth.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(plinth)
	var tt := HeroTurntable.new()
	tt.light = "aube"
	tt.yaw = PI - 0.7
	tt.px_scale = 8
	tt.setup_model(HeroModel.of_pet(sel))
	tt.custom_minimum_size = Vector2.ZERO
	area.add_child(tt)
	tt.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	tt.offset_bottom = -22
	if not owned:
		tt.modulate = Color(0.05, 0.05, 0.08, 0.85)
		tt.interactive = false
	var nh := HBoxContainer.new()
	nh.add_theme_constant_override("separation", 10)
	v.add_child(nh)
	var nv := VBoxContainer.new()
	nv.add_theme_constant_override("separation", 2)
	nv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nh.add_child(nv)
	nv.add_child(UiTheme.title(str(info.get("name", "")).to_upper() if owned else "???", 30, Color(str(info.get("color", "8fe08a"))) if owned else UiTheme.MUTED))
	nv.add_child(UiTheme.label(str(info.get("kind", "")), 16, UiTheme.TEXT))
	if owned:
		v.add_child(UiTheme.wrap(str(info.get("desc", "")), 16, UiTheme.TEXT))
		var on := Profile.active_pet() == sel
		var bt := UiTheme.button("IL T'ACCOMPAGNE · LAISSER" if on else "L'EMMENER", 17)
		bt.custom_minimum_size = Vector2(0, 52)
		bt.add_theme_color_override("font_color", UiTheme.GOOD if on else UiTheme.GOLD)
		bt.pressed.connect(func() -> void:
			Snd.sfx("ui_confirm", -4.0)
			Profile.set_active_pet("" if on else sel)
			_save()
			tt.play("victory")
			_rebuild.call_deferred())
		v.add_child(bt)
	else:
		var pr := Profile.pet_progress(sel)
		v.add_child(UiTheme.wrap("Pour le gagner : %s." % str(info.get("how", "")).to_lower(), 16, UiTheme.GOLD))
		var bar := UiTheme.bar(COL, 8)
		bar.max_value = int(pr[1])
		bar.value = int(pr[0])
		v.add_child(bar)
		v.add_child(UiTheme.label("%d / %d" % [int(pr[0]), int(pr[1])], 14, UiTheme.MUTED))
	return c[0]


func _card(id: String, fresh: bool) -> Button:
	var info := Profile.pet_info(id)
	var owned := Profile.pet_owned(id)
	var on := Profile.active_pet() == id
	var rb: Array = UiTheme.rich_button(108, "primary" if id == sel else "tile")
	var bt: Button = rb[0]
	var bh: HBoxContainer = rb[1]
	bt.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var tt := HeroTurntable.new()
	tt.interactive = false
	tt.px_scale = 4
	tt.yaw = PI - 0.7
	tt.light = "aube"
	tt.setup_model(HeroModel.of_pet(id))
	tt.custom_minimum_size = Vector2(76, 84)
	tt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if not owned:
		tt.modulate = Color(0.05, 0.05, 0.08, 0.85)
	bh.add_child(tt)
	var tv := VBoxContainer.new()
	tv.add_theme_constant_override("separation", 1)
	tv.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tv.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bh.add_child(tv)
	tv.add_child(UiTheme.label(str(info.get("name", "")) if owned else "???", 18, Color(str(info.get("color", "ffffff"))) if owned else UiTheme.MUTED))
	var sub := "Il t'accompagne" if on else (str(info.get("kind", "")) if owned else str(info.get("how", "")))
	var sl := UiTheme.label(sub, 12, UiTheme.GOOD if on else UiTheme.MUTED)
	sl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sl.custom_minimum_size = Vector2(10, 0)
	tv.add_child(sl)
	if fresh:
		tv.add_child(UiTheme.label("Nouveau !", 13, UiTheme.GOLD))
	bt.pressed.connect(func() -> void:
		Snd.click()
		sel = id
		_rebuild.call_deferred())
	return bt


func _save() -> void:
	Profile.save_local()
	if Cloud.instance != null:
		Cloud.instance.push()


## Touffe d'herbe sous le familier, à la couleur de sa lueur.
class _Tuft extends Control:
	var col := Color.WHITE

	func _draw() -> void:
		var cx := size.x * 0.5
		var by := size.y - 24.0
		for i in range(8):
			draw_circle(Vector2(cx, by - 70.0), 26.0 + 12.0 * float(i), Color(col, 0.03 * (1.0 - float(i) / 8.0)))
		var pts := PackedVector2Array()
		for i in range(33):
			var a := float(i) / 32.0 * TAU
			pts.append(Vector2(cx + cos(a) * 110.0, by + sin(a) * 16.0))
		draw_colored_polygon(pts, Color("1e3a22"))
		draw_polyline(pts, Color("4f8a34"), 2.0)
		for i in range(18):
			var x := cx - 100.0 + float(i) * 11.7
			var h := 6.0 + float((i * 7) % 5) * 2.0
			draw_line(Vector2(x, by - 4.0), Vector2(x + 2.0, by - 4.0 - h), Color("6fbf4a"), 2.0)
