---
name: arcane-github
description: Git, GitHub et déploiement d'Arcane Surge (dépôt adamfast-tech/arcane-surge). À utiliser pour commiter, pousser après le « go » du joueur, récupérer le travail d'une autre session, vérifier la CI et le déploiement GitHub Pages, ou chercher dans le dépôt via l'API.
---

# Arcane Surge — GitHub

## Dépôt et branche

- **Dépôt :** `adamfast-tech/arcane-surge`.
- **Branche de travail et par défaut :** `claude/trusting-carson-4r7v7e`. Un push déclenche la CI, puis la mise en
  ligne sur https://adamfast-tech.github.io/Arcane-Surge/.
- **CI** (`.github/workflows/web.yml`) : installe Godot 4.7.2, écrit `data/build.json` (version), importe, lance le
  test de fumée et la simulation 1-8, exporte le web, publie sur Pages et sur la branche `gh-pages`.

## Règles

- **Jamais de push sans le « go » explicite du joueur.** Commiter en local, montrer, attendre.
- **Fin des messages de commit** (Claude) :
  `Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>` et `Claude-Session: <lien>`. Aucun autre nom de modèle.
- **Pas de PR** sans demande.
- **Ne jamais commiter** `tmp_probe/`, des fichiers temporaires ou des secrets.

## Pousser (après « go »)

```bash
for i in 1 2 3 4; do git push -u origin claude/trusting-carson-4r7v7e && break || {
  git fetch -q origin claude/trusting-carson-4r7v7e && git merge --no-edit -q FETCH_HEAD; sleep $((2**i)); }; done
```

Si le push est refusé parce qu'une autre session a poussé entre-temps : récupérer et fusionner (jamais de
`--force`), puis repousser.

## Récupérer le travail d'une autre session

```bash
git fetch -q origin claude/trusting-carson-4r7v7e && git merge -q --ff-only FETCH_HEAD
godot --headless --path . --import   # nouvelles images
```

## Vérifier la CI (environ 5 minutes après un push)

```bash
gh api "repos/adamfast-tech/arcane-surge/actions/runs?branch=claude/trusting-carson-4r7v7e&per_page=3" \
  --jq '.workflow_runs[] | [.head_sha[0:7], .status, .conclusion] | @tsv'
```

- **`cancelled`** sur un ancien commit est normal : un push plus récent l'a remplacé (`cancel-in-progress`).
- **En cas d'échec :** trouver le job avec `gh api repos/adamfast-tech/arcane-surge/actions/runs/<id>/jobs`, puis
  lire son journal avec `gh api repos/adamfast-tech/arcane-surge/actions/jobs/<job_id>/logs`.

## Limites de l'environnement cloud Claude

- **CLI GitHub :** seul `gh api` (REST) marche. `gh pr`, `gh issue` et GraphQL sont refusés.
- **Recherche de code :** `gh api -X GET search/code -f q='<termes> repo:adamfast-tech/arcane-surge'`.
