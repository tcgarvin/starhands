class_name Landmarks
## The sky landmarks are map markers (Tim, 14 Dec 2026: "oh, I know that
## nebula, we must be near such and such"). Each sits at a fixed place on the
## map; what you see is a pure function of where you are and which way you're
## heading, no state. docs/economy/README.md ("The map and the sky") and
## docs/art/locations.md ("Sky landmarks"). Art: Astra's grids in
## tools/art_src/space/sky/, exported to res://art/space/sky_<name>.png.

## Each landmark: map position, distance class (near/regional/far), its
## sprites by size (nearest first, with the distance it switches at), and how
## far off the horizon it sits as fractions of the picture: base always, plus
## lift more when abeam. Regional ones are only seen within "seen" map units,
## so they mean "you're near". The compass galaxies sit high to clear the
## ports; Tallow is on the shadow side of the trunk, so it passes below her,
## clear of the Lamp.
const LANDMARKS := {
	"lamp": {"name": "the Lamp", "at": Vector2(5, -40), "class": "far",
		"sizes": [["lamp", 0.0]], "base": 0.10, "lift": 0.20},
	"steam": {"name": "the Steam", "at": Vector2(16, 1), "class": "regional", "seen": 12.0,
		"sizes": [["steam_near", 8.0], ["steam_far", 0.0]], "base": 0.02, "lift": 0.10},
	"veil": {"name": "the Ember Veil", "at": Vector2(5, 13), "class": "regional", "seen": 12.0,
		"sizes": [["veil_near", 9.0], ["veil_far", 0.0]], "base": 0.06, "lift": 0.14},
	"tallow": {"name": "Tallow", "at": Vector2(4, 1.6), "class": "near",
		"sizes": [["tallow_3", 2.6], ["tallow_2", 4.5], ["tallow_1", 0.0]], "base": 0.08, "lift": 0.12},
	"wheel": {"name": "the Wheel", "at": Vector2(-60, 0), "class": "far",
		"sizes": [["wheel", 0.0]], "base": 0.26, "lift": 0.0},
	"needle": {"name": "the Needle", "at": Vector2(70, 0), "class": "far",
		"sizes": [["needle", 0.0]], "base": 0.30, "lift": 0.0},
	"wishbone": {"name": "the Wishbone", "at": Vector2(-21, -6), "class": "regional", "seen": 12.0,
		"sizes": [["wishbone_near", 8.0], ["wishbone_far", 0.0]], "base": 0.04, "lift": 0.12},
	"chimes": {"name": "the Chimes", "at": Vector2(30, -3), "class": "regional", "seen": 12.0,
		"sizes": [["chimes_near", 8.0], ["chimes_far", 0.0]], "base": 0.16, "lift": 0.10},
}
## Drawn back to front: far things behind regional behind near.
const ORDER := ["wheel", "needle", "lamp", "veil", "steam", "wishbone", "chimes", "tallow"]

## Port positions live in World.PORTS.
static func port_at(port: String) -> Vector2:
	return World.port_at(port)

## Where a ship is on the map between two ports, 0..1 of the way (an
## express run's path: World.path_point).
static func ship_at(from_port: String, to_port: String, progress: float, via := []) -> Vector2:
	return World.path_point([from_port] + via + [to_port], progress).at

## Which sprite a landmark shows at this distance.
static func sprite_for(id: String, dist: float) -> String:
	for s in LANDMARKS[id].sizes:
		if dist < float(s[1]) or float(s[1]) == 0.0:
			return s[0]
	return LANDMARKS[id].sizes[-1][0]

## The sky to one side of her lane, as NAV draws it: for each landmark, the
## sprite and where its centre goes as fractions of the picture (x 0 = left,
## 1 = right; y 0 = top). Bearing against her heading sets x: dead ahead at
## the right edge (still in view), abeam in the middle, behind at the left. Sunward of her
## track sits above the horizon, the other side below; abeam rides highest.
static func view(pos: Vector2, heading: Vector2) -> Array:
	var out := []
	var hd := heading.normalized() if heading.length() > 0.0001 else Vector2.RIGHT
	for id in ORDER:
		var L: Dictionary = LANDMARKS[id]
		var d: Vector2 = L.at - pos
		var dist := d.length()
		if dist > float(L.get("seen", INF)):
			continue    # a regional landmark only shows in its own region
		var a := absf(hd.angle_to(d))           # 0 ahead .. PI behind
		var cross := hd.x * d.y - hd.y * d.x    # < 0: sunward side (map -y)
		var side := -1.0 if cross <= 0.0 else 1.0
		var x := 0.93 - 0.86 * a / PI
		var y := 0.5 + side * (float(L.base) + float(L.lift) * sin(a)) + (0.0 if side < 0.0 else 0.06)
		out.append({"id": id, "sprite": sprite_for(id, dist), "x": x, "y": y, "dist": dist})
	return out
