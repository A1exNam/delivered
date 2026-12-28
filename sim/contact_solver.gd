class_name ContactSolver
extends CargoRules

const SAUCER_X:=195.0
const SAUCER_RADIUS:=25.0
const EPS := Ballistics.EPS
const G := Ballistics.G
const H := Ballistics.H

func stop_on(b: BodyState, surface: String, y: float, base_speed: float, surface_y_speed:=0.0) -> void:
	var cfg: Array = Mechanisms.MATERIALS[surface]
	var rel:=maxf(0,b.vy-surface_y_speed)
	if b.kind=="cup" and b.room==0:
		var local:=b.x-spec.gate_x(start+t)
		var catchable:=absf(local-SAUCER_X)<=SAUCER_RADIUS if spec.order==7 else local>=166 and local<=244
		if catchable:
			surface="saucer"
			cfg=Mechanisms.MATERIALS.saucer
			emit("save",b)
		elif not spec.letter and (spec.order==7 or facts.has("rail") or not spec.tray.is_empty()):
			emit("spill",b)
			b.lost=true
			return
	var torque:=minf(absf(b.angle)*.003,.25)
	var j: float=rel*cfg[3]*(1+torque)
	if spec.letter and surface in ["cloth","tray"]: j*=.62
	if surface=="lift":j*=.65
	impact(b,surface,j)
	var rebound:float=cfg[0]
	if b.kind=="AQ" and surface not in ["lift","ground"] and j>=190 and not facts.has("spring"):
		rebound=.22
		emit("spring",b)
	if b.kind=="DU" and rebound>0:rebound=minf(.84,rebound+.18)
	b.vx=(b.vx-base_speed)*cfg[1]+base_speed
	b.y=y-b.ry()
	if rebound*rel>=24 and surface!="ground":
		b.vy=surface_y_speed-rebound*rel
		b.spin*=.3
		return
	b.vy=surface_y_speed
	b.support=surface
	b.quiet=0
	b.spin=0
	b.surface_v=base_speed
	b.caught_at=t
	if surface=="lift":
		b.on_lift=t
		b.lift_y=y
	if b==core:settled=true

func slide(b: BodyState, dt:float) -> void:
	var s:=start+t
	var cfg:Array=Mechanisms.MATERIALS.get(b.support,Mechanisms.MATERIALS.cloth)
	var sx:=0.0
	var left:=-300.0
	var right:=1450.0+spec.pier_extension()
	var sy:=b.y+b.ry()
	if b.support=="bridge":
		b.x+=b.vx*dt
		b.y=spec.floor_y-b.ry()
		if b.x>=spec.x and b.room<0:portal(b)
		if b.x>=spec.x+12:
			b.support=""
			b.vy=1
		return
	if b.room>=0 and b.support!="ground":
		var r:Array=spec.rooms[b.room]
		var gate:=spec.gate_x(s+dt)
		sx=LevelSpec.speed(spec.bus,s+dt)
		left=gate+r[5]
		right=gate+r[6]
		sy=r[4]
		if b.support=="tray":
			sx+=LevelSpec.speed(spec.tray,s+dt)
			left=spec.target(s+dt)-77
			right=left+154
		elif b.room==0 and not spec.tray.is_empty():
			sy+=32
		if b.support=="saucer":
			left=gate+154
			right=gate+249
	elif b.support=="lift":
		for f in spec.fixtures:
			if f[0]!="lift":continue
			sy=Mechanisms.pos(f,s+dt).y
			left=f[1]-f[3]*.5
			right=f[1]+f[3]*.5
			if t-b.on_lift>.25 and absf(sy-b.lift_y)>=45: lift_ride=true
			if absf(sy-spec.floor_y)<=8 and Mechanisms.speed(f,s+dt)<0 and b.quiet>=12 and right>=spec.x-12:
				b.vx=363
				b.vy=0
				b.support="bridge"
				b.resting=false
				b.quiet=0
				b.protected=true
				emit("dock",b)
				return
			if t-b.on_lift>2.42:
				b.lost=true
				emit("stranded",b)
				return
	var v:=b.vx-b.surface_v
	var end:=move_toward(v,0,cfg[2]*dt)
	var dx:float=(end+v)*.5*minf(dt,absf(v)/cfg[2])
	if b.room==0 and spec.belt>0 and b==core and b.support!="tray":
		var gap:=spec.target(s+dt)-b.x
		if gap>EPS:
			dx=clampf(maxf(dx,dt*spec.belt),0,gap)
			if dx<gap:b.quiet=0
	b.x+=dx+sx*dt
	b.surface_v=sx
	b.vx=end+sx
	if b.room>=0 and b.support!="ground":
		var back:=spec.gate_x(s+dt)+spec.backstop-b.rx()
		if b.x>back and end>0:
			impact(b,"back",end,true)
			b.x=back
			b.vx=sx-end*.21
	if b.x<left-.1 or b.x>right+.1:
		if b.room>=0 and b.support!="tray":
			b.room=-1
			b.vx=minf(-40,b.vx)
			emit("exit",b)
		b.support=""
		b.resting=false
		b.quiet=0
		b.vy=0
		return
	var target_angle:=roundf(b.angle/180)*180
	if b.kind=="EG" and b.stage==1:target_angle=0
	b.angle=move_toward(b.angle,target_angle,dt*145)
	b.y=sy-b.ry()
	if absf(end)<10 and absf(b.angle-target_angle)<.01:b.quiet+=1
	else:b.quiet=0
	if b.quiet>=24 and b.support!="lift" and not (b.kind=="PO" and b.stage<4):
		b.resting=true

