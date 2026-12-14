extends SceneTree
## Calibrate Sweep's curve. Usage (from repo root):
##   Godot --headless --path game --script res://tools/sweep_sim.gd -- [shifts=40] [bots=casual,plain,patient,bold] [grades=1,4,7,9,11,16,23,31]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 40
	var bots := (a[1] if a.size() > 1 else "casual,plain,patient,bold").split(",")
	var grades := (a[2] if a.size() > 2 else "1,4,7,9,11,16,23,31").split(",")
	print("grade  bot       clear%  found%  spare%  sweeps  time  deal-ms")
	for gs in grades:
		var gr := int(gs)
		var t0 := Time.get_ticks_msec()
		for i in 5:
			Sweep.create(9000 + i, gr)
		var deal_ms := (Time.get_ticks_msec() - t0) / 5.0
		for bot in bots:
			var c := 0
			var share := 0.0
			var spare := 0.0
			var tm := 0.0
			var wv := 0.0
			for i in n:
				var r := SweepBots.play(bot, 1000 + i * 31 + gr * 7, gr)
				c += 1 if r.won else 0
				share += float(r.right) / r.mines
				spare += r.spare if r.won else 0.0
				tm += r.t
				wv += r.waves
			print("%5d  %-8s  %5.0f  %6.0f  %6.0f  %6.1f  %4.0f  %5.0f" % [gr, bot, 100.0 * c / n, 100.0 * share / n,
				100.0 * spare / maxf(1, c), wv / n, tm / n, deal_ms])
	quit()
