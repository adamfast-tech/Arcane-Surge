extends SceneTree
## Rend l'épreuve de marche avec le moteur du jeu et teste les calques.
## godot --headless --path . --script res://tools/hero_anim/walk_trial.gd -- <dossier_sortie>

static func install(sheet: Image, trial: Dictionary, animation: String = "walk") -> void:
	HeroSprite._load()
	HeroSprite.use_volume = false
	HeroSprite.show_gear = true
	var anim := {"sheet": trial["sheet"], "views": []}
	if trial.has("mirror_phase"):
		anim["mirror_phase"] = trial["mirror_phase"]
	HeroSprite._man["anims"][animation] = anim
	var cell := Vector2i(int(trial["cell"][0]), int(trial["cell"][1]))
	for row in trial["views"].size():
		var source := int(trial["views"][row])
		var view := HeroSprite.view_of(PI + deg_to_rad(float(trial["angles"][row])))
		anim["views"].append(view)
		for f in int(HeroModel.ANIMS[animation]["frames"]):
			var img := sheet.get_region(Rect2i(Vector2i(f, row) * cell, cell))
			var hs: Array = trial["hands"][source][f]
			var hands := [HeroSprite._v2(hs[0]), HeroSprite._v2(hs[1])]
			var neck := HeroSprite._v2(trial["neck"][source][f])
			var back := HeroSprite._v2(trial["back"][source][f])
			var skin_pixels: Array = trial["skin_pixels"][source][f] if trial.has("skin_pixels") else []
			var frame := HeroSprite._view(img, hands, neck, back, skin_pixels)
			frame["drawn"] = true
			if trial.has("right_wrist_pitch_offset"):
				frame["right_wrist_pitch_offset"] = trial["right_wrist_pitch_offset"][source][f]
			if trial.has("static_equipment_frames"):
				frame["static_equipment"] = trial["static_equipment_frames"].any(func(index: Variant) -> bool: return int(index) == f)
			var key := "%s|%d|%d" % [trial["sheet"], view, f]
			HeroSprite._sheet_cache[key] = frame


func _initialize() -> void:
	if OS.get_cmdline_user_args().size() != 1:
		push_error("Dossier d'épreuve requis")
		quit(1)
		return
	var dir := OS.get_cmdline_user_args()[0]
	var trial: Variant = JSON.parse_string(FileAccess.get_file_as_string(dir + "/walk-trial.json"))
	var sheet := Image.load_from_file(dir + "/walk-trial.png")
	if not trial is Dictionary or sheet == null or sheet.get_size() != Vector2i(512, 360):
		push_error("Planche ou manifeste invalide")
		quit(1)
		return
	install(sheet, trial)
	var errors := _check_trial(dir, trial)
	if errors.is_empty():
		print("OK marche : 8 angles × 8 images, miroirs en phase et équipement indépendant")
	else:
		push_error("\n".join(errors))
	quit(int(not errors.is_empty()))


