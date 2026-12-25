"""Liche : crâne couronné, robe en lambeaux qui flotte, cage thoracique ouverte sur une âme verte, bâton et grimoire."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb

W, H, BASE, TILT = 92, 100, 8, 22
YAW = 24.0
GREEN = ramp("10a060")[0]
MATS = {
    "robe": {"ramp": ramp("060f12", "0c2022", "143a38", "1f5c52", "3a8c74"), "rimc": GREEN, "rim": 1.2},
    "inner": {"ramp": ramp("04080a", "081416", "0e2624"), "rim": 0.3},
    "bone": {"ramp": ramp("4a5048", "8a8e76", "c8c8a4", "eef0d0", "ffffff"), "rimc": GREEN},
    "gold": {"ramp": ramp("4a2c10", "8c5a1c", "d09a34", "ffd868", "fff6c0"), "rim": 0.3},
    "wood": {"ramp": ramp("1c1416", "38262a", "5c4240", "8a6a5c"), "rimc": GREEN},
    "soul": {"ramp": ramp("0c9a54", "1ed878", "4cff9c", "b8ffd4"), "glow": True},
    "eye": {"ramp": ramp("18e070", "3cff90", "b0ffd0"), "glow": True},
    "void": {"ramp": ramp("030506", "060c0c"), "rim": 0.0},
    "page": {"ramp": ramp("7a6a50", "b8a47c", "ecdcb0", "fff8dc"), "rim": 0.0},
}


def model(rh=(11, 22, 7), lh=(-11, 22, 7), staff=(0.06, 1.0, 0.0), sway=0.0, lean=2.0, flame=1.0, book=1.0, head=0.0, open_=0.0, yaw=YAW):
    m = Model()
    body = rot((1, 0, 0), lean) @ rot((0, 0, 1), sway * 2.0)
    o = v(0, 24, 0)

    def T(p):
        return o + body @ np.asarray(p, float)
    # Robe : jupe évasée à l'ourlet déchiré, qui ne touche pas le sol.
    def skirt(p):
        q = (p - o) @ body
        y = -q[:, 1]
        u = np.clip((y + 4.0) / 26.0, 0, 1)
        an = np.arctan2(q[:, 0] - sway * 3.0 * u * u, q[:, 2] + 1.0)
        fold = 0.9 * np.sin(an * 7 + sway * 1.4) * (0.2 + u)
        rr = 4.6 + 7.6 * u ** 1.25 + fold
        hem = 19.5 + 3.2 * np.sin(an * 5 + 0.7) + 2.2 * np.sin(an * 11 + sway * 2)
        rad = np.hypot(q[:, 0] - sway * 3.0 * u * u, (q[:, 2] + 1.0) * 1.15)
        return np.maximum(np.maximum(np.abs(rad - rr + 0.8) - 0.8, -y - 5.0), y - hem) * 0.55
    m.add(skirt, "robe", 0.0, T((0, -8, 0)), 25.0)
    m.cone(T((0, 2, 0)), T((0, -15, 0)), 4.0, 8.0, "inner")
    # Bande dorée au centre de la robe.
    m.box(T((0, -4.0, 6.0)), (2.0, 7.4, 1.2), "gold", body @ rot((1, 0, 0), -15), rd=0.4)
    m.box(T((0, -4.0, 6.6)), (1.0, 6.4, 1.2), "robe", body @ rot((1, 0, 0), -15), rd=0.4)
    # Cage thoracique, colonne, âme.
    m.cone(T((0, 0, -1.4)), T((0, 16, -1.4)), 1.5, 1.4, "bone")
    m.ball(T((0, 8.6, 0.6)), 2.7 + 0.5 * flame, "soul")
    for i in range(4):
        y = 4.6 + i * 2.9
        r_ = 4.4 + 0.5 * i
        m.torus(T((0, y, 0.2)), r_, 0.72, "bone", body @ rot((1, 0, 0), 14))
    m.cone(T((0, 6.0, 5.2)), T((0, 14.0, 5.4)), 0.8, 1.0, "bone")
    m.torus(T((0, 1.6, 0)), 5.0, 1.3, "gold", body)
    # Dos du manteau, fermé par un sceau d'or où brûle une âme.
    m.box(T((0, 6.2, -7.0)), (7.6, 11.0, 1.7), "robe", body @ rot((1, 0, 0), 3), rd=1.5, k=1.0)
    m.torus(T((0, 9.0, -9.0)), 3.7, 0.75, "gold", body @ rot((1, 0, 0), 90))
    m.ball(T((0, 9.0, -8.9)), 1.7 + 0.3 * flame, "soul")
    m.cone(T((0, 4.6, -9.0)), T((0, -2.0, -9.4)), 0.8, 0.5, "gold")
    # Manteau : pans sur les côtés, grand col dressé.
    for s in (-1, 1):
        m.box(T((s * 6.2, 5.4, -1.6)), (2.0, 10.6, 5.0), "robe", body @ rot((0, 0, 1), s * 7), rd=1.8)
        m.egg(T((s * 9.0, 15.0, -0.6)), (5.0, 3.8, 5.2), "robe", body @ rot((0, 0, 1), -s * 24))
        m.torus(T((s * 9.4, 13.8, -0.6)), 4.8, 0.7, "gold", body @ rot((0, 0, 1), -s * 24))
        for a, l in ((-26, 4.6), (12, 6.6)):
            d = body @ rot((1, 0, 0), a) @ v(s * 0.55, 1, 0)
            c = T((s * 9.6, 16.4, -0.6))
            m.cone(c, c + unit(d) * (2.2 + l), 1.5, 0.2, "bone")
        m.box(T((s * 5.2, 21.0, -4.0)), (1.0, 6.4, 3.4), "robe", body @ rot((0, 1, 0), -s * 36) @ rot((0, 0, 1), -s * 16), rd=0.8, taper=0.45)
    # Manches larges et mains d'os.
    for s, hd in ((1, rh), (-1, lh)):
        sh, h_ = T((s * 9.0, 14.2, 0)), o + np.asarray(hd, float) - v(0, 0, 0)
        el, h2 = limb(m, sh, h_, 9.5, 9.5, (3.2, 3.0, 2.4), "robe", (s * 0.9, -1.0, -0.3))
        d = unit(h2 - el)
        m.cone(el + d * 2, el + d * 8.2, 2.6, 4.4, "robe")
        m.cone(el + d * 6.5, el + d * 8.7, 3.0, 3.5, "inner")
        m.cone(el + d * 6, h2, 1.1, 1.0, "bone")
        m.ball(h2, 1.9, "bone")
        if s < 0 or open_ > 0:
            for i in range(4):
                f = rot((0, 0, 1), (i - 1.5) * 24) @ unit(d * 0.5 + v(0, 0.8, 0.2))
                m.cone(h2 + f * 1.2, h2 + f * 4.6, 0.75, 0.45, "bone")
    # Tête : grand crâne, mâchoire, couronne à pointes, flammes dans les orbites.
    hm = body @ rot((1, 0, 0), 4 + head)
    hc = T((0, 24.0, 2.2))

    def Q(p):
        return hc + hm @ np.asarray(p, float)
    m.egg(Q((0, 1.6, -0.2)), (6.5, 6.3, 6.6), "bone", hm)
    m.box(Q((0, -2.2, 2.6)), (4.4, 2.6, 3.2), "bone", hm, rd=1.6, k=0.8)
    m.box(Q((0, -5.6 - open_ * 1.8, 2.7)), (2.9, 1.5, 2.5), "bone", hm, rd=1.0)
    m.box(Q((0, -4.2 - open_ * 0.8, 4.8)), (2.5, 0.35 + open_, 0.8), "void", hm, rd=0.2)
    for i in range(-2, 3):
        m.box(Q((i * 1.1, -3.9, 5.5)), (0.2, 1.0, 0.4), "void", hm, rd=0.1)
    for s in (-1, 1):
        m.egg(Q((s * 2.8, 0.5, 5.2)), (2.35, 2.3, 1.9), "void", hm)
        m.ball(Q((s * 2.75, 0.4, 6.3)), 1.05 + 0.2 * flame, "eye")
    m.box(Q((0, -2.0, 6.3)), (0.8, 1.0, 0.6), "void", hm, rd=0.2)
    m.torus(Q((0, 6.0, -0.6)), 5.3, 0.95, "gold", hm @ rot((1, 0, 0), -10))
    for i in range(9):
        a = np.radians(i * 40.0)
        l = 6.0 if i == 0 else 4.6
        b = v(np.sin(a) * 5.3, 6.4, np.cos(a) * 5.3 - 0.6)
        m.cone(Q(b), Q(b + v(np.sin(a) * 1.4, l, np.cos(a) * 1.4)), 1.2, 0.2, "gold")
    m.ball(Q((0, 7.4, 5.4)), 1.2, "soul")
    # Bâton : hampe noueuse, griffes d'os et flamme d'âme.
    sd = unit(np.asarray(staff, float))
    g = o + np.asarray(rh, float)
    top = g + sd * 21.0
    m.cone(g - sd * 21.0, top, 0.9, 1.15, "wood")
    for i in range(3):
        m.ball(g + sd * (7.0 + i * 5.0), 1.6, "gold" if i == 1 else "wood")
    for i in range(4):
        a = np.radians(45 + i * 90)
        ax = unit(np.cross(sd, v(0, 0, 1)))
        dr = ax * np.cos(a) + np.cross(sd, ax) * np.sin(a)
        m.cone(top, top + dr * 3.8 + sd * 2.6, 1.1, 0.9, "bone")
        m.cone(top + dr * 3.8 + sd * 2.6, top + dr * 1.8 + sd * 7.6, 0.9, 0.2, "bone")
    m.ball(top + sd * 3.2, 1.9 + 0.9 * flame, "soul")
    m.cone(top + sd * 4.2, top + sd * (6.0 + 3.6 * flame) + v(sway * 1.6, 0, 0), 1.5 + 0.6 * flame, 0.2, "soul")
    # Grimoire ouvert qui lévite devant la main gauche.
    if book > 0:
        bc = o + np.asarray(lh, float) + v(-5.0, 4.6 + sway * 0.6, 2.4)
        for s in (-1, 1):
            bb = rot((1, 0, 0), 38) @ rot((0, 0, 1), s * 17)
            c = bc + bb @ v(s * 3.4, 0, 0)
            m.box(c, (3.4, 0.5, 4.4), "gold", bb, rd=0.2)
            m.box(c + bb @ v(-s * 0.2, 0.8, 0), (3.0, 0.6, 3.9), "page", bb, rd=0.2)
            for i in range(3):
                m.box(c + bb @ v(-s * 0.2, 1.5, -2.2 + i * 2.2), (2.0, 0.25, 0.42), "soul" if book > 1 else "wood", bb, rd=0.1)
    return m


def poses():
    out = []
    for i in range(4):
        a = i / 4 * np.pi * 2
        out.append(dict(sway=np.sin(a), rh=v(12, 9 + 0.8 * np.sin(a), 8), lh=v(-11.5, 6 + 0.8 * np.cos(a), 9), flame=0.8 + 0.3 * np.cos(a)))
    out += [dict(sway=-0.6, rh=(10, 6, 10), lh=(-9, 9, 11), staff=(0.2, 1, 0.25), lean=9, head=6, flame=0.5, book=2),
            dict(sway=0.5, rh=(13, 17, 5), lh=(-14, 17, 5), staff=(0.18, 1, 0.0), lean=-5, head=-10, flame=1.6, book=2, open_=0.6),
            dict(sway=1.0, rh=(14, 21, 3), lh=(-15, 21, 3), staff=(0.24, 1, -0.05), lean=-9, head=-16, flame=2.4, book=2, open_=1.0),
            dict(sway=-1.0, rh=(9, 14, 14), lh=(-10, 13, 14), staff=(-0.1, 0.8, 0.75), lean=12, head=2, flame=2.0, book=2, open_=1.0),
            dict(sway=-0.4, rh=(11, 10, 10), lh=(-11, 8, 10), staff=(0.05, 1, 0.25), lean=5, head=0, flame=1.1, book=1)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE - 1, yaw=p.get("yaw", YAW), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(9))] * 8
