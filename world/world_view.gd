class_name WorldView
extends ArtLayer

const THEMES=["suburbs","downtown","hills","construction","chaos"]
const PEOPLE=["bride","barista","chef","mover","waiter","guest","conductor","worker","passenger","bride"]
const ADDRESS_FONT:=33
const WINDOW_LEFT:=-62.0
const WINDOW_WIDTH:=334.0
const WINDOW_CENTER:=WINDOW_LEFT+WINDOW_WIDTH*.5
const ROOF_CLEARANCE:=34.0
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
var photo_crop:=Rect2()
var photo_goal:=""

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
	for index in s.rooms.size():room(index)
	for f in s.fixtures:fixture(f)
	for k in s.rooms.size():address(k)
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
	van(center,time,elapsed if not facts.has("no_brake") else -1.0,elapsed<0 and tick>0,skins,reduced)
	if elapsed<0 or poses.is_empty():
		var c:=s.cargo
		cargo_pose([c.id,center+55,450-c.h*.5,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false],clock)
	else:
		for k in range(maxi(0,tail.size()-11),tail.size(),2):
			var sample:Array=tail[k]
			pic("fx/trail_dot",sample[0],sample[1],9,9,0,clampf(1-(tail.size()-k)*.08,.1,.76))
		for k in range(poses.size()-1,-1,-1):
			var p:Array=poses[k]
			if p[13] or p[0]=="cup":continue
			if p[0]=="DU" and p[7]=="water" and not reduced:
				var water_pose:Array=p.duplicate()
				var seconds:float=elapsed-facts.get("water",elapsed)
				water_pose[2]+=6*sin(seconds*19)*exp(-seconds*3.4)
				cargo_pose(water_pose,clock,k==0)
				pic("mech/ripple",p[1],p[2]+38,134,14,0,.68)
			else:cargo_pose(p,clock,k==0)
			if p[0]=="AQ" and p[14] and absf(p[5])>150 and s.order==19:
				pic("room/lamp",s.tx,s.floor_y-26,33,53)
			if p[0]=="AQ" and s.order in [19,20,51] and state.get("stars",0)==3:
				pic("room/fish",p[1]+24,p[2]-5,42,28)
			if p[0]=="TV" and p[14] and p[9]>0:
				pic("cargo/tv/screen_on",p[1]-26,p[2]-6,39,28,0,.8)
			if p[2]<0 and k==0:pic("ui/arrow_right",p[1],36,36,36,-90)
		# A detached cup is in front of the tray, including at the saucer.
		for p in poses:
			if p[0]!="cup" or p[13]:continue
			pic("ui/heart_plate",p[1],p[2],36,36,0,.91)
			cargo_pose(p,clock,false)
			if p[7]=="saucer":
				pic("room/dish",p[1],p[2]+13,46,9)
				pic("fx/glint",p[1]-16,p[2]-18,17,17)
	for k in s.rooms.size():
		var r:Array=s.rooms[k]
		var y:float=r[1]+r[2]*.5
		pic("room/sill",gate+WINDOW_CENTER,y+5,WINDOW_WIDTH+24,16)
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
	var eaves:=top-ROOF_CLEARANCE
	var roof:=eaves-8
	var left:=gate+sign_offset(s)-120
	var right:=gate+WINDOW_LEFT+WINDOW_WIDTH+28
	var middle:=(left+right)*.5
	if s.bus.is_empty():
		pic(path+"facade",middle,(roof+600)*.5,right-left,600-roof)
		var height:=minf(62,eaves-4)
		pic(path+"roof",middle,eaves-height*.5,right-left+32,height)
	else:
		pic("mech/bus_body",middle,(roof+580)*.5,right-left,580-roof)
		for x in [left+75,right-75]:pic("mech/bus_wheel",x,579,67,67,rad_to_deg(gate/34))

# Keep the numbers on a single pier. Leave space for trays and moving lifts.
static func sign_offset(spec:LevelSpec)->float:
	if spec.id=="05":return -228
	for f in spec.fixtures:
		if f[0]=="lift":return -254
	return -142

