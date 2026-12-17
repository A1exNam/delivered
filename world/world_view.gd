class_name WorldView
extends ArtLayer

const THEMES=["suburbs","downtown","hills","construction","chaos"]
const PEOPLE=["bride","barista","chef","mover","waiter","guest","conductor","worker","passenger","bride"]
var reduced:=false
var skins:=[]
var decor:={}
var age:=0.0
var facts:={}
var state:={}
var time:=0.0
var physical:=0.0
var s:LevelSpec
var gate:=0.0
var run_tick:=0.0
var elapsed:=-1.0

func paint(spec:LevelSpec,tick:float,flight:float,poses:Array,data:Dictionary,clock:float,ghost:=[],guide:=[],tail:=[]) -> void:
	begin()
	s=spec
	run_tick=tick
	elapsed=flight
	physical=tick/60.0+maxf(0,flight)
	gate=s.gate_x(physical)
	state=data
	facts=state.get("facts",{})
	time=clock
	backdrop()
	building()
	for f in s.fixtures:fixture(f)
	for index in s.rooms.size():room(index)
	if not ghost.is_empty() and elapsed<.45:
		var opacity:=clampf(1-elapsed/.45,0,1)*.43
		for i in range(0,ghost.size(),3):
			var g:Array=ghost[i]
			pic("fx/trail_dot",g[0],g[1],6,6,0,opacity)
		pic("ui/arrow_right",ghost[0][0]+19,633,26,26,-90,opacity)
	if elapsed<0:
		for interval in guide:
			var start:=Ballistics.wheel(interval[0])
			var finish:=Ballistics.wheel(interval[1])
			for x in range(roundi(start),roundi(finish),12):
				if interval.size()<3:pic("world/lane_mark",x,626,5,21,24,0.82)
			for x in [start,finish]:pic("world/lane_mark",x,626,5,26,0,1.0)
	var center:=Ballistics.van(tick)
	if elapsed>=0 and not facts.has("no_brake"):center+=26*(1-exp(-elapsed*13))
	van(center,time,elapsed if not facts.has("no_brake") else -1,elapsed<0 and tick>0,skins,reduced)
	if elapsed<0 or poses.is_empty():
		var c:=s.cargo
		cargo_pose([c.id,center+55,450-c.h*.5,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false],clock)
	else:
		for k in range(maxi(0,tail.size()-11),tail.size(),2):
			var sample:Array=tail[k]
			pic("fx/trail_dot",sample[0],sample[1],9,9,0,clampf(1-(tail.size()-k)*.08,.1,.76))
		for k in range(poses.size()-1,-1,-1):
			var p:Array=poses[k]
			if p[13]:continue
			cargo_pose(p,clock,k==0)
			if p[2]<0 and k==0:pic("ui/arrow_right",p[1],36,36,36,-90)
	for k in s.rooms.size():
		var r:Array=s.rooms[k]
		var y:float=r[1]+r[2]*.5
		pic("room/sill",gate+127,y+6,272,18)
		if k==0 and not s.shutter.is_empty():
			var edges:=s.edges(physical)
			var top:float=r[1]-r[2]*.5
			var h:=edges.x-top if s.shutter[3] else y-edges.y
			pic("mech/gate",gate+6,top+h*.5 if s.shutter[3] else y-h*.5,19,maxf(h,1))
		if poses.size()>0 and poses[0][6]==k and poses[0][1]-poses[0][3]*.5>=gate:
			pic("room/jamb_left",gate-4,r[1],10,r[2])
	finish_effects()
	end()

func backdrop()->void:
	var path:String="districts/"+THEMES[s.district]+"/"
	pic("world/sky",640,360,1280,720)
	pic("world/cloud_a",356+10*sin(time*.18),142,211,74)
	pic("world/cloud_b",758,93,144,61)
	pic(path+"skyline",585,466,1290,275)
	pic(path+"landmark",691+12*(s.order%7),478,162,183)
	for x in [40,314,806]:pic("world/tree",x,518,108,172)
	for j in 10:pic("world/bush_a" if j%2==0 else "world/bush_b",46+j*138,565+(j%3)*7,186,82)
	pic(path+"ground_prop",480+16*(s.order%8),557,79,79)
	pic("world/curb",640,601,1280,24)
	pic("world/road",640,666,1280,108)
	for j in 5:pic("world/lane_mark",63+289*j,689,117,6)

