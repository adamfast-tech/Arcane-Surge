"""Planches d'animation du héros depuis les images PixelLab (docs/design/52, « Suite : PixelLab »).

Entrée : un dossier d'images <anim>_<vue>_<i>.png (assets/hero/encapuchonne/pixellab/, vues k16) de 64 × 64 (animate-with-text-v3, image 0 = la vue de base
centrée, pieds en bas). Sortie : assets/hero/encapuchonne/anim_<nom>.png (rangées = vues 0 à 4, colonnes = images,
cellules 64 × 72, pieds sur la dernière rangée) et les ancres dans hero.json. Les mains et le cou sont suivis image
par image : le motif autour de l'ancre de l'image précédente est cherché dans l'image suivante.

Sort : la magie jaunâtre ou bleu-vert est recolorée en violet et l'ombre grise au sol effacée (clean).

    python3 tools/hero_anim/pixellab_sheets.py dossier_images [dossier_apercus]
"""
import colorsys, json, os, re, sys
from PIL import Image

ROOT = os.path.join(os.path.dirname(__file__), '..', '..')
DIR = os.path.join(ROOT, 'assets', 'hero', 'encapuchonne')
CW, CH, G = 64, 72, 64
OX, OY = (CW - G) // 2, CH - G  # l'image PixelLab dans la cellule
FRAMES = {'idle': 4, 'walk': 8, 'cast': 7, 'hit': 5, 'victory': 7, 'defeat': 7}  # HeroModel.ANIMS
PATCH, SEARCH = 3, 6  # demi-côté du motif suivi, rayon de recherche


def px(im, x, y):
    if 0 <= x < im.width and 0 <= y < im.height:
        return im.getpixel((x, y))
    return (0, 0, 0, 0)


def track(prev, cur, p):
    """Position dans cur du motif de prev centré sur p (somme des écarts au carré, préférence au plus proche)."""
    best, bp = None, p
    ref = [px(prev, p[0] + dx, p[1] + dy) for dy in range(-PATCH, PATCH + 1) for dx in range(-PATCH, PATCH + 1)]
    for sy in range(-SEARCH, SEARCH + 1):
        for sx in range(-SEARCH, SEARCH + 1):
            q = (p[0] + sx, p[1] + sy)
            s = 0
            i = 0
            for dy in range(-PATCH, PATCH + 1):
                for dx in range(-PATCH, PATCH + 1):
                    a, b = ref[i], px(cur, q[0] + dx, q[1] + dy)
                    i += 1
                    s += sum((a[c] - b[c]) ** 2 for c in range(4))
            s += 40 * (sx * sx + sy * sy)
            if best is None or s < best:
                best, bp = s, q
    return bp


def clean(im, anim):
    """Sort : la magie jaunâtre passe au violet (nécromancien) ; l'ombre grise posée au sol disparaît."""
    if anim != 'cast':
        return im
    im = im.copy()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = im.getpixel((x, y))
            if a == 0:
                continue
            h, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if y >= G - 2 and v > 0.28 and s < 0.35:
                im.putpixel((x, y), (0, 0, 0, 0))
            elif (0.06 < h < 0.22 and 0.12 < s < 0.45 and v > 0.85) or (0.3 < h < 0.66 and s > 0.06 and v > 0.6):
                # crème pâle ou bleu-vert pâle de la magie ; l'or des boucles, plus saturé, reste
                nr, ng, nb = colorsys.hsv_to_rgb(0.76, min(1.0, 0.25 + s), v)
                im.putpixel((x, y), (int(nr * 255), int(ng * 255), int(nb * 255), a))
    return im


def main():
    src = sys.argv[1]
    prev_dir = sys.argv[2] if len(sys.argv) > 2 else None
    man = json.load(open(os.path.join(DIR, 'hero.json')))
    R = len(man['views']) // 2 + 1  # rangées : vues dessinées k = 0 .. N/2 (les autres sont des miroirs)
    for anim, n in FRAMES.items():
        views = [k for k in range(R) if os.path.exists(os.path.join(src, '%s_%d_0.png' % (anim, k)))]
        if not views:
            continue
        sheet = Image.new('RGBA', (CW * n, CH * R), (0, 0, 0, 0))
        hands_all = [[] for _ in range(R)]
        necks_all = [[] for _ in range(R)]
        for k in views:
            e = man['views'][k]
            vw = Image.open(os.path.join(DIR, e['file'])).size[0]
            vx = (G - vw) // 2  # la vue dans l'image PixelLab
            pts = [(vx + e['hands'][0][0], G - 64 + e['hands'][0][1]), (vx + e['hands'][1][0], G - 64 + e['hands'][1][1]),
                   (vx + e['neck'][0], G - 64 + e['neck'][1])]
            prev = None
            for f in range(n):
                im = clean(Image.open(os.path.join(src, '%s_%d_%d.png' % (anim, k, f))).convert('RGBA'), anim)
                if prev is not None:
                    pts = [track(prev, im, p) for p in pts]
                prev = im
                cell = Image.new('RGBA', (CW, CH), (0, 0, 0, 0))
                cell.alpha_composite(im, (OX, OY)) if OX >= 0 else cell.alpha_composite(im.crop((-OX, 0, -OX + CW, G)), (0, OY))
                sheet.alpha_composite(cell, (f * CW, k * CH))
                hands_all[k].append([[pts[0][0] + OX, pts[0][1] + OY], [pts[1][0] + OX, pts[1][1] + OY]])
                necks_all[k].append([pts[2][0] + OX, pts[2][1] + OY])
        name = 'anim_%s.png' % anim
        sheet.save(os.path.join(DIR, name))
        man['anims'][anim] = {'sheet': name, 'cell': [CW, CH], 'views': views, 'hands': hands_all, 'neck': necks_all,
                              'source': 'pixellab'}
        if prev_dir:
            big = sheet.resize((sheet.width * 4, sheet.height * 4), Image.NEAREST)
            bg = Image.new('RGBA', big.size, (27, 24, 48, 255))
            bg.alpha_composite(big)
            bg.save(os.path.join(prev_dir, 'anim_%s_x4.png' % anim))
    txt = json.dumps(man, ensure_ascii=False, indent='\t')
    txt = re.sub(r'\[\s*(-?\d+),\s*(-?\d+)\s*\]', r'[\1, \2]', txt)
    txt = re.sub(r'\[\s*(\[-?\d+, -?\d+\]),\s*(\[-?\d+, -?\d+\])\s*\]', r'[\1, \2]', txt)
    with open(os.path.join(DIR, 'hero.json'), 'w') as fh:
        fh.write(txt + '\n')


if __name__ == '__main__':
    main()
