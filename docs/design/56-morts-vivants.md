# 56 — Morts-vivants qui se battent à leur manière

Quatre invocations du Nécromancien ont leur propre comportement (`brain` dans `data/units.json`, `scripts/battle/undead.gd`).
Il vaut partout où elles apparaissent : Légion des morts, Nécropole, Jour des morts.

| Unité | Déplacement | Durée | Attaque |
|---|---|---|---|
| Chevalier de la mort | 1,1 (moitié d'un squelette), 35 % pendant un coup | sans limite | coup d'épée toutes les 1,1 s : ×1,7 à tous les ennemis à moins de 1,6 m, ±80° devant lui ; trois gestes en boucle |
| Liche | immobile | 10 s | toutes les 1,7 s, un sort du Nécromancien à 40 % (taille, rayon, dégâts, durée) sur le groupe le plus serré à moins de 6,5 m ; âmes entre deux ; répare la Barrière de 2 PV par seconde (`mend`) |
| Archer squelette | immobile | 5 s | une flèche toutes les 0,8 s environ, portée 5,5 m, dégâts à l'arrivée ; ils se répartissent les cibles |
| Abomination | 1,1, à travers les petits ennemis | sans limite | langue de 3,2 m (20 % du terrain) : ramène un seul ennemi, le mâche (6 bouchées à ×0,7), l'avale ou le recrache |

- L'Abomination regagne 2,5 % de ses PV par bouchée et 6 % par proie avalée. Boss, runes et cibles fixes sont mordus à distance sans être déplacés.
- Chevalier et Abomination restent en place contre un boss, une tour ou le Nexus (`siege`) au lieu de se dissiper au premier coup.
- `wake` : entrée en scène, pendant laquelle l'unité n'agit pas ; `life` ne compte qu'ensuite. La dernière seconde, elle tremble et pâlit.
- Un ennemi pris (`held_t`) ne marche pas, n'attaque pas, ne lance rien.

## Rendu

- `billboard_atlas.gdshader` : ces corps, plus hauts, écrivent la profondeur d'un corps debout (code + 100) ; sinon leur tête passe derrière un portail situé dans leur dos.
- `scripts/battle/undead_view.gd` : image d'après `act` / `act_t`, croissant de lame (mode 38 de `spell_ground.gdshader`), langue, flèches, fin de vie.
- `scripts/battle/mini_fx.gd` : un sort de la Liche rejoue la scène du Nécromancien dans un repère à 40 %, sans caméra, pénombre ni voile de lumière. Répertoire : `Undead.BOOK` (scènes qui ne dépendent pas de la position des ennemis).
- Sprites : `tools/undead/` modèle chaque créature en volume et la rend en pixels. `cd tools/undead && python3 build.py [chevalier liche archer abomination squelette goule spectre golem colosse]` écrit `assets/sprites/undead/*.png` ; `SpriteAtlas` les découpe (`sheet` : largeur d'une image, `rows` : nombre d'angles).
- Angles : une ligne de la planche par angle, une colonne par pose ; `CELLS` ne garde que les poses utiles sous chaque angle. Liche, Archer et Abomination en ont huit (un tous les 45°), le Chevalier cinq (face, profil, dos trois quarts droit, dos, dos trois quarts gauche).
- Troupe (`SOLDIERS` dans `undead_view.gd`) : Squelette, Goule, Spectre, Golem d'os et Colosse d'os gardent les règles de combat communes, mais ont les mêmes planches à huit angles et dix poses (garde, six de marche, élan, coup, retour). Le coup est calé sur l'attente d'attaque (`atk_cd`) ; `Unit.aim` donne la direction de l'ennemi frappé.
- Atlas (`sprite_atlas.gd`) : les images sont rangées de la plus haute à la plus basse sur 1024 px de large, hauteur au multiple de 64 (1024×1728, 6,75 Mo, au lieu de 512×4096, 8 Mo, avec près de 400 images de plus). Limite à respecter : 4096 px de haut.
- La troupe s'oriente par tiers à chaque image (`_turnstile`) : une foule de 80 squelettes coûte environ 0,36 ms par image sur la machine de test.
- `tools/undead/look.py` : planche de contrôle agrandie d'un modèle ; `bones.py` : crâne et griffes communs.
- Orientation (`_wanted`, `_turn` dans `undead_view.gd`) : ils naissent face au joueur, puis pivotent cran par cran (0,05 s) vers leur cible. L'Abomination marche de dos, chasse de profil pour que sa langue reste visible, et mâche de trois quarts face.
