"""Chevalier de la mort : heaume cornu ouvert sur un crâne, armure noire, cape en lambeaux, grande épée runique."""
import numpy as np
from sdf import Model, v, unit, rot, frame, render, ramp, limb, hexa

W, H, BASE, TILT = 124, 104, 12, 26
FRONT, BACK = 32.0, 140.0


def _scratch(p):
    return 0.05 * np.sin(p[:, 0] * 1.9 + p[:, 1] * 0.8) * np.sin(p[:, 1] * 1.3 - p[:, 2] * 1.1)


MATS = {
    "steel": {"ramp": ramp("0c0b14", "1a1928", "2c2c42", "474a68", "747a9e", "b4bcdc"), "tex": _scratch},
    "dark": {"ramp": ramp("08070e", "12101c", "1e1c2c", "302e44"), "rim": 0.6},
    "trim": {"ramp": ramp("3a1e10", "6e3c18", "b0702c", "e8b45a", "fff0b0")},
    "bone": {"ramp": ramp("5a4c48", "94866e", "cfc3a0", "f2ecd4", "ffffff"), "rim": 0.4},
    "horn": {"ramp": ramp("2a2024", "5a4a44", "94846c", "cfc3a0", "f6f0dc"), "rim": 0.4},
    "cape": {"ramp": ramp("12050f", "280a20", "481030", "741a44", "a4285a"), "rim": 0.5},
    "blade": {"ramp": ramp("2a2c40", "4a5070", "7c86aa", "b8c4e2", "f0f6ff"), "rim": 0.0},
    "glow": {"ramp": ramp("c030f0", "e84cff", "ff70ff", "ffb8ff"), "glow": True},
    "eye": {"ramp": ramp("ff30d8", "ff50ff", "ffc8ff"), "glow": True},
    "void": {"ramp": ramp("050308", "0a0610"), "rim": 0.0},
}


