# 04 — Règles de travail (à respecter par tout assistant)

## Communication

- **Ton :** réponses **en français**, courtes et denses, sans préambule ni remplissage, sans compliments ni
  excuses. La réponse vient en premier.
- **Question ambiguë :** poser **une** question courte plutôt que deviner longuement.
- **Ce qui n'a pas été fait :** le dire honnêtement (test non lancé, défaut connu).
- **Preuves en images :** montrer des captures ou GIF **rendus par le jeu** avant de demander une validation.

## Git et mise en ligne

- **Branche :** `claude/trusting-carson-4r7v7e`, qui est la branche par défaut : un push = une mise en ligne.
- **Jamais de push sans le « go » explicite du joueur.** On commite en local, on montre, on attend « go ».
- **Pull requests :** pas de PR sans demande.
- **Fin de chaque message de commit** (pour Claude) :

  ```
  Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
  Claude-Session: <lien de la session>
  ```

  Jamais de nom de modèle dans le code ni dans les messages de commit, en dehors de ces lignes.
- **Après chaque push**, vérifier la CI environ 5 minutes plus tard (fiche `arcane-github`) et en rendre compte en
  une phrase.
- **Ne pas commiter** `tmp_probe/`, les fichiers temporaires ni les secrets.

## Supabase

- **Feu vert permanent :** le joueur a autorisé à **tout valider sur Supabase sans lui demander**.
- **Historique :** garder **au plus les 5 dernières sauvegardes** par joueur. C'est en place, voir la fiche
  `arcane-supabase`.
- **Confidentialité :** ne jamais exposer l'e-mail ni les données personnelles du joueur dans le code, les commits
  ou les services externes.

## Contenu et design

- **Jeux existants :** ne jamais recréer un jeu existant (nom, personnages, art). Tout est original.
- **Documentation :** chaque système a son document `docs/design/NN-*.md`, mis à jour avec le code.
- **Pixel art :** pas d'interpolation floue. Agrandissements au plus proche voisin, PNG importés sans perte
  (`compress/mode=0`).
- **Sauvegardes existantes :** les respecter. Un changement de règle ne doit pas faire perdre d'objets ni de
  puissance sans l'accord du joueur (exemple : les objets déjà portés restent, doc 53).
- **Boutique :** déterministe (graine par profil). Ne pas changer son algorithme de tirage, sinon la vitrine change.

## Ordre de travail habituel

1. Lire le document de design concerné et le code.
2. Faire le changement.
3. Lancer `godot --headless --path . --import`.
4. Sonder le rendu avec un script `tmp_probe/` et des captures.
5. Lancer le test de fumée (« OK smoke »).
6. Commiter en local.
7. Montrer au joueur.
8. Attendre « go ».
9. Pousser.
10. Vérifier la CI.
