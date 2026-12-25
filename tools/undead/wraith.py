"""Spectre : linceul vide qui flotte, capuche sur deux braises, mains d'os trop longues, chaînes rompues, traîne effilochée."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb
from bones import claws

W, H, BASE, TILT = 72, 60, 6, 22
VIO = ramp("a060ff")[0]
MATS = {
    "veil": {"ramp": ramp("180c38", "34207a", "5c40bc", "9078f0", "d4c8ff"), "rimc": VIO, "rim": 1.1},
    "deep": {"ramp": ramp("0c0620", "1c1048", "3a2484"), "rim": 0.3},
    "mist": {"ramp": ramp("5a40c0", "9478f4", "dcd0ff"), "glow": True},
    "bone": {"ramp": ramp("4a4870", "8c8cb4", "d0d4f0", "ffffff"), "rimc": VIO},
    "iron": {"ramp": ramp("14141f", "34364c", "6a7090", "b8c0dc"), "rim": 0.3},
    "soul": {"ramp": ramp("a860ff", "dcb0ff", "ffffff"), "glow": True},
    "eye": {"ramp": ramp("ff70e0", "ffc0f8", "ffffff"), "glow": True},
    "void": {"ramp": ramp("04020c", "0a0618"), "rim": 0.0},
}


def model(rh=(6.0, 14.0, 6.6), lh=(-6.0, 14.6, 5.8), ph=0.0, lean=8.0, trail=1.0, turn=0.0, head=0.0, orb=0.0, spread=0.0, yaw=22.5):
    """ph : phase de l'ondulation ; trail : longueur de la traîne rejetée en arrière ; orb : âme entre les mains."""
    m = Model()
    o = v(0, 16.0, 0)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), lean)

    def T(p):
        return o + body @ np.asarray(p, float)

    # Linceul : cloche plissée dont le bas part en arrière et se défait en lambeaux.
    def shroud(p):
        q = (p - o) @ body
        y = -q[:, 1]
        u = np.clip(y / 15.0, 0, 1.2)
        cz = -trail * 7.5 * u ** 2.2 + 0.9 * np.sin(ph + u * 3.0) * u
        cx = 1.5 * np.sin(ph * 1.0 + 1.0 + u * 3.6) * u
        x, z = q[:, 0] - cx, q[:, 2] - cz
        an = np.arctan2(x, z)
        rr = 3.7 + 2.9 * np.sin(np.clip(u, 0, 1) * 2.2) - 1.7 * np.maximum(0, u - 0.75) * 4 * 0.6 + 0.6 * np.sin(an * 6 + ph) * (0.3 + u)
        hem = 12.2 + 3.4 * np.sin(an * 3 + 0.6) + 2.0 * np.sin(an * 7 + ph)
        return np.maximum(np.maximum(np.abs(np.hypot(x, z * 1.1) - rr) - 0.8, -y - 3.0), y - hem) * 0.5
    m.add(shroud, "veil", 0.0, T((0, -7, -2)), 17.0)
    m.cone(T((0, 0, 0)), T((0, -8.0, -2.0 * trail)), 3.0, 4.2, "deep")
    # Volutes d'âme qui s'échappent sous le linceul.
    for i in range(3):
        a = ph + i * 2.1
        p0 = T((np.sin(a) * 2.6, -11.0, -4.4 * trail + np.cos(a) * 1.6))
        p1 = p0 + v(np.sin(a + 1.2) * 1.6, -2.4, -2.6 * trail)
        m.cone(p0, p1, 1.4, 0.8, "mist")
        m.cone(p1, p1 + v(np.sin(a + 2.6) * 1.8, -0.4, -2.8 * trail), 0.8, 0.15, "mist")
    # Épaules et pèlerine.
    m.egg(T((0, 1.6, 0)), (5.8, 3.2, 4.0), "veil", body, 1.0)

    def cape(p):
        q = (p - T((0, 3.0, -0.4))) @ body
        an = np.arctan2(q[:, 0], q[:, 2])
        d = np.abs(np.linalg.norm(q / v(1.0, 0.95, 0.85), axis=1) - 6.6) - 0.6
        return np.maximum(d, np.maximum(q[:, 1] - 0.4, -q[:, 1] - 3.4 - 1.3 * np.sin(an * 5 + 0.4))) * 0.8
    m.add(cape, "veil", 0.0, T((0, 3.0, -0.4)), 7.6)
    # Capuche creuse à pointe, braises au fond.
    hr = body @ rot((1, 0, 0), -lean * 0.6 + head)
    hc = T((0, 7.4, 1.0))

    def hood(p):
        q = (p - hc) @ hr
        s = np.abs(np.linalg.norm(q / v(0.98, 1.1, 1.05), axis=1) - 4.8) - 0.75
        hole = np.hypot(q[:, 0] / 3.1, (q[:, 1] + 0.7) / 3.8) - 1.0
        return np.maximum(s, -np.maximum(hole * 3.0, -q[:, 2] + 0.6)) * 0.85
    m.add(hood, "veil", 0.0, hc, 6.4)
    m.ball(hc + hr @ v(0, 0, -0.4), 4.0, "void")
    m.cone(hc + hr @ v(0, 3.4, -2.6), hc + hr @ v(0.6 * np.sin(ph), 4.6, -6.0), 2.4, 1.2, "veil", 0.6)
    m.cone(hc + hr @ v(0.6 * np.sin(ph), 4.6, -6.0), hc + hr @ v(1.4 * np.sin(ph + 0.8), 2.4, -8.8), 1.2, 0.15, "veil", 0.4)
    for s in (-1, 1):
        m.egg(hc + hr @ v(s * 1.6, -0.1, 3.5), (1.15, 0.85, 0.8), "eye", hr @ rot((0, 0, 1), s * 20))
    # Manches vides, longues mains, bracelets et chaînes rompues.
    for s, hd in ((1, rh), (-1, lh)):
        hd = np.asarray(hd, float)
        sh = T((s * 5.2, 2.0, 0))
        el, h2 = limb(m, sh, hd, 6.0, 6.4, (2.1, 1.9, 1.0), "veil", v(s * 0.8, -1.0, -0.4))
        d = unit(h2 - el)
        m.cone(el + d * 1.0, el + d * 5.0, 1.9, 2.7, "veil")
        m.cone(el + d * 4.6, el + d * 5.2, 1.7, 2.0, "void")
        m.cone(el + d * 4.0, h2, 0.8, 0.85, "bone")
        m.torus(el + d * 5.6, 1.25, 0.5, "iron", np.stack([unit(np.cross(d, v(0, 0, 1) + d * 0.1)), d, unit(np.cross(unit(np.cross(d, v(0, 0, 1) + d * 0.1)), d))], axis=1))
        for i in range(3):
            m.torus(el + d * 5.4 + v(np.sin(ph + i) * 0.4 * i, -1.6 - i * 1.5, 0), 0.75, 0.36, "iron", rot((0, 0, 1), 90) @ rot((1, 0, 0), 90 * (i % 2)))
        claws(m, h2, d + v(0, 0.25, 0), 4, 26 + spread * 10, 4.6, 0.62, "bone")
    if orb > 0:
        c = (np.asarray(rh, float) + np.asarray(lh, float)) * 0.5 + body @ v(0, 0.6, 2.6)
        m.ball(c, 1.4 + 1.5 * orb, "soul")
    return m


def poses():
    out = [dict(ph=0.0, trail=0.5)]
    for i in range(6):
        a = i / 6 * np.pi * 2
        out.append(dict(ph=a, trail=1.15, lean=20, head=-6, rh=(5.6, 13.0 + np.sin(a), 8.0), lh=(-5.6, 13.0 + np.sin(a + 1.6), 7.4)))
    out += [dict(ph=1.0, trail=0.4, lean=-8, head=10, rh=(6.6, 21.0, 5.0), lh=(-6.6, 21.0, 5.0), orb=0.5, spread=1),
            dict(ph=2.0, trail=1.3, lean=24, head=-14, rh=(3.4, 15.4, 12.0), lh=(-3.4, 15.4, 12.0), orb=1.0, spread=1),
            dict(ph=3.0, trail=0.9, lean=16, head=-6, rh=(5.4, 13.0, 9.6), lh=(-5.4, 13.0, 9.6), spread=1)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", 22.5), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(10))] * 8
