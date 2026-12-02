# État vérifié — 1er décembre 2026

## Publication des détails de l’Équipement

À la demande d’Adam, les détails des yeux et de la robe ainsi que la taille agrandie
du mannequin ont été portés sur la branche de production au commit `481d3c9`.
Le workflow GitHub Pages a réussi et `version.json` sur `gh-pages` indique `481d3c9`.
Cette publication ciblée ne comprend pas les autres essais de `codex/bootstrap`.
L’environnement Cloud courant ne fournit pas de portail HTTP pour un lien d’essai.


## Détails du mannequin validés

Adam a validé l’essai des yeux et de la robe dans l’Équipement. Le mannequin classique
utilise des reflets fins sur les yeux lumineux et de petites marques sur la robe, avec
une résolution de dessin quatre fois plus fine. La surface visible et sa profondeur
contrôlent les retouches. La version animée est une adaptation procédurale de l’essai
dessiné, pas une reproduction pixel par pixel. Les détails sont limités au mannequin
du joueur. La capture Chromium est dans `docs/art/equipement/details-appliques/`.
Godot vérifie la transparence sur 48 combinaisons d’angles, de couleurs et de tenues.


## Essai de détails de tenue

Adam souhaite voir le même niveau de détail sur la tenue. Un essai fixe décline les
deux images de l’elfe encapuchonné avec reflets aux yeux, plis sur la robe, filigrane
sur le liseré et détail de boucle. Les comparatifs sont dans
`docs/art/equipement/tenue-v1/`. La silhouette et la transparence sont identiques.
L’essai est une retouche de deux rendus Godot, à revoir artistiquement. Il ne couvre
pas encore les autres tenues, angles, animations et équipements et n’est pas intégré.


## Essai de visage classique, deuxième version

Adam souhaite conserver des yeux lumineux et comparer une version plus détaillée sur la
même silhouette. `docs/art/equipement/visage-v2/` contient deux vues du héros classique
elfe, comparées au même angle et à la même taille. L’essai redessine les yeux et ajoute
des transitions d’ombre limitées à la peau. Ce sont des images d’épreuve, sans intégration
ni adaptation aux autres couleurs, races, équipements, vues ou animations. Le rendu à
taille écran montre une différence limitée. La revue artistique reste ouverte.


## Épreuve ciblée du visage dans l’Équipement

Adam souhaite des détails sur le visage, sans halo ni changement des dialogues ou
des modèles 3D. Une épreuve à deux fois la résolution retouche seulement les pixels
des yeux de l’elfe classique encapuchonné. Le comparatif rapproché dans
`docs/art/equipement/visage/comparatif.png` utilise des yeux violets. Les captures
`ecran.png` proviennent de l’export Web local à 420 × 900 et montrent la taille
d’origine à gauche et l’essai sur la taille validée à droite. C’est une épreuve pour
deux angles, pas une solution pour toutes les races, tenues, poses ou couleurs.
Le rendu reste à revoir artistiquement avant toute intégration.


## Équipement — taille validée et essai de halo

Adam a validé la taille agrandie du mannequin et demandé plus de détails, sans toucher
aux dialogues ni aux modèles 3D. La taille est appliquée. Adam a écarté le halo radial d’équipement, conservé dans les captures historiques.
Ce halo détache la silhouette mais n’ajoute pas de détail au personnage. La retouche
des détails du visage et des équipements reste ouverte. La rotation et la sélection
de la tête ont été essayées avec l’export Web en profil synthétique ; pas de test Safari.

## Comparatif de l’Équipement

Adam souhaite conserver les dialogues et modèles 3D et comparer une meilleure présentation
du héros classique dans l’Équipement. Une épreuve agrandit le mannequin de 7 à 8 pixels
par unité et augmente son espace vertical de 300 à 340. Les captures Chrome 420 × 900
sont dans `docs/art/equipement/` avec le patch de l’épreuve, en tenue de base et corsaire.
La rotation horizontale et l’accès à l’emplacement de tête ont été essayés dans l’export
Web isolé avec profils synthétiques. Adam a validé cette taille, qui est appliquée.
Safari sur iPhone reste à tester sur appareil.


## Portrait du héros encapuchonné

Adam a rejeté les deux essais de portrait et demandé de conserver le portrait antérieur
au commit 08e4601. Le fichier `portrait_art.gd` a été restauré à cet état. La question
du masque et le raccord aux cosmétiques restent à étudier avant toute nouvelle proposition.

## Retour au héros classique

