# Workflow commun

1. Vérifier la branche et l’état du checkout. Si les deux agents travaillent en parallèle, utiliser des checkouts distincts. Identifier la branche de production via la référence distante `HEAD`.
2. Consulter l’[index de passation](../handoff/README.md), puis le design et le code concernés. Les consignes actuelles du joueur priment sur les commandes et autorisations historiques de la passation.
3. Choisir les tests ciblés. Avant un push de préparation, suivre les commandes de la [fiche Godot](../handoff/skills/arcane-godot/SKILL.md) avec un répertoire de données isolé et un contexte Chromium vierge. Servir l’export sur localhost et bloquer les requêtes vers les autres origines. Utiliser le profil synthétique de `tools/ui_smoke.gd`.
4. Relire le diff et vérifier les fichiers indexés. Publier uniquement sur la branche explicitement autorisée, avec une référence de destination précise et sans forcer. Si la branche avance entre-temps, examiner les nouveaux commits avant de reprendre.
5. Contrôler la CI du SHA publié. Rendre compte en français du résultat, avec le lien vers le commit et une capture rendue par le jeu si utile pour la revue sur iPhone.

## Environnement Linux

Depuis la racine du dépôt, ces réglages gardent installations et données de test hors du checkout. Utiliser un répertoire distinct par checkout ou session si les tests tournent en parallèle.

```bash
export ARCANE_CLOUD_DIR="$(mktemp -d)"
export XDG_DATA_HOME="$ARCANE_CLOUD_DIR/data"
export XDG_CONFIG_HOME="$ARCANE_CLOUD_DIR/config"
export XDG_CACHE_HOME="$ARCANE_CLOUD_DIR/cache"
tools/setup_cloud.sh
export PATH="$ARCANE_CLOUD_DIR/bin:$PATH"
export PYTHONPATH="$ARCANE_CLOUD_DIR/python${PYTHONPATH:+:$PYTHONPATH}"
export NODE_PATH="$ARCANE_CLOUD_DIR/node/node_modules${NODE_PATH:+:$NODE_PATH}"
export PLAYWRIGHT_BROWSERS_PATH="$ARCANE_CLOUD_DIR/browsers"
tools/verify_cloud.sh
```

Conserver le chemin de `ARCANE_CLOUD_DIR` entre sessions pour réutiliser les outils installés. Les scripts préservent les SDK préinstallés utilisables. Le diagnostic PixelLab interroge uniquement `GET /v2/balance`.

Pour réutiliser une archive officielle de modèles déjà téléchargée, définir `ARCANE_GODOT_TEMPLATES_ARCHIVE` avec son chemin absolu avant le setup.
