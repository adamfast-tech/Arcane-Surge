"""Abomination : masse de chair recousue dont la tête n'est qu'une gueule ; le couvercle bascule, la langue jaillit."""
import numpy as np
from sdf import Model, v, unit, rot, render, ramp, limb

W, H, BASE, TILT = 124, 104, 6, 22
YAW = 24.0


def _veins(p):
    a = np.sin(p[:, 0] * 0.55 + 1.7 * np.sin(p[:, 1] * 0.33) + p[:, 2] * 0.3) + 0.5 * np.sin(p[:, 1] * 0.8 - p[:, 0] * 0.3)
    return np.where(np.abs(a) < 0.13, -0.2, 0.0) + 0.05 * np.sin(p[:, 0] * 1.3) * np.sin(p[:, 1] * 1.1)


PINK = ramp("ff6a90")[0]
MATS = {
    "flesh": {"ramp": ramp("1c0816", "3e1228", "6a2840", "94485a", "c07a82", "ecb8ac"), "tex": _veins, "rimc": PINK, "rim": 0.4},
    "pale": {"ramp": ramp("241c28", "4a3c48", "7a686e", "aa9890", "dcd0ba"), "tex": _veins, "rimc": PINK, "rim": 0.4},
    "gum": {"ramp": ramp("4a0818", "8a1430", "c8324e", "f07088"), "rim": 0.2},
    "void": {"ramp": ramp("120208", "2a0612"), "rim": 0.0},
    "tooth": {"ramp": ramp("6a5a48", "b0a07c", "ece2bc", "ffffee"), "rim": 0.0},
    "iron": {"ramp": ramp("14141c", "2c2e3c", "545a70", "9098b0", "d8def0"), "rim": 0.4},
    "thread": {"ramp": ramp("0c0608", "1c1014"), "rim": 0.0},
    "eye": {"ramp": ramp("e0a010", "ffe040", "fff8b0"), "glow": True},
    "tongue": {"ramp": ramp("a01848", "e0407a", "ff8cae"), "rim": 0.2},
}


