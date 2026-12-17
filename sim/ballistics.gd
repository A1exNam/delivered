class_name Ballistics
extends RefCounted

const H := 1.0/120.0
const G := 850.0
const EPS := 0.00001
const RULES := "1.0"

static func van(n: float, start := 150.0) -> float:
	var t := n / 60.0
	return start + 70.0*t + 22.0*t*t

static func wheel(n: float) -> float:
	return van(n)+74.0

static func velocity(n: int) -> float:
	return 340.0+87.0*n/60.0

static func position(x: float, v: float, a: float, t: float) -> float:
	return x + (v + a*t*0.5)*t

# Time until crossing a plane along its positive normal.
static func crossing(dist: float, speed: float, acceleration: float) -> float:
	if dist <= EPS and speed >= 0.0: return 0.0
	if absf(acceleration) < EPS:
		return dist / speed if speed > EPS else INF
	var disc := speed*speed + 2.0*dist*acceleration
	if disc < 0: return INF
	return (sqrt(disc)-speed)/acceleration

static func fits(y: float, radius: float, bounds: Vector2) -> bool:
	return y-radius >= bounds.x-EPS and y+radius <= bounds.y+EPS
