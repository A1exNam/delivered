class_name RelayView
extends "res://world/travel_rides.gd"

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
	var used:={}
	var props:=[]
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
		route_station(leg.kind,x,y,width,age,used.has(leg.kind))
		used[leg.kind]=true
		if leg.obstacle!="":
			props.append([leg,trigger,float(events.get("prop"+str(i),-1))])
		if leg.kind in ["switch","lever","domino"]:trigger=age
	# Hanging targets and their cords are in front of every station.
	# Capture the gate driver when visiting the leg, before later switches.
	for entry in props:
		var kind:String=entry[0].obstacle
		var hit:float=entry[2]
		prop(entry[0],entry[1],time-hit if hit>=0 else -1.0,used.has(kind))
		used[kind]=true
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
		if p[0]=="beach_ball" and not p[13]:pendant(p[1],p[2],deg_to_rad(p[5]))

func impact(at:Vector2,age:float,passive:bool)->void:
	var u:=clampf(age/.24,0,1)
	var reach:=(55.0 if passive else 78.0)*u*(2-u)
	var tint:=self.gleam if passive else (self.edge if self.district>0 else BUTTER)
	for side in [-1,1]:
		for i in 3:
			var ray:=Vector2(side,0).rotated(-side*(.21+i*.44))
			var tip:=at+ray*(17+reach*(1-.12*i))
			var tail:=tip-ray*(15+6*i)*(1-u)
			var color:=Color(CREAM if i==1 else tint,1-u*u)
			draw_line(tail,tip,color,4.5-2*u,true)
			dot(tip.x,tip.y,2.4*(1-u),color)

func pendant(x:float,y:float,angle:float)->void:
	if self.district>0:part("pendant",x,y,58,58,angle,.5,.5)
	else:beach_ball(x,y,29,angle)

func prop(leg:Dictionary,trigger:float,age:float,repeated:bool)->void:
	var x:float=leg.prop_x+leg.lead
	var y:float=leg.prop_y
	var kind:String=leg.obstacle
	var rope:=self.outline if self.district>0 else BLUE
	if kind=="balloon":
		# The clip lets go. From here the ball is a separate physics body.
		var cord:=y-31-(y+5)*smoothstep(0,.35,age)
		if cord>0:
			line(x,CEILING,x,cord,3,rope)
			dot(x,cord,6,self.edge if self.district>0 else BUTTER)
		if age<0:pendant(x,y,-.21)
		return
	if kind=="pinwheel":
		line(x,y,x,FLOOR,8,self.shade if self.district>0 else Color("ea8250"))
		if self.district>0:footing(x,63)
		else:
			bar(x-13,FLOOR-16,26,10,TEAL)
			bar(x-21,FLOOR-9,42,9,INK)
		var turn:=clock*1.3
		if age>=0:turn+=signf(leg.gain)*17*(1-exp(-age*3.1))
		if self.district>0:part("pinwheel",x,y,84,84,turn,.5,.5)
		else:pivot_tile(Tile.PINWHEEL,Vector2(x,y),Vector2(80,80),68,turn)
		if age>=0 and age<.53:
			var t:=age/.53
			for j in 9:
				var ray:=Vector2.from_angle(j*TAU/9+signf(leg.gain)*t*.8)
				var p:=Vector2(x,y)+ray*(36+t*(54+j%3*16))
				p.y+=72*t*t
				var tail:=p+ray.rotated(j*1.41+t*6)*(11-7*t)
				var color:Color=[self.edge,self.gleam,self.accent][j%3] if self.district>0 else [BUTTER,LIGHT,CORAL][j%3]
				draw_line(p,tail,Color(color,1-t*t),5,true)
		return
	if kind=="gate":
		var open:=smoothstep(0,RelayLayout.GATE_OPEN_TIME,trigger)
		var lower:=y+56-157*open
		if lower<0:return
		for side in [-1,1]:
			var u:float=x+side*13
			if lower>103:line(u,CEILING,u,lower-103,4,rope)
		if self.district>0:
			part("gate",x,lower-112,52,112)
			signal_lamp(x,lower-59,open>.9)
			return
		draw_rect(Rect2(x-20,lower-104,40,100),INK)
		bar(x-24,lower-109,48,10,BLUE)
		for v in [lower-88,lower-24]:
			line(x-20,v+6,x+20,v-6,11,GOLD)
		bar(x-24,lower-9,48,11,TEAL if open>.9 else CORAL)
		signal_lamp(x,lower-56,open>.9)
		return
	if kind=="bell":
		music(x,y,age)
		# The outward bell hangs over the folded sling. Reel it in before
		# the fork rises into the return arc.
		if leg.kind=="turn":
			y=lerpf(y,-42,smoothstep(.24,.70,age))
			if y<=-40:return
		if y>25:line(x,CEILING,x,y-25,3,rope)
		var swing:=0.0 if age<0 else sin(26*age)*1.12*exp(-3.4*age)
		if self.district>0:part("clapper" if repeated else "bell",x,y-25,70,70,swing,.5,.135)
		else:pivot_tile(Tile.BELL,Vector2(x,y-25),Vector2(80,22),68,swing)
		return
	var pane:=kind=="glass"
	var h:=61 if pane else 43
	var hanger:=y-h-(y+6)*smoothstep(.05,.46,age)
	if hanger>0:
		for side in [-1,1]:line(x+side*17,CEILING,x+side*17,hanger,3,Color(rope,.8))
	if age<0:
		if self.district>0:
			var width:=56.0 if pane else 94.0
			var picture:=("prism" if pane else "kite") if repeated else kind
			part(picture,x,y,width,124 if pane else 94,0,.5,.5)
		elif pane:
			draw_rect(Rect2(x-22,y-h+2,44,2*h),Color("4fc8ed99"))
			draw_colored_polygon(PackedVector2Array([Vector2(x-21,y-6),Vector2(x+21,y-48),
				Vector2(x+21,y-23),Vector2(x-21,y+19)]),Color("e4ffffc9"))
			line(x-20,y+31,x+20,y-9,5,Color("edffff"))
			line(x-22,y+h,x+22,y+h,5,TEAL)
		else:
			tile(Tile.TARGET,x,y-h-4,97)
	elif age<.77:
		var colors:=[CREAM,LIGHT,Color("79dcff")] if pane else [GOLD,CORAL,ROSE]
		if self.district>0:colors=[CREAM,self.foam,Color("79dcff")] if pane else [self.edge,self.enamel,self.gleam]
		for j in 14:
			var u:=x+cos(23*j)*(17+age*128)+age*68*signf(leg.gain)
			var v:=y+sin(j*3.4)*h-age*(33+17*(j%9))+365*age*age
			draw_set_transform(Vector2(u,v),j*7+age*(j+3))
			var tint:Color=colors[j%3]
			tint.a=1-smoothstep(.35,.76,age)
			draw_colored_polygon(PackedVector2Array([Vector2(-7,-8),Vector2(8,3),Vector2(-4,12)]),tint)
		draw_set_transform(Vector2.ZERO)
	if hanger>0:
		bar(x-29,hanger-5,58,10,self.enamel if self.district>0 else (TEAL if pane else CORAL))
