# Ressenti des sorts

> Code :
> - `scripts/battle/battle_feel.gd` (`BattleFeel`), appelé par `arena_3d.gd` ;
> - `BattleSim.spell_hits`, `spell_births` et `deaths` : coups des sorts, invocations et morts depuis la dernière image ;
> - `scripts/battle/necro_sig.gd` (`NecroSig`) et `shaders/spell_ground.gdshader` et `scripts/gfx/necro_art.gd` (`NecroArt`) : sorts du Nécromancien animés sur mesure ;
> - leur suite, vingt sorts, les trois de l'arbre et l'ultime : `scripts/battle/necro_sig2.gd` (`NecroSig2`), `shaders/spell_ground2.gdshader` (sols 40 à 59, 64, 65, 67 et 69 ; panneaux face caméra 60 à 63, 66 et 68) et `scripts/gfx/necro_art2.gd` (`NecroArt2`) ;
> - sorts du Mage : `scripts/battle/mage_sig.gd` (`MageSig`), `shaders/spell_ground3.gdshader` (modes 80 à 99) et `scripts/gfx/mage_art.gd` (`MageArt`), suite dans `scripts/battle/mage_sig2.gd` (`MageSig2`), `shaders/spell_ground4.gdshader` (modes 100 et plus) et `scripts/gfx/mage_art2.gd` (`MageArt2`) ; fonctions communes aux shaders de sorts : `shaders/spell_tools.gdshaderinc` ;
> - `SpriteAtlas` : `bouffee` (volutes, une palette par élément, plus le rouge « sang ») et `roche` ;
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
| Sang (couleur rouge, élément Ombre ou Physique) | Volutes et éclats rouges au lieu de violet ; le corps tombe et saigne. |

## Nécromancien : sorts sur mesure

Une méthode `s_<id>` de `NecroSig` remplace la recette `vfx` du sort ; les scènes qui durent ont une mise à jour `_u_<id>`. Rendu seul.

