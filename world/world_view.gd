class_name WorldView
extends ArtLayer

const THEMES=["suburbs","downtown","hills","construction","chaos"]
const PEOPLE=["bride","barista","chef","mover","waiter","guest","conductor","worker","passenger","bride"]
const ADDRESS_FONT:=33
const SERVING_X:=81.0
const WINDOW_RIGHT:=272.0
const WEDDING_LEFT:=-190.0
const WEDDING_PIER:=156.0
const WORKSHOPS:={"13":"worker","14":"mover","16":"mover","34":"worker","48":"mover"}
const SINGLE_DECKERS:={
	"41":{"riders":["passenger","worker"],"emblem":"sails"},
	"43":{"riders":["guest","mover"],"emblem":"sunset"},
	"44":{"riders":["conductor","chef"],"emblem":"shoal"},
	"45":{"riders":["waiter","tourist"],"emblem":"meadow"}
}
var window_left:float
var window_width:float
var window_center:float
const ROOF_CLEARANCE:=34.0
var highlight_order:=false
var tour_task:=""
var decor:={}
var age:=0.0
var kick:=Vector2.ZERO
var celebrating:=false
var aiming:=false
var star:=Vector2.ZERO
var picked_at:=-1.0
var preview:=PackedVector2Array()
var lined_up:=false
var facts:={}
var state:={}
var time:=0.0
var physical:=0.0
var s:LevelSpec
var gate:=0.0
var run_tick:=0.0
var elapsed:=-1.0
func paint(spec:LevelSpec,tick:float,flight:float,poses:Array,data:Dictionary,clock:float,guide:=[],tail:=[]) -> void:
	begin()
	s=spec
	run_tick=tick
	elapsed=flight
	physical=tick/60.0+maxf(0,flight)
	gate=s.gate_x(physical)
	# The lowest plate starts 174 units to the left of the launch gate.
	window_left=WEDDING_LEFT if s.id=="05" else -62.0
	window_width=WINDOW_RIGHT-window_left
	window_center=gate+(window_left+WINDOW_RIGHT)*.5
	state=data
	facts=state.get("facts",{})
	time=clock
	backdrop()
	building()
	for index in s.rooms.size():room(index)
	window_trim()
	for f in s.fixtures:fixture(f)
	for k in s.rooms.size():address(k)
	if elapsed<0:
		if highlight_order or tour_task!="":order_markers()
		if s.id=="27":
			pic("ui/heart_plate",807,366,42,42)
			pic("ui/arrow_right",807,366,35,35,90)
		for interval in guide:
			var start:=Ballistics.wheel(interval[0])
			var finish:=Ballistics.wheel(interval[1])
			var span:=finish-start
			var middle:=(start+finish)*.5
			if interval.size()==2 and span>=76:
				# Follow the road perspective and keep the wheel thresholds
				# at the two edges of the decal along its horizontal midline.
				var mark:=pic("pier/brake",middle,634,span,25,0,.95)
				var basis:=mark.transform
				basis.y.x=-.43*basis.y.y
				mark.transform=basis
			else:
				# Keep precise bands readable without squeezing the hatch pattern
				# into a few pixels. The inside of each bracket marks the edge.
				pic("pier/left",start-5,634,12,29)
				pic("pier/right",finish+5,634,12,29)
				if interval.size()==2:pic("pier/stripe",middle,634,maxf(span,3),29)
	if star!=Vector2.ZERO:star_path()
	var center:=Ballistics.van(tick)
	if elapsed>=0 and not facts.has("no_brake"):center+=26*(1-exp(-elapsed*13))
	van(center,time,elapsed if not facts.has("no_brake") else -1.0,elapsed<0 and tick>0,false)
	if elapsed<0 or poses.is_empty():
		var c:=s.cargo
		cargo_pose([c.id,center+55,450-c.h*.5,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false],clock)
	else:
		for k in range(maxi(0,tail.size()-11),tail.size(),2):
			var sample:Array=tail[k]
			pic("fx/trail_dot",sample[0],sample[1],14,14,0,clampf(1-(tail.size()-k)*.08,.1,.8))
		if s.cargo.id=="CA":poses=fallen_tiers(poses)
		contact_shadows(poses)
		for k in range(poses.size()-1,-1,-1):
			var p:Array=poses[k]
			if p[13] or p[0]=="cup":continue
			if p[0]=="DU" and p[7]=="water":
				var water_pose:Array=p.duplicate()
				var seconds:float=elapsed-facts.get("water",elapsed)
				water_pose[2]+=6*sin(seconds*19)*exp(-seconds*3.4)
				cargo_pose(water_pose,clock,k==0)
				var surface:float=s.rooms[p[6]][4]
				pic("mech/ripple",p[1],surface+2,126,14,0,.8)
				# Only the near edge passes in front of a floating duck.
				if p[6]==0:pic("pier/buoy",s.target(physical),surface,138*pool_scale(),38*pool_scale())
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
			cargo_pose(p,clock,false)
			if p[7]=="saucer":
				pic("fx/glint",p[1]-16,p[2]-18,17,17)
	finish_effects()
	end()

