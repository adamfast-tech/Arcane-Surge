"""Squelette : pillard mort-vivant, casque de fer fendu, écu rond ébréché, cimeterre rouillé et âme violette dans la cage."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb
from bones import skull, ribs

W, H, BASE, TILT = 64, 52, 6, 22
SOULC = ramp("9a50ff")[0]
MATS = {
    "bone": {"ramp": ramp("463c50", "8a7c84", "cfc4b0", "f2ecd8", "ffffff"), "rimc": SOULC},
    "horn": {"ramp": ramp("2a2030", "5a4850", "94806c", "d0bc94"), "rimc": SOULC},
    "iron": {"ramp": ramp("1c1a28", "3a3a50", "666c88", "a0a8c4", "e0e6f8"), "rimc": SOULC},
    "rust": {"ramp": ramp("2a1410", "5c2c1c", "9a5430", "d08c50"), "rim": 0.2},
    "blade": {"ramp": ramp("3c4058", "6c7490", "a8b2cc", "e4ecff", "ffffff"), "rim": 0.2},
    "cloth": {"ramp": ramp("1a0a2c", "38185c", "602c94", "8e4ccc"), "rimc": SOULC},
    "wood": {"ramp": ramp("20120e", "48281c", "74462e", "a87048"), "rim": 0.3},
    "soul": {"ramp": ramp("8038ff", "b070ff", "e4c8ff"), "glow": True},
    "eye": {"ramp": ramp("b060ff", "dca8ff", "ffffff"), "glow": True},
    "void": {"ramp": ramp("0a0610", "140c1c"), "rim": 0.0},
}


def model(hand=(5.0, 4.4, 4.6), blade=(0.25, 1.0, 0.15), shield=(-6.0, 3.6, 2.6), stride=0.0, bob=0.0, lean=6.0, turn=0.0, side=0.0, jaw=0.0, head=0.0, sway=0.0, crouch=0.0, yaw=22.5):
    m = Model()
    hip = v(0, 10.2 + bob - crouch, 0)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), lean) @ rot((0, 0, 1), side)

    def T(p):
        return hip + body @ np.asarray(p, float)
    for s, st in ((-1, stride), (1, -stride)):
        up = max(0.0, -st) * 0.0 + max(0.0, st) * 1.6
        f = v(s * 2.3, 1.2 + up, st * 4.6)
        kn, _ = limb(m, hip + v(s * 1.8, -0.4, 0), f, 5.2, 5.2, (1.3, 1.05, 1.0), "bone", v(s * 0.25, 0, 1))
        m.ball(kn, 1.4, "bone")
        m.box(f + v(0, -0.3, 1.2), (1.25, 0.9, 2.2), "bone", rd=0.6)
    # Bassin et pagne en loques.
    m.egg(hip, (3.1, 1.7, 2.1), "bone", body)
    m.torus(T((0, 0.7, 0)), 2.7, 0.75, "wood", body)
    for z, a in ((2.4, -8 - stride * 9), (-2.4, 10 + sway * 8)):
        m.box(T((0, -2.8, z)), (2.2, 3.4, 0.5), "cloth", body @ rot((1, 0, 0), a), rd=0.3,
              cut=lambda q: -(q[:, 1] + 2.6 - 1.2 * np.abs(np.sin(q[:, 0] * 1.4))))
    # Colonne, côtes, âme au milieu.
    m.cone(T((0, 0.5, -0.8)), T((0, 9.6, -0.8)), 1.0, 0.9, "bone")
    m.ball(T((0, 5.6, 0.5)), 1.5, "soul")
    ribs(m, T, body, 3.4, 3, 2.1, 2.6, 0.72, grow=0.4)
    m.cone(T((-4.0, 9.0, -0.2)), T((4.0, 9.0, -0.2)), 1.05, 1.05, "bone")
    # Épaulière de fer d'un seul côté, écharpe déchirée.
    m.egg(T((4.4, 9.3, -0.2)), (2.5, 2.0, 2.5), "iron", body @ rot((0, 0, 1), -18))
    m.cone(T((4.9, 10.4, -0.2)), T((6.6, 13.0, -0.6)), 0.9, 0.15, "iron")
    m.torus(T((0, 9.9, 0)), 2.2, 1.0, "cloth", body)
    m.cone(T((-1.2, 9.6, -2.4)), T((-3.0 - sway * 1.6, 5.4, -4.6 - abs(sway))), 1.2, 0.35, "cloth")
    # Bras d'épée.
    h = T(hand)
    limb(m, T((4.3, 8.8, 0)), h, 4.7, 4.7, (1.1, 0.95, 0.9), "bone", body @ v(0.8, -0.6, -0.6))
    m.ball(h, 1.35, "bone")
    d = unit(body @ np.asarray(blade, float))
    flat = np.cross(d, body @ v(1, 0, 0.2))
    flat = unit(flat) if np.linalg.norm(flat) > 0.1 else body @ v(0, 0, 1)
    m.cone(h - d * 1.8, h + d * 1.2, 0.7, 0.7, "wood")
    m.ball(h - d * 2.3, 0.85, "rust")
    m.cone(h + d * 1.6 - flat * 2.0, h + d * 1.6 + flat * 2.0, 0.62, 0.62, "rust")
    c1, c2, c3 = h + d * 1.6, h + d * 7.4 - flat * 0.5, h + d * 12.6 + flat * 1.7
    m.cone(c1, c2, 0.95, 1.35, "blade")
    m.cone(c2, c3, 1.35, 0.25, "blade")
    m.ball(h + d * 5.0 + flat * 1.3, 0.55, "rust")
    # Écu.
    g = T(shield)
    limb(m, T((-4.3, 8.8, 0)), g, 4.4, 4.4, (1.1, 0.95, 0.9), "bone", body @ v(-0.8, -0.6, -0.6))
    face = body @ rot((0, 1, 0), -48) @ rot((1, 0, 0), 90)
    gc = g + body @ v(-0.9, 0, 0.8)

    def disc(p):
        q = (p - gc) @ face
        r_ = np.hypot(q[:, 0], q[:, 2])
        notch = np.hypot(q[:, 0] + 3.0, q[:, 2] + 2.9) - 1.5
        return np.maximum(np.maximum(r_ - 3.7, np.abs(q[:, 1]) - 0.62), -notch) * 0.9
    m.add(disc, "wood", 0.0, gc, 4.8)
    m.torus(gc, 3.6, 0.6, "iron", face)
    m.ball(gc + face @ v(0, 0.6, 0), 1.35, "iron")
    m.ball(gc + face @ v(0, 1.7, 0), 0.6, "soul")
    # Grand crâne nu, fêlé, cerclé de fer ; une corne entière, l'autre cassée.
    hr = body @ rot((1, 0, 0), -lean * 0.8 + head)
    hc = T((0, 14.4, 1.0))
    skull(m, hc, hr, 1.36, jaw, glow=1.6)
    m.torus(hc + hr @ v(0, 2.3, -0.3), 4.4, 0.8, "iron", hr @ rot((1, 0, 0), -8))
    m.ball(hc + hr @ v(0, 2.7, 4.2), 0.95, "soul")
    m.cone(hc + hr @ v(1.6, 5.0, 1.6), hc + hr @ v(2.6, 3.4, 3.4), 0.4, 0.35, "void")
    a, b = hc + hr @ v(-4.0, 2.6, -0.3), hc + hr @ v(-7.0, 4.0, 0.0)
    m.cone(a, b, 1.35, 1.0, "horn")
    m.cone(b, hc + hr @ v(-7.4, 8.2, 0.8), 1.0, 0.15, "horn")
    m.cone(hc + hr @ v(4.0, 2.6, -0.3), hc + hr @ v(6.2, 3.7, 0.0), 1.35, 1.0, "horn")
    return m


def poses():
    out = [dict()]
    for i in range(6):
        a = i / 6 * np.pi * 2
        s = np.sin(a)
        out.append(dict(stride=s, bob=0.9 * abs(np.cos(a)) - 0.4, lean=13, hand=(5.4, 4.2 + 0.8 * s, 2.6 + 2.6 * s), blade=(0.35, 1.0, -0.35 + 0.2 * s), shield=(-6.0, 3.8, 2.6 - 2.0 * s), turn=8 * s, sway=np.cos(a), jaw=0.3))
    out += [dict(hand=(5.6, 11.6, -2.6), blade=(0.35, 0.8, -0.9), turn=-30, lean=-6, stride=-0.5, shield=(-4.0, 5.4, 5.0), jaw=0.7, sway=-0.6),
            dict(hand=(1.6, 5.6, 8.4), blade=(-0.35, -0.05, 1.0), turn=22, lean=22, stride=0.95, crouch=1.4, shield=(-5.2, 5.0, 0.4), jaw=1.0, sway=1.0),
            dict(hand=(-1.4, 2.6, 6.6), blade=(-1.0, -0.35, 0.45), turn=34, lean=18, stride=0.8, crouch=1.0, shield=(-5.4, 4.6, -0.6), jaw=0.5, sway=0.6)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", 22.5), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(10))] * 8
