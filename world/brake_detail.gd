class_name BrakeDetail
extends Node2D

# A close-up under the tyre when one or more bands approach a screen pixel.
# The same coordinate maps both the wheel and the colour cuts into the lens.
const INK:=Color("1a304f")
const LIMIT:=34.0
const EDGES:=[-.5,-DeliveryRules.YELLOW_EDGE,-DeliveryRules.GREEN_EDGE,
	DeliveryRules.GREEN_EDGE,DeliveryRules.YELLOW_EDGE,.5]
var span:float
var offset:float
var colors:Array

func track(zone:BrakeZone,at:float,palette:Array)->void:
	span=zone.right-zone.left
	offset=zone.offset(at)
	colors=palette
	queue_redraw()

func _draw()->void:
	var width:=span+54.0
	var a:=span*.5
	var b:=width*.5
	draw_colored_polygon(PackedVector2Array([Vector2(-a,-2),Vector2(a,-2),
		Vector2(b,17),Vector2(-b,17)]),Color("223551b8"))
	for side in [-1,1]:
		draw_line(Vector2(a*side,0),Vector2(b*side,17),Color("ffffff88"),1.8,true)
	draw_line(Vector2(-b,24),Vector2(b,24),INK,25)
	for side in [-1,1]:draw_circle(Vector2(b*side,24),12.5,INK,true,-1,true)
	for j in 5:
		var low:float=width*EDGES[j]
		var high:float=width*EDGES[j+1]
		draw_rect(Rect2(low,16,high-low,16),colors[mini(j+1,5-j)])
	if absf(offset)>.63:return
	var x:=offset*width
	draw_line(Vector2(x,11),Vector2(x,36),INK,6,true)
	draw_line(Vector2(x,11),Vector2(x,36),Color.WHITE,3,true)
	draw_circle(Vector2(x,36),4,Color.WHITE,true,-1,true)
