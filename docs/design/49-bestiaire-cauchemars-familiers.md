# 49 — Bestiaire des Archives, Cauchemars, Familiers

Trois ajouts de fin de partie : se souvenir de ce qu'on a affronté, rejouer les boss autrement, et se faire
accompagner.

## Bestiaire (salle ARCHIVES)

- **Fiches** (`data/bestiary.json`) : 75 créatures — chaque ennemi des niveaux, les 15 boss, et ce qui n'apparaît
  qu'en combat (têtes de l'Hydre, runes du Colosse, miroirs de verre, œufs de wyrm). Classées par zone de première
  apparition.
- **Rencontré / vaincu** : la simulation compte, par type, les ennemis apparus (`seen_kinds`) et vaincus
  (`kills_by_kind`) ; `Profile.record_battle` les reporte (combats et Tour des Échos).
- **Paliers** (bronze, argent, or) selon le rang : ennemis ordinaires 10 / 100 / 500 ; forts (brutes, boucliers,
  soigneurs, lanceurs, bannières, têtes…) 5 / 40 / 200 ; boss 1 / 5 / 15.
- **Ce que la fiche révèle** :
  - rencontrée : nom, figurine, histoire ;
  - un ennemi vaincu : faiblesses (affinités d'éléments calculées par `BattleSim.affinity`, particularités tirées
    de `data/units.json`) ;
  - bronze : le conseil du chroniqueur (boss et créatures à mécanique) ;
  - or : cadre doré.
- **Figurine en volume** : le sprite du combat, extrudé en cubes (`HeroModel.from_icon`), qu'on fait tourner du
  doigt. Les boss qui ont un portrait de cinématique l'affichent.
- **Tuile ARCHIVES** : décor de cabinet de curiosités (`RoomArt` « bestiaire ») ; en vitrine, la figurine du boss
  le plus souvent vaincu.
- **Hauts faits** : Chroniqueur (25 fiches), Archiviste (les 75), Fléau des bêtes (10 fiches en or), Chasseur de
  légendes (les 15 boss vaincus).
- La fin de combat annonce les nouvelles fiches et les paliers franchis.

## Cauchemars

Un boss battu dans l'histoire se rejoue en **Cauchemar** : depuis sa fiche aux Archives, ou à la préparation
(« Histoire » ou « Cauchemar »). Pas de cinématique, pas d'effet sur l'histoire ; les récompenses du niveau, et à
la première victoire un **trophée** exclusif.

- **Bloc `nightmare`** du niveau : nom, description, trophée, PV du boss (`hp`), force des troupes (`enemy`),
  **arène** (mécaniques d'une autre région : brume, mares, vent, feux de forêt, glace et avalanches, jour sans fin,
  dragons, lave, courants et marée) et **furie**.
- **Niveau du Cauchemar** : au moins 3 niveaux au-dessus du lieu, puis la moitié de l'avance du héros. Le boss suit
  toute cette hausse (PV), ses troupes seulement sa racine carrée : la difficulté vient de la furie et de l'arène,
  pas des chiffres.
- **Furie** (sous 20 % des PV du boss) : 4e phase = la dernière, un peu plus rapide (×0,9), où les attaques de furie
  remplacent celles du même type, renforcées (ex. charges sur 3 couloirs au lieu de 2), ou s'ajoutent.
- **Ambiance** : lumière de sang et brume pourpre dans l'arène, boss rougi qui palpite en furie, titre
  « · CAUCHEMAR » et « FURIE » dans la barre du boss.
- **Calibrage** (IA nécromancienne avec Brann et Sylwen, héros 6 niveaux au-dessus du lieu, `sim_cli --nightmare
  --plevel=N`) : zones 1 à 3, de 1 victoire sur 6 (Gharok, Hydre) à 4 sur 4 (Sylvarche, Varg, Liche), combats environ
  deux fois plus longs ; zones 4 à 7, l'IA perd comme en combat normal (le joueur humain fait mieux), le boss gardant
  plus de PV qu'en normal.
- **Trophées** (`data/cosmetics.json`, kits marqués `trophy`) : une pièce par boss, portée par le héros (Équipement,
  « Apparence »), jamais vendue ni tirée au hasard ; listés à l'Armurerie. Bois du Grand Cerf, Manteau d'écorce,
  Pelisse du chef pillard, Masque de guerre Croc-Tonnerre, Phylactère de la Liche, Écailles de l'Hydre, Pierre
  runique flottante, Marteau runique du Colosse, Élytres solaires, Diadème du Sphinx, Ailes de drake, Lame de cendre,
  Tentacules du Kraken, Trident du Léviathan.
- **Hauts faits** : Premier Cauchemar (« Briseur de rêves »), Insomnie (les 14, « Maître des Cauchemars »).

## Familiers

Petites créatures cosmétiques en volume (`data/pets.json`, `PetArt`), rendues comme le héros (angles, lumières),
avec leur squelette et leurs animations (repos, marche ou vol, bond de joie). Une seule suit le héros ; elle ne
combat pas.

| Familier | Créature | Se gagne |
|---|---|---|
| Moussin | hérisson de mousse | 5 défis du jour réclamés |
| Lucion | luciole-lanterne (vole) | 2 défis de la semaine réclamés |
| Braisillon | renardeau de braise | étage 10 de la Tour des Échos |
| Plumelune | chouette lunaire (vole) | 25 défis du jour réclamés |
| Cristalou | petit golem de cristal | étage 20 de la Tour des Échos |
| Écumeur | dragonnet d'écume (vole) | étage 35 de la Tour des Échos |

- **Où on le voit** : à Havre-Aube, aux pieds du héros (tuiles Carte du monde et Équipement) et dans sa salle
  FAMILIERS ; dans les cinématiques, à côté du héros en pied (il bondit quand le héros saute ou lance un sort) ; sur
  la carte, il trotte derrière le héros.
- **Salle FAMILIERS** : le familier en grand (on le fait tourner), l'emmener ou le laisser, la ménagerie avec la
  progression de ceux qui restent à gagner.
- Le premier familier gagné est emmené d'office ; un nouveau est annoncé (fin de combat, défis, tuile « Nouveau ! »).
- **Haut fait** : Ménagerie (les 6, « Ami des bêtes »).

## Aperçus web

`?room=bestiary&best=1` (Bestiaire déjà rempli), `?room=pets&pet=braisillon` (tous les familiers, celui-ci emmené),
`?level=z01_l05&nm=1` (le Cauchemar du Grand Cerf).
