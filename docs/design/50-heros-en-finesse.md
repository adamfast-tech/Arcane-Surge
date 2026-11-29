# 50 — Le héros en finesse

Le héros du joueur passe en cubes deux fois plus fins. Il garde sa taille (33 cubes de haut à l'échelle habituelle)
et ses proportions, mais son image fait 72 × 88 pixels au lieu de 36 × 44. Chaque pixel est donc deux fois plus
petit à l'écran. Les compagnons, familiers et marchands gardent l'échelle habituelle.

## Fonctionnement (`HeroFine`, `scripts/gfx/hero_fine.gd`)

`HeroModel.build` construit le héros comme avant (corps, tenue, équipement, cosmétiques), puis `HeroFine.refine`
l'affine. Ensuite seulement, la surface est calculée.

1. **Matières.** Chaque couleur connue reçoit une matière : métal, tissu, cuir, fourrure, bois, pierre, gemme, os,
   peau ou cheveux. Les palettes utilisées sont celles de la tenue, de la peau, des cheveux, et `ItemArt.MAT` /
   `ItemArt.DYE`.
2. **Cubes fins.** Chaque cube devient 2 × 2 × 2 cubes. Le repère fin est `2c + 0,5` pour un point grossier `c`.
   Les articulations et les décalages des poses suivent le même facteur.
3. **Arêtes arrondies.** Un cube fin en saillie sur une arête vive disparaît : tête, bras, queue, dos. Le buste, la
   robe, les jambes et la cape ne s'arrondissent qu'autour de l'axe vertical, pour garder des étages nets sans
   rayures. Le dessous des pieds reste à plat.
4. **Grain de chaque matière.** Trame douce du tissu, mèches des cheveux, veinures du bois, taches du cuir et de la
   fourrure.
5. **Détails sculptés.**
   - Armure de métal : lames horizontales avec un trait sombre et un bord clair, rivets ; épaulières bordées.
   - Robe : plis rayonnants. Cuir : coutures de la ceinture et des bottes.
   - Visage :
     - Yeux en amande : trait de cils étiré vers la tempe, iris lumineux, reflet.
     - Sourcils fins, nez en relief, bouche d'un trait, rose aux joues.
     - Une cicatrice reste.
   - Oreilles d'elfe effilées.
   - Capuche : ouverture arrondie, doublure dans l'ombre, bord éclairé, plis, mèches qui s'échappent.
   - Liserés brodés.
   - Gemme au centre d'une cuirasse, rivets des gantelets.
6. **Ombres portées.** Une face sous un surplomb s'assombrit : bord de la cuirasse, épaulières.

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
| Image d'un modèle habituel | 2,5 ms | 1,3 ms |
| Image du héros fin (repos / sort) | — | 6 à 9 ms |
| Construction du héros fin | 6 ms | 52 ms (une fois) |

- **Cache.** Le héros fin garde au plus 360 images en cache (≈ 9 Mo), contre 600 pour les autres modèles.
- **Affichage inchangé.** Les écrans dessinent l'image dans le même cadre (`HeroModel.W × H` fois l'échelle) : rien
  ne change à l'Équipement, à l'accueil, dans les cinématiques ni sur la carte.
- **En combat.** `CasterVox` mesure l'image en pixels de l'image (`iw()`, `ih()`, `res`) : le héros garde sa
  taille dans l'arène.

## Réglage

`HeroModel.fine_hero` (vrai par défaut) active le mode fin pour le héros du joueur, y compris les autres héros du
classement de la Tour et les vignettes de curiosités.
