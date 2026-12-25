# Ressenti des sorts

> Code :
> - `scripts/battle/battle_feel.gd` (`BattleFeel`), appelé par `arena_3d.gd` ;
> - `BattleSim.spell_hits`, `spell_births` et `deaths` : coups des sorts, invocations et morts depuis la dernière image ;
> - `SpriteAtlas` : `bouffee` (volutes, une palette par élément) et `roche` ;
> - `shaders/billboard_atlas.gdshader` (rotation, dissolution), `shaders/foliage.gdshader` (souffle, pénombre).
>
> Les 449 sorts sont concernés. `BattleFeel.SIGNED` liste les quatre rendus validés tels quels (Boule de feu, Météore, Mâchoire du sépulcre, Ralliement des tombes) : leur souffle ne change pas.

**Le monde réagit à la puissance du sort.** Uniquement du rendu : dégâts, durées et équilibrage ne changent pas.

## Poids d'un sort

`BattleFeel.weight(id)`, de 0 à 1, d'après le rang, les dégâts et le rayon ; un Ultime vaut 1. Le champ `feel` de `data/spells.json` l'impose à la main (Mâchoire : 0,66). Un sort de compagnon pèse 55 % du même sort lancé par le joueur, sans arrêt sur image.

## Les quatre temps

| Temps | Ce qui se passe |
|---|---|
| **Lancement** | L'énergie est aspirée par l'arme, le héros se ramasse, un cercle de runes tourne à ses pieds, puis il se détend quand le sort part. |
| **Impact** | Arrêt sur image (45 à 110 ms), secousse et zoom dans le sens du coup, voile de couleur, choc grave. |
| **Réaction** | Les ennemis sautent, s'écrasent et reculent (à l'écran seulement) ; les étourdis tremblent. Les nombres jaillissent, 4 au plus. |
| **Après** | Herbe couchée par le souffle, volutes qui refroidissent, foyers, fissures de lave, débris qui rebondissent. |

**Gros coups (poids de 0,7 et plus) :** la lumière baisse pendant la chute, des pierres lévitent. À l'impact d'un Ultime, le monde passe un instant en ombres chinoises.

## Par famille

Le ressenti s'ajoute à l'animation propre du sort (recette `vfx` ou fonction signée `s_<id>`), il ne la remplace pas.

| Famille | Ce qui s'ajoute |
|---|---|
| Zone d'impact, onde, piège | Les quatre temps complets. |
| Pluie d'impacts | Chaque impact pèse la moitié du sort ; un arrêt sur image toutes les 2,5 s au plus (poids de 0,85 et plus : toujours permis). |
| Colonne | Le souffle file le long de la colonne, gerbes des deux côtés. |
| Chaîne | Arc épais à cœur blanc qui court de cible en cible ; les cibles sautent l'une après l'autre. |
| Séisme | Grondement qui dure, mottes et poussière sur toute la largeur. |
| Zone durable | S'ouvre d'un coup, puis respire : flammes, neige, étincelles, brume ou lucioles selon l'élément. |
| Armée | Terre soulevée, les invocations surgissent l'une après l'autre. |
| Renfort, frénésie, miroir | L'élan part du lanceur, les invocations bondissent une à une. |
| Bouclier, soin | Une vague de lumière court sur la Barrière. |
| Mur | Mottes et poussière au pied, coup sourd. |
| Moisson | Les âmes sont aspirées, puis tout rejaillit. |
| Purification | Points de lumière qui montent dans le pilier. |

**Pour que deux sorts ne se ressemblent pas**, `BattleFeel.gesture(id)` choisit la forme du souffle d'après la recette (éventail, gerbe, balafre, spirale, étoile, colonne, couronne), avec les couleurs du sort. Le cercle aux pieds du héros dépend du grimoire (cible, étoile, croix, hexagone, crocs) ou de l'école.

## Morts selon l'élément

| Élément | Mort |
|---|---|
| Feu, Foudre, Nature | Projeté, le corps se consume en braises de la couleur de l'élément. |
| Givre | Figé, puis brisé en éclats. |
| Ombre, Lumière | S'élève et s'effiloche. |
| Physique | Projeté en tournoyant. |

## Coût

Débris (240 au plus), volutes et dépouilles (40 au plus) passent par le MultiMesh des unités : aucun nœud ni matériau de plus par effet, ce qui compte pour l'iPhone. L'arrêt sur image passe par `Engine.time_scale` ; la vitesse est rendue si l'arène est quittée.
