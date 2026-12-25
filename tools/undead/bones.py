"""Pièces d'os communes : crâne, cage thoracique, main griffue. « s » : échelle, 1 pour un squelette de taille humaine."""
import numpy as np
from sdf import v, unit, rot


def skull(m, c, R, s=1.0, jaw=0.0, bone="bone", eye="eye", glow=1.0):
    def Q(*p):
        return c + R @ (v(*p) * s)
    m.egg(Q(0, 0.4, -0.2), v(3.6, 3.4, 3.7) * s, bone, R)
    m.box(Q(0, -2.2, 1.7), v(2.3, 1.2, 1.7) * s, bone, R, rd=0.7 * s, k=0.5 * s)
    m.box(Q(0, -3.7 - jaw * 1.3, 1.6 - jaw * 0.3), v(1.9, 0.75, 1.6) * s, bone, R @ rot((1, 0, 0), jaw * 16), rd=0.5 * s)
    m.box(Q(0, -3.0 - jaw * 0.6, 2.7), v(1.7, 0.28 + jaw * 0.7, 0.9) * s, "void", R, rd=0.1)
    for i in (-1, 1):
        m.egg(Q(i * 1.6, -0.1, 2.6), v(1.35, 1.35, 1.25) * s, "void", R)
        m.ball(Q(i * 1.5, -0.15, 3.35), (0.5 + 0.16 * glow) * s, eye)
        m.egg(Q(i * 2.5, -1.2, 1.9), v(0.9, 0.7, 1.2) * s, bone, R)
    m.box(Q(0, -1.4, 3.3), v(0.42, 0.5, 0.4) * s, "void", R, rd=0.1)


def ribs(m, T, R, y0, n, step, r, w, mat="bone", tilt=12.0, z=0.0, grow=0.3):
    """Côtes : anneaux ouverts devant, autour d'une colonne que l'appelant dessine."""
    for i in range(n):
        m.torus(T((0, y0 + i * step, z)), r + grow * i, w, mat, R @ rot((1, 0, 0), tilt))


def claws(m, h, d, n, spread, ln, r, mat="bone", up=(0, 1, 0)):
    """Doigts pointus en éventail au bout d'une main h tournée vers d."""
    d = unit(d)
    side = np.cross(d, np.asarray(up, float))
    side = unit(side) if np.linalg.norm(side) > 0.1 else v(1, 0, 0)
    for i in range(n):
        a = np.radians((i - (n - 1) / 2) * spread)
        f = unit(d * np.cos(a) + side * np.sin(a))
        k = h + f * ln * 0.55
        m.cone(h, k, r, r * 0.85, mat)
        m.cone(k, k + unit(f + np.asarray(up, float) * -0.35) * ln * 0.55, r * 0.8, 0.12, mat)