def model(hand, blade, yaw=BACK, turn=0.0, lean=0.0, side=0.0, stride=0.0, bob=0.0, sway=0.0, roll=0.0, crouch=0.0):
    """hand : poing (repère du torse) ; blade : direction de la lame ; turn/lean/side : torse, en degrés ;
    stride : pas (-1 à 1) ; sway : cape."""
    m = Model()
    hip = v(0, 23.5 + bob - crouch, 0)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), lean) @ rot((0, 0, 1), side)

    def T(p):
        return hip + body @ (np.asarray(p, float))

    def D(d):
        return body @ np.asarray(d, float)
    # Jambes : cuissardes, genouillères à pointe, solerets.
    for s, st in ((-1, stride), (1, -stride)):
        h = hip + v(s * 4.6, -1.0, 0)
        up = max(0.0, st) * 2.6 if st > 0 else 0.0
        foot = v(s * 6.4, 2.6 + up * 0.6, st * 7.0)
        knee, _ = limb(m, h, foot, 11.5, 11.5, (3.9, 3.3, 3.0), "dark", v(s * 0.35, 0, 1))
        m.cone(knee + v(0, 1.2, 0.8), knee + v(s * 0.4, 1.8, 4.2), 3.2, 0.7, "steel")
        shin = foot - knee
        m.cone(knee + shin * 0.22 + v(0, 0, 0.7), knee + shin * 0.88 + v(0, 0, 0.5), 3.5, 3.0, "steel")
        m.box(foot + v(0, -0.9, 2.0), (2.7, 1.7, 4.6), "steel", rd=1.3)
        m.cone(foot + v(0, -1.4, 6.2), foot + v(0, -1.2, 8.6), 1.5, 0.4, "trim")
    # Bassin, tassettes et pagne de tissu frappé d'une rune.
    m.egg(hip, (6.6, 4.2, 5.2), "dark", body)
    m.torus(T((0, 2.4, 0)), 6.3, 1.2, "trim", body)
    for s in (-1, 1):
        m.box(T((s * 6.0, -3.2, 1.6)), (2.5, 4.8, 3.4), "steel", body @ rot((0, 0, 1), s * 13), rd=1.0, taper=-0.35)
    sw = rot((1, 0, 0), -4 + stride * 5)
    m.box(T((0, -6.6, 5.0)), (3.2, 8.4, 0.6), "cape", body @ sw, rd=0.4,
          cut=lambda q: -(q[:, 1] + 6.4 - 1.7 * np.abs(np.sin(q[:, 0] * 1.5))))
    m.ball(T((0, 2.4, 6.6)), 1.9, "bone")
    for s in (-1, 1):
        m.ball(T((s * 0.7, 2.7, 8.1)), 0.55, "void")
    # Torse : plastron, abdomen, col, cœur runique.
    m.egg(T((0, 6.6, 0)), (6.4, 6.0, 4.8), "dark", body)
    m.box(T((0, 12.8, 0.3)), (8.6, 6.4, 5.3), "steel", body, rd=3.4, taper=-0.3, k=1.4)
    for i in range(3):
        for s in (-1, 1):
            m.cone(T((s * 1.4, 7.6 - i * 2.3, 4.9 - i * 0.2)), T((s * 6.0, 8.6 - i * 2.3, 2.9)), 0.85, 0.6, "steel")
    m.cone(T((0, 9.2, 5.9)), T((0, 16.6, 5.7)), 0.8, 0.8, "trim")
    m.ball(T((0, 13.6, 6.1)), 1.8, "glow")
    m.torus(T((0, 13.6, 5.9)), 2.3, 0.6, "trim", body @ rot((1, 0, 0), 90))
    m.torus(T((0, 19.6, 0)), 4.6, 1.5, "steel", body)
    # Cape : pan courbe qui part des épaules, ourlet déchiré.
    cp = hip + body @ v(0, 19.4, -5.4)
    bend = 20.0 * np.tan(np.radians(np.clip(lean, 0, 40)))
    cm = rot((0, 1, 0), turn * 0.6) @ rot((1, 0, 0), 12 + abs(sway) * 9) @ rot((0, 0, 1), sway * 9)

    def cape(p):
        q = (p - cp) @ cm
        y = -q[:, 1]
        u = np.clip(y / 40.0, 0, 1)
        hw = 8.8 + 6.0 * u
        fold = 1.0 * np.sin(q[:, 0] * 0.95 + u * 2.2 + sway * 2.0) * (0.25 + u) - 2.6 * (q[:, 0] / hw) ** 2 * (1 - u) * -1.0
        fold = fold - bend * np.clip(y / 20.0, 0, 1) ** 0.8 * (1.0 - 0.35 * np.clip((y - 20.0) / 18.0, 0, 1))
        hem = 34.0 + 3.4 * np.sin(q[:, 0] * 1.05 + 0.6) + 2.4 * np.sin(q[:, 0] * 2.3 + 1.7)
        d = np.maximum(np.abs(q[:, 0]) - hw, np.abs(q[:, 2] - fold) - 1.25)
        return np.maximum(np.maximum(d, -y - 1.0), y - hem) * 0.5
    m.add(cape, "cape", 0.0, cp - cm @ v(0, 19, bend * 0.5), 32.0 + bend)
    # Bras et gantelets : les deux mains sur la poignée.
    g = T(hand)
    bd = unit(D(blade))
    hands = {1: g + bd * 2.4, -1: g - bd * 3.4}
    for s in (-1, 1):
        sh = T((s * 10.4, 16.4, 0))
        el, hd = limb(m, sh, hands[s], 10.5, 10.5, (3.3, 3.0, 2.7), "dark", D((s * 0.8, -1.0, -0.5)))
        m.cone(el + (hd - el) * 0.25, el + (hd - el) * 0.86, 3.5, 3.0, "steel")
        m.cone(el, el + unit(el - (sh + hd) * 0.5) * 4.0, 2.5, 0.4, "steel")
        m.ball(hd, 2.9, "steel")
        # Épaulières : deux lames, une gueule de crâne et trois pointes.
        pm = body @ rot((0, 0, 1), -s * 20)
        pc = T((s * 11.4, 18.6, 0))
        m.egg(pc, (6.6, 5.2, 6.6), "steel", pm)
        m.egg(pc + pm @ v(s * 1.2, -2.7, 0), (6.9, 3.4, 6.2), "dark", pm)
        m.torus(pc + pm @ v(s * 0.6, -1.6, 0), 6.2, 0.75, "trim", pm)
        for a, l in ((-32, 6.5), (4, 9.0), (40, 6.5)):
            dr = pm @ rot((1, 0, 0), a) @ v(s * 0.42, 1, 0)
            m.cone(pc + dr * 3.6, pc + dr * (4.6 + l), 1.7, 0.25, "horn")
    # Tête : crâne dans un heaume ouvert, cornes de bélier dressées, crête.
    hc = T((0, 25.4, 1.2))
    hm = body @ rot((0, 1, 0), -turn * 0.7) @ rot((1, 0, 0), 4 - lean * 0.6) @ rot((0, 0, 1), roll)

    def Hh(p):
        return hc + hm @ np.asarray(p, float)
    m.egg(Hh((0, 0.2, 0.6)), (4.9, 5.4, 5.0), "bone", hm)
    m.box(Hh((0, -4.4, 2.6)), (2.9, 1.9, 2.6), "bone", hm, rd=1.0)
    for i in range(-2, 3):
        m.box(Hh((i * 1.15, -4.0, 5.2)), (0.22, 1.5, 0.5), "void", hm, rd=0.1)
    for s in (-1, 1):
        m.egg(Hh((s * 2.15, -0.1, 4.7)), (1.75, 1.75, 1.5), "void", hm)
        m.ball(Hh((s * 2.1, -0.1, 5.6)), 1.05, "eye")
    m.box(Hh((0, -1.9, 5.5)), (0.55, 0.8, 0.5), "void", hm, rd=0.2)

    def helm(p):
        q = (p - hc) @ hm
        shell = np.abs(np.linalg.norm(q / v(1.0, 1.08, 1.04), axis=1) - 6.5) - 0.75
        face = np.maximum(np.abs(q[:, 0]) - 4.3 + 0.28 * np.maximum(0, -q[:, 1]), np.maximum(q[:, 1] - 2.1 - 0.35 * np.abs(q[:, 0]) * 1.2, -q[:, 2]))
        return np.maximum(np.maximum(shell, -face), -q[:, 1] - 6.4) * 0.8
    m.add(helm, "steel", 0.0, hc, 8.4)
    m.cone(Hh((0, 3.0, 6.9)), Hh((0, 8.6, 3.6)), 0.85, 1.2, "trim")
    m.cone(Hh((0, 8.6, 3.6)), Hh((0, 7.2, -5.6)), 1.2, 0.7, "trim")
    m.cone(Hh((0, 2.9, 7.0)), Hh((0, -1.4, 6.9)), 0.8, 0.35, "steel")
    for s in (-1, 1):
        pts = [Hh((s * 5.6, 3.0, 0.2)), Hh((s * 10.4, 5.0, -0.8)), Hh((s * 12.8, 9.8, -0.4)), Hh((s * 11.4, 15.2, 1.4))]
        rr = [2.3, 1.9, 1.3, 0.25]
        for a in range(3):
            m.cone(pts[a], pts[a + 1], rr[a], rr[a + 1], "horn")
        m.torus(Hh((s * 6.4, 3.4, 0.1)), 2.1, 0.7, "trim", hm @ rot((0, 0, 1), -s * 68))
    # Épée : longue lame à gorge runique, garde en os, pommeau.
    bm = frame(bd, D((0, 0, 1)))
    base = g + bd * 6.2
    ln = 41.0

    def edge(p):
        q = (p - base) @ bm
        y = q[:, 1]
        hw = 3.5 - 0.5 * np.clip(y / ln, 0, 1) + 0.9 * np.exp(-((y - 2.0) / 2.2) ** 2)
        hw = np.minimum(hw, np.maximum(0.0, ln - y) * 0.52)
        th = 1.25 * (1 - 0.72 * np.abs(q[:, 0]) / np.maximum(hw, 0.4))
        return np.maximum(np.maximum(np.abs(q[:, 0]) - hw, np.abs(q[:, 2]) - np.maximum(th, 0.16)), np.maximum(-y, y - ln)) * 0.55
    m.add(edge, "blade", 0.0, base + bd * ln * 0.5, ln * 0.5 + 2.5)

    def runes(p):
        q = (p - base) @ bm
        y = q[:, 1]
        c = np.mod(y, 6.4) - 3.2
        sg = np.minimum(np.maximum(np.abs(q[:, 0]) - 0.72, np.abs(c) - 1.9), np.maximum(np.abs(np.abs(q[:, 0]) + np.abs(c) - 1.5) - 0.5, np.abs(c) - 1.7))
        return np.maximum(np.maximum(sg, np.abs(q[:, 2]) - 1.5), np.maximum(2.0 - y, y - 33.0)) * 0.6
    m.add(runes, "glow", 0.0, base + bd * 17.0, 18.0)
    m.cone(g - bd * 6.4, base, 1.15, 1.15, "dark")
    side_ = bm[:, 0]
    for s in (-1, 1):
        m.cone(base, base + side_ * s * 7.2 + bd * 0.4, 1.7, 1.2, "horn")
        m.cone(base + side_ * s * 7.2 + bd * 0.4, base + side_ * s * 9.0 + bd * 4.6, 1.2, 0.25, "horn")
    m.ball(base, 2.4, "bone")
    for s in (-1, 1):
        m.ball(base + bm[:, 2] * -s * 0.0 + side_ * s * 0.9 + bm[:, 2] * 2.0, 0.6, "eye")
        m.ball(base + side_ * s * 0.9 - bm[:, 2] * 2.0, 0.6, "eye")
    m.ball(g - bd * 7.0, 1.9, "trim")
    return m