static func residents(spec:LevelSpec,k:int)->Array:
	if k==0:
		if spec.cargo.id=="CA":return ["bride","groom"]
		if spec.order in [41,43,44,45]:return ["passenger","worker"]
		return [PEOPLE[spec.route] if spec.order<=50 else "neighbor"]
	match spec.id:
		"02":return ["guest","waiter"]
		"05":return ["guest" if k==1 else "chef"]
		"50":return ["barista" if k==1 else "neighbor"]
		"R01":return ["guest"]
	return ["neighbor"]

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
	var floor_y:float=r[4]
	var venue:String=r[3]
	var open_room:bool=(s.open and k==0) or venue in ["plate2","plate3","balcony","umbrella","canopy","bench"]
	var x:=gate+WINDOW_CENTER
	var cast:=residents(s,k)
	var aim:float=s.target(physical) if k==0 else gate+(r[5]+r[6])*.5
	if venue=="plate2":aim=gate-37
	if venue=="plate3":aim=gate-94
	var response:=state.get("stars",0) as int
	var expr:="calm"
	if elapsed>.45:expr="surprise"
	if elapsed<0 and not reduced and fmod(time+float(s.order)*.21+k*2.1,6.0)<.42:expr="joy"
	if not state.get("hash","").is_empty():expr="joy" if (k==0 and response>0) or (k!=0 and state.room==k) else "surprise"
	# The curtain returns to the physical entrance at gate. The new outer
	# frame is decorative and never changes the sill height or the catch zone.
	pic("room/interior",x,cy,WINDOW_WIDTH,h)
	for side in [-1,1]:
		pic("room/jamb_left" if side<0 else "room/jamb_right",x+side*(WINDOW_WIDTH*.5+4),cy,10,h)
	if not open_room:
		pic("room/curtain_left",gate+WINDOW_LEFT*.5,cy,-WINDOW_LEFT,h)
		pic("room/curtain_right",x+WINDOW_WIDTH*.5-31,cy,62,h)
	else:
		pic("room/rail",x,cy+35,WINDOW_WIDTH,9)
	pic("room/window_top",x,top-5,WINDOW_WIDTH+18,13)
	if venue=="tank":
		pic("room/stand",gate+105,floor_y+72,209,35)
		var xx:=gate+105
		pic("room/fish_tank",xx,floor_y+30,204,82)
		var fish_x:=xx+9+12*sin(time*1.7)
		pic("room/fish",fish_x,floor_y+31,62,41)
		if decor.get("R01",false):pic("fx/glint",xx+50,floor_y+27,21,21)
		if state.get("stars",0)==3 and s.id=="50":pic("fx/glint",xx-42,floor_y+27,26,26)
		if facts.has("tank") and elapsed>=facts.tank:
			var dt:float=elapsed-facts.tank
			var progress:=1.0 if reduced else clampf(dt/.22,0,1)
			pic("fx/cream",gate+63,floor_y-3,85,19)
			pic("room/fish_cream",lerpf(gate+55,fish_x-6,progress),floor_y+10-25*sin(PI*progress),46,27)
			if not reduced and dt<.38:
				for j in 4:
					pic("fx/drop",gate+54+(97+53*j)*dt,floor_y-(164+32*j)*dt+627*dt*dt,12,16,19*j,1-dt*2.6)
		people(cast[0],gate+222,cy+4,59,expr)
	else:
		var human_size:=minf(72,h*.42)
		if (s.cargo.id in ["CF","FR","PZ","TV","BA"] or k>0) and s.order!=50:human_size=minf(66,h*.34)
		var face_y:=floor_y-human_size*.72
		if k==0 and s.cargo.id=="CF":face_y=maxf(top+human_size*.55,floor_y-102)
		var sway:=0.0 if reduced else 3*sin(time*4)
		var gesture:float=clampf((elapsed-.55)*4,0,1)
		if k==0 and s.id in ["28","46"] and "hiss" in facts:
			face_y-=12*gesture
		if k==0 and s.id in ["31","32","33","35","47"] and "note1" in facts:
			face_y+=sway*gesture
		if k==0 and s.id in ["07","49"] and "cup100" in facts:
			face_y-=9*gesture
		if cast.size()==2 and s.cargo.id=="CA":
			people(cast[1],gate+222,face_y-3,human_size,expr)
			people(cast[0],gate+159,face_y+5,human_size,expr)
		else:
			people(cast[0],gate+216,face_y,human_size,expr)
			if k==0 and s.order==35 and facts.has("note3"):
				people("bride",gate+51,face_y+sway,50,"joy")
			if k==0 and s.order==30 and facts.has("pad"):
				pic("room/address_plate",gate+167,face_y-34,57,38,-9)
				words("10",gate+167,face_y-36,53,22,true)
			if k==0 and s.order in [7,49] and facts.has("save"):
				pic("people/arm_catch",gate+188,face_y+25,41,46,-7)
			if cast.size()==2:people(cast[1],gate+53,face_y+6+sway,52,expr)
		if k==0 and s.cargo.id=="AQ":
			pic("room/bowl",gate+181,floor_y-22,74,45)
			var fish_x:=gate+181
			if response!=3:pic("room/fish",fish_x,floor_y-23,35,23)
			if s.id=="19" and not "flip" in facts:pic("room/lamp",s.tx,floor_y-32,40,64)
		var is_moving:bool=k==0 and not s.tray.is_empty()
		var base_y:=floor_y+(32 if is_moving else 0)
		var width:float=r[6]-r[5]
		var middle:float=gate+r[5]+width*.5
		if s.order==5 and k>0:middle=aim
		if venue=="umbrella":middle=gate-29
		if venue=="umbrella":pic("room/umbrella",middle,floor_y+30,width,65)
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
		if k==0 and s.id in ["07","49","R02"]:
			pic("room/dish",gate+202,base_y-1,59,12)
			pic("mech/lip",gate+165,base_y-7,37,8,18)
		if k==0 and s.order==5:pic("room/dish",gate+53,floor_y,88,14)
		if s.order==51 and k==1:
			pic("ui/frame",x,cy,85,81)
			pic("people/bride/joy",x-14,cy,38,38)
			pic("people/groom/joy",x+15,cy,37,37)
		if (k>0 or s.rooms.size()==1 or s.order>50):
			set_dressing(gate+74,top+46,base_y)

