"""python3 build.py [chevalier liche archer abomination] [--essai] : rend les planches dans assets/sprites (une ligne d'images)."""
import importlib
import os
import sys
from multiprocessing import Pool
from sdf import save_sheet

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "assets", "sprites", "undead")
SHEETS = {"chevalier": ("knight", "death_knight"), "liche": ("lich", "lich"), "archer": ("archer", "skeleton_archer"), "abomination": ("maw", "abomination")}


def one(a):
    mod, i = a
    m = importlib.import_module(mod)
    return m.draw(m.poses()[i])


if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")] or list(SHEETS)
    only = [int(x) for a in sys.argv if a.startswith("--n=") for x in a[4:].split(",")]
    dest = next((a[6:] for a in sys.argv if a.startswith("--out=")), OUT)
    os.makedirs(dest, exist_ok=True)
    with Pool(4) as pool:
        for a in args:
            mod, name = SHEETS[a]
            n = only or range(len(importlib.import_module(mod).poses()))
            save_sheet(pool.map(one, [(mod, i) for i in n]), os.path.join(dest, name + ".png"))
            print(name, len(list(n)))