# This is a side view. The facade, the lip of each opening and the wheels
# are all behind the throw plane. A missed parcel slides along the street
# in front of the building, even when its other half is already inside.
func window_trim()->void:
	for k in s.rooms.size():
		var r:Array=s.rooms[k]
		var y:=sill_y(r)
		var height:=16.0
		for lower in s.rooms:
			if lower[1]>r[1]:height=minf(height,lintel_y(lower)-y+1)
		pic("room/sill",window_center,y+height*.5-1,window_width+24,height)
		if k==0 and not s.shutter.is_empty():
			var edges:=s.edges(physical)
			var top:float=r[1]-r[2]*.5
			var low:float=r[1]+r[2]*.5
			var h:=edges.x-top if s.shutter[3] else low-edges.y
			pic("mech/gate",gate+6,top+h*.5 if s.shutter[3] else low-h*.5,19,maxf(h,1))
	if not s.bus.is_empty():
		for x in [gate+sign_offset(s)+2,gate+WINDOW_RIGHT-39]:
			pic("mech/bus_wheel",x,569,87,87,rad_to_deg(gate/43))

# The two detached tiers collide with the street independently. Separate
# their silhouettes on impact when they would otherwise cover one another.
# Only the drawing copy can slide, never a flying tier or a scoring pose.
func fallen_tiers(poses:Array)->Array:
	if poses.size()!=3:return poses
	var base:Array=poses[1]
	var middle:Array=poses[2]
	if base[13] or middle[13] or base[7]!="ground" or middle[7]!="ground":return poses
	var gap:float=base[1]-middle[1]
	var overlap:float=(base[3]+middle[3])*.5+3-absf(gap)
	if overlap<=0:return poses
	var impact:=0.0
	for event in state.get("events",[]):
		if event[1]=="ground" and event[5] in ["bottom","middle"]:impact=event[0]
	var slide:=smoothstep(0.0,.16,elapsed-impact)
	var offset:=overlap*slide*.5*(-1 if gap<0 else 1)
	var display:=poses.duplicate()
	display[1]=base.duplicate()
	display[2]=middle.duplicate()
	display[1][1]+=offset
	display[2][1]-=offset
	return display

func contact_shadows(poses:Array)->void:
	for p in poses:
		if p[13] or p[7] in ["","water"]:continue
		var a:=deg_to_rad(p[5])
		var rx:float=(absf(cos(a))*p[3]+absf(sin(a))*p[4])*.5
		var ry:float=(absf(sin(a))*p[3]+absf(cos(a))*p[4])*.5
		if p[0]=="EG":ry=(p[3]+(p[4]-p[3])*absf(cos(a)))*.5
		var y:float=p[2]+ry
		if p[7]=="saucer":pic("room/dish",p[1],y+1,46,9)
		pic("coast/shadow",p[1],y+1,rx*2.25,clampf(rx*.23,5,15),0,.68)

