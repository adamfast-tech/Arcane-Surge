"""Golem d'os : ossuaire qui marche. Tas de côtes et de crânes autour d'une âme bleue, crâne de bélier, poings de fémurs liés."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb
from bones import skull

W, H, BASE, TILT = 108, 90, 13, 22
ICE = ramp("50b8ff")[0]
MATS = {
    "bone": {"ramp": ramp("2c2c40", "5c5c70", "9a9890", "d6d0b4", "fffbe6"), "rimc": ICE, "rim": 0.8},
    "old": {"ramp": ramp("1c1826", "3a3340", "625648", "8e7a5c", "b8a47c"), "rimc": ICE, "rim": 0.7},
    "skull": {"ramp": ramp("3c3c54", "80809c", "ccccc8", "f8f4e4", "ffffff"), "rimc": ICE, "rim": 0.8},
    "horn": {"ramp": ramp("120e14", "2a2024", "483830", "746048", "a89070"), "rimc": ICE, "rim": 0.4},
    "cord": {"ramp": ramp("180c10", "3c2020", "6c3c30"), "rim": 0.2},
    "deep": {"ramp": ramp("050a16", "0a1830", "10305c"), "rim": 0.0},
    "soul": {"ramp": ramp("1c80ff", "50c0ff", "c8f4ff"), "glow": True},
    "eye": {"ramp": ramp("1078ff", "38b0ff", "a8ecff"), "glow": True},
    "void": {"ramp": ramp("04060e", "0a0e1a"), "rim": 0.0},
}


def model(rh=(16.5, 8.0, 7.0), lh=(-16.5, 8.0, 7.0), stride=0.0, bob=0.0, lean=14.0, turn=0.0, side=0.0, head=0.0, jaw=0.2, heart=1.0, crouch=0.0, yaw=22.5):
    """rh, lh : poings (repère du monde)."""
    m = Model()
    hip = v(0, 13.0 + bob - crouch, -1.5)
    body = rot((0, 1, 0), turn) @ rot((1, 0, 0), lean) @ rot((0, 0, 1), side)

    def T(p):
        return hip + body @ np.asarray(p, float)
    # Jambes trapues : faisceaux de tibias liés.
    for s, st in ((-1, stride), (1, -stride)):
        f = v(s * 7.4, 2.4 + max(0.0, st) * 2.4, st * 6.4 - 0.6)
        h = hip + v(s * 5.2, -1.0, 0)
        kn = (h + f) * 0.5 + v(s * 1.2, 0.6, 2.4)
        for dx, dz, mt in ((-1.6, 0.6, "bone"), (1.6, 0.4, "old"), (0, -1.8, "old"), (0, 1.8, "bone")):
            m.cone(h + v(dx, 0, dz), kn + v(dx, 0, dz), 1.9, 1.6, mt)
            m.cone(kn + v(dx, 0, dz), f + v(dx * 1.1, 1.0, dz), 1.6, 1.8, mt)
        m.torus(kn, 3.1, 0.9, "cord", rot((0, 0, 1), s * 8))
        m.egg(kn + v(0, 0.4, 2.6), (2.3, 2.2, 1.6), "bone")
        m.box(f + v(0, -0.6, 1.4), (3.7, 1.7, 4.6), "old", rd=1.4)
        for i in (-1, 0, 1):
            m.cone(f + v(i * 2.2, -0.8, 5.2), f + v(i * 2.5, -1.4, 8.0), 1.2, 0.3, "bone")
    m.egg(hip, (7.0, 4.6, 5.6), "old", body, 0.8)
    m.torus(T((0, 1.4, 0)), 6.4, 1.2, "cord", body)
    skull(m, T((0, -0.6, 6.0)), body @ rot((1, 0, 0), 10), 0.95, 0.5)
    # Torse : masse sombre, âme qui brûle entre d'énormes côtes.
    m.egg(T((0, 10.5, -1.2)), (9.4, 9.0, 6.8), "deep", body)
    m.egg(T((0, 9.6, 4.0)), (4.4, 4.8 + heart, 3.4 + heart * 0.5), "soul", body)
    for i in range(4):
        y, r = 4.4 + i * 3.9, (8.4, 10.2, 11.2, 10.6)[i]
        for s in (-1, 1):
            pts = [T((r * np.sin(a) * s, y - 2.2 * (1 - np.cos(a)) * 0.5 + 0.9 * np.sin(a), -r * 0.62 * np.cos(a) + 0.6)) for a in np.radians((14, 56, 98, 134, 158 - i * 3))]
            for k in range(4):
                m.cone(pts[k], pts[k + 1], 1.5 - k * 0.16, 1.4 - k * 0.2, "bone" if (i + (s > 0)) % 2 else "old")
    # Échine : épieux d'os plantés dans le dos.
    for i in range(5):
        m.box(T((0, 3.4 + i * 3.7, -6.8)), (2.0, 1.15, 1.7), "bone", body @ rot((1, 0, 0), -10 + i * 5), rd=0.7)
        for s in (-1, 1):
            m.egg(T((s * 3.7, 4.8 + i * 3.4, -6.5 + 0.1 * i)), (1.7, 1.05, 1.5), "soul", body @ rot((0, 0, 1), s * 24))
    for x, y, l, a in ((-3.2, 14.0, 13, 16), (3.6, 13.0, 12, -20), (-7.0, 15.0, 11, 36), (7.4, 16.0, 13, -34), (0.4, 18.5, 12, -3)):
        b = T((x, y, -5.4))
        d = body @ rot((0, 0, 1), a) @ v(0, 1.0, -0.6)
        m.cone(b, b + d * l * 0.55, 1.9, 1.5, "bone")
        m.cone(b + d * l * 0.55, b + d * l + v(0, 0, 1.5), 1.5, 0.2, "bone")
    # Épaules : amas de crânes.
    for s in (-1, 1):
        c = T((s * 11.6, 17.0, 0))
        m.egg(c, (6.2, 5.2, 5.8), "old", body @ rot((0, 0, 1), -s * 20), 0.8)
        skull(m, c + body @ v(s * 2.6, 2.6, 3.0), body @ rot((0, 1, 0), s * 30) @ rot((1, 0, 0), -8), 1.12, 0.4)
        skull(m, c + body @ v(s * 3.4, 2.4, -3.0), body @ rot((0, 1, 0), s * 128) @ rot((0, 0, 1), s * 12), 0.98, 0.3)
        for d, l in ((v(s * 1.0, 0.7, 0.1), 7.5), (v(s * 0.3, 1.0, -0.4), 8.5)):
            m.cone(c + body @ unit(d) * 3.6, c + body @ unit(d) * (4.0 + l), 1.5, 0.2, "bone")
    # Bras : fémurs liés ; poings en massue de crânes et d'épiphyses.
    for s, hd in ((1, rh), (-1, lh)):
        hd = np.asarray(hd, float)
        sh = T((s * 12.4, 15.0, 1.0))
        el, h2 = limb(m, sh, hd, 11.5, 11.5, (3.0, 2.6, 3.0), "deep", v(s * 1.0, 0.1, -0.9))
        for a, b, r0 in ((sh, el, 2.9), (el, h2, 3.1)):
            d = unit(b - a)
            u1 = unit(np.cross(d, v(0.2, 0.1, 1)))
            u2 = np.cross(d, u1)
            for k in range(5):
                an = np.radians(k * 72 + 20)
                off = (u1 * np.cos(an) + u2 * np.sin(an)) * r0
                m.cone(a + off * 0.85, b + off, 1.35, 1.5, "bone" if k % 2 else "old")
            m.torus(a + (b - a) * 0.55, r0 + 1.1, 0.95, "cord", np.stack([u1, d, np.cross(u1, d)], axis=1))
        m.ball(el, 3.7, "bone")
        d = unit(h2 - el)
        m.egg(h2 + d * 1.6, (5.4, 5.0, 5.4), "old")
        u1 = unit(np.cross(d, v(0, 0.1, 1)))
        u2 = np.cross(d, u1)
        for k in range(7):
            an = np.radians(k * 51.4)
            off = (u1 * np.cos(an) + u2 * np.sin(an))
            m.ball(h2 + d * (2.6 + 1.6 * (k % 2)) + off * 4.4, 2.3, "bone" if k % 2 else "old")
        for k in range(3):
            an = np.radians(k * 120 + 30)
            q = h2 + d * 5.0 + (u1 * np.cos(an) + u2 * np.sin(an)) * 2.4
            m.cone(q, q + d * 4.6 + (u1 * np.cos(an) + u2 * np.sin(an)) * 1.4, 1.5, 0.2, "bone")
    # Tête : grand crâne de bélier en avant des épaules, cornes enroulées de chaque côté.
    hr = rot((0, 1, 0), turn * 0.6) @ rot((1, 0, 0), 10 + head)
    hc = T((0, 22.5, 0)) + v(0, 0, 8.0)
    k = 1.32

    def Q(*p):
        return hc + hr @ (v(*p) * k)
    m.cone(T((0, 17.0, 0)), hc, 4.2, 3.6, "deep")
    m.egg(Q(0, 1.0, -0.4), v(4.6, 4.2, 4.6) * k, "skull", hr, 0.8)
    m.cone(Q(0, 0.0, 2.4), Q(0, -4.4, 6.2), 3.0 * k, 1.8 * k, "skull", 1.0)
    m.box(Q(0, -5.4 - jaw * 2.0, 3.4 - jaw), v(1.7, 0.9, 3.2) * k, "old", hr @ rot((1, 0, 0), 38 + jaw * 20), rd=0.7)
    for s in (-1, 1):
        m.egg(Q(s * 2.7, 0.5, 3.4), v(1.7, 1.7, 1.7) * k, "void", hr)
        m.ball(Q(s * 2.7, 0.4, 4.6), 1.6, "eye")
        m.egg(Q(s * 0.9, -4.4, 7.2), v(0.6, 0.9, 0.8) * k, "void", hr)
        prev = Q(s * 3.2, 3.4, -0.4)
        for i in range(1, 10):
            a = np.radians(70 - i * 40)
            rr = 5.0 - 0.32 * i
            q = Q(s * (5.4 + 0.62 * i), 0.2 + rr * np.sin(a), -0.6 - rr * np.cos(a))
            m.cone(prev, q, (2.5 - 0.22 * (i - 1)) * 1.15, (2.5 - 0.22 * i) * 1.15, "horn")
            prev = q
    return m


def poses():
    out = [dict()]
    for i in range(6):
        a = i / 6 * np.pi * 2
        s = np.sin(a)
        out.append(dict(stride=s, bob=1.4 * abs(np.cos(a)) - 0.6, side=3.5 * s, rh=(16.5, 7.4 + 2.0 * max(0.0, s), 5.0 + 6.5 * s), lh=(-16.5, 7.4 + 2.0 * max(0.0, -s), 5.0 - 6.5 * s), lean=17, turn=6 * s))
    out += [dict(rh=(10.5, 42.0, -1.0), lh=(-10.5, 42.0, -1.0), lean=-10, head=-16, jaw=1.0, heart=2.0, bob=0.8),
            dict(rh=(6.4, 9.4, 16.5), lh=(-6.4, 9.4, 16.5), lean=34, head=-12, jaw=0.7, heart=1.6, crouch=3.0, stride=0.3),
            dict(rh=(9.4, 8.6, 14.0), lh=(-9.4, 8.6, 14.0), lean=28, head=-4, jaw=0.3, crouch=1.8)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", 22.5), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
CELLS = [list(range(10))] * 8