def model(gape=0.12, stride=0.0, bob=0.0, squash=0.0, arms=0.0, lick=0.0, bulge=0.0, lean=0.0, sway=0.0, yaw=YAW):
    """gape : gueule ouverte de 0 à 1 ; bulge : gorge gonflée par la proie ; lick : langue sortie."""
    m = Model()
    sq = 1.0 - squash
    c = v(sway * 1.5, 23.0 * sq + bob, 0)
    body = rot((1, 0, 0), lean) @ rot((0, 0, 1), sway * 3)

    def T(p):
        return c + body @ (np.asarray(p, float) * v(1.0 + squash * 0.5, sq, 1.0 + squash * 0.5))
    # Jambes courtes et dépareillées.
    for s, z in ((-1, stride), (1, -stride)):
        up = max(0.0, z if s < 0 else z) * 0
        f = v(s * 10.0, 3.2 + max(0.0, -z) * 2.4 * 0 + up, z * 5.0)
        m.cone(c + v(s * 8.0, -9.0, 0), f + v(0, 2, 0), 6.6, 5.0, "flesh" if s < 0 else "pale", 1.6)
        m.egg(f + v(0, -0.4, 1.6), (5.6, 3.2, 6.8), "flesh" if s < 0 else "pale", k=1.0)
        for i in (-1, 0, 1):
            m.cone(f + v(i * 2.9, -1.4, 6.4), f + v(i * 3.3, -2.0, 9.6), 1.2, 0.3, "tooth")
    # Panse, poitrail, gorge.
    m.egg(T((0, -3.0, 0.5)), (17.0, 14.5, 14.0), "flesh", body, 2.0)
    m.egg(T((-6.0, 6.5, -1.0)), (12.0, 10.0, 11.0), "pale", body, 2.4)
    m.egg(T((6.5, 7.0, -1.0)), (12.0, 10.0, 11.0), "flesh", body, 2.4)
    if bulge > 0:
        m.egg(T((0, 12.0 - 13.0 * (1 - bulge), 7.0)), (6.5, 6.0, 5.0), "gum", body, 3.0)
    # Coutures : grand Y sur la panse, agrafes d'acier.
    for a, b, n in ((v(0, 3.0, 13.6), v(0, -14.0, 11.6), 7), (v(0, 3.0, 13.6), v(-11.0, 12.5, 7.4), 5), (v(0, 3.0, 13.6), v(11.0, 12.5, 7.4), 5)):
        for i in range(n):
            q = a + (b - a) * (i + 0.5) / n
            out = unit(q * v(0.5, 0.2, 1.0))
            p0 = T(q)
            al = unit(b - a)
            sd = body @ unit(np.cross(al, out))
            m.cone(p0 - body @ al * 1.6, p0 + body @ al * 1.6, 0.8, 0.8, "thread")
            m.cone(p0 - sd * 2.4 + body @ out * 0.7, p0 + sd * 2.4 + body @ out * 0.7, 0.55, 0.55, "iron" if i % 2 else "thread")
    # Yeux perdus dans la chair.
    for q, r in (((-9.6, -4.0, 11.2), 2.2), ((8.2, -7.0, 11.4), 1.7), ((11.6, 4.8, 9.0), 2.0)):
        m.ball(T(q), r + 0.9, "pale")
        o_ = np.array(q) + unit(np.array(q) * v(1, 0.6, 1.4)) * 1.7
        m.ball(T(o_), r, "eye")
        m.ball(T(o_ + v(0.4, 0, r * 0.75)), r * 0.42, "void")
    # Bras : l'un énorme à crochet, l'autre à griffes ; épaule cloutée, chaînes.
    for s in (-1, 1):
        sh = T((s * 15.0, 9.0, 0))
        big = 1.25 if s < 0 else 0.95
        hd = c + body @ v(s * (21.0 + arms * 4.0), -9.0 + arms * 13.0 + stride * s * 2.0, 6.0 + arms * 5.0)
        el, h2 = limb(m, sh, hd, 11.5, 11.5, (6.0 * big, 4.4 * big, 4.8 * big), "flesh" if s < 0 else "pale", (s, 0.1, -0.6), 1.6)
        m.torus(h2 + (el - h2) * 0.25, 5.0 * big, 1.1, "iron", np.stack([unit(np.cross(unit(h2 - el), v(0, 0, 1))), unit(h2 - el), unit(np.cross(unit(np.cross(unit(h2 - el), v(0, 0, 1))), unit(h2 - el)))], axis=1))
        if s < 0:
            e0 = h2 + v(0, -4.0, 1.0)
            pts = [h2, e0, e0 + v(-1.0, -6.0, 1.5), e0 + v(4.0, -9.0, 3.0), e0 + v(8.4, -5.2, 3.4)]
            for i, (r0, r1) in enumerate(((2.0, 1.7), (1.7, 1.6), (1.6, 1.3), (1.3, 0.25))):
                m.cone(pts[i], pts[i + 1], r0, r1, "iron")
        else:
            m.ball(h2, 4.6, "pale", 1.0)
            for i in range(4):
                a = (i - 1.5) * 0.5
                q = h2 + v(np.sin(a) * 5.0, -3.4 * np.cos(a), 1.6)
                m.cone(h2 + v(np.sin(a) * 3.0, -2.0, 1.0), q + v(np.sin(a) * 2.4, -3.4, 1.8), 1.7, 0.35, "tooth" if i % 2 else "iron")
        for a in (-30, 10, 46):
            d = body @ rot((1, 0, 0), a) @ unit(v(s * 0.7, 1, 0))
            m.cone(sh + d * 4.5, sh + d * 11.5, 1.6, 0.2, "iron")
    for s in (-1, 1):
        for i in range(7):
            u = i / 6
            q = T((s * (13.5 - 9.5 * u), 10.5 - 12.0 * u - 3.0 * np.sin(np.pi * u), 9.6 + 5.0 * np.sin(np.pi * min(1.0, u + 0.25))))
            m.torus(q, 1.35, 0.55, "iron", rot((0, 0, 1), 90 * (i % 2)) @ rot((1, 0, 0), 60))
    # Gueule : mâchoire du bas en cuvette, couvercle à charnière derrière, crocs, langue.
    jc = T((0, 16.5, 1.5))

    def bowl(p):
        q = (p - jc) @ body
        e = np.linalg.norm(q / v(14.5, 11.0, 12.5), axis=1)
        d = (e - 1.0) * 10.0
        return np.maximum(np.maximum(d, -(e - 0.78) * 10.0), q[:, 1] - 2.6 - 0.02 * q[:, 0] ** 2) * 0.8
    m.add(bowl, "flesh", 1.2, jc, 15.5)
    m.egg(jc + body @ v(0, -3.0, 0), (11.6, 4.0, 10.0), "void", body)
    m.torus(jc + body @ v(0, 2.8, 0), 12.2, 1.35, "gum", body)
    lid = body @ rot((1, 0, 0), -78.0 * gape)
    hinge = jc + body @ v(0, 3.4, -9.6)

    def cover(p):
        q = (p - hinge) @ lid - v(0, 0, 9.8)
        e = np.linalg.norm(q / v(14.0, 10.5, 12.2), axis=1)
        d = (e - 1.0) * 10.0
        return np.maximum(np.maximum(d, -(e - 0.74) * 10.0), -q[:, 1] - 0.2) * 0.8
    lc = hinge + lid @ v(0, 0, 9.8)
    m.add(cover, "flesh", 0.0, lc, 15.0)
    m.egg(lc + lid @ v(0, 1.2, 0), (11.0, 5.0, 9.4), "gum", lid)
    m.torus(lc + lid @ v(0, 0.2, 0), 11.9, 1.2, "gum", lid)
    for i in range(15):
        a = np.radians(-112 + i * 16.0)
        e = v(np.sin(a) * 12.3, 0, np.cos(a) * 11.4)
        ln = 5.4 if i % 3 == 1 else 3.6
        m.cone(jc + body @ (e * 1.07 + v(0, 1.8, 0)), jc + body @ (e * 1.1 + v(0, 2.8 + ln * 1.25, 0)), 1.6, 0.25, "tooth")
        e2 = v(np.sin(a + 0.14) * 11.8, 0, np.cos(a + 0.14) * 11.0)
        m.cone(lc + lid @ (e2 + v(0, 0.4, 0)), lc + lid @ (e2 * 0.95 + v(0, -ln * 0.86, 0)), 1.3, 0.2, "tooth")
    # Yeux du couvercle : gros à gauche, petits à droite.
    for q, r in ((v(-6.4, 7.4, 7.0), 3.0), (v(4.8, 8.4, 6.4), 2.1), (v(9.4, 5.8, 5.2), 1.5), (v(0.2, 9.8, 4.0), 1.4)):
        m.ball(lc + lid @ q, r + 0.8, "pale")
        o_ = q + unit(q * v(0.8, 0.9, 1.5)) * 1.8
        m.ball(lc + lid @ o_, r, "eye")
        m.ball(lc + lid @ (o_ + v(0.15, -0.1, 0.8) * r), r * 0.42, "void")
    for i in range(5):
        q = lc + lid @ v(-3.0 + i * 1.8, 9.6 - 0.3 * abs(i - 2), -2.0)
        m.cone(q + lid @ v(-0.8, 0.8, -2), q + lid @ v(0.8, 0.8, 2), 0.6, 0.6, "thread")
    if lick > 0:
        r_ = jc + body @ v(0, 1.0, 1.0)
        m.cone(r_, r_ + v(0, 11.0 * lick + 3.0, 0), 4.0, 3.2, "tongue")
    return m


