"""Construit l'épreuve de marche à trois vues depuis la planche de référence.

Usage : python3 tools/hero_anim/walk_trial.py <dossier_sortie>
Les fichiers d'origine et le manifeste chargé en jeu sont préservés.
"""
from pathlib import Path
import argparse
import json

from PIL import Image, ImageDraw, ImageEnhance


SOURCE = Path(__file__).resolve().parents[2] / "assets" / "hero" / "encapuchonne"
CELL = (64, 72)
TOP = 8

# Contact, compression, passage, montée, puis les mêmes poses sur l'autre pied.
BOB = (0, 1, 0, -1, 0, 1, 0, -1)
STRIDE = (1, 0.75, 0, -0.75, -1, -0.75, 0, 0.75)
LIFT = (0, 0, 0, 0, 0, 1, 3, 2)
FRONT_LIFT = (0, 0, 0, 1, 2, 4, 5, 3)
FRONT_LEAN = (-1, -1, 0, 1, 1, 1, 0, -1)
CAPE_SWING = (0, 2, 3, 2, 0, -2, -3, -2)
TABARD_SWING = (-1, 0, 1, 2, 1, 0, -1, -2)

# Les polygones suivent les pixels des avant-bras et des bottes de la planche.
# Une pièce cachée de profil garde son ancre même sans pixels visibles.
VIEWS = (
    {
        "arms": (
            ((8, 33), (10, 34), (11, 37), (9, 41), (7, 43), (5, 42), (5, 39)),
            ((24, 34), (27, 34), (29, 38), (28, 42), (25, 43), (23, 41)),
        ),
        "boots": (
            ((11, 54), (15, 54), (16, 61), (15, 63), (8, 63), (8, 60), (10, 57)),
            ((21, 54), (25, 54), (25, 58), (28, 60), (28, 63), (21, 63), (20, 61)),
        ),
        "arm_step": 2,
        "foot_step": 3,
        "tabard": (16, 8),
    },
    {
        "arms": (
            ((7, 33), (9, 36), (9, 39), (7, 42), (5, 42), (4, 40)),
            ((22, 34), (25, 35), (26, 39), (25, 43), (22, 43), (20, 39)),
        ),
        "boots": (
            ((10, 54), (14, 54), (15, 58), (13, 61), (12, 63), (7, 63), (7, 60)),
            ((19, 54), (23, 54), (23, 58), (26, 60), (26, 63), (17, 63), (17, 61)),
        ),
        "arm_step": 3,
        "foot_step": 4,
        "tabard": (13, 6),
    },
    {
        "arms": (
            (),
            ((11, 33), (14, 34), (15, 39), (13, 43), (10, 43), (8, 42), (8, 38)),
        ),
        "boots": (
            (),
            ((9, 54), (14, 54), (15, 60), (14, 63), (6, 63), (5, 61), (7, 58)),
        ),
        "arm_step": 3,
        "foot_step": 7,
        "tabard": (6, 4),
    },
)


def cut(image, polygon):
    mask = Image.new("1", image.size)
    if polygon:
        ImageDraw.Draw(mask).polygon(polygon, fill=1)
    layer = Image.new("RGBA", image.size)
    layer.paste(image, mask=mask)
    return layer, mask


def decompose(source, view):
    body = source.copy()
    boots = []
    for polygon in view["boots"]:
        layer, mask = cut(source, polygon)
        body.paste((0, 0, 0, 0), mask=mask)
        boots.append(layer)
    if not view["boots"][0]:
        # Sous la cape de profil, seule la botte proche existe sur la planche.
        boots[0] = ImageEnhance.Brightness(boots[1]).enhance(0.65)
    arms = []
    for polygon in view["arms"]:
        layer, mask = cut(source, polygon)
        arms.append(layer)
        if not polygon:
            continue
        # Reconstitue l'étoffe sous le gant, à l'intérieur de la silhouette d'origine.
        x0, y0, x1, y1 = mask.getbbox()
        for y in range(y0, y1):
            for x in range(x0, x1):
                if not mask.getpixel((x, y)) or source.getpixel((x, y))[3] < 128:
                    continue
                edge = x == 0 or x + 1 == source.width or any(
                    source.getpixel((x + offset, y))[3] < 128 for offset in (-1, 1)
                )
                fold = 2 * (x % 3)
                color = (15, 11, 23) if edge else (23 + fold, 17 + fold, 31 + fold)
                body.putpixel((x, y), (*color, 255))
    return body, arms, boots


def move_rows(layer, pivot, grip, dx, dy):
    """Garde la manche attachée au coude et déplace le gant jusqu'à son ancre."""
    out = Image.new("RGBA", layer.size)
    for y in range(layer.height):
        weight = min(1.0, max(0.0, (y - pivot) / (grip - pivot)))
        out.alpha_composite(layer.crop((0, y, layer.width, y + 1)), (round(dx * weight), y + round(dy * weight)))
    return out


