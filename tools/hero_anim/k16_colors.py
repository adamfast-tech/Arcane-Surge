"""Vues intermédiaires du héros à 16 directions (k16 impair) : les ramène à la colorimétrie des vues dessinées voisines.

La rotation PixelLab (/v2/rotate) rend des vues plus violettes que les vues dessinées : liserés plus larges, violets
plus saturés, palette réduite. Ici : (1) chaque pixel prend la couleur la plus proche des vues dessinées ;
(2) les pixels violet vif en trop (au-delà de la moyenne des voisines) passent à l'étoffe sombre la plus proche,
en commençant par les moins lumineux, pour garder les liserés nets.

    python3 tools/hero_anim/k16_colors.py source_k1.png source_k3.png source_k5.png source_k7.png
"""
import colorsys, os, sys
from PIL import Image

P = os.path.join(os.path.dirname(__file__), '..', '..', 'assets', 'hero', 'encapuchonne', 'pixellab')


def vivid(c):
    h, s, v = colorsys.rgb_to_hsv(c[0] / 255, c[1] / 255, c[2] / 255)
    return 0.66 < h < 0.86 and s > 0.35 and v > 0.4


def pixels(im):
    return [im.getpixel((x, y)) for y in range(im.height) for x in range(im.width)]


def dist(a, b):
    return 2 * (a[0] - b[0]) ** 2 + 4 * (a[1] - b[1]) ** 2 + 3 * (a[2] - b[2]) ** 2


def match(src, k):
    nb = [Image.open(os.path.join(P, 'base_%d.png' % j)).convert('RGBA') for j in (k - 1, k + 1)]
    # palette : toutes les vues dessinées (les deux voisines seules n'ont pas toujours la peau claire de l'oreille)
    drawn = [Image.open(os.path.join(P, 'base_%d.png' % j)).convert('RGBA') for j in (0, 2, 4, 6, 8)]
    pal = sorted({q[:3] for im in drawn for q in pixels(im) if q[3] > 128})
    dull = [c for c in pal if not vivid(c)]
    target = sum(sum(1 for q in pixels(im) if q[3] > 128 and vivid(q[:3])) for im in nb) // 2
    im = Image.open(src).convert('RGBA')
    out = Image.new('RGBA', im.size, (0, 0, 0, 0))
    near = {}
    viv = []
    for y in range(im.height):
        for x in range(im.width):
            q = im.getpixel((x, y))
            if q[3] <= 128:
                continue
            c = q[:3]
            if c not in near:
                near[c] = min(pal, key=lambda t: dist(t, c))
            n = near[c]
            out.putpixel((x, y), n + (255,))
            if vivid(n):
                viv.append((colorsys.rgb_to_hsv(*[v / 255 for v in n])[2], x, y))
    viv.sort()
    for _, x, y in viv[:max(0, len(viv) - target)]:
        c = out.getpixel((x, y))[:3]
        out.putpixel((x, y), min(dull, key=lambda t: dist(t, c)) + (255,))
    out.save(os.path.join(P, 'base_%d.png' % k))
    return len(viv), target


if __name__ == '__main__':
    for k, src in zip((1, 3, 5, 7), sys.argv[1:5]):
        print(k, *match(src, k))