def poses():
    out = []
    for i in range(6):
        a = i / 6 * np.pi * 2
        out.append(dict(stride=np.sin(a), sway=np.sin(a), bob=0.9 * abs(np.cos(a)) - 0.4, gape=0.10 + 0.05 * np.cos(2 * a)))
    out += [dict(gape=0.45, squash=0.10, arms=0.2, lean=4), dict(gape=1.0, squash=-0.06, arms=0.7, lean=-4, lick=1.0), dict(gape=0.92, squash=-0.02, arms=0.55, lean=-2, lick=0.9, sway=0.5),
            dict(gape=0.55, squash=0.03, arms=0.35), dict(gape=0.04, squash=0.12, arms=0.1, sway=-0.7), dict(gape=0.36, squash=0.02, arms=0.3, sway=0.6),
            dict(gape=0.0, squash=0.06, arms=0.0, bulge=1.0, lean=-5), dict(gape=0.0, squash=0.1, bulge=0.45, lean=0)]
    return out


def draw(p):
    return render(model(**p), MATS, W, H, base=BASE, yaw=p.get("yaw", YAW), tilt=TILT)


YAWS = [22.5 + 45.0 * i for i in range(8)]
JAW, EAT, WALK = [0, 6, 7, 8], [9, 10, 11, 12, 13], [1, 2, 3, 4, 5]
CELLS = [JAW, JAW + EAT, JAW, JAW + WALK, JAW + WALK, JAW, JAW + EAT, JAW]
