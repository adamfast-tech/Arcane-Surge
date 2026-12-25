class_name SpriteAtlas
extends RefCounted
## Sprites pixel-art (cartes ASCII ombrées, 2 images d'animation) réunis dans un atlas unique.
## Alliés vus de dos (ils avancent vers le Nexus), ennemis vus de face.
## Remplacement : déposer res://assets/sprites/<nom>.png (les images côte à côte) pour
## remplacer le sprite généré du même nom.

const ELEM := {
	"physique": ["2a2f45", "5a6378", "aeb8cc", "e8eefc"],
	"feu": ["3a1206", "8a3a12", "ff8a3a", "ffd08a"],
	"givre": ["0e2a45", "2e6e9a", "7fd0ff", "d8f6ff"],
	"foudre": ["3a3206", "8a7a10", "f0d23c", "fff6a8"],
	"nature": ["0f2a18", "2e5d3a", "6fbf4a", "c8f5a0"],
	"lumiere": ["4a3a10", "b89a3a", "f5e7a0", "fffbe8"],
	"ombre": ["1a1035", "3b2a6b", "8e62e0", "d0b0ff"],
}
## Palettes de volutes sans élément (BattleFeel) : le sang.
const PUFF_PAL := {"sang": ["2a0610", "7a1224", "d8323e", "ffa090"]}
## Hauteur en jeu (mètres) : un sprite remplacé, quelle que soit sa résolution, garde cette taille.
const HEIGHT_M := {
	"mage": 1.5, "brann": 1.25, "sylwen": 1.45, "krag": 1.55, "berserker": 0.74, "nyx": 1.05,
	"familiar": 0.64, "knight": 0.75, "archer": 0.75, "skeleton": 0.7, "golem": 1.0, "fusion": 0.66,
	"mushroom": 0.58, "rabbit": 0.62, "bear": 0.9, "pixie": 0.52, "turtle": 0.58, "wisp": 0.7, "dryad": 1.05,
	"cross": 0.29, "px": 1.0,
	"stag": 1.7, "sylvarche": 3.6, "flower": 0.6, "lantern": 1.25, "orb": 0.3,
	"pillard": 0.62, "slinger": 0.6, "wolf_rider": 0.78, "ogre": 1.05, "clan_guard": 0.72, "storm_shaman": 0.85, "bonesetter": 0.8, "varg": 1.45, "gharok": 2.7, "war_banner": 1.6, "storm_totem": 1.2, "caravan": 1.3, "pylon": 1.6,
	"champion_ranger": 1.6, "champion_blademaster": 1.55, "champion_guardian": 1.6, "champion_bone": 1.7, "champion_paladin": 1.6, "champion_warlord": 1.75, "duelist": 0.72,
	"bog_zombie": 0.72, "plague_rat": 0.42, "slime_abomination": 1.0, "spitting_toad": 0.5, "shield_skeleton": 0.74, "renegade_adept": 0.82, "mist_witch": 0.86, "croc_lich": 1.4, "hydra": 2.9, "hydra_head": 1.2, "barge": 1.2,
	"blade_dancer": 0.72, "ronin": 1.2, "sword_guard": 1.05, "blade_master_ghost": 1.45, "flying_sword": 0.5,
	"raider": 0.62, "war_wolf": 0.55, "giant": 1.3, "war_totem": 1.2, "war_chief": 1.45, "blood_titan": 1.6, "spirit_bear": 1.0,
	"squire": 0.72, "crossbowman": 0.6, "cavalier": 0.8, "holy_paladin": 1.5, "fallen_king": 1.7,
	"skeleton_archer": 0.91, "ghoul": 0.72, "wraith": 0.86, "bone_golem": 1.1, "death_knight": 2.45, "lich": 2.0, "abomination": 2.2, "bone_arrow": 0.8, "soul_bolt": 0.5, "tongue": 0.3, "tongue_tip": 0.4,
	"holy_wisp": 0.55, "cherub": 0.55, "seraph": 1.0, "archangel": 1.6, "crystal_guardian": 1.1,
	"beast_wolf": 0.55, "beast_alpha": 0.8, "beast_bear": 0.95, "beast_void": 1.15, "beast_stag": 1.3, "beast_falcon": 0.42, "baliste": 0.85,
	"ice_goblin": 0.6, "white_wolf": 0.55, "yeti": 1.1, "stalactite_kobold": 0.55, "ice_golem": 0.85, "blizzard_elemental": 0.9, "aurora_spirit": 0.9, "ancient_sentinel": 1.2, "rune_sentinel": 1.6, "rune_colossus": 3.2, "body_rune": 0.7, "rune_cart": 1.1,
	"glass_scarab": 0.45, "sand_jackal": 0.55, "sandstone_golem": 0.9, "mummy_archer": 0.75, "mirror_construct": 1.0, "college_specter": 0.9, "solar_priestess": 0.85, "crystal_scorpion": 0.75, "glass_mirror": 1.5, "sun_scarab": 1.9, "glass_sphinx": 2.8, "desert_caravan": 1.1,
	"fishman": 0.6, "thunder_eel": 0.45, "titan_crab": 0.85, "naga_archer": 0.75, "coral_guard": 0.8, "tide_mage": 0.85, "siren": 0.85, "abyss_horror": 1.3, "young_kraken": 2.4, "leviathan": 3.4, "diving_bell": 1.2,
	"luciole": 0.6, "tir_fleche": 0.95, "tir_onde": 0.5, "tir_lumiere": 0.55, "tir_bouclier": 0.85, "tir_hache": 0.5,
	"ssareth": 1.3, "mere_dragon": 3.4, "ignara": 1.4, "brann_cendre": 1.25, "sylwen_cendre": 1.45, "krag_cendre": 1.55, "nyx_cendre": 1.05, "wyrm_mark": 2.2,
	"ember_imp": 0.55, "salamander": 0.45, "drakonid": 0.8, "wyvernling": 0.6, "magma_golem": 1.0, "wyrm_cultist": 0.85, "minor_phoenix": 0.8, "ash_demon": 1.35, "dragon_egg": 0.7, "ancient_drake": 2.4, "ash_wyrm": 3.2, "refugee_convoy": 1.2,
}
## Tirs de classe (docs/design/42-tirs-de-classe.md), dessinés par le code, aux couleurs de leur élément.
const SHOTS := ["tir_fleche", "tir_onde", "tir_lumiere", "tir_bouclier", "tir_hache"]
## Créatures dessinées par le code, aux couleurs de leur élément : la luciole du Mage.
const DRAWN := ["luciole", "bouffee"]
## Bloc de roche en fusion (météore), dessiné par le code.
const ROCKS := ["roche"]
## Sprites dont les lettres o/d/m/l prennent les couleurs de l'élément.
const RECOLOR := ["familiar", "knight", "archer", "golem", "fusion", "berserker", "champion_ranger", "champion_blademaster", "champion_guardian", "champion_bone", "champion_paladin", "champion_warlord", "duelist", "body_rune"]

