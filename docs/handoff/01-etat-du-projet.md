# 01 — État du projet

## Le jeu

Arcane Surge est un jeu mobile et web de fantasy : tu lances des flux d'invocations à travers des portails
runiques pour détruire le Nexus ennemi, avec deux compagnons bots.

- **Contenu :** 7 zones de 10 niveaux, 7 classes jouables, 8 races, une histoire à choix (actes 1 à 7), des
  cinématiques.
- **Systèmes :** équipement, runes et Forge, Armurerie, Tour des Échos, défis et hauts faits, bestiaire, familiers.
- **En ligne :** https://adamfast-tech.github.io/Arcane-Surge/
- **Description complète :** `README.md` et `docs/GDD.md`. Un document par système dans `docs/design/` (00 à 54).

## Ce qui a été fait dans cette conversation (dans l'ordre)

1. **Plantage sur iPhone** en spammant des sorts (Gharok, z02_l10). Le moteur recompilait des shaders en boucle.
   Corrigé : `SpellFx` garde le matériau d'origine (`keep_materials`), et le fondu des textes de dégâts se fait par
   paliers (commit 8c1711b).
2. **+50 000 or** ajoutés à la sauvegarde en ligne, par SQL. Effet de bord : la boutique s'est re-tirée. Corrigé
   avec une graine de boutique fixe par profil, `Profile.shop_seed()` (commit 4f21ffe).
3. **Héros plus détaillé.** Voir `03-heros-historique-et-pistes.md` : ×2, ×4, visage adouci, style portrait, tête
   moins ronde, puis direction artistique « encapuchonné » d'après ta planche de référence (8 vues d'un elfe à
   capuche).
4. **Optimisation du héros fin :** rendu 2,5× plus rapide, construction 2,5× plus rapide (commit bcd53fd).
5. **Prototype « héros en sprites »** (bouton **Planche** de l'Équipement), d'après ta planche :
   - équipement en calques séparés, 8 puis 16 directions ;
   - animations générées par **PixelLab** (une deuxième session Claude avait la clé) ;
   - yeux redessinés pour être identiques partout (`tools/hero_anim/eyes.py`).
6. **Équipement par classe** (`docs/design/53-equipement-par-classe.md`). Chaque classe ne porte que certaines
   formes d'objets : un nécromancien porte bâton, baguette, sceptre, faux ou dague, pas de hache. Les objets
   **déjà portés restent portés** (ton choix 3). Le butin tombe 3 fois sur 4 pour ta classe. La table est dans
   `data/items.json` → `class_gear`.
7. **Pause en fin d'animation** dans l'Équipement : 0,15 s (1 s pour la défaite) au lieu de 0,7 s.
8. **Constat :** les vues PixelLab ne concordent pas d'un angle à l'autre (épaulettes, cape…). Décision : l'option 2,
   un **héros en volume** sculpté d'après la planche (`docs/design/54-heros-en-volume.md`). Le prototype est
   branché dans le bouton **Planche**. Ton avis : « pas beau du tout ». Il n'est donc **pas validé**.

## État exact du code (mis à jour le 4 décembre 2026)

> **Source de vérité.** Depuis le 1er décembre, Codex travaille aussi sur le projet. Son état vérifié le plus récent
> est dans `docs/agents/STATUS.md` (branche `codex/bootstrap`), et il **prime** sur ce paragraphe. Les règles
> communes aux deux agents sont dans `AGENTS.md`, `CLAUDE.md` et `docs/agents/WORKFLOW.md` (sur
> `codex/bootstrap`).

- **Branche de production :** `claude/trusting-carson-4r7v7e`. C'est la branche par défaut du dépôt : chaque push
  déploie le site. Tête au 4 décembre : `481d3c9`, en ligne, CI verte.
- **Ce que le joueur voit en jeu : le héros classique.** Au commit 8bc8931, Codex a fait revenir l'apparence des
  héros et des cosmétiques à celle du commit `4f21ffe`, c'est-à-dire d'avant HeroFine et HeroCloak. Cause et
  décision : `docs/agents/RETOUR-CLASSIQUE.md`. Les essais du « pixel art 3D » se préparent désormais sur une
  branche secondaire et ne sont publiés qu'après validation.
- **Équipement (481d3c9, validé par le joueur) :**
  - mannequin agrandi (`px_scale` 8, scène de 340 px) ;
  - reflets fins sur les yeux lumineux et petites marques sur la robe, dessinés en 4 fois plus fin
    (`HeroTurntable.classic_details`, `HeroModel._render_classic`) ;
  - seulement sur le mannequin du joueur.
- **Branche d'essai `codex/bootstrap`** (séparée, ni fusionnée ni publiée sans l'accord du joueur) :
  - sprites 8 directions consolidés (marche, repos, sort, calques d'équipement) ;
  - nécromancien en volume jouable en arène ;
  - épreuves de détails du visage et de la tenue (`docs/art/equipement/`).
- **Encore dans le code mais plus affichés par défaut :** HeroCloak, HeroFine, le prototype **Planche**
  (`HeroSprite`, `HeroVolume`, `use_volume`, `show_gear`). Voir `03-heros-historique-et-pistes.md`.
- **Test complet** (`tools/ui_smoke.gd`) : il passe (« OK smoke »).
- **PixelLab :** la clé est dans la variable `PIXELLAB_API_KEY` de l'environnement cloud « Arcane-Surge ». Il reste
  environ 1 946 générations. La session PixelLab est arrêtée. Les images brutes sont archivées dans
  `assets/hero/encapuchonne/pixellab/`, ignorées par Godot grâce à `.gdignore`.

## Ta sauvegarde

- Classe nécromancien, niveau 23, puissance 893.
- Équipé de la Hache du Serment Brisé +5 (gardée grâce à la règle « déjà porté »), d'un heaume, d'une cuirasse et
  d'un carquois.
- La sauvegarde est en ligne (Supabase, table `arcane_saves`). L'historique garde les 5 dernières versions.

## À décider ou à faire ensuite

1. **Le héros.** Production : le héros classique, détaillé dans l'Équipement. La direction artistique du
   « pixel art 3D » reste ouverte. Les essais sont sur `codex/bootstrap`, voir `docs/agents/TASKS.md` et
   `03-heros-historique-et-pistes.md`. Rien ne passe en production sans validation sur captures.
2. **Animations par classe**, en commençant par le nécromancien, avec ses armes (bâton, baguette, sceptre, faux,
   dague).
3. **Armes en pixel art** cohérentes avec le corps, en second temps.
4. **Repasser `show_gear` à `true`** quand le corps est validé.
