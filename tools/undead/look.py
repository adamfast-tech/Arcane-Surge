"""python3 look.py <module> <sortie.png> [poses] [lignes d'angles] : planche de contrôle, agrandie, à l'échelle du module."""
import importlib
import sys
from multiprocessing import Pool
import numpy as np
from sdf import save_sheet


def one(a):
    m = importlib.import_module(a[0])
    return m.draw(dict(m.poses()[a[2]], yaw=m.YAWS[a[1]]))


if __name__ == "__main__":
    mod, out = sys.argv[1:3]
    m = importlib.import_module(mod)
    P = [int(x) for x in sys.argv[3].split(",")] if len(sys.argv) > 3 else range(len(m.poses()))
    R = [int(x) for x in sys.argv[4].split(",")] if len(sys.argv) > 4 else range(len(m.YAWS))
    with Pool(4) as pool:
        im = pool.map(one, [(mod, r, i) for r in R for i in P], chunksize=1)
    rows = np.concatenate([np.concatenate(im[k * len(P):(k + 1) * len(P)], axis=1) for k in range(len(R))], axis=0)
    rows[..., :3] = rows[..., :3] * rows[..., 3:] + np.array([0.2, 0.26, 0.29]) * (1 - rows[..., 3:])
    rows[..., 3] = 1
    save_sheet([rows.repeat(3, 0).repeat(3, 1)], out)
