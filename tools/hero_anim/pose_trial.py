"""Construit les épreuves de repos et de sort à huit angles."""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw, ImageOps

from walk_trial import CELL, SOURCE, TOP, VIEWS, apply_front_face, cut, decompose, face_pixels, reference_view

IDLE_FRAMES = 4
CAST_LIFT = (0, 1, -1, -1, 0, 0, 0)
# Inclinaison du poignet pendant le geste, par vue, pour dégager la gemme du bâton.
CAST_WRIST = (
    (0,) * 7,
    (0, 0, 6, 0, 0, 0, 0),
    (0, 0, 6, 0, 0, 0, 0),
    (0, 0, 0, 4, 10, 0, 0),
    (0, 0, 0, 4, 4, 0, 0),
    (0, 0, 6, 4, 10, 0, 0),
    (0, 0, 4, 6, 8, 0, 0),
    (0, 0, 6, 4, 4, 0, 0),
)
SHOULDERS = ((9, 29), (7, 29), (8, 29), (18, 30), (26, 29), (20, 29), (12, 29), (13, 29))
# Coude et main droite à l’armement, à la frappe et au retour.
CAST_ARMS = (
    (None, ((7, 36), (11, 28)), ((6, 27), (2, 20)), ((5, 27), (1, 20)),
     ((5, 28), (2, 22)), ((7, 34), (6, 31)), None),
    (None, ((5, 36), (7, 29)), ((5, 28), (8, 23)), ((4, 27), (7, 23)),
     ((5, 28), (8, 24)), ((4, 34), (3, 33)), None),
    (None, ((5, 36), (3, 29)), ((5, 28), (6, 24)), ((4, 27), (5, 24)),
     ((5, 28), (6, 25)), ((5, 34), (1, 33)), None),
    (None, ((22, 35), (24, 28)), ((21, 28), (18, 22)), ((21, 27), (18, 22)),
     ((21, 28), (19, 23)), ((22, 34), (23, 33)), None),
    (None, ((28, 35), (25, 28)), ((28, 27), (32, 21)), ((29, 27), (33, 21)),
     ((29, 28), (32, 22)), ((28, 34), (29, 33)), None),
    (None, ((23, 35), (22, 28)), ((22, 28), (25, 22)), ((22, 27), (25, 22)),
     ((22, 28), (24, 23)), ((22, 34), (23, 33)), None),
    (None, ((12, 35), (11, 29)), ((13, 29), (18, 24)), ((14, 28), (19, 24)),
     ((14, 29), (18, 25)), ((13, 34), (15, 33)), None),
    (None, ((13, 35), (12, 28)), ((15, 28), (20, 23)), ((15, 27), (21, 23)),
     ((15, 28), (20, 24)), ((14, 34), (16, 33)), None),
)


def body_pose(body, dy):
    # L’élan s’arrête à la taille. L’ourlet et les pieds restent posés.
    pose = Image.new("RGBA", CELL)
    ox = (CELL[0] - body.width) // 2
    pose.alpha_composite(body.crop((0, 0, body.width, 36)), (ox, TOP + dy))
    middle = body.crop((0, 36, body.width, 43)).resize((body.width, 7 - dy), Image.Resampling.NEAREST)
    pose.alpha_composite(middle, (ox, TOP + 36 + dy))
    pose.alpha_composite(body.crop((0, 43, body.width, 64)), (ox, TOP + 43))
    return pose


def casting_arm(shoulder, elbow, hand):
    layer = Image.new("RGBA", CELL)
    draw = ImageDraw.Draw(layer)
    draw.line((shoulder, elbow, hand), fill="#12101d", width=5, joint="curve")
    draw.line((shoulder, elbow, hand), fill="#343040", width=3, joint="curve")
    draw.line((shoulder, elbow), fill="#49405a", width=1)
    x, y = hand
    draw.rounded_rectangle((x - 2, y - 2, x + 2, y + 2), 1, fill="#2c2533", outline="#100c18")
    draw.point((x, y - 1), fill="#524454")
    return layer


def render_pose(source, arm_free, anchors, view, anim, frame):
    dy = 0 if anim == "idle" else CAST_LIFT[frame]
    ox = (CELL[0] - source.width) // 2

    def place(point):
        return [point[0] + ox, point[1] + TOP + dy]

    joints = CAST_ARMS[view][frame] if anim == "cast" else None
    pose = body_pose(arm_free if joints else source, dy)
    hands = [place(point) for point in anchors["hands"]]
    if joints:
        elbow, grip = joints
        hands[0] = place(grip)
        arm = casting_arm(tuple(place(SHOULDERS[view])), tuple(place(elbow)), tuple(hands[0]))
        if view == 0 or view >= 5:
            pose.alpha_composite(arm)
        else:
            arm.alpha_composite(pose)
            pose = arm
    return pose, {"hands": hands, "neck": place(anchors["neck"]), "back": place(anchors["back"]),
                  "skin_pixels": [place(point) for point in anchors["skin_pixels"]]}


def view_source(reference, view):
    mirrored = view > 4
    source_view = 8 - view if mirrored else view
    anchors = reference["views"][source_view * 2]
    source = reference_view(source_view, anchors["file"])
    anchors = {**anchors, "skin_pixels": face_pixels(source, source_view)}
    arm_free = source.copy()
    clean, _, _ = decompose(source, VIEWS[source_view])
    _, mask = cut(source, VIEWS[source_view]["arms"][int(mirrored)])
    arm_free.paste(clean, mask=mask)
    if not mirrored:
        return source, arm_free, anchors

    def mirror(point):
        return [source.width - 1 - point[0], point[1]]

    mirrored_anchors = {key: mirror(anchors[key]) for key in ("neck", "back")}
    mirrored_anchors["hands"] = [mirror(point) for point in reversed(anchors["hands"])]
    mirrored_anchors["skin_pixels"] = [mirror(point) for point in anchors["skin_pixels"]]
    return ImageOps.mirror(source), ImageOps.mirror(arm_free), mirrored_anchors


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    output = parser.parse_args().output
    output.mkdir(parents=True, exist_ok=True)
    reference = json.loads((SOURCE / "hero.json").read_text())
    for anim, count in (("idle", IDLE_FRAMES), ("cast", len(CAST_LIFT))):
        rows = 5 if anim == "idle" else len(CAST_ARMS)
        views = list(range(rows))
        manifest = {"sheet": f"{anim}-trial.png", "cell": CELL, "angles": [45 * v for v in views], "views": views}
        if anim == "cast":
            manifest["right_wrist_pitch_offset"] = CAST_WRIST
            manifest["static_equipment_frames"] = [0, count - 1]
        for key in ("hands", "neck", "back", "skin_pixels"):
            manifest[key] = [[] for _ in views]
        sheet = Image.new("RGBA", (CELL[0] * count, CELL[1] * rows))
        for view in views:
            source, arm_free, anchors = view_source(reference, view)
            for frame in range(count):
                cell, sockets = render_pose(source, arm_free, anchors, view, anim, frame)
                if view == 0:
                    apply_front_face(cell, sockets)
                sheet.alpha_composite(cell, (frame * CELL[0], view * CELL[1]))
                for key, point in sockets.items():
                    manifest[key][view].append(point)
        sheet.save(output / manifest["sheet"])
        (output / f"{anim}-trial.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    main()
