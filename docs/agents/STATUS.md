# État vérifié — 30 novembre 2026

Le bootstrap part de `77f1f9e`, alors en tête de la branche par défaut `claude/trusting-carson-4r7v7e`. Les commits héros cités comme locaux dans la [passation 01](../handoff/01-etat-du-projet.md) sont présents dans son historique distant. La direction artistique du prototype Planche reste à valider, voir la [passation 03](../handoff/03-heros-historique-et-pistes.md).

| Vérification locale | Résultat |
|---|---|
| Clone Git et intégrité | Historique complet, `git fsck --full` réussi |
| Installation cloud | Modèles Web 4.7.2 sans threads installés, ZIP debug et release intègres. Installation depuis l’archive et seconde exécution validées |
| Dépendances | Python 3.12.14 et Pillow 13.0.0, Node.js 24.22.3, Playwright 1.62.1, Chromium 156 et WebGL 2 sur SwiftShader |
| Godot | Import et export Web réussis, avec `index.wasm` et `index.pck` |
| Fumée | `OK smoke` (code 0) avec `user://smoke_save.json` dans un espace XDG isolé |
| Simulation 1-8 | Trois victoires sur trois, chacune à trois étoiles |
| Aperçu Web | Havre-Aube rendu et capturé dans Chromium sur localhost, avec un contexte vierge et les autres origines bloquées |
| PixelLab | `GET /v2/balance` joignable (HTTP 401). Clé absente de ce cloud. Authentification et solde non vérifiés, aucun appel de génération |

Le test de fumée signale des normales de vecteurs non finies dans le rendu du héros, des avertissements d’ancres UI et des ressources encore en cours d’utilisation à la fermeture. Le gameplay et le rendu n’ont pas été retouchés. Safari sur iPhone reste à tester sur appareil.
