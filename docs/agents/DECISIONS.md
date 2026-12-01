# Décisions techniques

- **Production** — La branche par défaut déploie GitHub Pages. Le bootstrap utilise `codex/bootstrap`. Le workflow existant compile cette branche et réserve les jobs de publication à la branche par défaut.
- **Compatibilité** — Godot 4.7.2, moteur de compatibilité et export Web sans threads, conformément au [préréglage](../../export_presets.cfg) et à l’[architecture](../handoff/02-architecture.md).
- **Essais locaux** — Isoler les données Godot avec XDG et les données de navigation avec un nouveau contexte Chromium. Utiliser les paramètres d’aperçu existants et bloquer les origines externes lors des captures.
- **Sources de référence** — Les skills restent dans [docs/handoff/skills](../handoff/skills). L’état visuel et les choix du héros restent dans la [passation 03](../handoff/03-heros-historique-et-pistes.md).
- **Héros voxel, chantier ultérieur** — Adam souhaite évaluer un personnage voxel détaillé et articulé, fidèle au héros 2D. Le premier essai devra être sculpté par pièces à partir des vues validées, avec les attaches de main, cou et dos et l’équipement séparé. La fidélité sera évaluée à l’échelle réelle du jeu sur les huit angles et plusieurs poses. Le prototype issu de la sculpture automatique reste écarté. La refonte des armes est prévue séparément.
