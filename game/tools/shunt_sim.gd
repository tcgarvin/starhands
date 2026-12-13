extends SceneTree
## Calibrate Shunt's curve. Usage (from repo root):
##   Godot --headless --path game --script res://tools/shunt_sim.gd -- [panels=60] [bots=casual,greedy,keen] [grades=1,3,5,8,12,16,20,30]

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 60
	var bots := (a[1] if a.size() > 1 else "casual,greedy,keen").split(",")
	var grades := (a[2] if a.size() > 2 else "1,3,5,8,12,16,20,30").split(",")
	print("grade  bot      clear%   lit%   spare%  turns  charge")
	for gs in grades:
		var gr := int(gs)
		for bot in bots:
			var c := 0
			var lit := 0.0
			var spare := 0.0
			var turns := 0
			var charge := 0
			for i in n:
				var r := ShuntBots.play(bot, 1000 + i * 31 + gr * 7, gr)
				c += 1 if r.cleared else 0
				lit += r.lit
				spare += r.spare if r.cleared else 0.0
				turns += r.turns
				charge += r.charge
			print("%5d  %-7s  %5.0f  %5.0f  %6.0f  %5.1f  %5.1f" % [gr, bot, 100.0 * c / n, 100.0 * lit / n,
				100.0 * spare / maxf(1, c), float(turns) / n, float(charge) / n])
	quit()
