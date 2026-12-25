"""Colosse d'os : champion géant, crâne cornu couronné d'or, épaulières en crânes de dragon, cœur de braise, masse-vertèbre."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb
from bones import skull

W, H, BASE, TILT = 132, 112, 12, 22
EMBER = ramp("ff7a30")[0]
MATS = {
    "bone": {"ramp": ramp("2e2438", "64546c", "a8988c", "e4d8b8", "fffbe8"), "rimc": EMBER, "rim": 0.8},
    "old": {"ramp": ramp("221828", "483844", "786454", "a89070", "d8c49c"), "rimc": EMBER, "rim": 0.6},
    "horn": {"ramp": ramp("140c14", "34202a", "5c3c3c", "906454", "cc9c78"), "rimc": EMBER, "rim": 0.5},
    "gold": {"ramp": ramp("4a2410", "8c5018", "d09030", "ffd060", "fff4b8"), "rim": 0.2},
    "iron": {"ramp": ramp("14121e", "302e42", "5a5a76", "9498b4", "dce0f4"), "rimc": EMBER, "rim": 0.5},
    "cloth": {"ramp": ramp("1c0618", "480c30", "7c1840", "b82c50"), "rimc": EMBER, "rim": 0.5},
    "deep": {"ramp": ramp("180810", "341018", "5c1c18"), "rim": 0.0},
    "soul": {"ramp": ramp("ff4a10", "ff9a30", "fff0a0"), "glow": True},
    "eye": {"ramp": ramp("ff6018", "ffb040", "fff8c8"), "glow": True},
    "void": {"ramp": ramp("0a0408", "160a0e"), "rim": 0.0},
}


def model(hand=(12.5, 8.0, 8.0), haft=(0.12, 1.0, 0.1), free=(-14.0, 1.0, 5.0), two=False, stride=0.0, bob=0.0, lean=8.0, turn=0.0, side=0.0, head=0.0, jaw=0.15, heart=1.0, sway=0.0, crouch=0.0, yaw=22.5):
    m = Model()
    hip = v(0, 26.0 + bob - crouch, 0)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), lean) @ rot((0, 0, 1), side)

    def T(p):
        return hip + body @ np.asarray(p, float)
    # Longues jambes d'os, genouillères et pieds griffus.
    for s, st in ((-1, stride), (1, -stride)):
        up = max(0.0, st) * 3.0
        f = v(s * 7.6, 2.6 + up * 0.7, st * 9.0)
        kn, _ = limb(m, hip + v(s * 5.0, -1.0, 0), f, 12.6, 12.6, (3.1, 2.3, 2.3), "bone", v(s * 0.35, 0, 1))
        m.cone(hip + v(s * 5.0, -1.0, 0), kn, 1.0, 1.0, "bone")
        m.ball(kn, 3.3, "bone")
        m.egg(kn + v(0, 0.6, 1.8), (3.3, 3.4, 2.2), "iron")
        m.cone(kn + v(0, 1.2, 3.0), kn + v(0, 2.6, 7.4), 1.8, 0.2, "iron")
        m.cone(kn + (f - kn) * 0.3 + v(s * 1.3, 0, -1.4), f + v(s * 1.2, 1.2, -1.2), 1.1, 1.0, "old")
        m.box(f + v(0, -0.6, 1.4), (3.0, 1.6, 4.4), "bone", rd=1.2)
        for i in (-1, 0, 1):
            m.cone(f + v(i * 1.9, -0.6, 5.0), f + v(i * 2.3, -1.4, 8.8), 1.25, 0.25, "horn")
    # Bassin, ceinture d'or, long pagne déchiré devant et derrière.
    m.egg(hip, (7.4, 4.2, 5.0), "old", body, 0.6)
    m.torus(T((0, 2.2, 0)), 6.4, 1.3, "gold", body)
    skull(m, T((0, 1.4, 6.2)), body, 1.0, 0.3)
    for z, a, l in ((5.2, -6 - stride * 9, 9.0), (-5.2, 9 + sway * 7, 11.0)):
        m.box(T((0, -8.4, z + (0.8 if z > 0 else -1.4))), (4.6, l, 0.8), "cloth", body @ rot((1, 0, 0), a), rd=0.5,
              cut=lambda q, l=l: -(q[:, 1] + l - 1.2 - 2.8 * np.abs(np.sin(q[:, 0] * 0.85 + 0.6))))
        m.box(T((0, -4.4, z * 1.16 + (0.9 if z > 0 else -1.5))), (1.1, 5.2, 0.6), "gold", body @ rot((1, 0, 0), a), rd=0.3)
    # Colonne et cage thoracique où brûle un cœur de braise.
    m.cone(T((0, 1.0, -1.8)), T((0, 22.0, -2.6)), 2.2, 2.4, "bone")
    m.egg(T((0, 14.6, 0.6)), (4.2 + heart * 0.5, 4.8 + heart * 0.6, 3.6 + heart * 0.4), "soul", body)
    for i in range(5):
        y, r = 6.4 + i * 3.3, (6.2, 7.6, 8.8, 9.4, 8.8)[i]
        for s in (-1, 1):
            pts = [T((r * np.sin(a) * s, y - 1.6 * (1 - np.cos(a)) * 0.5 + 0.8 * np.sin(a), -r * 0.66 * np.cos(a) + 0.3)) for a in np.radians((10, 54, 98, 136, 166 - 3 * i))]
            for k in range(4):
                m.cone(pts[k], pts[k + 1], 1.35 - k * 0.12, 1.25 - k * 0.14, "bone")
    m.cone(T((0, 9.0, 6.0)), T((0, 20.0, 6.2)), 1.2, 1.7, "bone")
    for i in range(6):
        b = T((0, 4.0 + i * 3.4, -4.4))
        l = (4.0, 5.4, 7.0, 8.4, 9.0, 7.4)[i]
        m.box(b, (1.9, 1.2, 1.6), "bone", body, rd=0.6)
        m.cone(b, b + body @ v(0, 0.62, -0.9) * l, 1.5, 0.2, "horn")
    m.cone(T((-10.0, 21.6, -0.6)), T((10.0, 21.6, -0.6)), 1.9, 1.9, "bone")
    # Cape en lambeaux, agrafée d'or.
    for s in (-1, 1):
        m.box(T((s * 5.6, 8.0, -8.6 - 1.4 * abs(sway))), (3.6, 13.0, 0.8), "cloth", body @ rot((1, 0, 0), 7 + sway * 6) @ rot((0, 0, 1), s * 7), rd=0.5,
              cut=lambda q, s=s: -(q[:, 1] + 11.4 - 3.4 * np.abs(np.sin(q[:, 0] * 0.8 + s))))
    # Épaulières : crânes de dragon, museau vers l'extérieur.
    for s in (-1, 1):
        R = body @ rot((0, 0, 1), -s * 16) @ rot((0, 1, 0), s * 52)
        c = T((s * 13.2, 23.6, 0))
        m.egg(c, (5.2, 4.4, 5.6), "bone", R, 0.8)
        m.cone(c + R @ v(0, 0.2, 3.0), c + R @ v(0, -2.0, 9.4), 3.6, 2.0, "bone", 1.0)
        m.torus(c + R @ v(0, 0.4, -1.4), 5.0, 1.0, "gold", R @ rot((1, 0, 0), 90))
        for i in (-1, 1):
            m.egg(c + R @ v(i * 2.9, 1.2, 3.6), (1.4, 1.5, 1.7), "void", R)
            m.ball(c + R @ v(i * 3.2, 1.4, 4.3), 0.95, "eye")
            m.cone(c + R @ v(i * 2.4, 3.2, -1.0), c + R @ v(i * 4.4, 9.4, -5.6), 1.6, 0.2, "horn")
            m.cone(c + R @ v(i * 1.3, -2.6, 8.6), c + R @ v(i * 1.5, -5.4, 9.0), 0.8, 0.15, "bone")
        m.cone(c + R @ v(0, 3.8, 0.6), c + R @ v(0, 9.6, 1.0), 1.7, 0.2, "horn")
    # Bras et masse : hampe de fémur, tête en vertèbres hérissée de cornes.
    h = T(hand)
    d = unit(body @ np.asarray(haft, float))
    g = h + d * 9.0 if two else T(free)
    if two:
        g = h - d * 8.0
    for s, hd in ((1, h), (-1, g)):
        el, h2 = limb(m, T((s * 11.4, 21.4, 0)), hd, 12.4, 12.4, (2.7, 2.1, 2.0), "bone", body @ v(s * 0.9, -0.5, -0.8))
        m.ball(el, 2.8, "bone")
        m.cone(el, el + unit(el - (T((s * 11.4, 21.4, 0)) + h2) * 0.5) * 5.0, 1.6, 0.2, "horn")
        dd = unit(h2 - el)
        m.cone(el + dd * 3.4, el + dd * 9.4, 3.1, 2.7, "iron")
        m.torus(el + dd * 9.0, 2.5, 0.8, "gold", np.stack([unit(np.cross(dd, v(0.1, 0, 1))), dd, np.cross(unit(np.cross(dd, v(0.1, 0, 1))), dd)], axis=1))
        m.ball(h2, 2.7, "bone")
        if s < 0 and not two:
            for i in range(4):
                a = np.radians((i - 1.5) * 26)
                k = h2 + dd * 2.0 * np.cos(a) + v(np.sin(a) * 2.6, 0, 1.2)
                m.cone(h2, k, 1.1, 1.0, "bone")
                m.cone(k, k + dd * 2.6 + v(0, 0, 1.6), 1.0, 0.2, "horn")
    a, b = h - d * 11.0, h + d * 19.0
    m.cone(a, b, 1.45, 1.7, "old")
    m.ball(a, 2.3, "gold")
    for t in (4.0, 12.0):
        m.torus(h + d * t, 1.9, 0.75, "gold", np.stack([unit(np.cross(d, v(0.1, 0.1, 1))), d, np.cross(unit(np.cross(d, v(0.1, 0.1, 1))), d)], axis=1))
    u1 = unit(np.cross(d, v(0.1, 0.1, 1)))
    u2 = np.cross(u1, d)
    F = np.stack([u1, d, u2], axis=1)
    mc = h + d * 21.0
    m.box(mc, (5.6, 5.4, 5.6), "bone", F, rd=2.4)
    m.torus(mc - d * 4.2, 4.9, 1.0, "gold", F)
    m.torus(mc + d * 4.2, 4.6, 1.0, "gold", F)
    m.ball(mc + d * 1.0, 6.1, "deep")
    for i in range(6):
        an = np.radians(i * 60)
        o = u1 * np.cos(an) + u2 * np.sin(an)
        m.cone(mc + o * 4.4, mc + o * 11.0 + d * 1.0, 2.2, 0.2, "horn")
        o2 = u1 * np.cos(an + 0.52) + u2 * np.sin(an + 0.52)
        m.ball(mc + o2 * 5.4, 1.3, "soul")
    m.cone(mc + d * 4.0, mc + d * 12.0, 2.4, 0.2, "horn")
    # Tête : crâne cornu couronné.
    hr = rot((0, 1, 0), turn * 0.7) @ rot((1, 0, 0), 6 + head)
    hc = T((0, 28.4, 0)) + v(0, 0, 3.2)
    m.cone(T((0, 21.0, -1.0)), hc, 2.4, 2.4, "bone")
    skull(m, hc, hr, 1.95, jaw, glow=1.9)
    m.torus(hc + hr @ v(0, 3.8, -0.4), 6.3, 1.2, "gold", hr @ rot((1, 0, 0), -8))
    for i in range(5):
        a = np.radians((i - 2) * 36)
        b = hc + hr @ v(np.sin(a) * 6.3, 4.4, np.cos(a) * 6.1 - 0.4)
        m.cone(b, b + hr @ v(np.sin(a) * 1.2, 5.4 if i == 2 else 4.0, np.cos(a) * 0.8), 1.4, 0.2, "gold")
    m.ball(hc + hr @ v(0, 4.4, 6.4), 1.5, "soul")
    for s in (-1, 1):
        p = [v(s * 5.6, 3.6, -1.0), v(s * 10.0, 5.0, -2.0), v(s * 13.0, 9.0, -1.4), v(s * 12.6, 14.4, 1.6), v(s * 10.4, 18.0, 4.0)]
        for i in range(4):
            m.cone(hc + hr @ p[i], hc + hr @ p[i + 1], (2.6, 2.3, 1.8, 1.1)[i], (2.3, 1.8, 1.1, 0.2)[i], "horn")
    return m


def poses():
    out = [dict()]
    for i in range(6):
        a = i / 6 * np.pi * 2
        s = np.sin(a)
        out.append(dict(stride=s, bob=1.2 * abs(np.cos(a)) - 0.6, side=2.5 * s, lean=11, hand=(12.5, 8.0 + s, 7.0 + 3.0 * s), haft=(0.16, 1.0, 0.05 + 0.1 * s), free=(-14.0, 1.5, 4.0 - 7.0 * s), turn=6 * s, sway=0.6 * np.cos(a)))
    out += [dict(hand=(5.0, 34.0, 0.0), haft=(0.12, 0.62, -1.0), two=True, lean=-14, head=-6, jaw=0.9, heart=2.2, stride=-0.6, bob=1.0, sway=-0.8),
            dict(hand=(1.5, 13.0, 13.5), haft=(-0.05, -0.18, 1.0), two=True, lean=32, head=-20, jaw=1.0, heart=1.8, stride=0.95, crouch=6.0, sway=1.0),
            dict(hand=(3.0, 11.0, 13.0), haft=(0.05, 0.0, 1.0), two=True, lean=24, head=-10, jaw=0.4, stride=0.7, crouch=3.6, sway=0.4)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", 22.5), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(10))] * 8