def draw_boot(cell, layer, origin, dx, lift):
    """Laisse la tige sous la cape et conserve la forme de la semelle."""
    ox, oy = origin
    for y in range(54, 64):
        weight = min(1.0, (y - 50) / 8)
        cell.alpha_composite(layer.crop((0, y, layer.width, y + 1)), (
            ox + round(dx * weight), oy + y - round(lift * weight)
        ))


def draw_cloth(cell, body, origin, bob, lean, tabard, frame):
    """Fait suivre l'ourlet et le tabard avec des décalages de phase distincts."""
    ox, oy = origin
    center, radius = tabard
    half_width = body.width * 0.5
    cape = CAPE_SWING[frame]
    cloth = Image.new("RGBA", CELL)
    for y in range(bob, CELL[1] - oy):
        source_y = y
        if y <= 42 + bob:
            source_y = y - bob
        elif y < 56:
            source_y = 42 + round((y - 42 - bob) * 14 / (14 - bob))
        flex = min(1.0, max(0.0, (y - 38) / 20))
        for x in range(-4, body.width + 4):
            # La rune reste solidaire du tabard. La cape tourne autour de la
            # ceinture et ses deux pans se soulèvent à tour de rôle.
            band = max(0.0, min(1.0, (radius + 2 - abs(x - center)) / 3))
            side = (x - half_width) / half_width
            sway = cape * (1.0 - band) + TABARD_SWING[frame] * band
            lift = (1.0 + side * cape) * (1.0 - band) + abs(TABARD_SWING[frame]) * band * 0.5
            sx = x - round(lean * (1.0 - flex) + sway * flex)
            sy = source_y + round(lift * flex)
            if 0 <= sx < body.width and 0 <= sy < body.height:
                cloth.putpixel((ox + x, oy + y), body.getpixel((sx, sy)))
    cell.alpha_composite(cloth)


def walk_frame(source, parts, anchors, view_index, frame):
    body, arms, boots = parts
    view = VIEWS[view_index]
    ox = (CELL[0] - source.width) // 2
    bob = BOB[frame]
    step = STRIDE[frame]
    front = view_index == 0
    lean = FRONT_LEAN[frame] if front else 0
    boot_lift = FRONT_LIFT if front else LIFT
    cell = Image.new("RGBA", CELL)
    # Les bottes passent derrière le tabard et l'ourlet. Entre deux contacts,
    # la jambe gauche suit la même trajectoire avec une demi-période de retard.
    for i, layer in enumerate(boots):
        phase = (frame + i * 4) % 8
        travel = STRIDE[phase] * view["foot_step"]
        direction = 1 if front and i == 0 else -1
        draw_boot(cell, layer, (ox, TOP), round(travel * direction), boot_lift[phase])
    draw_cloth(cell, body, (ox, TOP), bob, lean, view["tabard"], frame)
    hands = []
    for i, layer in enumerate(arms):
        x, y = anchors["hands"][i]
        direction = 1 if i == 0 else -1
        dx = round(direction * step * view["arm_step"])
        lift = -round(max(0.0, direction * step) * 3) if front else -int(abs(step) >= 0.75)
        moved = move_rows(layer, 33, y, dx, lift)
        cell.alpha_composite(moved, (ox + lean, TOP + bob))
        hands.append([ox + x + lean + dx, TOP + y + bob + lift])
    sockets = {"hands": hands}
    for key in ("neck", "back"):
        x, y = anchors[key]
        sockets[key] = [ox + x + lean, TOP + y + bob]
    return cell, sockets


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("output", type=Path)
    args = parser.parse_args()
    args.output.mkdir(parents=True, exist_ok=True)
    reference = json.loads((SOURCE / "hero.json").read_text())
    sheet = Image.new("RGBA", (CELL[0] * len(BOB), CELL[1] * len(VIEWS)))
    manifest = {"sheet": "walk-trial.png", "cell": CELL, "angles": [0, 45, 90], "views": [0, 1, 2]}
    for key in ("hands", "neck", "back"):
        manifest[key] = [[] for _ in range(max(manifest["views"]) + 1)]
    for row, view_id in enumerate(manifest["views"]):
        # Le manifeste du prototype existant intercale les angles à 22,5°.
        anchors = reference["views"][view_id * 2]
        source = Image.open(SOURCE / anchors["file"]).convert("RGBA")
        parts = decompose(source, VIEWS[row])
        for frame in range(len(BOB)):
            cell, sockets = walk_frame(source, parts, anchors, row, frame)
            sheet.alpha_composite(cell, (frame * CELL[0], row * CELL[1]))
            for key, values in sockets.items():
                manifest[key][view_id].append(values)
    sheet.save(args.output / manifest["sheet"])
    (args.output / "walk-trial.json").write_text(json.dumps(manifest, indent=2) + "\n")


if __name__ == "__main__":
    main()
