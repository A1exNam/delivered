class_name Sweep
extends ContactSolver

func fly(b: BodyState, dt:float) -> void:
	var remain:=dt
	var iteration:=0
	while remain>1e-8 and b.support=="" and not b.lost:
		iteration+=1
		if iteration>8:
			contact_cap+=1
			b.vy=0
			break
		var s:=start+t
		var ax:=0.0
		var ay:=G*cargo.kg
		var soon:=remain
		var action:=""
		var fixture:Array=[]
		if b.kind=="BA":
			if t>=.32-EPS:ay-=55*b.units
			elif t+soon>.32:soon=.32-t
		var rad:=b.ry()
		var floor_y:=612.0
		var floor_kind:="ground"
		var base_v:=0.0
		var gate:=spec.gate_x(s)
		var gv:=LevelSpec.speed(spec.bus,s)
		if b.room<0:
			if not b.protected and b.x<=gate+EPS and b.x+(b.vx-gv)*remain>=gate-EPS and b.vx>gv+EPS:
				soon=clampf((gate-b.x)/(b.vx-gv),0,remain)
				action="portal"
			if b.kind in ["bottom","middle","bundle","SO"] and b.vy>0:
				for k in range(1,spec.rooms.size()):
					var room:Array=spec.rooms[k]
					if room[5]>=0 or b.x<gate+room[5] or b.x>gate+room[6]:continue
					var gap:float=room[4]-b.y-rad
					if gap>=-EPS and gap<b.vy*soon+.5*ay*soon*soon:
						soon=Ballistics.crossing(gap,b.vy,ay)
						action="balcony"
						fixture=[k]
						break
			if b.x>500 and not b.protected:
				for f in spec.fixtures:
					var kind:String=f[0]
					var width:float=f[3]
					var px:float=f[1]
					var py:float=f[2]
					var frac:=INF
					if kind=="sign" and b.kind=="door" and b.x>=px and b.x<=px+width and b.y+rad>=py and not b.touched.has("sign"+str(f[1])):
						emit("sign",b)
						b.touched["sign"+str(f[1])]=true
					if b.vx<=0:continue
					if kind=="fan":
						if b.y>py and b.y<py+f[6]:
							if b.x>=px-EPS and b.x<px+width-EPS:
								ax+=f[4]
								ay+=f[5]
								frac=Ballistics.crossing(px+width-b.x,b.vx,ax)
							elif b.x<px-EPS:frac=(px-b.x)/b.vx
						if frac>EPS and frac<soon:
							action="field"
							soon=frac
						continue
					if b.touched.has(kind+str(f[1])):continue
					if kind=="sign" and b.kind!="door":continue
					if kind in ["arm","bus","needles","needle2"]:px=Mechanisms.pos(f,s).x
					if kind in ["pad","awning","lift","net","bus"]:
						if absf(b.x-px)>width*.5+10:continue
						var slope:=0.0
						var dy:=0.0
						if kind in ["pad","awning"]:
							slope=tan(deg_to_rad(f[4]))
							py+=(b.x-px)*slope
							dy=b.vx*slope
						elif kind=="lift":
							py=Mechanisms.pos(f,s).y
							dy=Mechanisms.speed(f,s)
						var gap:=py-b.y-rad
						if gap < -EPS: continue
						frac=Ballistics.crossing(gap,b.vy-dy,ay-ax*slope)
						if absf(b.x+b.vx*frac-px)>width*.5:continue
					elif kind in ["arm","needles","needle2"]:
						if kind=="needle2":px+=42
						if kind=="needles":px-=42
						if absf(b.x-px)>width*.5:continue
						if b.y-rad<py and b.y+rad>py-23:frac=0.0
					elif kind=="sign":
						if b.x>=px and b.x<=px+width and b.y+rad>=py:frac=0
					else:
						if b.x>px+EPS or b.x+b.vx*remain<px-EPS:continue
						frac=maxf(0,(px-b.x)/b.vx)
						var at:=Ballistics.position(b.y,b.vy,ay,frac)
						if at-rad>py+6 or at+rad<py-5:continue
						if kind=="split" and at+rad-py<8:continue
						if kind=="split" and b.units!=3:continue
						if kind=="split2" and b.units!=2:continue
					if frac>=0.0 and frac<=soon:
						action="fixture"
						soon=frac
						fixture=f
		else:
			var r:Array=spec.rooms[b.room]
			base_v=gv
			floor_y=r[4]
			floor_kind=r[3]
			if b.room==0 and not spec.tray.is_empty():
				if absf(b.x-spec.target(s))<=77 and b.y+rad<floor_y+9:
					floor_kind="tray"
					base_v+=LevelSpec.speed(spec.tray,s)
				else:floor_y+=32
			if b.x<gate+r[5]-EPS and b.vx>gv:
				var fx:float=(gate+r[5]-b.x)/(b.vx-gv)
				if fx<soon:
					soon=fx
					action="edge"
				floor_y=612.0
				floor_kind="ground"
			if b.vx<gv and b.x-gate<(gv-b.vx)*soon:
				action="exit"
				soon=maxf(0,(gate-b.x)/(b.vx-gv))
			elif b.vx>gv:
				var gap:=gate+spec.backstop-b.rx()-b.x
				if gap<(b.vx-gv)*soon:
					action="back"
					soon=maxf(0,gap/(b.vx-gv))
			if b.vy<0:
				var top:float=r[1]-r[2]*.5
				if b.y-rad+b.vy*soon<top:
					action="ceiling"
					soon=maxf(0,(top+rad-b.y)/b.vy)
		var time_floor:=Ballistics.crossing(floor_y-b.y-rad,b.vy,ay)
		if b.vy>=0 and time_floor<=soon and time_floor>=0:
			action="floor"
			soon=time_floor
		b.x=Ballistics.position(b.x,b.vx,ax,soon)
		b.y=Ballistics.position(b.y,b.vy,ay,soon)
		b.vx+=ax*soon
		b.vy+=ay*soon
		b.angle+=b.spin*soon
		remain-=soon
		t+=soon
		match action:
			"fixture": fixture_event(b,fixture)
			"portal":portal(b)
			"balcony":
				b.room=fixture[0]
				var room:Array=spec.rooms[b.room]
				stop_on(b,room[3],room[4],0)
			"floor":stop_on(b,floor_kind,floor_y,base_v)
			"back":rim(b,"back")
			"ceiling":
				impact(b,"ceiling",-b.vy*.75)
				b.vy=absf(b.vy)*.38
			"exit":
				b.room=-1
				emit("exit",b)
			"edge":b.x+=EPS*2
	if remain>EPS and b.support!="":slide(b,remain)
	if b.x < -b.w or b.x>1400+spec.pier_extension()+b.w or b.y>760+b.h:
		b.lost=true
		emit("lost",b)
