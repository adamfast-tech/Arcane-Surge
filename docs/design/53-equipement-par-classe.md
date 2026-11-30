# 53 — Équipement par classe

Chaque classe ne porte que les formes d'objets qui lui vont. La règle prépare les animations et les visuels : un
nécromancien n'a à savoir tenir que des bâtons, baguettes, sceptres, faux et dagues, pas des haches.

## Règle (`data/items.json`, « class_gear »)

La table donne, pour chaque emplacement visible, les classes qui portent chaque forme (`art.t` de l'objet). Les
anneaux, l'amulette et les charmes ne figurent pas dans la table : toutes les classes les portent.

| Classe | Armes | Main gauche | Tête | Armure | Gants | Bottes |
|---|---|---|---|---|---|---|
| Mage | bâton, baguette, sceptre | orbe, tome, lanterne, miroir | capuche, couronne, chapeau, némès | robe, manteau | gants | bottes, sandales |
| Nécromancien | bâton, baguette, sceptre, faux, dague | orbe, tome, crâne, miroir | capuche, masque, couronne, némès | robe, manteau | gants, brassards, bandages | bottes, sandales |
| Clerc | bâton, sceptre, masse, marteau, fléau | bouclier, orbe, tome, lanterne | capuche, couronne, némès | robe, cuirasse, mailles, tunique | gants, gantelets, bandages | bottes, sandales, grèves |
| Archer | arc, arbalète, dague, lance | lanterne, cor, carquois | capuche, masque, chapeau, bandeau | manteau, brigandine, tunique | gants, brassards, bandes | bottes |
| Épéiste | épée, rapière, cimeterre, glaive, dague | bouclier | capuche, masque, heaume, bandeau | brigandine, mailles, tunique | gants, gantelets, brassards, bandes, bandages | bottes, grèves |
| Chevalier | épée, lance, masse, marteau, fléau, glaive, hache | bouclier, cor, enclume | couronne, heaume | cuirasse, brigandine, mailles | gants, gantelets | bottes, grèves |
| Berserker | hache, faux, masse, marteau, fléau, cimeterre, glaive | cor, enclume | masque, heaume, bandeau | manteau, brigandine, mailles | gants, gantelets, brassards, bandes, bandages | bottes, grèves |

Chaque classe trouve une arme, une armure, un couvre-chef, des gants et des bottes dans les 7 zones. La main
gauche est plus rare pour l'épéiste et le berserker.

## Dans le jeu (`Profile`)

- **Équiper.** `can_equip(qui, objet)` vérifie la classe du héros ou du compagnon. `equip_to` refuse un objet
  d'une autre classe.
- **Changer de classe** (héros ou compagnon). Ce qui ne convient plus part en réserve, et le meilleur objet
  portable de la réserve prend sa place. Un héros sans arme ni armure reçoit celles de départ de sa classe.
- **Sauvegardes existantes.** Les objets déjà portés restent portés (choix du joueur). La règle s'applique à tout
  nouvel équipement.
- **Butin.** Trois fois sur quatre, il tombe une forme que la classe du héros peut porter ; le reste sert aux
  compagnons. La boutique n'est pas touchée : sa vitrine ne change pas.

## Écran d'Équipement

- **Réserve.** Les objets d'une autre classe sont grisés, rangés en fin de liste, et leur bulle indique qui peut
  les porter.
- **Bouton.** Il affiche « Réservé : Mage, Clerc… » et reste inactif.
- **Flèches vertes.** Elles ne comptent que les objets portables.

## Suite

Animations et visuels par classe, en commençant par le nécromancien : ses armes (bâton, baguette, sceptre, faux,
dague) tenues et maniées dans les planches d'animation du héros en sprites (docs/design/52).
