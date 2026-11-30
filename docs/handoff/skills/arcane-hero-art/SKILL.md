---
name: arcane-hero-art
description: Chaîne graphique du héros principal d'Arcane Surge (planche de référence, sprites 16 directions, PixelLab, yeux, volume sculpté, HeroCloak). À utiliser pour retoucher le héros, ses animations ou sa rotation, régénérer des images PixelLab, refaire le volume, ou comparer les rendus par captures.
---

# Arcane Surge — art du héros

Lire d'abord `docs/handoff/03-heros-historique-et-pistes.md`, puis les docs de design 50 à 54.

## Fichiers

| Chemin | Contenu |
|---|---|
| `assets/hero/encapuchonne/vue_0..4.png` | La planche du joueur découpée (64 px de haut ; face, ¾, profil, ¾ dos, dos, tous tournés vers la gauche). Les vues de droite sont des miroirs. |
| `assets/hero/encapuchonne/vue16_1/3/5/7.png` | Vues intermédiaires (22,5°…) générées par PixelLab. |
| `assets/hero/encapuchonne/hero.json` | Manifeste des sprites : 16 vues (0..8 dessinées, 9..15 miroirs `16 − k`), ancres (`hands` : [droite, gauche], `neck`, `back`), planches d'animation (`anim_<nom>.png`, cellules 64 × 72, rangées = vues 0..8, colonnes = images, mains et cou par image). |
| `assets/hero/encapuchonne/pixellab/` | Images PixelLab brutes (`<anim>_<k16>_<i>.png`, `base_<k>.png`, `rotate_<k>.png`), ignorées par Godot. |
| `assets/hero/encapuchonne/volume.json` | Volume sculpté (palette, cubes de surface avec couleur vue par vue). |
| `assets/hero/couvre_chefs/heaume.png` | Heaume dessiné (PixelLab, 5 vues de 32 × 32). |

## Convention des angles (identique partout)

- **Angle de face :** `yaw = PI`.
- **Index de vue :** `k = round((yaw − PI) / (2π / N)) mod N`, avec N = 8 ou 16.
- **Sens de rotation :** quand k augmente, le héros se tourne vers la gauche de l'écran.
- **Repère du modèle :** x vers la droite du héros, y vers le haut, z vers son dos (le héros regarde −z).

## Outils

```bash
python3 tools/hero_vox/carve.py <dossier_aperçus>   # volume.json + vox_rotation.gif + vox_vs_ref.png
python3 tools/hero_anim/eyes.py [--check dossier]    # yeux identiques sur toutes les planches (vues avec visage)
python3 tools/hero_anim/pixellab_sheets.py <dossier_images> [aperçus]  # assemble les planches PixelLab
```

Après tout changement d'image : `godot --headless --path . --import`, puis une sonde de rendu (fiche
`arcane-godot`).

## PixelLab (générateur de pixel art)

- **Clé :** variable `PIXELLAB_API_KEY` (environnement cloud « Arcane-Surge » de Claude ; ailleurs, la mettre dans
  l'environnement). En-tête `Authorization: Bearer $PIXELLAB_API_KEY`, API `https://api.pixellab.ai/v2`, doc dans
  `/v2/llms.txt` et `/v2/openapi.json`.
- **Solde :** `GET /balance`, gratuit. Il restait environ 1 946 générations.
- **Coûts constatés :**
  - rotation 64 px : environ 1 génération ;
  - animation `animate-with-text-v3` en 64 × 64 : environ 1 génération par direction ;
  - objet en 8 directions : 10 à 25 générations ;
  - `/rotate` (angle libre, `direction_change` en degrés entiers) : 1 génération.
- **Limite constatée :** chaque appel redessine l'angle à sa façon, donc des incohérences entre angles. Demander
  l'accord du joueur avant toute série de générations.

## Prototype en jeu

- **Accès :** bouton **Planche** de l'Équipement (`HeroSprite.preview`).
- **Réglages :** `HeroSprite.use_volume` (volume ou planches), `HeroSprite.show_gear` (équipement visible).
- **Code :** `scripts/gfx/hero_sprite.gd` (composition, calques, déformations de pose, couleurs par zones),
  `scripts/gfx/hero_volume.gd` (rendu du volume, cache de 48 angles).
- **Vérification :** captures du jeu (GIF de rotation, planche des 16 angles) **montrées au joueur avant tout push**.
