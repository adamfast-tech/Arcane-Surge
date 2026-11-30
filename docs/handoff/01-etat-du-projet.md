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

## État exact du code (fin de conversation)

- **Branche :** `claude/trusting-carson-4r7v7e`. C'est la branche par défaut du dépôt : chaque push déploie le
  site.
- **Commits locaux pas encore poussés** à la fin de cette conversation (ils seront poussés avec ce dossier si tu dis
  « go ») :
  - b30de29 : yeux réappliqués sur les vues 16 directions ;
  - 03b146e : outil de sculpture `tools/hero_vox/carve.py` ;
  - cc545c5 : héros en volume branché dans le prototype (`HeroVolume`, `use_volume = true`).
- **Ce que le joueur voit en jeu** (hors bouton Planche) : le héros encapuchonné **HeroCloak**, en cubes fins.
  C'est le rendu par défaut partout, validé à l'époque. Le bouton **Planche** de l'Équipement montre le prototype :
  - `HeroSprite.use_volume = true` : le volume sculpté ;
  - `HeroSprite.use_volume = false` : les sprites PixelLab en 16 directions ;
  - `HeroSprite.show_gear = false` : les armes et les teintes d'équipement sont masquées pendant le travail sur la
    rotation.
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

1. **Le héros.** Choisir la voie, voir `03-heros-historique-et-pistes.md`. Recommandation : garder HeroCloak en
   jeu, et soit améliorer le volume (le sculpter à la main plutôt qu'automatiquement), soit revenir aux sprites
   16 directions avec un vrai artiste.
2. **Animations par classe**, en commençant par le nécromancien, avec ses armes (bâton, baguette, sceptre, faux,
   dague).
3. **Armes en pixel art** cohérentes avec le corps, en second temps.
4. **Repasser `show_gear` à `true`** quand le corps est validé.
