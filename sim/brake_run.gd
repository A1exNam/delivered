class_name BrakeRun
extends RefCounted

# Time on the road is measured in 60 Hz ticks. Flight checks the same
# continuous motion at 120 Hz, even after the player lets go.
const PEAK:=36
const STOP:=54
const RACK_X:=55.0
const NOSE:=118.0
const WINDOW_RIGHT:=272.0
const WEDDING_LEFT:=-190.0
const HOUSE_MARGIN:=76.8
const BUS_MARGIN:=52.8
const CAMERA_X:=20.0

var level:LevelSpec
var pressed_at:=-1
var released_at:=-1
var frame:=0.0
var hit_at:=-1.0
var hit_x:=0.0
var impact_speed:=0.0

func _init(spec:LevelSpec)->void:
	level=spec

static func window_left(spec:LevelSpec)->float:
	return WEDDING_LEFT if spec.id=="05" else -62.0

static func margin(spec:LevelSpec)->float:
	return HOUSE_MARGIN if spec.bus.is_empty() else BUS_MARGIN

# The facade has a different origin from the road. Account for the full
# travel of a moving bus without panning the street during an attempt.
static func road_offset(spec:LevelSpec)->float:
	var travel:=0.0 if spec.bus.is_empty() else absf(spec.bus[0])+12.0
	return maxf(0,spec.x+WINDOW_RIGHT+margin(spec)+travel-1280-CAMERA_X)

func wall_x(at:float)->float:
	return level.gate_x(at/60.0)+window_left(level)-margin(level)-road_offset(level)

func crashed()->bool:
	return hit_at>=0

func stopped()->bool:
	return crashed() or (pressed_at>=0 and frame>=pressed_at+STOP)

func hold(at:float)->float:
	return 0.0 if pressed_at<0 else maxf(0,at-pressed_at)

func press_speed()->float:
	return 70.0+44.0*pressed_at/60.0

# Brake force rises linearly. Integrating once gives the fraction of
# approach speed lost, integrating twice gives chassis travel below.
static func loss(duration:float)->float:
	var u:=clampf(duration/STOP,0,1)
	return u*(.4+.6*u)

func speed(at:float)->float:
	if crashed():return 0.0
	if pressed_at<0:return 70.0+44.0*at/60.0
	return press_speed()*(1-loss(hold(at)))

func center(at:float)->float:
	if crashed():return hit_x
	if pressed_at<0 or at<=pressed_at:return Ballistics.van(at,level.start_x)
	var u:=minf(hold(at)/STOP,1)
	return Ballistics.van(pressed_at,level.start_x)+press_speed()*u*STOP/60.0*(1-.2*u-.2*u*u)

# On rollers the load keeps its free motion until the spring catches it.
# The last 12 px of travel compress the stop instead of sliding off the roof.
func rack_x(at:float)->float:
	if crashed():return hit_x+RACK_X+38
	if pressed_at<0 or hold(at)<=PEAK:return Ballistics.van(at,level.start_x)+RACK_X
	var peak:=pressed_at+PEAK
	var travel:=Ballistics.van(peak,level.start_x)-center(peak)
	var u:=clampf((hold(at)-PEAK)/(STOP-PEAK),0,1)
	return center(at)+RACK_X+travel+12.0*u*(2-u)

# The spring stores relative momentum, then dissipates it as the van
# stops. This curve depends only on the held time, never on a target.
static func power(duration:float)->float:
	var optimum:=loss(PEAK)
	var lost:=loss(duration)
	var gap:=(optimum-lost)/optimum if lost<optimum else (lost-optimum)/(1-optimum)
	return 1.0-gap*gap*gap

func impulse(at:float)->Array[float]:
	var charge:=power(hold(at))
	var kick:=Ballistics.velocity(pressed_at+PEAK)*charge
	return [(speed(at)*(1-charge)+kick)*level.cargo.kx,-.96*kick*level.cargo.ky]

# Resolve contact at the bumper instead of allowing a frame of penetration.
func advance_to(at:float)->bool:
	frame=at
	if crashed():return false
	var wall:=wall_x(at)
	if center(at)+NOSE<wall:return false
	impact_speed=maxf(0,speed(at)-LevelSpec.speed(level.bus,at/60.0))
	hit_at=at
	hit_x=wall-NOSE
	return true
