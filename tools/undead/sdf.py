"""Petit moteur de rendu « volume -> pixel art » des morts-vivants du Nécromancien.
Un modèle est une liste de formes (distance signée) ; on le photographie en lancer de rayons, puis chaque pixel
prend un ton de la palette de sa matière : l'animation reste juste sous tous les angles, sans redessiner d'image."""
import numpy as np

SS = 3  # échantillons par côté de pixel


def v(*a):
    return np.array(a, dtype=np.float64)


def unit(a):
    a = np.asarray(a, dtype=np.float64)
    return a / max(1e-9, np.linalg.norm(a))


def rot(axis, deg):
    a = np.radians(deg)
    x, y, z = unit(axis)
    c, s = np.cos(a), np.sin(a)
    return np.array([[c + x * x * (1 - c), x * y * (1 - c) - z * s, x * z * (1 - c) + y * s],
                     [y * x * (1 - c) + z * s, c + y * y * (1 - c), y * z * (1 - c) - x * s],
                     [z * x * (1 - c) - y * s, z * y * (1 - c) + x * s, c + z * z * (1 - c)]])


def frame(d, up=(0, 1, 0)):
    """Base orthonormée dont l'axe y suit d."""
    y = unit(d)
    x = np.cross(y, np.asarray(up, float))
    if np.linalg.norm(x) < 1e-3:
        x = np.cross(y, v(0, 0, 1))
    x = unit(x)
    return np.stack([x, y, np.cross(x, y)], axis=1)


class Model:
    """Formes : (distance, matière, lissage). Les formes lissées d'un même groupe fondent entre elles."""

    def __init__(self):
        self.parts = []

    def add(self, fn, mat, k=0.0, c=None, r=0.0):
        """c, r : sphère englobante ; seuls les rayons qui la croisent calculent la forme."""
        self.parts.append((fn, mat, k, None if c is None else np.asarray(c, float), r + k + 0.6))

    def ball(self, c, r, mat, k=0.0):
        c = np.asarray(c, float)
        self.add(lambda p: np.linalg.norm(p - c, axis=1) - r, mat, k, c, r)

    def cone(self, a, b, ra, rb, mat, k=0.0):
        """Capsule de rayon variable, de a (ra) à b (rb)."""
        a, b = np.asarray(a, float), np.asarray(b, float)
        ab = b - a
        l2 = max(1e-9, ab @ ab)

        def f(p):
            t = np.clip(((p - a) @ ab) / l2, 0, 1)
            return np.linalg.norm(p - a - t[:, None] * ab, axis=1) - (ra + (rb - ra) * t)
        self.add(f, mat, k, (a + b) * 0.5, np.sqrt(l2) * 0.5 + max(ra, rb))

    def egg(self, c, r, mat, m=None, k=0.0):
        c, r = np.asarray(c, float), np.asarray(r, float)

        def f(p):
            q = p - c
            if m is not None:
                q = q @ m
            k0 = np.linalg.norm(q / r, axis=1)
            k1 = np.linalg.norm(q / (r * r), axis=1)
            return k0 * (k0 - 1.0) / np.maximum(k1, 1e-9)
        self.add(f, mat, k, c, r.max())

    def box(self, c, h, mat, m=None, rd=0.4, k=0.0, taper=0.0, cut=None):
        """Boîte arrondie de demi-tailles h ; taper : rétrécissement vers le haut ; cut : découpe (q -> distance)."""
        c, h = np.asarray(c, float), np.asarray(h, float)

        def f(p):
            q = p - c
            if m is not None:
                q = q @ m
            s = 1.0
            if taper:
                s = np.clip(1.0 - taper * (q[:, 1] / h[1] + 1.0) * 0.5, 0.05, 2.0)
                q = q.copy()
                q[:, 0] /= s
            d = np.abs(q) - h + rd
            o = np.linalg.norm(np.maximum(d, 0), axis=1) + np.minimum(d.max(axis=1), 0) - rd
            if taper:
                o = o * np.minimum(s, 1.0)
            if cut is not None:
                o = np.maximum(o, cut(q))
            return o * 0.8 if taper or cut is not None else o
        self.add(f, mat, k, c, np.linalg.norm(h * v(1.0 + max(0.0, -taper), 1, 1)))

    def torus(self, c, r, w, mat, m=None, k=0.0):
        c = np.asarray(c, float)

        def f(p):
            q = p - c
            if m is not None:
                q = q @ m
            return np.hypot(np.hypot(q[:, 0], q[:, 2]) - r, q[:, 1]) - w
        self.add(f, mat, k, c, r + w)

    def dist(self, p, near=None):
        """Distance et forme la plus proche ; near : par forme, les points concernés (tous par défaut)."""
        best = np.full(len(p), 1e3)
        mat = np.zeros(len(p), dtype=np.int32)
        for i, (fn, _, k, c, r) in enumerate(self.parts):
            if near is not None:
                s = np.nonzero(near[i])[0]
            elif c is not None:
                s = np.nonzero(np.linalg.norm(p - c, axis=1) - r < best)[0]
            else:
                s = np.arange(len(p))
            if len(s) == 0:
                continue
            d = fn(p[s])
            b = best[s]
            mat[s] = np.where(d < b, i, mat[s])
            if k > 0.0:
                h = np.clip(0.5 + 0.5 * (b - d) / k, 0, 1)
                best[s] = b * (1 - h) + d * h - k * h * (1 - h)
            else:
                best[s] = np.minimum(b, d)
        return best, mat


