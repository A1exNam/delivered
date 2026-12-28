class_name RelayView
extends "res://world/ride_art.gd"

var stages:Array
var time:float
var events:Dictionary
var contacts:Array
var bodies:Array

func paint(spec:LevelSpec,physical:float,elapsed:float,data:Dictionary,poses:Array)->void:
	stages=spec.relay.stages
	clock=physical
	time=elapsed
	events=data.get("facts",{})
	contacts=data.get("events",[])
	bodies=poses
	queue_redraw()

func _draw()->void:
	var trigger:=-1.0
	for i in stages.size()-1:
		var leg:Dictionary=stages[i]
		var x:=RelayLayout.surface_x(leg,clock)
		var touch:=float(events.get("stage"+str(i),-1))
		var age:=time-touch if touch>=0 else -1.0
		if leg.kind=="dolphin" and touch<0 and time>=0:
			age=minf(-.001,time-leg.arrival) if time<=leg.arrival else -1.0
		var y:=RelayLayout.surface_y(leg,age)
		if leg.kind=="sling":
			var turn_age:=time-float(events.get("turn",INF))
			y=RelayLayout.sling_height(leg,turn_age)
		var width:float=leg.span
		if leg.kind not in ["crane","airship","bubble"]:image("coast/shadow",x,FLOOR,width+13,11,0,.47)
		station(leg.kind,x,y,width,age)
		if leg.obstacle!="":
			var hit:=float(events.get("prop"+str(i),-1))
			prop(leg,trigger,time-hit if hit>=0 else -1.0)
		if leg.kind in ["switch","lever","domino"]:trigger=age
	# A moving platform may have left the impact point by the next frame.
	for j in range(contacts.size()-1,-1,-1):
		var event:Array=contacts[j]
		var age:float=time-event[0]
		if age>.24:break
		if event[1].begins_with("stage"):
			var leg:Dictionary=stages[int(event[1].trim_prefix("stage"))]
			if leg.kind!="lift":impact(Vector2(event[2],leg.y),age,leg.kind in RelayLayout.PASSIVE)
		elif event[1]=="dock" and not bodies.is_empty():
			impact(Vector2(event[2],event[3]+bodies[0][4]*.5),age,false)
	for p in bodies:
		if p[0]=="beach_ball" and not p[13]:beach_ball(p[1],p[2],29,deg_to_rad(p[5]))

func impact(at:Vector2,age:float,passive:bool)->void:
	var u:=clampf(age/.24,0,1)
	var reach:=(55.0 if passive else 78.0)*u*(2-u)
	var tint:=LIGHT if passive else BUTTER
	for side in [-1,1]:
		for i in 3:
			var ray:=Vector2(side,0).rotated(-side*(.21+i*.44))
			var tip:=at+ray*(17+reach*(1-.12*i))
			var tail:=tip-ray*(15+6*i)*(1-u)
			var color:=Color(CREAM if i==1 else tint,1-u*u)
			draw_line(tail,tip,color,4.5-2*u,true)
			dot(tip.x,tip.y,2.4*(1-u),color)

