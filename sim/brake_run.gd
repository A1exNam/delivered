class_name BrakeRun
extends RefCounted

# Time on the road is measured in 60 Hz ticks. Flight checks the same
# continuous motion at 120 Hz, including after the throw.
const STOP:=10
const RACK_X:=55.0
const NOSE:=118.0
const WINDOW_RIGHT:=272.0
const WEDDING_LEFT:=-190.0
const HOUSE_MARGIN:=76.8
const BUS_MARGIN:=52.8
const CAMERA_X:=20.0

var level:LevelSpec
var pressed_at:=-1.0
var grade:=-1
var zone:BrakeZone
var launch_tick:=-1
var precision:=0.0
var perfect:=false
var frame:=0.0
var hit_at:=-1.0
var hit_x:=0.0
var impact_speed:=0.0

func _init(spec:LevelSpec,approach:BrakeZone)->void:
	level=spec
	zone=approach

static func window_left(spec:LevelSpec)->float:
	return WEDDING_LEFT if spec.id=="05" else -62.0

static func margin(spec:LevelSpec)->float:
	return HOUSE_MARGIN if spec.bus.is_empty() else BUS_MARGIN

# The facade has a different origin from the road. Account for the full
# travel of a moving bus without panning the street during an attempt.
static func road_offset(spec:LevelSpec)->float:
	var travel:=0.0 if spec.bus.is_empty() else absf(spec.bus[0])+12.0
	# Extra pier length belongs to the flight, never to the timing strip.
	var pier:=float(spec.relay.get("scroll",0.0))
	return maxf(0,spec.x-pier+WINDOW_RIGHT+margin(spec)+travel-1280-CAMERA_X)

func course(at:float)->float:
	if not zone.classic:return zone.aim+(at-zone.middle)
	if pressed_at<0 or at<pressed_at:return zone.course(at)
	return launch_tick+(at-pressed_at)

func wall_x(at:float)->float:
	return level.gate_x(course(at)/60.0)+window_left(level)-margin(level)-road_offset(level)

func crashed()->bool:
	return hit_at>=0

func stopped()->bool:
	return crashed() or (pressed_at>=0 and frame>=pressed_at+STOP)

func brake(tick:float)->void:
	pressed_at=tick
	frame=tick
	if not zone.classic:grade=zone.stars(tick)
	launch_tick=roundi(zone.course(tick))
	precision=zone.strength(tick)
	perfect=zone.bullseye(tick)

func speed(at:float)->float:
	if crashed() or (grade>=0 and at>=pressed_at):return 0.0
	if pressed_at<0 or at<=pressed_at:return zone.speed(at)
	var remaining:=maxf(0,1-(at-pressed_at)/STOP)
	return zone.speed(pressed_at)*remaining*remaining

# Integrate the decaying wheel speed for a short skid. The load leaves at
# the first touch, before any braking distance has been travelled.
func center(at:float)->float:
	if crashed():return hit_x
	if pressed_at<0 or at<=pressed_at:return zone.center(at)
	var remaining:=maxf(0,1-(at-pressed_at)/STOP)
	if grade>=0:return zone.center(pressed_at)
	var travel:=zone.speed(pressed_at)*STOP/180.0
	return zone.center(pressed_at)+travel*(1-remaining*remaining*remaining)

# The reference flight uses the facade coordinate system. Project its
# first frame back onto the real rack, including the sub-tick displacement.
func launch_offset()->float:
	if grade>=0:return -road_offset(level)
	if pressed_at<0:return 0.0
	return zone.center(pressed_at)-Ballistics.van(launch_tick,level.start_x)

# Resolve contact at the bumper instead of allowing a frame of penetration.
func advance_to(at:float)->bool:
	frame=at
	if crashed() or grade>0:return false
	var wall:=wall_x(at)
	if center(at)+NOSE<wall:return false
	impact_speed=maxf(0,speed(at)-LevelSpec.speed(level.bus,course(at)/60.0))
	hit_at=at
	hit_x=wall-NOSE
	return true
