extends SceneTree
## Calibrate Hew's curve. Usage (from repo root):
##   Godot --headless --path game --script res://tools/hew_sim.gd -- [shifts=30] [bots=first,steady,keen,one] [grades=1,3,5,8,11,15,20,30,40] [pace=4]
## pace: seconds a move takes (the bots' thinking), give or take half.

func _initialize() -> void:
	var a := OS.get_cmdline_user_args()
	var n := int(a[0]) if a.size() > 0 else 30
	var bots := (a[1] if a.size() > 1 else "first,steady,keen,one").split(",")
	var grades := (a[2] if a.size() > 2 else "1,3,5,8,11,15,20,30,40").split(",")
	var pace := float(a[3]) if a.size() > 3 else 4.0
	print("grade  bot     clear%  rocks/3  scoops  spare%  cuts  rating+/shift")
	for gs in grades:
		var gr := int(gs)
		for bot in bots:
			var c := 0
			var rocks := 0.0
			var sc := 0.0
			var sp := 0.0
			var cuts := 0.0
			var dr := 0.0
			for i in n:
				var r := HewBots.play(bot, 1000 + i * 31 + gr * 7, gr, pace)
				c += 1 if r.cleared else 0
				rocks += r.rocks
				sc += r.scoops
				sp += r.spare if r.cleared else 0.0
				cuts += r.cuts
				dr += StationSkill.delta(r.cleared, r.share, r.spare)
			print("%5d  %-6s  %5.0f  %7.2f  %6.1f  %6.0f  %4.1f  %+.2f" % [gr, bot, 100.0 * c / n, rocks / n, sc / n,
				100.0 * sp / maxf(1, c), cuts / n, dr / n])
	quit()