func star_path()->void:
	if aiming:
		var dark:=Coast.hour(s.id)==2
		for i in range(3,preview.size()):
			var dot:=preview[i]
			pic("ui/heart_plate",dot.x,dot.y,15,15).modulate=INK if dark or lined_up else Color.WHITE
			pic("ui/heart_plate",dot.x,dot.y,11,11).modulate=Color("ffcf39") if lined_up else (Color.WHITE if dark else INK)
	if picked_at<0:
		var size:=68.0 if lined_up else 57.0
		var tilt:=7*sin(time*4)
		var pulse:=1.0+sin(time*4.5)*.08
		pic("coast/haze",star.x,star.y,106*pulse,106*pulse,0,1)
		pic("coast/ring",star.x,star.y,size*1.22*pulse,size*1.22*pulse,0,1.0 if lined_up else .52)
		pic("coast/star",star.x,star.y,size,size,tilt)
	elif elapsed-picked_at<.42:
		var f:=(elapsed-picked_at)/.42
		for j in 11:
			var ray:=Vector2.from_angle(j*TAU/11)
			var loc:=star+ray*sqrt(f)*103
			pic("fx/glint",loc.x,loc.y,31,31,200*f,1-f)

const MARK_FIXTURES:={
	"melody":["pad","awning"],"duet":["awning"],"bounce":["pad"],"bank":["awning"],
	"awning":["awning"],"lift":["lift"],"hatch":["edge"]
}

func order_markers()->void:
	var points:=[]
	match s.id:
		"03":
			for f in s.fixtures:
				if f[0]=="awning":points.append(Mechanisms.pos(f,physical))
		"05":
			points=[Vector2(gate+SERVING_X,s.floor_y),Vector2(gate-37,s.rooms[1][4]),Vector2(gate-94,s.rooms[2][4])]
		"07":points=[Vector2(gate+ContactSolver.SAUCER_X,s.floor_y)]
	if points.is_empty():
		for f in s.fixtures:
			if f[0] in MARK_FIXTURES.get(tour_task,[]):points.append(Mechanisms.pos(f,physical))
		if tour_task in ["melody","duet"]:points.append(Vector2(s.target(physical),s.floor_y))
		if tour_task=="late_cup":points.append(Vector2(gate+202,s.floor_y))
	var rise:=4.0*sin(time*5)
	for point in points:
		var mark_y:float=point.y-37+rise
		pic("ui/heart_plate",point.x,mark_y,37,37)
		if tour_task in ["melody","duet"]:pic("fx/note",point.x,mark_y,24,24)
		else:pic("ui/arrow_right",point.x,mark_y,30,30,90)

func backdrop()->void:
	var hour:=Coast.hour(s.id)
	var horizon:String=["noon","golden","blue"][hour]
	var travel:=Ballistics.van(run_tick)-150.0
	var shift:=float(s.order%3)*44.0
	pic("coast/"+horizon,705-shift-travel*.057,301,1460,612)
	for j in 3:
		var drift:=fmod(time*11,1600)
		var gx:=727.0+j*57-drift-shift
		var gy:=68+sin(j*4.31)*18
		var wing:=18+sin(time*3+j*.8)*6
		pic("coast/gull",gx if gx> -20 else gx+1600,gy,41,wing,9,.8)
	for j in 7:
		var sparkle:=.15+.55*absf(sin(time*1.5+j*5.3))
		pic("fx/trail_dot",float(72+j*175)-shift,516+j*19%43,28,3,0,sparkle)
	for j in 7:
		pic("coast/rail",-112+j*274-travel*.21,549,275,85)
	var tint:=1.0 if hour<2 else .69
	pic("coast/palm",10-travel*.31,449,247,291,0,1,tint)
	pic("pier/flowers",39-travel*.31,568,294,62,0,1,tint)
	pic("world/curb",640,601,1280,24)
	pic("world/road",640,666,1280,108)
	for j in 5:pic("world/lane_mark",63+289*j,689,117,6,0,.7)
	pic("coast/shadow",gate+51,597,642,31,0,.46)