À la demande d’Adam, le héros utilise par défaut les cubes et le rendu du commit
`4f21ffec1307a6da82755622dc7f95346bf1fce0`. Les versions fines et le modèle voxel
du nécromancien restent disponibles. La comparaison Godot sur huit angles, sans
cosmétique et avec la tenue corsaire, donne 16 images identiques au pixel près.


## 2 décembre 2026 — Visage voxel adouci et validé

Adam a validé le visage de droite et la direction artistique. Le choix de l'apparence voxel
en combat est proposé dans l'Équipement aux nécromanciens et conservé dans la sauvegarde locale.

À la demande d’Adam, les deux yeux violets passent de 3 × 3 à 2 × 2 voxels. Leur reflet
affleure la joue. Le menton remonte de deux rangées et le cou recule sous la mâchoire.
Les 13 nœuds du GLB conservent leurs transformations et leurs liens. Le comparatif de
face et de trois-quarts est dans [la revue du visage](../art/necromancien/visage-avant-apres.png).

## 2 décembre 2026 — Nécromancien voxel jouable, première sculpture

Le modèle suit la référence trois-quarts transmise par Adam. Les volumes du dos et
l’intérieur de la cape sont interprétés. La validation artistique reste ouverte.
Dans Équipement, un joueur nécromancien peut activer **Modèle voxel en combat** pour
les sessions suivantes. En arène, les événements du lanceur animent le GLB avec les six poses
de la classe. Le repos est fixe. Les mains, la tête et le dos ont des attaches
indépendantes. Le raccord des objets d’inventaire à ces attaches reste à réaliser.

La source Blender est `tools/hero_vox/necromancien.py`. Depuis la racine du dépôt,
`blender -b -P tools/hero_vox/necromancien.py` produit le GLB. Les rendus des huit
orientations et la capture du niveau 1-8 se trouvent dans `docs/art/necromancien/`.
Vérification en combat synthétique avec Godot 4.7.2 et sur export Web local dans
Chromium. Pour retrouver la capture, utiliser `?level=z01_l08&class=necromancien&voxel=1`.
Le test sur Safari iPhone reste ouvert.


## Planches lues par l'Atelier de production

Le Studio est un site distinct : son lecteur sélectionne le dernier commit de `codex/bootstrap` et lit
`assets/hero/encapuchonne/anim_<animation>.png` via son API GitHub (ou son instantané local si GitHub
est indisponible). Il affiche les cinq rangées 0, 2, 4, 6, 8 et leurs miroirs. Les six planches du dépôt
contiennent désormais les débuts de face au visage validé ; le repos, la marche, le sort, le coup reçu et
la victoire reprennent les épreuves correspondantes. Le repos est immobile. Les vues de face et de dos
de la galerie ont aussi été mises à jour. La défaite conserve les poses archivées après son départ ; seules
les deux poses frontales suivantes ont reçu le visage corrigé. Les dernières poses inclinées et leur
continuité restent à revoir, notamment les variations de silhouette et les points d'attache du bâton.
Cette planche de défaite ne constitue donc pas une validation finale de l'animation.

Les six planches originales sont conservées dans `archives_avant_visage/` et `hero.json` continue à les
utiliser dans le prototype Godot : l'intégration des épreuves au prototype et au personnage en jeu reste à
faire. La référence du visage est extraite de la défaite archivée, afin de ne pas dépendre du fichier modifié.
`check_studio_sheets.py` contrôle les dimensions, le visage initial, le repos fixe et les rangées impaires
inchangées. Import Godot et sondes des épreuves OK. Pour la défaite, les 42 rendus antérieurs HeroCloak et
HeroSprite restent identiques après redirection vers les archives (trois angles, sept poses, deux modèles).

## Visage de référence de face

Adam a choisi le visage de la pose 2 de la défaite archivée, puis demandé la symétrie du menton et
l’assombrissement de deux pixels. Les générateurs d’épreuve de repos, marche, sort, coup reçu et victoire
reprennent ce visage de face. Les 304 rendus du repos, de la marche et du sort correspondent à l’essai
corrigé au pixel près. Les sondes du coup reçu et de la victoire passent. La défaite archivée reste à adapter,
ainsi que l’intégration des épreuves dans le prototype. HeroCloak reste le personnage en jeu.

Le raccord initial du coup reçu et de la victoire a été corrigé dans leurs générateurs d'épreuve : leur
première pose équipée correspond au repos sur huit angles (test Godot `start_trial.gd`, éclair du coup
retiré pour la comparaison). Les autres poses des planches restent identiques. La sonde indépendante
`check_trial_faces.py` vérifie le visage frontal validé et les deux pixels du menton dans les 31 images
des cinq épreuves. Ces tests ne prouvent pas que les planches sont intégrées au Studio ou au jeu :
le raccord de la défaite et le chemin réel d'intégration au Studio restent à vérifier.

