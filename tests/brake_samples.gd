extends RefCounted

# Regression fixtures are labelled by trajectory. Play the nearest real
# press, including the complete run-up, rather than injecting that trajectory.
static func press_for(zone:BrakeZone,trajectory:int)->int:
	var t:=0
	while zone.course(t+1)<=trajectory:t+=1
	return t if trajectory-zone.course(t)<=zone.course(t+1)-trajectory else t+1

static func approach(flow:GameFlow,trajectory:int)->void:
	flow.drive()
	var press:=press_for(flow.road.zone,trajectory)
	while flow.phase=="DRIVE" and flow.tick<press:flow.advance(false)
