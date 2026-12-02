class_name NecromancerActor
extends CasterVox
## Modèle articulé optionnel du joueur. La simulation pilote les mêmes événements que CasterVox.

static var enabled := false
const MODEL := "res://assets/hero/necromancien_3d/necromancien.glb"
const PARTS := {"body": "Torso", "head": "Head", "armR": "ArmR", "armL": "ArmL",
	"legR": "LegR", "legL": "LegL", "cape": "Cape", "wpnR": "GripR", "wpnL": "GripL"}

var actor: Node3D
var joints := {}
var rig: Node3D
var root_rest: Vector3

static func create(arena: Node3D, height: float) -> NecromancerActor:
	var scene := load(MODEL) as PackedScene
	if scene == null:
		return null
	var visual := NecromancerActor.new()
	visual.actor = scene.instantiate() as Node3D
	visual.rig = visual.actor.find_child("Torso", true, false).get_parent() as Node3D
	visual.root_rest = visual.rig.position
	for key: String in PARTS:
		visual.joints[key] = visual.actor.find_child(PARTS[key], true, false)
	# La hauteur de l'atlas est celle d'un panneau toujours face à la caméra.
	# La caméra plongeante raccourcit la silhouette d'un véritable volume.
	visual.actor.scale = Vector3.ONE * height * 1.37 / 2.02
	arena.add_child(visual.actor)
	visual._show("idle", 0)
	return visual

func _show(anim: String, frame: int) -> bool:
	var pose := {} if anim == "idle" else HeroModel.pose(anim, frame)
	for key: String in joints:
		var joint: Node3D = joints[key]
		var angles: Vector3 = pose.get(key, [Vector3.ZERO])[0]
		joint.rotation_degrees = Vector3(-angles.x, -angles.y, angles.z)
		if key == "cape":
			joint.rotation *= 0.3
	rig.position = root_rest
	if pose.has("root"):
		rig.position.y += (pose["root"][1] as Vector3).y * 0.043
	actor.rotation.y = PI - yaw
	return true

func spell_origin() -> Vector3:
	return (joints["wpnR"] as Node3D).global_position