func bounce(b: BodyState, f:Array) -> void:
	var a:=deg_to_rad(f[4])
	var nx:=sin(a)
	var ny:=-cos(a)
	var speed:=-(b.vx*nx+b.vy*ny)
	if speed<=0:return
	var impulse:=clampf(speed*f[5]+f[6],0,630)
	var tangent:float=(b.vx*cos(a)+b.vy*sin(a))*.93
	b.vx=clampf(tangent*cos(a)+nx*impulse,-950,950)
	b.vy=tangent*sin(a)+ny*impulse
	b.spin+=clampf(nx*speed*.2,-20,20)
	impact(b,f[0],speed*.65)

func rim(b:BodyState,kind:String) -> void:
	var relative:=LevelSpec.speed(spec.bus,start+t) if kind in ["wall","back"] else 0.0
	var j:=absf(b.vx-relative)
	impact(b,kind,j,true)
	b.vx=relative-maxf(j*.21,24)
	b.vy*=.61
	b.spin=clampf(b.spin+signf(b.vy)*j*.17,-220,220)
	b.protected=false

func portal(b:BodyState) -> void:
	var s:=start+t
	var speed:=LevelSpec.speed(spec.bus,s)
	for k in spec.rooms.size():
		var e:=spec.edges(s,k)
		var radius:=b.ry()
		if b.kind=="TV" and k==0 and not spec.shutter.is_empty() and b.y+radius<=e.y and b.y-radius<e.x and b.y-radius>e.x-23:
			impact(b,"gate",absf(b.vx)*.63,true)
			b.vy+=62
			b.spin+=23
			b.y=e.x+radius
		if not Ballistics.fits(b.y,radius,e):
			if b.kind=="CA" and b.units>1 and b.y-radius>=e.x and b.y-radius+30<=e.y and b.y+radius>e.y and b.y<e.y+12:
				split_cake(b,absf(b.vx),false)
				emit("sill",b)
			if not Ballistics.fits(b.y,b.ry(),e) and not (b.protected and k==0 and facts.has("dock")):continue
		b.room=k
		b.protected=false
		b.vx=speed+(b.vx-speed)*(spec.slide if k==0 else .64)
		emit("entry"+str(k),b)
		if k==0 and speed>0: emit("away",b)
		return
	rim(b,"wall")

func fixture_event(b: BodyState, f:Array) -> void:
	var kind:String=f[0]
	b.touched[kind+str(f[1])]=true
	match kind:
		"awning","pad":bounce(b,f)
		"lift":
			stop_on(b,"lift",Mechanisms.pos(f,start+t).y,0,Mechanisms.speed(f,start+t))
		"net","bus":stop_on(b,"net",f[2],0)
		"split","split2":
			if b.units>1:
				emit(kind,b)
				split_cake(b,b.vx,true)
		"rail":
			emit(kind,b)
			release_cup(b,b.vx*.48)
			b.vy-=150
			b.vx*=.91
		"slice":
			emit(kind,b)
			spawn(b,"bundle",-31,-b.h*.4,110,21,25,-20)
			b.h-=21
			b.y+=10.5
			b.units-=1
			b.vy-=205
			b.vx*=.93
		"flip":
			emit(kind,b)
			b.spin=550
			b.vy=-149
			b.vx*=.79
		"hinge":
			emit(kind,b)
			b.joint=95
			detach_door(b)
			b.vy+=58
		"edge":
			impact(b,kind,b.vx,true)
			b.vy=-78
		"needles","needle2","pin":
			emit(kind,b)
			if b.kind=="BA":pop(b)
			if b.kind=="PO" and b.stage>0 and b.stage<4:b.damage=1
		"sign","antenna","canopy":
			emit(kind,b)
			b.vx*=.88
		"lip":
			if b.kind=="CA":split_cake(b,absf(b.vx),false)
			elif b.kind in ["SO","DU"]:impact(b,"lip",absf(b.vx)*.9,true)
			emit("lip",b)
		"arm":
			impact(b,kind,absf(b.vy)*.55)
			b.vy=absf(b.vy)*.48+30
			b.vx+=Mechanisms.speed(f,start+t)*.17
			b.spin*=.6
