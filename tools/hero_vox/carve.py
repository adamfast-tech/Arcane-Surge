"""Volume du héros sculpté d'après la planche du joueur (docs/design/54) : enveloppe visuelle (chaque cube doit tomber
dans la silhouette des 8 vues) puis couleurs projetées depuis la vue qui regarde le mieux chaque face visible.

    python3 tools/hero_vox/carve.py [dossier_apercus]
"""
import math, os, sys, json
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..', '..')
DIR = os.path.join(ROOT, 'assets', 'hero', 'encapuchonne')
H = 64
FILL = (27, 21, 33)  # étoffe sombre de la cape, pour une face qu'aucune vue proche ne montre
MISS = int(os.environ.get('MISS', '0'))
DIL = int(os.environ.get('DIL', '1'))
CARVE = [int(c) for c in os.environ.get('CARVE', '0,1,2,3,4,5,6,7').split(',')]  # vues qui sculptent
R = 22  # demi-largeur et demi-profondeur de la grille


def load_views():
    """8 vues (k8 = 0..7, tous les 45°, 0 de face, le héros tourne vers la gauche de l'écran), miroirs pour 5 à 7."""
    base = [Image.open(os.path.join(DIR, 'vue_%d.png' % k)).convert('RGBA') for k in range(5)]
    views = base + [base[3].transpose(Image.FLIP_LEFT_RIGHT), base[2].transpose(Image.FLIP_LEFT_RIGHT),
                    base[1].transpose(Image.FLIP_LEFT_RIGHT)]
    out = []
    for k, im in enumerate(views):
        # pieds sur la rangée 63 : la vue a 64 (ou 63) rangées, alignée en bas
        pad = Image.new('RGBA', (im.width, H), (0, 0, 0, 0))
        pad.alpha_composite(im, (0, H - im.height))
        px = pad.load()
        # Oreilles (peau claire au-dessus du cou) : retirées de la silhouette, modélisées à part (ears()).
        ear = set()
        for y in range(0, 26):
            for x in range(pad.width):
                c = px[x, y]
                if c[3] > 128 and c[0] > 175 and c[1] > 140 and c[0] > c[2] + 25:
                    ear.add((x, y))
        # grandir d'un pixel vers la peau plus sombre de l'oreille (ombre)
        grow = set()
        for (x, y) in ear:
            for dx in (-1, 0, 1):
                for dy in (-1, 0, 1):
                    q = (x + dx, y + dy)
                    if 0 <= q[0] < pad.width and q[1] < 26 and q not in ear:
                        c = px[q]
                        if c[3] > 128 and c[0] > 110 and c[0] > c[2] + 20:
                            grow.add(q)
        ear |= grow
        ear_col = {q: px[q][:3] for q in ear}
        for q in ear:
            px[q] = (0, 0, 0, 0)
        # axe du corps : milieu des bottes (5 dernières rangées)
        xs = [x for y in range(H - 6, H - 1) for x in range(pad.width) if px[x, y][3] > 128]
        axis = (min(xs) + max(xs) + 1) / 2.0
        out.append({'img': pad, 'px': px, 'w': pad.width, 'axis': axis, 'yaw': math.pi + k * math.pi / 4, 'ear': ear_col})
    return out


def proj(v, x, y, z):
    """Pixel (u, row) de la vue v pour le centre du cube (x, y, z) ; y = 0 aux pieds."""
    yaw = v['yaw']
    u = (x + 0.5) * math.cos(yaw) + (z + 0.5) * (-math.sin(yaw)) + v['axis']
    return int(math.floor(u)), H - 1 - y


def inside(v, u, r, dil):
    if r < 0 or r >= H:
        return False
    for du in range(-dil, dil + 1):
        uu = u + du
        if 0 <= uu < v['w'] and v['px'][uu, r][3] > 128:
            return True
    return False


