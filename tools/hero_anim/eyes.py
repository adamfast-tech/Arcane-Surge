"""Yeux du héros en sprites, redessinés à l'identique sur toutes les images où le visage se voit (vues 0, 1, 2 ;
les vues 5 à 7 en sont les miroirs). Le découpage de la planche et les images générées laissaient des yeux
différents d'une image à l'autre (blanc d'un côté, fente de l'autre).

Chaque œil fait 2 × 2 pixels, deux rangées sous le haut du visage : en haut un éclat blanc côté nez et un violet
clair, en bas deux violets, cinq rangées au-dessus du menton. De face, les deux yeux sont symétriques ; de trois quarts, l'œil éloigné est collé au
bord du visage ; de profil, un seul œil.

    python3 tools/hero_anim/eyes.py [--check dossier]
"""
import json, os, sys
from PIL import Image

DIR = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'hero', 'encapuchonne')
WHITE, LIGHT, VIOLET, DEEP = (255, 250, 255), (200, 160, 255), (154, 94, 230), (122, 70, 200)


def skin(c):
    r, g, b, a = c
    return a > 128 and 95 <= r <= 200 and r >= g >= b - 4 and 8 <= r - b <= 60 and (r + g + b) < 560 and r < 210


def face_box(img, x0, y0, x1, y1):
    """Le visage : la plus grande tache de peau de la zone de la tête (les oreilles, plus claires, n'en sont pas)."""
    px = img.load()
    seen, best = set(), []
    for y in range(y0, y1):
        for x in range(x0, x1):
            if (x, y) in seen or not skin(px[x, y]):
                continue
            comp, st = [], [(x, y)]
            seen.add((x, y))
            while st:
                q = st.pop()
                comp.append(q)
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    n = (q[0] + dx, q[1] + dy)
                    if x0 <= n[0] < x1 and y0 <= n[1] < y1 and n not in seen and skin(px[n]):
                        seen.add(n)
                        st.append(n)
            if len(comp) > len(best):
                best = comp
    return best