La planche de défaite archivée a été réexaminée : les sept poses de face changent progressivement
l’orientation de la tête, qui se baisse nettement dans les dernières images. Un essai local du visage
validé sur les deux premières poses existe uniquement comme comparatif ; il ne valide pas les raccords
avec les poses inclinées ni avec l’équipement. Ne pas appliquer mécaniquement le visage frontal aux
sept images. Reprendre cette animation existante pose par pose, puis vérifier les huit angles et les
calques avant de l’intégrer au prototype.

## Vue de dos validée

Adam a validé la silhouette de dos symétrique. Les générateurs d’épreuve de repos, marche et sort utilisent
cette vue centrée. Le générateur `tools/hero_anim/hit_trial.py` produit le coup reçu à partir du repos généré
dans le même dossier. Le coup reçu garde le dos centré pendant le recul. Les 40 poses ont été vérifiées dans
Godot avec leur raccord au repos. Les planches générées restent des épreuves locales à intégrer après revue
de l’ensemble des animations du prototype.

## Visage du héros en sprites

Retouche ciblée validée par la sonde après le retour d’Adam : deux pixels sous l’œil de face, dont le vert et le bleu étaient identiques sur la planche, reprennent la palette de peau. Les sept autres angles sont identiques au pixel près.

Adam a signalé des taches bleu-gris sous le nez et autour de la mâchoire. La recoloration du tissu captait des ombres de peau de la planche. Les épreuves de repos, de marche et de sort portent maintenant un masque de peau par pose, y compris dans les angles en miroir. Le comparatif des 304 rendus avec et sans bâton limite les différences aux pixels de peau. La retouche est soumise à la validation d’Adam.

## Repos immobile

Adam a choisi un repos fixe pour le prototype. Les quatre images sont identiques avec et sans bâton aux huit angles. La vérification combinée confirme que la marche, le sort et le raccord avec le repos conservent leurs rendus.

## Marche, repos et sort consolidés