const DEFS := {
	"familiar": {"pal": {"w": "ffffff"}, "frames": [[
		"...oooo...",
		"..oddddo..",
		".odmmmmdo.",
		".odmmmmdo.",
		".odmllmdo.",
		"..odmmdo..",
		".oddmmddo.",
		"odmmllmmdo",
		"odmlwwlmdo",
		".odmllmdo.",
		"..odo.odo.",
		"..oo...oo.",
	], [
		"...oooo...",
		"..oddddo..",
		".odmmmmdo.",
		".odmmmmdo.",
		".odmllmdo.",
		"..odmmdo..",
		".oddmmddo.",
		"odmmllmmdo",
		"odmlwwlmdo",
		".odmllmdo.",
		".odo..odo.",
		".oo....oo.",
	]]},
	"knight": {"pal": {"s": "c8d0e0", "S": "7a849c", "k": "3a2e2a", "b": "7a5230", "B": "d8b048"}, "frames": [[
		"...oooo...",
		"..oSssSo..",
		"..oSssSo..",
		"...oSSo...",
		"..oddmdo..",
		".odmmmmdo.",
		"obbdmmmdo.",
		"obBbmmldo.",
		"obbdmmmdo.",
		".oodmmdoo.",
		"..oSo.oSo.",
		"..oko.oko.",
		"..ooo.ooo.",
	], [
		"...oooo...",
		"..oSssSo..",
		"..oSssSo..",
		"...oSSo...",
		"..oddmdo..",
		".odmmmmdo.",
		"obbdmmmdo.",
		"obBbmmldo.",
		"obbdmmmdo.",
		".oodmmdoo.",
		".oSo..oSo.",
		".oko..oko.",
		".ooo..ooo.",
	]]},
	"archer": {"pal": {"G": "2f6a45", "g": "5fbf7a", "y": "9a6a3a", "k": "3a2e2a"}, "frames": [[
		"...ooo....",
		"..oGgGo...",
		".oGgggGo..",
		".oGgggGo.y",
		"..oGGGo.oy",
		".odmmmdooy",
		"odmmlmmdoy",
		"odmmmmmdoy",
		".odmmmdo.y",
		"..odmdo..y",
		"..oo.oo...",
		".oko.oko..",
		".oo...oo..",
	], [
		"...ooo....",
		"..oGgGo...",
		".oGgggGo..",
		".oGgggGo.y",
		"..oGGGo.oy",
		".odmmmdooy",
		"odmmlmmdoy",
		"odmmmmmdoy",
		".odmmmdo.y",
		"..odmdo..y",
		"..oo..oo..",
		".oko..oko.",
		".oo....oo.",
	]]},
	"skeleton": {"pal": {"o": "3a3448", "b": "e8e4d8", "p": "b07cff"}, "frames": [[
		"...oooo...",
		"..obbbbo..",
		"..obbbbo..",
		"...obbo...",
		"..oobboo..",
		".obobbobo.",
		".o.obbo.o.",
		"...obbo...",
		"..oboobo..",
		"..ob..bo..",
		"..ob..bo..",
		"..oo..oo..",
	], [
		"...oooo...",
		"..obbbbo..",
		"..obbbbo..",
		"...obbo...",
		"..oobboo..",
		".obobbobo.",
		".o.obbo.o.",
		"...obbo...",
		"..oboobo..",
		".ob....bo.",
		".ob....bo.",
		".oo....oo.",
	]]},
	"golem": {"pal": {"o": "1a1528", "S": "5a5670", "s": "8a86a0"}, "frames": [[
		".....oooooo.....",
		"....oSssssSo....",
		"....oSsmmsSo....",
		"..oooSssssSooo..",
		".oSSSoSSSSoSSSo.",
		"oSssSSSmmSSSssSo",
		"oSsSSSmllmSSSsSo",
		"oSSoSSSmmSSSoSSo",
		".oo.oSSSSSSo.oo.",
		"...oSSoSSoSSo...",
		"...oSSo..oSSo...",
		"...oSSo..oSSo...",
		"..oSSSo..oSSSo..",
		"..ooooo..ooooo..",
	], [
		".....oooooo.....",
		"....oSssssSo....",
		"....oSsmmsSo....",
		"..oooSssssSooo..",
		".oSSSoSSSSoSSSo.",
		"oSssSSSmmSSSssSo",
		"oSsSSSmllmSSSsSo",
		"oSSoSSSmmSSSoSSo",
		".oo.oSSSSSSo.oo.",
		"...oSSoSSoSSo...",
		"..oSSo....oSSo..",
		"..oSSo....oSSo..",
		".oSSSo....oSSSo.",
		".ooooo....ooooo.",
	]]},
	"fusion": {"pal": {"w": "ffffff"}, "frames": [[
		".....oo.....",
		"....omlo....",
		"...omllmo...",
		"..omlwwlmo..",
		".omlwwwwlmo.",
		"omllwwwwllmo",
		".omlwwwwlmo.",
		"..omlwwlmo..",
		"...omllmo...",
		"..o.omlo.o..",
		".o...oo...o.",
	], [
		".....oo.....",
		"....omlo....",
		"...omllmo...",
		"..omlwwlmo..",
		".omlwwwwlmo.",
		"omllwwwwllmo",
		".omlwwwwlmo.",
		"..omlwwlmo..",
		"...omllmo...",
		".o..omlo..o.",
		"o....oo....o",
	]]},
	"mage": {"pal": {"o": "0e0a1c", "H": "2f4f8f", "h": "1d2f5a", "C": "2f8f9a", "c": "1f5a66", "t": "4fe3d2", "b": "6a4a2a", "s": "8a5a2b", "g": "9ff0ff", "w": "ffffff", "k": "2a2030"}, "frames": [[
		"............g.",
		"...........gwg",
		"....ooo.....g.",
		"...oHHHo....s.",
		"..oHHhhHo...s.",
		"..oHhhhhHo..s.",
		"..ohhhhhho.os.",
		"..ochhhhco.Cs.",
		".ocCchhcCCoCCo",
		".occCCCCCcCo..",
		"occCCtCCCCcco.",
		"occCCtCCCCcco.",
		"ocbbbbbbbbbco.",
		"occCCtCCCCcco.",
		"occCCtCCCCCcco",
		"occCCtCCCCCcco",
		".occCtCCCCCcco",
		".ocCctttttccco",
		"...okko.okko..",
		"...okko.okko..",
		"...oooo.oooo..",
	], [
		"............g.",
		"...........gwg",
		"....ooo.....g.",
		"...oHHHo....s.",
		"..oHHhhHo...s.",
		"..oHhhhhHo..s.",
		"..ohhhhhho.os.",
		"..ochhhhco.Cs.",
		".ocCchhcCCoCCo",
		".occCCCCCcCo..",
		"occCCtCCCCcco.",
		"occCCtCCCCcco.",
		"ocbbbbbbbbbco.",
		"occCCtCCCCcco.",
		"occCCtCCCCCcco",
		"occCCtCCCCCcco",
		"occCCtCCCCCcco",
		".ocCctttttccco",
		"..okko...okko.",
		"..okko...okko.",
		"..oooo...oooo.",
	]]},
	"brann": {"pal": {"o": "120e1a", "s": "c8d0e0", "S": "7a849c", "n": "e8e0c8", "R": "c84a3a", "r": "9a2a2a", "B": "d8b048", "b": "7a5230", "y": "d9773a", "k": "3a2e2a"}, "frames": [[
		"....oooooo....",
		"n..oSssssSo..n",
		"no.oSssssSo.on",
		".nooSSSSSSoon.",
		"..yoSSSSSSoy..",
		".oyRRBBBBRRyo.",
		"oSRRBbbbbBRRSo",
		"oSRBbbBBbbBRSo",
		"oSRBbbBBbbBRSo",
		"oSRRBbbbbBRRSo",
		".oRRRBBBBRRRo.",
		".oRRRRRRRRRRo.",
		".orrRRRRRRrro.",
		"..oSSo..oSSo..",
		"..oSSo..oSSo..",
		"..okko..okko..",
		"..oooo..oooo..",
	], [
		"....oooooo....",
		"n..oSssssSo..n",
		"no.oSssssSo.on",
		".nooSSSSSSoon.",
		"..yoSSSSSSoy..",
		".oyRRBBBBRRyo.",
		"oSRRBbbbbBRRSo",
		"oSRBbbBBbbBRSo",
		"oSRBbbBBbbBRSo",
		"oSRRBbbbbBRRSo",
		".oRRRBBBBRRRo.",
		".oRRRRRRRRRRo.",
		".orrRRRRRRrro.",
		".oSSo....oSSo.",
		".oSSo....oSSo.",
		".okko....okko.",
		".oooo....oooo.",
	]]},
	"sylwen": {"pal": {"o": "0f1a12", "G": "3f7a4a", "g": "2a5a36", "e": "f0d0b0", "h": "e8c870", "H": "b8983a", "l": "8a5a2b", "q": "6a4a2a", "w": "e8e4d8", "c": "2f5a3a", "C": "4a8a5a", "k": "3a2e2a"}, "frames": [[
		"....oooo....",
		"...oGGGGo...",
		"e.oGgggGGo.e",
		"eeoGggggGoee",
		"..oGgggggo..",
		"...ohhhho...",
		".lo.ohhho.w.",
		".loCChhCCqw.",
		"l.oCChhCCqq.",
		"l.ocCChCcqqo",
		"l.occChCccqo",
		".locccHccco.",
		".l.occccco..",
		"..l.occcco..",
		"...okk.kko..",
		"...okk.kko..",
		"...ooo.ooo..",
	], [
		"....oooo....",
		"...oGGGGo...",
		"e.oGgggGGo.e",
		"eeoGggggGoee",
		"..oGgggggo..",
		"...ohhhho...",
		".lo.ohhho.w.",
		".loCChhCCqw.",
		"l.oCChhCCqq.",
		"l.ocCChCcqqo",
		"l.occChCccqo",
		".locccHccco.",
		".l.occccco..",
		"..l.occcco..",
		"..okk...kko.",
		"..okk...kko.",
		"..ooo...ooo.",
	]]},
	"mushroom": {"pal": {"o": "1e0f2a", "P": "9c4dcc", "w": "e7d6f5", "D": "5e2a85", "c": "e8d8b0", "e": "ff3a5a"}, "frames": [[
		"...oooooo...",
		"..oPPwPPPo..",
		".oPwPPPPwPo.",
		"oPPPPPwPPPPo",
		"oDDDDDDDDDDo",
		".oooccccooo.",
		"...oecceo...",
		"...occcco...",
		"...occcco...",
		"...oo..oo...",
	], [
		"............",
		"...oooooo...",
		"..oPPwPPPo..",
		".oPwPPPPwPo.",
		"oPPPPPwPPPPo",
		"oDDDDDDDDDDo",
		".oooccccooo.",
		"...oecceo...",
		"...occcco...",
		"..oo....oo..",
	]]},
	"rabbit": {"pal": {"o": "2a2020", "b": "8a7a68", "e": "ff3a5a", "n": "e88aa0", "t": "c8b8a0"}, "frames": [[
		"..oo....oo..",
		".obo....obo.",
		".obo....obo.",
		".oboooooobo.",
		"obbbbbbbbbbo",
		"obebbbbbbebo",
		"obbbbnnbbbbo",
		".obbbbbbbbo.",
		".otbbbbbbto.",
		"..obbbbbbo..",
		"..oo....oo..",
	], [
		"............",
		"..oo....oo..",
		".obo....obo.",
		".oboooooobo.",
		"obbbbbbbbbbo",
		"obebbbbbbebo",
		"obbbbnnbbbbo",
		".obbbbbbbbo.",
		".otbbbbbbto.",
		"..obbbbbbo..",
		"...oo..oo...",
	]]},
	"bear": {"pal": {"o": "16200f", "M": "3f5a30", "g": "7faa4a", "e": "ff3a5a", "n": "101810", "w": "8a9a70"}, "frames": [[
		"..ooo........ooo..",
		".oMMMo......oMMMo.",
		".oMMMMooooooMMMMo.",
		"oMMgMMMMMMMMMMgMMo",
		"oMMMMeMMMMMMeMMMMo",
		"oMgMMMMMMMMMMMMgMo",
		"oMMMMMMMnnMMMMMMMo",
		".oMMMMMwwwwMMMMMo.",
		"oMMMoMMMMMMMMoMMMo",
		"oMgMoMMMgMMMMoMgMo",
		"oMMMoMMMMMMMMoMMMo",
		".ooo.oMMMMMMo.ooo.",
		"....oMMo..oMMo....",
		"....oMMo..oMMo....",
		"...oooo....oooo...",
	], [
		"..ooo........ooo..",
		".oMMMo......oMMMo.",
		".oMMMMooooooMMMMo.",
		"oMMgMMMMMMMMMMgMMo",
		"oMMMMeMMMMMMeMMMMo",
		"oMgMMMMMMMMMMMMgMo",
		"oMMMMMMMnnMMMMMMMo",
		".oMMMMMwwwwMMMMMo.",
		"oMMMoMMMMMMMMoMMMo",
		"oMgMoMMMgMMMMoMgMo",
		"oMMMoMMMMMMMMoMMMo",
		".ooo.oMMMMMMo.ooo.",
		"...oMMo....oMMo...",
		"...oMMo....oMMo...",
		"..oooo......oooo..",
	]]},
	"pixie": {"pal": {"w": "6b4a9c", "W": "b07cff", "o": "120a1e", "d": "2a1a3a", "e": "d93cf2", "v": "5a2a7a"}, "frames": [[
		"ww........ww",
		"wWw..oo..wWw",
		".wWwoddowWw.",
		".wWwdeedwWw.",
		"..wwoddoww..",
		"....oddo....",
		"...odvvdo...",
		"...odvvdo...",
		"....o..o....",
	], [
		"............",
		"w....oo....w",
		"wW..oddo..Ww",
		"wWwwdeedwwWw",
		".wWwoddowWw.",
		"..wwoddoww..",
		"...odvvdo...",
		"...odvvdo...",
		"....o..o....",
	]]},
	"turtle": {"pal": {"o": "1e120a", "b": "6a4528", "B": "8a5a30", "g": "6faa4a", "L": "4f6b3a", "H": "5e7f4a", "e": "ff3a5a"}, "frames": [[
		"....oooooooo....",
		"...obBbBbBbBbo..",
		"..obBbgbBbBbBbo.",
		".obBbBbBbBgbBbo.",
		".obbbbbbbbbbbbo.",
		"oooooooooooooooo",
		".oLLo.oHHo.oLLo.",
		".oLLo.oeeo.oLLo.",
		".oLLo..oo..oLLo.",
		".oooo......oooo.",
	], [
		"....oooooooo....",
		"...obBbBbBbBbo..",
		"..obBbgbBbBbBbo.",
		".obBbBbBbBgbBbo.",
		".obbbbbbbbbbbbo.",
		"oooooooooooooooo",
		"oLLo..oHHo..oLLo",
		"oLLo..oeeo..oLLo",
		"oLLo...oo...oLLo",
		"oooo........oooo",
	]]},
	"wisp": {"pal": {"y": "c8a040", "Y": "f2c46b", "w": "fff6d8", "k": "5a3a10"}, "frames": [[
		"....y....",
		"...yYy...",
		"..yYwYy..",
		".yYwwwYy.",
		".yYwwwYy.",
		"yYwkwkwYy",
		".yYwwwYy.",
		"..yYwYy..",
		"..yYYYy..",
		"...yYy...",
		"....y....",
		"...y.y...",
	], [
		"...y.....",
		"...yYy...",
		"..yYwYy..",
		".yYwwwYy.",
		".yYwwwYy.",
		"yYwkwkwYy",
		".yYwwwYy.",
		"..yYwYy..",
		"..yYYYy..",
		"...yYy...",
		"...y.....",
		"....y.y..",
	]]},
	"dryad": {"pal": {"o": "1e2414", "b": "5e7f4a", "B": "3e5a32", "e": "6fe39a"}, "frames": [[
		"o..o.oo.o..o",
		".oo.oBBo.oo.",
		"..oBBbbBBo..",
		"..oBbbbbBo..",
		"..obebbebo..",
		"..obbbbbbo..",
		"...obbbbo...",
		"oo.obbbbo.oo",
		".oobbBBbboo.",
		"...obBBbo...",
		"...obbbbo...",
		"...obBBbo...",
		"..obbbbbbo..",
		"..obBbbBbo..",
		".obbbbbbbbo.",
		".obBbbbbBbo.",
		"obbbo..obbbo",
		"oooo....oooo",
	], [
		"o..o.oo.o..o",
		".oo.oBBo.oo.",
		"..oBBbbBBo..",
		"..oBbbbbBo..",
		"..obebbebo..",
		"..obbbbbbo..",
		"...obbbbo...",
		".o.obbbbo.o.",
		"o.obbBBbbo.o",
		"...obBBbo...",
		"...obbbbo...",
		"...obBBbo...",
		"..obbbbbbo..",
		"..obBbbBbo..",
		".obbbbbbbbo.",
		".obBbbbbBbo.",
		"obbbo..obbbo",
		"oooo....oooo",
	]]},
	"stag": {"pal": {"o": "120a10", "a": "d8c8a0", "b": "5a3a2a", "B": "7a5238", "e": "d93cf2", "n": "1a0f0a", "w": "e8e0d0", "m": "4f7a3a"}, "frames": [[
		"a..a............a..a",
		".aa.a..........a.aa.",
		"...aa..........aa...",
		"....aa..oooo..aa....",
		".....aaobbbboaa.....",
		"......obbbbbbo......",
		"......obebbebo......",
		"......obbbbbbo......",
		".......obnnbo.......",
		"....ooowwwwwwooo....",
		"...obbbwwwwwwbbbo...",
		"..obbbbbwwwwbbbbbo..",
		"..obmbbbbbbbbbbmbo..",
		"..obbbbbbbbbbbbbbo..",
		"...obbbmbbbbmbbbo...",
		"...oBBo......oBBo...",
		"...oBBo......oBBo...",
		"...obbo......obbo...",
		"...oooo......oooo...",
	], [
		"a..a............a..a",
		".aa.a..........a.aa.",
		"...aa..........aa...",
		"....aa..oooo..aa....",
		".....aaobbbboaa.....",
		"......obbbbbbo......",
		"......obebbebo......",
		"......obbbbbbo......",
		".......obnnbo.......",
		"....ooowwwwwwooo....",
		"...obbbwwwwwwbbbo...",
		"..obbbbbwwwwbbbbbo..",
		"..obmbbbbbbbbbbmbo..",
		"..obbbbbbbbbbbbbbo..",
		"...obbbmbbbbmbbbo...",
		"..oBBo........oBBo..",
		"..oBBo........oBBo..",
		"..obbo........obbo..",
		"..oooo........oooo..",
	]]},
	"flower": {"pal": {"o": "1e1a14", "P": "b04a8a", "y": "f2c46b", "e": "2a0a1a", "g": "4f8a3a"}, "frames": [[
		"...oooo...",
		"..oPPPPo..",
		".oPPyyPPo.",
		".oPyeeyPo.",
		".oPPyyPPo.",
		"..oPPPPo..",
		"...oggo...",
		"..o.gg.o..",
		".ogo.gogo.",
		"...ogggo..",
		"..oooooo..",
	], [
		"..oo..oo..",
		".oPPooPPo.",
		".oPPyyPPo.",
		".oPyeeyPo.",
		".oPPyyPPo.",
		"..oPPPPo..",
		"...oggo...",
		"..o.gg.o..",
		".ogo.gogo.",
		"...ogggo..",
		"..oooooo..",
	]]},
	"lantern": {"pal": {"o": "120e1a", "h": "6a4a2a", "c": "8a6a4a", "C": "a8845a", "y": "ffd45a", "w": "fff6d8", "m": "5a5670", "k": "3a2e2a"}, "frames": [[
		".....mmmm.....",
		"....myyyym....",
		"....mywwym....",
		"....myyyym....",
		".....mmmm.....",
		"......mm......",
		".....ohho.....",
		"....ohhhho....",
		"....ohhhho....",
		"...occCCcco...",
		"..occcCCccco..",
		"..occcCCccco..",
		"..occcCCccco..",
		"...occcccco...",
		"...oko..oko...",
		"...oko..oko...",
		"...ooo..ooo...",
	], [
		".....mmmm.....",
		"....myyyym....",
		"....mywwym....",
		"....myyyym....",
		".....mmmm.....",
		"......mm......",
		".....ohho.....",
		"....ohhhho....",
		"....ohhhho....",
		"...occCCcco...",
		"..occcCCccco..",
		"..occcCCccco..",
		"..occcCCccco..",
		"...occcccco...",
		"..oko....oko..",
		"..oko....oko..",
		"..ooo....ooo..",
	]]},
	"orb": {"pal": {"y": "f2e28b", "w": "ffffff", "o": "b8a040"}, "frames": [[
		".ooo.",
		"oyyyo",
		"oywyo",
		"oyyyo",
		".ooo.",
	], [
		".....",
		".ooo.",
		".owo.",
		".ooo.",
		".....",
	]]},
	"sylvarche": {"pal": {}, "procedural": true, "frames": [[], []]},
	"star": {"pal": {"a": "f2c46b"}, "frames": [[
		"....a....",
		"....a....",
		"...aaa...",
		"aaaaaaaaa",
		".aaaaaaa.",
		"..aaaaa..",
		"..aa.aa..",
		".aa...aa.",
		".a.....a.",
	]]},
	"star_off": {"pal": {"a": "4a3d7a"}, "frames": [[
		"....a....",
		"....a....",
		"...aaa...",
		"aaaaaaaaa",
		".aaaaaaa.",
		"..aaaaa..",
		"..aa.aa..",
		".aa...aa.",
		".a.....a.",
	]]},
	"krag": {"pal": {"o": "120e1a", "g": "4f7a3e", "G": "74a058", "h": "1a1418", "H": "3a2e2a", "f": "8a6a3a", "F": "b08a50", "l": "4a3a2a", "a": "c8d0e0", "A": "7a849c", "w": "6a4a2a", "r": "a83a2a"}, "frames": [[
		"......oooo......",
		".....oHHHHo.....",
		".....ohhhho.....",
		"....oggGGggo....",
		"....ogGGGGgo....",
		".aa.oogggggoo.aa",
		"aAAoFFfgggfFFoAa",
		".wwFFFfgggfFFFw.",
		"..wogGgggggGgow.",
		"..wogggggggggow.",
		"..woggrrrrrggow.",
		"...ollllllllo...",
		"...olllolllo....",
		"...oggo.oggo....",
		"...ollo.ollo....",
		"...oooo.oooo....",
	], [
		"......oooo......",
		".....oHHHHo.....",
		".....ohhhho.....",
		"....oggGGggo....",
		"....ogGGGGgo....",
		".aa.oogggggoo.aa",
		"aAAoFFfgggfFFoAa",
		".wwFFFfgggfFFFw.",
		"..wogGgggggGgow.",
		"..wogggggggggow.",
		"..woggrrrrrggow.",
		"...ollllllllo...",
		"...olllolllo....",
		"..oggo...oggo...",
		"..ollo...ollo...",
		"..oooo...oooo...",
	]]},
	"berserker": {"pal": {"g": "4f7a3e", "G": "74a058", "a": "c8d0e0", "w": "6a4a2a"}, "frames": [[
		"...oooo...",
		"..oggggo..",
		"..ogGGgo..",
		"...oggo...",
		"a.oddmdo..",
		"aoddmmmdo.",
		"wodmmmmdo.",
		"wodmmlmdo.",
		".odmmmmdo.",
		"..oddddo..",
		"..ogo.ogo.",
		"..ooo.ooo.",
	], [
		"...oooo...",
		"..oggggo..",
		"..ogGGgo..",
		"...oggo...",
		"a.oddmdo..",
		"aoddmmmdo.",
		"wodmmmmdo.",
		"wodmmlmdo.",
		".odmmmmdo.",
		"..oddddo..",
		".ogo..ogo.",
		".ooo..ooo.",
	]]},
	"nyx": {"pal": {"o": "120e1a", "w": "6a5a8a", "W": "9a8ab8", "x": "c8b8e8", "h": "b8b4c8", "H": "e0dcec", "d": "3a2a5a", "D": "5a3a8a", "s": "c8b0c8", "g": "d93cf2"}, "frames": [[
		"..oo......oo..",
		".oWWo....oWWo.",
		"oWxWWo..oWWxWo",
		"oWWxWWooWWxWWo",
		"owWWWohhoWWWwo",
		".owWohHHhoWwo.",
		"..owohhhhowo..",
		"...oohhhhoo...",
		"....oDDDDo....",
		"...oDddddDo...",
		"...odDgDddo...",
		"...odddddDo...",
		"....os.so.....",
		"....oo.oo.....",
	], [
		"..oo......oo..",
		".oWWo....oWWo.",
		"oWxWWo..oWWxWo",
		"oWWxWWooWWxWWo",
		"owWWWohhoWWWwo",
		".owWohHHhoWwo.",
		"..owohhhhowo..",
		"...oohhhhoo...",
		"....oDDDDo....",
		"...oDddddDo...",
		"...odDgDddo...",
		"...odddddDo...",
		"...os...so....",
		"...oo...oo....",
	]]},
	# Zone 2 · Collines d'Ambre.
	"pillard": {"pal": {"o": "1a120c", "h": "7a5230", "H": "a8743a", "s": "e0a882", "e": "2a1a1a", "r": "b83a2a", "t": "5a4a3a", "b": "2a1e16", "d": "c8d0e0", "l": "4a3a2a"}, "frames": [[
		"....oooooo....",
		"...ohhHHHHo...",
		"..ohhhHHHHHo..",
		"..ohhsssssho..",
		"..ohseesesho..",
		"..ohssssssho..",
		"...orrrrrro...",
		"..ottrrrrtto..",
		".odtttbbtttto.",
		".odottttttoto.",
		"..o.ottttoo...",
		"....ollool....",
		"....ol..lo....",
		"...obo..obo...",
	], [
		"....oooooo....",
		"...ohhHHHHo...",
		"..ohhhHHHHHo..",
		"..ohhsssssho..",
		"..ohseesesho..",
		"..ohssssssho..",
		"...orrrrrro...",
		"..ottrrrrtto..",
		".odtttbbtttto.",
		".odottttttoto.",
		"..o.ottttoo...",
		"....ollool....",
		"...ol....lo...",
		"..obo....obo..",
	]]},
	"slinger": {"pal": {"o": "1a120c", "h": "5a6a3a", "H": "7f8f4a", "s": "e0a882", "e": "2a1a1a", "t": "8a6a3a", "b": "3a2a1a", "c": "c8b890", "l": "4a3a2a", "/": "c8b890", "|": "c8b890"}, "frames": [[
		"..........cc..",
		"....oooo.c..c.",
		"...ohhHHo.cc..",
		"..ohhHHHHo/...",
		"..ohsssso/....",
		"..oseesso.....",
		"..ossssso.....",
		"...ottttto....",
		"..otttbbtto...",
		"..otottttoo...",
		"...ottttto....",
		"...olloollo...",
		"...ol....lo...",
		"..obo....obo..",
	], [
		".........c....",
		"....oooo..c...",
		"...ohhHHo.cc..",
		"..ohhHHHHo|...",
		"..ohsssso|....",
		"..oseesso.....",
		"..ossssso.....",
		"...ottttto....",
		"..otttbbtto...",
		"..otottttoo...",
		"...ottttto....",
		"...olloollo...",
		"....ol..lo....",
		"...obo..obo...",
	]]},
	"wolf_rider": {"pal": {"o": "16120e", "w": "6a6a72", "W": "9a9aa2", "n": "2a2a30", "e": "ff3a3a", "g": "6a8a5a", "G": "8aaa6a", "x": "e8e0c8", "r": "7a4a2a", "k": "c8d0e0"}, "frames": [[
		"........oooo........",
		".......oggGgo.......",
		".......ogeGgo.......",
		"......orrrrrro......",
		"..oo..orrrrrrok.....",
		".oWWo.oorrrrook.....",
		"oWwwWooooooooooooo..",
		"oWeWwwwwwwwwwwwWWWo.",
		"onxnwwwwwWwwwwwwwwo.",
		".oxwwwwwwwwwwwwwwo..",
		"..owwwoooooowwwwo...",
		"..oww.......owwo....",
		"..ono.......ono.....",
	], [
		"........oooo........",
		".......oggGgo.......",
		".......ogeGgo.......",
		"......orrrrrro......",
		"..oo..orrrrrrok.....",
		".oWWo.oorrrrook.....",
		"oWwwWooooooooooooo..",
		"oWeWwwwwwwwwwwwWWWo.",
		"onxnwwwwwWwwwwwwwwo.",
		".oxwwwwwwwwwwwwwwo..",
		"..owwwoooooowwwwo...",
		"...oww.....owwo.....",
		"...ono.....ono......",
	]]},
	"ogre": {"pal": {"o": "1a0f0a", "s": "c8875a", "S": "e0a070", "d": "8a5a3a", "e": "ff3a3a", "n": "5a2a1a", "a": "e8a33d", "A": "ffd070", "f": "6a4a2a", "F": "8a6a3a", "w": "e8e0c8"}, "frames": [[
		"......oooooooo......",
		".....osSSSSSSso.....",
		"....osSeSSSSeSso....",
		"..ooosSSSnnSSSsooo..",
		".oaAoosSwwwwSsooAao.",
		"oaAAaosssssssssoaAao",
		"oaaaosssssssssssoaao",
		"osssossdsssssdssosso",
		"ossosssssssssssssoso",
		"ossoffffffffffffosso",
		".ooofFFFFFFFFFFfooo.",
		"....offffffffffo....",
		"....osssoooossso....",
		"....osso....osso....",
		"...ooooo....ooooo...",
	], [
		"......oooooooo......",
		".....osSSSSSSso.....",
		"....osSeSSSSeSso....",
		"..ooosSSSnnSSSsooo..",
		".oaAoosSwwwwSsooAao.",
		"oaAAaosssssssssoaAao",
		"oaaaosssssssssssoaao",
		"osssossdsssssdssosso",
		"ossosssssssssssssoso",
		"ossoffffffffffffosso",
		".ooofFFFFFFFFFFfooo.",
		"....offffffffffo....",
		"...osssoo..oosssso..",
		"...osso......osso...",
		"..ooooo......ooooo..",
	]]},
	"clan_guard": {"pal": {"o": "120e0a", "g": "6a8a5a", "G": "8aaa6a", "e": "ff3a3a", "t": "e8e0c8", "m": "7a849c", "M": "c8d0e0", "w": "7a5230", "W": "a8743a", "y": "d8b048", "l": "4a3a2a"}, "frames": [[
		".....oooooo.....",
		"....omMMMMmo....",
		"....oggGGggo....",
		"....ogeggego....",
		"....ogtggtgo....",
		"..oooooooooooo..",
		".owwWWWWWWWWwwo.",
		".owWWyyyyyyWWwo.",
		".owWWyWWWWyWWwo.",
		".owWWyyyyyyWWwo.",
		".owwWWWWWWWWwwo.",
		"..oowwwwwwwwoo..",
		"....olloollo....",
		"....ol....lo....",
		"...ooo....ooo...",
	], [
		".....oooooo.....",
		"....omMMMMmo....",
		"....oggGGggo....",
		"....ogeggego....",
		"....ogtggtgo....",
		"..oooooooooooo..",
		".owwWWWWWWWWwwo.",
		".owWWyyyyyyWWwo.",
		".owWWyWWWWyWWwo.",
		".owWWyyyyyyWWwo.",
		".owwWWWWWWWWwwo.",
		"..oowwwwwwwwoo..",
		"...olloo.ollo...",
		"...ol......lo...",
		"..ooo......ooo..",
	]]},
	"storm_shaman": {"pal": {"o": "120e0a", "g": "6a8a5a", "G": "8aaa6a", "e": "9ff0ff", "f": "6a5040", "F": "9a8060", "b": "c8b890", "y": "f0d23c", "Y": "fff6a8", "w": "7a5230", "p": "b07cff"}, "frames": [[
		"..............yY",
		"...oooooo....yYy",
		"..obbFFbbo...oyo",
		"..offggffo...ow.",
		"..ogeggego...ow.",
		"..oggGGggo...ow.",
		".offffffffo..ow.",
		"offFFFFFFFfooow.",
		"offfFpFFpFFfgow.",
		"offFFFFFFFFfoow.",
		".offffffffffo.w.",
		"..offffffffo..w.",
		"...offffffo...w.",
		"...ogo..ogo.....",
		"..ooo....ooo....",
	], [
		".............Y..",
		"...oooooo...yYy.",
		"..obbFFbbo...oyo",
		"..offggffo...ow.",
		"..ogeggego...ow.",
		"..oggGGggo...ow.",
		".offffffffo..ow.",
		"offFFFFFFFfooow.",
		"offfFpFFpFFfgow.",
		"offFFFFFFFFfoow.",
		".offffffffffo.w.",
		"..offffffffo..w.",
		"...offffffo...w.",
		"..ogo....ogo....",
		".ooo......ooo...",
	]]},
	"bonesetter": {"pal": {"o": "120a14", "r": "4a3a5a", "R": "6a5a7a", "s": "b8a8a0", "e": "d93cf2", "b": "e8e0c8", "t": "5a4030", "n": "2a1a2a"}, "frames": [[
		"..b.............",
		".bbb..oooooo....",
		"..b..orRRRRro...",
		"..b.orRRRRRRro..",
		"..b.orrsssrrro..",
		"..b.orseesrrro..",
		"..bo.osssssoo...",
		"..bororrrrrrro..",
		"..borRRrrrrRRro.",
		"..bbrrrRrrrrrro.",
		"..b.orrrrRrrrro.",
		"..b..orrrrrrro..",
		"..b..onrrrrno...",
		"..b...on..no....",
		"......oo..oo....",
	], [
		"..b.............",
		".bbb..oooooo....",
		"..b..orRRRRro...",
		"..b.orRRRRRRro..",
		"..b.orrsssrrro..",
		"..b.orseesrrro..",
		"..bo.osssssoo...",
		"..bororrrrrrro..",
		"..borRRrrrrRRro.",
		"..bbrrrRrrrrrro.",
		"..b.orrrrRrrrro.",
		"..b..orrrrrrro..",
		"..b..onrrrrno...",
		"..b..on....no...",
		".....oo....oo...",
	]]},
	"varg": {"pal": {"o": "140c08", "h": "7a849c", "H": "c8d0e0", "n": "e8dcc0", "s": "e0a882", "e": "ff3a3a", "B": "6a3a1a", "r": "a82a2a", "R": "c84a3a", "t": "5a4a3a", "b": "2a1e16", "a": "c8d0e0", "w": "6a4a2a", "l": "4a3a2a"}, "frames": [[
		"n...................n.",
		"nn....oooooooo.....nn.",
		".nnoohhHHHHHHhhoonn...",
		"...ohhhHHHHHHhhho.....",
		"...ohhsssssssshho.....",
		"....osseessesso.......",
		"....oBsssssssBo...aa..",
		"...rroBBBBBBBorr.aaaa.",
		"..rRrottttttttorRraa..",
		".orRrottbbbbttorRrow..",
		".orrrottttttttorrrow..",
		".orroottttttttoorrow..",
		"..oo.otttttttto.oo.w..",
		".....oltllltlo.....w..",
		".....oll...llo........",
		"....obbo...obbo.......",
	], [
		"n...................n.",
		"nn....oooooooo.....nn.",
		".nnoohhHHHHHHhhoonn...",
		"...ohhhHHHHHHhhho.....",
		"...ohhsssssssshho.....",
		"....osseessesso.......",
		"....oBsssssssBo...aa..",
		"...rroBBBBBBBorr.aaaa.",
		"..rRrottttttttorRraa..",
		".orRrottbbbbttorRrow..",
		".orrrottttttttorrrow..",
		".orroottttttttoorrow..",
		"..oo.otttttttto.oo.w..",
		"....oltll...lltlo..w..",
		"....oll.......llo.....",
		"...obbo.......obbo....",
	]]},
	"gharok": {"pal": {"o": "0e0a08", "g": "5a7a4a", "G": "7a9a5a", "e": "d93cf2", "E": "ff9cff", "t": "e8e0c8", "n": "e8dcc0", "N": "b8a888", "m": "5a6070", "M": "8a90a0", "f": "5a4030", "F": "7a5a40", "r": "7a2a2a", "a": "c8d0e0", "A": "8a90a0", "w": "5a3a20", "y": "f0d23c"}, "frames": [[
		"N..........................N",
		"NN........oooooooo........NN",
		".NNn....ommMMMMMMmmo....nNN.",
		"..NNnn.ommmMMMMMMmmmo.nnNN..",
		"....nNNommMMMMMMMMMmmNNn....",
		"......ogggGGGGGGGGgggo......",
		"......ogEeGGGGGGGGeEgo......",
		"......oggggGGGGGGggggo..aa..",
		"......ogtgggggggggtgggo.aAAa",
		".....ffoggggggggggggoffaAAAa",
		"...ffFFfoooooooooooofFFfaAa.",
		"..fFFFFmmMMMMMMMMMMmmFFFfaw.",
		".ofFFFmmmMMyMMMMyMMmmmFFFow.",
		".ogFFFmmMMMMMMMMMMMMmmFFgow.",
		".oggfmmmmMMMMMMMMMMmmmmfgow.",
		".oggo.ommmMMMMMMMMmmmo.ogow.",
		"..oo..orrrrrrrrrrrrrro..oow.",
		"......orrrrrrrrrrrrrro....w.",
		"......offfFFFFFFFFfffo....w.",
		"......offfo......offfo......",
		"......offfo......offfo......",
		".....ommmmo......ommmmo.....",
	], [
		"N..........................N",
		"NN........oooooooo........NN",
		".NNn....ommMMMMMMmmo....nNN.",
		"..NNnn.ommmMMMMMMmmmo.nnNN..",
		"....nNNommMMMMMMMMMmmNNn....",
		"......ogggGGGGGGGGgggo......",
		"......ogEeGGGGGGGGeEgo......",
		"......oggggGGGGGGggggo..aa..",
		"......ogtgggggggggtgggo.aAAa",
		".....ffoggggggggggggoffaAAAa",
		"...ffFFfoooooooooooofFFfaAa.",
		"..fFFFFmmMMMMMMMMMMmmFFFfaw.",
		".ofFFFmmmMMyMMMMyMMmmmFFFow.",
		".ogFFFmmMMMMMMMMMMMMmmFFgow.",
		".oggfmmmmMMMMMMMMMMmmmmfgow.",
		".oggo.ommmMMMMMMMMmmmo.ogow.",
		"..oo..orrrrrrrrrrrrrro..oow.",
		"......orrrrrrrrrrrrrro....w.",
		"......offfFFFFFFFFfffo....w.",
		".....offfo........offfo.....",
		".....offfo........offfo.....",
		"....ommmmo........ommmmo....",
	]]},
	"war_banner": {"pal": {"o": "140c08", "w": "6a4a2a", "W": "8a6a3a", "r": "a82a2a", "R": "c84a3a", "y": "d8b048", "k": "2a1e16"}, "frames": [[
		"..oyo.....",
		"..oWo.....",
		"..oWooooo.",
		"..oWRRRRRo",
		"..oWRryrRo",
		"..oWRyyyRo",
		"..oWRryrRo",
		"..oWRRRRRo",
		"..oWRRRRro",
		"..oWRoRoRo",
		"..oWo.o.o.",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		".ooWoo....",
		"okkkkko...",
	], [
		"..oyo.....",
		"..oWo.....",
		"..oWoooooo",
		"..oWRRRRRo",
		"..oWRryrRo",
		"..oWRyyyRo",
		"..oWRryrRo",
		"..oWRRRRRo",
		"..oWRRRRRo",
		"..oWoRoRo.",
		"..oWo.o.o.",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		"..oWo.....",
		".ooWoo....",
		"okkkkko...",
	]]},
	"storm_totem": {"pal": {"o": "140c08", "w": "6a4a2a", "W": "8a6a3a", "e": "9ff0ff", "y": "f0d23c", "Y": "fff6a8", "g": "5a7a4a"}, "frames": [[
		"...yYy...",
		"..yYYYy..",
		"...yYy...",
		"..ooooo..",
		".oWWWWWo.",
		".oWeWeWo.",
		".oWWWWWo.",
		".owwyyww.",
		".oWWWWWo.",
		"ooWgWgWoo",
		"oWWWWWWWo",
		".oWeWeWo.",
		".oWWWWWo.",
		".owwwwwo.",
		".oWWWWWo.",
		"ooooooooo",
	], [
		"..y.Y.y..",
		"...YYY...",
		"..yYYYy..",
		"..ooooo..",
		".oWWWWWo.",
		".oWeWeWo.",
		".oWWWWWo.",
		".owwyyww.",
		".oWWWWWo.",
		"ooWgWgWoo",
		"oWWWWWWWo",
		".oWeWeWo.",
		".oWWWWWo.",
		".owwwwwo.",
		".oWWWWWo.",
		"ooooooooo",
	]]},
	"caravan": {"pal": {"o": "140c08", "c": "e8dcc0", "C": "c8b890", "w": "7a5230", "W": "a8743a", "k": "3a2a1a", "y": "d8b048", "r": "a82a2a"}, "frames": [[
		".....oooooooooooo.....",
		"...ooccccccccccccoo...",
		"..occcCcccccccCcccco..",
		".occccCccccccccCcccco.",
		".oCccccccccccccccccCo.",
		".oCcccccrrrrrrcccccCo.",
		".oooooooooooooooooooo.",
		".oWWWWWWWWWWWWWWWWWWo.",
		".owwwwwwyywwyywwwwwwo.",
		".oooooooooooooooooooo.",
		"..okkko........okkko..",
		".okoykko......okkyko..",
		"..okkko........okkko..",
		"...ooo..........ooo...",
	], [
		".....oooooooooooo.....",
		"...ooccccccccccccoo...",
		"..occcCcccccccCcccco..",
		".occccCccccccccCcccco.",
		".oCccccccccccccccccCo.",
		".oCcccccrrrrrrcccccCo.",
		".oooooooooooooooooooo.",
		".oWWWWWWWWWWWWWWWWWWo.",
		".owwwwwwyywwyywwwwwwo.",
		".oooooooooooooooooooo.",
		"..okkko........okkko..",
		".okkyko........okoyko.",
		"..okkko........okkko..",
		"...ooo..........ooo...",
	]]},
	"pylon": {"pal": {"o": "140c08", "a": "e8a33d", "A": "ffd070", "w": "fff6d8", "s": "5a5670", "S": "8a86a0"}, "frames": [[
		"....o....",
		"...oAo...",
		"..oAwAo..",
		"..oaAAo..",
		".oaAwAAo.",
		".oaaAAAo.",
		".oaaAAAo.",
		"..oaAAo..",
		"..oaaAo..",
		"...oao...",
		"...oSo...",
		"..oSSSo..",
		"..osSSo..",
		".osSSSSo.",
		"ooooooooo",
	], [
		"....o....",
		"...oAo...",
		"..oAAAo..",
		"..oawAo..",
		".oaAAAAo.",
		".oaawAAo.",
		".oaaAAAo.",
		"..oaAAo..",
		"..oaaAo..",
		"...oao...",
		"...oSo...",
		"..oSSSo..",
		"..osSSo..",
		".osSSSSo.",
		"ooooooooo",
	]]},
	# Zone 3 · Marais Murmurants.
	"bog_zombie": {"pal": {"o": "141a14", "s": "7a9a6a", "S": "9ab88a", "e": "d93cf2", "m": "3a2a2a", "r": "4a5a4a", "b": "6a5a3a", "g": "3a3a30"}, "frames": [[
		"....oooo....",
		"...ossSso...",
		"..osSssSso..",
		"..oseSseso..",
		"..osssssso..",
		"...osmmso...",
		"..orrrrrro..",
		".osrrbbrrso.",
		"os.orrrro.so",
		"o..orrrro..o",
		"...oggggo...",
		"...og..go...",
		"...og..go...",
		"..ooo..ooo..",
	], [
		"....oooo....",
		"...ossSso...",
		"..osSssSso..",
		"..oseSseso..",
		"..osssssso..",
		"...osmmso...",
		"..orrrrrro..",
		".osrrbbrrso.",
		"os.orrrro.so",
		"o..orrrro..o",
		"...oggggo...",
		"...og...go..",
		"..og....og..",
		".ooo....ooo.",
	]]},
	"plague_rat": {"pal": {"o": "141a10", "p": "b88a8a", "g": "6a6a52", "G": "8a8a6a", "e": "e8f03a", "n": "2a2a20"}, "frames": [[
		"..............",
		"..oo......oo..",
		".oppo....oppo.",
		".oppooooooppo.",
		"..ogggggggggo.",
		".ogeggGGggegoo",
		"oggggGGggggggo",
		"onggggggggggo.",
		".oggggggggggo.",
		"..oo.oo.oo.oo.",
	], [
		"..............",
		"..oo......oo..",
		".oppo....oppo.",
		".oppooooooppo.",
		"..ogggggggggo.",
		".ogeggGGggegoo",
		"oggggGGggggggo",
		"onggggggggggo.",
		".oggggggggggo.",
		".oo..oo.oo..o.",
	]]},
	"slime_abomination": {"pal": {"o": "10180e", "v": "5a8a3a", "V": "8ab85a", "e": "f0e050", "m": "2a3a1a", "w": "c8d8a8", "B": "a8d070"}, "frames": [[
		"......oooooo......",
		"....oovvVVvvoo....",
		"...ovvVVVVVVvvo...",
		"..ovvveVVVVevvvo..",
		"..ovvvvvvvvvvvvo..",
		".ovvvvmmmmmmvvvvo.",
		".ovvvvmwwwwmvvvvo.",
		"ovvvvvvvvvvvvvvvvo",
		"ovvBvvvvvvvvvvBvvo",
		"ovvvvvvvvBvvvvvvvo",
		".ovvvvvvvvvvvvvvo.",
		"..ovvvvvvvvvvvvo..",
		"...ooovvvvvvooo...",
		".....oo....oo.....",
	], [
		"......oooooo......",
		"....oovvVVvvoo....",
		"...ovvVVVVVVvvo...",
		"..ovvveVVVVevvvo..",
		"..ovvvvvvvvvvvvo..",
		".ovvvvmmmmmmvvvvo.",
		".ovvvvmwwwwmvvvvo.",
		"ovvvvvvvvvvvvvvvvo",
		"ovvBvvvvvvvvvvBvvo",
		"ovvvvvvvvBvvvvvvvo",
		".ovvvvvvvvvvvvvvo.",
		"..ovvvvvvvvvvvvo..",
		"....ooovvvvooo....",
		"......oo..oo......",
	]]},
	"spitting_toad": {"pal": {"o": "10180e", "g": "4a6a3a", "G": "6a8a4a", "e": "f0a03a", "y": "a8b870", "m": "6a2a2a", "w": "9ad03a"}, "frames": [[
		"....oooooo....",
		"..ooggGGggoo..",
		".ogegGGGGgego.",
		".oggggggggggo.",
		"oggyyyyyyyyggo",
		"ogyymmmmmmyygo",
		".oyyyyyyyyyyo.",
		".oggggggggggo.",
		"ogg.oggggo.ggo",
		"oo...oooo...oo",
	], [
		"....oooooo....",
		"..ooggGGggoo..",
		".ogegGGGGgego.",
		".oggggggggggo.",
		"oggyyyyyyyyggo",
		"ogyymwwwwmyygo",
		".oyyyyyyyyyyo.",
		".oggggggggggo.",
		".ogg.oggo.ggo.",
		".oo...oo...oo.",
	]]},
	"shield_skeleton": {"pal": {"o": "14121c", "b": "e8e4d8", "e": "d93cf2", "n": "8a8678", "W": "7a5a3a", "w": "5a4a3a", "R": "8e62e0"}, "frames": [[
		"...ooooo.......",
		"..obbbbbo......",
		"..obebebo......",
		"..obbbbbo......",
		"...obnbo.......",
		".ooooooooooo...",
		"oWWWWWWWWWWWo..",
		"oWwwwwwwwwwWo..",
		"oWwwRRRRRwwWo..",
		"oWwwRwwwRwwWo..",
		"oWwwRRRRRwwWo..",
		"oWwwwwwwwwwWo..",
		".ooooooooooo...",
		"...ob...bo.....",
		"..oob...boo....",
	], [
		"...ooooo.......",
		"..obbbbbo......",
		"..obebebo......",
		"..obbbbbo......",
		"...obnbo.......",
		".ooooooooooo...",
		"oWWWWWWWWWWWo..",
		"oWwwwwwwwwwWo..",
		"oWwwRRRRRwwWo..",
		"oWwwRwwwRwwWo..",
		"oWwwRRRRRwwWo..",
		"oWwwwwwwwwwWo..",
		".ooooooooooo...",
		"..ob.....bo....",
		".oob.....boo...",
	]]},
	"renegade_adept": {"pal": {"o": "100c18", "h": "3a2a4a", "H": "5a4a6a", "s": "c8b0a0", "e": "b07cff", "p": "7a52c8", "P": "d8c0ff"}, "frames": [[
		"....oooooo....",
		"...ohhhhhho...",
		"..ohhHHHHhho..",
		"..ohssssssho..",
		"..ohseeseesho.",
		"..ohsssssho...",
		".ohhhhhhhhho..",
		"ohhhHhppHhhho.",
		"ohhhhpPPphhho.",
		"ohhhhhpphhhhoP",
		".ohhhhhhhhhooP",
		"..ohhhhhhhho.P",
		"...ohhhhhho..P",
		"...oho..oho...",
		"..ooo....ooo..",
	], [
		"....oooooo....",
		"...ohhhhhho...",
		"..ohhHHHHhho..",
		"..ohssssssho..",
		"..ohseeseesho.",
		"..ohsssssho...",
		".ohhhhhhhhho..",
		"ohhhHhppHhhho.",
		"ohhhhpPPphhho.",
		"ohhhhhpphhhhoP",
		".ohhhhhhhhhooP",
		"..ohhhhhhhho.P",
		"...ohhhhhho..P",
		"..oho....oho..",
		".ooo......ooo.",
	]]},
	"mist_witch": {"pal": {"o": "10140e", "h": "3a3a4a", "s": "9ab8a0", "e": "c8f0a0", "f": "6a7a8a", "F": "9aa8b8", "L": "c9d1c4"}, "frames": [[
		"......o.......",
		".....oho......",
		"....ohhho.....",
		"...ohhhhho....",
		"..oooooooooo..",
		"...ossssso....",
		"...oseesso....",
		"...osssso.....",
		"..offfffffo.L.",
		".offFFFFFffoLL",
		"offffFFffffoL.",
		"offfffffffffo.",
		".offfffffffo..",
		"..offffffffo..",
		"...offfffo....",
		"....oo..oo....",
	], [
		"......o.......",
		".....oho......",
		"....ohhho.....",
		"...ohhhhho....",
		"..oooooooooo..",
		"...ossssso....",
		"...oseesso....",
		"...osssso.....",
		"..offfffffo.L.",
		".offFFFFFffoLL",
		"offffFFffffoL.",
		"offfffffffffo.",
		".offfffffffo..",
		"..offffffffo..",
		"...offfffo....",
		"...oo....oo...",
	]]},
	"croc_lich": {"pal": {"o": "0e140e", "b": "4a5a4a", "B": "6a7a6a", "e": "d93cf2", "t": "2a1a1a", "w": "e8e4d8", "R": "8e62e0", "r": "5a3a8a"}, "frames": [[
		"...........oooooo...........",
		"........oooBBBBBBooo........",
		"......ooBBbbbbbbbbBBoo......",
		".....oBBbbeebbbbeebbBBo.....",
		"....oBbbbbbbbbbbbbbbbbBo....",
		"...obbbbbbbbbbbbbbbbbbbbo...",
		"..obbbttttttttttttttttbbbo..",
		"..obbtwtwtwtwtwtwtwtwtwbbo..",
		"..obbbbbbbbbbbbbbbbbbbbbbo..",
		"...obbbbbbbbbbbbbbbbbbbbo...",
		"..ooRRRbbbbbbbbbbbbbbRRRoo..",
		".oRRrRbbbbBBBBBBbbbbRrRRRo..",
		".oRrrRobbbbbbbbbbbboRrrRRo..",
		"..ooo..obbbo..obbbo..ooo....",
		"......oooo....oooo..........",
	], [
		"...........oooooo...........",
		"........oooBBBBBBooo........",
		"......ooBBbbbbbbbbBBoo......",
		".....oBBbbeebbbbeebbBBo.....",
		"....oBbbbbbbbbbbbbbbbbBo....",
		"...obbbbbbbbbbbbbbbbbbbbo...",
		"..obbbttttttttttttttttbbbo..",
		"..obbtwtwtwtwtwtwtwtwtwbbo..",
		"..obbbbbbbbbbbbbbbbbbbbbbo..",
		"...obbbbbbbbbbbbbbbbbbbbo...",
		"..ooRRRbbbbbbbbbbbbbbRRRoo..",
		".oRRrRbbbbBBBBBBbbbbRrRRRo..",
		".oRrrRobbbbbbbbbbbboRrrRRo..",
		"..ooo..obbbo..obbbo..ooo....",
		".......oooo....oooo.........",
	]]},
	"hydra": {"pal": {"o": "0e140e", "g": "3a6a4a", "G": "5a8a5a", "e": "f0d23c", "t": "e8e4d8", "y": "9ab870"}, "frames": [[
		"............................",
		"...........oooooo...........",
		"..........ogGGGGgo..........",
		"..........ogeGGego..........",
		"..........ogggggggo.........",
		"...........ogtttgo..........",
		"............oggggo..........",
		"............ogggo...........",
		"......oooooooggggooooooo....",
		"....ooggggggggggggggggggoo..",
		"...oggGGgggggggggggggGGgggo.",
		"..ogggGGgggyyyyyyyggggGGgggo",
		"..oggggggggyyyyyyyggggggggo.",
		".ogggggggggyyyyyyyggggggggo.",
		".oggggggggggyyyyyggggggggo..",
		"..oggggggggggggggggggggoo...",
		"...ooggggoooooooooggggo.....",
		".....ogggo.......ogggo......",
		"....ooooo.......ooooo.......",
	], [
		"............................",
		"...........oooooo...........",
		"..........ogGGGGgo..........",
		"..........ogeGGego..........",
		"..........ogggggggo.........",
		"...........ogtttgo..........",
		"............oggggo..........",
		"............ogggo...........",
		"......oooooooggggooooooo....",
		"....ooggggggggggggggggggoo..",
		"...oggGGgggggggggggggGGgggo.",
		"..ogggGGgggyyyyyyyggggGGgggo",
		"..oggggggggyyyyyyyggggggggo.",
		".ogggggggggyyyyyyyggggggggo.",
		".oggggggggggyyyyyggggggggo..",
		"..oggggggggggggggggggggoo...",
		"...ooggggoooooooooggggo.....",
		".....ogggo.......ogggo......",
		"....ooooo.......ooooo.......",
	]]},
	"hydra_head": {"pal": {"o": "0e140e", "g": "3a6a4a", "G": "5a8a5a", "e": "f0d23c", "t": "2a1a1a", "w": "e8e4d8"}, "frames": [[
		"...oooooo...",
		"..oGGGGGGo..",
		".oGgeGGegGo.",
		".oGGGGGGGGo.",
		"oGGttttttGGo",
		"oGtwtwtwtwGo",
		".oGGGGGGGGo.",
		"..oggggggo..",
		"...ogggggo..",
		"....ogggo...",
		"....ogggo...",
		"...ogggggo..",
	], [
		"...oooooo...",
		"..oGGGGGGo..",
		".oGgeGGegGo.",
		".oGGGGGGGGo.",
		"oGGGGGGGGGGo",
		"oGttttttttGo",
		".oGwtwtwtwo.",
		"..oggggggo..",
		"...ogggggo..",
		"....ogggo...",
		"....ogggo...",
		"...ogggggo..",
	]]},
	"barge": {"pal": {"o": "10140e", "w": "6a4a2a", "W": "8a6a3a", "c": "c8b890", "y": "f2c46b", "Y": "fff6c8", "b": "3a5a6a", "B": "5a8aa0"}, "frames": [[
		"..........y...........",
		".........oYo..........",
		".........oyo..........",
		"..........w...........",
		"..........w...........",
		"...oooooooooooooooo...",
		"..owwWWWWWWWWWWWWwwo..",
		".owwWWccccccccccWWwwo.",
		"owwwwwwwwwwwwwwwwwwwwo",
		".owwwwwwwwwwwwwwwwwwo.",
		"..oooooooooooooooooo..",
		".bBbBbBbBbBbBbBbBbBbB.",
	], [
		"..........y...........",
		".........oYo..........",
		".........oyo..........",
		"..........w...........",
		"..........w...........",
		"...oooooooooooooooo...",
		"..owwWWWWWWWWWWWWwwo..",
		".owwWWccccccccccWWwwo.",
		"owwwwwwwwwwwwwwwwwwwwo",
		".owwwwwwwwwwwwwwwwwwo.",
		"..oooooooooooooooooo..",
		".BbBbBbBbBbBbBbBbBbBb.",
	]]},
	# Champions et familiers des classes (étape 13.3).
	"champion_ranger": {"pal": {"w": "8a5a2b", "b": "6a4a2a", "k": "2a2030"}, "frames": [[
		".......oooo.......",
		"......oddddo..w...",
		".....oddmmddo.w...",
		".....odmmmmdo..w..",
		"..ooooddmmddoooow.",
		".oddmmmmmmmmmmddow",
		".odmmllmmmmllmmdow",
		"odmmmllmmmmllmmmdw",
		"odmmmmmmmmmmmmmmow",
		"odmmbbbbbbbbbbmmw.",
		".odmmmmmmmmmmmmdw.",
		".odmmmmmmmmmmmdow.",
		"..odmmmmmmmmmdo.w.",
		"..oddmmmmmmmddo...",
		"...odddddddddo....",
		"...okko...okko....",
		"...okko...okko....",
		"...oooo...oooo....",
	], [
		".......oooo.......",
		"......oddddo..w...",
		".....oddmmddo.w...",
		".....odmmmmdo..w..",
		"..ooooddmmddoooow.",
		".oddmmmmmmmmmmddow",
		".odmmllmmmmllmmdow",
		"odmmmllmmmmllmmmdw",
		"odmmmmmmmmmmmmmmow",
		"odmmbbbbbbbbbbmmw.",
		".odmmmmmmmmmmmmdw.",
		".odmmmmmmmmmmmdow.",
		"..odmmmmmmmmmdo.w.",
		"..oddmmmmmmmddo...",
		"...odddddddddo....",
		"..okko.....okko...",
		"..okko.....okko...",
		"..oooo.....oooo...",
	]]},
	"champion_blademaster": {"pal": {"s": "e8eef8", "S": "7a849c", "b": "6a4a2a", "k": "2a2030"}, "frames": [[
		"..s.....oooo.....s.",
		"..s....oSSSSo....s.",
		"..s...oSSssSSo...s.",
		"..s...oSssssSo...s.",
		"..s..oooSSSSooo..s.",
		".ooooddmmmmmmddoooo",
		"oddmmmmmmmmmmmmmmdo",
		"odmmmllmmmmmmllmmdo",
		"odmmmmmmmmmmmmmmmdo",
		".odmmbbbbbbbbbbmdo.",
		"..odmmmmmmmmmmmdo..",
		"..odmmmmmmmmmmmdo..",
		"...odmmmmmmmmmdo...",
		"...oddddddddddo....",
		"....okko...okko....",
		"....okko...okko....",
		"....oooo...oooo....",
	], [
		"..s.....oooo.....s.",
		"..s....oSSSSo....s.",
		"..s...oSSssSSo...s.",
		"..s...oSssssSo...s.",
		"..s..oooSSSSooo..s.",
		".ooooddmmmmmmddoooo",
		"oddmmmmmmmmmmmmmmdo",
		"odmmmllmmmmmmllmmdo",
		"odmmmmmmmmmmmmmmmdo",
		".odmmbbbbbbbbbbmdo.",
		"..odmmmmmmmmmmmdo..",
		"..odmmmmmmmmmmmdo..",
		"...odmmmmmmmmmdo...",
		"...oddddddddddo....",
		"...okko.....okko...",
		"...okko.....okko...",
		"...oooo.....oooo...",
	]]},
	"champion_guardian": {"pal": {"y": "fff0a0", "g": "d8b048", "k": "2a2030"}, "frames": [[
		"......yyyyyy......",
		".....y......y.....",
		"......oooooo......",
		".....oddddddo.....",
		"....oddmmmmddo....",
		"....odmmmmmmdo..g.",
		"..ooodmmmmmmdooog.",
		".oddmmmmmmmmmmddog",
		"odmmmmmmmmmmmmmmdg",
		"odmmmllllllllmmmdo",
		"odmmmmmmmmmmmmmmdo",
		"odmmmmmmmmmmmmmmdo",
		".odmmmmmmmmmmmmdo.",
		".odmmmmmmmmmmmmdo.",
		"..odmmmmmmmmmmdo..",
		"..oddddddddddddo..",
		"...okko....okko...",
		"...oooo....oooo...",
	], [
		"......yyyyyy......",
		".....y......y.....",
		"......oooooo......",
		".....oddddddo.....",
		"....oddmmmmddo....",
		"....odmmmmmmdo..g.",
		"..ooodmmmmmmdooog.",
		".oddmmmmmmmmmmddog",
		"odmmmmmmmmmmmmmmdg",
		"odmmmllllllllmmmdo",
		"odmmmmmmmmmmmmmmdo",
		"odmmmmmmmmmmmmmmdo",
		".odmmmmmmmmmmmmdo.",
		".odmmmmmmmmmmmmdo.",
		"..odmmmmmmmmmmdo..",
		"..oddddddddddddo..",
		"..okko......okko..",
		"..oooo......oooo..",
	]]},
	"champion_bone": {"pal": {"b": "d8d4c8", "B": "f4f0e8"}, "frames": [[
		".......oooooo.......",
		"......obbbbbbo......",
		".....obbBBBBbbo.....",
		".....obbbbbbbbo.....",
		"......obbbbbbo......",
		"...oooobobbobooooo..",
		"..obbbbbbbbbbbbbbo..",
		".obbobbbobbobbbobbo.",
		".obo.obbbbbbbbo.obo.",
		".obo.obobbbbobo.obo.",
		".obo.obbbbbbbbo.obo.",
		".obo.obobbbbobo.obo.",
		"..o..obbbbbbbbo..o..",
		"......obbmmbbo......",
		"......obo..obo......",
		".....obbo..obbo.....",
		".....obbo..obbo.....",
		".....oooo..oooo.....",
	], [
		".......oooooo.......",
		"......obbbbbbo......",
		".....obbBBBBbbo.....",
		".....obbbbbbbbo.....",
		"......obbbbbbo......",
		"...oooobobbobooooo..",
		"..obbbbbbbbbbbbbbo..",
		".obbobbbobbobbbobbo.",
		".obo.obbbbbbbbo.obo.",
		".obo.obobbbbobo.obo.",
		".obo.obbbbbbbbo.obo.",
		".obo.obobbbbobo.obo.",
		"..o..obbbbbbbbo..o..",
		"......obbmmbbo......",
		"......obo..obo......",
		"....obbo....obbo....",
		"....obbo....obbo....",
		"....oooo....oooo....",
	]]},
	"champion_paladin": {"pal": {"S": "8a90a0", "s": "c8d0e0", "b": "d8b048"}, "frames": [[
		"......oooooo......",
		".....oSSSSSSo.....",
		".....oSssssSo.....",
		".....oSSSSSSo.....",
		"..oooooSSSSooooooo",
		".oSSSSmmmmmmSSSSSo",
		"oSSmmmmmmmmmmmmSSo",
		"oSmmmllmmmmllmmmSo",
		"oSmmmmmmmmmmmmmmSo",
		"oSmmmbbbbbbbbmmmSo",
		"oSmmmmmmmmmmmmmmSo",
		".oSmmmmmmmmmmmmSo.",
		".oSSmmmmmmmmmmSSo.",
		"..oSSSSSSSSSSSSo..",
		"...oSSo....oSSo...",
		"...oSSo....oSSo...",
		"...oooo....oooo...",
	], [
		"......oooooo......",
		".....oSSSSSSo.....",
		".....oSssssSo.....",
		".....oSSSSSSo.....",
		"..oooooSSSSooooooo",
		".oSSSSmmmmmmSSSSSo",
		"oSSmmmmmmmmmmmmSSo",
		"oSmmmllmmmmllmmmSo",
		"oSmmmmmmmmmmmmmmSo",
		"oSmmmbbbbbbbbmmmSo",
		"oSmmmmmmmmmmmmmmSo",
		".oSmmmmmmmmmmmmSo.",
		".oSSmmmmmmmmmmSSo.",
		"..oSSSSSSSSSSSSo..",
		"..oSSo......oSSo..",
		"..oSSo......oSSo..",
		"..oooo......oooo..",
	]]},
	"champion_warlord": {"pal": {"a": "c8d0e0", "w": "6a4a2a", "g": "4f7a3e", "G": "74a058", "b": "6a4a2a", "k": "2a2030"}, "frames": [[
		"a..................a",
		"aa.....oooooo.....aa",
		".aa...oggggggo...aa.",
		"..w..oggGGGGggo..w..",
		"..w..oggggggggo..w..",
		"..w.ooooggggoooo.w..",
		"..woddmmmmmmmmddow..",
		"..odmmmmmmmmmmmmdo..",
		".odmmmllmmmmllmmmdo.",
		".odmmmmmmmmmmmmmmdo.",
		".ogdmmbbbbbbbbmmdgo.",
		".ogodmmmmmmmmmmdogo.",
		"..o.odmmmmmmmmdo.o..",
		"....oddddddddddo....",
		"....okkko..okkko....",
		"....okkko..okkko....",
		"....ooooo..ooooo....",
	], [
		"a..................a",
		"aa.....oooooo.....aa",
		".aa...oggggggo...aa.",
		"..w..oggGGGGggo..w..",
		"..w..oggggggggo..w..",
		"..w.ooooggggoooo.w..",
		"..woddmmmmmmmmddow..",
		"..odmmmmmmmmmmmmdo..",
		".odmmmllmmmmllmmmdo.",
		".odmmmmmmmmmmmmmmdo.",
		".ogdmmbbbbbbbbmmdgo.",
		".ogodmmmmmmmmmmdogo.",
		"..o.odmmmmmmmmdo.o..",
		"....oddddddddddo....",
		"...okkko....okkko...",
		"...okkko....okkko...",
		"...ooooo....ooooo...",
	]]},
	"duelist": {"pal": {"S": "7a849c", "s": "e8eef8", "k": "2a2030"}, "frames": [[
		"...oooo...",
		"..oSSSSo.s",
		"..oSssSo.s",
		"...oSSo..s",
		"..oddmdo.s",
		".odmmmmdos",
		".odmmmmdo.",
		".odmlmmdo.",
		".odmmmmdo.",
		"..oddddo..",
		"..oko.oko.",
		"..ooo.ooo.",
	], [
		"...oooo...",
		"..oSSSSo.s",
		"..oSssSo.s",
		"...oSSo..s",
		"..oddmdo.s",
		".odmmmmdos",
		".odmmmmdo.",
		".odmlmmdo.",
		".odmmmmdo.",
		"..oddddo..",
		".oko..oko.",
		".ooo..ooo.",
	]]},
	# Zone 4 : Pics Gelés (étape 14.1).
	"ice_goblin": {"pal": {"o": "101820", "f": "8a7a6a", "F": "c8c0b0", "s": "7ab8c8", "S": "a8dcea", "e": "f0f040", "m": "23395b", "c": "cff4ff", "b": "4a3a30"}, "frames": [[
		"....oooo....",
		"...offFFo...",
		"..offFFffo..",
		"..oseSseso.c",
		"..osssssso.c",
		"...osmmso.oc",
		"..offfffffo.",
		".osffFFffso.",
		"os.offffo...",
		"o..offffo...",
		"...obbbbo...",
		"...ob..bo...",
		"...ob..bo...",
		"..ooo..ooo..",
	], [
		"....oooo....",
		"...offFFo...",
		"..offFFffo..",
		"..oseSseso.c",
		"..osssssso.c",
		"...osmmso.oc",
		"..offfffffo.",
		".osffFFffso.",
		"os.offffo...",
		"o..offffo...",
		"...obbbbo...",
		"...ob...bo..",
		"..ob....ob..",
		".ooo....ooo.",
	]]},
	# Grimoire de l'Archer : bêtes alliées (recoloriages) et baliste.
	"beast_wolf": {"base": "white_wolf", "pal": {"o": "1a1410", "w": "8a7a68", "W": "5a4a3a", "e": "8fe36a", "n": "2a2018"}},
	"beast_alpha": {"base": "white_wolf", "pal": {"o": "101828", "w": "c8d4ec", "W": "7a8ab0", "e": "f2c46b", "n": "1a2238"}},
	"beast_bear": {"base": "bear", "pal": {"o": "1a100a", "M": "6a4228", "g": "a8743a", "e": "8fe36a", "n": "140c08", "w": "c8a070"}},
	"beast_void": {"base": "bear", "pal": {"o": "0a0614", "M": "3b2a6b", "g": "8e62e0", "e": "ff3af0", "n": "05030a", "w": "d0b0ff"}},
	"beast_stag": {"base": "stag", "pal": {"o": "1a1810", "a": "fff6c8", "b": "e8e0c8", "B": "f5f0e0", "e": "8fe36a", "n": "4a4030", "w": "ffffff", "m": "8fd16a"}},
	"beast_falcon": {"pal": {"o": "1a120a", "b": "8a5a2b", "B": "c8a070", "w": "e8dcc0", "y": "f2c46b", "e": "1a0f0a"}, "frames": [[
		"o........o",
		"bo......ob",
		"Bbo.oo.obB",
		".Bbobbobb.",
		"..bwwbye..",
		"...bwwb...",
		"....bb....",
		"...o..o...",
	], [
		"..........",
		"..........",
		"oo..oo..oo",
		"bBobbbbobB",
		".bbwwbyeb.",
		"...bwwb...",
		"....bb....",
		"...o..o...",
	]]},
	"baliste": {"pal": {"o": "1a120a", "w": "8a5a2b", "W": "c8a070", "m": "c8d0e0", "M": "7a8090", "r": "c83a2a"}, "frames": [[
		"......m.......",
		"o....oMo....o.",
		"Wo..owmwo..oW.",
		".Wwwwwmwwwww..",
		"..o..owo..o...",
		".....owo......",
		"....owWwo.....",
		"...owWrWwo....",
		"..oWWWWWWWo...",
		"..oo.....oo...",
	], [
		"..............",
		"o....omo....o.",
		".Wo.owMwo..oW.",
		"..WwwwmwwwwW..",
		"..o..owo..o...",
		".....owo......",
		"....owWwo.....",
		"...owWrWwo....",
		"..oWWWWWWWo...",
		"..oo.....oo...",
	]]},
	# Grimoire de l'Épéiste : lames spectrales.
	"blade_dancer": {"base": "duelist", "pal": {"o": "2a1020", "d": "8a3a6a", "m": "f8b8d0", "l": "fff0f6", "S": "b05a8a", "s": "ffe0ee", "k": "2a1020"}},
	"ronin": {"base": "champion_blademaster", "pal": {"o": "0e1a2a", "d": "2a4a7a", "m": "6aa8e8", "l": "c8e8ff", "s": "e8f6ff", "S": "5a7aa8", "b": "1a2a4a", "k": "0e1a2a"}},
	"sword_guard": {"base": "golem", "pal": {"o": "10141c", "d": "4a5468", "m": "8a96ac", "l": "e8eef8", "S": "5a6478", "s": "c8d0e0"}},
	"blade_master_ghost": {"base": "champion_blademaster", "pal": {"o": "2a1a06", "d": "8a6a1a", "m": "f2c46b", "l": "fff2c8", "s": "fffbe8", "S": "b8983a", "b": "5a3a10", "k": "2a1a06"}},
	"flying_sword": {"pal": {"o": "0e1a2a", "l": "9ad8ff", "W": "ffffff", "y": "f2c46b", "b": "6a4a2a"}, "frames": [[
		"...o...",
		"..olo..",
		"..olo..",
		"..oWo..",
		"..olo..",
		"..olo..",
		"..oWo..",
		".oyyyo.",
		"o.oyo.o",
		"...b...",
		"...b...",
		"..oyo..",
		"...o...",
	], [
		"..olo..",
		"..olo..",
		"..oWo..",
		"..olo..",
		"..olo..",
		"..oWo..",
		".oyyyo.",
		"o.oyo.o",
		"...b...",
		"...b...",
		"..oyo..",
		"...o...",
		".......",
	]]},
	# Grimoire du Clerc : anges et lueurs.
	"holy_wisp": {"base": "wisp", "pal": {"y": "f2c46b", "Y": "fff0a0", "w": "ffffff", "k": "8a6a1a"}},
	"cherub": {"base": "pixie", "pal": {"w": "f5e7a0", "W": "fffbe8", "o": "4a3a10", "d": "b89a3a", "e": "8fd0ff", "v": "f2c46b"}},
	"seraph": {"base": "aurora_spirit", "pal": {"o": "4a3a10", "L": "fffbe8", "c": "f2c46b", "e": "ffffff", "m": "b89a3a", "g": "fff0a0", "v": "f5e7a0"}},
	"archangel": {"base": "champion_guardian", "pal": {"o": "3a2a08", "d": "b89a3a", "m": "f5e7a0", "l": "fffbe8", "y": "ffffff", "g": "f2c46b", "k": "4a3a10"}},
	"crystal_guardian": {"base": "golem", "pal": {"o": "1a2a3a", "d": "6ab0d8", "m": "b0e8ff", "l": "ffffff", "S": "8ac8e8", "s": "d8f6ff"}},
	# Grimoire du Nécromancien : morts-vivants.
	# « sheet » : planche d'images de cette largeur (assets/sprites/undead, tools/undead), toutes à la même échelle.
	"skeleton_archer": {"sheet": 60, "rows": 8},
	"bone_arrow": {"pal": {"g": "a8ffc8", "G": "3cd07c", "b": "f4f0d4", "B": "a89c80"}, "frames": [["..g..", "..g..", ".gGg.", ".GgG.", "gG.Gg", "..b..", "..B..", "..b..", "..B..", "..b..", "..B..", "..b..", "G.B.G", "GGbGG", ".GBG.", "G.b.G", "GG.GG"]]},
	"soul_bolt": {"pal": {"o": "0c5a34", "g": "2ad07a", "G": "8cffb8", "w": "f0fff4", "k": "06281a"}, "frames": [["..oooo..", ".ogGGgo.", "ogGwwGgo", "oGkwwkGo", "oGkwwkGo", "ogGkkGgo", ".ogGGgo.", ".ogggGo.", "..oggo..", "..og.o..", "...o...."],
		["..oooo..", ".ogGGgo.", "ogGwwGgo", "oGkwwkGo", "oGkwwkGo", "ogGkkGgo", ".ogGGgo.", ".oGggo..", "..oggo..", "..o.go..", "....o..."]]},
	"tongue": {"pal": {"o": "5a0c28", "d": "a01848", "m": "d83c70", "l": "ff94b4"}, "frames": [["..ooo..", ".ommmo.", "omllmmo", "omlmmdo", "ommmddo", ".omddo.", "..ooo.."]]},
	"tongue_tip": {"pal": {"o": "5a0c28", "d": "a01848", "m": "e0487c", "l": "ffb0c8", "k": "3a0418"}, "frames": [["..ooooo..", ".omllmmo.", "omlmmmmdo", "omlkmkmdo", "ommmmmmdo", "omkmkmkdo", "ommmmmddo", ".omdddoo.", "..ooooo.."]]},
	"ghoul": {"base": "bog_zombie", "pal": {"o": "141018", "s": "7a6a8a", "S": "9a8aaa", "e": "ff3a5a", "m": "3a2a3a", "r": "4a3a5a", "b": "5a4a3a", "g": "2a2a30"}},
	"wraith": {"base": "mist_witch", "pal": {"o": "100a18", "h": "2a1a3a", "s": "8e62e0", "e": "e8d0ff", "f": "5a3a8a", "F": "8e62e0", "L": "c8b0ff"}},
	"bone_golem": {"base": "golem", "pal": {"o": "2a2430", "d": "a89c80", "m": "d8d4c8", "l": "ffffff", "S": "8a8678", "s": "e8e4d8"}},
	"death_knight": {"sheet": 124, "rows": 5},
	"lich": {"sheet": 92, "rows": 8},
	"abomination": {"sheet": 124, "rows": 8},
	# Grimoire du Chevalier : l'Ordre.
	"squire": {"base": "knight", "pal": {"o": "1a120a", "d": "5a3a1a", "m": "8a5a2b", "l": "c8a070", "s": "b8a888", "S": "7a6a5a", "k": "3a2e2a", "b": "7a5230", "B": "d8b048"}},
	"crossbowman": {"base": "slinger", "pal": {"o": "1a140e", "h": "7a849c", "H": "c8d0e0", "s": "e0a882", "e": "2a1a1a", "t": "8a6a3a", "b": "3a2a1a", "c": "c8b890", "l": "4a3a2a", "/": "8a5a2b", "|": "8a5a2b"}},
	"cavalier": {"base": "wolf_rider", "pal": {"o": "16120e", "w": "8a5a2b", "W": "a8743a", "n": "3a2a1a", "e": "1a0f0a", "g": "c8d0e0", "G": "e8eef8", "x": "d8b048", "r": "7a5230", "k": "e8eef8"}},
	"holy_paladin": {"base": "champion_paladin", "pal": {"o": "3a2a08", "d": "b89a3a", "m": "f5e7a0", "l": "fffbe8", "S": "c8a040", "s": "fff0c0", "b": "ffffff"}},
	"fallen_king": {"base": "champion_paladin", "pal": {"o": "0a0610", "d": "2a1a3a", "m": "5a3a8a", "l": "b07cff", "S": "3a2a4a", "s": "8e62e0", "b": "f2c46b"}},
	# Grimoire du Berserker : le clan.
	"raider": {"base": "pillard", "pal": {"o": "1a0c08", "h": "8a2a1a", "H": "b83a2a", "s": "e0a882", "e": "2a1a1a", "r": "f0d23c", "t": "5a3a2a", "b": "2a1e16", "d": "c8d0e0", "l": "4a2a1a"}},
	"war_wolf": {"base": "white_wolf", "pal": {"o": "1a0a0a", "w": "6a3a2a", "W": "4a2a1a", "e": "ff3a3a", "n": "2a1010"}},
	"giant": {"base": "ogre", "pal": {"o": "1a0f0a", "s": "a8705a", "S": "c8905a", "d": "6a4a2a", "e": "ff3a3a", "n": "4a2a1a", "a": "c8d0e0", "A": "ffffff", "f": "4a2a1a", "F": "6a4a2a", "w": "e8e0c8"}},
	"war_totem": {"base": "storm_totem", "pal": {"o": "140808", "w": "6a2a1a", "W": "8a3a2a", "e": "ff6a3a", "y": "d84a2a", "Y": "ff8a3a", "g": "5a2a1a"}},
	"war_chief": {"base": "varg", "pal": {"o": "140808", "h": "3a3a4a", "H": "7a849c", "n": "e8dcc0", "s": "e0a882", "e": "ff3a3a", "B": "4a1a0a", "r": "8a1a1a", "R": "c83a3a", "t": "3a2a1a", "b": "1a0e08", "a": "e8eef8", "w": "4a2a1a", "l": "2a1a10"}},
	"blood_titan": {"base": "ogre", "pal": {"o": "0a0404", "s": "6a1a1a", "S": "8a2a2a", "d": "3a0a0a", "e": "ffea3a", "n": "2a0505", "a": "ff6a3a", "A": "ffd070", "f": "2a0a0a", "F": "4a1a1a", "w": "e8c8c8"}},
	"spirit_bear": {"base": "bear", "pal": {"o": "1a0808", "M": "8a2a1a", "g": "c84a2a", "e": "ffd070", "n": "140808", "w": "e8a070"}},
	"white_wolf": {"pal": {"o": "1a1a24", "w": "e8ecf0", "W": "b8c0cc", "e": "4fe3d2", "n": "2a2a30"}, "frames": [[
		"..............",
		"oo............",
		"owo.......o...",
		"owwoooooooWo..",
		".owwwwwwwwwwo.",
		"oewwwwwwwwwWwo",
		"onwwwwwwwWWwo.",
		".oowWwwwwwwwo.",
		"...oWoooWoowo.",
		"...oo...oo.oo.",
	], [
		"..............",
		"oo............",
		"owo.......o...",
		"owwoooooooWo..",
		".owwwwwwwwwwo.",
		"oewwwwwwwwwWwo",
		"onwwwwwwwWWwo.",
		".oowWwwwwwwwo.",
		"..oWo..oWo.wo.",
		".oo....oo...o.",
	]]},
	"yeti": {"pal": {"o": "14182a", "w": "eef4fa", "W": "b8c8d8", "b": "5a8ab8", "e": "f04a4a", "m": "23395b"}, "frames": [[
		"......oooo......",
		"....oowwwwoo....",
		"...owwwwwwwwo...",
		"..owwbbbbbbwwo..",
		"..owbebbbbebwo..",
		"..owbbbmmbbbwo..",
		".owwwbbbbbbwwwo.",
		"owwwwwwwwwwwwwwo",
		"owwWwwwwwwwwwWwo",
		"owwWwwwwwwwwwWwo",
		"oWWowwwwwwwwoWWo",
		"oo.owwwwwwwwo.oo",
		"...owwwWWwwwo...",
		"...owwwo.owwwo..",
		"...owwo...owwo..",
		"..oooo....oooo..",
	], [
		"......oooo......",
		"....oowwwwoo....",
		"...owwwwwwwwo...",
		"..owwbbbbbbwwo..",
		"..owbebbbbebwo..",
		"..owbbbmmbbbwo..",
		".owwwbbbbbbwwwo.",
		"owwwwwwwwwwwwwwo",
		"owwWwwwwwwwwwWwo",
		"owwWwwwwwwwwwWwo",
		"oWWowwwwwwwwoWWo",
		"oo.owwwwwwwwo.oo",
		"...owwwWWwwwo...",
		"...owwwo.owwwo..",
		"..owwo.....owwo.",
		".oooo......oooo.",
	]]},
	"stalactite_kobold": {"pal": {"o": "101820", "g": "4a7a9a", "G": "7aaac8", "e": "f0d23c", "n": "23395b", "t": "6a5a4a", "b": "3a3a40", "c": "cff4ff"}, "frames": [[
		"....oooo..c.",
		"...ogggGo.c.",
		"..ogeggego.c",
		"..ogggggo.oc",
		"...ognno.oc.",
		"..ottttto.o.",
		".ogtttttgo..",
		"og.ottto.o..",
		"o..ottto....",
		"...obbbo....",
		"...ob.bo....",
		"..oob.boo...",
	], [
		"....oooo..c.",
		"...ogggGo.c.",
		"..ogeggego.c",
		"..ogggggo.oc",
		"...ognno.oc.",
		"..ottttto.o.",
		".ogtttttgo..",
		"og.ottto.o..",
		"o..ottto....",
		"...obbbo....",
		"...ob..bo...",
		"..oob..boo..",
	]]},
	"ice_golem": {"pal": {"o": "14203a", "I": "cfeaff", "i": "8fc0e0", "e": "4fe3d2", "d": "5a8ab8"}, "frames": [[
		"....oooooo....",
		"...oIIiIIIo...",
		"..oIiiiiiIIo..",
		"..oieiiiieio..",
		".oIiiiddiiiIo.",
		"oIIiiiiiiiiIIo",
		"oIooIIIIIIooIo",
		"oIoIiiIIiiIoIo",
		"oIoiiiiiiiioIo",
		"ooiiiiddiiiioo",
		".oiiiiiiiiiio.",
		".oIIio..oiIIo.",
		".oIIo....oIIo.",
		".oooo....oooo.",
	], [
		"....oooooo....",
		"...oIIiIIIo...",
		"..oIiiiiiIIo..",
		"..oieiiiieio..",
		".oIiiiddiiiIo.",
		"oIIiiiiiiiiIIo",
		"oIooIIIIIIooIo",
		"oIoIiiIIiiIoIo",
		"oIoiiiiiiiioIo",
		"ooiiiiddiiiioo",
		".oiiiiiiiiiio.",
		".oIIio..oiIIo.",
		".oIIo....oIIo.",
		".oooo....oooo.",
	]]},
	"blizzard_elemental": {"pal": {"o": "2a4a6a", "w": "eef6ff", "W": "9fd0f0", "e": "23395b", "m": "4f8ab8"}, "frames": [[
		"..o...oo...o..",
		".owo.owwo.owo.",
		"..owwwWWwwwo..",
		".owwWWwwWWwwo.",
		"owwWweWWewWwwo",
		"owWWwwwwwwWWwo",
		".owwwmmmmwwwo.",
		"..owwwwwwwwo..",
		".o.owwWWwwo.o.",
		"owo.owwwwo.owo",
		".o...owwo...o.",
		".....oWWo.....",
		"......ow......",
		".....o.wo.....",
		"......o.......",
	], [
		".owo.owwo.owo.",
		"..o...oo...o..",
		"..owwwWWwwwo..",
		".owwWWwwWWwwo.",
		"owwWweWWewWwwo",
		"owWWwwwwwwWWwo",
		".owwwmmmmwwwo.",
		"..owwwwwwwwo..",
		".o.owwWWwwo.o.",
		"owo.owwwwo.owo",
		".o...owwo...o.",
		".....oWWo.....",
		".....oW.o.....",
		"......owo.....",
		"......o.......",
	]]},
	"aurora_spirit": {"pal": {"o": "0e2a3a", "L": "b0fff0", "c": "4fe3d2", "e": "ffffff", "m": "23395b", "g": "8fd16a", "v": "b07cff"}, "frames": [[
		".....oo.....",
		"....oLLo....",
		"...oLccLo...",
		"..oLceecLo..",
		"..oLccccLo..",
		"...oLmmLo...",
		"..ogLLLLgo..",
		".ogLLccLLgo.",
		"ogLLccccLLgo",
		"oLvLccccLvLo",
		".oLvLLLLvLo.",
		"..ovLvvLvo..",
		"...ovLLvo...",
		"....ovvo....",
		".....oo.....",
	], [
		".....oo.....",
		"....oLLo....",
		"...oLccLo...",
		"..oLceecLo..",
		"..oLccccLo..",
		"...oLmmLo...",
		"..ogLLLLgo..",
		".ogLLccLLgo.",
		"ogLLccccLLgo",
		"oLvLccccLvLo",
		".oLvLLLLvLo.",
		"..ovLvvLvo..",
		"...ovLLvo...",
		"...ovvvvo...",
		"....oooo....",
	]]},
	"ancient_sentinel": {"pal": {"o": "141418", "h": "5a5a68", "s": "8a8a98", "r": "4fe3d2"}, "frames": [[
		"......oooo......",
		".....ohhhho.....",
		"....ohssssho....",
		"...ohsrsrsso....",
		"...ossssssso....",
		"..ohhhhhhhhho...",
		".ossrsssssrsso..",
		"ossssrrrrrsssso.",
		"osoossrssssoosoo",
		"oso.osssssso.oso",
		"oo..ossrssso..oo",
		"....ohhhhhho....",
		"....oss..sso....",
		"....oss..sso....",
		"...ohhh..hhho...",
		"...oooo..oooo...",
	], [
		"......oooo......",
		".....ohhhho.....",
		"....ohssssho....",
		"...ohsrsrsso....",
		"...ossssssso....",
		"..ohhhhhhhhho...",
		".ossrsssssrsso..",
		"ossssrrrrrsssso.",
		"osoossrssssoosoo",
		"oso.osssssso.oso",
		"oo..ossrssso..oo",
		"....ohhhhhho....",
		"....oss..sso....",
		"...oss....sso...",
		"..ohhh....hhho..",
		"..oooo....oooo..",
	]]},
	"rune_sentinel": {"pal": {"o": "141418", "h": "5a5a68", "s": "8a8a98", "r": "4fe3d2", "y": "e0b850", "H": "c8d0e0"}, "frames": [[
		".........oooo.......",
		"........oyyyyo......",
		".......ohhhhhho.....",
		"......ohssssssho....",
		"......osrsssrsso....",
		"......ossssssso.....",
		"......osHHHHHso..oo.",
		".....ohhhhhhhhho.oHo",
		"....osssrsssrssso.Ho",
		"...ossssrrrrrsssso.H",
		"..ossossssrssssosso.",
		"..oso.osssssssso.osH",
		"..oso.oyyyyyyyyo.oHH",
		"..ooo.ossssssso..ooo",
		"......osssrssso.....",
		"......ohhhhhhho.....",
		"......oss...sso.....",
		"......oss...sso.....",
		".....ohhh...hhho....",
		".....oooo...oooo....",
	], [
		".........oooo.......",
		"........oyyyyo......",
		".......ohhhhhho.....",
		"......ohssssssho....",
		"......osrsssrsso....",
		"......ossssssso.....",
		"......osHHHHHso..oo.",
		".....ohhhhhhhhho.oHo",
		"....osssrsssrssso.Ho",
		"...ossssrrrrrsssso.H",
		"..ossossssrssssosso.",
		"..oso.osssssssso.osH",
		"..oso.orrrrrrrro.oHH",
		"..ooo.ossssssso..ooo",
		"......osssrssso.....",
		"......ohhhhhhho.....",
		"......oss...sso.....",
		"......oss...sso.....",
		".....ohhh...hhho....",
		".....oooo...oooo....",
	]]},
	"rune_colossus": {"pal": {"o": "0e0e18", "h": "4a4a5a", "s": "7a7a8a", "y": "f0d23c", "l": "8fd0ff"}, "frames": [[
		"..........oooooooooo..........",
		".........ohhhhhhhhhho.........",
		"........ohssssssssssho........",
		"........ossyssssssyssso.......",
		"........ossssssssssssso.......",
		"........ohssslllllsssho.......",
		".........ohhhhhhhhhhho........",
		"....oooooohhhhhhhhhhhoooooo...",
		"...ohhhhhhssssssssssssshhhhho.",
		"..ohsssssssssslllsssssssssssho",
		"..osssssooosssslssssooossssso.",
		"..ossllsso.ossslllsso.osllsso.",
		"..osssssso.ossssssssso.osssso.",
		"..ohhhhhho.osssllssssso.ohhho.",
		"..osssssso.ossssssssso.osssso.",
		"..ossssso..ohhhhhhhhho..osssso",
		"..ohhhhho..osssssssss..ohhhho.",
		"...oooooo..osss..ssso..oooooo.",
		"...........osss..ssso.........",
		"..........ohhhh..hhhho........",
		"..........oooooo.ooooo........",
	], [
		"..........oooooooooo..........",
		".........ohhhhhhhhhho.........",
		"........ohssssssssssho........",
		"........ossyssssssyssso.......",
		"........ossssssssssssso.......",
		"........ohssslslslsssho.......",
		".........ohhhhhhhhhhho........",
		"....oooooohhhhhhhhhhhoooooo...",
		"...ohhhhhhssssssssssssshhhhho.",
		"..ohsssssssssslllsssssssssssho",
		"..osssssooosssslssssooossssso.",
		"..ossllsso.ossslllsso.osllsso.",
		"..osssssso.ossssssssso.osssso.",
		"..ohhhhhho.osssllssssso.ohhho.",
		"..osssssso.ossssssssso.osssso.",
		"..ossssso..ohhhhhhhhho..osssso",
		"..ohhhhho..osssssssss..ohhhho.",
		"...oooooo..osss..ssso..oooooo.",
		"...........osss..ssso.........",
		"..........ohhhh..hhhho........",
		"..........oooooo.ooooo........",
	]]},
	"body_rune": {"pal": {"o": "1a1430", "d": "3a2a5a", "m": "7a5aa8", "l": "d8c0ff", "s": "ffffff"}, "frames": [[
		"....oo....",
		"...oddo...",
		"..odmmdo..",
		".odmllmdo.",
		"odmlsslmdo",
		"odmlsslmdo",
		".odmllmdo.",
		"..odmmdo..",
		"...oddo...",
		"....oo....",
	], [
		"..........",
		"....oo....",
		"...oddo...",
		"..odmmdo..",
		".odmllmdo.",
		"odmlsslmdo",
		".odmllmdo.",
		"..odmmdo..",
		"...oddo...",
		"....oo....",
	]]},
	"rune_cart": {"pal": {"o": "10140e", "w": "6a4a2a", "W": "8a6a3a", "r": "4fe3d2", "y": "f2c46b", "Y": "fff6c8", "m": "8a8a98"}, "frames": [[
		"..........y..........",
		".........oYo.........",
		"...ooooooooooooooo...",
		"..owwWWWWWWWWWWWwwo..",
		"..owrwwwwrwwwwrwwwo..",
		"..owwwwwwwwwwwwwwwo..",
		"..owwWWWWWWWWWWWwwo..",
		"..ooooooooooooooooo..",
		"...omo.........omo...",
		"..ommmo.......ommmo..",
		"...omo.........omo...",
	], [
		"..........y..........",
		".........oYo.........",
		"...ooooooooooooooo...",
		"..owwWWWWWWWWWWWwwo..",
		"..owrwwwwrwwwwrwwwo..",
		"..owwwwwwwwwwwwwwwo..",
		"..owwWWWWWWWWWWWwwo..",
		"..ooooooooooooooooo..",
		"...o.o.........o.o...",
		"..ommmo.......ommmo..",
		"...o.o.........o.o...",
	]]},
	# Zone 5 : Désert de Verre (étape 15.1).
	"glass_scarab": {"pal": {"o": "2a1408", "g": "f2d48b", "G": "fff6d0", "r": "ff7a2a", "e": "fff0a0", "l": "8a5a2b"}, "frames": [[
		"....oooo....",
		"..oogGGgoo..",
		".ogGgggrgGo.",
		"ogggrrrgggGo",
		"oggrrerrgggo",
		"ogggrrrggggo",
		".oggggggggo.",
		"..oooooooo..",
		".lo.l..l.ol.",
		"l...l..l...l",
	], [
		"....oooo....",
		"..oogGGgoo..",
		".ogGgggrgGo.",
		"ogggrrrgggGo",
		"oggrrerrgggo",
		"ogggrrrggggo",
		".oggggggggo.",
		"..oooooooo..",
		"..l.l..l.l..",
		".l..l..l..l.",
	]]},
	"mummy_archer": {"pal": {"o": "1a140e", "m": "e8dcc0", "M": "b8a888", "e": "3fc1c9", "b": "8a5a2b"}, "frames": [[
		"....oooo....",
		"...ommMMo...",
		"...oeMMeo.b.",
		"...ommmmo..b",
		"....oMMo...b",
		"..ommmmmmo.b",
		".omMmmmmMmob",
		".om.ommmo.ob",
		"....oMmmo..b",
		"....ommmo.b.",
		"....oMmMo...",
		"....om.mo...",
		"...ooo.ooo..",
	], [
		"....oooo....",
		"...ommMMo...",
		"...oeMMeo.b.",
		"...ommmmo..b",
		"....oMMo...b",
		"..ommmmmmo.b",
		".omMmmmmMmob",
		".om.ommmo.ob",
		"....oMmmo..b",
		"....ommmo.b.",
		"....oMmMo...",
		"...om...mo..",
		"..ooo...ooo.",
	]]},
	"mirror_construct": {"pal": {"o": "1a1a24", "s": "c8a060", "S": "e8c890", "g": "bfe6f0", "G": "ffffff", "t": "3fc1c9", "e": "f2c46b"}, "frames": [[
		"....oooooo....",
		"...oSSSSSSo...",
		"...oSeSSeSo...",
		"....osssso....",
		"..oooooooooo..",
		".osoggGGggoso.",
		"osSogGggtgoSso",
		"osSoggggggoSso",
		"osSogtggGgoSso",
		"oso.oggggo.oso",
		"oo..oooooo..oo",
		"....oss.sso...",
		"....oss..sso..",
		"...ooo....ooo.",
	], [
		"....oooooo....",
		"...oSSSSSSo...",
		"...oSeSSeSo...",
		"....osssso....",
		"..oooooooooo..",
		".osoggGggGoso.",
		"osSoggGgtgoSso",
		"osSogGggggoSso",
		"osSogtgGggoSso",
		"oso.oggggo.oso",
		"oo..oooooo..oo",
		"...oss..sso...",
		"...oss...sso..",
		"..ooo.....ooo.",
	]]},
	"college_specter": {"pal": {"o": "1a1430", "r": "4a3a7a", "R": "7a6ab8", "e": "f0e8ff", "b": "f2c46b", "w": "a898e0"}, "frames": [[
		"....oooo....",
		"...orRRro...",
		"..orRRRRro..",
		"..orooooro..",
		"..oroeeoro..",
		"..orooooro..",
		".orRrrrrRro.",
		"orRrrbbrrRro",
		"orrrrbbrrrro",
		".orrrrrrrro.",
		"..orrrrrro..",
		"...owrrwo...",
		"....w..w....",
	], [
		"....oooo....",
		"...orRRro...",
		"..orRRRRro..",
		"..orooooro..",
		"..oroeeoro..",
		"..orooooro..",
		".orRrrrrRro.",
		"orRrrbbrrRro",
		"orrrrbbrrrro",
		".orrrrrrrro.",
		"..orrrrrro..",
		"...orwwro...",
		".....ww.....",
	]]},
	"solar_priestess": {"pal": {"o": "2a1a0e", "s": "c88a60", "w": "f4f1e8", "W": "d8c8a8", "y": "e6c15a", "Y": "fff0a0", "h": "1a1a2a", "t": "3fc1c9"}, "frames": [[
		"...oyyyyo..y",
		"..oyYttYyoyY",
		"...ohhhho..y",
		"..ohsssho..o",
		"..ohstsho..o",
		"...osyso...o",
		"..owwwwwo..o",
		".owWwywWwooo",
		".osowywowso.",
		"...owywwo..o",
		"...owwwWo..o",
		"..owwwwwwo.o",
		"..oWwwwwWo.o",
		"..oooooooo.o",
	], [
		"...oyyyyo.Yy",
		"..oyYttYyoYY",
		"...ohhhho.yY",
		"..ohsssho..o",
		"..ohstsho..o",
		"...osyso...o",
		"..owwwwwo..o",
		".owWwywWwooo",
		".osowywowso.",
		"...owywwo..o",
		"...owwwWo..o",
		"..owwwwwwo.o",
		"..oWwwwwWo.o",
		"..oooooooo.o",
	]]},
	"crystal_scorpion": {"pal": {"o": "101820", "c": "8fe3f2", "C": "e8ffff", "d": "3a8aa8", "e": "ff4a8a", "s": "f2c46b"}, "frames": [[
		"..........ooo...",
		".........oCcso..",
		"..........ocso..",
		"...........oco..",
		"....oooooooocco.",
		"..oocCccCccccco.",
		".oecccdccdcccco.",
		"occo.occccdccco.",
		"oo..o.o.o.o.oo..",
		"...o.o.o.o.o....",
	], [
		".........ooo....",
		"........oCcso...",
		".........ocso...",
		"..........occo..",
		"....oooooooocco.",
		"..oocCccCccccco.",
		".oecccdccdcccco.",
		"occo.occccdccco.",
		".o.o.o.o.o.o.o..",
		"o.o.o.o.o.o.o...",
	]]},
	"glass_mirror": {"pal": {"o": "2a1a0e", "f": "c8a060", "F": "e8c890", "g": "bfe6f0", "G": "ffffff", "t": "3fc1c9"}, "frames": [[
		"...oooo...",
		"..oFFFFo..",
		".oFggGgFo.",
		".ofgGggfo.",
		".ofgggtfo.",
		".ofggggfo.",
		".ofGgggfo.",
		".ofgtggfo.",
		".ofggGgfo.",
		".ofggggfo.",
		".ofgggGfo.",
		".oFffffFo.",
		"..offffo..",
		"...offo...",
		"..offffo..",
		".oooooooo.",
	], [
		"...oooo...",
		"..oFFFFo..",
		".oFgGggFo.",
		".ofggGgfo.",
		".ofgtggfo.",
		".ofggGgfo.",
		".ofggggfo.",
		".ofgggtfo.",
		".ofgGggfo.",
		".ofggggfo.",
		".ofGgggfo.",
		".oFffffFo.",
		"..offffo..",
		"...offo...",
		"..offffo..",
		".oooooooo.",
	]]},
	"sun_scarab": {"pal": {"o": "1a0e06", "g": "b8862a", "G": "f2c46b", "h": "8a5a1a", "Y": "fff0a0", "y": "ffd070", "r": "ff7a2a", "R": "ffb050", "l": "5a3a1a", "e": "3fc1c9"}, "frames": [[
		".................oooooo...",
		"...............ooRRRRRRoo.",
		"..............oRYYYRRRRrro",
		"..............oRYYRRRRRrro",
		"....oooooooo..oRRRRRRRRrro",
		"...oGGGGGGGGo.orRRRRRRrrro",
		"..oGgGGgGGgGGoorRRRRRrrrro",
		".oGggggggggggGoorrrRRrrro.",
		"oGgggggggggggggoorrrrrrro.",
		"ogghggggggghgggoe.oooooo..",
		"oggghgggggghggggoo........",
		"ogggghhhhhhgggggeo........",
		".oggggggggggggggo.........",
		"..oooooooooooooo..........",
		"..lo.l..l..l..ol..........",
		".l...l..l..l...l..........",
	], [
		".................oooooo...",
		"...............ooRRRRRRoo.",
		"..............oRRYYYRRRrro",
		"..............oRRYYRRRRrro",
		"....oooooooo..oRRRRRRRRrro",
		"...oGGGGGGGGo.orRRRRRRrrro",
		"..oGgGGgGGgGGoorRRRRRrrrro",
		".oGggggggggggGoorrrRRrrro.",
		"oGgggggggggggggoorrrrrrro.",
		"ogghggggggghgggoe.oooooo..",
		"oggghgggggghggggoo........",
		"ogggghhhhhhgggggeo........",
		".oggggggggggggggo.........",
		"..oooooooooooooo..........",
		"...l.l..l..l.l............",
		"..l..l..l..l..l...........",
	]]},
	"glass_sphinx": {"pal": {"o": "120e1a", "g": "cfe8f0", "G": "ffffff", "d": "8aa8c0", "y": "e6c15a", "Y": "fff0a0", "v": "6a3aa8", "e": "b07cff", "s": "a8c0d0"}, "frames": [[
		"...........oooooo............",
		".........ooyYyyYyoo..........",
		"........oyggyggyggyo.........",
		".......oyggggggggggyo........",
		".......oyggoeggeoggyo........",
		"......oyygggggggggggyyo......",
		"......oyygggsddsgggyyo.......",
		".....oyyyogggggggggoyyyo.....",
		".....oyyyyogggvgggoyyyyo.....",
		"....oyyyyyoogggggooyyyyyo....",
		"...oggggggggggggggggggggo....",
		"..oggdgggggggvvgggggggdggo...",
		"..ogggggggggvvvvgggggggggo...",
		"..oggdggggggvvvvggggggdggo...",
		"..oggggggggggvvggggggggggo...",
		"..ogggggggggggggggggggggggo..",
		".oggggoggggggggggggggoggggo..",
		".oGgggo.ogggggggggggo.ogggGo.",
		".ogggo..ooooooooooooo..oggo..",
		"oggGgo................ogGggo.",
		"ooooo..................ooooo.",
	], [
		"...........oooooo............",
		".........ooyYyyYyoo..........",
		"........oyggyggyggyo.........",
		".......oyggggggggggyo........",
		".......oyggoeggeoggyo........",
		"......oyygggggggggggyyo......",
		"......oyygggsddsgggyyo.......",
		".....oyyyogggggggggoyyyo.....",
		".....oyyyyogggvgggoyyyyo.....",
		"....oyyyyyoogggggooyyyyyo....",
		"...oggggggggggggggggggggo....",
		"..oggdgggggggvvgggggggdggo...",
		"..ogggggggggvvvvgggggggggo...",
		"..oggdgggggvvvvvvgggggdggo...",
		"..oggggggggggvvggggggggggo...",
		"..ogggggggggggggggggggggggo..",
		".oggggoggggggggggggggoggggo..",
		".oGgggo.ogggggggggggo.ogggGo.",
		".ogggo..ooooooooooooo..oggo..",
		"oggGgo................ogGggo.",
		"ooooo..................ooooo.",
	]]},
	"desert_caravan": {"pal": {"o": "1a1008", "c": "c89a5a", "C": "e8c08a", "p": "8a2a2a", "P": "c84a3a", "y": "f2c46b", "w": "6a4a2a", "e": "1a1008"}, "frames": [[
		".oo..................",
		"oCCo.................",
		"oeCo.................",
		".oCo........oooooo...",
		".oCco...ooooPpPpPpo..",
		"..oCco.oCcoPpyypPpo..",
		"..oCCcoCCCCoPpPpPpo..",
		"...oCCCCCCCCooooooo..",
		"...ocCCCCCCCCCCco....",
		"....occccccccccco....",
		"....oco.oco.oco.oco..",
		"....oco.oco.oco.oco..",
		"...ooo.ooo.ooo.ooo...",
	], [
		".oo..................",
		"oCCo.................",
		"oeCo.................",
		".oCo........oooooo...",
		".oCco...ooooPpPpPpo..",
		"..oCco.oCcoPpyypPpo..",
		"..oCCcoCCCCoPpPpPpo..",
		"...oCCCCCCCCooooooo..",
		"...ocCCCCCCCCCCco....",
		"....occccccccccco....",
		"...oco.oco..oco.oco..",
		"..oco..oco...oco.oco.",
		".ooo..ooo...ooo..ooo.",
	]]},
	"sand_jackal": {"base": "white_wolf", "pal": {"o": "2a1a0e", "w": "d8a860", "W": "a87838", "e": "f0d23c", "n": "2a1a10"}},
	"sandstone_golem": {"base": "ice_golem", "pal": {"o": "2a1a0e", "I": "e8c890", "i": "c8a060", "e": "3fc1c9", "d": "8a5a2b"}},
	# Zone 6 : Forêt Cendrée.
	"ash_wyrm": {"pal": {"o": "0e0808", "s": "2a2026", "S": "4a3a40", "w": "3a1010", "W": "8a2a1a", "b": "1a1414", "h": "d8c8b0", "e": "ffd070", "t": "ff6a2a", "k": "ff9b4a"}, "frames": [[
		"b..........................b",
		"bW........................Wb",
		"bWW.......h......h.......WWb",
		".bWW.......h....h.......WWb.",
		".bWWW......hooooh......WWWb.",
		"..bWWW....oSSssSSo....WWWb..",
		"..bWWww..oSssssssSo..wwWWb..",
		"...bWWwwoSsessssesSowwWWb...",
		"...bWwwwoSssssssssSowwwWb...",
		"....bwwwoSsssttsssSowwwb....",
		"....bwwooSssttttssSoowwb....",
		".....booSSsskkkkssSSoob.....",
		"......oSSsskkkkkkssSSo......",
		".....oSSssskkkkkksssSSo.....",
		"....oSo.oSsskkkkssSo.oSo....",
		"...oso...oSsskkssSo...oso...",
		"...oo.....osssssso.....oo...",
		"...........osssso...........",
	], [
		"............................",
		"............................",
		"..........h......h..........",
		"...........h....h...........",
		"...........hooooh...........",
		"..........oSSssSSo..........",
		".........oSssssssSo.........",
		"......bboSsessssesSobb......",
		"....bbWWoSssssssssSoWWbb....",
		"..bbWWWwoSsssttsssSowWWWbb..",
		".bWWWwwooSssttttssSoowwWWWb.",
		"bWWwwwooSSsskkkkssSSoowwwWWb",
		"bWwwo.oSSsskkkkkkssSSo.owwWb",
		"bw...oSSssskkkkkksssSSo...wb",
		"....oSo.oSsskkkkssSo.oSo....",
		"...oso...oSsskkssSo...oso...",
		"...oo.....osssssso.....oo...",
		"...........osssso...........",
	]]},
	"dragon_egg": {"pal": {"o": "1a0e08", "s": "4a2a22", "S": "6a3a2a", "r": "ff6a2a", "R": "ffd070"}, "frames": [[
		"...oooo...",
		"..oSSSSo..",
		".oSssrsSo.",
		".osssssso.",
		"oSsrsssSso",
		"osssssrsso",
		"ossrssssso",
		"oSsssssrSo",
		".ossrssso.",
		".oSsssSso.",
		"..oooooo..",
	], [
		"...oooo...",
		"..oSSSSo..",
		".oSssRsSo.",
		".osssssso.",
		"oSsRsssSso",
		"osssssRsso",
		"ossRssssso",
		"oSsssssRSo",
		".ossRssso.",
		".oSsssSso.",
		"..oooooo..",
	]]},
	"wyvernling": {"pal": {"o": "1a0806", "r": "8a1a1a", "R": "d8402a", "g": "6a2418", "G": "a83a22", "e": "ffd070", "t": "4a1810"}, "frames": [[
		"R...........R",
		"rR.........Rr",
		"rrR..ooo..Rrr",
		".rrRoGGgoRrr.",
		"..rogGegGor..",
		"...oggggggo..",
		"....oggggo...",
		"....og.og.tt.",
		"....o..o...t.",
	], [
		".............",
		".............",
		".....ooo.....",
		"....oGGgo....",
		"rRRogGegGoRRr",
		".rrrggggggrr.",
		"..r.oggggo.r.",
		"....og.og.tt.",
		"....o..o...t.",
	]]},
	"minor_phoenix": {"pal": {"o": "5a1a08", "y": "ff9b2a", "Y": "ffd070", "r": "d83a1a", "e": "fff6d0"}, "frames": [[
		"......Y......",
		".....yYy.....",
		"Y....oyo....Y",
		"yY..oyeyo..Yy",
		"ryYoyyyyyoYyr",
		".ryyyyYyyyyr.",
		"..rryyyyyrr..",
		"....oyyyo....",
		"....ryryr....",
		"...r.ryr.r...",
		"......r......",
	], [
		"......Y......",
		".....yYy.....",
		".....oyo.....",
		"....oyeyo....",
		"..YoyyyyyoY..",
		".YyyyyYyyyyY.",
		"yYrryyyyyrrYy",
		"r...oyyyo...r",
		"....ryryr....",
		"...r.ryr.r...",
		"......r......",
	]]},
	"ancient_drake": {"base": "ash_wyrm", "pal": {"o": "1a0806", "s": "8a2a1a", "S": "c84a2a", "w": "5a1a10", "W": "b8582a", "b": "3a1a10", "h": "e8dcc0", "e": "fff0a0", "t": "ffb050", "k": "d8a050"}},
	"ember_imp": {"base": "ice_goblin", "pal": {"o": "1a0806", "f": "8a2a1a", "F": "c84a2a", "s": "d8602a", "S": "ff9b4a", "e": "fff06a", "m": "3a0a0a", "c": "ffd070", "b": "2a1410"}},
	"salamander": {"pal": {"o": "2a0e06", "g": "d8602a", "G": "ff9b4a", "y": "ffd070", "e": "fff0a0"}, "frames": [[
		"...oo...........",
		"..oGgoooooo.....",
		".oeggGyggyGoo...",
		"ogggggggggggGoo.",
		".ooggoooggoo.oGo",
		"..o.o...o.o...oo",
	], [
		"...oo...........",
		"..oGgoooooo.....",
		".oeggGyggyGoo...",
		"ogggggggggggGoo.",
		".ooggoooggoo.oGo",
		"...o.o...o.o..oo",
	]]},
	"drakonid": {"base": "clan_guard", "pal": {"o": "1a0806", "g": "8a3a22", "G": "b8582a", "e": "ffd070", "t": "e8dcc0", "m": "6a5a50", "M": "a89a88", "w": "5a2a1a", "W": "c8843a", "y": "ff9b4a", "l": "3a1a10"}},
	"magma_golem": {"base": "ice_golem", "pal": {"o": "0e0808", "I": "4a3a36", "i": "2a2224", "e": "ffd070", "d": "ff6a2a"}},
	"wyrm_cultist": {"base": "renegade_adept", "pal": {"o": "140606", "h": "5a1414", "H": "8a2a1a", "s": "c8a088", "e": "ffb050", "p": "c83a1a", "P": "ffd070"}},
	"ash_demon": {"base": "ogre", "pal": {"o": "0a0606", "s": "3a2a2a", "S": "5a4040", "d": "1e1414", "e": "ffd070", "n": "ff6a2a", "a": "ff6a2a", "A": "ffd070", "f": "2a1a1a", "F": "4a2a22", "w": "e8dcc0"}},
	"refugee_convoy": {"base": "caravan", "pal": {"o": "140c08", "c": "b8ac98", "C": "8a8478", "w": "5a3a22", "W": "7a5230", "k": "2a1a10", "y": "ff9b4a", "r": "6a2a1a"}},
	# Acte 6 : Ignara, les compagnons marqués par le Wyrm (et leur Héritage de cendre), la Marque du Wyrm.
	"ignara": {"base": "mage", "pal": {"o": "1a0806", "H": "b02a22", "h": "7a1a1a", "C": "d8502a", "c": "8a2a1a", "t": "f2c46b", "b": "5a3020", "s": "8a4a2a", "g": "ffd070", "w": "fff6d0", "k": "2a1410"}},
	"brann_cendre": {"base": "brann", "pal": {"o": "0e0808", "s": "6a6a74", "S": "3a3a44", "n": "c8b8a0", "R": "ff6a2a", "r": "8a2a1a", "B": "ffb050", "b": "4a3020", "y": "ff9b4a", "k": "1a1414"}},
	"sylwen_cendre": {"base": "sylwen", "pal": {"o": "0e0808", "G": "5a3a30", "g": "3a2420", "e": "d8a890", "h": "ffb050", "H": "c86a2a", "l": "4a3020", "q": "3a2a1a", "w": "c8b8a8", "c": "4a2a24", "C": "6a3a2a", "k": "1a1414"}},
	"krag_cendre": {"base": "krag", "pal": {"o": "0e0808", "g": "6a4a3a", "G": "8a6a5a", "h": "1a0e0c", "H": "3a2420", "f": "8a4a2a", "F": "c8642a", "l": "3a2a20", "a": "ffb050", "A": "c86a2a", "w": "4a2a1a", "r": "ff6a2a"}},
	"nyx_cendre": {"base": "nyx", "pal": {"o": "0e0808", "w": "5a3a30", "W": "8a5a40", "x": "ffb050", "h": "c8a8a0", "H": "e8d0c0", "d": "3a1a14", "D": "6a2a1a", "s": "c8a090", "g": "ff6a2a"}},
	"ssareth": {"base": "renegade_adept", "pal": {"o": "0a1a14", "h": "3a7aa0", "H": "8ab8c0", "s": "6aa880", "e": "fff06a", "p": "d0e8ec", "P": "4fe3d2"}},
	"mere_dragon": {"base": "ash_wyrm", "pal": {"o": "2a1006", "s": "c8702a", "S": "f0a050", "w": "8a3a1a", "W": "e8903a", "b": "5a2a10", "h": "f0e0c0", "e": "fff6c0", "t": "ffe0a0", "k": "ffd890"}},
	"wyrm_mark": {"base": "body_rune", "pal": {"o": "2a0806", "d": "6a1a0a", "m": "d84a1a", "l": "ffb050", "s": "fff0a0"}},
	# Zone 7 : Cité Engloutie.
	"young_kraken": {"pal": {"o": "120a1e", "s": "6a3a8a", "S": "9a5ab8", "e": "fff06a", "E": "ffffff", "t": "b87ad8"}, "frames": [[
		"......oooooooo......",
		"....ooSSSSSSSSoo....",
		"...oSSssssssssSSo...",
		"..oSsssssSSsssssSo..",
		"..oSsseesssseessSo..",
		"..osssEesssseEssso..",
		"..oSsssss..sssssSo..",
		"...oSssss..ssssSo...",
		"..ooSssssssssssSoo..",
		".oto.osttoottso.oto.",
		"ot.ot.ot.oo.to.to.to",
		"to.to..to..ot..ot.ot",
		"o..ot...otto...to..o",
		"...o.....oo.....o...",
	], [
		"......oooooooo......",
		"....ooSSSSSSSSoo....",
		"...oSSssssssssSSo...",
		"..oSsssssSSsssssSo..",
		"..oSsseesssseessSo..",
		"..osssEesssseEssso..",
		"..oSsssss..sssssSo..",
		"...oSssss..ssssSo...",
		"..ooSssssssssssSoo..",
		"..oto.ottootto.oto..",
		".ot..to.toot.ot..to.",
		"ot...ot.otto.to...to",
		".o....o..oo..o....o.",
		"....................",
	]]},
	"leviathan": {"pal": {"o": "06101a", "s": "1e4a6a", "S": "3a7aa0", "f": "2a8a9a", "F": "6fdccf", "e": "fff06a", "E": "ffffff", "k": "9fe0e8", "t": "f0f8ff"}, "frames": [[
		"............................",
		"f..........................f",
		"Ff..........oooo..........fF",
		".Ff.......ooSSSSoo.......fF.",
		".FFf.....oSSssssSSo.....fFF.",
		"..FFf...oSssssssssSo...fFF..",
		"..fFFf.oSssssssssssSo.fFFf..",
		"...fFFoSsssesEEsesssSoFFf...",
		"....fFoSssssessessssSoFf....",
		".....oSsssssskkssssssSo.....",
		".....oSsssskkkkkkssssSo.....",
		"......oSssktkkkktkssSo......",
		"......oSsskttkkttkssSo......",
		".......oSsskkkkkkssSo.......",
		"........oSssssssssSo........",
		".........oSssssssSo.........",
		"..........oSssssSo..........",
		"...........osssso...........",
	], [
		"............................",
		"............................",
		"............oooo............",
		"..........ooSSSSoo..........",
		".........oSSssssSSo.........",
		"ff......oSssssssssSo......ff",
		"FFf....oSssssssssssSo....fFF",
		".FFf..oSsssesEEsesssSo..fFF.",
		".fFFf.oSssssessessssSo.fFFf.",
		"..fFFoSsssssskkssssssSoFFf..",
		"...ffoSssskkkkkkkksssSoff...",
		"......oSssktkkkktkssSo......",
		"......oSsskttkkttkssSo......",
		".......oSsskkkkkkssSo.......",
		"........oSssssssssSo........",
		".........oSssssssSo.........",
		"..........oSssssSo..........",
		"...........osssso...........",
	]]},
	"diving_bell": {"pal": {"o": "1a120a", "y": "a87a28", "Y": "f2c46b", "b": "4fe3d2", "w": "c8d0e0"}, "frames": [[
		"....oooo....",
		"...oyYYyo...",
		"..oyYYYYyo..",
		".oyYoooyYyo.",
		".oyYobboyyo.",
		".oyYobboyyo.",
		".oyYoooyYyo.",
		".oyyYYYYyyo.",
		"oyyyyyyyyyyo",
		"oooooooooooo",
		".o.w....w.o.",
		"..w......w..",
	]]},
	"fishman": {"base": "ice_goblin", "pal": {"o": "0a1a20", "f": "2a6a7a", "F": "4fa8b8", "s": "5ab8b0", "S": "8fe0d8", "e": "fff06a", "m": "0a2a3a", "c": "8fe0ff", "b": "1a3a4a"}},
	"thunder_eel": {"base": "salamander", "pal": {"o": "0a1428", "g": "2a4a8a", "G": "4a72c0", "y": "fff06a", "e": "fff0a0"}},
	"titan_crab": {"base": "crystal_scorpion", "pal": {"o": "1a0808", "c": "c8402a", "C": "f07a5a", "d": "8a2418", "e": "fff06a", "s": "ffd0a0"}},
	"naga_archer": {"base": "mummy_archer", "pal": {"o": "0a1a14", "m": "4a9a6a", "M": "2a6a4a", "e": "fff06a", "b": "6a4a2a"}},
	"coral_guard": {"base": "clan_guard", "pal": {"o": "1a0a10", "g": "e86a8a", "G": "ff9ab0", "e": "8fe0ff", "t": "ffe0e8", "m": "4a7a9a", "M": "8fb8d0", "w": "c8402a", "W": "f07a5a", "y": "fff0a0", "l": "3a1a20"}},
	"tide_mage": {"base": "renegade_adept", "pal": {"o": "0a0e1a", "h": "1a3a6a", "H": "2a5a9a", "s": "a8c8d0", "e": "8fe0ff", "p": "2a8ab8", "P": "bff6ff"}},
	"siren": {"base": "solar_priestess", "pal": {"o": "0a1a1e", "s": "9ad8d0", "w": "4fe3d2", "W": "2a8a9a", "y": "bff6ff", "Y": "ffffff", "h": "1a4a6a", "t": "fff06a"}},
	"abyss_horror": {"base": "slime_abomination", "pal": {"o": "060a14", "v": "1e2a5a", "V": "3a4a8a", "e": "8fe0ff", "m": "0a1028", "w": "c8d8f0", "B": "4fe3d2"}},
	"cross": {"pal": {"g": "6fe39a", "o": "0f2a18"}, "frames": [[
		".ooo.",
		"oggo.",
		"ogggo",
		".ggo.",
		".oo..",
	]]},
	"px": {"pal": {"w": "ffffff"}, "frames": [["w"]]},
}