def lerp(a, b, k):
    return {n: (np.asarray(a.get(n, 0.0), float) * (1 - k) + np.asarray(b.get(n, 0.0), float) * k) for n in set(a) | set(b)}


GUARD = dict(hand=(5.5, 6.5, 9.5), blade=(0.34, 1.0, -0.12), turn=-8.0, lean=5.0)


def poses():
    # Il se lève face au joueur, le regarde, puis se retourne vers l'ennemi.
    out = [dict(GUARD, yaw=FRONT), dict(GUARD, yaw=FRONT, bob=0.5, sway=0.2), dict(GUARD, yaw=86.0, stride=0.5, sway=0.5)]
    for i in range(6):
        a = i / 6 * np.pi * 2
        out.append(dict(GUARD, stride=np.sin(a), bob=0.8 * abs(np.cos(a)) - 0.4, side=2.5 * np.sin(a), sway=0.35 * np.sin(a + 0.8),
                        hand=np.array(GUARD["hand"]) + v(0, 0.5 * np.cos(2 * a), 0)))
    # Grand coup de droite à gauche.
    out += [dict(hand=(10, 14, 3), blade=(0.95, 0.75, -0.75), turn=-34, lean=-5, side=-4, stride=-0.5, sway=-0.4, crouch=0.5),
            dict(hand=(11, 11, 2), blade=(1.0, 0.25, -1.0), turn=-50, lean=-2, side=-6, stride=-0.7, sway=-0.6, crouch=1.4),
            dict(hand=(7, 6, 11), blade=(1.0, -0.12, 0.75), turn=-4, lean=14, stride=0.7, sway=0.6, crouch=2.8),
            dict(hand=(-3, 5, 12), blade=(-0.75, -0.25, 1.0), turn=26, lean=18, stride=1.0, sway=1.0, crouch=3.4),
            dict(hand=(-9, 7, 7), blade=(-1.0, 0.0, 0.1), turn=46, lean=12, stride=1.0, sway=0.8, crouch=2.8),
            dict(hand=(-3, 7, 10), blade=(-0.5, 0.9, 0.1), turn=16, lean=6, stride=0.5, sway=0.2, crouch=1.0)]
    # Revers, de gauche à droite.
    out += [dict(hand=(-9, 11, 6), blade=(-0.9, 0.55, -0.6), turn=36, lean=0, side=5, stride=0.5, sway=0.4, crouch=0.8),
            dict(hand=(-10, 8, 4), blade=(-1.0, 0.0, -0.8), turn=52, lean=6, side=6, stride=0.7, sway=0.5, crouch=2.0),
            dict(hand=(-5, 6, 11), blade=(-0.95, -0.15, 0.8), turn=14, lean=16, stride=-0.6, sway=-0.6, crouch=3.0),
            dict(hand=(4, 6, 12), blade=(0.8, -0.05, 1.0), turn=-18, lean=16, stride=-1.0, sway=-1.0, crouch=3.2),
            dict(hand=(10, 9, 5), blade=(1.0, 0.3, -0.1), turn=-42, lean=8, stride=-0.9, sway=-0.8, crouch=2.2),
            dict(hand=(7, 7, 9), blade=(0.6, 0.95, -0.1), turn=-18, lean=5, stride=-0.4, sway=-0.2, crouch=0.6)]
    # Coup de bourreau : la lame passe au-dessus de la tête et s'abat.
    out += [dict(hand=(3, 19, 7), blade=(0.25, 1.0, -0.55), turn=-6, lean=-9, stride=-0.4, sway=-0.4),
            dict(hand=(2, 23, 1), blade=(0.12, 0.5, -1.0), turn=-4, lean=-16, stride=-0.6, sway=-0.7, bob=0.8),
            dict(hand=(2, 19, 9), blade=(0.12, 0.95, 0.9), turn=0, lean=8, stride=0.5, sway=0.7, bob=0.6),
            dict(hand=(1, 6, 13), blade=(0.05, -0.35, 1.0), turn=4, lean=30, stride=1.0, sway=1.0, crouch=4.6),
            dict(hand=(1, 5, 13), blade=(0.05, -0.42, 1.0), turn=4, lean=32, stride=1.0, sway=0.8, crouch=5.0),
            dict(hand=(3, 7, 11), blade=(0.25, 0.7, 0.6), turn=-2, lean=14, stride=0.5, sway=0.2, crouch=2.0)]
    return out


def draw(p):
    p = dict(p)
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", BACK), tilt=TILT)


YAWS = [FRONT, 86.0, BACK, 180.0, 360.0 - BACK]
CELLS = [[0, 1], [2], list(range(3, 27)), list(range(3, 9)), list(range(3, 27))]