func building()->void:
	var path:String="districts/"+THEMES[s.district]+"/"
	var top:float=s.rooms.map(func(r):return lintel_y(r)).min()
	var eaves:=top-ROOF_CLEARANCE
	var height:=minf(70,eaves-4)
	var roof:=eaves-height*.29
	var left:=gate+facade_left(s)
	var right:=gate+WINDOW_RIGHT+28
	var middle:=(left+right)*.5
	if s.bus.is_empty():
		pic(path+"facade",middle,(roof+600)*.5,right-left,600-roof)
		var tiles:="pier/glaze" if s.district in [1,3,4] else "pier/clay"
		pic(tiles,middle,eaves-height*.5,right-left+41,height)
		if s.id=="35":
			pic("pier/music",1092,467,304,189)
		elif s.rooms.size()==1:paint_wall(left,right)
	else:
		pic("mech/bus_body",middle,(roof+580)*.5,right-left,580-roof)
		if s.id in SINGLE_DECKERS:
			# Stay between the sill and the painted stripe, in cabin coordinates.
			var start:=sill_y(s.rooms[0])+21
			var finish:=lerpf(roof,580,.80)-5
			var h:=minf(84,finish-start)
			var y:=(start+finish)*.5
			pic("mural/coach",middle,y,432,h)
			pic("mural/"+SINGLE_DECKERS[s.id].emblem,middle,y,h*2,h)
		for j in 3:
			pic("world/lane_mark",left+58,505+j*12,53,6,0,.8)
		pic("van/brake_light",left+15,545,16,32)

# Paint stays between the true sill and the plinth. The low houses only
# have room for a tiled border, never a second non-interactive window.
func paint_wall(left:float,right:float)->void:
	var top:=sill_y(s.rooms[0])+20.0
	var bottom:=558.0
	var gap:=bottom-top
	if gap<76:
		var strip:=minf(24,592-top-8)
		if strip>4:pic("mural/tiles",(left+right)*.5,top+strip*.5+3,right-left-44,strip)
		return
	var variant:=maxi(0,Coast.STOPS.find(s.id)) if s.order<=50 else s.order
	var key:String=PierArt.MURALS[variant%PierArt.MURALS.size()]
	if s.id=="23":key="groves"
	elif s.id in ["14","29"]:key="sunset"
	elif s.id=="38":key="sails"
	elif s.cargo.id=="CF":key="coffee"
	elif s.cargo.id in ["DU","AQ"]:key="shoal"
	elif s.cargo.id=="CA":key="meadow"
	elif s.id=="36":key="sails"
	var space:=minf(414,right-left-90)
	var center:=(left+right)*.5
	if s.id in ["30","03","15","47","49","R10"]:
		space=right-951
		center=right-24-space*.5
	var w:=minf(space,gap*2.45)
	pic("mural/"+key,center,top+gap*.5,w,minf(gap,w*.5),0,.87)
	if gap<123:return
	match variant%3:
		0:pic("pier/flowers",left+126,570,224,43)
		1:pic("pier/flowers",right-112,570,210,47)
		2:pic("coast/pot",left+52,555,64,76)
	if variant%2==0:pic("coast/pot",right-49,551,68,82)

# Sweep.fly and ContactSolver.slide place a load that misses the moving
# cart on a second surface exactly 32 units below it. Leave room for both.
const CART_DROP:=32.0

func sill_y(r:Array)->float:
	var y:float=r[1]+r[2]*.5
	if r[0]==s.goal:
		if not s.tray.is_empty():return maxf(y,r[4]+CART_DROP+8)
		if s.id=="02":return y+12
	# The lower 2B sign clears the awning without widening the facade.
	elif s.id=="10":return y+34
	return y

func lintel_y(r:Array)->float:
	var y:float=r[1]-r[2]*.5
	for upper in s.rooms:
		if upper[1]<r[1]:y=maxf(y,sill_y(upper)+12)
	return y

# Keep the numbers on a single pier. Leave space for trays and moving lifts.
static func facade_left(spec:LevelSpec)->float:
	if spec.id=="05":return WEDDING_LEFT-WEDDING_PIER
	return sign_offset(spec)-64

static func sign_offset(spec:LevelSpec)->float:
	if spec.id=="05":return WEDDING_LEFT-WEDDING_PIER*.5
	if spec.id=="50":return -237
	if spec.id=="32":return -139
	for f in spec.fixtures:
		if f[0]=="lift":return -254
	return -133

static func residents(spec:LevelSpec,k:int)->Array:
	if k==0:
		if spec.cargo.id=="CA":return ["bride","groom"]
		if spec.id in SINGLE_DECKERS:return SINGLE_DECKERS[spec.id].riders
		if spec.id in WORKSHOPS:return [WORKSHOPS[spec.id]]
		return [PEOPLE[spec.route] if spec.order<=50 else "neighbor"]
	match spec.id:
		"02":return ["guest","waiter"]
		"05":return ["guest" if k==1 else "chef"]
		"50":return ["barista" if k==1 else "neighbor"]
		"R01":return ["guest"]
	return ["tourist" if spec.id in ["27","30","42","12"] else "neighbor"]

