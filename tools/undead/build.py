"""python3 build.py [chevalier liche archer abomination squelette goule spectre golem colosse] : rend les planches dans assets/sprites/undead.
Une ligne par angle (YAWS), une colonne par pose ; CELLS dit quelles poses servent sous chaque angle, le reste est vide."""
import importlib
import os
import sys
from multiprocessing import Pool
import numpy as np
from sdf import save_sheet

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = os.path.join(HERE, "..", "..", "assets", "sprites", "undead")
SHEETS = {"chevalier": ("knight", "death_knight"), "liche": ("lich", "lich"), "archer": ("archer", "skeleton_archer"), "abomination": ("maw", "abomination"),
          "squelette": ("skeleton", "skeleton"), "goule": ("ghoul", "ghoul"), "spectre": ("wraith", "wraith"), "golem": ("golem", "bone_golem"), "colosse": ("colossus", "champion_bone")}


def one(a):
    mod, row, i = a
    m = importlib.import_module(mod)
    return m.draw(dict(m.poses()[i], yaw=m.YAWS[row]))


if __name__ == "__main__":
    args = sys.argv[1:] or list(SHEETS)
    os.makedirs(OUT, exist_ok=True)
    with Pool(4) as pool:
        for a in args:
            mod, name = SHEETS[a]
            m = importlib.import_module(mod)
            jobs = [(mod, r, i) for r, cells in enumerate(m.CELLS) for i in cells]
            done = dict(zip(jobs, pool.map(one, jobs, chunksize=2)))
            void = np.zeros((m.H, m.W, 4))
            rows = [np.concatenate([done.get((mod, r, i), void) for i in range(len(m.poses()))], axis=1) for r in range(len(m.YAWS))]
            save_sheet([np.concatenate(rows, axis=0)], os.path.join(OUT, name + ".png"))
            print(name, len(jobs), flush=True)
