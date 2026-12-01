extends SceneTree
## Rend le repos et le sort, et la marche si demandée, aux huit angles de l'épreuve.

const Trial := preload("res://tools/hero_anim/walk_trial.gd")


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.is_empty() or args.size() > 2 or (args.size() == 2 and args[1] != "--with-walk"):
		push_error("Dossier d'épreuve requis, option --with-walk")
		quit(1)
		return
	var dir := args[0]
	var errors: Array[String] = []
	var animations: Array[String] = ["idle", "cast"]
	if args.size() == 2:
		animations.insert(1, "walk")
	for animation in animations:
		var trial: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s-trial.json" % [dir, animation]))
		var sheet := Image.load_from_file("%s/%s-trial.png" % [dir, animation])
		var count := int(HeroModel.ANIMS[animation]["frames"])
		var rows := 8 if animation == "cast" else 5
		if not trial is Dictionary or sheet == null or sheet.get_size() != Vector2i(64 * count, 72 * rows):
			errors.append("Planche invalide : " + animation)
			continue
		Trial.install(sheet, trial, animation)
	if errors.is_empty():
		errors = _render_poses(dir, animations)
	if errors.is_empty():
		print("OK poses : %s, prise du bâton vérifiée aux huit angles" % ", ".join(animations))
	else:
		push_error("\n".join(errors))
	quit(int(not errors.is_empty()))


