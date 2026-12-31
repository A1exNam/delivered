extends RefCounted

# All camera timing is in shot seconds. A pause, the bullseye freeze and
# rendering at a different frame rate must show exactly the same framing.
const MID:=Vector2(640,360)
const BOUNCE_PEAK:=1.1
const DIRECT_PEAK:=1.15
# Keep the same contrast between arcs and impacts, even during landing.
const CRUISE:=1.0+(BOUNCE_PEAK-1.0)*.625
const RESET:=.28
const BOUNCES:=["pad","awning","lift","spring","net","arm","wall","rail"]
var road:BrakeRun
var hits:=PackedFloat64Array()
var landing:=INF

func start(run:BrakeRun,shot:ShotSim)->void:
	road=run
	hits.clear()
	landing=INF
	if shot is RelayShot and run.grade>0:
		# Relay arcs solve their vertical crossing times in advance. Lateral
		# errors change the impact points, not the height of each surface.
		for leg in shot.spec.relay.stages:
			if leg.kind=="table":landing=leg.arrival
			else:hits.append(leg.arrival)
		return

	# A miss can leave the route at any point. Sample only the independent
	# launch copy up to its first landing. Never advance the live bodies or
	# plan a second throw. Ordinary pier fixtures also use this path.
	var preview:ShotSim=RelayShot.new(run) if shot is RelayShot else LaunchPlan.copy_launch(shot)
	while preview.result.is_empty():
		preview.step()
		if preview.core.support not in ["","lift","bridge"]:break
	for event in preview.events:
		if event[5]!=shot.cargo.id:continue
		var kind:String=event[1]
		if kind.begins_with("stage") or kind in BOUNCES:
			if hits.is_empty() or event[0]-hits[-1]>.12:hits.append(event[0])
	landing=preview.core.caught_at if preview.core.caught_at>=0 else preview.t

func follow(t:float)->float:
	# Leave enough room to see the receiver and any separated cups land.
	return smoothstep(0,.46,t)*(1.0-smoothstep(landing-.34,landing+RESET,t))

func magnification(t:float)->float:
	var rise:=smoothstep(0,.49,t)
	var settle:=1.0-smoothstep(landing-.08,landing+RESET,t)
	var amount:=0.0
	for i in hits.size():
		var delta:=t-hits[i]
		var span:=.32
		if delta<0 and i>0:span=minf(span,(hits[i]-hits[i-1])*.5)
		if delta>=0 and i+1<hits.size():span=minf(span,(hits[i+1]-hits[i])*.5)
		# Adjacent peaks meet at cruise scale, with zero slope on both sides.
		var gap:=absf(delta)
		if gap<span:amount=maxf(amount,1.0-smoothstep(0,span,gap))
	var target:=DIRECT_PEAK if hits.is_empty() else lerpf(CRUISE,BOUNCE_PEAK,amount)
	return lerpf(1.0,target,rise*settle)

func reset()->void:
	road=null
	hits.clear()
	landing=INF