def render(model, mats, w, h, base=3, yaw=0.0, tilt=16.0, light=(-0.55, 0.75, 0.6), far=120.0, eps=0.05, rim=0.35):
    """Image RGBA (h, w) : pieds à « base » pixels du bas, axe du corps au milieu."""
    r = rot((1, 0, 0), tilt) @ rot((0, 1, 0), yaw)  # monde -> caméra
    inv = r.T
    n = w * h * SS * SS
    ys, xs = np.mgrid[0:h * SS, 0:w * SS]
    sx = (xs.ravel() + 0.5) / SS - w * 0.5
    sy = h - base - (ys.ravel() + 0.5) / SS
    o = np.stack([sx, sy, np.full(n, far)], axis=1) @ inv.T
    d = v(0, 0, -1) @ inv.T
    t = np.zeros(n)
    cross = np.ones((len(model.parts), n), bool)
    for i, (_, _, _, c, rr) in enumerate(model.parts):
        if c is not None:
            q = r @ c
            cross[i] = (sx - q[0]) ** 2 + (sy - q[1]) ** 2 < rr * rr
    live = np.nonzero(cross.any(axis=0))[0]
    hit = np.zeros(n, dtype=bool)
    part = np.zeros(n, dtype=np.int32)
    for _ in range(150):
        if len(live) == 0:
            break
        q = o[live] + t[live][:, None] * d
        dist, m = model.dist(q, cross[:, live])
        got = dist < eps
        hit[live[got]] = True
        part[live[got]] = m[got]
        t[live] += np.maximum(dist, eps * 0.6)
        live = live[~got & (t[live] < far * 2)]
    idx = np.nonzero(hit)[0]
    pts = o[idx] + t[idx][:, None] * d
    e = 0.35
    g = np.zeros((len(idx), 3))
    for a in range(3):
        off = np.zeros(3)
        off[a] = e
        g[:, a] = model.dist(pts + off)[0] - model.dist(pts - off)[0]
    g /= np.maximum(1e-9, np.linalg.norm(g, axis=1))[:, None]
    cam = g @ r.T
    lt = unit(light)
    # Ombre portée douce et creux.
    lw = lt @ inv.T
    sh = np.ones(len(idx))
    for s in (1.5, 3.5, 7.0, 12.0, 20.0):
        dd = model.dist(pts + g * 0.6 + lw * s)[0]
        sh = np.minimum(sh, np.clip(0.35 + dd / (s * 0.35), 0.0, 1.0))
    ao = np.clip(model.dist(pts + g * 2.5)[0] / 2.5, 0, 1)
    dif = np.clip(cam @ lt, 0, 1)
    back = np.clip(cam @ unit((0.9, 0.15, -0.45)), 0, 1) ** 1.6
    lum = 0.16 + 0.74 * dif * sh + 0.18 * ao * np.clip(0.5 + 0.5 * cam[:, 1], 0, 1)
    col = np.zeros((n, 4))
    depth = np.full(n, 1e6)
    depth[idx] = t[idx]
    names = [q[1] for q in model.parts]
    for i, name in enumerate(names):
        sel = part[idx] == i
        if not sel.any():
            continue
        mt = mats[name]
        lu = lum[sel].copy()
        if "tex" in mt:
            lu = lu + mt["tex"](pts[sel])
        ramp = mt["ramp"]
        if mt.get("glow"):
            k = np.clip((0.35 + 0.65 * cam[sel][:, 2]) * len(ramp), 0, len(ramp) - 1).astype(int)
        else:
            k = np.clip(lu * len(ramp), 0, len(ramp) - 1).astype(int)
        c = ramp[k]
        r_ = rim * mt.get("rim", 1.0)
        if r_ > 0 and not mt.get("glow"):
            lit = back[sel] * sh[sel] > 0.42
            c = np.where(lit[:, None], c * (1 - r_) + mt.get("rimc", RIM) * r_, c)
        col[idx[sel], :3] = c
        col[idx[sel], 3] = 1
    return _pixels(col, depth, part, hit, w, h, mats, names)