func furnish(k:int,cy:float,h:float,open_room:bool)->void:
	var x:=window_center
	if not s.bus.is_empty():
		pic("room/interior",x,cy,window_width,h)
		for j in 3:
			pic("mech/bus_window",gate+8+96*j,cy-h*.12,83,h*.56,0,1,.66)
		return
	if s.rooms[k][3]=="water":
		pic("pier/pool_arch" if k==0 else "pier/pool_tile",x,cy,window_width,h)
		return
	if k==0 and s.id in WORKSHOPS:
		pic("pier/workshop",x,cy,window_width,h)
		return
	var key:="pier/open_" if open_room else "pier/"
	if s.id=="05":
		key="pier/wide_"+["rose","sea","kitchen"][k]
	else:
		var first:=s.order%4
		if s.cargo.id=="CA" or s.id in ["25","46"]:first=0
		if s.cargo.id=="CF" or s.id in ["11","15"]:first=2
		if s.cargo.id=="PN":first=3
		if s.cargo.id=="AQ" or s.id in ["22","28"]:first=1
		key+=["rose","sea","cafe","music_room"][(first+k)%4]
	pic(key,x,cy,window_width,h)

# Every pose shares the same hat-to-hip frame. Express position in local
# coordinates so a moving cabin translates all of its passengers together.
func people(who:String,seat:float,height:float,expression:String,bottom:float,mirror:=false)->void:
	var width:=height*144.0/184.0
	var lean:=0.0
	if s.bus.is_empty():
		lean=1.6*sin(time*2+PierArt.PEOPLE.find(who))
		if expression=="joy" and celebrating:
			lean+=4*sin(age*14)*maxf(0,1-age*1.25)
	var anchor:=gate+clampf(seat+lean,window_left+width*.5,WINDOW_RIGHT-width*.5)
	pic("people/"+who+"/"+expression,anchor,bottom-height*.5+1,-width if mirror else width,height)
	if not state.get("reply","").is_empty() and (who=="neighbor" or s.rooms.size()==1):
		pic("room/phone",anchor-height*.17,bottom-height*.55,height*.13,height*.19,-14)