static var _texture: ImageTexture
## Héros : apparence et race (création de personnage) ; « player » est généré à la volée.
static var _player_look: Dictionary = {}
static var _player_race := "elfe"
static var _player_key := ""
static var _player_class := "mage"
static var _frames: Dictionary = {} ## clé -> Array[Dictionary{uv: Rect2, px: Rect2i, w, h}]
static var _singles: Dictionary = {}


static func texture() -> ImageTexture:
	if _texture == null:
		_build()
	return _texture


## Image n° « index » (modulo) du sprite « name » ; « element » pour les sprites recolorés.
static func frame(name: String, element: String = "", index: int = 0) -> Dictionary:
	if _texture == null:
		_build()
	var key := name
	if _recolor(name):
		key = name + "@" + (element if ELEM.has(element) or (name == "bouffee" and PUFF_PAL.has(element)) else "physique")
	var arr: Array = _frames.get(key, _frames.get("familiar@physique"))
	return arr[index % arr.size()]


static func height_m(name: String) -> float:
	if name == "player":
		return float(PlayerLook.palette(_player_look, _player_race)["height"])
	return float(HEIGHT_M.get(name, 0.7))


## Apparence du héros pour le combat ; reconstruit l'atlas si elle a changé.
static func set_player(look: Dictionary, race: String, cls: String = "mage") -> void:
	var k := PlayerLook.key(look, race) + "|" + cls
	if k == _player_key:
		return
	_player_key = k
	_player_look = look.duplicate()
	_player_race = race
	_player_class = cls
	_texture = null
	for key in _singles.keys():
		if str(key).begins_with("player#"):
			_singles.erase(key)


