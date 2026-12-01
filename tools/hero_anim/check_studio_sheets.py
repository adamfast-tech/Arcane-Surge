"""Contrôle les planches 9 rangées lues par l'Atelier et leurs sources archivées."""
import hashlib
from PIL import Image
from walk_trial import SOURCE

counts = {"idle": 4, "walk": 8, "cast": 7, "hit": 5, "victory": 7, "defeat": 7}
face = "a201a544d57d2b8c06c89783f221d45e09137934269d8f7e0134146179301671"
idle_start = None
for anim, count in counts.items():
    sheet = Image.open(SOURCE / f"anim_{anim}.png").convert("RGBA")
    archive = Image.open(SOURCE / "archives_avant_visage" / f"anim_{anim}.png").convert("RGBA")
    assert sheet.size == archive.size == (count * 64, 9 * 72), anim
    # Les directions intermédiaires non utilisées par le Studio restent celles d'origine.
    for row in (1, 3, 5, 7):
        box = (0, row * 72, count * 64, (row + 1) * 72)
        assert sheet.crop(box).tobytes() == archive.crop(box).tobytes(), (anim, row)
    region = sheet.crop((27, 19, 36, 27)).tobytes()
    assert hashlib.sha256(region).hexdigest() == face, (anim, "visage")
    assert [sheet.getpixel((x, 27)) for x in (28, 29)] == [(9, 3, 9, 255)] * 2, anim
    first = sheet.crop((0, 0, 64, 72)).tobytes()
    if anim == "idle":
        idle_start = first
        for row in range(0, 9, 2):
            start = sheet.crop((0, row * 72, 64, (row + 1) * 72)).tobytes()
            for frame in range(1, count):
                assert sheet.crop((frame * 64, row * 72, (frame + 1) * 64, (row + 1) * 72)).tobytes() == start
    if anim in ("cast", "hit", "victory", "defeat"):
        assert first == idle_start, (anim, "départ")
print("OK : six planches du Studio, visages initiaux, repos fixe et archives intermédiaires")
