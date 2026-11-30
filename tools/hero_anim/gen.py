"""Planches d'animation du héros en sprites (docs/design/52) fabriquées à partir des vues de la planche du joueur.

Chaque vue est découpée en tranches (tête, buste, bas) déplacées image par image ; les bras qui bougent sont
redessinés (manche de 2 pixels, gant de 3 × 3, contour d'un pixel) dans les couleurs de la planche, et la zone
qu'ils quittent est rebouchée en étoffe de cape. Sortie : assets/hero/encapuchonne/anim_<nom>.png (rangées =
vues, colonnes = images, cellules CW × CH, pieds sur la dernière rangée) et les ancres dans hero.json.

    python3 tools/hero_anim/gen.py [dossier_apercus]
"""
import json, os, re, sys
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..', '..')
DIR = os.path.join(ROOT, 'assets', 'hero', 'encapuchonne')
CW, CH = 48, 72
TOP = CH - 64  # marge au-dessus de la vue (bras levé, saut)
OUT = (9, 3, 15)
SLEEVE = [(45, 39, 60), (72, 63, 92), (104, 92, 128)]  # ombre, milieu, éclat
GLOVE = [(60, 46, 50), (96, 76, 72), (132, 106, 96)]
CAPE = [(21, 15, 27), (27, 21, 33)]
ANIMS = {'idle': 4, 'walk': 8, 'cast': 7, 'hit': 5, 'victory': 7, 'defeat': 7}

# Vue de face : tranches, bras, bottes (pixels de la vue).
VIEWS = {
    0: {
        'head': 22, 'hip': 45,  # tête : rangées 0..21 ; buste : 22..44 ; bas : 45..63
        'shoulder': [(8, 28), (27, 28)],  # droite, gauche
        'elbow': [(7, 35), (27, 35)],
        'arm_box': [(5, 34, 10, 44), (23, 34, 29, 44)],  # zone rebouchée quand le bras bouge (x0, y0, x1, y1 inclus)
        'boot_box': [(10, 57, 14, 62), (21, 57, 27, 62)],
        'front': [True, True],  # bras devant le corps
    },
}


def lerp(a, b, t):
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def poses(anim, f, base_hands):
    """Pose d'une image : décalages (pixels) et mains (None : bras au repos, sinon position du gant)."""
    R, L = base_hands
    p = {'head': (0, 0), 'torso': (0, 0), 'all': (0, 0), 'hem': 0, 'liftR': 0, 'liftL': 0, 'hands': [None, None], 'kneel': 0}
    if anim == 'idle':
        p['hem'] = [0, 1, 0, -1][f]
        if f == 2:
            p['head'] = (0, 1)
            p['torso'] = (0, 1)
    elif anim == 'walk':
        p['liftL'] = [0, 1, 2, 1, 0, 0, 0, 0][f]
        p['liftR'] = [0, 0, 0, 0, 0, 1, 2, 1][f]
        bob = [0, 1, 0, -1, 0, 1, 0, -1][f]
        p['torso'] = (0, bob)
        p['head'] = (0, bob)
        p['hem'] = [1, 1, 0, -1, -1, -1, 0, 1][f]
        sw = [-1, -1, 0, 1, 1, 1, 0, -1][f]
        p['hands'] = [(R[0] - sw, R[1] - abs(sw)), (L[0] - sw, L[1] - abs(sw))] if sw else [None, None]
    elif anim == 'cast':
        hr = [(6, 32), (8, 27), (11, 22), (11, 21), (11, 22), (9, 30), None][f]
        hl = [None, None, (23, 32), (23, 31), (23, 32), None, None][f]
        p['hands'] = [hr, hl]
        p['head'] = (0, [0, 0, -1, -1, -1, 0, 0][f])
        p['hem'] = [0, 1, 2, 2, 1, 0, 0][f]
    elif anim == 'hit':
        k = [1.0, 0.8, 0.5, 0.2, 0.0][f]
        p['all'] = (int(round(2 * k)), 0)
        p['head'] = (0, -int(round(k)))
        if k >= 0.5:
            p['hands'] = [(int(round(R[0] - 3 * k)), int(round(R[1] - 3 * k))), (int(round(L[0] + 3 * k)), int(round(L[1] - 3 * k)))]
    elif anim == 'victory':
        up = [-1, 2, 4, 5, 1, 0, 0][f]
        p['all'] = (0, -up) if up > 0 else (0, 0)
        if up < 0:
            p['torso'] = (0, 1)
            p['head'] = (0, 1)
        p['liftR'] = p['liftL'] = 1 if up > 0 else 0
        hr = [(7, 33), (8, 24), (9, 4), (9, 3), (9, 4), (9, 5), (9, 5)][f]
        p['hands'] = [hr, (L[0] + 2, L[1] - 1) if f >= 2 else None]
        p['hem'] = [0, -1, -2, -2, 1, 0, 0][f]
    elif anim == 'defeat':
        kn = [0, 2, 5, 7, 8, 8, 8][f]
        p['kneel'] = kn
        p['all'] = ([-1, -1, 0, 0, 0, 0, 0][f], 0)
        p['head'] = (0, [0, 1, 2, 3, 3, 4, 4][f])
        p['torso'] = ([0, 0, 1, 1, 1, 1, 1][f], 0)
        if f >= 2:
            p['hands'] = [(R[0] + 1, 60 - 0), (L[0] - 1, L[1] + kn)]
    return p