Adam a confirmé la version stabilisée du repos. La sonde combinée charge les trois animations simultanément
et vérifie 152 poses aux huit angles. Le bâton se raccorde maintenant exactement au repos au début et à la
fin du sort. La marche et le repos gardent leurs planches, et les cinq poses centrales du sort sont identiques
avec le bâton. Les trois animations sont réunies dans l’aperçu du fil et ont été capturées sous Chromium dans
l’Équipement de l’export isolé. Voir [la revue combinée](../design/52-heros-en-sprites.md#revue-des-trois-animations-ensemble).

## Repos équipé stabilisé

Adam a précisé que sa validation précédente concernait le sort. Au repos, les poses 2 et 4 penchaient les calques d’armes de trois degrés avec les bras voxel. Le corps dessiné et les attaches étaient identiques à la pose 1. Le repos dessiné garde maintenant l’orientation neutre des pièces et les déplace avec les seules ancres de la planche. La sonde compare les poses 1, 2 et 4 au pixel près et vérifie que la respiration de la pose 3 translate le bâton d’un pixel sans le déformer. Trois configurations synthétiques avec armes, orbe, carquois et heaume ont aussi été vérifiées aux huit angles. Les 56 poses du sort approuvé restent identiques. L’épreuve voxel fidèle reste un [chantier ultérieur](DECISIONS.md).

## Repos et sort à huit angles

L’extension aux huit vues reprenait les 33 rendus des trois vues initiales au pixel près. Le repos reprend les miroirs de droite et le sort dessine ses huit vues pour conserver le bâton dans la main droite. La sonde Godot vérifie les 88 poses, les attaches, le cadrage et la visibilité de la gemme à la pose 3. Les 16 captures de l’Équipement ont été prises sous Chromium dans l’export d’essai local avec profils vierges et origines externes bloquées. Voir [la procédure de reproduction](../design/52-heros-en-sprites.md#épreuve-de-repos-et-de-sort-à-huit-vues).

## Repos et sort à trois angles

L’épreuve ajoute une respiration d’un pixel avec ourlet stable et un lancer de sort en sept poses. La sonde a rendu les 33 poses et vérifié la prise du bâton lors du geste aux trois angles, la marge du cadre et le raccord de silhouette avec le repos. Les six captures portrait de l’Équipement ont été prises sous Chromium dans l’export d’essai local avec profils vierges et origines externes bloquées.

Après le retour d’Adam, la pointe tronquée aux poses 3 à 5 de trois-quarts et de profil a été retrouvée dans le rendu voxel du calque, avant son épinglage. Le calque est rendu avec une marge et la prise a été rapprochée du corps sur ces poses pour que la pièce entière tienne dans le cadre final. La sonde vérifie désormais le cadrage aux deux étapes. Les six poses signalées ont chacune été recapturées dans l’Équipement sous Chromium.

La revue sur iPhone a montré que la pointe de la pose 3 ressemblait encore à un bâton coupé. La gemme était masquée par le bois dans les deux angles latéraux. Une rotation de six degrés au poignet la rend visible et augmente la marge à gauche. Les deux poses ont été recapturées dans l’Équipement. Le reste du cycle est identique au pixel près.

## Marche à huit directions

La marche recentrée a été validée par Adam dans le fil principal. L’épreuve reprend les 24 poses validées au pixel près et ajoute le trois-quarts dos, le dos et les trois vues de droite. Les miroirs décalent la marche d’un demi-cycle pour conserver le pied d’appui. La sonde Godot a vérifié les 64 poses, les ancres et les calques. Les huit captures portrait de l’Équipement ont été prises sous Chromium dans l’export d’essai isolé. Le test de fumée isolé termine sur `OK smoke`. Le cycle reste une épreuve pour le prototype.

## Épreuve de marche à trois vues

Adam a validé le lancement de l’épreuve dans le fil principal. Les vues de face, de trois-quarts et de profil sont tirées directement de la planche de référence. Le cycle de huit poses utilise les mêmes épaules, la même cape à ourlet violet et le même tabard. La sonde Godot a rendu les 24 poses et vérifié les ancres des mains, du cou et du dos, les calques du bâton et de l’orbe et le carquois isolé. Les trois angles ont aussi été capturés dans l’Équipement sous Chromium à 414 × 920, dans un export d’essai local avec profils vierges et origines externes bloquées.

L’épreuve est reproductible avec les [outils de marche](../design/52-heros-en-sprites.md#épreuve-de-marche-à-huit-vues). Le jeu sert toujours `HeroCloak`. Aucun appel de génération PixelLab ni accès aux données Supabase.

Après le retour d’Adam, le pas frontal a été accentué par le transfert d’appui, la levée des bottes et le contre-mouvement des bras. L’ourlet et le tabard ont leur propre balancement sous la ceinture. La vérification de l’étoffe seule donne huit poses distinctes pour le tabard et l’ourlet dans chacune des trois vues. La sonde de rendu et de calques (24 poses) et les trois captures dans l’Équipement ont été rejouées sur cette révision. Le comparatif du fil permet de basculer entre les deux cycles à pose et équipement identiques.

Deuxième retour d’Adam : le premier balancement était trop prononcé et les pieds glissaient latéralement de face. L’amplitude de l’ourlet et du tabard est divisée par deux avant l’arrondi au pixel. De face, les bottes avancent sur deux axes fixes et le torse reste centré. La vérification confirme une alternance des appuis avec un pied au sol dans chacune des huit poses et un ourlet encore mobile dans les trois vues. Les 24 rendus et les captures de l’Équipement ont été refaits pour le comparatif.

## Reprise HeroCloak

Base synchronisée sur `d07901d4c01415fb3da2a7b07d0962389989adc2` (`codex/bootstrap`). Dans `HeroCloak._hood()`, la tranche de l’ogive à `y = 86` avait deux rayons nuls. Une sonde Godot sur un elfe nécromancien à capuche a reproduit quatre avertissements de normale non finie. La correction écarte cette tranche dégénérée et conserve la pointe construite séparément. La même sonde ne signale plus ces avertissements.

La comparaison Godot, à pose et lumière identiques, porte sur huit angles pour chacune des six animations. 39 images sur 48 diffèrent, avec au plus neuf pixels modifiés par image. L’export Web a été reconstruit et l’Équipement capturé avant/après sur Chromium en 420 × 900, avec un contexte vierge par version et les origines externes bloquées. Le test de fumée isolé termine sur `OK smoke` (code 0), sans avertissement de normale non finie. Les avertissements d’ancres UI et de ressources à la fermeture persistent. La simulation 1-8 donne trois victoires à trois étoiles.

Le comparatif des archives montre des variations dans les épaules, les plis et l’ourlet de la cape, et le tabard entre angles voisins. Le rendu en jeu reste `HeroCloak`. La prochaine validation artistique porte sur une petite épreuve à trois vues tirée de la référence à huit directions. Aucun appel de génération PixelLab. Voir [les tâches restantes](TASKS.md).

## Bootstrap initial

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
