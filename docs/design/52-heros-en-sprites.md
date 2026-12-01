# 52 — Le héros en sprites (prototype)

Le héros est dessiné d'après la planche de référence du joueur, telle quelle, au lieu d'être modelé en cubes.
C'est un **prototype isolé** : seul l'écran d'Équipement l'affiche, par le bouton **Planche** (en haut à droite du
héros ; **Volume** revient au héros habituel). Le reste du jeu garde `HeroModel`, `HeroCloak` et `HeroFine`, qui ne
seront remplacés qu'une fois ce système validé.

## Données (`assets/hero/encapuchonne/`)

- **Vues** : `vue_0.png` à `vue_4.png`, découpées dans la planche et remises sur leur grille (un pixel de la planche
  = un pixel de l'image, 64 pixels de haut).
- **Manifeste** (`hero.json`). Pour chaque vue :
  - `hands` : [main droite, main gauche] du héros, en pixels de la vue ;
  - `neck` : bas du cou, au centre ; il porte le couvre-chef ;
  - `back` : haut du dos, au centre ; il porte le carquois et le dos.

## Les 8 directions

Une vue par tranche de 45°, selon la convention de `HeroModel` : `k = round((yaw − PI) / 45°) mod 8`. La vue 0 est
de face ; quand l'angle augmente, le héros se tourne vers la gauche de l'écran.

| Vue | 0 | 1 | 2 | 3 | 4 | 5 | 6 | 7 |
|---|---|---|---|---|---|---|---|---|
| Angle | 180° | 225° | 270° | 315° | 0° | 45° | 90° | 135° |
| Le héros regarde | face | ¾ gauche | profil gauche | ¾ dos gauche | dos | ¾ dos droite | profil droite | ¾ droite |
| Image | vue_0 | vue_1 | vue_2 | vue_3 | vue_4 | miroir de 3 | miroir de 2 | miroir de 1 |

**Même personnage dans les 8 vues.** Sur la planche, les vues tournées vers la droite ne collaient pas aux autres : le
¾ dos droit était un second dos, et le profil droit cachait le visage. Elles sont donc remplacées par les miroirs des
vues de gauche. Le corps est symétrique, et les armes sont des calques à part : les deux côtés restent identiques au
pixel près, mains droite et gauche échangées.

Vérifié : à chaque angle, le héros en sprites regarde du même côté que le modèle en volume.

## Équipement : des calques, jamais fusionnés

L'image d'origine n'est jamais modifiée. Chaque héros en reçoit une copie repeinte, et chaque emplacement est un
calque distinct, refait quand la pièce change.

| Emplacement | Calque |
|---|---|
| Arme (main droite), main gauche (bouclier, livre, orbe…) | La pièce du modèle en volume, isolée. Elle est rendue sous le même angle et la même pose, agrandie deux fois au plus proche voisin, contour ramené à un pixel. Elle est épinglée sur l'ancre de la main : devant le corps si la main est du côté de la caméra, sinon seulement là où le corps ne la cache pas. |
| Dos (carquois, ailes, dos cosmétiques) | Pareil, épinglé sur l'ancre `back` : derrière le corps de face, devant de dos. |
| Couvre-chef (casque, cosmétique de tête) | Ce que la pièce ajoute au modèle en volume, épinglé sur `neck`, toujours devant. **Provisoire** : il sera remplacé par des sprites de casques (prompts plus bas). |
| Armure | Teinte du buste (matière de la pièce) et du tabard (sa couleur). |
| Gants, bottes | Teinte des zones des mains et des pieds. |
| Amulette | Teinte du fermoir du col. |
| Charme | Breloque de 3 pixels à la ceinture. |
| Liserés, regard | Couleur de rareté de l'armure (épique et plus) ou du regard ; regard lumineux de la couleur choisie. |

Les zones (étoffe, liseré, regard, fermoir, boucle, peau, gants, bottes, buste, tabard) sont calculées au chargement,
d'après les couleurs et les ancres de chaque vue.

## Poses

Les 6 animations de `HeroModel.ANIMS` passent par le même chemin.

- **Planche d'animation fournie.** Une entrée dans `hero.json` → `anims` :
  `{"sheet": "idle.png", "cell": [l, h], "hands": [vue][image] = [[x, y], [x, y]], "neck": [vue][image]}`. Les
  rangées sont les vues 0 à 4, les colonnes les images ; les vues 5 à 7 en sont les miroirs.
- **Sinon.** La vue de base est déformée : respiration, pas, élan du buste, recul, saut, genou à terre, éclat du coup
  reçu, regard qui s'illumine. Les ancres suivent la déformation, et les armes la pose (poignet, bras).

## Netteté

Aucune interpolation : vues au pixel près, pièces agrandies au plus proche voisin, PNG importés sans perte et sans
mipmaps, affichage en filtre « nearest ».

## Mesures et vérifications

- **Coût.** Construction 10 à 20 ms par équipement, une image environ 5 ms (ordinateur).
- **Test (`tools/ui_smoke.gd`, `_hero_sprite_ok`).** Il vérifie :
  - les angles des 8 vues et les miroirs exacts (mains échangées) ;
  - les mains de chaque vue ;
  - les calques (arme seule, ou arme + main gauche + casque) ;
  - qu'un équipement différent donne une autre image ;
  - les 6 animations ;
  - que l'image d'origine reste intacte ;
  - que le bouton de l'Équipement affiche bien le prototype.
- **Vérifié en jeu (web).** Bascule Volume/Planche, rotation au doigt et retrait du casque (la capuche revient).

## Limites du prototype

- **Mains.** Mesurées sur la planche à ±1 pixel. La planche d'origine n'a pas une grille régulière (≈ 6,25 pixels
  d'image par pixel) : quelques détails fins (doigts) se perdent au découpage. Une planche propre sur une grille
  exacte (prompt 0) règle les deux.
- **Animations déformées.** Les bras ne bougent pas, et une arme levée part de la main au repos. Les planches
  d'animation (prompts 1 à 6) donneront les vraies poses et leurs ancres.
- **Casques et armes.** Ils restent en volume, agrandis deux fois, donc plus grossiers que le corps (prompt 7 pour les
  casques).

## Prompts pour ChatGPT (images)

Joindre à chaque fois la planche de référence. Ne demander que les vues tournées vers la **gauche** : le jeu fait les
miroirs. Une image par animation et par direction. Il faut refaire une image dès que la tenue change d'une image à
l'autre.

**Directions** (remplacer `{DIRECTION}`) :

1. `front view, facing the viewer`
2. `three-quarter front view, body turned 45° toward the LEFT side of the image`
3. `side view (profile), facing the LEFT side of the image`
4. `three-quarter back view, body turned away from the viewer, 45° toward the LEFT side of the image`
5. `back view, facing away from the viewer`

### Prompt 0 — planche propre (recommandé en premier)

```
Use the attached image as the exact character reference: same hooded elf, same proportions, same palette,
same outfit (pointed hood, ears out, capelet with violet trim and gold clasp, long cape with jagged violet hem,
tunic, violet tabard with rune, leather belt with square gold buckle, dark gloves, boots, glowing violet eyes).
Redraw it as a clean pixel-art turnaround: 5 views in ONE row, left to right: front view; three-quarter front
view turned 45° toward the left; side view facing left; three-quarter back view turned 45° toward the left;
back view.
Strict rules:
- Perfectly regular pixel grid: every pixel-art pixel is exactly 6×6 image pixels.
- The character is exactly 64 pixel-art pixels tall in every view, feet on the same baseline, same scale.
- Each view centered in an equal-width cell, with empty space between views.
- Hard-edged pixel art: no anti-aliasing, no blur, no soft shading, no glow halo, 1-pixel dark outline.
- Arms relaxed at the sides, both hands as closed fists, EMPTY (no weapon, no item).
- Flat pure magenta #FF00FF background, no ground, no shadow, no text, no labels.
```

### Prompts 1 à 6 — planches d'animation (modèle)

```
Use the attached image as the exact character reference (same hooded elf, same proportions, palette and
outfit, same pixel size). Create a pixel-art animation strip: {ANIMATION}, {N} frames in ONE horizontal row,
left to right, {DIRECTION}.
Strict rules:
- Same pixel size as the reference: the character is about 64 pixel-art pixels tall; same scale in every frame.
- Feet on the same baseline in every frame (except jumps); the character stays in place (no travel).
- Equal-width cells, character centered in its cell, nothing crossing into another cell.
- Hard-edged pixel art: no anti-aliasing, no blur, no motion blur, no glow halo, 1-pixel dark outline.
- Hands EMPTY: no weapon, no shield, no staff, no book, no quiver, no helmet. The RIGHT hand is a closed fist
  as if gripping a handle; the LEFT hand too, unless the frame says otherwise. Hood always up.
- The outfit is identical in every frame; only the pose changes.
- Flat pure magenta #FF00FF background, no ground, no shadow, no text, no frame numbers.
Frames: {FRAMES}
```

| # | {ANIMATION} | {N} | {FRAMES} |
|---|---|---|---|
| 1 | `idle breathing loop` | 4 | `1 neutral stance; 2 inhale, shoulders 1 pixel higher, cape hem sways; 3 exhale, head and shoulders 1 pixel lower; 4 back to neutral` |
| 2 | `walk cycle in place` | 8 | `1 right foot forward, contact; 2 down; 3 passing; 4 up; 5 left foot forward, contact; 6 down; 7 passing; 8 up. Arms swing opposite to the legs, cape trails slightly` |
| 3 | `spell cast` | 7 | `1 wind-up, leaning back, right fist at the shoulder; 2 right arm rising; 3 right arm thrust forward and up, left hand open toward the front, eyes glowing brighter; 4 hold; 5 hold, cape blown back; 6 arm coming down; 7 neutral` |
| 4 | `hit reaction` | 5 | `1 recoil backward, head snapped back, arms flung out; 2 off balance; 3 recovering; 4 almost neutral; 5 neutral` |
| 5 | `victory` | 7 | `1 slight crouch; 2 jump up; 3 right fist raised high above the head; 4 top of the jump; 5 landing, fist still raised; 6 triumphant pose; 7 hold` |
| 6 | `defeat` | 7 | `1 stagger; 2 knees buckle; 3 drop to one knee; 4 right fist planted on the ground as if leaning on a weapon; 5 head bowed; 6 hold; 7 hold` |

### Prompt 7 — couvre-chefs (un par type)

```
Using the attached character as the scale reference, draw ONLY a {HEADGEAR} as a separate pixel-art sprite,
5 views in ONE row, left to right: front; three-quarter front turned 45° toward the left; side view facing
left; three-quarter back turned 45° toward the left; back. It is worn over this character's hood (the hooded
head is about 20 pixel-art pixels wide): no head, no face, no character, only the headgear. Same pixel size,
palette style and 1-pixel dark outline as the reference, hard edges, no anti-aliasing, equal-width cells, flat
pure magenta #FF00FF background, no text.
```

`{HEADGEAR}` : `closed great helm` (heaume), `crown` (couronne), `wide-brimmed hat` (chapeau), `face mask`
(masque), `headband` (bandeau), `pharaoh nemes headdress` (némès).

### Intégration des images reçues

Les images reçues sont traitées ainsi, puis vérifiées avec la planche de contrôle (8 vues × équipements × 6
animations) :

1. Découpage, puis remise sur la grille (vote par pixel).
2. Fond magenta retiré.
3. Pieds alignés.
4. Mains et cou mesurés image par image.
5. Ancres inscrites dans `hero.json`.

## Suite : PixelLab

**Fait (30/11/2026).** 40 générations dépensées :
- rotation 8 directions depuis `vue_0` (essai, non intégrée : les vues dessinées restent la référence) ;
- 6 animations × vues 0 à 4 (`animate-with-text-v3`, une génération par vue), assemblées par
  `tools/hero_anim/pixellab_sheets.py` (ancres suivies image par image ; magie du sort ramenée au violet du
  nécromancien) ; sort et marche des vues 0 et 4 refaits une fois ;
- heaume : face en `create-image-pixflux` 32 × 32, puis rotation 8 directions →
  `assets/hero/couvre_chefs/heaume.png` (vues 0 à 4), posé sur `neck` par `HeroSprite` à la place de la pièce
  du modèle en volume. Les autres couvre-chefs restent ceux du modèle en volume.

Limites connues : marche peu marquée de face et de dos, recul faible au coup reçu, couleurs du heaume fixes (pas de matière ni de rareté). Les planches PixelLab ont des cellules de 64 × 72 (celles de 48
rognaient la magie et les poses larges). Un couvre-chef en 5 vues sur
une seule image (`create-image-bitforge`) échoue : PixelLab dessine des personnages. L'objet en 8 directions
coûte 10 à 25 générations.

### Plan d'origine

- **Clé.** La clé est dans la variable `PIXELLAB_API_KEY` de l'environnement Arcane-Surge, qui autorise
  `api.pixellab.ai`. La doc est dans `https://api.pixellab.ai/v2/llms.txt` et `/v2/openapi.json`.
- **Budget.** Environ 40 générations gratuites. Rotation en 8 directions ≈ 1 génération en 64 px ; animation v3 ≈ 1
  génération par direction en 64 × 64.
- **Ordre.**
  1. `GET /balance` (gratuit).
  2. Une rotation depuis `vue_0`, montrée au joueur.
  3. Une animation (sort, de face), montrée au joueur.
  4. Le reste par lots : 6 animations × vues 0 à 4.
  5. Les couvre-chefs.
- **Intégration.** Planches `anim_<nom>.png` (rangées = vues, colonnes = images, cellules 48 × 72, pieds sur la
  dernière rangée). Mains et cou mesurés image par image dans `hero.json`, comme `tools/hero_anim/gen.py` le fait pour
  la vue de face.

## Épreuve de marche à huit vues

La planche d’essai utilise les cinq vues dessinées de la référence, de face à dos par la gauche. Elle articule
les avant-bras et les bottes sur huit poses communes. Les trois angles de droite sont des miroirs décalés de
quatre poses (`mirror_phase`), avec les mains échangées. Ce décalage garde le même pied d’appui en tournant le héros.
De face, les bottes suivent chacune un axe fixe. L’appui alterne et la botte levée monte jusqu’à quatre pixels.
Le buste reste centré et les avant-bras jouent en opposition aux jambes. Sous la ceinture, les pans de l’ourlet
et le tabard suivent le pas avec un décalage entre eux et la moitié de l’amplitude de l’essai précédent.
Les rangées sont les vues, les colonnes les poses, sur des cellules de 64 × 72. Le manifeste d’épreuve liste
les ancres des deux mains, du cou et du dos pour chaque pose.

Après l’import Godot, lancer depuis la racine du dépôt avec un dossier de données de test isolé.

```bash
trial_dir="$(mktemp -d)"
python3 tools/hero_anim/walk_trial.py "$trial_dir"
XDG_DATA_HOME="$trial_dir/data" XDG_CONFIG_HOME="$trial_dir/config" XDG_CACHE_HOME="$trial_dir/cache" \
  godot --headless --path . --script res://tools/hero_anim/walk_trial.gd -- "$trial_dir"
```

La sonde charge la planche en mémoire aux huit angles correspondants du prototype 16 directions et rend le corps
seul puis l’équipement composé. Le carquois est testé isolément, car la cape peut le masquer. Les rendus et le
manifeste sont écrits dans le dossier d’essai. Le décalage des miroirs s’applique aux planches qui le déclarent.

## Épreuve de repos et de sort à huit vues

Les huit angles réutilisent les pixels de référence. Au repos, le héros et son équipement sont immobiles.
La planche de repos a cinq rangées dessinées et trois miroirs. Le sort a
huit rangées dessinées pour conserver la main qui lance le sort à droite du personnage. Le bras droit arme
le geste, se tend, tient la pose un instant puis revient au repos. Les sept images suivent le rythme de
`HeroModel.ANIMS`. Le bâton est rendu sur son calque et suit la main droite.

Pour le repos dessiné, les calques d’équipement gardent leur orientation et suivent les ancres fixes de la
planche. Les quatre cellules répètent la même image pour conserver le format des planches. La sonde exige
l’identité des quatre rendus, avec et sans bâton, aux huit angles.

Après l’import Godot, lancer depuis la racine du dépôt.

```bash
trial_dir="$(mktemp -d)"
python3 tools/hero_anim/pose_trial.py "$trial_dir"
XDG_DATA_HOME="$trial_dir/data" XDG_CONFIG_HOME="$trial_dir/config" XDG_CACHE_HOME="$trial_dir/cache" \
  godot --headless --path . --script res://tools/hero_anim/pose_trial.gd -- "$trial_dir"
```

La sonde rend les 88 poses avec et sans bâton. Lors de l’épinglage, le calque voxel est rendu avec une marge
avant d’être recadré et placé dans la main. La sonde compare son emprise à celle d’un rendu de référence élargi,
puis vérifie qu’il tient dans le cadre final. Ce contrôle couvre la pointe coupée sur les poses 3 à 5 de
trois-quarts et de profil. La sonde vérifie aussi le raccord de silhouette avec le repos et la présence du calque
près de l’ancre pendant le geste. Les planches servent à la revue du prototype.

Le champ facultatif `right_wrist_pitch_offset` règle la rotation par vue et par pose. Sur la pose 3, il redresse
le bâton de six degrés en trois-quarts gauche et de profil gauche. La sonde vérifie la gemme à la pose 3 aux
huit angles et sur les poses 3 à 5 des cinq nouvelles vues. La marge gauche minimale de six pixels est vérifiée
sur les deux vues latérales validées.

## Revue des trois animations ensemble

Générer les deux jeux de planches dans le même dossier avec `walk_trial.py` et `pose_trial.py`, puis appeler
`pose_trial.gd` avec `-- <dossier> --with-walk` et des répertoires XDG isolés. La sonde charge les trois
animations dans la même instance de Godot et produit 152 poses avec et sans bâton aux huit angles.

Le manifeste du sort déclare ses images de début et de fin dans `static_equipment_frames`. L’équipement y
reprend l’orientation neutre sur les mêmes attaches qu’au repos. La sonde exige un raccord au pixel près,
bâton compris, à ces deux extrémités. Les images centrales du sort gardent leurs rotations de poignet.

Les planches de revue déclarent aussi les pixels de peau dans `skin_pixels` pour chaque vue et pose. Les ombres
du nez et de la mâchoire utilisent la palette de peau du personnage. Les coordonnées suivent le visage lors
des déplacements et sont retournées avec les vues en miroir. Les yeux et la capuche gardent leurs masques.
