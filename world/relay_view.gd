class_name RelayView
extends Node2D

# Back plane of an outdoor stunt course. Use the same support coordinates,
# event times and clock as the solver, including repeated hits of one type.
const INK:=Color("24395b")
const BLUE:=Color("3674a3")
const TEAL:=Color("18b6b0")
const LIGHT:=Color("78e6d3")
const CORAL:=Color("ff5548")
const ROSE:=Color("bc3451")
const GOLD:=Color("ffba30")
const BUTTER:=Color("ffe678")
const CREAM:=Color("fff9e6")
const FLOOR:=598.0

var stages:Array
var clock:float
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

func image(key:String,x:float,y:float,w:float,h:float,deg:=0.0,alpha:=1.0)->void:
	draw_set_transform(Vector2(x,y),deg_to_rad(deg))
	draw_texture_rect(ArtLayer.texture_for(key),Rect2(-w*.5,-h*.5,w,h),false,Color(1,1,1,alpha))
	draw_set_transform(Vector2.ZERO)

func line(x:float,y:float,u:float,v:float,w:float,c:Color)->void:
	draw_line(Vector2(x,y),Vector2(u,v),c,w,true)

func dot(x:float,y:float,r:float,c:Color)->void:
	draw_circle(Vector2(x,y),r,c,true,-1,true)

func bar(x:float,y:float,w:float,h:float,c:Color)->void:
	var r:=h*.5
	line(x+r,y+r,x+w-r,y+r,h,c)
	dot(x+r,y+r,r,c)
	dot(x+w-r,y+r,r,c)

func _draw()->void:
	var trigger:=-1.0
	for i in stages.size()-1:
		var leg:Dictionary=stages[i]
		var x:=RelayLayout.surface_x(leg,clock)
		var touch:=float(events.get("stage"+str(i),-1))
		var age:=time-touch if touch>=0 else -1.0
		var y:=RelayLayout.surface_y(leg,age)
		if leg.kind=="sling":
			var turn_age:=time-float(events.get("turn",INF))
			y=RelayLayout.sling_height(leg,turn_age)
		var width:float=leg.span
		if leg.kind!="crane":image("coast/shadow",x,FLOOR,width+13,11,0,.47)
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

func beach_ball(x:float,y:float,r:float,angle:float)->void:
	var pivot:=Vector2(x,y)+Vector2(-r*.21,-r*.22).rotated(angle)
	for i in 6:
		var shape:=PackedVector2Array([pivot])
		for j in 10:shape.append(Vector2(x,y)+Vector2.from_angle(angle+TAU*(i+j/9.0)/6.0)*r)
		draw_colored_polygon(shape,[GOLD,CREAM,CORAL,CREAM,TEAL,CREAM][i])
	dot(pivot.x,pivot.y,r*.19,CREAM)
	dot(pivot.x,pivot.y,r*.105,BLUE)
	draw_arc(Vector2(x,y),r*.84,-2.62,-1.92,12,Color(1,1,1,.65),r*.075,true)

func stand(x:float,y:float,w:float)->void:
	for side in [-1,1]:
		var leg:float=x+side*w*.32
		line(leg,y,leg,FLOOR-8,11,BLUE)
		line(leg-3,y,leg-3,FLOOR-9,3,TEAL)
		bar(leg-12,FLOOR-9,24,9,INK)
	line(x-w*.32,y+4,x,y+34,8,INK)
	line(x+w*.32,y+4,x,y+34,8,INK)

