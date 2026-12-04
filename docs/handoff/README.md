# Passation — Arcane Surge

Ce dossier permet de reprendre le travail avec n'importe quel assistant de code, Claude ou un autre, sans
réexpliquer le projet. Donne-lui ce dossier, puis le message ci-dessous.

> **Mise à jour du 4 décembre 2026.** Codex travaille aussi sur le projet. Lire en plus `AGENTS.md`, `CLAUDE.md`
> et `docs/agents/` (STATUS, TASKS, DECISIONS, WORKFLOW, RETOUR-CLASSIQUE), sur la branche `codex/bootstrap` quand
> ils ne sont pas encore en production. En cas d'écart avec ce dossier, `docs/agents/STATUS.md` fait foi.

## Contenu

| Fichier | Rôle |
|---|---|
| `01-etat-du-projet.md` | Le jeu, tout ce qui a été fait dans cette conversation, l'état exact du code, ce qui reste à faire. |
| `02-architecture.md` | Où se trouve quoi : moteur, scripts, données, outils, documents de design. |
| `03-heros-historique-et-pistes.md` | Les 6 essais successifs sur le héros, pourquoi chacun, ce qui marche et ce qui ne marche pas, la suite conseillée. |
| `04-regles-de-travail.md` | Tes préférences et les règles à respecter (langue, « go » avant de pousser, Supabase, etc.). |
| `skills/arcane-godot/SKILL.md` | Compétence : importer, tester, exporter, prendre des captures, sonder le rendu. |
| `skills/arcane-github/SKILL.md` | Compétence : branches, commits, push, déploiement, vérifier la CI. |
| `skills/arcane-supabase/SKILL.md` | Compétence : comptes, sauvegardes en ligne, historique, modifier une sauvegarde. |
| `skills/arcane-hero-art/SKILL.md` | Compétence : la chaîne du héros (planche, sprites, PixelLab, volume, yeux). |

Les fiches `skills/*/SKILL.md` suivent le format des Skills de Claude (en-tête `name` / `description`, puis les
instructions). Pour s'en servir comme vraies compétences, copie chaque dossier dans `.claude/skills/` du dépôt :
Claude Code les chargera tout seul. Les autres assistants les liront comme de simples documents.

## Message à donner au prochain assistant

> Tu reprends le développement d'Arcane Surge, un jeu Godot 4.7.2 exporté en web. Le dépôt est
> adamfast-tech/arcane-surge, branche claude/trusting-carson-4r7v7e. C'est la branche par défaut : chaque push y
> est mis en ligne. Lis d'abord docs/handoff/ en entier : README, 01 à 04, puis les fiches skills/. Respecte
> 04-regles-de-travail.md : réponses en français, courtes, sans remplissage, et jamais de push sans mon « go ».
> Lis aussi docs/agents/STATUS.md (branche codex/bootstrap) : il fait foi sur l'état actuel.
> Ensuite, dis-moi en 5 lignes où on en est et ce que tu proposes en premier.

## Économiser les jetons (abonnement limité)

- **Une tâche précise par conversation.** Par exemple « corrige les oreilles du volume » plutôt que « améliore le
  héros ».
- **Faire lire seulement les fichiers utiles.** Ce dossier sert à éviter que l'assistant relise tout le dépôt.
- **Le test complet coûte 8 minutes.** Le lancer seulement avant un push (`skills/arcane-godot`).
- **Valider sur captures avant de demander des retouches**, plutôt que d'enchaîner les essais à l'aveugle.