func _render_poses(dir: String, animations: Array[String]) -> Array[String]:
	var errors: Array[String] = []
	var model := HeroModel.of_sprite({"head": "capuche", "eyes": "violet", "outfit": "nuit"},
		"elfe", "necromancien", {}, {"weapon": {"t": "baton", "m": "wood", "r": "rare"}})
	var layers: Dictionary = model.sprite["layers"]
	if not layers.has("wpnR"):
		return ["Calque du bâton absent"]
	var staff: HeroModel = layers["wpnR"]
	var source_margin := HeroSprite.LAYER_MARGIN
	var staff_margin := Vector2i.ONE * source_margin * 2
	for row in range(8):
		var yaw := PI + float(row) * TAU / 8.0
		var view := HeroSprite.view_of(yaw)
		var idle := HeroSprite._sheet_frame(HeroSprite._man["anims"]["idle"], view, 0)
		var rest := model.frame_at(yaw, "idle", 0).get_data()
		for animation in animations:
			var manifest: Dictionary = HeroSprite._man["anims"][animation]
			var count := int(HeroModel.ANIMS[animation]["frames"])
			var unique := {}
			var idle_pixels := PackedByteArray()
			var idle_staff := Rect2i()
			var idle_staff_pixels := PackedByteArray()
			for f in range(count):
				var frame := HeroSprite._sheet_frame(manifest, view, f)
				var body: Image = frame["img"]
				var grip := Vector2i(frame["hands"][0])
				unique[body.get_data()] = true
				for point: Vector2 in frame["hands"] + [frame["neck"], frame["back"]]:
					if not Rect2i(Vector2i.ZERO, body.get_size()).has_point(Vector2i(point)):
						errors.append("Ancre hors cadre : %s %d %d" % [animation, row, f])
				if animation == "cast" and f in [0, count - 1] and body.get_data() != (idle["img"] as Image).get_data():
					errors.append("La pose de sort ne rejoint pas le repos à l'angle %d" % row)
				var equipped := model.frame_at(yaw, animation, f)
				if animation == "cast" and f in [0, count - 1] and equipped.get_data() != rest:
					errors.append("Le sort équipé ne rejoint pas le repos : vue %d, pose %d" % [row, f + 1])
				var pose := HeroModel.pose(animation, f)
				pose["_anim"] = animation
				pose["_f"] = f
				var equipment_pose := HeroSprite._equipment_pose(pose, frame)
				var uncropped := staff.render(yaw, equipment_pose, "jour", 2 * source_margin)
				var source_rect := Rect2i(Vector2i.ONE * source_margin,
					Vector2i(staff.iw(), staff.ih()) + 2 * source_margin * Vector2i.ONE)
				if not source_rect.encloses(uncropped.get_used_rect()):
					errors.append("Projection source trop étroite : %s, vue %d, pose %d" % [animation, row, f + 1])
				var wide := Image.create_empty(model.iw() + 2 * staff_margin.x, model.ih() + 2 * staff_margin.y,
					false, Image.FORMAT_RGBA8)
				grip += Vector2i((model.iw() - body.get_width()) / 2, model.ih() - HeroSprite.RES - body.get_height())
				HeroSprite._pin(staff, yaw, equipment_pose, "jour", "wpnR", HeroModel.HERO_PIVOTS["wpnR"],
					Vector2(grip + staff_margin), wide, true)
				var staff_rect := wide.get_used_rect()
				if animation == "idle" and staff_rect.has_area():
					var staff_pixels := wide.get_region(staff_rect).get_data()
					if f == 0:
						idle_pixels = equipped.get_data()
						idle_staff = staff_rect
						idle_staff_pixels = staff_pixels
					elif f in [1, 3] and equipped.get_data() != idle_pixels:
						errors.append("Équipement instable au repos : vue %d, pose %d" % [row, f + 1])
					elif f == 2 and (staff_rect != Rect2i(idle_staff.position + Vector2i.UP, idle_staff.size)
							or staff_pixels != idle_staff_pixels):
						errors.append("La respiration déforme le bâton : vue %d" % row)
				# Compare au rendu de référence, cadré plus large aux deux étapes.
				uncropped.resize(uncropped.get_width() * 2, uncropped.get_height() * 2, Image.INTERPOLATE_NEAREST)
				HeroSprite._thin_outline(uncropped)
				var expected := uncropped.get_used_rect()
				var pivot := staff.project(yaw, equipment_pose, "wpnR", HeroModel.HERO_PIVOTS["wpnR"]) + Vector2(staff_margin)
				expected.position += Vector2i((Vector2(grip + staff_margin) - 2.0 * pivot).round())
				if not expected.has_area() or staff_rect != expected:
					errors.append("Bâton tronqué avant composition : %s, vue %d, pose %d" % [animation, row, f + 1])
				var frame_rect := Rect2i(staff_margin + Vector2i.ONE, equipped.get_size() - 2 * Vector2i.ONE)
				if not staff_rect.has_area() or not frame_rect.encloses(staff_rect):
					errors.append("Bâton coupé : %s, vue %d, pose %d, emprise %s" %
						[animation, row, f + 1, staff_rect.position - staff_margin])
				if animation == "cast" and f == 2 and row in [1, 2] and staff_rect.position.x - staff_margin.x < 6:
					errors.append("Marge gauche insuffisante à la pose 3, vue %d" % row)
				var used := equipped.get_used_rect()
				if not Rect2i(Vector2i.ONE, equipped.get_size() - 2 * Vector2i.ONE).encloses(used):
					errors.append("Rendu au bord du cadre : %s %d %d" % [animation, row, f])
				model.sprite["layers"] = {}
				var bare := model.render(yaw, pose)
				model.sprite["layers"] = layers
				if animation == "cast" and f in [2, 3, 4]:
					if (f == 2 or row >= 3) and not _staff_gem_visible(equipped, bare, grip.y):
						errors.append("Gemme masquée : vue %d, pose %d" % [row, f + 1])
					if (frame["hands"][0] as Vector2).y >= (idle["hands"][0] as Vector2).y - 10:
						errors.append("La main droite ne porte pas le geste : vue %d, pose %d" % [row, f + 1])
					if absf((frame["hands"][1] as Vector2).y - (idle["hands"][1] as Vector2).y) > 1:
						errors.append("La main gauche quitte la pose de repos : vue %d, pose %d" % [row, f + 1])
					var contact := Rect2i(grip - Vector2i(4, 4), Vector2i(9, 9))
					if equipped.get_region(contact).get_data() == bare.get_region(contact).get_data():
						errors.append("Bâton hors de la prise : vue %d, pose %d" % [row, f])
				for spec in [["corps", bare], ["equipement", equipped]]:
					var image: Image = spec[1]
					if image.save_png("%s/%s-%s-%d-%d.png" % [dir, animation, spec[0], row, f]) != OK:
						errors.append("Impossible d'enregistrer un rendu")
			var distinct := {"idle": 2, "cast": 6, "walk": 8}
			if unique.size() < int(distinct[animation]):
				errors.append("Poses trop proches : %s, vue %d" % [animation, row])
	return errors


func _staff_gem_visible(image: Image, bare: Image, grip_y: int) -> bool:
	# Gemme turquoise du bâton d'essai, au-dessus de la main.
	for y in range(grip_y - 8):
		for x in range(image.get_width()):
			var c := image.get_pixel(x, y)
			if c.a > 0.5 and c.g > 0.6 and c.g > c.r and c.b > c.r and c != bare.get_pixel(x, y):
				return true
	return false