def fix(img, ox, oy, view):
    """Visage de la cellule (ox, oy) : rebouche les yeux existants, dessine les nouveaux. Renvoie le visage ou None."""
    comp = face_box(img, ox + 4, oy + 8, ox + 44, oy + 40)
    if len(comp) < 10:
        return None
    px = img.load()
    rows = {}
    for x, y in comp:
        rows.setdefault(y, []).append(x)
    top = min(y for y, xs in rows.items() if len(xs) >= (2 if view == 2 else 3))
    span = {y: (min(xs), max(xs)) for y, xs in rows.items()}
    if view == 2:
        # De profil, le visage fait 3 ou 4 pixels de large : l'œil déjà peint le coupe en deux taches, et la plus
        # grande (le bas du visage) était prise pour tout le visage ; l'œil retombait au menton, comme une bouche.
        # On remonte donc à la peau juste au-dessus, colonnes du visage comprises.
        x0, x1 = min(x for x, _ in comp), max(x for x, _ in comp)
        y = top - 1
        while y >= top - 6:
            xs = [x for x in range(x0 - 1, x1 + 2) if skin(px[x, y])]
            if xs:
                span[y] = (min(xs), max(xs))
                rows[y] = xs
                top = y
            y -= 1
        top = min(y for y, xs in rows.items() if len(xs) >= 2) if any(len(xs) >= 2 for xs in rows.values()) else top
    # bord du visage aux rangées des yeux (le haut, plus large que le menton)
    ys = [y for y in range(top, top + 6) if y in span]
    fx0 = min(span[y][0] for y in ys)
    fx1 = max(span[y][1] for y in ys)
    # rebouche : tout ce qui n'est pas de la peau entre les bords du visage, autour des yeux
    for y in range(top + 1, (max(span) + 1) if view == 2 else top + 5):
        if y not in span:
            continue
        a, b = min(span[y][0], fx0), max(span[y][1], fx1)
        tones = sorted(px[x, y] for x in range(a, b + 1) if skin(px[x, y]))
        if not tones:
            continue
        fill = tones[len(tones) // 2]
        for x in range(a, b + 1):
            if not skin(px[x, y]):
                px[x, y] = fill
    # Hauteur des yeux : 5 rangées au-dessus du menton (de face, de trois quarts), car la capuche générée couvre
    # plus ou moins le front d'une image à l'autre ; de profil, 2 rangées sous le haut du visage.
    wide = [y for y, xs in rows.items() if len(xs) >= 3]
    ey = max(wide) - 5 if view in (0, 1) and wide else top + 2
    w = fx1 - fx0 + 1
    eyes = []  # (x, côté du nez : +1 à droite, -1 à gauche)
    if view == 0:
        if w >= 6:
            eyes = [(fx0 + 1, +1), (fx1 - 2, -1)]
        else:
            eyes = [(fx0, +1), (fx1 - 1, -1)]
    elif view == 1:
        eyes = [(fx0, +1), (fx0 + 4 if w >= 7 else fx0 + 3, -1)]
    else:
        eyes = [(fx0 + 1, -1)]
    for x, nose in eyes:
        inner, outer = (x + 1, x) if nose > 0 else (x, x + 1)
        px[inner, ey] = WHITE + (255,)
        px[outer, ey] = LIGHT + (255,)
        px[inner, ey + 1] = VIOLET + (255,)
        px[outer, ey + 1] = DEEP + (255,)
    return (fx0, top, fx1)


def main():
    check = sys.argv[2] if len(sys.argv) > 2 and sys.argv[1] == '--check' else None
    man = json.load(open(os.path.join(DIR, 'hero.json')))
    tiles = []
    # vues de base (repli quand une animation manque)
    for k, name in ((0, 'vue_0.png'), (1, 'vue_1.png'), (2, 'vue_2.png'), (0, 'vue16_1.png'), (1, 'vue16_3.png')):
        p = os.path.join(DIR, name)
        if not os.path.exists(p):
            continue
        img = Image.open(p).convert('RGBA')
        pad = Image.new('RGBA', (48, 72), (0, 0, 0, 0))
        pad.alpha_composite(img, ((48 - img.width) // 2, 72 - img.height))
        if fix(pad, 0, 0, k):
            img = pad.crop(((48 - img.width) // 2, 72 - img.height, (48 - img.width) // 2 + img.width, 72))
            img.save(p)
        tiles.append((pad, pad, None))
    for name, a in man['anims'].items():
        p = os.path.join(DIR, a['sheet'])
        sheet = Image.open(p).convert('RGBA')
        cw, ch = a['cell']
        n = sheet.width // cw
        for row, k in enumerate(a.get('views', [0, 1, 2, 3, 4])):
            # manifeste à 16 vues : rangée k16 ; visage visible de 0 à 4 (0, 1 : de face ; 2, 3 : trois quarts ;
            # 4 : profil)
            if len(man['views']) == 16:
                k = {0: 0, 1: 0, 2: 1, 3: 1, 4: 2}.get(k, 3)
            if k > 2:
                continue
            for f in range(n):
                before = sheet.crop((f * cw, row * ch, f * cw + cw, row * ch + ch))
                r = fix(sheet, f * cw, row * ch, k)
                after = sheet.crop((f * cw, row * ch, f * cw + cw, row * ch + ch))
                tiles.append((before, after, None if r is None else (r[0] - f * cw, r[1] - row * ch, r[2] - f * cw)))
        sheet.save(p)
    if check:
        # avant / après, recadré sur le visage trouvé
        z = 6
        cols = 8
        cw2, ch2 = 14, 9
        rows_n = (len(tiles) + cols - 1) // cols
        out = Image.new('RGBA', (cols * (2 * cw2 * z + 12), rows_n * (ch2 * z + 8)), (40, 40, 40, 255))
        for i, (b, a, r) in enumerate(tiles):
            if r is None:
                continue
            x0, top, x1 = r
            cx = (x0 + x1) // 2
            box = (cx - cw2 // 2, top - 2, cx - cw2 // 2 + cw2, top - 2 + ch2)
            X = (i % cols) * (2 * cw2 * z + 12)
            Y = (i // cols) * (ch2 * z + 8)
            for j, im in enumerate((b, a)):
                c = im.crop(box)
                bg = Image.new('RGBA', c.size, (255, 0, 255, 255))
                bg.alpha_composite(c)
                out.paste(bg.resize((cw2 * z, ch2 * z), Image.NEAREST), (X + j * cw2 * z, Y))
        out.save(os.path.join(check, 'eyes_check.png'))

if __name__ == '__main__':
    main()
