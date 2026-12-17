extends SceneTree

var errors := 0
func check(condition:bool) -> void:
	if not condition: errors += 1

func _init() -> void:
	var address: LevelSpec = Book.LEVELS["01"]
	var upper := []
	var lower := []
	var plate := []
	for n in range(199):
		var x := Ballistics.van(n)+55.0
		var v := Ballistics.velocity(n)
		var t := (980.0-x)/v
		var y := Ballistics.position(400,-0.96*v,850,t)
		var vy := -0.96*v+850*t
		if Ballistics.fits(y,50,address.edges(t,1)):lower.append(n)
		if not Ballistics.fits(y,50,address.edges(t)):continue
		upper.append(n)
		var landing := Ballistics.crossing(296-y,vy,850)
		var hit := 980 + .64*v*landing
		var stop := hit+pow(.64*v*.5,2)/1100
		if absf(stop-1076)<=20:plate.append(n)
		if n==150:
			check(x==517.5 and Ballistics.wheel(n)==536.5 and v==557.5)
			check(absf(t-.8295964)<.001 and absf(y-248.498)<.1 and absf(vy-169.957)<.1)
			check(absf(landing-.1896011)<.001 and absf(hit-1047.650)<.1 and absf(stop-1076.583)<.1)
			check(absf(vy+850*landing-331.118)<.1)
	check(upper==range(129,174) and lower==range(93,103) and plate==range(146,155))
	check(Ballistics.fits(210,50,address.edges(0)) and not Ballistics.fits(209.999,50,address.edges(0)))
	print("Reference: ",[upper.size(),lower.size(),plate.size()]," failures=",errors)
	quit(int(errors>0))
