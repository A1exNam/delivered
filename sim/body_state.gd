class_name BodyState
extends RefCounted

var kind: String
var x: float
var y: float
var w: float
var h: float
var vx: float
var vy: float
var angle := 0.0
var spin := 0.0
var room := -1
var support := ""
var quiet := 0
var lost := false
var units := 1
var damage := 0
var joint := 0.0
var stage := 0
var offset := 0.0
var local := 0.0
var caught_at := -1.0
var touched := {}
var on_lift := -1.0
var lift_y := 0.0
var resting := false
var surface_v := 0.0
var protected := false

func _init(type: String, px: float, py: float, width: float, height: float, ax: float, ay: float) -> void:
	kind = type
	x = px
	y = py
	w = width
	h = height
	vx = ax
	vy = ay

func ry() -> float:
	var a := deg_to_rad(angle)
	if kind=="EG": return (w + (h-w)*absf(cos(a))) * 0.5
	return (absf(sin(a))*w + absf(cos(a))*h)*0.5

func rx() -> float:
	var a := deg_to_rad(angle)
	return (absf(cos(a))*w + absf(sin(a))*h)*0.5

func pose() -> Array:
	return [kind,x,y,w,h,angle,room,support,units,damage,joint,stage,offset,lost,resting]

func finite() -> bool:
	return is_finite(x+y+vx+vy+spin+angle) and w>0 and h>0 and absf(vx)<4000 and absf(vy)<4000