def hexa(s):
    return np.array([int(s[i:i + 2], 16) for i in (0, 2, 4)], float) / 255.0


def ramp(*s):
    return np.array([hexa(a) for a in s])


RIM = hexa("a080ff")


def _pixels(col, depth, part, hit, w, h, mats, names):
    """Un pixel = la couleur la plus fréquente de ses échantillons ; contour sombre, arêtes marquées."""
    c = col.reshape(h, SS, w, SS, 4).transpose(0, 2, 1, 3, 4).reshape(h, w, SS * SS, 4)
    dp = depth.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    out = np.zeros((h, w, 4))
    zz = np.full((h, w), 1e6)
    glow = np.zeros((h, w), bool)
    gl = np.array([bool(mats[n_].get("glow")) for n_ in names])
    pp = part.reshape(h, SS, w, SS).transpose(0, 2, 1, 3).reshape(h, w, SS * SS)
    for y in range(h):
        for x in range(w):
            on = c[y, x, :, 3] > 0
            if on.sum() * 2 < SS * SS:
                continue
            key = np.round(c[y, x, on, :3] * 63).astype(int)
            u, inv, cnt = np.unique(key, axis=0, return_inverse=True, return_counts=True)
            inv = inv.ravel()
            j = np.argmax(cnt)
            out[y, x, :3] = c[y, x, on, :3][inv == j][0]
            out[y, x, 3] = 1
            zz[y, x] = np.median(dp[y, x, on])
            glow[y, x] = gl[pp[y, x, on][inv == j][0]]
    a = out[..., 3] > 0
    # Arêtes : le pixel nettement plus loin que son voisin s'assombrit.
    edge = np.zeros((h, w), bool)
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        n = np.roll(zz, (dy, dx), (0, 1))
        edge |= a & (n < 1e5) & (zz - n > 3.2)
    out[edge & ~glow, :3] *= 0.45
    # Contour extérieur.
    ring = np.zeros((h, w), bool)
    for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
        ring |= np.roll(a, (dy, dx), (0, 1))
    ring &= ~a
    ring[0, :] = ring[-1, :] = False
    out[ring] = (*hexa("08060e"), 1)
    return out


def limb(m, a, b, l1, l2, r, mat, bend, k=0.0, joint=None):
    """Membre à deux segments de a (épaule) à b (main) ; « bend » indique de quel côté plie l'articulation."""
    a, b = np.asarray(a, float), np.asarray(b, float)
    d = b - a
    dist = min(np.linalg.norm(d), (l1 + l2) * 0.995)
    u = unit(d)
    x = (l1 * l1 - l2 * l2 + dist * dist) / (2 * dist)
    hh = np.sqrt(max(0.0, l1 * l1 - x * x))
    side = np.asarray(bend, float) - (np.asarray(bend, float) @ u) * u
    e = a + u * x + unit(side) * hh
    b2 = a + u * dist
    m.cone(a, e, r[0], r[1], mat, k)
    m.cone(e, b2, r[1], r[2], mat, k)
    if joint:
        m.ball(e, r[1] * 1.25, joint, 0.0)
    return e, b2


def save_sheet(frames, path):
    from PIL import Image
    h, w = frames[0].shape[:2]
    o = np.zeros((h, w * len(frames), 4))
    for i, f in enumerate(frames):
        o[:, i * w:(i + 1) * w] = f
    Image.fromarray((np.clip(o, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA").save(path, optimize=True)