def carve(views, miss=1, dil=1):
    """Un cube reste s'il tombe dans la silhouette de toutes les vues sauf `miss` (les vues de la planche ne
    concordent pas au pixel près : une vue en désaccord ne rogne pas une oreille ou un pan de cape)."""
    vox = set()
    for y in range(H):
        for x in range(-R, R):
            for z in range(-R, R):
                bad = 0
                for k, v in enumerate(views):
                    if k not in CARVE:
                        continue
                    u, r = proj(v, x, y, z)
                    if not inside(v, u, r, dil):
                        bad += 1
                        if bad > miss:
                            break
                if bad <= miss:
                    vox.add((x, y, z))
    return vox


def segments(v, r):
    """Segments opaques [a, b] (colonnes) de la rangée r de la vue v."""
    out, a = [], None
    for u in range(v['w'] + 1):
        on = u < v['w'] and v['px'][u, r][3] > 128
        if on and a is None:
            a = u
        elif not on and a is not None:
            out.append((a, u - 1))
            a = None
    return out


def carve_ellipse(views):
    """Chaque tranche horizontale : une ellipse par segment de la vue de face, calée en largeur sur ce segment et en
    profondeur sur le profil (étendue et centre). Puis on retire ce qui sort des silhouettes de face, de profil et de
    dos (et, avec une marge, des trois quarts)."""
    front, prof = views[0], views[2]
    vox = set()
    for y in range(H):
        r = H - 1 - y
        ps = segments(prof, r)
        if not ps:
            continue
        # profil (yaw 3π/2) : u = z + 0.5 + axe
        za = ps[0][0] - prof['axis'] - 0.5
        zb = ps[-1][1] - prof['axis'] - 0.5
        for (a, b) in segments(front, r):
            # face (yaw π) : u = -(x + 0.5) + axe
            xa = front['axis'] - b - 0.5
            xb = front['axis'] - a - 0.5
            cx, rx = (xa + xb) / 2, (xb - xa) / 2 + 0.6
            cz, rz = (za + zb) / 2, (zb - za) / 2 + 0.6
            for x in range(int(math.floor(xa)) - 1, int(math.ceil(xb)) + 2):
                for z in range(int(math.floor(za)) - 1, int(math.ceil(zb)) + 2):
                    if ((x - cx) / rx) ** 2 + ((z - cz) / rz) ** 2 <= 1.0:
                        vox.add((x, y, z))
    keep = set()
    for (x, y, z) in vox:
        ok = True
        for k, v in enumerate(views):
            u, rr = proj(v, x, y, z)
            if not inside(v, u, rr, 0 if k % 2 == 0 else 2):
                ok = False
                break
        if ok:
            keep.add((x, y, z))
    return keep


def ears(views, vox):
    """Les deux oreilles en volume : chaque cube d'oreille tombe dans l'oreille de la vue de face (côté) et dans celle
    du profil du même côté ; couleur prise à la face (puis au profil). Collées à la tête."""
    out = {}
    front, side_l, side_r = views[0], views[2], views[6]
    for side, prof in ((-1, side_l), (1, side_r)):
        # côté écran de face : main droite du héros à gauche de l'écran (x > 0 -> u plus petit à yaw PI)
        for y in range(H - 40, H):
            for x in range(-R, R):
                if x * side <= 0:
                    continue
                for z in range(-R, R):
                    uf, r = proj(front, x, y, z)
                    if (uf, r) not in front['ear']:
                        continue
                    up, rp = proj(prof, x, y, z)
                    if (up, rp) not in prof['ear']:
                        continue
                    out[(x, y, z)] = {0: front['ear'][(uf, r)], 2 if side < 0 else 6: prof['ear'][(up, rp)]}
    return out


def depth_maps(views, vox):
    """Pour chaque vue : profondeur la plus proche par pixel (fwd = de la caméra vers la scène)."""
    maps = []
    for v in views:
        yaw = v['yaw']
        fx, fz = -math.sin(yaw), -math.cos(yaw)
        d = {}
        for (x, y, z) in vox:
            u, r = proj(v, x, y, z)
            dep = (x + 0.5) * fx + (z + 0.5) * fz
            if (u, r) not in d or dep < d[(u, r)]:
                d[(u, r)] = dep
        maps.append(d)
    return maps