static func frame_count(name: String) -> int:
	if _texture == null:
		_build()
	var key := name + "@physique" if _recolor(name) else name
	return (_frames.get(key, [0]) as Array).size()


static func _recolor(name: String) -> bool:
	return RECOLOR.has(name) or SHOTS.has(name) or DRAWN.has(name)


## Texture autonome d'une image de sprite (icônes de l'interface).
static func single(name: String, index: int = 0) -> ImageTexture:
	var key := "%s#%d" % [name, index]
	if not _singles.has(key):
		var imgs := _images_for(name, "")
		_singles[key] = ImageTexture.create_from_image(imgs[index % imgs.size()])
	return _singles[key]


static func _build() -> void:
	var entries: Array = [] # [key, Image]
	for img in _images_for("player", ""):
		entries.append(["player", img])
	for name in DEFS.keys() + SHOTS + DRAWN + ROCKS:
		if _recolor(str(name)):
			for el in ELEM.keys() + (PUFF_PAL.keys() if str(name) == "bouffee" else []):
				var imgs := _images_for(str(name), str(el))
				for i in range(imgs.size()):
					entries.append([str(name) + "@" + str(el), imgs[i]])
		else:
			for img in _images_for(str(name), ""):
				entries.append([str(name), img])
	# Rangement en étagères.
	var atlas_w := 512
	var x := 1
	var y := 1
	var shelf_h := 0
	var places: Array = []
	for e in entries:
		var img: Image = e[1]
		if x + img.get_width() + 1 > atlas_w:
			x = 1
			y += shelf_h + 1
			shelf_h = 0
		places.append(Vector2i(x, y))
		x += img.get_width() + 1
		shelf_h = maxi(shelf_h, img.get_height())
	var atlas_h := 1
	while atlas_h < y + shelf_h + 2:
		atlas_h *= 2
	var atlas := Image.create_empty(atlas_w, atlas_h, false, Image.FORMAT_RGBA8)
	atlas.fill(Color(0, 0, 0, 0))
	_frames.clear()
	for i in range(entries.size()):
		var key: String = entries[i][0]
		var img: Image = entries[i][1]
		var p: Vector2i = places[i]
		atlas.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), p)
		var uv := Rect2(Vector2(p) / Vector2(atlas_w, atlas_h), Vector2(img.get_size()) / Vector2(atlas_w, atlas_h))
		if not _frames.has(key):
			_frames[key] = []
		(_frames[key] as Array).append({"uv": uv, "px": Rect2i(p, img.get_size()), "w": img.get_width(), "h": img.get_height()})
	_texture = ImageTexture.create_from_image(atlas)


