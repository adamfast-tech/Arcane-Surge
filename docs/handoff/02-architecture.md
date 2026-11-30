# 02 — Architecture

## Moteur et réglages

- **Moteur :** Godot **4.7.2**. Rendu `gl_compatibility` (WebGL 2), écran 720 × 1280, portrait, étirement
  `canvas_items` / `expand`. Filtre de texture par défaut : plus proche voisin (pixel art).
- **Scène et autoload :** scène principale `scenes/main.tscn`, script `scripts/main.gd` (navigation entre écrans,
  paramètres d'URL de prévisualisation). Un seul autoload : `Audio` (`scripts/core/audio.gd`).
- **Export :** préréglage « Web » (`export_presets.cfg`) vers `build/web/`. Le filtre d'inclusion embarque `*.json` ;
  `tools/`, `docs/` et `build/` en sont exclus.
- **Code :** tout le code est en **GDScript** et tous les commentaires sont en **français**. Les dessins (icônes,
  portraits, décors, sprites) sont presque tous générés par code, en pixel art.

## Dossiers

| Dossier | Contenu |
|---|---|
| `scripts/core/` | Profil et sauvegarde (`profile.gd`, gros fichier central), `cloud.gd` (Supabase), `game_data.gd` (chargement des JSON), `story.gd`, `dialogues.gd`, `player_look.gd` (apparence), `ui_theme.gd`, sons (`snd.gd`, `audio.gd`, `spell_audio.gd`), `updater.gd`. |
| `scripts/battle/` | Combat : simulation (`sim.gd`, `BattleSim`), `unit.gd`, `terrain.gd`, `portal.gd`, IA des bots (`bot_brain.gd`), effets (`spell_fx.gd`, `shot_fx.gd`, `spell_recipe.gd`), arène 3D (`arena_3d.gd`, `terrain_view.gd`), héros en combat (`caster_vox.gd`). |
| `scripts/gfx/` | Art généré : `hero_model.gd` (héros en cubes, rendu pixel art à tout angle, poses), `hero_fine.gd` (cubes ×4), `hero_cloak.gd` (héros encapuchonné, actuel), `hero_gear.gd` (équipement sur le modèle), `hero_sprite.gd` (prototype en sprites), `hero_volume.gd` (prototype en volume), `item_art.gd`, `portrait_art.gd`, `pet_art.gd`, `room_art.gd`, `world_art.gd`, `story_art.gd`, `fx_art.gd`, `icons.gd`, `sprite_atlas.gd`. |
| `scripts/ui/` | Écrans : `hub_screen`, `equipment_screen` (bouton Planche), `forge_screen`, `armory_screen`, `library_screen`, `skill_tree_screen`, `meditation_screen`, `circle_screen`, `map_screen`, `tower_screen`, `bestiary_screen`, `pets_screen`, `options_screen`, `save_screen`, `login_screen`, `creation_screen`, `dialogue_screen` + `cine_stage` (cinématiques), `hero_turntable` (héros qu'on fait tourner). |
| `data/` | JSON du jeu : `items.json` (260 objets, runes, raretés, `class_gear`), `spells.json`, `units.json`, `party.json` (classes, races, compagnons), `levels/`, `dialogues/`, `skill_trees/`, `progression.json`, `shop.json`, `cosmetics.json`, `challenges.json`, `echoes.json`, `bestiary.json`, `pets.json`, `race_trees.json`, `build.json` (version, écrit par la CI). |
| `assets/` | Images importées (titre, héros encapuchonné : planche, vues, planches d'animation, `volume.json`, archive PixelLab), sons. |
| `tools/` | Outils de développement (voir la fiche `arcane-godot`). |
| `docs/` | `GDD.md`, `design/00…54` (un document par système, à jour), `supabase/` (SQL), `mockups/`, `art/`, `sprites/`, `handoff/` (ce dossier). |
| `tmp_probe/` | Scripts de sonde jetables (rendus, mesures). **Exclu de git** par `.git/info/exclude`. |

## Outils (`tools/`)

- **`ui_smoke.gd`** : test de fumée de toute l'interface et des systèmes. Il doit afficher « OK smoke ». Environ
  8 minutes. Lancé aussi par la CI.
- **`sim_cli.gd`** : simulation d'équilibrage d'un niveau (`--level=z01_l08 --runs=3`).
- **`export_sprites.gd`, `item_sheet.gd`, `room_sheet.gd`, `cast_all.gd`** : planches de contrôle.
- **`audio/`** : `synth.py`, `sfx_bank.py`, `music.py`, `voices.py`, qui fabriquent tous les sons (docs/design/43).
- **`cine/`, `cine_cues.py`, `dialogue_format.py`** : cinématiques et dialogues.
- **`hero_anim/`** : pipeline des sprites du héros :
  - `gen.py` : animations faites main de la vue de face, abandonné ;
  - `pixellab_sheets.py` : assemble les planches PixelLab ;
  - `eyes.py` : yeux identiques partout ;
  - `to16.py` : passage à 16 vues ;
  - `k16_colors.py` : palette des vues générées.
- **`hero_vox/carve.py`** : sculpture du héros en volume d'après la planche, voir docs/design/54.

## Paramètres d'URL (prévisualiser sans jouer)

| URL | Effet |
|---|---|
| `?level=z01_l10` (`&solo=1`) | Accès direct à un combat. |
| `?scene=z01_l10_outro` | Une scène de dialogue. |
| `?room=equipment` (`&gear=1`, `&who=brann`, `&card=1`) | L'Équipement. Existent aussi `room=forge&tab=fusion`, `room=hub`, `room=map&zone=3`, `room=tower`, `room=library&tab=…`, `room=armory`, `room=meditation`, `room=circle`, `room=skills`, `room=options`, `room=quests`, `room=bestiary`, `room=pets`. |
| `&prog=14`, `&lvl=40`, `&class=archer`, `&cos=corsaire`, `&hour=21`, `&pet=…` | Progression, niveau, classe, cosmétiques, heure, familier simulés. |

## Données de sauvegarde (`Profile.data`)

Le profil est un dictionnaire JSON :

- **joueur :** `player` (niveau, xp, classe, race, look) ;
- **objets :** `inventory`, `equipped`, `runes` ;
- **monnaies :** `gold`, `materials` ;
- **compagnons :** `companions` (niveau, classe, équipement de chacun) ;
- **monde :** `story`, `shop` (avec `seed`), `settings`…

Il est sauvé en local dans `user://`, et en ligne dans Supabase quand on est connecté. Fusion : la version qui a le
plus de progression gagne, sinon la plus récente (`Cloud.prefer_remote`).