def shade_fill(img, box, alpha_src):
    x0, y0, x1, y1 = box
    w, h = img.size
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if not (0 <= x < w and 0 <= y < h) or alpha_src.getpixel((x, y))[3] < 128:
                continue
            # le bord de la silhouette garde son contour
            edge = any(not (0 <= x + dx < w and 0 <= y + dy < h) or alpha_src.getpixel((x + dx, y + dy))[3] < 128
                       for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)))
            img.putpixel((x, y), OUT + (255,) if edge else CAPE[(x + y) % 2] + (255,))


def draw_arm(img, a, b, glove_at):
    """Manche de a à b (2 pixels de large), gant 3 × 3 centré sur glove_at, contour d'un pixel."""
    w, h = img.size
    pts = []
    n = max(1, int(max(abs(b[0] - a[0]), abs(b[1] - a[1]))))
    for i in range(n + 1):
        x, y = lerp(a, b, i / n)
        pts.append((int(round(x)), int(round(y))))
    paint = {}
    for x, y in pts:
        for dx, dy in ((0, 0), (1, 0), (0, 1), (1, 1)):
            paint[(x + dx, y + dy)] = SLEEVE[1]
        paint[(x, y)] = SLEEVE[2] if (x + y) % 3 == 0 else SLEEVE[1]
        paint[(x + 1, y + 1)] = SLEEVE[0]
    gx, gy = glove_at
    for dx in (-1, 0, 1):
        for dy in (-1, 0, 1):
            paint[(gx + dx, gy + dy)] = GLOVE[1] if (dx, dy) != (-1, -1) else GLOVE[2]
    paint[(gx + 1, gy + 1)] = GLOVE[0]
    paint[(gx, gy - 1)] = GLOVE[2]
    ring = set()
    for (x, y) in paint:
        for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            q = (x + dx, y + dy)
            if q not in paint:
                ring.add(q)
    for q in ring:
        if 0 <= q[0] < w and 0 <= q[1] < h and img.getpixel(q)[3] < 128:
            img.putpixel(q, OUT + (255,))
        elif 0 <= q[0] < w and 0 <= q[1] < h:
            img.putpixel(q, OUT + (255,))  # le bras se détache de la cape
    for (x, y), c in paint.items():
        if 0 <= x < w and 0 <= y < h:
            img.putpixel((x, y), c + (255,))