func address(k:int)->void:
	var r:Array=s.rooms[k]
	var y:float=r[1]
	var number_x:=gate+sign_offset(s)
	var target:=k==0
	if photo_goal in ["F01","F02","F12","F14"]:target=k==1
	if photo_goal in ["F04","F07"]:target=true
	var x:=number_x-(20 if target else 0)
	var width:=124 if target else 84
	if photo_crop.has_area() and not photo_crop.encloses(Rect2(x-width*.5-4,y-28,width+8,56)):return
	pic("room/address_plate",x,y,width+8,60,0,1,7.5 if target else 1.0)
	pic("room/address_plate",x,y,width,52,0,1,1.0 if target else 7.5)
	if target:
		if photo_goal.is_empty():heart(x-33,y,35)
		else:
			pic("ui/heart_plate",x-33,y,37,37)
			pic("ui/proof",x-33,y,32,32)
		if decor.get(s.reply,false) or decor.get(s.id,false):
			pic("ui/stamp_1",x,y+51,34,34)
	words(r[0],number_x,y-1,69,ADDRESS_FONT,target)

func set_dressing(x:float,y:float,floor_y:float)->void:
	var link:String=s.reply if s.order<=50 else s.id
	var resolved:bool=decor.get(link,false) or (s.id==link and state.get("stars",0)>0)
	if resolved:
		match link:
			"R01":
				pic("room/fish_tank",x,floor_y-25,83,53)
				pic("room/fish",x,floor_y-22,34,22)
			"R02":
				pic("cargo/coffee/cup",x,floor_y-23,36,45)
				pic("fx/glint",x,floor_y-24,16,16)
			"R03":
				pic("cargo/tv/body",x,y,89,55)
				pic("world/cloud_b",x-4,y-8,43,19)
			"R04":
				pic("room/bench",x,y,72,48)
				pic("fx/glint",x,y,28,28)
			"R05":
				pic("room/umbrella",x,y+8,108,62)
				pic("people/guest/joy",x,y+39,43,43)
			"R06":
				pic("cargo/duck/body",x,floor_y-24,46,41)
				pic("mech/ring",x,floor_y-4,84,21)
			"R07":
				for i in 3:pic("fx/note",x+i*23,y+5*sin(i*3.1),23,28)
			"R08":pic("cargo/balloons/knot",x,y,52,35,-8)
			"R09":
				for i in 2:pic("cargo/pizza/slice",x+i*25,y,29,39,i*42-23)
			"R10":
				for i in 2:
					pic("ui/receipt",x+49*i,y,43,48,i*12-6)
					pic("people/"+("bride" if i==0 else "groom")+"/joy",x+49*i,y,39,39)
	elif s.order>50:
		match link:
			"R03":pic("room/antenna",x,y,61,51)
			"R04":pic("cargo/fridge/magnet",x,y,38,38,-12)
			"R05":pic("room/umbrella",x,y,96,55)
			"R06":pic("cargo/duck/body",x,y,51,43)
			"R07":pic("fx/note",x,y,42,45)
			"R08":pic("mech/hinge",x,y,48,48)
			"R09":pic("room/bench",x,floor_y-13,105,24)
			"R10":pic("people/groom/joy",x,y,45,45)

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
		if ev[1]=="hatch":
			for j in [-1,1]:
				pic("cargo/egg/shell_"+("left" if j<0 else "right"),ev[2]+j*(19+130*dt),ev[3]-149*dt+400*dt*dt,35,34,j*268*dt,1-dt*2.35)
		if ev[1]=="swing" or ev[1]=="door":
			pic("cargo/fridge/magnet",ev[2]-120*dt,ev[3]+429*dt*dt,25,25,490*dt)
		if ev[1]=="cup100":pic("cargo/coffee/lid",ev[2]+83*dt,ev[3]-161*dt+435*dt*dt,21,6,290*dt)
		if ev[4]<75 and ev[1] not in ["pop","detach","hatch"]:continue
		var key:="fx/crumb" if s.cargo.id=="CA" else "fx/impact_ray"
		if ev[1]=="water":key="fx/splash"
		for j in 5:
			var a:float=j*.85+1
			pic(key,ev[2]+sin(a)*(34+dt*152),ev[3]+cos(a)*44-dt*136+302*dt*dt,14,14,dt*230,1-dt*2.6)
