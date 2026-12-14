extends SceneTree
## Calibrate the economy (docs/economy/README.md): robots only, no hands.
## Usage (from repo root):
##   Godot --headless --path game --script res://tools/economy_sim.gd -- [days=30] [every=24]
## Prints every warehouse's stock as a share of target every `every` hours,
## then each row's min/max share and hours spent at capacity, and freight per lane.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var days := int(a[0]) if a.size() > 0 else 30
	var every := int(a[1]) if a.size() > 1 else 24
	World.fleet = {}
	var t0 := World.EPOCH + 86400 * 3
	var st := Economy.started(t0)
	var lo := {}
	var hi := {}
	var full := {}
	var head := "hour  "
	for p in Economy.cfg().ports:
		for g in Economy.goods():
			if Economy._consumes(p, g) or Economy.makes(p, g):
				head += "%-6s" % (p.substr(0, 2) + ":" + g.substr(0, 3))
	print(head)
	for h in days * 24:
		Economy.advance(st, t0 + (h + 1) * 3600)
		var line := "%4d  " % (h + 1)
		for p in Economy.cfg().ports:
			for g in Economy.goods():
				if not (Economy._consumes(p, g) or Economy.makes(p, g)):
					continue
				var key := "%s:%s" % [p, g]
				var rc := Economy.row_cfg(p, g)
				var f := float(Economy.stock(st, p, g)) / float(rc.target)
				lo[key] = minf(lo.get(key, 99.0), f)
				hi[key] = maxf(hi.get(key, 0.0), f)
				if Economy.stock(st, p, g) >= int(rc.capacity) * 0.95:
					full[key] = int(full.get(key, 0)) + 1
				line += "%-6.2f" % f
		if (h + 1) % every == 0:
			print(line)
	print("\nrow             min   max   hours>=95%cap  price")
	for key in lo:
		var p: String = key.get_slice(":", 0)
		var g: String = key.get_slice(":", 1)
		var q := Economy.quote(st, p, g)
		print("%-15s %5.2f %5.2f %5d          %d/%d %s" % [key, lo[key], hi[key], int(full.get(key, 0)), q.sell, q.buy, q.word])
	print("\ntally ", JSON.stringify(st.tally))
	var lanes := {}
	for cid in st.contracts:
		var c: Dictionary = st.contracts[cid]
		var k := "%s>%s %s" % [c.from, c.to, c.good]
		lanes[k] = int(lanes.get(k, 0)) + int(c.qty)
	print("freight in the last day: ", JSON.stringify(lanes, "  "))
	quit()