| Sort | Scène |
|---|---|
| Nuée de mouches | 216 mouches forment un crâne géant qui ouvre la mâchoire, mord une proie, éclate en essaim, puis se reforme toutes les 2,7 s. |
| Grande peste | Le sol pourrit ; neuf pustules gonflent, battent et crèvent l'une après l'autre. |
| Fin des temps | Un cadran d'os s'inscrit dans la pourriture, ses aiguilles s'emballent ; le glas sonne de plus en plus vite, un crâne géant claque des dents à chaque coup. |
| Abîme | Le sol s'ouvre sur un gouffre qui tournoie ; des mains s'agrippent au bord, un œil s'ouvre au fond et cherche. |
| Néant absolu | Une sphère noire remonte la colonne, le monde se déchire derrière elle sur un vide étoilé, puis la faille claque. |
| Siphon d'âme | Des hameçons d'os ferrent les ennemis ; leur âme, à leur silhouette, résiste, cède, et la ligne la ramène au héros. |
| Drain d'âme | Un sablier géant boit la vie grain à grain, se retourne, se brise ; le sable file à la Barrière. |
| Chaîne d'âmes | Un chapelet de crânes s'abat, tourne comme un fléau, s'embrase grain par grain et se referme. |
| Âmes damnées | Un visage immense hurle au fond de l'arène ; les damnés jaillissent de sa bouche en torrent. |
| Contagion | Une goutte à tête de mort se divise en deux, quatre, huit ; chacune saute sur un ennemi et crève. |
| Peste | Un médecin au bec d'os balance son encensoir, un nuage à chaque bout de course ; les rats sortent des égouts. |
| Pestilence | Un criquet géant bondit de proie en proie, mord et marque chacune. |
| Pandémie | Un virus couronné surgit, l'infection court d'ennemi en ennemi, tout le réseau bat, puis tout éclate. |
| Relever les morts | Un cercueil debout crève le sol, son couvercle saute vers nous, le squelette en sort. |
| Archers squelettes | Un arc géant fait d'une échine se bande devant la Barrière ; un archer se lève où tombe chaque flèche de feu vert. |
| Goules | Deux monticules foncent sous terre depuis les bords, le sol se déchire sous les griffes, elles bondissent. |
| Spectres | Une cloche fantôme sonne le glas ; un spectre s'échappe à chaque coup. |
| Golem d'os | Les os du champ de bataille s'envolent et s'empilent ; le crâne tombe en dernier et les dalles se brisent. |
| Chevalier de la mort | Une épée runique colossale tombe du ciel, ses runes s'allument, le chevalier la tire du sol. |
| Légion des morts | Une main de titan sort de terre, s'ouvre et sème huit âmes ; un soldat se lève où chacune tombe. |
| Liche | Un grimoire géant s'ouvre, ses pages défilent, ses runes montent en hélice, la foudre verte appelle la liche. |
| Abomination | Un cocon de chair enchaîné gonfle, ses coutures lâchent, il se déchire ; le sol ouvre les yeux. |
| Cimetière | La pleine lune se lève derrière un arbre mort où tournent des corbeaux ; grille, stèles et fosses poussent une à une et tremblent quand un squelette sort. |
| Nécropole | Un mausolée monte sur un dallage incrusté d'or, entre quatre obélisques à flamme violette ; la porte s'ouvre et l'âme de chaque archer file jusqu'à son lieu de réveil. |
| Royaume des morts | Le fleuve des âmes encercle la zone, le passeur y mène sa barque, les âmes en bondissent pour devenir squelettes. |
| Jour des morts | La fête : mandala de fleurs, crâne en sucre, bougies, farandole de squelettes, pluie de soucis et feux d'artifice, sur le même temps. |
| Malédiction de mort | La Faucheuse se dresse, sa faux balaie toute la zone au ras du sol ; un crâne s'imprime sur chaque survivant. |
| Malédiction éternelle | L'ouroboros, serpent d'os, se mord la queue autour du signe de l'infini, accélère, se resserre et éclate en givre. |
| Condamnation | Un échafaud géant se dresse, le couperet tombe et fend le sceau en deux ; des chaînes tiennent les condamnés. |
| Lances d'os | Cinq lances géantes à fanion rouge se plantent en vibrant ; un pentacle de lumière les relie, puis elles éclatent une à une. |
| Pluie d'os | Un dragon d'os traverse le ciel, son ombre glisse au sol, et il crache ses volées en passant. |
| Ossuaire infini | La terre devient un charnier, une montagne de crânes s'y élève à chaque volée, puis s'écroule jusqu'au Nexus. |
| Colonne vertébrale | L'échine d'un dragon enterré éventre la colonne ; ses côtes se referment en cages, son crâne rugit devant la Barrière. |
| Récolte d'âmes | Une lanterne géante aspire les âmes offertes, déborde de lumière, puis s'envole avec elles. |
| Moisson sanglante | Un cœur géant boit le sang des sacrifiés par ses artères, bat de plus en plus vite et explose (rendu en rouge : `TINT`). |
| Grande moisson | Un champ de blé des morts lève d'un coup ; une faux colossale le fauche en deux passages, les âmes filent à la Barrière. |
| Pacte de sang | Un contrat se déroule, se signe en sang, le sceau tombe ; un fil rouge et un sceau marquent chaque invocation. |
| Armure de sang | Un écu cristallise, éclate, et ses éclats tournent autour de chaque invocation avant de se refermer sur elle. |
| Rituel de sang | Cinq cultistes chantent autour d'un pentacle ; la dague tombe, le sang jaillit et gagne les invocations. |
| Festin de sang | Un calice d'os surgit devant la Barrière et déborde ; un jet de sang part vers chaque invocation, qui bondit. |
| Éclat d'os | Une étoile de trois fémurs croisés file en tournoyant, scie sa proie sur place, puis éclate en couronne de défenses. |
| Pique d'os | Treize défenses crèvent la colonne en crescendo, chacune plus haute que la précédente, puis rentrent une à une. |
| Prison d'os | Dix côtes se referment en vraie cage (en volume), un cadenas à tête de mort claque, les jours se comptent à la craie ; elle s'ouvre comme une fleur. |
| Tempête d'os | Une tornade où tournent fémurs et crânes ; elle erre dans la zone et lâche tout à la fin. |
| Affaiblissement | Deux mains d'os tiennent une croix de marionnettiste ; leurs fils font danser les ennemis sur une scène, puis sont coupés. |
| Malédiction | Une poupée vaudou géante reçoit trois aiguilles ; à chacune, toute la zone sursaute avec elle. |
| Flétrissure | Une ronce court de proie en proie ; sur chacune éclot une rose noire, qui fane pétale par pétale. |
| Sceau de faiblesse | Un tampon colossal s'abat, puis se relève en gouttant : reste un sceau d'encre à l'épée brisée. |
| Tombe ouverte | Un fossoyeur creuse en cadence près d'une stèle ; à chaque squelette, trois âmes s'envolent de la fosse et il salue. |
| Terre des morts | Un jardin de neuf fleurs carnivores à tête de mort, qui se penchent sur les ennemis et les mordent. |
| Ossuaire | Le mur des catacombes sort de terre ; dans ses dix niches, un crâne s'allume, bondit et devient squelette. |
| Sang bouillant | Un chaudron tremble de plus en plus fort et explose en geyser ; le sang de chaque ennemi bout avec lui. |
| Transfusion | Une seringue géante aspire le sang offert, se retourne et se plante dans la Barrière, où court un tracé de cœur. |
| Calice de sang | Un graal d'or se renverse dans le ciel ; chaque goutte géante fait jaillir une couronne de sang. |
| Océan de sang | La mer recouvre la zone ; une baleine d'os en bondit et retombe de tout son poids. |
| Trait ténébreux | Une plume de corbeau géante écrit la colonne à l'encre ; dans l'encre, des yeux s'ouvrent. |
| Vague d'ombre | La Grande Vague en noir, écume en serres, traverse la zone et s'abat au bout. |
| Orbe de néant | Un trou noir à anneau de lumière creuse l'espace ; l'ombre des ennemis s'y étire en fil, puis il s'effondre. |
| Nova d'ombre | La lumière s'effondre en un point ; un oursin de lames noires en jaillit, se fige et vole en éclats. |
| Nuit éternelle | Une éclipse tombe du ciel ; un dôme de nuit engloutit la zone, des regards s'y allument, puis l'aube le brise. |
| Horde (arbre) | Un tambour de guerre jaillit ; à chaque coup de fémur un squelette crève le sol, et le sable de la peau change de figure. |
| Malédiction de masse (arbre) | Un œil s'ouvre dans le ciel ; son regard balaie la zone, la terre s'y couvre d'yeux, puis il pleure une larme noire. |
| Sacrifice d'âmes (arbre) | Un autel d'obsidienne boit les invocations ; leurs âmes montent en double hélice, implosent, et des crânes hurlants jaillissent en couronne. |
| Armée des morts (ultime) | La porte des Enfers crève le sol, un cor sonne, les battants s'ouvrent ; des cavaliers spectraux chargent, l'armée déferle, la porte claque. |

