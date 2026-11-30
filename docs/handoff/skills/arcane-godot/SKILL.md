---
name: arcane-godot
description: Construire, tester et vérifier Arcane Surge (Godot 4.7.2, export web). À utiliser pour importer le projet, lancer le test de fumée, exporter la version web, sonder un rendu en ligne de commande, prendre des captures du jeu dans un navigateur sans écran, ou installer Godot dans un nouvel environnement.
---

# Arcane Surge — Godot

## Installer Godot (nouvel environnement Linux)

Comme la CI (`.github/workflows/web.yml`) :

```bash
V=4.7.2; base="https://github.com/godotengine/godot/releases/download/${V}-stable"
curl -sSL -o godot.zip "$base/Godot_v${V}-stable_linux.x86_64.zip" && unzip -q godot.zip
sudo mv "Godot_v${V}-stable_linux.x86_64" /usr/local/bin/godot
curl -sSL -o tpl.tpz "$base/Godot_v${V}-stable_export_templates.tpz"
dest="$HOME/.local/share/godot/export_templates/${V}.stable"; mkdir -p "$dest"
unzip -q -j tpl.tpz 'templates/web_nothreads_*' 'templates/version.txt' -d "$dest"
```

## Commandes de base (depuis la racine du dépôt)

| Action | Commande | Remarques |
|---|---|---|
| Importer (après tout ajout d'image ou de script) | `godot --headless --path . --import` | Crée les `.import` et `.uid` ; il faut les commiter. |
| Test de fumée | `timeout 590 godot --headless --path . --script res://tools/ui_smoke.gd > smoke.log 2>&1; grep "OK smoke" smoke.log` | Environ 8 min. Le message « 7 resources still in use at exit » est normal. Pour lire une erreur : `grep -n "SCRIPT ERROR\|ERROR:" smoke.log`. |
| Simulation d'équilibrage | `godot --headless --path . --script res://tools/sim_cli.gd -- --level=z01_l08 --runs=3` | |
| Export web | `godot --headless --path . --export-release "Web" build/web/index.html > export.log 2>&1` | **Ne jamais piper la sortie dans `head`** : le signal SIGPIPE tue l'export. |
| Servir la version web | `cd build/web && python3 -m http.server 8060` | |

## Sondes de rendu (sans navigateur)

- **Principe.** Un script `extends SceneTree` placé dans `tmp_probe/` (exclu de git) charge une sauvegarde,
  construit un modèle, rend des images et les écrit en PNG. Exemple : `probe_exemple.gd`, à côté de cette fiche.
- **Charger une sauvegarde :**
  `var d = JSON.parse_string(FileAccess.get_file_as_string(path)); for k in d.keys(): Profile.data[k] = d[k]`.
- **Rendus utiles :**
  - `HeroModel.of(look, race, cls, cos, gear).render(yaw, pose, light)` ;
  - `HeroModel.of_sprite(...)` (prototype) ;
  - `frame_at(yaw, anim, f, light)`.
  
  `yaw = PI` : de face. Quand l'angle augmente, le héros se tourne vers la gauche de l'écran.
- **Assembler les images.** Une planche ou un GIF se fabrique en Python avec PIL (`Image.save(..., save_all=True)`).

## Captures dans un navigateur sans écran (Playwright)

`shot.js` (à côté de cette fiche) ouvre une URL, attend, joue des actions (clic, glisser, touche) et capture :

```bash
node shot.js "http://localhost:8060/index.html?room=equipment&gear=1" 420 900 sortie.png 9000 \
  '[{"click":true,"x":318,"y":188},{"wait":3000},{"shot":"apres.png"}]'
```

Variable `DSF=2` pour une capture en haute densité. Il faut Chromium et Playwright installés.

## Pièges connus

- **Images.** Une image chargée par `get_image()` doit être importée sans perte : `compress/mode=0`, sans mipmaps.
- **Nombres JSON.** Ils sont lus comme des flottants : `1 in [1.0]` est faux. Convertir avec `int(...)`.
- **Ternaires.** Un ternaire GDScript dont les deux branches ont des types différents (Vector2 / null) lève une
  erreur : écrire un `if`.
- **Archive brute.** `assets/hero/encapuchonne/pixellab/` contient un `.gdignore` (archive brute) : Godot ne
  l'importe pas.
