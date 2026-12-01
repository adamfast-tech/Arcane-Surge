"""Vérifie le visage frontal des épreuves générées, image par image."""
import argparse
import hashlib
import json
from pathlib import Path

from PIL import Image

parser = argparse.ArgumentParser(description=__doc__)
parser.add_argument("output", type=Path)
output = parser.parse_args().output
# Empreinte de la zone de visage validée, indépendante du générateur.
expected = "a201a544d57d2b8c06c89783f221d45e09137934269d8f7e0134146179301671"
checked = 0
for animation in ("idle", "walk", "cast", "hit", "victory"):
    plan = json.loads((output / f"{animation}-trial.json").read_text())
    sheet = Image.open(output / plan["sheet"]).convert("RGBA")
    width, _ = plan["cell"]
    for frame, (x, y) in enumerate(plan["neck"][0]):
        x += frame * width
        face = sheet.crop((x - 3, y - 10, x + 6, y - 2)).tobytes()
        chin = [sheet.getpixel((x + dx, y - 2)) for dx in (-2, -1)]
        if hashlib.sha256(face).hexdigest() != expected or chin != [(9, 3, 9, 255)] * 2:
            raise SystemExit(f"Visage différent : {animation}, image {frame + 1}")
        checked += 1
print(f"OK : visage frontal de référence dans {checked} images d'épreuve")
