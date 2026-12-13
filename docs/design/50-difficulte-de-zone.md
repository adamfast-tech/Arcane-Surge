# 50 — Difficulté de zone, Cauchemars de zone, niveaux secrets

> Code : `scripts/core/profile.gd` (section « difficulté de zone »), `scripts/ui/map_screen.gd` (badge et menu),
> `scripts/battle/sim.gd` (`power`). Niveaux secrets : `data/levels/zNN_s01.json`.

## 1. Deux réglages distincts

- **Difficulté globale** (Options, bouton du hub) : inchangée, de Facile à Impossible. Elle s'applique à toutes les
  zones dont le joueur n'a pas choisi la difficulté, donc aux nouveaux niveaux de l'histoire.
- **Difficulté de zone** (Carte, badge en haut à droite) : choisie zone par zone. Elle ne touche que cette zone ;
  les autres gardent la leur, ou suivent la globale tant que le joueur n'y a rien choisi.
  - Le badge affiche « GLOBALE » + la difficulté (la zone suit la globale) ou « ZONE » + la difficulté choisie.
  - Le menu propose « Globale » puis toute l'échelle, avec les étoiles gagnées et ce qui débloque chaque cran.
- On peut donc alterner : histoire en Normal, et « grind » d'une zone finie en Difficile ou en Cauchemar,
  sans jamais tomber sur un nouveau niveau trop dur.

## 2. L'échelle d'une zone

Facile · Normal · Sérieux · Difficile · Ça va pas non !? · Impossible · Cauchemar I à V.

- Facile et Normal sont toujours ouverts. Chaque cran au-dessus s'ouvre en **battant le boss de la zone au cran
  d'avant** (difficulté globale ou de zone, peu importe : c'est la difficulté effective du combat qui compte).
- Sauvegardes d'avant : un boss déjà battu compte comme battu à la difficulté globale du moment.
- **Rejouer la zone entière** : au-delà de Normal choisi pour la zone, chaque niveau demande le précédent gagné
  dans cette difficulté (le 1er est ouvert). Le boss n'est donc atteint qu'après la zone complète.
- **Étoiles propres à chaque difficulté** (`diff_levels`) : la carte montre celles de la difficulté choisie ;
  les étoiles de l'histoire (`levels`) ne bougent pas et servent toujours à la progression.

## 3. Effets

| Cran | Ennemis | Butin |
|---|---|---|
| Facile à Impossible | vitesse, attaque, PV du boss et du Nexus × 0,75 à 3 (comme la globale) | coffres × difficulté (3 au plus), rareté en hausse |
| Cauchemar I à V | comme Impossible, puis PV et attaque × 1,35 / 1,8 / 2,4 / 3,2 / 4,3 (boss et Nexus compris) | rareté minimale rare (I, II) puis épique (III à V) ; chance de légendaire 0 / 3 / 6 / 10 / 15 % |

- L'XP suit la difficulté, plafonnée à ×3 (Impossible et Cauchemars).
- La vitesse des ennemis reste celle d'Impossible dans les Cauchemars (`power` ne change que PV et attaque).
- Écran de victoire : « Difficulté de zone débloquée : … » et « Niveau secret découvert : … ».

## 4. Niveaux secrets

Un par zone (`zNN_s01`, numéro « N-S », type « Secret », médaillon étoile dorée), invisible sur la carte tant qu'il
est fermé. **Ouvert en battant le boss de la zone en Difficile** (champ `secret` du niveau) ; le menu de difficulté
signale le cran qui l'ouvre.

- Contenu : le terrain et les mécaniques du niveau 9 de la zone, toutes les créatures de la zone (poids moyens des
  niveaux 1 à 9), 15 % de budget en plus, niveau du lieu +4 par rapport au 9.
- Hors de l'histoire : pas dans `index.levels`, donc sans effet sur le prochain niveau ni sur la Tour.
- Calibrage (`sim_cli`, IA) : 3-S gagné 2 fois sur 2 (comme le 3-9), un peu plus long.

| Zone | Niveau secret |
|---|---|
| 1 | Le Bosquet Oublié |
| 2 | La Fosse aux Ambres |
| 3 | Le Tertre Englouti |
| 4 | La Crypte du Givre |
| 5 | Le Mirage Inversé |
| 6 | La Forge Écarlate |
| 7 | La Bibliothèque Noyée |

## 5. Plus tard

Butin spécial des Cauchemars de zone (cosmétiques uniques, objets propres aux boss) : à définir.
Le Cauchemar de boss existant (docs/design/49) reste à part : il se lance depuis les Archives et suit la difficulté globale.
