# Optional full run. Unlike tour_sweep, include every playable road tick
# until the bumper hits, even if the corresponding trajectory is past 198.
# godot --headless --path . --script res://tests/brake_sweep.gd
extends SceneTree

func _init()->void:
	var game:=GameFlow.new()
	game.session.coast=true
	var neighbors:=Book.LEVELS.keys().filter(func(id):return id.begins_with("R"))
	neighbors.sort()
	var attempts:=0
	var marked:=0
	var errors:=0
	var prev_duration:=INF
	var last:={}
	var totals:={}
	var longest:=0
	var most:=0
	var from_start:=0
	for id in Coast.STOPS+neighbors:
		game.prepare(id,true)
		var zone:=game.road.zone
		var duration:=2000*zone.half_time/BrakeZone.HZ
		while game.phase=="DRIVE" and game.tick<600:game.advance(false)
		if game.result.get("reason")!="crash" or duration>=prev_duration:
			push_error("No crash or non-decreasing window on "+id)
			errors+=1
		prev_duration=duration
		var limit:=game.tick
		var inside:=0
		var passed:=0
		var streaks:={}
		var slot:=Coast.STOPS.find(id)
		for press in limit:
			game.prepare(id,true)
			for i in press:game.advance(false)
			game.advance(true)
			for i in 460:
				if game.phase!="FLIGHT" and game.phase!="SETTLE":break
				game.advance(false)
			var on_strip:=zone.strength(press)>0
			var delivered:=game.phase=="RESULT" and game.goal_met()
			if game.phase!="RESULT" or (on_strip and not delivered) or (zone.bullseye(press) and game.result.stars!=3):
				push_error("Unexpected result on %s at %d / %s"%[id,press,game.result.get("reason",game.phase)])
				errors+=1
			inside+=int(on_strip)
			passed+=int(delivered)
			if slot<0 or not delivered:continue
			streaks[press]=last.get(press,0)+1
			totals[press]=totals.get(press,0)+1
			longest=maxi(longest,streaks[press])
			most=maxi(most,totals[press])
			if streaks[press]==slot+1:from_start=slot+1
		if inside==0:
			push_error("Unreachable strip on "+id)
			errors+=1
		print("%s / %s center=%d window=%.1fms attempts=%d marked=%d delivered=%d"%[
			game.session.number(id),id,zone.middle,duration,limit,inside,passed])
		attempts+=limit
		marked+=inside
		last=streaks
	if longest>3 or most>19:
		push_error("A fixed delay clears too many orders")
		errors+=1
	print("Brake sweep attempts=",attempts," marked=",marked," fixed start=",from_start,
		" longest=",longest," total=",most," errors=",errors)
	quit(int(errors>0))
