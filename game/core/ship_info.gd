class_name ShipInfo
extends RefCounted
## Who a ship belongs to and what she carries (Tim, 14 Dec 2026): the facts
## behind the SHIP view's counter, kept as data so every hull class, owner
## and flag can differ. In the MMO these come from the server; until then
## the owners and flags are content, and supplies are a believable stand-in
## worked out from the timetable (no one stocks a ship yet).
##
## Live today: the pay rate (World.SHIPS rate) shown as a bonus. Stubs: the
## hull-class perks, supplies and the flags' standing.

## Flags a ship can fly: a company, a guild, a port's co-op, or none.
## colours are the flag's two bands, drawn as a tiny swatch.
const FLAGS := {
	"guild": {"name": "Brassmoor Hauliers' Guild", "short": "HAULIERS' GUILD", "colours": [Pal.BRASS, Pal.UMBER]},
	"coop": {"name": "Kettle Reach Co-op", "short": "KETTLE CO-OP", "colours": [Pal.TEAL, Pal.BONE]},
	"lantern": {"name": "Lantern Line", "short": "LANTERN LINE", "colours": [Pal.CREAM, Pal.RUST]},
	"deepcut": {"name": "Deepcut Mining Co.", "short": "DEEPCUT MINING", "colours": [Pal.STEEL, Pal.ORANGE]},
	"free": {"name": "Free trader", "short": "FREE TRADER", "colours": [Pal.HAZE, Pal.VOID]},
}

## Owners by World.SHIPS owner key. NPC owners now; a player's key later.
const OWNERS := {
	"npc:molly": {"name": "Molly Brack", "flag": "guild"},
	"npc:okafor": {"name": "Ade Okafor", "flag": "lantern"},
	"npc:rasp": {"name": "Old Rasp", "flag": "free"},
	"npc:vey": {"name": "Sabine Vey", "flag": "lantern"},
	"npc:hollis": {"name": "Hollis & Daughters", "flag": "guild"},
	"npc:imre": {"name": "Imre Vask", "flag": "coop"},
	"npc:quill": {"name": "Quill", "flag": "free"},
	"npc:adaeze": {"name": "Adaeze Obi", "flag": "lantern"},
	"npc:bo": {"name": "Bo Tanaka", "flag": "coop"},
	"npc:sev": {"name": "Sev Marrow", "flag": "deepcut"},
}

## Hull classes: the family that builds them (docs: ship views, six
## families), a size, what's in the stores and how much of it, and the
## perks of the class. A perk is {text, live}: live perks change the game.
const HULLS := {
	"tug": {"name": "Tug", "family": "Foundry", "size": "small", "manifest": 60, "unload": 0.4,
		"stores": {"fuel": 60, "rations": 12, "spares": 30, "tow": 1},
		"perks": ["Tow hook: hauls a second hull"]},
	"freighter": {"name": "Freighter", "family": "Merchant", "size": "large", "manifest": 45, "unload": 0.5,
		"stores": {"fuel": 160, "rations": 30, "spares": 24, "hold": 40},
		"perks": ["Deep hold: Cargo shifts pay more"]},
	"courier": {"name": "Courier", "family": "Packet", "size": "small",
		"stores": {"fuel": 50, "rations": 8, "spares": 10, "mail": 300},
		"perks": ["Mail contract: paid on time, every time"]},
	"hauler": {"name": "Hauler", "family": "Merchant", "size": "medium", "manifest": 36, "unload": 0.5,
		"stores": {"fuel": 120, "rations": 20, "spares": 20, "hold": 24},
		"perks": ["Bulk rates at Brassmoor"]},
	"barge": {"name": "Barge", "family": "Yardbuilt", "size": "large", "manifest": 96, "unload": 0.5,
		"stores": {"fuel": 200, "rations": 36, "spares": 40, "hold": 60},
		"perks": ["Two cargo bays", "Slow but steady: work fades slower"]},
	"skiff": {"name": "Skiff", "family": "Packet", "size": "small",
		"stores": {"fuel": 36, "rations": 6, "spares": 8},
		"perks": ["Light hull: quick crossings"]},
	"salvager": {"name": "Salvager", "family": "Prospector", "size": "medium", "manifest": 45, "unload": 0.6,
		"stores": {"fuel": 110, "rations": 24, "spares": 60, "salvage": 18},
		"perks": ["Salvage claws: finds along the way"]},
	"liner": {"name": "Liner", "family": "Grandliner", "size": "large",
		"stores": {"fuel": 240, "rations": 90, "spares": 30, "berths": 48},
		"perks": ["Passengers tip the crew", "Two electrical seats"]},
	"shuttle": {"name": "Shuttle", "family": "Packet", "size": "small",
		"stores": {"fuel": 40, "rations": 6, "spares": 8, "berths": 8},
		"perks": ["Short hops, quick turnarounds"]},
	"miner": {"name": "Miner", "family": "Prospector", "size": "large", "manifest": 120, "unload": 0.7,
		"stores": {"fuel": 180, "rations": 40, "spares": 50, "ore": 80},
		"perks": ["Ore hold: two cargo seats", "Deepcut pays danger money"]},
}

