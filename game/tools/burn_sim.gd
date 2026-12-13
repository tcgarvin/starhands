extends SceneTree
## Calibrate Burn's curve. Usage (from repo root):
##   Godot --headless --path game --script res://tools/burn_sim.gd -- [floors=40] [bots=casual,regular,keen] [grades=1,3,5,8,12,16,20,30]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 40
	var bots := (a[1] if a.size() > 1 else "casual,regular,keen").split(",")
	var grades := (a[2] if a.size() > 2 else "1,3,5,8,12,16,20,30").split(",")
	print("grade  bot      clear%  gauge%  spare%  time  trips  lost-to")
	for gs in grades:
		var gr := int(gs)
		for bot in bots:
			var c := 0
			var share := 0.0
			var spare := 0.0
			var tm := 0.0
			var trips := 0
			var whys := {}
			for i in n:
				var r := BurnBots.play(bot, 1000 + i * 31 + gr * 7, gr)
				c += 1 if r.won else 0
				share += r.share
				spare += r.spare if r.won else 0.0
				tm += r.t
				trips += r.trips
				if not r.won:
					whys[r.why] = int(whys.get(r.why, 0)) + 1
			print("%5d  %-7s  %5.0f  %6.0f  %6.0f  %4.0f  %5.2f  %s" % [gr, bot, 100.0 * c / n, 100.0 * share / n,
				100.0 * spare / maxf(1, c), tm / n, float(trips) / n, JSON.stringify(whys)])
	quit()