func building()->void:
	var path:String="districts/"+THEMES[s.district]+"/"
	var top:float=s.rooms.map(func(r):return r[1]-r[2]*.5).min()
	var roof:=maxf(41,top-66)
	if s.bus.is_empty():
		pic(path+"facade",gate+128,(roof+600)*.5,340,600-roof)
		pic(path+"roof",gate+128,roof-8,367,62)
		if s.district==0:
			for j in range(8):
				pic("ui/core_heart",gate+30+27*j,roof+40+7*sin(j*.95),14,14,j*7-20,.33)
	else:
		pic("mech/bus_body",gate+113,(roof+580)*.5,306,580-roof)
		for a in [25,200]:pic("mech/bus_wheel",gate+a,579,67,67,rad_to_deg(gate/34))

func people(who:String,x:float,y:float,extent:float,expression:String)->void:
	var file:="people/"+who+"/"
	var lean:=0.0 if reduced else 2.5*sin(2*time+x)
	pic(file+"body",x,y+extent*.54,extent,extent*.62)
	pic(file+expression,x+lean,y,extent,extent,-3+lean)
	if not state.get("reply","").is_empty() and (who=="neighbor" or s.rooms.size()==1):
		pic("people/arm_phone",x-40,y+21,39,39,-10)
		pic("room/phone",x-55,y+6,23,32,-14)

func room(k:int) -> void:
	var r:Array=s.rooms[k]
	var cy:float=r[1]
	var h:float=r[2]
	var top:=cy-h*.5
	var bottom:=top+h
	var floor_y:float=r[4]
	var venue:String=r[3]
	var open_room:bool=(s.open and k==0) or venue in ["plate2","plate3","balcony","umbrella","canopy","bench"]
	var x:=gate+127
	var aim:float=s.target(physical) if k==0 else gate+(r[5]+r[6])*.5
	if venue=="plate2":aim=gate-37
	if venue=="plate3":aim=gate-94
	var response:=state.get("stars",0) as int
	var expr:="calm"
	if elapsed>.45:expr="surprise"
	if not state.get("hash","").is_empty():expr="joy" if (k==0 and response>0) or (k!=0 and state.room==k) else "surprise"
	pic("room/interior",x,cy,254,h)
	if not open_room:
		for i in [0,1]:
			var sign_x:=1 if i==0 else -1
			pic("room/curtain_"+("left" if i==0 else "right"),x-sign_x*100,cy,55,h)
			pic("room/shutter_"+("left" if i==0 else "right"),x-sign_x*147,cy,34,h-4)
	else:
		pic("room/rail",x,cy+35,254,9)
	pic("room/window_top",x,top-5,267,13)
	if venue=="tank":
		pic("room/stand",x,538,180,51)
		var xx:=gate+119
		pic("room/fish_tank",xx,floor_y+28,158,87)
		var fish_x:=xx+14*sin(time*1.7)
		pic("room/fish",fish_x,floor_y+30,49,32)
		if facts.has("tank") and elapsed>=facts.tank:pic("room/fish_cream",fish_x-4,floor_y+13,32,20)
		if facts.has("tank"):people("neighbor",gate+215,cy-7,59,expr)
	else:
		var human_size:=minf(72,h*.42)
		var face_y:=floor_y-human_size*.72
		if k==0 and s.cargo.id=="CA" or (s.id=="02" and k==1):
			people("groom",gate+212,face_y-3,human_size,expr)
			people("bride",gate+158,face_y+5,human_size,expr)
		else:
			var who:String=PEOPLE[s.route] if k==0 and s.order<=50 else "neighbor"
			people(who,gate+205,face_y,human_size,expr)
		if k==0 and s.cargo.id=="AQ":
			pic("room/bowl",gate+181,floor_y-22,74,45)
			var fish_x:=gate+181
			if response==3:fish_x=state.parts[0][1]
			pic("room/fish",fish_x,floor_y-23,35,23)
			if s.id=="19":pic("room/lamp",s.tx,floor_y-32,40,64)
		var is_moving:bool=k==0 and not s.tray.is_empty()
		var base_y:=floor_y+(32 if is_moving else 0)
		var width:float=r[6]-r[5]
		var middle:float=gate+r[5]+width*.5
		if venue=="umbrella":pic("room/umbrella",middle,floor_y+29,width,64)
		elif venue in ["water","net","nest"]:
			pic("mech/"+venue,middle,base_y+11,width,32)
		else:
			pic("room/table",middle,base_y+14,width,31)
		if is_moving:
			pic("mech/cart",aim,floor_y+13,153,23)
			for dx in [-52,52]:pic("van/wheel",aim+dx,floor_y+25,14,14)
		if k==0 and s.belt>0:
			pic("mech/belt",middle,base_y+7,width,17)
			for j in 5:pic("mech/belt_arrow",gate+22+fmod(j*37+physical*s.belt,180),base_y+7,17,14)
		if k==0 or venue in ["plate2","plate3"]:
			pic("room/dish" if venue!="water" else "mech/ring",aim,floor_y,115,16)
			for side in [-1,1]:pic("world/lane_mark",aim+side*s.tolerance,floor_y-5,4,15,0,1,1.32)
		if k==0 and s.id in ["07","49","R02"]:pic("room/dish",gate+202,base_y-1,59,12)
	if k==0:
		var label_x:=gate+61
		var label_y:=maxf(36,top-30)
		pic("room/address_plate",label_x,label_y,123,49)
		heart(label_x-32,label_y,34)
		words(s.goal,label_x+19,label_y-1,66,33,true)
		if decor.get(s.reply,false) or decor.get(s.id,false):
			pic("ui/stamp_1",gate+215,label_y,41,41)
	else:
		pic("room/address_plate",gate+34,top+22,58,31)
		words(r[0],gate+34,top+21,57,20,true)