## How each store reads: its name, unit, and whether it runs down in flight
## ("burn": fuel and rations do; cargo-like stores are loaded at port).
const STORES := {
	"fuel": {"name": "Fuel", "unit": "t", "burn": 0.55, "icon": "fuel"},
	"rations": {"name": "Rations", "unit": " days", "burn": 0.2, "icon": "rations"},
	"spares": {"name": "Spares", "unit": "", "burn": 0.1, "icon": "spares"},
	"hold": {"name": "Hold", "unit": " crates", "burn": 0.0, "icon": "hold"},
	"tow": {"name": "Under tow", "unit": " hull", "burn": 0.0, "icon": "hold"},
	"mail": {"name": "Mail", "unit": " sacks", "burn": 0.0, "icon": "hold"},
	"salvage": {"name": "Salvage", "unit": "t", "burn": -0.6, "icon": "hold"},
	"berths": {"name": "Passengers", "unit": "", "burn": 0.0, "icon": "berths"},
	"ore": {"name": "Ore", "unit": "t", "burn": 0.0, "icon": "hold"},
}

const SIZE_NAMES := {"small": "SMALL", "medium": "MEDIUM", "large": "LARGE"}

## Robot designations: the ship's robots each have a tag, and one of them is
## the captain (the captain is usually a robot; Tim, 13 Dec).
const TAG_LETTERS := ["K", "B", "R", "T", "V", "M", "D", "J"]
const CAPTAIN_NAMES := ["BELL", "HOLT", "WREN", "MAST", "KEEL", "STAY", "GIMBAL", "BOLLARD"]

static func hull(id: String) -> Dictionary:
	return HULLS.get(World.SHIPS[id].hull, HULLS.tug)

static func owner(id: String) -> Dictionary:
	var o: Dictionary = OWNERS.get(World.SHIPS[id].owner, {"name": "Unknown", "flag": "free"})
	return {"name": o.name, "flag": o.flag, "npc": String(World.SHIPS[id].owner).begins_with("npc:")}

static func flag(id: String) -> Dictionary:
	return FLAGS[owner(id).flag]

## Her home port: the first port on her route.
static func home(id: String) -> String:
	return World.port_name(World.SHIPS[id].route[0])

## A registry mark, stable per ship: "BM-0412".
static func registry(id: String) -> String:
	var p: String = World.SHIPS[id].route[0]
	return "%s-%04d" % [p.left(2).to_upper(), posmod(hash("reg:" + id), 9000) + 1000]

static func captain(id: String) -> String:
	var h := posmod(hash("capt:" + id), 1000)
	return "%s-%d" % [CAPTAIN_NAMES[h % CAPTAIN_NAMES.size()], h % 9 + 1]

