class_name DeliveryRules
extends RefCounted

const STOPS:=100
const START_WIDTH:=146.0
const MAX_RANK:=8
const PRICE:=100
const BONUS:=.02
const GREEN_EDGE:=.15
const YELLOW_EDGE:=.35
const REWARDS:=[0,10,12,14]

static func width(level:int,rank:int)->float:
	var p:=clampf((level-1)/99.0,0,1)
	return START_WIDTH*(pow(.04,p)+BONUS*clampi(rank,0,MAX_RANK))

static func speed(level:int)->float:
	return 185.0+45.0*clampf((level-1)/99.0,0,1)

# Signed distance from the middle in units of the full width. A shared
# boundary belongs to the better grade, including the two outside edges.
static func grade(offset:float)->int:
	var d:=absf(offset)
	if d>.5+1e-10:return 0
	if d<=GREEN_EDGE+1e-10:return 3
	return 2 if d<=YELLOW_EDGE+1e-10 else 1