func room(k:int) -> void:
	var r:Array=s.rooms[k]
	var bottom:=sill_y(r)
	var top:=lintel_y(r)
	var h:=bottom-top
	var cy:=(bottom+top)*.5
	var floor_y:float=r[4]
	var venue:String=r[3]
	var open_room:bool=(s.open and k==0) or venue in ["plate2","plate3","balcony","umbrella","canopy","bench"]
	var x:=window_center
	var cast:=residents(s,k)
	var aim:float=s.target(physical) if k==0 else gate+(r[5]+r[6])*.5
	if venue=="plate2":aim=gate-37
	if venue=="plate3":aim=gate-94
	var response:=state.get("stars",0) as int
	var expr:="calm"
	if elapsed>.45:expr="surprise"
	if elapsed<0 and s.bus.is_empty() and fmod(time+float(s.order)*.21+k*2.1,6.0)<.42:expr="joy"
	if not state.get("hash","").is_empty():expr="joy" if (k==0 and response>0) or (k!=0 and state.room==k) else "surprise"
	if highlight_order and s.id=="05" and response==3:expr="joy"
	furnish(k,cy,h,open_room)
	for side in [-1,1]:
		pic("room/jamb_left" if side<0 else "room/jamb_right",x+side*(window_width*.5+4),cy,10,h)
	if open_room and venue!="water":
		pic("room/rail",x,bottom-12,window_width,9,0,1,.64)
	pic("room/window_top",x,top-5,window_width+18,13)
	if venue=="tank":
		people(cast[0],218,minf(139,h*.82),expr,bottom)
		var xx:=gate+88
		var shelf:=bottom-21
		pic("pier/cabinet",xx,(bottom+shelf)*.5,207,bottom-shelf+3)
		pic("room/fish_tank",xx,(floor_y-3+shelf)*.5,197,shelf-floor_y+5)
		var wave:=sin(time*1.7)
		var fish_x:=xx+7+wave*15
		pic("room/fish",fish_x,floor_y+31+wave*3,66,47,-wave*4)
		if decor.get("R01",false):pic("fx/glint",xx+50,floor_y+27,21,21)
		if state.get("stars",0)==3 and s.id=="50":pic("fx/glint",xx-42,floor_y+27,26,26)
		if facts.has("tank") and elapsed>=facts.tank:
			var dt:float=elapsed-facts.tank
			var progress:=clampf(dt/.22,0,1)
			pic("fx/cream",gate+63,floor_y-3,85,19)
			pic("fx/cream",lerpf(gate+55,fish_x-18,progress),floor_y+14+wave*3-25*sin(PI*progress),24,13,-9)
			if dt<.38:
				for j in 4:
					pic("fx/drop",gate+54+(97+53*j)*dt,floor_y-(164+32*j)*dt+627*dt*dt,12,16,19*j,1-dt*2.6)
	else:
		var height:=minf(166,h*.82)
		if cast.size()==2 and s.cargo.id=="CA":
			people(cast[1],220,height,expr,bottom)
			people(cast[0],-80 if s.id=="05" else -6,height*.95,expr,bottom,true)
		else:
			var seat:=148.0 if k>0 and not s.bus.is_empty() else 216.0
			if s.id=="05":seat=aim-gate+116
			people(cast[0],seat,height,expr,bottom)
			if k==0 and s.order==35 and facts.has("note3"):
				people("bride",-5,height,"joy",bottom)
			if k==0 and s.order==30 and facts.has("pad"):
				pic("room/address_plate",gate+150,bottom-height*.7,57,38,-9)
				words("10",gate+150,bottom-height*.7-2,53,22,true)
			if cast.size()==2:people(cast[1],53,height*.92,expr,bottom)
		if k==0 and s.cargo.id=="AQ":
			pic("room/bowl",gate+181,floor_y-25,64,51)
			var fish_x:=gate+181
			if response!=3:pic("room/fish",fish_x,floor_y-23,35,23)
			if s.id=="19" and not "flip" in facts:pic("room/lamp",s.tx,floor_y-32,40,64)
		var is_moving:bool=k==0 and not s.tray.is_empty()
		# The surface starts at the simulation contact, even on the shallowest sill.
		var depth:=bottom-floor_y
		var cart_h:=CART_DROP if is_moving else 0.0
		var base_y:=floor_y+cart_h
		var width:float=r[6]-r[5]
		var middle:float=gate+r[5]+width*.5
		if s.id=="05":
			# Short tables step down with the three dishes. Allow for the
			# complete contact span and keep the cloth inside the jambs.
			var dish_x:=gate+SERVING_X if k==0 else aim
			var start:=maxf(gate+window_left+16,minf(gate+r[5],dish_x-86))
			var finish:=minf(gate+WINDOW_RIGHT-16,maxf(gate+r[6],dish_x+158))
			width=finish-start
			middle=(start+finish)*.5
		if venue=="umbrella":middle=gate-29
		if venue=="umbrella":
			pic("room/umbrella",middle,floor_y+depth*.5,width,depth)
		elif venue in ["water","net","nest"]:
			pic("mech/"+venue,middle,base_y+(depth-cart_h)*.5,width,depth-cart_h)
		else:
			var thickness:=bottom-base_y
			var cloth:="pier/ledge" if thickness<14 else ("pier/cloth" if thickness<34 else "room/table")
			pic(cloth,middle,(base_y+bottom)*.5,width,thickness)
		if is_moving:
			pic("mech/cart",aim,floor_y+10,154,20)
			for dx in [-52,52]:pic("van/wheel",aim+dx,base_y-8,16,16)
		if k==0 and s.belt>0:
			pic("mech/belt",middle,base_y+7,width,17)
			for j in 5:pic("mech/belt_arrow",gate+22+fmod(j*37+physical*s.belt,180),base_y+7,17,14)
		if highlight_order and s.id=="05" and k==0:
			# The upper tier can land anywhere across the wide serving plate.
			pic("room/dish",gate+SERVING_X,floor_y+1,156,17)
		elif venue=="water":
			if k==0:life_ring(aim,floor_y,pool_scale())
		elif k==0 or venue in ["plate2","plate3"]:
			pic("room/dish",aim,floor_y+1,132,19)
			if tour_task in ["target","bank"]:
				var radius:=TourGoals.radius(s)
				pic("world/lane_mark",aim,floor_y-4,radius*2,6).modulate=Color("007977")
				for side in [-1,1]:
					pic("world/lane_mark",aim+side*radius,floor_y-9,11,21)
					pic("world/lane_mark",aim+side*radius,floor_y-9,6,16).modulate=Color("007977")
		if k==0 and s.id in ["07","49","R02"]:
			var saucer_x:=ContactSolver.SAUCER_X if s.id=="07" else 202.0
			pic("room/dish",gate+saucer_x,base_y-1,59,12)
			pic("mech/lip",gate+165,base_y-7,37,8,18)
		if k==0 and s.order==5 and not highlight_order:pic("room/dish",gate+53,floor_y,88,14)
		if s.order==51 and k==1:
			pic("ui/frame",x,cy,85,81)
			pic("people/bride/joy",x-14,cy,38,38)
			pic("people/groom/joy",x+15,cy,37,37)
		if (k>0 or s.rooms.size()==1 or s.order>50):
			set_dressing(gate+74,top+46,base_y)

