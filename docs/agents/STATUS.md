# État vérifié — 1er décembre 2026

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
| PixelLab | `GET /v2/balance` authentifié, HTTP 200 sur `codex/bootstrap` dans l’environnement Codex Cloud privé `Arcane-Surge`. Aucun appel de génération. Le montant du solde n’a pas été relevé. |

Le test de fumée signale des normales de vecteurs non finies dans le rendu du héros, des avertissements d’ancres UI et des ressources encore en cours d’utilisation à la fermeture. Le gameplay et le rendu n’ont pas été retouchés. Safari sur iPhone reste à tester sur appareil.

Le bootstrap initial `443532ed1f59892f51e6e9c1e1b4098bb485685e` a été publié sur `codex/bootstrap` après l’autorisation GitHub. Le fil d’origine a confirmé la correspondance des SHA et signalé une CI verte pour ce commit. L’environnement privé réutilise les scripts du dépôt et démarre sur ce checkout de référence. Pour récupérer des documents plus récents, vérifie la tête distante de `codex/bootstrap` en lecture seule.

La configuration demande `PIXELLAB_API_KEY` comme variable personnelle issue du coffre-fort. La sortie réseau ajoutée pour PixelLab est limitée à `api.pixellab.ai`. Ne consigne jamais la valeur de la clé. Le `401` de l’ancien fil concernait sa session sans configuration associée.
