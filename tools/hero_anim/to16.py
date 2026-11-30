"""Manifeste du héros en sprites : 8 vues → 16 (une tous les 22,5°), docs/design/52.

Vues k16 : paires = les vues dessinées (vue_<k16/2>.png) ; impaires 1, 3, 5, 7 = vue16_<k>.png, découpées dans
pixellab/base_<k>.png (rotation PixelLab, couleurs ramenées par k16_colors.py) ; 9 à 15 = miroirs de 16 − k.
Ancres des vues impaires (mains, cou, dos) : moyenne de celles des deux vues voisines, dans le repère 64 × 64.

    python3 tools/hero_anim/to16.py   (déjà en 16 vues : refait les vues impaires depuis pixellab/base_<k>.png)
"""
import json, os, re
from PIL import Image

DIR = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'hero', 'encapuchonne')
G = 64


def dump(man):
    txt = json.dumps(man, ensure_ascii=False, indent='\t')
    txt = re.sub(r'\[\s*(-?\d+),\s*(-?\d+)\s*\]', r'[\1, \2]', txt)
    txt = re.sub(r'\[\s*(\[-?\d+, -?\d+\]),\s*(\[-?\d+, -?\d+\])\s*\]', r'[\1, \2]', txt)
    with open(os.path.join(DIR, 'hero.json'), 'w') as fh:
        fh.write(txt + '\n')


def main():
    man = json.load(open(os.path.join(DIR, 'hero.json')))
    old = man['views']
    refresh = len(old) == 16  # déjà en 16 vues : on refait seulement les vues impaires
    drawn = {k: dict(old[k]) for k in range(0, 9, 2)} if refresh else {2 * k: dict(old[k]) for k in range(5)}

    def vx(e):
        return (G - Image.open(os.path.join(DIR, e['file'])).width) // 2

    def to64(e, p):
        return (vx(e) + p[0], p[1])

    views = {}
    for k in range(9):
        if k % 2 == 0:
            views[k] = drawn[k]
            continue
        base = Image.open(os.path.join(DIR, 'pixellab', 'base_%d.png' % k)).convert('RGBA')
        x0, _, x1, _ = base.getbbox()
        img = base.crop((x0, 0, x1, G))
        name = 'vue16_%d.png' % k
        img.save(os.path.join(DIR, name))
        a, b = drawn[k - 1], drawn[k + 1]
        mid = lambda pa, pb: [int(round((pa[0] + pb[0]) / 2)) - x0, int(round((pa[1] + pb[1]) / 2))]
        views[k] = {
            'file': name,
            'hands': [mid(to64(a, a['hands'][i]), to64(b, b['hands'][i])) for i in range(2)],
            'neck': mid(to64(a, a['neck']), to64(b, b['neck'])),
            'back': mid(to64(a, a['back']), to64(b, b['back'])),
        }
    man['views'] = [views[k] for k in range(9)] + [{'mirror': 16 - k} for k in range(9, 16)]
    man['about'] = man['about'].replace('Coordonnées', '16 vues (une tous les 22,5°, k16 = 0 de face, 9 à 15 en miroir). Coordonnées', 1) if '16 vues' not in man['about'] else man['about']
    # les planches gardent leurs rangées dessinées : k8 → k16 (rangée 2 · k8) ; pixellab_sheets.py les refait
    if not refresh:
        for a in man['anims'].values():
            a['views'] = [2 * v for v in a['views']]
    dump(man)
    print('16 vues')


if __name__ == '__main__':
    main()