def frame(view, cfg, anim, f, base_hands, neck):
    w, h = view.size
    p = poses(anim, f, base_hands)
    src = view.copy()
    # bras qui bougent : on rebouche leur place au repos
    for i in range(2):
        if p['hands'][i] is not None:
            shade_fill(src, cfg['arm_box'][i], view)
    cell = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
    ox = (CW - w) // 2 + p['all'][0]
    oy = TOP + p['all'][1]
    hd, hip = cfg['head'], cfg['hip']
    # bas : ourlet qui ondule, bottes levées, genou à terre (le bas se tasse)
    low = src.crop((0, hip, w, h))
    for i, key in ((0, 'liftR'), (1, 'liftL')):
        if p[key]:
            x0, y0, x1, y1 = cfg['boot_box'][i]
            boot = src.crop((x0, y0, x1 + 1, y1 + 1))
            low.paste((0, 0, 0, 0), (x0, y0 - hip, x1 + 1, y1 + 1 - hip))
            # sous la botte levée : ourlet de cape
            low.alpha_composite(boot, (x0, y0 - hip - p[key]))
    if p['hem']:
        hem_rows = low.crop((0, 0, w, 12))
        shifted = Image.new('RGBA', (w, 12), (0, 0, 0, 0))
        shifted.alpha_composite(hem_rows, (p['hem'], 0))
        low.paste(shifted, (0, 0))
    lh = low.size[1]
    if p['kneel']:
        low = low.resize((w, max(4, lh - p['kneel'])), Image.NEAREST)
    cell.alpha_composite(low, (ox, oy + h - low.size[1]))
    drop = lh - low.size[1]
    torso = src.crop((0, hd, w, hip))
    ty = oy + hd + p['torso'][1] + drop
    cell.alpha_composite(torso, (ox + p['torso'][0], ty))
    head = src.crop((0, 0, w, hd))
    hy = oy + p['head'][1] + p['torso'][1] + drop
    # rien ne s'ouvre entre la tête et le buste
    if hy + hd < ty:
        cell.alpha_composite(src.crop((0, hd - 1, w, hd)).resize((w, ty - (hy + hd)), Image.NEAREST), (ox, hy + hd))
    cell.alpha_composite(head, (ox + p['head'][0], hy))
    # bras redessinés et ancres
    hands = []
    sh_dy = p['torso'][1] + drop
    for i in range(2):
        rest = base_hands[i]
        if p['hands'][i] is None:
            hands.append([ox + rest[0], ty - hd + rest[1]])
            continue
        g = p['hands'][i]
        gx, gy = ox + g[0], oy + g[1] + (sh_dy if g[1] < 50 else 0)
        sx, sy = cfg['shoulder'][i]
        ex, ey = cfg['elbow'][i]
        start = (ox + sx, ty - hd + sy) if gy < ty - hd + ey - 2 else (ox + ex, ty - hd + ey)
        draw_arm(cell, start, (gx, gy), (gx, gy))
        hands.append([gx, gy])
    nk = [ox + neck[0] + p['head'][0], hy + neck[1]]
    return cell, hands, nk


def main():
    prev = sys.argv[1] if len(sys.argv) > 1 else None
    man = json.load(open(os.path.join(DIR, 'hero.json')))
    for anim, n in ANIMS.items():
        rows = sorted(VIEWS)
        sheet = Image.new('RGBA', (CW * n, CH * (max(rows) + 1)), (0, 0, 0, 0))
        hands_all = [[] for _ in range(5)]
        necks_all = [[] for _ in range(5)]
        for k in rows:
            e = man['views'][k]
            view = Image.open(os.path.join(DIR, e['file'])).convert('RGBA')
            for f in range(n):
                cell, hands, nk = frame(view, VIEWS[k], anim, f, [tuple(e['hands'][0]), tuple(e['hands'][1])], e['neck'])
                sheet.alpha_composite(cell, (f * CW, k * CH))
                hands_all[k].append(hands)
                necks_all[k].append(nk)
        name = 'anim_%s.png' % anim
        sheet.save(os.path.join(DIR, name))
        man['anims'][anim] = {'sheet': name, 'cell': [CW, CH], 'views': rows, 'hands': hands_all, 'neck': necks_all}
        if prev:
            big = sheet.resize((sheet.width * 6, sheet.height * 6), Image.NEAREST)
            bg = Image.new('RGBA', big.size, (27, 24, 48, 255))
            bg.alpha_composite(big)
            bg.save(os.path.join(prev, 'anim_%s_x6.png' % anim))
    txt = json.dumps(man, ensure_ascii=False, indent='\t')
    # listes de nombres sur une ligne
    txt = re.sub(r'\[\s*(-?\d+),\s*(-?\d+)\s*\]', r'[\1, \2]', txt)
    txt = re.sub(r'\[\s*(\[-?\d+, -?\d+\]),\s*(\[-?\d+, -?\d+\])\s*\]', r'[\1, \2]', txt)
    with open(os.path.join(DIR, 'hero.json'), 'w') as fh:
        fh.write(txt + '\n')


if __name__ == '__main__':
    main()
