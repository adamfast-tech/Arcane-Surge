# 50 — Le héros en finesse

Le héros du joueur passe en cubes quatre fois plus fins (`HeroFine.RES`). Il garde sa taille (33 cubes de haut à
l'échelle habituelle) et ses proportions, mais son image fait 144 × 176 pixels au lieu de 36 × 44. Chaque pixel
est donc quatre fois plus petit à l'écran. Les compagnons, familiers et marchands gardent l'échelle habituelle,
comme les héros des autres joueurs (classement de la Tour) et les vignettes de curiosités (`want_fine`, paramètre
`fine` de `HeroModel.of`).

## Fonctionnement (`HeroFine`, `scripts/gfx/hero_fine.gd`)

`HeroModel.build` construit le héros comme avant (corps, tenue, équipement, cosmétiques), puis `HeroFine.refine`
l'affine. Ensuite seulement, la surface est calculée.

1. **Matières.** Chaque couleur connue reçoit une matière : métal, tissu, cuir, fourrure, bois, pierre, gemme, os,
   peau ou cheveux. Les palettes utilisées sont celles de la tenue, de la peau, des cheveux, et `ItemArt.MAT` /
   `ItemArt.DYE`.
2. **Cubes fins.** Chaque cube devient R × R × R cubes (R = 4). Le repère fin est `R·c + (R − 1)/2` pour un point
   grossier `c`. Les articulations et les décalages des poses suivent le même facteur.
3. **Arêtes arrondies.** Deux passes d'érosion retirent les cubes fins exposés sur deux axes, près des faces
   exposées : tête, bras, queue, dos. Le buste, la robe, les jambes et la cape ne s'arrondissent qu'autour de l'axe
   vertical, pour garder des étages nets sans rayures. Le dessous des pieds reste à plat.
4. **Tête lisse.** La tête de peau est refaite en ellipsoïde à l'échelle fine, au lieu de disques empilés qui
   laissaient des marches sur les joues. Ses normales sont celles de l'ellipsoïde, d'où un modelé continu. La peau
   s'ombre aussi plus doucement au rendu.
5. **Grain de chaque matière.** Trame douce du tissu, mèches des cheveux, veinures du bois, taches du cuir et de la
   fourrure, métal brossé.
6. **Détails sculptés** (seuls les cubes de surface sont repeints).
   - Armure de métal : lames horizontales avec un trait sombre et un bord clair, rivets ; épaulières bordées.
   - Robe : plis rayonnants. Cuir : coutures de la ceinture et des bottes.
   - Visage :
     - Yeux en amande de 5 × 3 : blanc de part et d'autre, iris lumineux, pupille, reflet, haut dans l'ombre de
       la paupière, cils étirés vers la tempe, paupière du bas.
     - Sourcils arqués, nez en relief avec ses ailes et ses narines, lèvres (fente, lèvre du bas plus claire),
       rose aux joues, ombre sous les pommettes.
     - Une cicatrice reste.
   - Oreilles d'elfe effilées.
   - Capuche : ouverture arrondie, doublure dans l'ombre, bord éclairé, plis, mèches qui s'échappent.
   - Liserés brodés.
   - Gemme taillée 4 × 4 au centre d'une cuirasse, dans sa monture à griffes ; rivets des gantelets ; tranchants des
     armes en métal éclairés.
7. **Ombres portées.** Une face sous un surplomb s'assombrit : bord de la cuirasse, épaulières.

## Rendu

- **Métal et gemmes.** Le rendu reste le même, avec un éclat ajouté sur les faces de métal et de gemme tournées
  vers la lumière.
- **Contours.** Le contour extérieur garde l'épaisseur d'un cube habituel, pour rester cohérent avec les autres
  sprites. Le seuil des contours intérieurs suit l'échelle.
- **Optimisation.** Le rendu a été réécrit avec des tableaux (couleurs, profondeurs, occupation) au lieu de lectures
  et d'écritures pixel par pixel. Les sous-échantillons des cubes non tournés sont précalculés, et les contours ne
  parcourent que la zone dessinée.

| Mesures (ordinateur, natif) | Avant | Après |
|---|---|---|
| Image d'un modèle habituel | 2,5 ms | 1,4 ms |
| Image du héros fin (repos / sort) | — | 28 à 44 ms |
| Construction du héros fin | 6 ms | 0,4 s (une fois) |

Les cubes fins se dessinent avec 2 × 2 sous-échantillons au lieu de 3 × 3 (aucun trou, à tout angle). Le rendu
du héros fin reste à optimiser : sur téléphone, environ 4 fois ces temps.

- **Cache.** Le héros fin garde au plus 160 images en cache (≈ 16 Mo), contre 600 pour les autres modèles.
- **Affichage inchangé.** Les écrans dessinent l'image dans le même cadre (`HeroModel.W × H` fois l'échelle) : rien
  ne change à l'Équipement, à l'accueil, dans les cinématiques ni sur la carte.
- **En combat.** `CasterVox` mesure l'image en pixels de l'image (`iw()`, `ih()`, `res`) : le héros garde sa
  taille dans l'arène.

## Réglage

`HeroModel.fine_hero` (vrai par défaut) active le mode fin pour le héros du joueur ; `HeroFine.RES` fixe la finesse
(les détails du visage sont dessinés pour 4).