## A robot's tag on a seat: "K-4".
static func robot_tag(id: String, seat: int) -> String:
	var h := posmod(hash("bot:%s:%d" % [id, seat]), 1000)
	return "%s-%d" % [TAG_LETTERS[h % TAG_LETTERS.size()], h % 9 + 1]

## What's in the stores now: [{key, name, have, cap, unit, icon}]. Fuel and
## rations run down with the distance covered. In port they follow her
## turnaround (World.turnaround, Tim 14 Dec 2026): the hold empties as
## she's unloaded, then the stores and hold fill as she's loaded, crate by
## crate, robots and hands alike. Deterministic, so every client agrees.
static func supplies(id: String, voyage: int, progress: float, turn := {}) -> Array:
	var out := []
	var stores: Dictionary = hull(id).stores
	var tot := int(turn.get("total", 0))
	var in_port := tot > 0 and String(turn.get("phase", "")) in ["unload", "load"]
	var uf := 0.0
	var lf := 0.0
	if in_port:
		var done := tot - int(turn.left)
		var un := maxi(1, int(turn.unload))
		uf = clampf(float(done) / un, 0.0, 1.0)
		lf = clampf(float(done - un) / maxi(1, tot - un), 0.0, 1.0)
	for k in stores:
		var cap := float(stores[k])
		var info: Dictionary = STORES[k]
		var burn := float(info.burn)
		var have := _level(id, k, voyage, cap, burn, progress)
		if in_port and k != "tow" and k != "berths":
			var was := _level(id, k, voyage - 1, cap, burn, 1.0)
			if burn > 0.0:
				have = lerpf(was, _level(id, k, voyage, cap, burn, 0.0), lf)
			else:
				have = lerpf(was, 0.0, uf) if uf < 1.0 else lerpf(0.0, _level(id, k, voyage, cap, burn, 0.0), lf)
		if k == "tow":
			have = 1.0 if posmod(voyage, 2) == 0 else 0.0
		out.append({"key": k, "name": info.name, "have": roundi(have), "cap": roundi(cap),
			"unit": info.unit, "icon": info.icon})
	return out

static func _level(id: String, k: String, voyage: int, cap: float, burn: float, progress: float) -> float:
	var fill := 0.55 + 0.4 * float(posmod(hash("%s:%s:%d" % [id, k, voyage]), 100)) / 100.0
	if burn > 0.0:
		return cap * clampf(0.92 - burn * clampf(progress, 0.0, 1.0) * 0.9, 0.05, 1.0)
	elif burn < 0.0:
		return cap * clampf(0.1 - burn * clampf(progress, 0.0, 1.0), 0.0, 1.0)
	return cap * fill

## Perks: [{text, live}]. The pay rate is live (it multiplies shift pay
## aboard); the hull-class perks are stubs until their systems exist.
static func bonuses(id: String) -> Array:
	var out := []
	var rate := float(World.SHIPS[id].get("rate", 1.0))
	if absf(rate - 1.0) > 0.001:
		out.append({"text": "Shift pay x%.2f" % rate if rate < 1.0 else "Pays well: shift pay x%.2f" % rate, "live": true, "bad": rate < 1.0})
	for p in hull(id).perks:
		out.append({"text": p, "live": false, "bad": false})
	return out

## The next stops on her timetable after voyage v: [{what, port, t}], from
## the shared clock (the order a captain gives today is "keep the timetable").
static func timetable(id: String, voyage: int, n := 4) -> Array:
	var out := []
	var v := voyage
	while out.size() < n:
		var vt := World.voyage_times(id, v)
		out.append({"what": "Cast off", "port": World.port_name(vt.from), "t": int(vt.depart)})
		out.append({"what": "Arrive", "port": World.port_name(vt.to), "t": int(vt.arrive)})
		v += 1
	return out.slice(0, n)
