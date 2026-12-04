# 03 — Le héros : historique, constats, pistes

But du joueur : un héros principal fidèle à sa **planche de référence**, un elfe à capuche en 8 vues (petite cape à
bord violet dentelé, longue cape, tabard à rune, ceinture à boucle d'or, gants, bottes, yeux violets lumineux). Il
doit **tourner comme en 3D** en pixel art, avoir des **animations** (repos, marche, sort, coup reçu, victoire,
défaite) et un **équipement changeable** (armes, casque, armure) qui ne soit jamais fusionné dans le dessin.

## Les essais, dans l'ordre

| # | Approche | Fichiers | Résultat |
|---|---|---|---|
| 1 | **HeroModel** : héros en cubes (33 de haut), rendu pixel art à tout angle (48 pas de 7,5°), poses par squelette, équipement en cubes. | `scripts/gfx/hero_model.gd`, `hero_gear.gd`, doc 45 | Cohérent et animé, mais grossier. Toujours utilisé pour les compagnons et les marchands. |
| 2 | **HeroFine** : mêmes cubes découpés ×2 puis ×4, tête lisse, visage JRPG, puis « style portrait ». | `hero_fine.gd`, doc 50 | Plus fin, mais « tête de ballon », sans le style de la planche. |
| 3 | **HeroCloak** : héros encapuchonné modelé en cubes fins (R = 3) dans l'esprit de la planche, tenue fixe, armes du modèle habituel. | `hero_cloak.gd`, doc 51 | Était le rendu en jeu jusqu'au 2 décembre (remplacé par le retour au classique). Cohérent sous tous les angles, mais « pas fidèle 1:1 » à la planche. |
| 4 | **HeroSprite** : la planche elle-même, en 8 vues (5 + 3 miroirs), équipement en calques, animations par déformation, puis planches d'animation faites main (`gen.py`). | `hero_sprite.gd`, `assets/hero/encapuchonne/hero.json`, doc 52 | Fidèle sous les 8 angles, mais animations pauvres. |
| 5 | **HeroSprite + PixelLab** : animations générées (6 × 9 vues), 16 directions, yeux corrigés. | `tools/hero_anim/*`, planches `anim_*.png` | Jolies images, mais **chaque angle est un dessin séparé** : épaulettes, cape et détails changent d'un angle à l'autre (un angle « roi démon », un autre nécromancien). |
| 6 | **HeroVolume** : volume sculpté automatiquement d'après la planche, puis rendu à tout angle. | `tools/hero_vox/carve.py`, `hero_volume.gd`, `volume.json`, doc 54 | Même personnage partout, mais **« pas beau du tout »** selon le joueur : formes approximatives, couleurs de la planche plaquées sur un volume approché. |

**Depuis le 2 décembre (Codex) :**
- Le jeu est revenu au **héros classique** (HeroModel, apparence du commit `4f21ffe`), voir
  `docs/agents/RETOUR-CLASSIQUE.md`.
- Dans l'Équipement, son mannequin est agrandi, avec des reflets aux yeux et des marques sur la robe (481d3c9).
- Les essais des pistes 4 à 6 (sprites 8 directions, volume jouable, détails) continuent sur `codex/bootstrap`.
  `docs/agents/STATUS.md` fait foi.

## Pourquoi c'est difficile

- **Planche dessinée par une IA.** La grille de pixels est irrégulière (environ 6,25 px d'image par pixel) et les
  8 vues ne concordent pas exactement entre elles. Toute méthode qui part de ces vues hérite de leurs
  désaccords.
- **Génération angle par angle.** Que ce soit PixelLab ou ChatGPT, un générateur d'images réinvente les détails à
  chaque angle : on ne converge pas vers un personnage unique.
- **Sculpture automatique limitée.** Une sculpture tirée de quelques silhouettes donne des volumes trop simples. La
  couleur projetée ne colle bien que près des angles de la planche.

## Pistes pour la suite (de la plus sûre à la plus ambitieuse)

1. **Garder le héros classique en jeu** (choix actuel, cohérent, animé, équipement visible), l'enrichir par petites
   touches validées sur captures, comme les yeux et la robe de l'Équipement.
2. **Sculpter le volume à la main.** Il faudrait un outil qui modélise forme par forme (tête, capuche, cape,
   tabard, bras, jambes) au lieu de la sculpture automatique, avec la planche en calque de contrôle. C'est ce que
   fait HeroCloak, en plus précis. Ensuite, peindre les couleurs par forme, pas par projection.
3. **Un vrai artiste ou un outil 3D.** Un modèle 3D (par exemple Blender, low-poly), rendu en pixel art sous 16
   angles et pour chaque animation, est la méthode standard des jeux du genre (« pré-rendu 3D vers sprites »).
   Avec un fichier .blend ou .vox, le jeu n'aurait plus qu'à lire les images. Ça coûte un artiste ou de l'apprentissage.
4. **PixelLab, mais en un seul appel pour les 8 directions** (`generate-8-rotations-v3` avec les vues de la planche en
   `direction_images`). Plus cohérent que des rotations séparées, mais les animations restent générées vue par
   vue, donc la dérive revient.

## Réglages à connaître

| Réglage | Effet |
|---|---|
| `HeroModel.fine_hero` | Le héros du joueur en mode fin. |
| `HeroModel.cloak_hero` | Le héros encapuchonné (HeroCloak) quand le héros porte la capuche. Désactivé par le retour au classique : vérifier dans le code avant de s'y fier. |
| `HeroTurntable.classic_details` | Détails fins (yeux, robe) sur le mannequin du joueur dans l'Équipement. |
| `HeroSprite.preview` | Le bouton **Planche** de l'Équipement est activé (prototype). |
| `HeroSprite.use_volume` | Le corps du prototype vient du volume (`true`) ou des planches PixelLab (`false`). |
| `HeroSprite.show_gear` | Armes, casque et teintes d'équipement dans le prototype ; coupés pendant le travail sur la rotation. |
| `HeroModel.of_sprite(...)` | Construit le prototype ; `HeroModel.of(...)` construit le héros normal. |