func pool_scale()->float:
	# The inner radius of the painted ring is 54 at its native size.
	return TourGoals.radius(s)/54.0 if tour_task=="target" else 1.0

func life_ring(x:float,y:float,factor:=1.0)->void:
	pic("mech/ring",x,y,138*factor,38*factor)
	pic("pier/buoy",x,y,138*factor,38*factor)

func address(k:int)->void:
	var r:Array=s.rooms[k]
	var y:=(sill_y(r)+lintel_y(r))*.5
	var x:=gate+sign_offset(s)
	var target:=k==0
	pic("room/address_plate",x,y,92,60,0,1,1.0 if target else 12.0)
	words(r[0],x,y-1,69,ADDRESS_FONT,target)

func set_dressing(x:float,y:float,floor_y:float)->void:
	var link:String=s.reply if s.order<=50 else s.id
	var resolved:bool=decor.get(link,false) or (s.id==link and state.get("stars",0)>0)
	if resolved:
		match link:
			"R01":
				pic("room/fish_tank",x,floor_y-25,83,53)
				pic("room/fish",x,floor_y-22,34,22)
			"R02":
				# Celebrate a solved request without adding a fifth cup.
				pic("fx/glint",x-18,y,22,22)
				pic("fx/glint",x-2,y+12,12,12)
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
				life_ring(x,floor_y-4,.62)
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

# Only the striped edge is a bouncy surface. The shop sits behind it.
func awning_support(x:float,y:float,w:float,angle:float)->void:
	var slope:=tan(deg_to_rad(angle))
	if s.id=="03":
		var counter:=y+107
		pic("room/interior",x,(y+609)*.5,w-24,589-y)
		pic("room/stand",x,552,w-15,91,0,1,.69)
		pic("room/address_plate",x,550,w-43,55)
		words("CAFÉ",x,549,w-53,30,true)
		pic("room/rail",x,y+62,w-24,7,0,1,.56)
		for j in 3:
			pic("room/bench",x-42+25*j,y+47,18,24,0,1,.62)
		pic("room/lamp",x+39,y+69,43,75,0,1,.81)
		pic("room/dish",x-19,counter-3,53,10)
		coffee_cup(x-19,counter-21,26,36)
		pic("room/bench",x,counter+6,w,14)
		pic("room/sill",x,595,w,12,0,1,.61)
	# One curved bracket reaches back to the masonry, even when the
	# projecting side of the awning lies well outside the facade.
	if s.id!="03" and y<528:
		var outer:=x-w*.5+9
		var wall:=clampf(gate+facade_left(s)+23,x+4,x+w*.5-12)
		var upper:=y+(outer-x)*slope+11
		pic("pier/bracket",(outer+wall)*.5,upper+30,wall-outer,60,angle)
		return
	for side in [-1,1]:
		var dx:float=side*(w*.5-14)
		var start:=y+dx*slope+11
		if s.id=="03":
			pic("room/rail",x+dx,(start+591)*.5,9,591-start,0,1,.5)
		elif start<582:
			# Brackets keep the other windows below the awning visible.
			pic("room/rail",x+dx,start+15,7,38,0,1,.46)
			pic("room/rail",x+dx-14*side,start+17,42,6,side*45,1,.46)