def front_only(c):
    """Couleurs propres à l'avant : peau du visage, regard violet lumineux, or de la boucle et du fermoir."""
    r, g, b = c[0], c[1], c[2]
    skin = r > 120 and r > b + 15 and g > 90 and abs(r - g) < 60
    gold = r > 150 and g > 100 and b < 110
    glow = b > 180 and r > 120 and g < r
    return skin or gold or glow


def normal(vox, x, y, z, rad=2):
    """Normale lissée : du plein vers le vide, sur le voisinage (rayon rad)."""
    nx = ny = nz = 0.0
    for dx in range(-rad, rad + 1):
        for dy in range(-rad, rad + 1):
            for dz in range(-rad, rad + 1):
                if (x + dx, y + dy, z + dz) not in vox:
                    nx += dx
                    ny += dy
                    nz += dz
    ln = math.sqrt(nx * nx + ny * ny + nz * nz) or 1.0
    return nx / ln, ny / ln, nz / ln


def colorize(views, vox, maps):
    """Pour chaque cube de surface : sa normale et sa couleur dans chaque vue qui le voit bien en face (pas de couleur
    prise en rasant : le profil du visage ne se colle pas sur le flanc de la capuche)."""
    col = {}
    dirs = ((1, 0, 0), (-1, 0, 0), (0, 0, 1), (0, 0, -1), (0, 1, 0), (0, -1, 0))
    for (x, y, z) in vox:
        if all((x + dx, y + dy, z + dz) in vox for dx, dy, dz in dirs):
            continue
        n = normal(vox, x, y, z)
        cs = {}
        best, ba = None, -9.0
        for k, v in enumerate(views):
            yaw = v['yaw']
            fx, fz = -math.sin(yaw), -math.cos(yaw)
            u, r = proj(v, x, y, z)
            dep = (x + 0.5) * fx + (z + 0.5) * fz
            if dep > maps[k].get((u, r), 1e9) + 1.01:
                continue
            c = v['px'][u, r] if 0 <= u < v['w'] else (0, 0, 0, 0)
            if c[3] < 128:
                continue
            hl = math.hypot(n[0], n[2])
            align = -(n[0] * fx + n[2] * fz) / hl if hl > 0.2 else 1.0  # dessus / dessous : toutes les vues
            if n[2] > 0.15 and front_only(c):
                continue  # visage, regard, boucle, fermoir : seulement sur l'avant du corps
            if align >= 0.45:
                cs[k] = c[:3]
            if align > ba:
                ba, best = align, (k, c[:3])
        if not cs and best is not None:
            cs[best[0]] = best[1]
        col[(x, y, z)] = cs
    return col


EARS = set()  # cubes des oreilles (toujours visibles, même de dos)


def pick(cs, yaw, ear=False):
    """Couleur vue sous l'angle yaw : celle de la vue de la planche la plus proche qui voit ce cube. Au-delà de 100°
    de la face, le visage, le regard et l'or ne s'affichent plus (le bord de la capuche les cache) : étoffe sombre."""
    if not cs:
        return None
    a = (yaw - math.pi) % (2 * math.pi)
    off = abs((a + math.pi) % (2 * math.pi) - math.pi)
    best, bd = None, 99.0
    for k, c in cs.items():
        d = abs((a - k * math.pi / 4 + math.pi) % (2 * math.pi) - math.pi)
        if d < bd:
            bd, best = d, c
    if not ear and off > math.radians(100) and front_only(best):
        return FILL
    return best


