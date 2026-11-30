# 54 — Le héros en volume (d'après la planche)

Les vues dessinées une à une, par PixelLab ou à la main, ne concordent pas d'un angle à l'autre : épaulettes,
petite cape, plis changent. Le héros est donc **sculpté une seule fois en volume** d'après la planche du joueur,
puis rendu en pixel art sous n'importe quel angle. C'est le même personnage partout, et une retouche faite dans le
volume vaut pour tous les angles.

## Fabrication (`tools/hero_vox/carve.py`)

1. **Vues.** La planche fournit 5 vues (`vue_0` à `vue_4`), plus leurs miroirs : 8 vues tous les 45°. Chaque vue
   est alignée sur l'axe du corps (le milieu des bottes), pieds en bas.
2. **Oreilles.** Elles sortent de la silhouette (peau claire au-dessus du cou) et sont modélisées à part : un cube
   d'oreille tombe dans l'oreille de la vue de face et dans celle du profil du même côté.
3. **Sculpture.** Chaque tranche horizontale est une ellipse : sa largeur vient de la vue de face, sa profondeur et
   son centre du profil. On retire ensuite ce qui sort des silhouettes de face, de profil et de dos, et, avec une
   marge de 2 pixels, des trois quarts.
4. **Couleurs.** Chaque cube de surface garde la couleur de chaque vue qui le voit bien en face, c'est-à-dire avec
   une normale lissée tournée vers la caméra. Il ne prend aucune couleur en rasant. Le visage, le regard et l'or ne
   vont jamais sur l'arrière du corps.
5. **Sortie.** `assets/hero/encapuchonne/volume.json` contient la palette et, pour chaque cube, ses couleurs vue
   par vue. Le fichier pèse 108 Ko pour 4 409 cubes.

```
python3 tools/hero_vox/carve.py [dossier_aperçus]
```

Le dossier d'aperçus reçoit `vox_rotation.gif` (48 angles) et `vox_vs_ref.png` (le volume face à la planche).

## Rendu (`HeroVolume`, `scripts/gfx/hero_volume.gd`)

- **Couleur par angle.** Chaque cube prend la couleur de la vue la plus proche qui le voit. Les cubes qu'aucune
  vue ne voit prennent l'étoffe sombre.
- **Visage caché de dos.** Au-delà de 100° de la face, le visage, le regard et l'or s'effacent sous le bord de la
  capuche, sauf les oreilles.
- **Image.** Projection orthographique avec tampon de profondeur, contour d'un pixel, image 72 × 88. On en garde
  48 en cache, une tous les 7,5°.
- **Dans le jeu.** `HeroSprite` l'utilise pour le corps (`use_volume`). Les poses déforment encore l'image, en
  attendant le squelette.

## Suite

- **Squelette.** Bras, cape et jambes séparés dans le volume, puis tournés par les poses de `HeroModel`, pour de
  vraies animations sous tous les angles.
- **Armes et équipement.** Ils reviendront en volume, à la même échelle, tenus par les mains du squelette.
- **Retouches.** Le bord de la capuche et les oreilles se retouchent dans le volume ou dans l'outil.
