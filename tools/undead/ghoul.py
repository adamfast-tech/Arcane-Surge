"""Goule : charognard voûté qui galope sur ses longs bras, échine hérissée, gueule fendue jusqu'aux oreilles."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb
from bones import claws

W, H, BASE, TILT = 68, 50, 7, 22
RED = ramp("ff4060")[0]


def _skin(p):
    return 0.07 * np.sin(p[:, 0] * 1.7 + 2.0 * np.sin(p[:, 1] * 0.9)) + 0.05 * np.sin(p[:, 2] * 2.1 + p[:, 1])


MATS = {
    "skin": {"ramp": ramp("1c0e2c", "40264e", "744a72", "aa7c98", "e4c4c8"), "tex": _skin, "rimc": RED, "rim": 0.45},
    "pale": {"ramp": ramp("5a4450", "a08c88", "e0d4bc", "ffffff"), "tex": _skin, "rimc": RED, "rim": 0.3},
    "bone": {"ramp": ramp("5a4c50", "a89c8c", "e8e0c8", "ffffff"), "rim": 0.2},
    "gore": {"ramp": ramp("38040c", "7c0c1c", "c42438", "ff5a6a"), "rim": 0.0},
    "rag": {"ramp": ramp("140c10", "2e1c24", "4e3440", "74525c"), "rim": 0.3},
    "eye": {"ramp": ramp("ff1030", "ff3048", "ff8078"), "glow": True},
    "void": {"ramp": ramp("10040a", "200810"), "rim": 0.0},
}


def model(rh=(6.4, 1.6, 9.0), lh=(-6.4, 1.6, 7.6), rf=0.0, lf=0.0, rise=0.0, bob=0.0, lean=0.0, jaw=0.35, head=0.0, turn=0.0, fr=0.0, fl=0.0, grab=0.0, yaw=22.5):
    """rh, lh : griffes au sol (repère du monde) ; rf, lf : pas des pattes ; rise : il se redresse ; fr, fl : patte levée."""
    m = Model()
    hip = v(0, 8.6 + bob + rise * 0.8, -4.4)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), 52.0 - rise * 34.0 + lean)

    def T(p):
        return hip + body @ np.asarray(p, float)
    # Pattes arrière à double pli.
    for s, z, up in ((-1, lf, fl), (1, rf, fr)):
        f = v(s * 3.8, 1.0 + up * 2.2, -4.2 + z * 5.4)
        kn, an = hip + v(s * 4.2, -1.0 + up, 3.4 + z * 1.6), f + v(s * 0.2, 3.4, -2.4)
        m.cone(hip + v(s * 2.2, 0, 0), kn, 2.5, 1.6, "skin", 0.8)
        m.cone(kn, an, 1.5, 0.95, "skin", 0.4)
        m.cone(an, f, 1.0, 1.0, "skin", 0.4)
        claws(m, f + v(0, -0.1, 0.4), v(s * 0.1, -0.05, 1), 3, 26, 2.6, 0.75, "bone")
    m.egg(hip, (3.6, 3.0, 3.0), "skin", body, 1.2)
    m.box(T((0, -0.4, 0)), (3.7, 2.6, 3.1), "rag", body, rd=1.4, taper=-0.2,
          cut=lambda q: -(q[:, 1] + 1.6 - 1.0 * np.abs(np.sin(np.arctan2(q[:, 0], q[:, 2]) * 4))))
    # Tronc creusé, côtes saillantes, échine de pointes.
    m.egg(T((0, 5.0, -0.2)), (3.3, 5.6, 2.7), "skin", body, 1.4)
    m.egg(T((0, 9.2, 0)), (5.0, 3.6, 3.6), "skin", body, 1.4)
    for i in range(3):
        for s in (-1, 1):
            y = 4.6 + i * 2.2
            m.cone(T((s * (3.0 + 0.5 * i), y, 1.6)), T((s * (2.7 + 0.5 * i), y + 0.9, -1.4)), 0.75, 0.6, "pale")
    for i in range(4):
        b = T((0, 1.0 + i * 3.3, -2.3 - 0.8 * np.sin(i / 3 * np.pi)))
        ln = (3.0, 4.6, 5.4, 4.0)[i]
        m.cone(b, b + body @ v(0, -0.7, -1.0) * ln, 1.5, 0.12, "bone")
    # Longs bras griffus.
    for s, hd in ((1, rh), (-1, lh)):
        hd = np.asarray(hd, float)
        sh = T((s * 4.7, 10.2, 0.2))
        el, h2 = limb(m, sh, hd, 7.6, 7.4, (2.2, 1.5, 1.35), "skin", v(s * 1.0, 0.5, -0.6), 0.5)
        m.cone(el, el + unit(el - (sh + h2) * 0.5) * 2.2, 1.0, 0.12, "bone")
        m.ball(h2, 1.7, "skin", 0.4)
        dr = v(-s * 0.1, -0.16, 1) if hd[1] < 4 else unit(h2 - el) + v(0, -0.3, 0.5)
        claws(m, h2, dr, 4, 24, 4.4, 0.8, "gore" if grab > 0 else "bone")
        m.torus(h2 + (el - h2) * 0.22, 1.35, 0.6, "gore", rot((1, 0, 0), 60))
    # Grosse tête basse, front fuyant, gueule qui s'ouvre d'une oreille à l'autre.
    R = rot((0, 1, 0), turn * 0.6) @ rot((1, 0, 0), 4 + head)
    hc = T((0, 13.8, 1.8)) + v(0, 0.2 + rise, 1.2)
    k = 1.28

    def Q(*p):
        return hc + R @ (v(*p) * k)
    m.cone(T((0, 11.0, 0)), hc, 2.6, 2.4, "skin", 1.0)
    m.egg(Q(0, 0.9, -0.2), v(3.9, 3.1, 4.0) * k, "skin", R, 0.6)
    m.egg(Q(0, -0.2, 2.4), v(3.1, 1.6, 2.7) * k, "skin", R, 0.8)
    jr = R @ rot((1, 0, 0), 8 + jaw * 36)
    jc = Q(0, -1.2, -0.8)
    m.box(jc + jr @ (v(0, -0.8, 2.9) * k), v(2.9, 0.8, 3.1) * k, "skin", jr, rd=0.7)
    m.box(jc + jr @ (v(0, 0.2 + jaw * 0.5, 2.5) * k), v(2.5, 0.4 + jaw * 0.9, 2.5) * k, "gore", jr, rd=0.2)
    for i in range(5):
        x = (i - 2) * 1.1
        z = 5.0 - 0.35 * abs(i - 2) ** 1.4
        m.cone(Q(x, -1.0, z), Q(x * 1.02, -3.1, z + 0.1), 0.8, 0.15, "bone")
        if i % 2 == 0:
            m.cone(jc + jr @ (v(x, -0.2, z + 0.7) * k), jc + jr @ (v(x, 1.9, z + 0.8) * k), 0.8, 0.15, "bone")
    for s in (-1, 1):
        m.ball(Q(s * 1.75, 1.2, 2.9), 1.7, "void")
        m.ball(Q(s * 1.75, 1.2, 3.5), 1.2, "eye")
        e = Q(s * 3.3, 1.6, -0.8)
        m.cone(e, e + R @ v(s * 5.6, 3.0, -3.6), 1.7, 0.15, "skin")
        m.cone(e + R @ v(s * 0.6, 0.2, 0.9), e + R @ v(s * 3.6, 1.9, -1.7), 0.9, 0.15, "gore")
    # Touffe de crins morts sur la nuque.
    for i in range(4):
        m.cone(Q(0, 3.4 - i * 0.9, -1.0 - i * 1.1), Q((i % 2 - 0.5) * 1.6, 4.9 - i * 1.0, -3.6 - i * 1.2), 1.1, 0.2, "rag")
    return m


def poses():
    out = [dict()]
    for i in range(6):
        a = i / 6 * np.pi * 2
        c, s = np.cos(a), np.sin(a)
        # Galop : les bras se jettent en avant, les pattes suivent.
        out.append(dict(rh=(5.4, 1.6 + 3.4 * max(0.0, np.cos(a - 0.4)), 7.0 + 5.4 * s), lh=(-5.4, 1.6 + 3.4 * max(0.0, np.cos(a + 0.5)), 6.4 + 5.4 * np.sin(a + 0.8)),
                        rf=-np.sin(a + 0.5) * 0.9, lf=-np.sin(a + 1.2) * 0.9, fr=max(0.0, -np.cos(a + 0.5)), fl=max(0.0, -np.cos(a + 1.2)), bob=1.2 * np.cos(a + 2.4), lean=7 * s, jaw=0.4 + 0.25 * c, head=-6 * s))
    out += [dict(rh=(8.2, 16.0, 1.0), lh=(-6.6, 8.0, 7.0), rise=0.8, turn=-20, jaw=0.9, head=-14, rf=-0.3, lf=0.4),
            dict(rh=(1.6, 6.4, 13.5), lh=(-6.4, 3.0, 5.0), rise=0.25, turn=22, lean=4, jaw=1.0, head=4, rf=0.6, lf=-0.4, grab=1),
            dict(rh=(-2.6, 2.4, 11.0), lh=(-7.0, 9.0, 6.0), rise=0.1, turn=30, lean=4, jaw=0.15, head=10, rf=0.4, lf=-0.2, grab=1)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", 22.5), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(10))] * 8
