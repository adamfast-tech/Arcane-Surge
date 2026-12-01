extends SceneTree
## Vérifie le raccord des premières poses équipées au repos, sur huit angles.

const Trial := preload("res://tools/hero_anim/walk_trial.gd")

func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	if args.size() != 1:
		push_error("Dossier des épreuves requis")
		quit(1)
		return
	var dir := args[0]
	for animation in ["idle", "hit", "victory"]:
		var trial: Variant = JSON.parse_string(FileAccess.get_file_as_string("%s/%s-trial.json" % [dir, animation]))
		var sheet := Image.load_from_file("%s/%s-trial.png" % [dir, animation])
		if not trial is Dictionary or sheet == null:
			push_error("Épreuve manquante : " + animation)
			quit(1)
			return
		Trial.install(sheet, trial, animation)
	var model := HeroModel.of_sprite({"head": "capuche", "eyes": "violet", "outfit": "nuit"},
		"elfe", "necromancien", {}, {"weapon": {"t": "baton", "m": "wood", "r": "rare"}})
	for row in range(8):
		var yaw := PI + float(row) * TAU / 8.0
		var rest := model.frame_at(yaw, "idle", 0)
		rest.save_png("%s/idle-depart-%d.png" % [dir, row])
		for animation in ["hit", "victory"]:
			var pose := HeroModel.pose(animation, 0)
			pose["_anim"] = animation
			pose["_f"] = 0
			# L'éclair du coup reçu reste voulu ; on compare ici la pose et l'équipement.
			pose.erase("_flash")
			var image := model.render(yaw, pose)
			if image.get_data() != rest.get_data():
				push_error("Raccord incorrect : %s vue %d" % [animation, row])
				quit(1)
				return
			image.save_png("%s/%s-depart-%d.png" % [dir, animation, row])
	print("OK : début du coup reçu et de la victoire identique au repos équipé aux huit angles")
	quit()
