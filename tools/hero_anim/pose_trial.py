"""Construit les épreuves de repos et de sort à trois angles."""
import argparse
import json
from pathlib import Path

from PIL import Image, ImageDraw

from walk_trial import CELL, SOURCE, TOP, VIEWS, cut, decompose

IDLE = (0, 0, -1, 0)
CAST_LIFT = (0, 1, -1, -1, 0, 0, 0)
# À la sortie du sort, redresse le bâton de six degrés sur les vues latérales.
CAST_WRIST = ((0,) * 7, (0, 0, 6, 0, 0, 0, 0), (0, 0, 6, 0, 0, 0, 0))
SHOULDERS = ((9, 29), (7, 29), (8, 29))
# Coude et main droite à l’armement, à la frappe et au retour.
CAST_ARMS = (
    (None, ((7, 36), (11, 28)), ((6, 27), (2, 20)), ((5, 27), (1, 20)),
     ((5, 28), (2, 22)), ((7, 34), (6, 31)), None),
    (None, ((5, 36), (7, 29)), ((5, 28), (8, 23)), ((4, 27), (7, 23)),
     ((5, 28), (8, 24)), ((4, 34), (3, 33)), None),
    (None, ((5, 36), (3, 29)), ((5, 28), (6, 24)), ((4, 27), (5, 24)),
     ((5, 28), (6, 25)), ((5, 34), (1, 33)), None),
)


def body_pose(body, dy):
    # La respiration et l’élan s’arrêtent à la taille. L’ourlet et les pieds restent posés.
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
    dy = (IDLE if anim == "idle" else CAST_LIFT)[frame]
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
        if view == 0:
            pose.alpha_composite(arm)
        else:
            arm.alpha_composite(pose)
            pose = arm
    return pose, {"hands": hands, "neck": place(anchors["neck"]), "back": place(anchors["back"])}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    output = parser.parse_args().output
    output.mkdir(parents=True, exist_ok=True)
    reference = json.loads((SOURCE / "hero.json").read_text())
    for anim, count in (("idle", len(IDLE)), ("cast", len(CAST_LIFT))):
        manifest = {"sheet": f"{anim}-trial.png", "cell": CELL, "angles": [0, 45, 90], "views": [0, 1, 2]}
        if anim == "cast":
            manifest["right_wrist_pitch_offset"] = CAST_WRIST
        for key in ("hands", "neck", "back"):
            manifest[key] = [[], [], []]
        sheet = Image.new("RGBA", (CELL[0] * count, CELL[1] * 3))
        for view in range(3):
            anchors = reference["views"][view * 2]
            source = Image.open(SOURCE / anchors["file"]).convert("RGBA")
            arm_free = source.copy()
            clean, _, _ = decompose(source, VIEWS[view])
            _, mask = cut(source, VIEWS[view]["arms"][0])
            arm_free.paste(clean, mask=mask)
            for frame in range(count):
                cell, sockets = render_pose(source, arm_free, anchors, view, anim, frame)
                sheet.alpha_composite(cell, (frame * CELL[0], view * CELL[1]))
                for key, point in sockets.items():
                    manifest[key][view].append(point)
        sheet.save(output / manifest["sheet"])
        (output / f"{anim}-trial.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    main()
