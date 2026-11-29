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
     - Style doux de JRPG (le visage réaliste faisait peur) : grands yeux colorés de 4 × 4 (cils en haut, iris en
       dégradé, pupille, reflet du même côté pour les deux yeux), sourcils courts et clairs, nez suggéré d'une
       ombre, petite bouche souriante, rose aux joues.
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

| Mesures (ordinateur, natif) | Origine | ×4 avant optimisation | Maintenant |
|---|---|---|---|
| Image d'un modèle habituel | 2,5 ms | 1,4 ms | 0,6 ms |
| Image du héros fin (repos / sort) | — | 28 à 44 ms | 11 à 17 ms |
| Construction du héros fin | 6 ms | 0,4 à 0,6 s | 0,2 s (une fois) |

Optimisations :
- **Rendu.** Surface rangée par partie en tableaux compacts, avec palette. Couleurs ombrées calculées une fois
  par (couleur, éclairage, contre-jour, arme). Empreinte d'un cube calculée d'un coup (au plus 2 colonnes), cadre
  de la zone dessinée tenu par cube. Contour extérieur en deux balayages (distance) au lieu d'une passe par pixel
  d'épaisseur.
- **Construction.**
  - Les cubes grossiers entourés ne sont pas découpés (`_interior`).
  - Seuls les cubes fins à moins de deux cubes d'une face exposée existent en mémoire ; les autres ne comptent que
    dans une grille d'occupation (`_grid`), qui sert aussi à trouver la surface et ses normales.
  - L'arrondi se décide au découpage : un cube fin part si ses deux plus petites distances aux faces exposées
    font au plus 1.
  - Les retouches de couleur tiennent en deux passes sur la surface.
- **Fluidité.** Une image qui a coûté plus d'une image d'écran retarde la suivante d'autant (au plus 3), pour que
  l'écran reste fluide pendant que les angles se préparent.

- **Cache.** Le héros fin garde au plus 160 images en cache (≈ 16 Mo), contre 600 pour les autres modèles.
- **Affichage inchangé.** Les écrans dessinent l'image dans le même cadre (`HeroModel.W × H` fois l'échelle) : rien
  ne change à l'Équipement, à l'accueil, dans les cinématiques ni sur la carte.
- **En combat.** `CasterVox` mesure l'image en pixels de l'image (`iw()`, `ih()`, `res`) : le héros garde sa
  taille dans l'arène.

## Réglage

`HeroModel.fine_hero` (vrai par défaut) active le mode fin pour le héros du joueur ; `HeroFine.RES` fixe la finesse
(les détails du visage sont dessinés pour 4).