func fixture(f:Array)->void:
	var kind:String=f[0]
	var pos:=Mechanisms.pos(f,physical)
	var x:=pos.x
	var y:=pos.y
	var w:float=f[3]
	match kind:
		"awning","pad":
			var dt:float=elapsed-facts.get(kind,-2)
			var deflect:=0.0 if reduced else clampf(1-absf(dt-.085)*11.5,0,1)*11
			pic("mech/"+kind,x,y+12+deflect,w,24,f[4])
			if f[6]>0:pic("mech/spring",x,y+35,39,28)
		"arm","bus","lift":
			if kind!="bus":
				pic("mech/cable",x,y*.5,4,y)
				pic("mech/hinge",x,y,29,29)
			pic("mech/"+("lift" if kind=="lift" else "beam"),x,y+(10 if kind=="lift" else -11),w,22)
			if kind=="lift":
				pic("mech/belt_arrow",x+w*.37,y+9,26,15)
				pic("mech/hinge",gate-10,s.floor_y,17,17)
		"fan":
			pic("mech/fan",x+w/2,y+f[6],60,60,physical*250)
			for j in 3:
				var sy:float=y+f[6]*fmod(physical*.75+j*.333,1.0)
				for sx in [x,x+w]:
					pic("mech/fan_ribbon",sx,sy,36,24,rad_to_deg(atan2(f[5],f[4])),.61)
		"pin","needles","needle2":
			if kind!="pin":
				x+=42 if kind=="needle2" else -42
				pic("mech/cable",x,(y+108)/2,3,y-108)
			pic("mech/pin",x,y-8,26,24)
		"sign":pic("room/bench",x+w/2,y+15,w,28)
		"antenna":pic("room/antenna",x+w/2,y,w,74)
		"net":pic("mech/net",x,y+11,w,24)
		"canopy":pic("mech/awning",x+w/2,y+10,w,19)
		_:pic("mech/lip",x+w/2,y,w,12)

func finish_effects()->void:
	if reduced:return
	for ev in state.get("events",[]):
		var dt:float=elapsed-ev[0]
		if dt<0 or dt>.38:continue
		if ev[1].begins_with("note"):
			pic("fx/note",ev[2],ev[3]-55-86*dt,40,40,9,1-dt*2)
		if ev[4]<75 and ev[1] not in ["pop","detach","hatch"]:continue
		var key:="fx/crumb" if s.cargo.id=="CA" else "fx/impact_ray"
		if ev[1]=="water":key="fx/splash"
		for j in 5:
			var a:float=j*.85+1
			pic(key,ev[2]+sin(a)*(34+dt*152),ev[3]+cos(a)*44-dt*136+302*dt*dt,14,14,dt*230,1-dt*2.6)