func wheels(x:float,y:float,w:float,truck:bool)->void:
	var body:=FLOOR-40
	var inset:=w*.32
	for side in [-1,1]:
		image("van/wheel",x+side*inset,FLOOR-15,33,33,sin(clock*2.7)*84)
	line(x-inset-8,body+16,x+inset+8,body+16,16,INK)
	if truck:
		draw_rect(Rect2(x-inset-7,y+6,w*.56,body-y),TEAL)
		draw_rect(Rect2(x-inset-1,y+13,w*.47,body-y-20),LIGHT)
		for j in 3:
			var stripe:=x-inset+9.0+j*w*.14
			line(stripe,y+26,stripe,body-19,4,TEAL)
		bar(x-4,body-46,60,55,CORAL)
		draw_rect(Rect2(x-4,body-23,60,27),CORAL)
		bar(x+16,body-39,33,25,INK)
		dot(x+50,body-3,5,BUTTER)
	else:
		for j in 2:
			var a:=inset if j==0 else -inset
			line(x-a,body,x+a,y+13,10,BLUE if j==0 else TEAL)
		image("mech/hinge",x,(body+y+13)*.5,23,23)
	bar(x-w*.48,body,w*.96,15,GOLD)
	bar(x-w*.5,y,w,18,INK)
	bar(x-w*.5,y,w,8,TEAL)
	for j in 6:
		var u:=x+(j-2.5)*w/6.5
		dot(u,y+12,3.8,LIGHT)
		dot(u+cos(clock*14)*2,y+12+sin(clock*14)*2,1.5,INK)

func station(kind:String,x:float,y:float,w:float,age:float)->void:
	var bend:=sin(PI*clampf(age/.16,0,1))*6.0
	var left:=x-w*.5
	var top:=y+bend
	match kind:
		"roof","shade":
			var roof:=kind=="roof"
			image("pier/booth" if roof else "pier/coffee_bar",x,(FLOOR+y+12)*.5,w-14,FLOOR-y-12)
			image("pier/kiosk_roof" if roof else "pier/canopy",x,top+14,w,28)
		"board":
			image("pier/ladder",x,(FLOOR+y+10)*.5,w*.72,FLOOR-y-10)
			image("pier/board",x,top+10,w,20)
		"cart","truck":wheels(x,top,w,kind=="truck")
		"fan":
			var hub:=top+58
			image("pier/fan_stand",x,(hub+36+FLOOR)*.5,71,FLOOR-hub-36)
			image("pier/fan_fork",x,hub+18,108,76)
			image("pier/fan_guard",x,hub,94,94)
			image("mech/fan",x,hub,72,72,clock*385)
			bar(left,top,w,10,TEAL)
			for j in 4:
				var u:=fposmod(clock*1.12+j*.23,1.0)
				image("mech/fan_ribbon",x+(j%2-.5)*68+u*46,top-12-99*u,33,19,-64,.79*sin(PI*u))
		"lift","crane":
			if kind=="crane":
				for side in [-1,1]:line(x+side*35,0,x+side*49,y+12,3,INK)
			else:
				for side in [-1,1]:
					line(x+side*25,y+9,x+side*25,FLOOR-9,12,LIGHT)
					line(x+side*25,y+58,x+side*25,FLOOR-9,21,TEAL)
				bar(x-51,FLOOR-13,102,13,INK)
			image("mech/lift",x,top+13,w,26)
			for side in [-1,1]:image("mech/hinge",x+side*49,top+13,19,19)
		"keys","drum":
			stand(x,y+47,w*.85)
			if kind=="keys":
				bar(left,top,w,55,INK)
				for j in 11:
					var key:=left+6+(w-10)/11*j
					draw_rect(Rect2(key,top+6,(w-10)/11-2,30),CREAM)
					if j in [1,2,4,5,6,8,9]:
						draw_rect(Rect2(key-4,top+4,6,19),INK)
				bar(left+14,top+42,w-28,4,CORAL)
			else:
				draw_rect(Rect2(left+5,top+4,w-10,52),ROSE)
				for j in 8:
					line(left+7+(w-14)*j/8,top+6+(j%2)*44,left+7+(w-14)*(j+1)/8,top+50-(j%2)*44,4,BUTTER)
				bar(left,top,w,10,CREAM)
				bar(left,top+48,w,9,GOLD)
		"ball","cups":
			var radius:=minf(49,(FLOOR-top)*.34)
			stand(x,y+radius*1.6,w*.75)
			beach_ball(x,top+radius,radius,.16*sin(2*clock)+bend*.05)
			bar(left+5,top+radius*1.56,w-10,21,TEAL)
			bar(left+3,top+radius*1.56,w-6,9,LIGHT)
		_:
			machine(kind,x,top,w,age)

