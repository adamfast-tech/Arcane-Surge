# 51 — Le héros encapuchonné

C'est la direction artistique choisie pour le personnage principal, d'après une planche de référence en 8 vues.
Elle s'applique quand le héros porte la capuche, sans couvre-chef cosmétique ni casque visible. Les têtes nues
gardent pour l'instant le héros fin (docs/design/50).

## Silhouette (`HeroCloak`, `scripts/gfx/hero_cloak.gd`)

Le héros est modelé directement en cubes fins, au tiers d'un cube habituel (`R = 3`), environ 90 pixels de haut.
Chaque forme a sa normale lisse :

- **Capuche en ogive** : large, légèrement pointue, la pointe partant vers l'arrière. Un creux noir (`0c0a1c`)
  entoure le visage.
- **Visage dans l'ombre** : peau assombrie, deux yeux qui luisent (un éclat clair vers le nez, le cœur vers la
  tempe) avec un halo à la couleur du regard. Les oreilles d'elfe, longues et effilées, sortent de la capuche.
- **Petite cape à deux pans** sur les épaules : ouverte devant en V, grandes pointes, bord violet fin. Un fermoir
  d'or est posé au col, avec sa gemme.
- **Longue cape** jusqu'aux chevilles : ouverte devant (les bras, le tabard et les jambes passent devant elle),
  très évasée, intérieur noir. L'ourlet violet est en dents, avec de petits triangles au-dessus des pointes.
- **Tunique** et **ceinture de cuir** à boucle d'or carrée.
- **Tabard** violet qui pend de la ceinture, bordé, pointu en bas, une rune (losange ouvert) au milieu.
- **Bras** aux manches sombres, gants ; jambes, bottes à revers.

Les étoffes reprennent la couleur de tenue choisie, assombrie, avec un soupçon de la couleur des liserés (une tenue
noire devient un noir violacé). Les liserés prennent la couleur du regard, ou celle de la rareté de l'armure
(épique et plus).

## Équipement : tenue fixe, armes visibles

L'allure reste celle de la référence. L'équipement se voit ainsi :

- **Armure** : elle teinte la tunique (matière), sa rareté colore les liserés.
- **Gants, bottes** : leur matière ou leur teinte.
- **Amulette** : le fermoir prend son métal et sa gemme. **Charme** : une breloque pendue à la ceinture.
- **Armes, main gauche (bouclier, livre, orbe…), carquois** : les pièces du modèle habituel, placées dans les
  nouvelles mains ou sur le dos, chaque cube devenant 3 × 3 × 3 cubes fins.
- **Casque visible, couvre-chef cosmétique** : le héros fin habituel (pas de capuche).

Les objets qui changent la silhouette (cuirasse, manteau de fourrure, casques…) viendront plus tard.

## Rendu et animations

- **Contour et reflet.** Contour d'un pixel, comme la référence, reflet de lune d'un pixel sur le bord droit.
- **Animations.** Les 6 animations du héros s'appliquent, avec des articulations propres : hanches, cou, épaules,
  mains, haut de la cape.
- **Coût mesuré** (ordinateur) : construction 70 ms, une image 5 à 7 ms (plus léger que le héros fin ×4).

## Réglage

`HeroModel.cloak_hero` (vrai par défaut) active le héros encapuchonné.

Prototype en cours : le héros dessiné d'après la planche elle-même, en sprites, avec l'équipement en calques
(docs/design/52-heros-en-sprites.md). Il n'est visible que dans l'Équipement, par le bouton « Planche ».