func _check_trial(dir: String, trial: Dictionary) -> Array[String]:
	var errors: Array[String] = []
	var look := {"head": "capuche", "eyes": "violet", "outfit": "nuit"}
	var gear := {"weapon": {"t": "baton", "m": "wood", "r": "rare"},
		"offhand": {"t": "orbe", "m": "glass", "r": "rare"}}
	var model := HeroModel.of_sprite(look, "elfe", "necromancien", {}, gear)
	var with_back := HeroModel.of_sprite(look, "elfe", "necromancien", {},
		{"weapon": gear["weapon"], "offhand": {"t": "carquois", "m": "leather", "r": "rare"}})
	var layers: Dictionary = model.sprite["layers"]
	if not layers.has_all(["wpnR", "wpnL"]) or not with_back.sprite["layers"].has("back"):
		return ["Calques synthétiques manquants"]
	var back_layer: HeroModel = with_back.sprite["layers"]["back"]
	var walk: Dictionary = HeroSprite._man["anims"]["walk"]
	for row in range(8):
		var yaw := PI + float(row) * TAU / 8.0
		var view := HeroSprite.view_of(yaw)
		if view != row * HeroSprite.count() / 8:
			errors.append("Angle inattendu : %d" % view)
		var unique := {}
		var grips := [{}, {}, {}, {}]
		var fwd := Vector3(-sin(yaw), 0.0, -cos(yaw))
		var visible := {}
		for f in int(HeroModel.ANIMS["walk"]["frames"]):
			var frame := HeroSprite._sheet_frame(walk, view, f)
			if row > 4 and not _mirror_matches(walk, frame, view, f, int(trial["mirror_phase"])):
				errors.append("Miroir désynchronisé : angle %d image %d" % [view, f])
			var body: Image = frame["img"]
			unique[body.get_data()] = true
			var sockets: Array = frame["hands"] + [frame["neck"], frame["back"]]
			for i in sockets.size():
				var p := Vector2i(sockets[i])
				grips[i][p] = true
				if not Rect2i(Vector2i.ZERO, body.get_size()).has_point(p):
					errors.append("Ancre hors cadre : angle %d image %d ancre %d" % [view, f, i])
			var pose := HeroModel.pose("walk", f)
			pose["_anim"] = "walk"
			pose["_f"] = f
			var equipped := model.frame_at(yaw, "walk", f)
			model.sprite["layers"] = {}
			var bare := model.render(yaw, pose)
			for item in ["wpnR", "wpnL"]:
				model.sprite["layers"] = {item: layers[item]}
				# La silhouette peut masquer complètement une pièce du côté éloigné.
				var pivot: Vector3 = HeroModel.HERO_PIVOTS[item]
				if model.render(yaw, pose).get_data() != bare.get_data():
					visible[item] = true
				elif pivot.dot(fwd) < -0.01:
					errors.append("Calque proche %s masqué : angle %d image %d" % [item, view, f])
			model.sprite["layers"] = layers
			# Teste le carquois isolé : la cape peut le masquer entièrement une fois composé.
			var back_img := Image.create_empty(model.iw(), model.ih(), false, Image.FORMAT_RGBA8)
			var offset := Vector2((model.iw() - body.get_width()) * 0.5,
				model.ih() - HeroSprite.RES - body.get_height())
			var back: Vector2 = frame["back"]
			HeroSprite._pin(back_layer, yaw, pose, "jour", "back", HeroModel.HERO_PIVOTS["back"],
				back + offset, back_img, true)
			if back_img.get_used_rect().size == Vector2i.ZERO:
				errors.append("Calque de dos vide : angle %d image %d" % [view, f])
			for spec in [["corps", bare], ["equipement", equipped]]:
				var image: Image = spec[1]
				if image.save_png("%s/%s-%d-%d.png" % [dir, spec[0], row, f]) != OK:
					errors.append("Impossible d'enregistrer un rendu")
		if unique.size() != 8:
			errors.append("Images identiques à l'angle %d" % view)
		if not visible.has_all(["wpnR", "wpnL"]):
			errors.append("Une pièce n'apparaît dans aucune pose à l'angle %d" % view)
		for positions: Dictionary in grips:
			if positions.size() < 3:
				errors.append("Ancre quasi fixe à l'angle %d" % view)
	return errors


func _mirror_matches(walk: Dictionary, frame: Dictionary, view: int, f: int, phase: int) -> bool:
	var source := HeroSprite._sheet_frame(walk, HeroSprite.src_of(view), (f + phase) % 8)
	var expected := (source["img"] as Image).duplicate() as Image
	expected.flip_x()
	if (frame["img"] as Image).get_data() != expected.get_data():
		return false
	var last_x := float(expected.get_width() - 1)
	var hands: Array = source["hands"]
	for i in range(2):
		var opposite: Vector2 = hands[1 - i]
		if frame["hands"][i] != Vector2(last_x - opposite.x, opposite.y):
			return false
	return true