def render(col, yaw, w=72, h=88):
    img = Image.new('RGBA', (w, h), (0, 0, 0, 0))
    px = img.load()
    zb = {}
    fx, fz = -math.sin(yaw), -math.cos(yaw)
    rx, rz = math.cos(yaw), -math.sin(yaw)
    base = h - 3
    for (x, y, z), cs in col.items():
        c = pick(cs, yaw, (x, y, z) in EARS)
        if c is None:
            c = FILL
        u = int(math.floor((x + 0.5) * rx + (z + 0.5) * rz + w / 2))
        r = base - y
        dep = (x + 0.5) * fx + (z + 0.5) * fz
        if 0 <= u < w and 0 <= r < h and dep < zb.get((u, r), 1e9):
            zb[(u, r)] = dep
            px[u, r] = c[:3] + (255,)
    # contour d'un pixel
    edge = []
    for r in range(h):
        for u in range(w):
            if px[u, r][3] == 0 and any(0 <= u + du < w and 0 <= r + dr < h and px[u + du, r + dr][3] > 0
                                        for du, dr in ((1, 0), (-1, 0), (0, 1), (0, -1))):
                edge.append((u, r))
    for e in edge:
        px[e] = (9, 3, 15, 255)
    return img


def export(col):
    """assets/hero/encapuchonne/volume.json : palette, et par cube de surface [x, y, z, oreille, vue, couleur, …]."""
    pal, idx = [], {}
    cubes = []
    for (x, y, z), cs in sorted(col.items()):
        row = [x, y, z, 1 if (x, y, z) in EARS else 0]
        for k, c in sorted(cs.items()):
            if c not in idx:
                idx[c] = len(pal)
                pal.append('%02x%02x%02x' % c)
            row += [k, idx[c]]
        cubes.append(row)
    data = {'about': 'Héros sculpté d\'après la planche (tools/hero_vox/carve.py, docs/design/54). Repère : x à droite du '
                     'héros, y vers le haut (0 aux pieds), z vers son dos ; vues tous les 45°, 0 de face.',
            'h': H, 'fill': '%02x%02x%02x' % FILL, 'palette': pal, 'cubes': cubes}
    with open(os.path.join(DIR, 'volume.json'), 'w') as fh:
        json.dump(data, fh, separators=(',', ':'))


def main():
    prev = sys.argv[1] if len(sys.argv) > 1 else None
    views = load_views()
    vox = carve_ellipse(views) if os.environ.get('MODE', 'ellipse') == 'ellipse' else carve(views, MISS, DIL)
    maps = depth_maps(views, vox)
    col = colorize(views, vox, maps)
    ev = ears(views, vox)
    for p, cs in ev.items():
        col[p] = cs
        EARS.add(p)
    print('oreilles', len(ev))
    export(col)
    print('cubes', len(vox), 'surface', len(col), 'sans couleur', sum(1 for c in col.values() if not c))
    if prev:
        frames = []
        for i in range(48):
            im = render(col, math.pi + i * 2 * math.pi / 48)
            bg = Image.new('RGB', im.size, (27, 24, 48))
            bg.paste(im, (0, 0), im)
            frames.append(bg.resize((im.width * 4, im.height * 4), Image.NEAREST))
        frames[0].save(os.path.join(prev, 'vox_rotation.gif'), save_all=True, append_images=frames[1:], duration=90, loop=0)
        strip = Image.new('RGB', (16 * 72 * 3, 88 * 3 * 2), (27, 24, 48))
        for i in range(16):
            im = render(col, math.pi + i * 2 * math.pi / 16)
            bg = Image.new('RGB', im.size, (27, 24, 48))
            bg.paste(im, (0, 0), im)
            strip.paste(bg.resize((72 * 3, 88 * 3), Image.NEAREST), (i * 72 * 3, 0))
            if i % 2 == 0:
                v = views[i // 2]['img']
                pad = Image.new('RGB', (72, 88), (27, 24, 48))
                pad.paste(v, ((72 - v.width) // 2, 88 - 3 - 63), v)
                strip.paste(pad.resize((72 * 3, 88 * 3), Image.NEAREST), (i * 72 * 3, 88 * 3))
        strip.save(os.path.join(prev, 'vox_vs_ref.png'))


if __name__ == '__main__':
    main()
