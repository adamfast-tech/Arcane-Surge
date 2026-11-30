extends SceneTree
## Exemple de sonde : rend le héros (prototype) sur 64 angles en PNG. À copier dans tmp_probe/ puis :
## godot --headless --path . --script res://tmp_probe/probe_exemple.gd -- <sauvegarde.json> <dossier_sortie>
func _init() -> void:
	var args := OS.get_cmdline_user_args()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(args[0]))
	for k in (d as Dictionary).keys():
		Profile.data[k] = d[k]
	var m := HeroModel.of_sprite(Profile.look(), Profile.race(), Profile.player_class(), {}, {})
	for i in range(64):
		var yaw := PI + float(i) * TAU / 64.0
		var im := m.frame_at(yaw, "idle", (i / 4) % 4, "jour").duplicate()
		im.resize(im.get_width() * 4, im.get_height() * 4, Image.INTERPOLATE_NEAREST)
		im.save_png("%s/spin_%02d.png" % [args[1], i])
	quit()
