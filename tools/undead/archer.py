"""Archer squelette : capuche en loques, carquois de flèches vertes, grand arc d'os qu'il bande vraiment."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb

W, H, BASE, TILT = 60, 48, 5, 22
YAW = 104.0
GREEN = ramp("30c878")[0]
MATS = {
    "bone": {"ramp": ramp("4c4844", "8c8670", "d0c8a4", "f4f0d4", "ffffff"), "rimc": GREEN},
    "cloth": {"ramp": ramp("0a1a14", "14342a", "226048", "3c9470"), "rimc": GREEN},
    "leather": {"ramp": ramp("20120e", "48281c", "7a4a30", "a87048"), "rim": 0.3},
    "bow": {"ramp": ramp("5a4636", "a08a64", "e0d0a0", "fff8dc"), "rim": 0.2},
    "string": {"ramp": ramp("50e090", "a0ffc8"), "glow": True},
    "soul": {"ramp": ramp("18c868", "40ff90", "b8ffd4"), "glow": True},
    "void": {"ramp": ramp("050806", "0a120e"), "rim": 0.0},
}


def model(draw_=0.0, arrow=1, lean=0.0, bob=0.0, aim=0.0, loose=0.0, yaw=YAW):
    """draw_ : corde tirée de 0 à 1 ; l'arc est tenu devant lui (axe z)."""
    m = Model()
    hip = v(0, 10.4 + bob, 0)
    body = rot((0, 1, 0), 38) @ rot((1, 0, 0), lean)

    def T(p):
        return hip + body @ np.asarray(p, float)
    for s, z in ((-1, -3.0), (1, 3.4)):
        f = v(s * 2.0, 1.2, z)
        limb(m, hip + v(s * 1.7, 0, 0), f, 5.4, 5.4, (1.25, 1.1, 1.0), "bone", v(s * 0.2, 0, 1))
        m.box(f + v(0, -0.2, 1.1), (1.2, 0.9, 2.0), "leather", rd=0.6)
    m.egg(hip, (3.0, 1.8, 2.2), "bone", body)
    m.box(T((0, -1.4, 0)), (3.2, 2.4, 2.6), "cloth", body, rd=1.0, taper=-0.3)
    m.cone(T((0, 0, -0.4)), T((0, 9, -0.4)), 1.0, 0.9, "bone")
    for i in range(3):
        m.torus(T((0, 3.0 + i * 2.1, 0.1)), 2.7 + 0.35 * i, 0.72, "bone", body)
    m.egg(T((0, 8.4, 0)), (4.6, 1.9, 2.8), "cloth", body)
    m.cone(T((-3.4, 8.6, 1.6)), T((3.0, 1.0, 1.8)), 0.8, 0.8, "leather")
    # Carquois.
    a, b = T((2.6, 1.0, -3.0)), T((-1.6, 10.2, -3.4))
    m.cone(a, b, 1.6, 1.9, "leather")
    for dx, dz in ((0, 0), (1.1, 0.4), (-0.9, 0.7)):
        e = b + body @ v(dx, 0, dz)
        m.cone(e, e + unit(b - a) * 3.6, 0.6, 0.95, "soul")
    # Tête encapuchonnée, tournée vers la cible.
    hc = T((0, 12.6, 0.6))
    m.egg(hc, (3.3, 3.5, 3.5), "bone")
    m.box(hc + v(0, -2.8, 1.4), (1.9, 1.1, 1.6), "bone", rd=0.6)
    for s in (-1, 1):
        m.ball(hc + v(s * 1.4, -0.1, 2.9), 1.05, "void")
        m.ball(hc + v(s * 1.4, -0.1, 3.5), 0.75, "soul")

    def hood(p):
        q = p - hc
        s = np.abs(np.linalg.norm(q / v(1.0, 1.05, 1.0), axis=1) - 4.2) - 0.6
        return np.maximum(s, np.maximum(q[:, 2] - 0.4 + 0.3 * q[:, 1], -q[:, 1] - 3.6)) * 0.85
    m.add(hood, "cloth", 0.0, hc, 5.2)
    m.cone(hc + v(0, 2.8, -2.4), hc + v(0, 1.2, -6.4), 2.0, 0.3, "cloth")
    # Arc : bras tendu, branches qui ploient, corde en V, flèche encochée.
    am = rot((1, 0, 0), -aim)
    sh = T((0, 8.6, 0))
    g = sh + am @ v(0.4, 0.4, 10.4)
    bend = 1.0 + draw_ * 1.0
    tips = []
    for s in (-1, 1):
        p0, p1, p2 = g, g + am @ v(0, s * 6.2, 0.6 - bend * 0.7), g + am @ v(0, s * (11.6 - draw_ * 1.2), -1.6 - bend * 2.0)
        m.cone(p0, p1, 1.05, 0.95, "bow")
        m.cone(p1, p2, 0.95, 0.55, "bow")
        t = p2 + am @ v(0, s * 1.4, 1.6)
        m.cone(p2, t, 0.55, 0.3, "bow")
        tips.append(p2)
    nock = g + am @ v(0, 0, -3.8 - draw_ * 6.4)
    if loose > 0:
        nock = (tips[0] + tips[1]) * 0.5 + am @ v(0, 0, 1.2 * loose)
    for t in tips:
        m.cone(t, nock, 0.32, 0.32, "string")
    limb(m, T((3.6, 8.6, 0.6)), g, 5.6, 5.6, (1.1, 1.0, 0.95), "bone", (0.6, -1, 0))
    m.ball(g, 1.3, "bone")
    hand = nock if loose <= 0 else g + am @ v(0, 0.2, -11.0)
    limb(m, T((-3.6, 8.6, 0)), hand, 5.6, 5.6, (1.1, 1.0, 0.95), "bone", (-1, 0.4, -0.4))
    m.ball(hand, 1.25, "bone")
    if arrow:
        tip = nock + am @ v(0, 0, 14.4)
        m.cone(nock, tip, 0.42, 0.42, "bone")
        m.cone(tip, tip + am @ v(0, 0, 3.0), 1.3, 0.15, "soul")
        m.cone(nock + am @ v(0, 0, 0.6), nock + am @ v(0, 0, 3.0), 0.95, 0.5, "soul")
    return m


def poses():
    return [dict(bob=0.0), dict(bob=-0.5, lean=2), dict(draw_=0.35, lean=-2, aim=6), dict(draw_=0.75, lean=-4, aim=12), dict(draw_=1.0, lean=-6, aim=14),
            dict(draw_=0.0, arrow=0, loose=1.0, lean=3, aim=10), dict(draw_=0.0, arrow=0, loose=0.3, lean=1, aim=4)]


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", YAW), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(7))] * 8
