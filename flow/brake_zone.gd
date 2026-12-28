class_name BrakeZone
extends RefCounted

# Different approaches to the same fixed strip. Each pair is the starting
# fraction of cruising speed and the exponent of the acceleration curve.
const RAMPS:=[Vector2(.30,1),Vector2(.38,.60),Vector2(.14,1.6),
	Vector2(.24,2.4),Vector2(.56,1.1),Vector2(.29,.48),Vector2(.18,1),Vector2(.12,2.8)]
const ROUTE:=[
	0,2,0,3,5,2,0,3,1,6,
	2,1,6,4,3,0,5,2,0,3,
	4,6,3,1,2,0,5,6,3,4,
	0,2,4,3,1,6,5,2,0,4,
	6,1,3,5,0,2,7,2,4,6]
const AXLE:=74.0
const HZ:=60.0

var origin:float
var aim:int
var early:float
var late:float
var middle:int
var half_time:float
var peak_time:float
var entry:float
var cruise_at:float
var cruise:float
var initial:float
var exponent:float
var left:float
var right:float
var focus:float
var classic:bool

# Pick the three-stamp route nearest the intended trick, e.g. via the
# springboard rather than the direct path into the second swimming pool.
static func tour(spec:LevelSpec,rank:=0)->BrakeZone:
	var slot:=Coast.STOPS.find(spec.id)
	if not spec.relay.is_empty():
		var ideal:int=spec.relay.aim
		return BrakeZone.new(spec,[[ideal-12,ideal+12]],[[ideal-3,ideal+3]],ideal,slot,rank)
	var bands:Array=TourWindows.BANDS[spec.id] if slot>=0 else Hints.WINDOWS[spec.id]
	if slot<0:slot=49+int(spec.id.substr(1))
	return BrakeZone.new(spec,bands[0],bands[1],Coast.ideal(spec.id),slot,rank)

func _init(spec:LevelSpec,passes:Array,perfect:Array,preferred:int,slot:=-1,rank:=0)->void:
	origin=spec.start_x
	var best:Array=perfect[0]
	for band in perfect:
		if absf(preferred-.5*(band[0]+band[1]))<absf(preferred-.5*(best[0]+best[1])):best=band
	aim=(best[0]+best[1])>>1
	for band in passes:
		if aim>=band[0] and aim<=band[1]:
			early=band[0]-.5
			late=band[1]+.5
			break
	assert(early<aim and aim<late)
	focus=Ballistics.van(aim,origin)+AXLE
	classic=slot<0
	if classic:
		middle=aim
		left=Ballistics.van(early,origin)+AXLE
		right=Ballistics.van(late,origin)+AXLE
		peak_time=minf(4,minf(aim-best[0],best[1]-aim))
		return

	# The strip gets narrower and the approach faster in campaign order.
	# Compute the run-up once. No slowing down or steering inside the strip.
	focus-=BrakeRun.road_offset(spec)
	var width:=DeliveryRules.width(slot+1,rank)
	left=focus-width*.5
	right=focus+width*.5
	cruise=DeliveryRules.speed(slot+1)
	half_time=width*.5*HZ/cruise
	var ramp:Vector2=RAMPS[ROUTE[slot%ROUTE.size()]]
	exponent=ramp.y
	# Buying width must not shift the target or change the familiar approach.
	var reach:=DeliveryRules.width(slot+1,DeliveryRules.MAX_RANK)*.5
	var distance:=focus-reach-AXLE-origin
	var average:=cruise*(ramp.x+(1-ramp.x)/(1+exponent))
	if not spec.relay.is_empty() and (slot+1) not in RelayLayout.ORIGINAL_APPROACHES:
		# Give even short launches a readable approach. Vary acceleration,
		# not the final speed or the physical width of the window.
		var desired:=63.0+posmod(slot*20+floori(slot/7.0)*30,74)
		# Preserve the original timing of Night Shift and Freight Lift after
		# moving their platforms. Slots count from zero, map numbers from one.
		if slot+1==29:desired=61.0
		if slot+1==43:desired=109.0
		average=clampf(distance*HZ/(desired-reach*HZ/cruise),.235*cruise,.74*cruise)
		exponent=maxf(1,1.42*cruise/average-1)
	middle=roundi(distance*HZ/average+reach*HZ/cruise)
	cruise_at=middle-reach*HZ/cruise
	entry=middle-half_time
	# Align the brightest point with a real physics tick, preserving velocity
	# at the seam between the accelerating and cruising portions.
	initial=((1+exponent)*distance*HZ/cruise_at-cruise)/exponent
	peak_time=half_time*DeliveryRules.GREEN_EDGE*2

func offset(t:float)->float:
	return (center(t)+AXLE-focus)/(right-left)

func stars(t:float)->int:
	return DeliveryRules.grade(offset(t))

func speed(t:float)->float:
	if classic:return 70+44*t/HZ
	return lerpf(initial,cruise,pow(clampf(t/cruise_at,0,1),exponent))

func center(t:float)->float:
	if classic:return Ballistics.van(t,origin)
	if t>=cruise_at:return focus-AXLE+(t-middle)*cruise/HZ
	return origin+t/HZ*(initial+(speed(t)-initial)/(1+exponent))

# Level geometry and moving fixtures use the original 60 Hz trajectory
# clock. Its rate changes by course segment, always forward. Rounding is
# performed once, at input, with no clamping of misses to a winning shot.
func course(t:float)->float:
	if classic:return t
	if t<entry:return t*early/entry
	if t<middle:return lerpf(early,aim,(t-entry)/half_time)
	if t<middle+half_time:return lerpf(aim,late,(t-middle)/half_time)
	return late+(t-middle-half_time)

func strength(t:float)->float:
	if t<0:return 0.0
	var wheel:=center(t)+AXLE
	if wheel<left or wheel>right:return 0.0
	var reach:=focus-left if wheel<focus else right-focus
	return 1.0-absf(wheel-focus)/reach

func bullseye(t:float)->bool:
	if not classic:return stars(t)==3
	return absf(t-middle)<peak_time or t==middle
