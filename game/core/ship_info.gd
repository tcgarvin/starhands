class_name ShipInfo
extends RefCounted
## Who a ship belongs to and what she is (Tim, 14 Dec 2026): the facts
## behind the SHIP view's counter. Everything here is real: a ship's model
## sets her art, her hold and her one bonus, and the bonus changes pay.
## Tim (14 Dec, later): no flags for now, and nothing mocked on the SHIP tab.

## Owners by World.SHIPS owner key. NPC owners now; a player's key later.
const OWNERS := {
	"npc:molly": {"name": "Molly Brack"},
	"npc:okafor": {"name": "Ade Okafor"},
	"npc:rasp": {"name": "Old Rasp"},
	"npc:vey": {"name": "Sabine Vey"},
	"npc:hollis": {"name": "Hollis & Daughters"},
	"npc:imre": {"name": "Imre Vask"},
	"npc:quill": {"name": "Quill"},
	"npc:adaeze": {"name": "Adaeze Obi"},
	"npc:bo": {"name": "Bo Tanaka"},
	"npc:sev": {"name": "Sev Marrow"},
	"npc:greaves": {"name": "Greaves Salt Co."},
	"npc:tamsin": {"name": "Tamsin Hale"},
	"npc:pell": {"name": "The Pell Line"},
	"npc:juniper": {"name": "Juniper Root"},
	"npc:marisol": {"name": "Marisol Ferro"},
	"npc:dunmore": {"name": "Dunmore & Wake"},
	"npc:yara": {"name": "Yara Stitchwell"},
}

## Ship models (Tim, 14 Dec 2026: each base ship type has its own art). A
## family shares a design sensibility and its DECK room paintings ("decks");
## each model has its own hull art ("art", res://art/ships/<art>/), a size
## (economy: fuel per call), a manifest (crates in one turnaround, unload
## then load) and one bonus: a station whose shifts pay more aboard.
## "plan" places the crew on the SHIP view's roof-off plan (top view
## coordinates): spots per station, where you stand in each room as you
## walk, and the bridge cabin's inset and helm seat on it.
const MODELS := {
	"dray": {"name": "Dray", "family": "Foundry", "role": "light freighter", "size": "medium",
		"art": "dray", "decks": "dray", "manifest": 60, "unload": 0.5,
		"perk": {"station": "cargo", "pay": 1.2, "text": "Deep hold: Cargo shifts pay x1.20"},
		"corridor": ["engine", "workshop", "cargo", "bunks", "galley", "hall", "forepeak"],
		"plan": {
			"spots": {"engine": [Vector2i(44, 20), Vector2i(44, 32)], "electrical": [Vector2i(62, 14)],
				"cargo": [Vector2i(60, 38), Vector2i(66, 36)]},
			"rooms": {"engine": Vector2i(44, 26), "workshop": Vector2i(62, 14), "cargo": Vector2i(62, 38),
				"bunks": Vector2i(84, 15), "galley": Vector2i(84, 36), "hall": Vector2i(100, 26), "forepeak": Vector2i(118, 26)},
			"bridge_at": Vector2i(79, 12), "helm_seat": Vector2i(22, 14)}},
	"courser": {"name": "Courser", "family": "Foundry", "role": "fast packet", "size": "small",
		"art": "courser", "decks": "dray", "manifest": 30, "unload": 0.5,
		"perk": {"station": "helm", "pay": 1.2, "text": "Quick runs: Helm shifts pay x1.20"},
		"corridor": ["engine", "workshop", "cargo", "galley", "hall"],
		"plan": {
			"spots": {"engine": [Vector2i(34, 20)], "electrical": [Vector2i(49, 24)], "cargo": [Vector2i(49, 13)]},
			"rooms": {"engine": Vector2i(34, 20), "workshop": Vector2i(49, 24), "cargo": Vector2i(49, 13),
				"galley": Vector2i(60, 20), "hall": Vector2i(73, 16)},
			"bridge_at": Vector2i(54, 8), "helm_seat": Vector2i(24, 10)}},
	"cob": {"name": "Cob", "family": "Foundry", "role": "ore tender", "size": "medium",
		"art": "cob", "decks": "dray", "manifest": 20, "unload": 0.5,
		"perk": {"station": "mining", "pay": 1.2, "text": "Big grip: Mining shifts pay x1.20"},
		"corridor": ["engine", "workshop", "cargo", "galley", "hall"],
		"plan": {
			"spots": {"engine": [Vector2i(29, 27)], "electrical": [Vector2i(48, 37)], "cargo": [Vector2i(49, 14)],
				"mining": [Vector2i(49, 14), Vector2i(52, 22)]},
			"rooms": {"engine": Vector2i(29, 27), "workshop": Vector2i(48, 37), "cargo": Vector2i(49, 14),
				"galley": Vector2i(66, 25), "hall": Vector2i(79, 17)},
			"bridge_at": Vector2i(60, 14), "helm_seat": Vector2i(20, 11)}},
}