func fixture(f:Array)->void:
	var kind:String=f[0]
	var pos:=Mechanisms.pos(f,physical)
	var x:=pos.x
	var y:=pos.y
	var w:float=f[3]
	match kind:
		"awning","pad":
			var dt:float=elapsed-facts.get(kind,-2)
			var deflect:=clampf(1-absf(dt-.085)*11.5,0,1)*9
			if s.id=="35":
				if kind=="pad":
					pic("pier/booth",x,497,108,202)
					pic("pier/keys",x,y+15+deflect,w,30)
				else:
					pic("pier/records",x,499,160,197)
					pic("pier/canopy",x,y+16+deflect,w,32,f[4])
			elif kind=="pad":
				var start:=y+10
				# Offset the cantilever at 2D to clear the apartment number.
				var side:=s.id=="27"
				var support_x:=x-51 if side else x
				pic("pier/ladder",support_x,(start+598)*.5,83.0 if side else w*.9,598-start)
				pic("pier/board",x,y+9+deflect,w,18,f[4])
			else:
				awning_support(x,y,w,f[4])
				pic("mech/awning",x,y+12+deflect,w,24,f[4])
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
		"lip":
			if s.surface=="water":
				var lower:=sill_y(s.rooms[0])
				pic("pier/pool_step",x+w*.5,(y+lower)*.5,w,lower-y)
			else:pic("mech/lip",x+w*.5,y,w,12)
		"antenna":pic("room/antenna",x+w/2,y,w,74)
		"net":pic("mech/net",x,y+11,w,24)
		"canopy":pic("mech/awning",x+w/2,y+10,w,19)
		_:pic("mech/lip",x+w/2,y,w,12)

const STREAMERS:=["ff384e","ffca15","36f6e1","fffbed","fd7aa9","76f77d"]

func finish_effects()->void:
	var dt_kick:=elapsed-AirMail.FIRE/120.0
	if kick!=Vector2.ZERO and dt_kick>=0 and dt_kick<.4:
		var size:=114+dt_kick*462
		pic("coast/burst",kick.x,kick.y,size,size,-dt_kick*75,1-dt_kick*2.5)
	if celebrating and age<1.25:
		celebrate()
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
		if ev[1]=="loose_cup":pic("cargo/coffee/lid",ev[2]+83*dt,ev[3]-161*dt+435*dt*dt,21,6,290*dt)
		if ev[4]<75 and ev[1] not in ["pop","detach","hatch"]:continue
		var key:="fx/crumb" if s.cargo.id=="CA" else "fx/impact_ray"
		if ev[1]=="water":key="fx/splash"
		for j in 5:
			var a:float=j*.85+1
			pic(key,ev[2]+sin(a)*(34+dt*152),ev[3]+cos(a)*44-dt*136+302*dt*dt,14,14,dt*230,1-dt*2.6)

func celebrate()->void:
	var n:=int(state.stars)
	var alpha:=clampf((1.25-age)*2.9,0,1)
	for j in 12+n*11:
		var side:=1 if j%2 else -1
		var vx:=side*(16+posmod(37*j,278))
		var vy:=-196-posmod(j*97,307)
		var x:=gate+100.0+side*81+vx*age
		var y:=s.floor_y-16+vy*age+446*age*age
		var shape:=pic("fx/confetti",x,y,6+6*absf(cos(age*16+j)),17,j*17+side*age*368)
		shape.modulate=Color(STREAMERS[j%STREAMERS.size()],alpha)
	if n==3 or state.get("new_star",false):
		for i in 6:
			var a:=float(i)*TAU/6
			var d:=54+58*sqrt(age)
			var r:=27+sin(i+age*18)*9
			pic("fx/glint",gate+108+cos(a)*d,s.floor_y-68+sin(a)*d,r,r,age*134,alpha)
