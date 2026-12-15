class_name StationArt
extends RefCounted
## Duty-station icons (24x24, drawn by Codex), shown on enamel plaques in
## the station strip and the station sheet.

const ICONS := {
	"electrical": {
		"name": "ELECTRICAL",
		"map": [
			"........................",
			"......pmaa....pmaa......",
			"......pmaa....pmaa......",
			".....xxxxxx..xxxxxx.....",
			"...hhhhhhhhhhhhhhhhho...",
			"..seeeeeeeeeeeeeeeeeeo..",
			"..smezzzzzzzwwllzzzmeo..",
			"..smezooooowlllooozmeo..",
			"..seezoooowllloooozeeo..",
			"..seezooowlllooooozeeo..",
			"..seezoowllllllllozeeo..",
			"..seezollllllllloozeeo..",
			"..seezooooollllooozeeo..",
			"..seezoooolllloooozeeo..",
			"..smezooollllooooozmeo..",
			"..smezooollooooooozmeo..",
			"..eeessslsssssssssseeo..",
			"..oooooooooooooooooooo..",
			"..zooooooooooooooooooz..",
			"...zzxxxxxxzzxxxxxxzz...",
			".....zpmaaz..zpmaaz.....",
			"......pmaa....pmaa......",
			"......zzzz....zzzz......",
			"........................"
		],
		"key": {
			"a": "HAZE",
			"e": "ENAMEL",
			"h": "CELADON",
			"l": "CYAN",
			"m": "MIST",
			"o": "OXIDE",
			"p": "PALE",
			"s": "SEAFOAM",
			"w": "BONE",
			"x": "GUNMETAL",
			"z": "SOOT"
		}
	},
	"mining": {
		"name": "MINING",
		"map": [
			"........................",
			"...........hhhh.........",
			".........hhwwwwh........",
			"........hwwmmmmww.......",
			".......hwmm....mw.......",
			"......hwm.......m.......",
			".....hw..ss.............",
			"....hw....ss............",
			"....w......ss...........",
			"............ss..........",
			".............ss.........",
			"......zzzzzz..ss........",
			"....zzaaaaaazz.ss.......",
			"...zaaccaaaaaaz.........",
			"..zaaacfcaaaaaaz........",
			"..zaaaaccaaagaaaz.......",
			".zaaaaaaaaaggyaaaz......",
			".zaacaaaaaaaggaaaaz.....",
			".zaacfaaaaaaaaaaccaz....",
			".zaaaaaaaaddaaaacfaz....",
			"..zaaaaaaddddaaaaaz.....",
			"...zzzaaaaaaaaazzz......",
			"......zzzzzzzzz.........",
			"........................"
		],
		"key": {
			"a": "ASH",
			"c": "COPPER",
			"d": "CHAR",
			"f": "PEACH",
			"g": "GOLD",
			"h": "STEEL",
			"m": "GUNMETAL",
			"s": "COCOA",
			"w": "MIST",
			"y": "LEMON",
			"z": "SOOT"
		}
	},
	"cargo": {
		"name": "CARGO",
		"map": [
			"........................",
			"........................",
			"......ggggmmxxgggr......",
			"......gbbbmmxxbbbr......",
			"......gbbbppppbbbr......",
			"......gbddmxxaddbr......",
			"......gbddmaaaddbr......",
			"......gbbbmmxxbbbr......",
			"......gbbbmmxxbbbr......",
			"......rrrrmmxxrrrr......",
			"..zzzzzzzzzzzzzzzzzzzz..",
			".ggggggggggrggggggggggr.",
			".gbbbbbbbbbrgbbbbbbbbbr.",
			".gbbbdddbbbrgbbbdddbbbr.",
			".gbdbbdbbdbrgbdbbdbbdbr.",
			".gbddbbbddbrgbddbbbddbr.",
			".gbddbbbddbrgbddbbbddbr.",
			".gbdbbdbbdbrgbdbbdbbdbr.",
			".gbbbdddbbbrgbbbdddbbbr.",
			".gbbbbbbbbbrgbbbbbbbbbr.",
			".rrrrrrrrrrrrrrrrrrrrrr.",
			".zzzzzzzzzzzzzzzzzzzzzz.",
			"........................",
			"........................"
		],
		"key": {
			"a": "HAZE",
			"b": "BRASS",
			"d": "CHESTNUT",
			"g": "GOLD",
			"m": "MIST",
			"p": "PALE",
			"r": "RUST",
			"x": "GUNMETAL",
			"z": "SOOT"
		}
	},
	"helm": {
		"name": "HELM",
		"map": [
			"..........ggg...........",
			"..........ggg...........",
			"..........ggg...........",
			"....g...uuuuuuu...g.....",
			"...ggguuuggggguuugbb....",
			"...zguuggzzgzzggubbz....",
			"....uugzz..g..zzbbb.....",
			"....ugzg...g...bzbb.....",
			"...uug.zg..r..bz.bbb....",
			"...ugz..zrgggrz..zbb....",
			"gggug....gppag....bbbbb.",
			"ggguggggrgpmagrbbbbbbbb.",
			"gggugzzzzgaatgzzzzbbbbb.",
			"zzzug....rgggr....bbzzz.",
			"...uug..bzzrzzb..bbb....",
			"...zug.bz..b..zb.bbz....",
			"....uubz...b...zbbb.....",
			"....gbbbb..b..bbbbb.....",
			"...gbbbbbbbbbbbbbbbb....",
			"...zbzzzbbbbbbbzzzbz....",
			"....z...zzbbbzz...z.....",
			"..........bbb...........",
			"..........bbb...........",
			"..........zzz..........."
		],
		"key": {
			"a": "HAZE",
			"b": "BRASS",
			"g": "GOLD",
			"m": "MIST",
			"p": "PALE",
			"r": "RUST",
			"t": "STEEL",
			"u": "CREAM",
			"z": "SOOT"
		}
	},
	"engine": {
		"name": "ENGINE",
		"map": [
			".........ppppp..........",
			".........pmmmt..........",
			".........pmmmt..........",
			"....pp..pmmmmmp..pp.....",
			"...pmmppmmmmmmmppmap....",
			"...pmmmmmtttttmmmaat....",
			"...zpmmttzzzzzttaatz....",
			"....pmtzzccccczztat.....",
			"...pmmtzcfffffcztaap....",
			"pppmmtzcffyyyffcztaappp.",
			"pmmmmtzcfyyyyyfcztaaaat.",
			"pmmmmtzcfyyyyyfcztaaaat.",
			"pmmmmtzcfyyyyyfcztaaaat.",
			"pttmmtzcffyyyffcztaattt.",
			"zzzpmmtzcfffffcztaatzzz.",
			"...zpmtzzccccczztatz....",
			"....pmattzzzzzttaat.....",
			"...pmaaaatttttaaaaap....",
			"...paattaaaaaaattaat....",
			"...zptzzpaaaaatzzptz....",
			"....zz..zpaaatz..zz.....",
			".........paaat..........",
			".........ptttt..........",
			".........zzzzz.........."
		],
		"key": {
			"a": "HAZE",
			"c": "COPPER",
			"f": "ORANGE",
			"m": "MIST",
			"p": "PALE",
			"t": "STEEL",
			"y": "YELLOW",
			"z": "SOOT"
		}
	}
}

static var _cache := {}

static func icon(station: String) -> ImageTexture:
	if not _cache.has(station):
		var e: Dictionary = ICONS.get(station, ICONS.electrical)
		_cache[station] = ImageTexture.create_from_image(ShuntArt._paint(e, 24))
	return _cache[station]
