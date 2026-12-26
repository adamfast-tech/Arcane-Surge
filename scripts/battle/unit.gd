class_name Unit
extends RefCounted
## Une unité de l'arène (invocation alliée ou ennemi). Données pures, pas de nœud.

var id := 0
var team := 0 ## 0 = allié, 1 = ennemi
var kind := ""
var role := ""
var sprite := ""
var owner_idx := -1 ## lanceur d'origine (alliés)
var pos := Vector2.ZERO
var prev_pos := Vector2.ZERO
var vx := 0.0
var speed := 2.0
var hp := 10.0
var max_hp := 10.0
var atk := 10.0
var defense := 0.0
var radius := 0.22
var weight := 1.0
var element := "physique"
var atk_interval := 0.5
var atk_cd := 0.0
var attack_range := 0.0
var crit := 0.05
var front_block := 0.0
var cast_interval := 0.0
var cast_cd := 0.0
var hold_y := -1.0
var siege := false
var elite := false
var alive := true
var engaged := false
var edge_t := 0.0 ## temps passé au bord du couloir sans rien à frapper (voir BattleSim._edge_watch)
var grave_rally_until := 0.0
var grave_rally_target := Vector2.ZERO
var crossed: Dictionary = {}
var last_elem := ""

# Statuts
var burn_t := 0.0
var burn_dps := 0.0
var slow_stacks := 0
var slow_t := 0.0
var frozen_t := 0.0
var poison_stacks := 0
var poison_t := 0.0
var poison_unit := 0.0
var rooted_t := 0.0
var shock_t := 0.0 ## électrocuté : ni marche, ni attaque, ni capacité
var wither_t := 0.0
var shield := 0.0
var enraged_t := 0.0 ## cri de guerre (Gharok, Varg) : +30 % de dégâts
var zone_slow := 0.0 ## ralentissement des zones de sorts (Racines), recalculé à chaque pas
var exposed_t := 0.0 ## dans le Miasme : +30 % de dégâts subis
var fogged := false ## caché dans la brume (zone 3) : -20 % de dégâts subis
var slide_t := 0.0 ## sur la glace (zone 4) : l'unité glisse et garde son élan
var wings := false ## Fée (passif Ailes) : ignore le 1er portail négatif
var heal_aura := 0.0 ## PV rendus chaque seconde aux alliés proches (Acolyte, Gardien de lumière)
var aura_t := 0.0
var lifesteal := 0.0 ## part des dégâts infligés rendue en PV (Enragé, Seigneur de guerre)
var crit_mult := 1.5 ## multiplicateur des coups critiques (Œil du faucon : ×2,5)
var frenzy_t := 0.0 ## Déchaînement (Berserker) : +40 % de dégâts, vol de vie
var marked_t := 0.0 ## Marque du chasseur (Archer, Pisteur) : dégâts subis accrus
var buff_t := 0.0 ## Renfort (grimoire de classe : Cor de chasse, Œil d'aigle…) : durée restante
var buff_atk := 0.0 ## part de dégâts en plus pendant le renfort
var buff_crit := 0.0 ## chance de critique en plus
var buff_aspd := 0.0 ## cadence d'attaque en plus
var buff_steal := 0.0 ## vol de vie pendant le renfort (Danse de la mort)
var buff_thorns := 0.0 ## part des coups reçus renvoyée pendant le renfort (Contre-attaque, Égide)
var life_t := 0.0 ## > 0 : invocation temporaire (s'efface à 0)
var bleed_t := 0.0 ## saignement (grimoire de l'Épéiste) : dégâts physiques sur la durée
var weak_t := 0.0 ## affaibli (grimoire du Nécromancien) : l'ennemi frappe 30 % moins fort
var bleed_dps := 0.0
var reflect := 0.0 ## miroirs (zone 5) : part des coups à distance renvoyée au tireur
var airborne_t := 0.0 ## en vol (Drake ancien, Wyrm de cendre) : seuls les tirs et les sorts l'atteignent
var reborn := false ## Phénix mineur : a déjà renaît de ses cendres

# Tir de classe (docs/design/42-tirs-de-classe.md) : "" pour une invocation, sinon fleche, onde, lumiere,
# bouclier ou hache. Un tir traverse les portails comme une invocation, mais rien ne peut le viser.
var shot := ""
var pierce := 0 ## ennemis que le tir peut encore toucher
var travel := 0.0 ## distance qu'il peut encore parcourir
var hit_ids: Dictionary = {} ## ennemis déjà touchés : un tir ne frappe jamais deux fois le même
var scale := 1.0 ## taille d'affichage (squelettes du Nécromancien : 1,1 ; portail GÉANT : ×1,3)
var rise_t := 0.0 ## > 0 : sort de terre (squelettes du Nécromancien) et n'avance pas encore

# Morts-vivants qui se battent à leur manière (scripts/battle/undead.gd)
var brain := "" ## chevalier, liche, archer, abomination ; "" : invocation ordinaire
var wake_t := 0.0 ## entrée en scène : elle n'agit pas encore
var act := "" ## geste en cours, depuis act_t secondes ; act_n : numéro du coup ou de la bouchée
var act_t := 0.0
var act_n := 0
var act_done := false
var aim := Vector2(0.0, 1.0) ## direction du coup, ou point visé
var reach := 0.0 ## portée de la lame ou de la langue
var brew := 0.0 ## Liche : temps avant la prochaine incantation
var mend := 0.0 ## Liche : PV rendus à la Barrière chaque seconde…
var mend_t := 0.0 ## … et avancement de l'âme qui les porte
var mend_x := 0.0
var book: Array = [] ## Liche : sorts qu'il lui reste à lancer
var prey: Unit = null ## ennemi visé ou attrapé
var held_t := 0.0 ## ennemi pris par une langue : ni marche ni attaque
var eaten := false ## avalé : pas de dépouille

# Rendu
var flash_t := 0.0
var anim := 0.0


func speed_factor() -> float:
	if frozen_t > 0.0 or rooted_t > 0.0 or shock_t > 0.0:
		return 0.0
	return maxf(0.25, 1.0 - 0.15 * float(slow_stacks)) * (1.0 - zone_slow)