const PUFF_N := 7 ## images d'une bouffée : du blanc brûlant à la fumée trouée


## Bouffée d'explosion (sorts) : boule bosselée éclairée du haut, qui refroidit puis se troue en fumée.
static func _gen_puff(element: String, i: int) -> Image:
	var n := 22
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var ec: Array = ELEM[element] if ELEM.has(element) else PUFF_PAL[element]
	var ramp: Array[Color] = [Color.WHITE, Color(str(ec[3])).lightened(0.45), Color(str(ec[3])), Color(str(ec[2])),
		Color(str(ec[2])).lerp(Color(str(ec[1])), 0.55), Color(str(ec[1])), Color(str(ec[0])).lerp(Color("241e2a"), 0.45), Color("241e2a").lerp(Color(str(ec[0])), 0.25)]
	if element == "feu":
		ramp = [Color("fffbe6"), Color("ffe98a"), Color("ffc23c"), Color("ff8a26"), Color("e4501c"), Color("9c2c16"), Color("4a2028"), Color("2c222c")]
	var rng := RandomNumberGenerator.new()
	rng.seed = 41
	# Bosses de la bouffée : position, rayon.
	var lobes: Array[Vector3] = [Vector3(0.0, 0.0, 0.62)]
	for k in range(7):
		var a := TAU * float(k) / 7.0 + rng.randf() * 0.5
		lobes.append(Vector3(cos(a) * 0.52, sin(a) * 0.5, rng.randf_range(0.3, 0.44)))
	var holes := FastNoiseLite.new()
	holes.seed = 7
	holes.frequency = 0.17
	var heat := float(i) / float(PUFF_N - 1)
	for y in range(n):
		for x in range(n):
			var p := Vector2((float(x) + 0.5) / float(n) * 2.0 - 1.0, (float(y) + 0.5) / float(n) * 2.0 - 1.0)
			var best := -1.0
			var shade := 0.0
			for lb in lobes:
				var q := (p - Vector2(lb.x, lb.y)) / lb.z
				var d := 1.0 - q.length()
				if d > best:
					best = d
					shade = q.y * 0.55 - q.x * 0.2
			if best <= 0.0:
				continue
			if heat > 0.55 and holes.get_noise_2d(float(x), float(y) + 40.0) * 0.5 + 0.5 < (heat - 0.55) * 1.35:
				continue
			var v := heat * 5.6 + (1.0 - best) * 1.5 + shade * 1.1 + (0.0 if i > 0 else -0.8)
			img.set_pixel(x, y, ramp[clampi(int(v), 0, ramp.size() - 1)])
	return img