### Mage (lot 1 : Feu et Givre)

Boule de feu et Météore gardent leur scène d'origine. Code : `scripts/battle/mage_sig.gd` (`MageSig`, qui étend `NecroSig2`), images `scripts/gfx/mage_art.gd` (`MageArt`), décors `shaders/spell_ground3.gdshader` (sols 80, 81, 83, 84, 87 à 90, 92, 93, 95 à 97 ; panneaux face caméra 82, 85, 86, 91 et 94).

| Sort | Scène |
|---|---|
| Étincelle | Une allumette géante se frotte au sol jusqu'à la cible, s'embrase, et un chapelet de pétards claque en rythme. |
| Brasier | Un bûcher de rondins se dresse et prend ; une salamandre noire et or court autour, le feu enfle à chaque seconde, puis tout s'écroule. |
| Mur de flammes | Une allée de portiques s'embrase l'un après l'autre, puis un souffle de feu la traverse d'un trait. |
| Comète | Elle boucle autour de la zone en y laissant sa double queue d'or et de glace, et s'écrase en étoile. |
| Pluie de météores | Les sept étoiles de la Grande Ourse tombent une à une ; leurs points de chute se relient en constellation, qui s'embrase. |
| Soleil noir | La pierre du soleil aztèque descend, ses anneaux tournent et se verrouillent ; le visage s'éveille et crache un feu noir. |
| Terre brûlée | Un petit volcan crève le sol, tonne, crache ses bombes, et sa lave coule jusqu'au bord. |
| Éclat de givre | Une hirondelle de glace fond sur la cible et s'y brise en rosace de plumes ; trois petites s'en envolent. |
| Pluie de givre | Un nuage s'installe et la flaque gèle ; les stalactites qui poussent dessous tombent à chaque seconde. |
| Prison de glace | Une boule à neige se referme sur le groupe ; on la secoue deux fois, puis le verre éclate. |
| Lance de glace | Une lance de tournoi se forge en l'air, enfile cinq anneaux de givre d'un trait et se plante au bout. |
| Blizzard | Borée, le visage du vent du nord des vieilles cartes, gonfle ses joues et souffle ; la neige s'amoncelle. |
| Hiver éternel | Un palais de glace s'élève tour après tour sur sa rosace, sous une aurore boréale, puis vole en éclats. |
| Tombeau de glace | L'arène devient un lac gelé ; un glacier en jaillit, le mammouth qui y dort ouvre l'œil, et tout éclate en pics. |
| Banquise | Des plaques s'emboîtent ; trois manchots les traversent sur le ventre, saluent et replongent. |