func prop(leg:Dictionary,trigger:float,age:float)->void:
	var x:float=leg.prop_x+leg.lead
	var y:float=leg.prop_y
	var kind:String=leg.obstacle
	if kind=="balloon":
		# The clip lets go. From here the ball is a separate physics body.
		var cord:=y-31-(y+5)*smoothstep(0,.35,age)
		if cord>0:
			line(x,0,x,cord,3,BLUE)
			dot(x,cord,6,INK)
			dot(x,cord,3,BUTTER)
		if age<0:beach_ball(x,y,29,-.21)
		return
	if kind=="pinwheel":
		line(x,y,x,FLOOR,6,INK)
		bar(x-21,FLOOR-9,42,9,GOLD)
		var turn:=clock*1.3
		if age>=0:turn+=signf(leg.gain)*17*(1-exp(-age*3.1))
		for j in 6:
			draw_set_transform(Vector2(x,y),turn+j*TAU/6)
			var tint:Color=[CORAL,BUTTER,LIGHT][j%3]
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(7,-40),Vector2(34,-23)]),tint)
			draw_colored_polygon(PackedVector2Array([Vector2.ZERO,Vector2(7,-40),Vector2(10,-16)]),tint.darkened(.2))
		draw_set_transform(Vector2.ZERO)
		dot(x,y,9,CREAM)
		dot(x,y,5,ROSE)
		if age>=0 and age<.53:
			var t:=age/.53
			for j in 9:
				var ray:=Vector2.from_angle(j*TAU/9+signf(leg.gain)*t*.8)
				var p:=Vector2(x,y)+ray*(36+t*(54+j%3*16))
				p.y+=72*t*t
				var tail:=p+ray.rotated(j*1.41+t*6)*(11-7*t)
				var color:Color=[BUTTER,LIGHT,CORAL][j%3]
				draw_line(p,tail,Color(color,1-t*t),5,true)
		return
	if kind=="gate":
		var open:=smoothstep(0,RelayLayout.GATE_OPEN_TIME,trigger)
		var lower:=y+56-157*open
		for side in [-1,1]:
			var u:float=x+side*13
			line(u,0,u,lower-11,4,BLUE)
		draw_rect(Rect2(x-21,lower-104,42,100),INK)
		bar(x-24,lower-107,48,8,BLUE)
		for j in 6:
			var v:=lower-13-j*15
			line(x-16,v,x+16,v-8,8,GOLD)
		bar(x-26,lower-8,52,10,TEAL if open>.9 else CORAL)
		signal_lamp(x,lower-49,open>.9)
		return
	if kind=="bell":
		music(x,y,age)
		# The outward bell hangs over the folded sling. Reel it in before
		# the fork rises into the return arc.
		if leg.kind=="turn":
			y=lerpf(y,-42,smoothstep(.24,.70,age))
			if y<=-40:return
		if y>27:line(x,0,x,y-27,3,BLUE)
		dot(x,y-27,7,ROSE)
		var swing:=0.0 if age<0 else sin(26*age)*1.12*exp(-3.4*age)
		draw_set_transform(Vector2(x,y-27),swing)
		dot(0,47,9,ROSE)
		dot(0,23,20,GOLD)
		draw_colored_polygon(PackedVector2Array([Vector2(-20,21),Vector2(20,21),Vector2(26,44),Vector2(-26,44)]),GOLD)
		line(-11,21,-14,34,6,BUTTER)
		bar(-31,40,62,9,BUTTER)
		draw_set_transform(Vector2.ZERO)
		return
	var pane:=kind=="glass"
	var h:=61 if pane else 43
	var hanger:=y-h-(y+6)*smoothstep(.05,.46,age)
	if hanger>0:
		for side in [-1,1]:line(x+side*17,0,x+side*17,hanger,2,Color(BLUE,.65))
		bar(x-30,hanger-5,60,8,TEAL if pane else ROSE)
	if age<0:
		if pane:
			draw_rect(Rect2(x-22,y-h+2,44,2*h),Color("6be2f599"))
			draw_rect(Rect2(x-22,y-h+2,44,2*h),Color("edffff"),false,3,true)
			for d in [-12,9]:line(x-17,y+14+d,x+17,y-18+d,6,CREAM)
		else:
			tile(Tile.TARGET,x,y-h-4,97)
	elif age<.77:
		var colors:=[CREAM,LIGHT,Color("79dcff")] if pane else [GOLD,CORAL,ROSE]
		for j in 14:
			var u:=x+cos(23*j)*(17+age*128)+age*68*signf(leg.gain)
			var v:=y+sin(j*3.4)*h-age*(33+17*(j%9))+365*age*age
			draw_set_transform(Vector2(u,v),j*7+age*(j+3))
			var tint:Color=colors[j%3]
			tint.a=1-smoothstep(.35,.76,age)
			draw_colored_polygon(PackedVector2Array([Vector2(-7,-8),Vector2(8,3),Vector2(-4,12)]),tint)
		draw_set_transform(Vector2.ZERO)