static func _gen_rock() -> Image:
	var n := 28
	var img := Image.create_empty(n, n, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var bump := FastNoiseLite.new()
	bump.seed = 5
	bump.frequency = 0.9
	var crack := FastNoiseLite.new()
	crack.seed = 19
	crack.noise_type = FastNoiseLite.TYPE_CELLULAR
	crack.cellular_return_type = FastNoiseLite.RETURN_DISTANCE2_SUB
	crack.frequency = 0.15
	for y in range(n):
		for x in range(n):
			var p := Vector2((float(x) + 0.5) / float(n) * 2.0 - 1.0, (float(y) + 0.5) / float(n) * 2.0 - 1.0)
			var dir := p.normalized()
			var edge := 0.86 + bump.get_noise_2d(dir.x * 2.0, dir.y * 2.0) * 0.32
			var d := p.length() / edge
			if d > 1.0:
				continue
			var c := Color("6a4a52") if p.x * 0.5 - p.y * 0.8 > 0.35 else (Color("46303e") if p.x * 0.5 - p.y * 0.8 > -0.2 else Color("2a1c2c"))
			var k := crack.get_noise_2d(float(x), float(y)) + 1.0
			if k < 0.06:
				c = Color("fff2b0")
			elif k < 0.13:
				c = Color("ff9a2e")
			elif k < 0.2:
				c = Color("c23c1a")
			if d > 0.9:
				c = Color("ffb03a") if p.y > -0.1 else Color("d8481c")
			img.set_pixel(x, y, c)
	return img


static func _images_for(name: String, element: String) -> Array[Image]:
	var out: Array[Image] = []
	var override := "res://assets/sprites/%s.png" % name
	if ResourceLoader.exists(override):
		for path in [override, "res://assets/sprites/%s-2.png" % name]:
			if not ResourceLoader.exists(path):
				continue
			var tex: Texture2D = load(path)
			var img := tex.get_image()
			if img.is_compressed():
				img.decompress()
			img.convert(Image.FORMAT_RGBA8)
			if RECOLOR.has(name):
				_tint_neutral(img, element)
			out.append(img)
		return out
	if name == "player":
		out.append(_gen_player(0))
		out.append(_gen_player(1))
		return out
	if SHOTS.has(name):
		return _gen_shot(name, element if ELEM.has(element) else "physique")
	if name == "bouffee":
		for i in range(PUFF_N):
			out.append(_gen_puff(element if ELEM.has(element) or PUFF_PAL.has(element) else "physique", i))
		return out
	if name == "roche":
		return [_gen_rock()]
	if name == "luciole":
		return [_gen_firefly(element if ELEM.has(element) else "physique", 0), _gen_firefly(element if ELEM.has(element) else "physique", 1),
			_gen_firefly(element if ELEM.has(element) else "physique", 2)]
	var d: Dictionary = DEFS[name]
	if d.has("sheet"):
		return _slice(name, int(d["sheet"]), int(d["rows"]))
	if bool(d.get("procedural", false)):
		out.append(_gen_sylvarche(0))
		out.append(_gen_sylvarche(1))
		return out
	var pal: Dictionary = (d["pal"] as Dictionary).duplicate()
	if RECOLOR.has(name):
		var ec: Array = ELEM[element if ELEM.has(element) else "physique"]
		if not pal.has("o"):
			pal["o"] = ec[0]
		pal["d"] = ec[1]
		pal["m"] = ec[2]
		pal["l"] = ec[3]
	if not pal.has("o"):
		pal["o"] = "120e1a"
	var frames: Array = d["frames"] if d.has("frames") else (DEFS[str(d["base"])] as Dictionary)["frames"]
	for rows in frames:
		out.append(_rasterize(rows, pal))
	return out


## Planche d'images, une ligne par angle : chacune est rognée autour de l'axe du corps, pieds sur la même ligne que ceux
## de la première. Une case vide (pose jamais vue sous cet angle) tient en un pixel.
static func _slice(name: String, w: int, rows: int) -> Array[Image]:
	var out: Array[Image] = []
	var all := (load("res://assets/sprites/undead/%s.png" % name) as Texture2D).get_image()
	if all.is_compressed():
		all.decompress()
	all.convert(Image.FORMAT_RGBA8)
	var tall := all.get_height() / rows
	var cols := all.get_width() / w
	var feet := all.get_region(Rect2i(0, 0, w, tall)).get_used_rect().end.y
	for i in range(cols * rows):
		var one := all.get_region(Rect2i(i % cols * w, i / cols * tall, w, feet))
		var r := one.get_used_rect()
		if r.size.x == 0:
			out.append(Image.create_empty(1, 1, false, Image.FORMAT_RGBA8))
			continue
		var half := maxi(w / 2 - r.position.x, r.end.x - w / 2)
		out.append(one.get_region(Rect2i(w / 2 - half, r.position.y, half * 2, feet - r.position.y)))
	return out


## Parties en gris neutre -> rampe de couleurs de l'élément (noir : foncé, gris : principal, blanc : reflet).
static func _tint_neutral(img: Image, element: String) -> void:
	var ec: Array = ELEM[element if ELEM.has(element) else "physique"]
	var ramp := [Color(str(ec[0])), Color(str(ec[1])), Color(str(ec[2])), Color(str(ec[3]))]
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			var c := img.get_pixel(x, y)
			if c.a <= 0.0 or c.s > 0.15:
				continue
			var v := c.v
			var out: Color
			if v < 0.3:
				out = (ramp[0] as Color).lerp(ramp[1], v / 0.3)
			elif v < 0.7:
				out = (ramp[1] as Color).lerp(ramp[2], (v - 0.3) / 0.4)
			else:
				out = (ramp[2] as Color).lerp(ramp[3], (v - 0.7) / 0.3)
			out.a = c.a
			img.set_pixel(x, y, out)


static func _rasterize(rows: Array, pal: Dictionary) -> Image:
	var h := rows.size()
	var w := 0
	for r in rows:
		w = maxi(w, str(r).length())
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(h):
		var row := str(rows[y])
		for x in range(row.length()):
			var ch := row[x]
			if ch == "." or ch == " " or not pal.has(ch):
				continue
			img.set_pixel(x, y, Color(str(pal[ch])))
	return img


## Héros vu de dos, aux couleurs de sa tenue, avec sa coiffe et les traits de sa race.
static func _gen_player(frame: int) -> Image:
	var pal := PlayerLook.palette(_player_look, _player_race)
	var o: Array = pal["outfit"]
	var hr: Array = pal["hair"]
	var sk: Array = pal["skin"]
	var eyes: Color = pal["eyes"]
	var head := str(pal["head"])
	var hooded := head == "capuche"
	var rows: Array = [
		"..............g.",
		".............gwg",
		"......ooo.....g.",
		".....oHHHo....s.",
		"....oHHhhHo...s.",
		"....oHhhhhHo..s.",
		"....ohhhhhho.os.",
		"....ochhhhco.Cs.",
		"...ocCchhcCCoCCo",
		"...occCCCCCcCo..",
		"..occCCtCCCCcco.",
		"..occCCtCCCCcco.",
		"..ocbbbbbbbbbco.",
		"..occCCtCCCCcco.",
		"..occCCtCCCCCcco",
		"..occCCtCCCCCcco",
		"...occCtCCCCCcco",
		"...ocCctttttccco",
	]
	var legs_a := ["....okko.okko...", "....okko.okko...", "....oooo.oooo..."]
	var legs_b := ["...okko...okko..", "...okko...okko..", "...oooo...oooo.."]
	if int(pal["sil"]) == 1:
		# Cape et tunique : la robe s'arrête plus haut, les jambes se voient.
		rows[15] = "..occCCtCCCCCcco"
		rows[16] = "...occtttttccco."
		rows[17] = "....oLLo.oLLo..."
	rows.append_array(legs_a if frame == 0 else legs_b)
	if _player_class != "mage":
		# Le bâton du Mage cède la place à l'arme de la classe (dessinée plus bas).
		for y in range(0, 8):
			rows[y] = str(rows[y]).replace("g", ".").replace("w", ".").replace("s", ".")
	var w := 18
	var cmap := {
		"o": Color("0e0a1c"), "C": o[2], "c": o[1], "t": eyes, "b": Color("6a4a2a"), "s": Color("8a5a2b"),
		"g": eyes.lightened(0.4), "w": Color.WHITE, "k": Color("2a2030"), "L": o[0],
		"H": o[3] if hooded else hr[2], "h": o[2] if hooded else hr[1],
	}
	var img := Image.create_empty(w, rows.size() + 2, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(rows.size()):
		var r := str(rows[y])
		for x in range(r.length()):
			var ch := r[x]
			if cmap.has(ch):
				img.set_pixel(x + 1, y + 2, cmap[ch])
	var put := func(x: int, y: int, c: Color) -> void:
		if x >= 0 and y >= 0 and x < w and y < img.get_height():
			img.set_pixel(x, y, c)
	# Cheveux longs ou tresse sur le dos.
	if head == "longs":
		for y in range(10, 15):
			for x in range(7, 12):
				put.call(x, y, hr[1] if (x + y) % 3 != 0 else hr[0])
	elif head == "tresse":
		for y in range(10, 18):
			put.call(9, y, hr[1] if y % 2 == 0 else hr[0])
			put.call(10, y, hr[0] if y % 2 == 0 else hr[1])
	match str(pal["trait"]):
		"ears":
			for q in [Vector2i(4, 6), Vector2i(3, 5), Vector2i(12, 6), Vector2i(13, 5)]:
				put.call(q.x, q.y, sk[1])
		"horns", "ghost":
			if str(pal["trait"]) == "horns":
				for q in [Vector2i(6, 4), Vector2i(5, 3), Vector2i(5, 2), Vector2i(10, 4), Vector2i(11, 3), Vector2i(11, 2)]:
					put.call(q.x, q.y, Color("e8dcc0"))
				for q in [Vector2i(3, 19), Vector2i(2, 20), Vector2i(1, 21), Vector2i(1, 22), Vector2i(0, 22)]:
					put.call(q.x, q.y, sk[1])
			else:
				# Revenant : ourlet effiloché.
				for x in [4, 7, 11, 14]:
					put.call(x, 19, Color(0, 0, 0, 0))
		"tail":
			for q in [Vector2i(3, 19), Vector2i(2, 20), Vector2i(1, 21), Vector2i(1, 22), Vector2i(0, 22), Vector2i(2, 21)]:
				put.call(q.x, q.y, sk[1])
		"wings":
			for y in range(8, 16):
				var span := 3 - absi(y - 11) / 2
				for k in range(span):
					put.call(2 - k, y, Color(0.85, 0.8, 1.0, 0.9) if k < span - 1 else Color("5a4a78"))
					put.call(15 + k, y, Color(0.85, 0.8, 1.0, 0.9) if k < span - 1 else Color("5a4a78"))
		"tusks":
			for q in [Vector2i(2, 15), Vector2i(16, 15)]:
				put.call(q.x, q.y, sk[1])
	_draw_weapon(put, _player_class, o, eyes)
	return img


## Arme du héros selon sa classe (étape 13.3), tenue dans la main droite (vers x 15, y 9).
static func _draw_weapon(put: Callable, cls: String, o: Array, eyes: Color) -> void:
	var wood := Color("8a5a2b")
	var steel := Color("d8dce8")
	var steel_d := Color("8a90a0")
	var gold := Color("e0b850")
	match cls:
		"archer":
			for q in [Vector2i(15, 1), Vector2i(16, 2), Vector2i(17, 3), Vector2i(17, 4), Vector2i(17, 5), Vector2i(17, 6), Vector2i(17, 7),
					Vector2i(17, 8), Vector2i(17, 9), Vector2i(17, 10), Vector2i(16, 11), Vector2i(15, 12)]:
				put.call(q.x, q.y, wood)
			for y in range(2, 12):
				put.call(15, y, Color(0.92, 0.92, 0.96, 0.85))
			put.call(14, 6, steel)
			put.call(13, 6, steel_d)
		"epeiste":
			for y in range(1, 9):
				put.call(16, y, steel if y > 1 else Color.WHITE)
				if y > 2:
					put.call(17, y, steel_d)
			for x in range(14, 18):
				put.call(x, 9, gold)
			put.call(16, 10, Color("5a3a22"))
			put.call(16, 11, gold)
		"clerc":
			for y in range(4, 14):
				put.call(16, y, Color("b08a40"))
			for q in [Vector2i(15, 1), Vector2i(16, 1), Vector2i(17, 1), Vector2i(15, 3), Vector2i(17, 3), Vector2i(15, 2), Vector2i(17, 2)]:
				put.call(q.x, q.y, gold)
			put.call(16, 2, Color("fff6c8"))
			put.call(16, 0, Color(1.0, 0.95, 0.7, 0.8))
			put.call(14, 2, Color(1.0, 0.95, 0.7, 0.6))
		"necromancien":
			for y in range(3, 14):
				put.call(16, y, Color("3a2a3a"))
			for q in [Vector2i(15, 1), Vector2i(16, 1), Vector2i(17, 1), Vector2i(15, 2), Vector2i(17, 2), Vector2i(16, 3)]:
				put.call(q.x, q.y, Color("e8dcc0"))
			put.call(16, 2, Color("8e62e0"))
			for q in [Vector2i(14, 0), Vector2i(13, 1), Vector2i(12, 2)]:
				put.call(q.x, q.y, steel_d)
		"chevalier":
			for y in range(7, 15):
				for x in range(13, 18):
					var edge := x == 13 or x == 17 or y == 7 or y == 14
					put.call(x, y, Color("a8b0c0") if edge else o[2])
			for y in range(8, 14):
				put.call(15, y, gold)
			for x in range(14, 17):
				put.call(x, 10, gold)
			for y in range(1, 7):
				put.call(17, y, steel)
		"berserker":
			for y in range(2, 14):
				put.call(16, y, Color("6a4a2a"))
			for q in [Vector2i(13, 2), Vector2i(14, 2), Vector2i(15, 2), Vector2i(12, 3), Vector2i(13, 3), Vector2i(14, 3), Vector2i(15, 3),
					Vector2i(12, 4), Vector2i(13, 4), Vector2i(14, 4), Vector2i(15, 4), Vector2i(13, 5), Vector2i(14, 5), Vector2i(15, 5)]:
				put.call(q.x, q.y, steel if q.x > 12 else Color.WHITE)
			put.call(17, 3, steel_d)
			put.call(17, 4, steel_d)


## Boss de la zone 1, dessiné par code : canopée corrompue, tronc à visage, bras-branches, racines.
static func _gen_sylvarche(frame: int) -> Image:
	var w := 34
	var h := 44
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var rng := RandomNumberGenerator.new()
	rng.seed = 77
	var sway := float(frame)
	var leaves := [Color("223a24"), Color("3f6a3a"), Color("6f9a4a"), Color("8fc05a")]
	for y in range(0, 24):
		for x in range(w):
			var dx := (float(x) - 16.5 - sway * 0.8) / 15.5
			var dy := (float(y) - 11.0) / 11.0
			var d := dx * dx + dy * dy + rng.randf_range(-0.14, 0.14)
			if d >= 1.0:
				continue
			var shade := 1
			if dx + (-dy) > 0.55:
				shade = 3 if d < 0.55 else 2
			elif dx < -0.35 or dy > 0.45:
				shade = 0
			var c: Color = leaves[shade]
			var r := rng.randf()
			if r < 0.06:
				c = Color("8e62e0")
			elif r < 0.08:
				c = Color("d93cf2")
			img.set_pixel(x, y, c)
	for y in range(17, 38):
		var half := 4 + int(float(y - 17) / 7.0)
		for x in range(17 - half, 17 + half):
			var c := Color("4a3424")
			if (x * 3 + y) % 7 == 0:
				c = Color("3a2818")
			if x >= 17 + half - 2:
				c = Color("6a4a30")
			if x <= 17 - half:
				c = Color("2e2016")
			img.set_pixel(x, y, c)
	var glow := Color("ff8af0") if frame == 0 else Color("d93cf2")
	for e in [Vector2i(13, 23), Vector2i(19, 23)]:
		img.set_pixel(e.x, e.y, Color("d93cf2"))
		img.set_pixel(e.x + 1, e.y, Color("d93cf2"))
		img.set_pixel(e.x, e.y + 1, glow)
		img.set_pixel(e.x + 1, e.y + 1, glow)
	for x in range(14, 21):
		img.set_pixel(x, 28, Color("1a0f0a"))
	img.set_pixel(15, 29, Color("1a0f0a"))
	img.set_pixel(19, 29, Color("1a0f0a"))
	var arm_l := Vector2i(2, 16 - frame)
	var arm_r := Vector2i(31, 15 + frame)
	_line(img, Vector2i(12, 26), arm_l, Color("4a3424"))
	_line(img, Vector2i(12, 27), arm_l + Vector2i(0, 1), Color("2e2016"))
	_line(img, Vector2i(22, 26), arm_r, Color("6a4a30"))
	_line(img, Vector2i(22, 27), arm_r + Vector2i(0, 1), Color("4a3424"))
	_line(img, arm_l, arm_l + Vector2i(-1, -3), Color("4a3424"))
	_line(img, arm_r, arm_r + Vector2i(1, -3), Color("6a4a30"))
	for i in range(6):
		var sx := 11 + i * 2
		_line(img, Vector2i(sx, 37), Vector2i(3 + i * 6 + frame, 43), Color("3a2818"))
	for i in range(14):
		var p := Vector2i(rng.randi_range(12, 22), rng.randi_range(18, 36))
		if img.get_pixel(p.x, p.y).a > 0.0:
			img.set_pixel(p.x, p.y, Color("8e62e0"))
	_outline(img, Color("0c100a"))
	return img


static func _line(img: Image, a: Vector2i, b: Vector2i, c: Color) -> void:
	var steps := maxi(absi(b.x - a.x), absi(b.y - a.y))
	for i in range(steps + 1):
		var t := float(i) / float(maxi(1, steps))
		var p := Vector2i(roundi(lerpf(a.x, b.x, t)), roundi(lerpf(a.y, b.y, t)))
		if p.x >= 0 and p.y >= 0 and p.x < img.get_width() and p.y < img.get_height():
			img.set_pixel(p.x, p.y, c)


static func _outline(img: Image, c: Color) -> void:
	var src := img.duplicate()
	for y in range(img.get_height()):
		for x in range(img.get_width()):
			if src.get_pixel(x, y).a > 0.0:
				continue
			for o in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var q: Vector2i = Vector2i(x, y) + o
				if q.x >= 0 and q.y >= 0 and q.x < img.get_width() and q.y < img.get_height() and src.get_pixel(q.x, q.y).a > 0.0:
					img.set_pixel(x, y, c)
					break


# ---------------------------------------------------------------- tirs de classe

## Images d'un tir : la silhouette dit la classe (flèche, croissant, orbe, bouclier, hache), la couleur
## dit l'élément (un portail FEU rougit la flèche).
static func _gen_shot(name: String, element: String) -> Array[Image]:
	var ec: Array = ELEM[element]
	var r: Array[Color] = [Color(str(ec[0])), Color(str(ec[1])), Color(str(ec[2])), Color(str(ec[3]))]
	var out: Array[Image] = []
	match name:
		"tir_fleche":
			for f in range(2):
				out.append(_shot_arrow(r, f))
		"tir_onde":
			for f in range(2):
				out.append(_shot_crescent(r, f))
		"tir_lumiere":
			for f in range(2):
				out.append(_shot_orb(r, f))
		"tir_bouclier":
			for f in range(4):
				out.append(_shot_shield(r, f))
		"tir_hache":
			var base := _shot_axe(r)
			for f in range(4):
				out.append(base.duplicate())
				base.rotate_90(CLOCKWISE)
	return out


## Flèche vue de dos, pointe en avant (vers le haut de l'écran) : pointe de l'élément, hampe de bois,
## empennage vert de l'Archer.
static func _shot_arrow(r: Array[Color], f: int) -> Image:
	var img := Image.create_empty(7, 17, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(5):
		var hw := int(y * 0.6)
		for x in range(3 - hw, 4 + hw):
			img.set_pixel(x, y, r[3] if x == 3 - hw or y < 2 else r[2])
	img.set_pixel(3, 0, Color.WHITE if f == 1 else r[3])
	for y in range(5, 15):
		img.set_pixel(3, y, Color("c89a5a") if y % 3 != 0 else Color("8a6236"))
	var vane := [Color("6fbf4a"), Color("c8f5a0")]
	for k in range(4):
		img.set_pixel(2 - k / 2, 11 + k, vane[k % 2])
		img.set_pixel(4 + k / 2, 11 + k, vane[(k + 1) % 2])
	img.set_pixel(3, 15, Color("c8f5a0"))
	_outline(img, r[0].darkened(0.4))
	return img


## Onde d'épée : un croissant large, bombé vers l'avant, tranchant clair devant, traîne sombre derrière.
static func _shot_crescent(r: Array[Color], f: int) -> Image:
	var w := 33
	var h := 10
	var img := Image.create_empty(w, h, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for x in range(1, w - 1):
		var u := (float(x) - float(w - 1) * 0.5) / (float(w - 1) * 0.5)
		var yc := 1.0 + 5.2 * u * u
		var th := 3.2 * (1.0 - u * u) + 0.6
		for y in range(int(floor(yc)), mini(h - 1, int(ceil(yc + th)))):
			var k := (float(y) - yc) / maxf(0.5, th)
			var c := r[1]
			if k < 0.22:
				c = Color.WHITE if (f == 1 and absf(u) < 0.5) else Color("eaf6ff")
			elif k < 0.5:
				c = r[3]
			elif k < 0.8:
				c = r[2]
			img.set_pixel(x, y, c)
	_outline(img, r[0].darkened(0.3))
	return img


## Orbe du Clerc : cœur blanc, halo doré de l'élément, étoile à quatre branches qui tourne.
static func _shot_orb(r: Array[Color], f: int) -> Image:
	var img := Image.create_empty(13, 13, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	for y in range(13):
		for x in range(13):
			var d := Vector2(x - 6, y - 6).length()
			if d <= 3.6:
				img.set_pixel(x, y, Color.WHITE if d < 1.6 else (r[3] if d < 2.7 else r[2]))
	var straight: Array[Vector2i] = [Vector2i(0, -1), Vector2i(1, 0), Vector2i(0, 1), Vector2i(-1, 0)]
	var diag: Array[Vector2i] = [Vector2i(1, -1), Vector2i(1, 1), Vector2i(-1, 1), Vector2i(-1, -1)]
	for dv: Vector2i in (straight if f == 0 else diag):
		for k in range(4, 7 if f == 0 else 6):
			var q := Vector2i(6, 6) + dv * k
			img.set_pixel(q.x, q.y, r[3] if k < 5 else Color("fffbe8"))
	_outline(img, r[1].darkened(0.2))
	return img


## Bouclier du Chevalier lancé en tournoyant : de face, de trois quarts, sur la tranche.
static func _shot_shield(r: Array[Color], f: int) -> Image:
	var img := Image.create_empty(13, 15, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var halves: Array[float] = [5.0, 3.2, 1.0, 3.2]
	var half: float = halves[f]
	var field := [Color("1e3a7a"), Color("2e56a8")]
	for y in range(14):
		# Écu : bord droit en haut, pointe en bas.
		var wk := 1.0 if y < 8 else maxf(0.1, 1.0 - float(y - 8) / 6.0)
		var hw: float = half * wk
		for x in range(int(round(6.0 - hw)), int(round(6.0 + hw)) + 1):
			var edge: bool = absf(float(x) - 6.0) >= hw - 1.0 or y == 0 or (y >= 8 and absf(float(x) - 6.0) >= hw - 1.4)
			var c: Color = r[2] if edge else field[0 if (f == 3 and x > 6) or (f != 3 and x < 6) else 1]
			if f == 2:
				c = r[3] if x == 6 else r[1]
			img.set_pixel(x, y, c)
	if f != 2:
		# Emblème : une croix claire de l'élément.
		for y in range(3, 10):
			img.set_pixel(6, y, r[3])
		for x in range(int(round(6.0 - half * 0.5)), int(round(6.0 + half * 0.5)) + 1):
			img.set_pixel(x, 5, r[3])
	_outline(img, r[0].darkened(0.4))
	return img


## Petite hache de lancer à double tranchant : tête de l'élément, manche de bois, lien rouge.
static func _shot_axe(r: Array[Color]) -> Image:
	var img := Image.create_empty(11, 11, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	_line(img, Vector2i(1, 9), Vector2i(7, 3), Color("8a6236"))
	_line(img, Vector2i(2, 9), Vector2i(7, 4), Color("c89a5a"))
	img.set_pixel(2, 8, Color("c83a2a"))
	img.set_pixel(3, 8, Color("ff6b5a"))
	# Les deux fers s'évasent de part et d'autre du manche, perpendiculaires à lui.
	var hub := Vector2(7.0, 3.0)
	var along := Vector2(1.0, -1.0).normalized()
	var across := Vector2(1.0, 1.0).normalized()
	for y in range(11):
		for x in range(11):
			var d := Vector2(float(x), float(y)) - hub
			var a := d.dot(along)
			var b := absf(d.dot(across))
			if b < 0.7 or b > 3.9 or absf(a) > 0.7 + 0.5 * b:
				continue
			img.set_pixel(x, y, r[3] if b > 3.0 else (r[2] if b > 1.6 else r[1]))
	_outline(img, r[0].darkened(0.4))
	return img


## Luciole du Mage, vue de dos en vol : tête et corselet sombres, antennes, ailes claires qui battent, gros
## abdomen lumineux. Sans élément, la lueur est le jaune-vert des lucioles ; un portail d'élément la colore.
static func _gen_firefly(element: String, f: int) -> Image:
	var glow: Array[Color] = [Color("4a5a10"), Color("9ab828"), Color("d8f060"), Color("fbffd8")]
	if element != "physique":
		var ec: Array = ELEM[element]
		glow = [Color(str(ec[0])), Color(str(ec[1])), Color(str(ec[2])), Color(str(ec[3]))]
	var img := Image.create_empty(15, 15, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Ailes : déployées, levées, puis rabattues (3 images de battement).
	var wing := [Color("cfe0ff"), Color("eef4ff")]
	var wy: Array[float] = [5.0, 3.6, 6.2]
	var wr: Array[Vector2] = [Vector2(3.2, 1.8), Vector2(2.4, 2.4), Vector2(3.4, 1.3)]
	for side: float in [-1.0, 1.0]:
		var cx := 7.0 + side * (3.6 if f != 1 else 3.0)
		for y in range(15):
			for x in range(15):
				var d := Vector2((float(x) - cx) / wr[f].x, (float(y) - wy[f]) / wr[f].y)
				if d.length() <= 1.0:
					img.set_pixel(x, y, wing[1] if d.length() < 0.5 else wing[0])
	# Abdomen lumineux.
	for y in range(15):
		for x in range(15):
			var d2 := Vector2((float(x) - 7.0) / 2.6, (float(y) - 9.6) / 3.2)
			var l := d2.length()
			if l <= 1.0:
				img.set_pixel(x, y, Color.WHITE if l < 0.35 else (glow[3] if l < 0.6 else (glow[2] if l < 0.85 else glow[1])))
	# Corselet, tête, antennes.
	for p: Vector2i in [Vector2i(6, 5), Vector2i(7, 5), Vector2i(8, 5), Vector2i(6, 6), Vector2i(7, 6), Vector2i(8, 6), Vector2i(7, 4), Vector2i(6, 3), Vector2i(7, 3), Vector2i(8, 3)]:
		img.set_pixel(p.x, p.y, Color("2a2238"))
	img.set_pixel(7, 4, Color("4a3e60"))
	for p2: Vector2i in [Vector2i(6, 2), Vector2i(5, 1), Vector2i(8, 2), Vector2i(9, 1)]:
		img.set_pixel(p2.x, p2.y, Color("3a3050"))
	_outline(img, Color("120e1a"))
	return img
