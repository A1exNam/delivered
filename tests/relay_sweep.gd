# Exercise the real ungraded simulation at sub-frame positions for every
# width. A passing score alone is not evidence that the load arrived.
# godot --headless --path . --script res://tests/relay_sweep.gd
extends SceneTree

var attempts:=0
var failures:=0
var impacts:=0
var released:=0

func cups_landed(m:ShotSim)->bool:
	var saucer:=m.spec.id=="49"
	var floor_y:=m.spec.floor_y+(32.0 if saucer else -20.0)
	var previous:=INF
	var count:=0
	for b in m.bodies:
		if b.kind!="cup":continue
		count+=1
		if not b.resting or b.room!=0 or b.angle!=0 or not is_equal_approx(b.y+b.ry(),floor_y):return false
		if saucer:
			if b.support!="saucer" or absf(b.x-m.spec.x-214)>1:return false
		else:
			# Right to left, after the tray has touched down.
			if b.support!="tray" or absf(b.x-m.core.x)+b.rx()>m.core.w*.5:return false
			if b.caught_at>=previous or b.caught_at<=m.core.caught_at:return false
			previous=b.caught_at
	return count==(1 if saucer else 4) and m.recovered==count and m.lost_cups==0 and m.loose==0

func _init()->void:
	var ids:=Coast.STOPS.duplicate()
	for j in range(1,11):ids.append("R%02d"%j)
	for id in ids:
		var s:=Book.campaign(id)
		for rank in range(DeliveryRules.MAX_RANK+1):
			var z:=BrakeZone.tour(s,rank)
			for offset in [-.50001,-.5,-.427,-.35001,-.35,-.273,-.15001,-.15,-.082,0,.063,.15,.15001,.23,.35,.35001,.45,.5,.50001]:
				var road:=BrakeRun.new(s,z)
				road.brake(z.middle+2*z.half_time*offset)
				var m:=LaunchPlan.throw_at(road)
				var shot:=m.run()
				attempts+=1
				var ok:bool=road.grade==DeliveryRules.grade(offset) and not shot.invalid and (road.grade>0)==(shot.stars>0)
				if road.grade>0 and s.relay.is_empty() and id in LaunchPlan.SCENES:
					ok=ok and shot.facts.has_all(LaunchPlan.SCENES[id])
				if road.grade>0 and not s.relay.is_empty():
					ok=ok and shot.count==s.cargo.units and shot.room==0 and shot.facts.has("entry0")
					var trigger:=-1.0
					for i in s.relay.stages.size()-1:
						var stage:Dictionary=s.relay.stages[i]
						var key:="stage"+str(i)
						ok=ok and shot.facts.has(key)
						impacts+=1
						if stage.obstacle!="":
							ok=ok and shot.facts.has("prop"+str(i))
							impacts+=1
						if ok and stage.obstacle=="gate":
							ok=trigger>=0 and shot.facts["prop"+str(i)]-trigger>=RelayLayout.GATE_OPEN_TIME
						if ok and stage.kind in ["switch","lever","domino"]:
							trigger=shot.facts[key]
						if stage.kind=="cups":
							ok=ok and cups_landed(m)
							if id=="49":ok=ok and shot.facts.has("save") and "F19" in shot.photos
							released+=m.recovered
					if id=="24":ok=ok and "F13" in shot.photos
					if s.cargo.id=="PO":
						ok=ok and m.core.stage==4 and not m.core.damage and shot.facts.has_all(["fan","hiss"])
						ok=ok and shot.facts.fan<=shot.facts.hiss and shot.facts.hiss<shot.facts.entry0
				if not ok:
					failures+=1
					if failures<10:push_error("%s / rank %d / %f / grade %d / actual %d / %s"%[id,rank,offset,road.grade,shot.stars,shot.facts])
	print("Launch sweep attempts=",attempts," interactions=",impacts," cups=",released," errors=",failures)
	quit(int(failures>0))