### Mage (lot 2 : Foudre et Nature)

Code : `scripts/battle/mage_sig2.gd` (`MageSig2`, qui étend `MageSig`), images `scripts/gfx/mage_art2.gd` (`MageArt2`), décors `shaders/spell_ground4.gdshader` (100 figure de foudre, 101 couloir foudroyé, 102 circuit, 103 anneau d'orage, 105 ronces, 106 racines, 107 désert, 108 souche, 109 pourriture, 110 marais, 111 sève ; face caméra : 112 arc électrique entre deux points, 113 anneaux qui enserrent un ennemi). Les éclairs passent tous par `_bolt` (un zigzag redessiné 22 fois par seconde, qui s'éteint seul) et `_hit_bolt` (l'impact au sol).

| Sort | Scène |
|---|---|
| Décharge | Le cerf-volant de Franklin passe, le ciel le frappe, et la clé au bout du fil rend l'éclair aux ennemis. |
| Éclair en chaîne | La décharge fouette le premier ennemi, l'enserre dans ses anneaux et saute au suivant ; tous restent reliés et électrocutés 2,5 s, le courant repasse dans la chaîne, puis elle claque et les lâche un à un. |
| Javelot de foudre | Le bras de marbre d'un dieu sort de terre, brandit la foudre antique et la lance dans la colonne. |
| Orage | Raijin trône sur son nuage au milieu de six tambours ; chaque coup de baguette fait tomber la foudre. |
| Tempête | Un dragon d'orage descend des nuages et tourne au-dessus de la zone ; sa perle foudroie les ennemis. |
| Jugement céleste | Le marteau du tonnerre tombe du ciel, ricoche d'ennemi en ennemi, puis revient dans la main du lanceur. |
| Colère du ciel | L'oiseau-tonnerre des totems couvre le ciel ; ses battements d'ailes sèment la foudre, puis il plonge vers nous. |
| Champ statique | Une bobine Tesla sort d'un circuit imprimé et foudroie trois ennemis à chaque décharge. |
| Ronces | Un hérisson roulé en boule fait la ronde, les arceaux fleuris poussent sur son passage ; il se déroule et s'enterre. |
| Racines | Une mandragore s'arrache du sol et hurle à chaque seconde ; ses racines griffues se referment. |
| Nuée de lucioles | Un bocal se débouche ; les lucioles dessinent un cœur qui bat, puis se fondent dans la Barrière. |
| Épines | Une allée de cactus jaillit du sable, crache ses aiguilles de tous côtés et fleurit. |
| Étreinte de la forêt | Un arbre-géant se dresse sur sa souche et referme ses deux mains d'écorce à chaque seconde. |
| Sève vitale | Un arbre traverse les quatre saisons sur la Barrière ; sa sève d'or court d'un bout à l'autre. |
| Floraison putride | Un arum géant s'ouvre dans la pourriture et exhale son nuage, au milieu des mouches et des champignons. |
| Marais | Un crapaud géant jaillit de l'eau, saute de nénuphar en nénuphar, gobe une mouche et replonge. |

L'électrocution (`shock` dans `spells.json`, `Unit.shock_t`) est un vrai état : ni marche, ni attaque, ni capacité ; les boss y résistent. `leap` est le temps qu'un maillon met à atteindre le suivant : les ennemis sont frappés l'un après l'autre (`pending_links`).

Champ statique garde sa bobine pendant les 7 s du terrain ; le Marais, lui, laisse la place à la surface d'eau du jeu quand le crapaud a replongé.

### Mage (lot 3 : Ombre et Arcane)

Code : `scripts/battle/mage_sig3.gd` (`MageSig3`, qui étend `MageSig2`), images `scripts/gfx/mage_art3.gd` (`MageArt3`), décors `shaders/spell_ground5.gdshader` (120 coupure, 121 sol avalé, 122 pavés de Londres, 123 tache d'encre, 124 puits, 125 couronne solaire, 126 ombre de l'éclipse, 127 salle de la pesée, 128 sol de Pandore, 129 figures de Chladni, 130 vitrail, 131 lumière du vitrail, 132 spectre, 133 espace-temps, 134 galaxie, 135 carte de l'Étoile, 136 banc de brume, 137 miroir, 138 fracture, 139 rune tracée, 140 tornade-sablier).

| Sort | Scène |
|---|---|
| Trait d'ombre | Un rônin traverse la colonne d'un trait ; il rengaine, clac, et la coupure s'ouvre derrière lui. |
| Vortex d'ombre | Une tornade noire en sablier : le bas avale le sol, le haut tourne à l'envers, puis elle se resserre en fil et claque. |
| Brume funeste | Un réverbère s'allume dans la brume ; une silhouette en haut-de-forme paraît, frappe et se dissout, à chaque seconde. |
| Marée d'ombre | Un kraken d'encre crève le sol ; ses huit bras claquent en étoile et repoussent tout. |
| Puits du néant | Un puits initiatique s'ouvre, ses galeries à torches descendent vers une étoile qui appelle, puis la dalle retombe. |
| Éclipse | Un planétaire de laiton cale ses astres un à un ; la lune noire couvre le soleil et le cône d'ombre s'abat. |
| Moisson des âmes | Anubis pèse les âmes arrachées face à la plume de Maât ; la balance bascule et il les rend au héros. |
| Miasme | La jarre de Pandore se fend ; sept maux s'en échappent en rubans. Au fond ne reste que l'espoir. |
| Projectile arcanique | Une carte de tarot fend l'air, se plante et se retourne : l'Étoile, qui éclate. |
| Onde arcanique | Un diapason géant frappe le sol ; le sable dessine les figures de Chladni, et la note monte. |
| Bouclier arcanique | Un vitrail de cathédrale s'assemble verre par verre sur la Barrière ; la lumière le traverse. |
| Rayon arcanique | Le rayon blanc du héros entre dans un prisme géant et en ressort en sept couleurs. |
| Distorsion | Un pendule de Foucault ralentit ; sa masse courbe l'espace-temps, son sillage dessine une rosace d'or. |
| Nova arcanique | Une étoile éclate et s'ouvre en galaxie spirale, puis ses étoiles tombent une à une. |
| Déchirure | Le réel se fend comme un miroir ; un poing de titan passe au travers et s'abat, puis les éclats se recollent. |
| Rune piège | Un compas d'or trace la rune ; au passage d'un ennemi elle se dresse en polyèdre et éclate. |

L'explosion de la rune porte `sid: rune_piege` (`terrain.gd`) : c'est ce qui permet à la scène d'animer le déclenchement, même si le compas n'a pas fini.

### Mage (lot 4 : Terre, et Purifier)

Code : `scripts/battle/mage_sig4.gd` (`MageSig4`, qui étend `MageSig3`), images `scripts/gfx/mage_art4.gd` (`MageArt4`), décors `shaders/spell_ground6.gdshader` (150 ronds dans la pierre, 151 gravier ratissé, 152 chaussée des géants, 153 parvis des moaï, 154 cratère, 155 parvis du temple, 156 géode, 157 plaques tectoniques, 158 mer du phare, 159 rayon du phare).

| Sort | Scène |
|---|---|
| Jet de pierres | Des galets ricochent sur le sol comme sur l'eau, puis s'empilent en cairn dans un jardin de gravier, et tout s'écroule. |
| Pic rocheux | Des orgues basaltiques jaillissent rang après rang, chacun sa note ; l'accord final les dore, puis ils rentrent sous la chaussée des géants. |
| Mur de pierre | Quatre moaï se dressent, ouvrent leurs yeux de corail et tiennent le mur ; ils clignent, se fendent sous les coups, puis volent en éclats ou se rendorment. |
| Éboulement | Les six rochers deviennent les six morceaux d'un colosse qui se lève, rugit, frappe des deux poings et retourne en gravats. |
| Séisme | Samson, enchaîné entre deux colonnes, les écarte ; elles s'abattent sur toute la largeur. |
| Faille tellurique | La colonne s'ouvre comme une géode bordée d'agate ; des améthystes géantes en jaillissent, puis éclatent. |
| Cataclysme | Les plaques se fendent sur le feu ; une chaîne de montagnes pousse pendant que soleils et lunes défilent, s'enneige, et tout se referme d'un bloc. |
| Purifier | Le phare d'Alexandrie sort de la brume ; ses deux rayons la balaient et laissent une mer calme et dorée. |

Mur de pierre : `terrain_view.gd` donne l'évènement `wall` à la scène du sort ; si elle en a une, la maçonnerie d'origine est masquée et la barre de vie passe au pied. Le coup de poing du colosse est un effet d'image : les dégâts restent ceux des six rochers.

La teinte (`modulate`) d'un sprite ne dépasse pas 1 : on peut le colorer ou l'assombrir, pas l'éclaircir. Pour un éclat, passer par `_flash`, `_light` ou des points `_dot`.

Une créature invoquée ne se montre qu'au moment fort de sa scène (`_raise`, 0,5 à 1 s) ; la simulation, elle, la fait agir tout de suite.

Les grands décors qui durent (lune, mausolée, crâne en sucre) s'estompent tant qu'un ennemi est caché derrière eux. Images et décor de sol des sorts équipés sont préparés au début du combat, pour éviter un à-coup au premier lancer.

## Coût

Débris (240 au plus), volutes et dépouilles (40 au plus) passent par le MultiMesh des unités : aucun nœud ni matériau de plus par effet, ce qui compte pour l'iPhone. L'arrêt sur image passe par `Engine.time_scale` ; la vitesse est rendue si l'arène est quittée.