static func model(id: String) -> Dictionary:
	return MODELS.get(World.SHIPS[id].hull, MODELS.dray)

## "Foundry Dray": family and model.
static func model_name(id: String) -> String:
	var m := model(id)
	return "%s %s" % [m.family, m.name]

## What a good rested shift at a station pays aboard, in credits: what her
## owner pays, times her model's bonus if it's that station.
static func pay_rate(id: String, station: String) -> float:
	var r := float(World.SHIPS[id].pay)
	var pk: Dictionary = model(id).perk
	if String(pk.station) == station:
		r *= float(pk.pay)
	return r

## Robot designations: the ship's robots each have a tag, and one of them is
## the captain (the captain is usually a robot; Tim, 13 Dec).
const TAG_LETTERS := ["K", "B", "R", "T", "V", "M", "D", "J"]
const CAPTAIN_NAMES := ["BELL", "HOLT", "WREN", "MAST", "KEEL", "STAY", "GIMBAL", "BOLLARD"]

static func owner(id: String) -> Dictionary:
	var o: Dictionary = OWNERS.get(World.SHIPS[id].owner, {"name": World.SHIPS[id].get("owner_name", "Unknown")})
	return {"name": o.name, "npc": String(World.SHIPS[id].owner).begins_with("npc:")}

## Her home port: where she was bought, else the first port on her route.
static func home(id: String) -> String:
	return World.port_name(World.SHIPS[id].get("home", World.SHIPS[id].route[0]))

## Your own ship's captain is you, till you hand her to a robot.
static func captain(id: String) -> String:
	if World.captained(id) and World.held(id):
		return owner(id).name
	var h := posmod(hash("capt:" + id), 1000)
	return "%s-%d" % [CAPTAIN_NAMES[h % CAPTAIN_NAMES.size()], h % 9 + 1]

## A robot's tag on a seat: "K-4".
static func robot_tag(id: String, seat: int) -> String:
	var h := posmod(hash("bot:%s:%d" % [id, seat]), 1000)
	return "%s-%d" % [TAG_LETTERS[h % TAG_LETTERS.size()], h % 9 + 1]

## Her bonuses, all live: [{text, bad}]. What her owner pays and her
## model's station bonus.
static func bonuses(id: String) -> Array:
	var out := []
	var p := int(World.SHIPS[id].pay)
	out.append({"text": "%s%d CR a rested shift" % ["Pays well: " if p >= 21 else "", p], "bad": p <= 15})
	out.append({"text": String(model(id).perk.text), "bad": false})
	return out

## The next stops on her timetable after voyage v: [{what, port, t}], from
## the shared clock (the order a captain gives today is "keep the timetable").
static func timetable(id: String, voyage: int, n := 4) -> Array:
	var out := []
	var v := voyage
	var one: bool = World.captained(id) and World.held(id)    # her owner orders each crossing as it comes
	if one and World.waited(id, v) >= Economy.HELD:
		return out
	while out.size() < n and (v == voyage or not one):
		var vt := World.voyage_times(id, v)
		out.append({"what": "Cast off", "port": World.port_name(vt.from), "t": int(vt.depart)})
		# an express passes ports on the way without docking (about when, at her robots' pace)
		for m in World.path_marks(World.voyage_path(id, v)).slice(1, -1):
			out.append({"what": "Pass", "port": World.port_name(m[0]),
				"t": int(vt.depart) + roundi(float(m[1]) * (int(vt.arrive) - int(vt.depart)))})
		out.append({"what": "Arrive", "port": World.port_name(vt.to), "t": int(vt.arrive)})
		v += 1
	return out.slice(0, n)