func machine(kind:String,x:float,y:float,w:float,age:float)->void:
	var left:=x-w*.5
	var fired:=smoothstep(0,.1,age)
	stand(x,y+20,w*.94)
	match kind:
		"turn","sling":
			var sign_x:=1 if kind=="sling" else -1
			var edge:=x-sign_x*w*.39
			draw_arc(Vector2(edge+sign_x*15,y-27),43,.5*PI,PI if sign_x==1 else 0.0,18,INK,26,true)
			bar(left,y,w,31,CORAL)
			for j in [-1,0,1]:
				var u:float=x+j*23+sign_x*7*fposmod(clock*2,1.0)
				line(u-sign_x*7,y+6,u+sign_x*3,y+16,5,CREAM)
				line(u-sign_x*7,y+25,u+sign_x*3,y+15,5,CREAM)
		"switch","lever","domino":
			bar(left,y+19,w,13,BLUE)
			var color:=TEAL if fired>.5 else CORAL
			if kind=="lever":
				image("mech/beam",x,y+10,w,15,12-23*fired)
				image("mech/hinge",x,y+20,26,26)
				dot(x+w*.39,y+20-20*fired,12,color)
			elif kind=="domino":
				for j in 5:
					var f:=smoothstep(.028*j,.028*j+.074,age)
					draw_set_transform(Vector2(left+10+j*w*.18,y+20),1.41*f)
					draw_rect(Rect2(-6,-25,12,25),CREAM)
					dot(0,-18,2.4,INK)
					dot(0,-7,2.4,INK)
					draw_set_transform(Vector2.ZERO)
			else:
				bar(x-w*.38,y+12*fired,w*.76,20,color)
				bar(x-w*.31,y+4+12*fired,w*.62,4,CREAM)
			dot(left+9,y+25,4,color)
			dot(x+w*.5-9,y+25,4,color)
		"belt":
			image("mech/belt",x,y+15,w,30)
			for j in 4:
				image("mech/belt_arrow",left+9+(w-18)*fposmod(clock*.53+j*.25,1.0),y+14,17,13)
		"net":
			for side in [-1,1]:line(x+side*w*.44,y,x+side*w*.44,y+27,10,INK)
			image("mech/net",x,y+10,w,25)
		"spring","vault":
			bar(left+6,y+52,w-12,12,INK)
			for side in [-1,1]:image("mech/spring",x+side*w*.21,y+34,36,45)
			bar(left,y,w,16,ROSE)
			bar(left,y,w,9,GOLD)
		_:
			image("mech/beam",x,y+12,w,24)
			for side in [-1,1]:image("mech/hinge",x+side*w*.35,y+11,16,16)

func prop(leg:Dictionary,trigger:float,age:float)->void:
	var x:float=leg.prop_x+leg.lead
	var y:float=leg.prop_y
	var kind:String=leg.obstacle
	if kind=="balloon":
		if age<0:beach_ball(x,y,29,-.21)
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
		return
	if kind=="bell":
		line(x,0,x,y-27,3,BLUE)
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
	for side in [-1,1]:line(x+side*17,0,x+side*17,y-h,2,Color(BLUE,.65))
	bar(x-30,y-h-5,60,8,TEAL if pane else ROSE)
	if age<0:
		if pane:
			draw_rect(Rect2(x-22,y-h+2,44,2*h),Color("6be2f599"))
			draw_rect(Rect2(x-22,y-h+2,44,2*h),Color("edffff"),false,3,true)
			for d in [-12,9]:line(x-17,y+14+d,x+17,y-18+d,6,CREAM)
		else:
			draw_rect(Rect2(x-27,y-h+3,54,2*h),CORAL)
			bar(x-26,y+h-5,52,6,ROSE)
			image("fx/glint",x,y,37,42)
	elif age<.77:
		var colors:=[CREAM,LIGHT,Color("79dcff")] if pane else [GOLD,CORAL,ROSE]
		for j in 14:
			var u:=x+cos(23*j)*(17+age*128)+age*68
			var v:=y+sin(j*3.4)*h-age*(33+17*(j%9))+365*age*age
			draw_set_transform(Vector2(u,v),j*7+age*(j+3))
			var tint:Color=colors[j%3]
			tint.a=1-smoothstep(.35,.76,age)
			draw_colored_polygon(PackedVector2Array([Vector2(-7,-8),Vector2(8,3),Vector2(-4,12)]),tint)
		draw_set_transform(Vector2.ZERO)
