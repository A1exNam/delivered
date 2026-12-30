class_name WorldView
extends ArtLayer

const THEMES=["suburbs","downtown","hills","construction","chaos"]
const PEOPLE=["bride","barista","chef","mover","waiter","guest","conductor","worker","passenger","bride"]
const SERVING_X:=81.0
const SAUCERS:={"07":ContactSolver.SAUCER_X,"49":RelayShot.LAST_SAUCER_X,"R02":202.0}
const WINDOW_RIGHT:=BrakeRun.WINDOW_RIGHT
const CAMERA_X:=BrakeRun.CAMERA_X
const CROSSING_TIME:=.38
const ROAD_TOP:=CargoContact.STREET
const ROAD_HEIGHT:=108.0
const STRIP_HEIGHT:=14.0
var road_offset:=0.0
const WORKSHOPS:={"13":"worker","14":"mover","16":"mover","34":"worker","48":"mover"}
const SINGLE_DECKERS:={
	"41":{"riders":["passenger","worker"],"emblem":"sails"},
	"43":{"riders":["guest","mover"],"emblem":"sunset"},
	"44":{"riders":["conductor","chef"],"emblem":"shoal"},
	"45":{"riders":["waiter","tourist"],"emblem":"meadow"}
}
var window_left:float
var window_width:float
var facade_left:float
var facade_right:float
const RESIDENT_HEIGHT:=120.0
var window_height:float
var first_sill:float
var floor_pitch:float
var elevation:float
var lowest_contact:float
var tank_drop:float
var window_center:float
const ROOF_CLEARANCE:=34.0
var highlight_order:=false
var tour_task:=""
var decor:={}
var age:=0.0
var release_shift:=0.0
var relay_view:RelayView
var brake_mark:Sprite2D
var detail:BrakeDetail
var marked_zone:BrakeZone
var celebrating:=false
var thread_trail:Line2D
var faces:Array[Vector2]=[]
var facts:={}
var state:={}
var time:=0.0
var physical:=0.0
var s:LevelSpec
var gate:=0.0
var elapsed:=-1.0
var pan:=0.0
const FlightCamera=preload("res://world/flight_camera.gd")
var lens:=FlightCamera.new()
var sky_extension:AtlasTexture

# Give the load room to leave the rack, then ease into a tracking shot.
# The centre of the wheel stays fixed relative to the strip throughout
# the approach. A short reversal stays in the same frame as the flipper.
func pier_pan(center:float,poses:Array)->float:
	var distance:=s.pier_extension()
	if distance<=0:return 0
	var focus:=center+BrakeRun.RACK_X
	if elapsed>=0 and not poses.is_empty() and not facts.has("crash"):
		focus=maxf(focus,poses[0][1])
		if facts.has("turn"):
			for ev in state.get("events",[]):
				if ev[1]=="turn":
					focus=maxf(focus,ev[2])
					break
	var ramp:=minf(distance,120)
	# Keep room on the left for the entire return stroke, including
	# wide loads. The camera still holds its position on the way back.
	var lead:=194.0 if s.relay.stages[0].kind=="turn" else 94.0
	var x:=clampf(focus-s.relay.rack-lead,0,distance+ramp)
	if x<ramp:return .5*x*x/ramp
	if x<=distance:return x-.5*ramp
	var remaining:=distance+ramp-x
	return distance-.5*remaining*remaining/ramp

# Cross the gap between the road and facade during unobstructed flight,
# before the earliest contact. Match the launch and touch-down planes
# without scrolling the rail or mutating physics positions and replays.
func flight_offset(seconds:float)->float:
	var u:=clampf(seconds/CROSSING_TIME,0,1)
	return (road_offset+release_shift)*(1-u)*(1-u)*(1+u)

func paint(spec:LevelSpec,tick:float,flight:float,poses:Array,data:Dictionary,clock:float,road:BrakeRun=null,tail:=[],windup:=0.0) -> void:
	begin()
	s=spec
	faces.clear()
	elapsed=flight
	var course:=road.course(road.pressed_at if road.grade>=0 else tick) if road!=null else tick
	physical=course/60.0+maxf(0,flight)
	release_shift=road.launch_offset() if road!=null else 0.0
	gate=s.gate_x(physical)
	# The lowest plate starts 174 units to the left of the launch gate.
	window_left=BrakeRun.window_left(s)
	window_width=WINDOW_RIGHT-window_left
	window_center=gate+(window_left+WINDOW_RIGHT)*.5
	var margin:=BrakeRun.margin(s)
	facade_left=gate+window_left-margin
	facade_right=gate+WINDOW_RIGHT+margin
	plan_storeys()
	state=data
	facts=state.get("facts",{})
	if thread_trail!=null:thread_trail.hide()
	if self.travel.slot:
		var release:=INF
		if s.cargo.id=="CF" and not s.relay.is_empty() and s.relay.stages[-2].kind=="cups":
			release=s.relay.stages[-2].arrival
		self.parcel_art.sample(elapsed,state,age,release)
	time=clock
	road_offset=BrakeRun.road_offset(s)
	var impact:=-1.0
	var force:=0.0
	var shake:=Vector2.ZERO
	var drive_frame:=tick if elapsed<0 or road==null else road.frame
	var braking:=-1.0
	if road!=null and road.pressed_at>=0:braking=windup+(drive_frame-road.pressed_at)/60.0
	if road!=null and road.crashed():
		impact=(road.frame-road.hit_at)/60.0+(age if state.has("hash") else 0.0)
		force=clampf(road.impact_speed/225.0,.3,1)
		if impact<.34:
			var fade:=force*pow(1-impact/.34,2)
			shake=Vector2(9*cos(impact*76),5*sin(impact*93))*fade
	# Keep the distant scenery and the controls steady during the jolt.
	var center:=road_offset+(road.center(drive_frame) if road!=null else Ballistics.van(drive_frame))
	pan=pier_pan(center,poses)
	var anchor:=FlightCamera.MID
	var zoom:=1.0
	var displayed:=poses
	if elapsed<0 or impact>=0:
		if lens.road!=null:
			lens.reset()
			sky_extension=null
	elif not poses.is_empty():
		displayed=display_poses(fallen_tiers(poses) if s.cargo.id=="CA" else poses)
		if road!=null and lens.road==road:
			var t:=elapsed+(age if state.has("hash") else 0.0)
			var lock:=lens.follow(t)
			zoom=lens.magnification(t)
			# Use the actual drawn centre including the rack offset and floor
			# correction. Ignore detached targets, loose tiers and cups.
			var focus:=Vector2(displayed[0][1]+flight_offset(elapsed),displayed[0][2])
			pan=lerpf(pan,focus.x-CAMERA_X-road_offset-anchor.x,lock)
			anchor.y=minf(lerpf(anchor.y,focus.y,lock),720.0-anchor.y/zoom)
	position=Vector2(-CAMERA_X-road_offset-pan,0)+shake
	group.origin=-position
	if anchor.y*zoom<FlightCamera.MID.y-.01:extend_sky()
	backdrop()
	paint_brake_mark(road,braking,drive_frame)
	group=Transform2D.IDENTITY
	building(facade_left,facade_right)
	group.origin.y=-elevation
	for index in s.rooms.size():room(index)
	window_trim()
	for f in s.fixtures:fixture(f)
	if not s.relay.is_empty():
		if relay_view==null:
			relay_view=RelayView.new()
			add_child(relay_view)
		order+=1
		relay_view.z_index=order
		relay_view.position=Vector2(0,-elevation)
		relay_view.show()
		relay_view.use_art(self.travel)
		relay_view.paint(s,physical,elapsed,data,poses)
	elif relay_view!=null:relay_view.hide()
	if elapsed<0 and s.relay.is_empty():
		if highlight_order or tour_task!="":order_markers()
		if s.id=="27":
			pic("ui/heart_plate",807,366,42,42)
			pic("ui/arrow_right",807,366,35,35,90)
	group.origin.y=0
	var moving:=tick>0 and elapsed<0 and braking<0 and impact<0
	if impact>=0:
		# A bus can still move towards the van while the parcel is in flight.
		center=minf(center,facade_left-BrakeRun.NOSE)
		center-=force*(9*smoothstep(0,.18,impact)+10*sin(15*impact)*exp(-5*impact))
	van(center,time,braking,moving,elapsed,impact,road,brake_mark)
	# Both the impact rays and the two flying shards belong behind the chick.
	var hatched:=facts.has("hatch")
	if hatched:finish_effects()
	if impact>=0 and road.pressed_at<0:
		# Unreleased cargo jolts against the end stop, never a free throw.
		var c:=s.cargo
		group=damaged_rack(center,impact)
		var slide:=31+21*sin(14*impact)*exp(-5*impact)
		var hop:=16*force*sin(PI*clampf(impact/.32,0,1))
		pic("coast/shadow",slide,0,102,11,0,.55)
		cargo_pose([c.id,slide,-c.h*.5-hop,c.w,c.h,hop*.65,-1,"",c.units,0,0,0,0,false,false],clock)
		group=Transform2D.IDENTITY
	elif elapsed<0 or poses.is_empty():
		var c:=s.cargo
		if elapsed<0:pic("coast/shadow",center+53,450,118,11,0,.59)
		var load_x:=center+BrakeRun.RACK_X
		cargo_pose([c.id,load_x,s.ramp_y-c.h*.5,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false],clock)
	else:
		if self.travel.slot==41:yarn(tail,poses[0])
		else:trail(tail)
		group.origin.x=flight_offset(elapsed)
		poses=displayed
		contact_shadows(poses)
		var missed:=road!=null and road.grade==0
		for k in range(poses.size()-1,-1,-1):
			var p:Array=poses[k]
			if p[13] or p[0] in ["cup","beach_ball"]:continue
			if p[0]=="DU" and p[7]=="water":
				var water_pose:Array=p.duplicate()
				var seconds:float=elapsed-facts.get("water",elapsed)
				water_pose[2]+=6*sin(seconds*19)*exp(-seconds*3.4)
				cargo_pose(water_pose,clock)
				var surface:float=s.rooms[p[6]][4]-elevation
				pic("mech/ripple",p[1],surface+2,126,14,0,.8)
				# Only the near edge passes in front of a floating duck.
				if p[6]==0:pic("pier/buoy",s.target(physical),surface,138*pool_scale(),38*pool_scale())
			else:flying_cargo(p,clock,missed)
			if p[0]=="AQ" and p[14] and absf(p[5])>150 and s.order==19:
				pic("room/lamp",s.tx,s.floor_y-26,33,53)
			if not self.travel.number and p[0]=="AQ" and (s.order in [19,20,51] or not s.relay.is_empty()) and state.get("stars",0)==3:
				pic("room/fish",p[1]+24,p[2]-5,42,28)
			if not self.travel.number and p[0]=="TV" and p[14] and p[9]>0:
				pic("cargo/tv/screen_on",p[1]-26,p[2]-6,39,28,0,.8)
			if p[2]<0 and k==0:pic("ui/arrow_right",p[1],36,36,36,-90)
		# A detached cup is in front of the tray, including at the saucer.
		for p in poses:
			if p[0]!="cup" or p[13]:continue
			flying_cargo(p,clock,missed)
			if p[7]=="saucer":
				pic("fx/glint",p[1]-16,p[2]-18,17,17)
		group=Transform2D.IDENTITY
	if not hatched:finish_effects()
	if impact>=0:wreck_effects(center,impact,force)
	end()
	# Transform only the world. The HUD, receipt and input remain in pixels.
	scale=Vector2.ONE*zoom
	if zoom>1.0:position=position*zoom+(FlightCamera.MID-anchor*zoom)

func trail(tail:Array)->void:
	for k in range(maxi(0,tail.size()-11),tail.size(),2):
		var sample:Array=tail[k]
		var at:=k*4*Ballistics.H
		var lift:=flight_lift(at,sample[1]+s.cargo.h*.5)
		pic("fx/trail_dot",sample[0]+flight_offset(at),sample[1]-lift,14,14,0,clampf(1-(tail.size()-k)*.08,.1,.8))

func yarn(tail:Array,core:Array)->void:
	if tail.is_empty():return
	if thread_trail==null:
		thread_trail=Line2D.new()
		thread_trail.width=4
		thread_trail.default_color=Color("f63b7c")
		thread_trail.joint_mode=Line2D.LINE_JOINT_ROUND
		thread_trail.begin_cap_mode=Line2D.LINE_CAP_ROUND
		thread_trail.antialiased=true
		add_child(thread_trail)
	thread_trail.show()
	order+=1
	thread_trail.z_index=order
	var points:=PackedVector2Array()
	for k in range(maxi(0,tail.size()-14),tail.size()):
		var sample:Array=tail[k]
		var at:=k*4*Ballistics.H
		var lag:=elapsed-at
		var lift:=flight_lift(at,sample[1]+s.cargo.h*.5)
		var sag:=lag*(92+26*sin(20*lag+elapsed*9))
		points.append(Vector2(sample[0]+flight_offset(at),minf(606,sample[1]+16+sag-lift)))
	points.append(Vector2(core[1]+flight_offset(elapsed),core[2]+16-flight_lift(elapsed,core[2]+core[4]*.5)))
	thread_trail.points=points

func wreck_effects(center:float,t:float,force:float)->void:
	var nose:=center+98
	if t<.24:
		var scale_up:=.6+.4*force
		var size:=(98+97*smoothstep(0,.16,t))*scale_up
		pic("fleet/flash",nose+15,561,size,size,-9+76*t,1-smoothstep(.08,.24,t))
	if t<.85:
		for i in 3:
			var x:=nose-(53+87*i)*t*force
			var y:=561-(145+74*i)*t*force+625*t*t
			if y>606:y=606-absf(sin((y-606)*.022))*9*maxf(0,1-t/.85)
			var size:=12+2*i
			pic("fleet/nut",x,y,size,size,t*(360+163*i),1-smoothstep(.57,.85,t))
	# Hot puffs are small and dense. Overlapping curls spread, drift
	# left and lose opacity as they cool, even on the finished receipt.
	for j in 6:
		var dt:=t-.24*j
		if dt<0:continue
		var u:=fposmod(dt,1.44)/1.44
		var x:=nose+9-32*u*u+sin(j*3.1+u*6)*12*u
		var y:=552-u*(111+26*force)
		var size:=(21+52*u)*(1+.2*sin(j*4.4))
		var opacity:=smoothstep(0,.09,u)*(1-smoothstep(.37,1,u))
		pic("fleet/smoke",x,y,size,size*.95,32*j-52*u,opacity,.69+.62*u)


# This is a side view. The facade, the lip of each opening and the wheels
# are all behind the throw plane. A missed parcel slides along the street
# in front of the building, even when its other half is already inside.
func window_trim()->void:
	for k in s.rooms.size():
		var r:Array=s.rooms[k]
		var y:=sill_y(r)
		var thickness:=12.0 if s.rooms.size()==3 else 16.0
		pic("room/sill",window_center,y+thickness*.5-1,window_width+24,thickness)
		if k==0 and not s.shutter.is_empty():
			var edges:=s.edges(physical)
			var top:float=r[1]-r[2]*.5
			var low:float=r[1]+r[2]*.5
			var h:=edges.x-top if s.shutter[3] else low-edges.y
			pic("mech/gate",gate+6,top+h*.5 if s.shutter[3] else low-h*.5,19,maxf(h,1))
	if not s.bus.is_empty():
		for x in [facade_left+58,facade_right-58]:
			pic("travel/wheel" if self.travel.number else "mech/bus_wheel",x,569+elevation,87,87,rad_to_deg(gate/43))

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

static func cargo_foot(p:Array)->float:
	var a:=deg_to_rad(p[5])
	if p[0]=="EG":return p[2]+(p[3]+(p[4]-p[3])*absf(cos(a)))*.5
	return p[2]+(absf(sin(a))*p[3]+absf(cos(a))*p[4])*.5

func flying_cargo(p:Array,clock:float,missed:bool)->void:
	var first:=next
	var on_road:bool=p[7]=="ground"
	if p[0]=="CA" and p[8]==3:whole_cake(p,clock)
	else:cargo_pose(p,clock)
	# The skeleton breaks up on impact and each bone lands on its own.
	if on_road and self.travel.slot==70:return
	if on_road or (missed and p[7]=="" and p[6]<0):
		CargoContact.align(sprites,first,next,ROAD_TOP if on_road else cargo_foot(p))

func contact_shadows(poses:Array)->void:
	for p in poses:
		if p[13] or p[7] in ["","water"]:continue
		var a:=deg_to_rad(p[5])
		var rx:float=(absf(cos(a))*p[3]+absf(sin(a))*p[4])*.5
		var y:=cargo_foot(p)
		if p[7]=="saucer" and not s.id in SAUCERS:dish(p[1],y,46)
		pic("coast/shadow",p[1],y+1,rx*2.25,clampf(rx*.23,5,15),0,.68)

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
		if tour_task=="late_cup":points.append(Vector2(gate+SAUCERS[s.id],s.floor_y))
	var rise:=4.0*sin(time*5)
	for point in points:
		var mark_y:float=point.y-(51 if s.id=="05" else 37)+rise
		pic("ui/heart_plate",point.x,mark_y,37,37)
		if tour_task in ["melody","duet"]:pic("fx/note",point.x,mark_y,24,24)
		else:pic("ui/arrow_right",point.x,mark_y,30,30,90)

# A miss stays unpainted. Keep the forecast in the view so nothing in
# braking, collision handling or scoring can read a colour back as a grade.
const BRAKE_COLORS:=[Color.TRANSPARENT,Color("#ff7124"),Color("#ffe52e"),Color("#21f486")]

static func brake_colors(road:BrakeRun,special:bool)->Image:
	var z:=road.zone
	if not z.classic:
		# Twenty equal texels put all four cuts exactly on their colour boundary.
		var colors:=Image.create(20,1,false,Image.FORMAT_RGBA8)
		for j in 20:colors.set_pixel(j,0,BRAKE_COLORS[DeliveryRules.grade((j+.5)/20.0-.5)])
		return colors
	var mode:="special" if special else "classic"
	var runs:Array=BrakeRatings.RUNS[mode+"/"+road.level.id]
	var span:=z.right-z.left
	# Eight texels per road pixel keep the boundary within 1/16 px even
	# with fractional strip widths. Never blend between adjacent runs.
	var width:=ceili(span*8)
	var row:=Image.create(width,1,false,Image.FORMAT_RGBA8)
	var column:=0
	for i in runs.size():
		var limit:=width
		if i+1<runs.size():
			# Put the cut halfway between the last wheel position of this
			# grade and the first of the next, including accelerating routes.
			var press:int=runs[i+1][0]
			var edge:=(z.center(press-1)+z.center(press))*.5+BrakeZone.AXLE
			limit=roundi(width*clampf((edge-z.left)/span,0,1))
		if limit>column:
			row.fill_rect(Rect2i(column,0,limit-column,1),BRAKE_COLORS[runs[i][1]])
		column=limit
	return row

# Screen-space strip on the street plane, fixed relative to the starting
# point even on a scrolling bus route. Reuse the same material every frame.
func paint_brake_mark(road:BrakeRun,braking:float,drive_frame:float)->void:
	if detail!=null:detail.hide()
	if road==null or road.crashed() or (elapsed>=0 and (braking<0 or road.precision<=0 or braking>=.22)):
		if brake_mark!=null:brake_mark.hide()
		return
	if brake_mark==null:
		# Preserve fractional wheel positions instead of snapping a UI control.
		brake_mark=Sprite2D.new()
		brake_mark.centered=false
		brake_mark.texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		brake_mark.material=ShaderMaterial.new()
		brake_mark.material.shader=preload("res://world/brake_mark.gdshader")
		add_child(brake_mark)
	var z:=road.zone
	var span:=z.right-z.left
	if marked_zone!=z:
		marked_zone=z
		brake_mark.texture=ImageTexture.create_from_image(brake_colors(road,highlight_order))
		brake_mark.material.set_shader_parameter("extent",Vector2(span,STRIP_HEIGHT))
	# Keep the entire strip opaque and pinned to the tyre contact line.
	# On a tap it responds as a single piece, then retracts into the curb.
	var height:=STRIP_HEIGHT
	if braking>=0:
		var punch:=1.0 if road.perfect else .63*road.precision
		height+=3.0*punch*smoothstep(0,.06,braking)
		height*=1.0-smoothstep(.06,.22,braking)
	brake_mark.show()
	brake_mark.position=Vector2(z.left+road_offset,ROAD_TOP)
	brake_mark.scale=Vector2(span/brake_mark.texture.get_width(),height)
	if not z.classic and span<BrakeDetail.LIMIT and height>.1:
		if detail==null:
			detail=BrakeDetail.new()
			add_child(detail)
		detail.show()
		detail.position=Vector2(z.focus+road_offset,ROAD_TOP+height)
		detail.scale.y=minf(1,height/STRIP_HEIGHT)
		detail.z_index=order+1
		detail.track(z,road.pressed_at if braking>=0 else drive_frame,BRAKE_COLORS)

func sky_key()->String:
	if self.travel.number:return self.travel.sky_key()
	return "coast/"+["noon","golden","blue"][Coast.hour(s.id)]

# High arcs can expose the area above the original canvas. Extend the
# clear top corner without stretching landmarks or duplicating the sun.
func extend_sky()->void:
	var key:=sky_key()
	var sky:Texture2D=self.travel.textures[key] if self.travel.number else texture_for(key)
	if sky_extension==null or sky_extension.atlas!=sky:
		sky_extension=PierArt.region(sky,Rect2(2,2,6,6))
	place(sky_extension,640,-144,1920,544)

func backdrop()->void:
	if self.travel.number:
		# Distant landmarks move more slowly than the kerb during flight.
		var sky_shift:=clampf(float(s.order%4)*19+pan*.07,0,168)
		pic(sky_key(),730-sky_shift,306,1460,612)
		for j in 5:pic("travel/verge",180+j*360-fposmod(.73*pan,360),536,360,152)
		pic("travel/road",640,666,1280,108)
		for j in 6:pic("world/lane_mark",63+289*j-fposmod(pan,289),689,117,6,0,.68)
		return
	var hour:=Coast.hour(s.id)
	var shift:=float(s.order%3)*44.0
	pic(sky_key(),705-clampf(shift+pan*.06,-20,145),301,1460,612)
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
		pic("coast/rail",-112+j*274-fposmod(.68*pan,274),549,275,85)
	var tint:=1.0 if hour<2 else .69
	pic("coast/palm",10-pan,449,247,291,0,1,tint)
	pic("pier/flowers",39-pan,568,294,62,0,1,tint)
	pic("world/curb",640,601,1280,24)
	pic("world/road",640,ROAD_TOP+ROAD_HEIGHT*.5,1280,ROAD_HEIGHT)
	for j in 6:pic("world/lane_mark",63+289*j-fposmod(pan,289),689,117,6,0,.7)

func building(left:float,right:float)->void:
	var path:String="districts/"+THEMES[s.district]+"/"
	var eaves:=first_sill-window_height-elevation-ROOF_CLEARANCE
	var height:=minf(70,eaves-4)
	var roof:=eaves-height*.29
	var middle:=(left+right)*.5
	pic("coast/shadow",middle,597,right-left+82,31,0,.46)
	if self.travel.number:
		var base:=600 if s.bus.is_empty() else 575
		pic("travel/house",middle,(roof+base)*.5,right-left,base-roof)
		pic("travel/roof",middle,eaves-height*.49,right-left+40,height*1.22)
		var start:=sill_y(s.rooms[0])+21
		var gap:=minf(98,base-start-29)
		if not s.bus.is_empty():
			gap=minf(gap,64)
			pic("van/brake_light",left+14,535,16,30)
		if gap>30:pic("travel/crest",middle,start+gap*.5,gap*3.6,gap)
		return
	if s.bus.is_empty():
		pic(path+"facade",middle,(roof+600)*.5,right-left,600-roof)
		var tiles:="pier/glaze" if s.district in [1,3,4] else "pier/clay"
		pic(tiles,middle,eaves-height*.5,right-left+41,height)
		if s.id=="35":
			pic("pier/music",middle+12,467,304,189)
		elif s.rooms.size()==1:paint_wall(left,right)
	else:
		pic("mech/bus_body",middle,(roof+580)*.5,right-left,580-roof)
		if s.id in SINGLE_DECKERS:
			# Stay between the sill and the painted stripe, in cabin coordinates.
			var start:=sill_y(s.rooms[0])+21
			var finish:=lerpf(roof,580,.80)-5
			var h:=minf(84,finish-start)
			var y:=(start+finish)*.5
			pic("mural/coach",middle,y,right-left-44,h)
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
	var variant:=maxi(0,Coast.STOPS.find(s.id)) if not s.id.begins_with("R") else s.order
	var key:String=PierArt.MURALS[variant%PierArt.MURALS.size()]
	if s.id=="23":key="groves"
	elif s.id in ["14","29"]:key="sunset"
	elif s.id=="38":key="sails"
	elif s.cargo.id=="CF":key="groves"
	elif s.cargo.id=="DU":key="shoal"
	elif s.cargo.id=="AQ":key="sails"
	elif s.cargo.id=="CA":key="meadow"
	elif s.id=="36":key="sails"
	var space:=minf(414,right-left-90)
	var center:=(left+right)*.5
	if s.id in ["30","03","15","47","49","R10"]:
		space=right-951
		center=right-24-space*.5
	var w:=minf(space,gap*2.0)
	pic("mural/"+key,center,top+gap*.5,w,w*.5,0,.87)
	if gap<123:return
	match variant%3:
		0:pic("pier/flowers",left+126,570,224,43)
		1:pic("pier/flowers",right-112,570,210,47)
		2:pic("coast/pot",left+52,555,64,76)
	if variant%2==0:pic("coast/pot",right-49,551,68,82)

# Sweep.fly and ContactSolver.slide place a load that misses the moving
# cart on a second surface exactly 32 units below it. Leave room for both.
const CART_DROP:=32.0

# Fit equal openings around the worktops independently of the catch
# volumes used by the simulation. R01 delivers to the lower apartment.
func plan_storeys()->void:
	var upper:Array=s.rooms[0]
	var lower:Array=s.rooms[0]
	for r in s.rooms:
		if r[1]<upper[1]:upper=r
		if r[1]>lower[1]:lower=r
	lowest_contact=lower[4]
	first_sill=upper[1]+upper[2]*.5
	if upper[0]==s.goal and not s.tray.is_empty():first_sill=maxf(first_sill,upper[4]+CART_DROP+8)
	floor_pitch=0
	elevation=0
	tank_drop=0
	window_height=first_sill-(upper[1]-upper[2]*.5)
	var floors:=s.rooms.size()
	if floors>1:
		first_sill=maxf(first_sill,upper[4]+22)
		var last:float=lower[1]+lower[2]*.5
		floor_pitch=maxf(164 if floors==3 else 208,(last-first_sill)/(floors-1))
		window_height=minf(194,floor_pitch-(32 if floors==3 else 40))
		# Leave 45+ pixels under the sill, or 24 above the bus tyres.
		var limit:=536.0 if floors==3 else 526.0
		if not s.bus.is_empty():limit=486
		var bottom:=first_sill+(floors-1)*floor_pitch
		elevation=maxf(0,bottom-limit)
		if lower[3]=="tank":
			# The tank and its cabinet share just over half a window.
			tank_drop=maxf(0,bottom-lowest_contact-window_height*.54)

func sill_y(r:Array)->float:
	var y:=first_sill
	for other in s.rooms:
		if other[1]<r[1]:y+=floor_pitch
	return y

func lintel_y(r:Array)->float:
	return sill_y(r)-window_height

# The facade, its targets and mechanisms share a vertical offset. Ease
# the load onto that plane before contact and back onto the street on a
# miss. Use the bottom of each rotating body, including separated tiers.
func flight_lift(seconds:float,foot:float)->float:
	var approach:=maxf(0,1.0-seconds/CROSSING_TIME)
	var lift:=elevation-tank_drop*smoothstep(lowest_contact-90,lowest_contact,foot)
	return lift*(1-approach*approach)*(1-smoothstep(lowest_contact,612,foot))

func display_poses(poses:Array)->Array:
	if elevation==0 and tank_drop==0:return poses
	var display:=poses.duplicate(true)
	for p in display:
		var angle:=deg_to_rad(p[5])
		var foot:float=p[2]+(absf(sin(angle))*p[3]+absf(cos(angle))*p[4])*.5
		p[2]-=flight_lift(elapsed,foot)
	return display

# A whole cake is 116 units tall including the berries. On a cart or
# aquarium the stack can be taller than the headroom. Keep its proportions
# and point of contact as it moves into the recess.
func whole_cake(p:Array,clock:float)->void:
	var foot:float=p[2]+p[4]*.5
	var zoom:=1.0
	for r in s.rooms:
		var support:float=r[4]+(tank_drop if r[3]=="tank" else 0.0)
		var headroom:=support-lintel_y(r)-6
		if headroom>=116:continue
		var distance:=absf(foot+elevation-support)
		var blend:=smoothstep(gate-135,gate,p[1])*(1-smoothstep(42,98,distance))
		zoom=minf(zoom,lerpf(1,headroom/116,blend))
	var save:=group
	var anchor:=Vector2(p[1],foot)
	group=group*Transform2D(0,Vector2.ONE*zoom,0,anchor*(1-zoom))
	cargo_pose(p,clock)
	group=save

static func residents(spec:LevelSpec,k:int)->Array:
	if k==0:
		if spec.cargo.id=="CA":return ["bride","groom"]
		if spec.id in SINGLE_DECKERS:return SINGLE_DECKERS[spec.id].riders
		if spec.id in WORKSHOPS:return [WORKSHOPS[spec.id]]
		return [PEOPLE[spec.route] if not spec.id.begins_with("R") else "neighbor"]
	match spec.id:
		"02":return ["guest","waiter"]
		"05":return ["guest" if k==1 else "chef"]
		"50":return ["barista" if k==1 else "neighbor"]
		"R01":return ["guest"]
	return ["tourist" if spec.id in ["27","30","42","12"] else "neighbor"]

const DISPLAY_WALLS:={
	"R01":"gallery_sea","R02":"library_gold","R03":"gallery_sea","R04":"library_blue",
	"R05":"gallery_rose","R06":"library_gold","R07":"gallery_sea","R08":"library_blue",
	"R09":"gallery_rose","R10":"gallery_rose",
}

func furnish(k:int,cy:float,h:float,open_room:bool)->void:
	var x:=window_center
	if self.travel.number:
		pic("travel/room",x,cy,window_width,h)
		var shelf:=Vector2(x-74,cy-h*.5+h*132/290)
		if decor.get(s.reply,false):souvenir(s.reply,shelf.x,shelf.y,true)
		else:
			# Source order and map order differ. Vary keepsakes on consecutive stops.
			pic(self.travel.shelf_key(),shelf.x,shelf.y-56,106,112)
		return
	if not s.bus.is_empty():
		pic("room/interior",x,cy,window_width,h)
		for j in 3:
			pic("mech/bus_window",x+96*(j-1),cy-h*.055,76,h*.445,0,1,.85)
		if k>0 and decor.get("R09",false):souvenir("R09",gate+8,cy+h*.145,true)
		return
	if s.rooms[k][3]=="water":
		pic("pier/pool_arch" if k==0 else "pier/pool_tile",x,cy,window_width,h)
		if k>0 and decor.get("R06",false):
			pic("cargo/duck/body",gate+1,cy-h*.255-14,35,30)
		return
	# The shelf is part of the background. Draw memorabilia behind the
	# residents and leave the delivery area free, even after a return visit.
	var link:=s.reply if not s.id.begins_with("R") else s.id
	var resolved:bool=decor.get(link,false) or (s.id==link and state.get("stars",0)>0)
	var display_room:=k==1 or s.rooms.size()==1
	var shelf_y:=cy-h*.5+h*104.0/205.0
	if s.id=="R01" and k==1:
		pic("pier/gallery_rose",x,cy,window_width,h)
		wedding_photo(gate+74,shelf_y)
		return
	if s.id.begins_with("R") or (display_room and resolved and s.rooms[k][3]!="tank"):
		pic("pier/"+DISPLAY_WALLS[link],x,cy,window_width,h)
		souvenir(link,gate+74,shelf_y,resolved)
		return
	if k==0 and s.cargo.id=="EG":
		pic("pier/breakfast",x,cy,window_width,h)
		wall_prop("pier/pans",86,cy-h*.35+35,110)
		return
	if k==0 and s.id in ["03","02","50"]:
		pic("pier/conservatory",x,cy,window_width,h)
		return
	if k==0 and s.id in WORKSHOPS:
		pic("pier/workshop",x,cy,window_width,h)
		return
	var key:="pier/open_" if open_room else "pier/"
	if s.id=="05":
		key="pier/wide_"+["rose","sea","kitchen"][k]
	else:
		var first:=s.order%4
		if s.cargo.id=="CA" or s.id=="46":first=0
		if s.cargo.id=="CF" or s.id in ["11","15"]:first=2
		if s.cargo.id=="PN":first=3
		if s.cargo.id=="AQ" or s.id in ["22","28"]:first=1
		key+=["rose","sea","cafe","music_room"][(first+k)%4]
	pic(key,x,cy,window_width,h)
	match key:
		"pier/sea":wall_prop("pier/clock",207,cy-h*.25,minf(64,h*.33))
		"pier/open_sea":wall_prop("pier/clock",211,cy-h*.25,minf(50,h*.33))
		"pier/wide_sea":wall_prop("pier/clock",381,cy-h*.18,60)
		"pier/music_room","pier/open_music_room":wall_prop("pier/vinyl",180,cy-h*.15,minf(68,h*.34))
		"pier/wide_kitchen":wall_prop("pier/wide_pans",173,cy-h*.5+44,290)

# Only the backdrop stretches with the opening. Round objects keep
# their native aspect, including the pair of pans on the kitchen rail.
func wall_prop(key:String,local_x:float,y:float,width:float)->void:
	var rect:Rect2=PierArt.WALL_PROPS[key]
	pic(key,gate+window_left+local_x,y,width,width/rect.size.aspect())

# Every pose shares the same hat-to-hip frame. Express position in local
# coordinates so a moving cabin translates all of its passengers together.
func people(who:String,seat:float,expression:String,bottom:float,mirror:=false)->void:
	var height:=RESIDENT_HEIGHT
	var width:=height*144.0/184.0
	var lean:=0.0
	if s.bus.is_empty():
		lean=1.6*sin(time*2+PierArt.PEOPLE.find(who))
		if expression=="joy" and celebrating:
			lean+=4*sin(age*14)*maxf(0,1-age*1.25)
	var anchor:=gate+clampf(seat+lean,window_left+width*.5,WINDOW_RIGHT-width*.5)
	if celebrating:faces.append(Vector2(anchor,bottom-elevation-height*.65))
	var key:="people/"+who+"/"+expression
	if self.travel.number:
		var variant:=(s.order+int(mirror)+int(seat==53))%4
		key="travel/"+str(variant)+expression
	pic(key,anchor,bottom-height*.5+1,-width if mirror else width,height)
	if not state.get("reply","").is_empty() and (who=="neighbor" or s.rooms.size()==1):
		pic("room/phone",anchor-height*.17,bottom-height*.55,height*.13,height*.19,-14)

# Shallow windows need a full-width apron, deep windows can show the legs.
const COUNTERS:=["room/table","pier/ledge","pier/cloth","pier/cafe_table","pier/worktop","pier/coach_table"]

func counter_style(thickness:float)->String:
	if self.travel.number:return "ride/deck" if thickness<14 else "travel/counter"
	if thickness<14:return "pier/ledge"
	if not s.bus.is_empty():return "pier/coach_table"
	if thickness>=34:return "room/table"
	if s.id=="03" or s.cargo.id in ["CF","PZ"]:return "pier/cafe_table"
	if s.cargo.id=="CA":return "pier/cloth"
	return "pier/worktop"

# Use one perspective for every size, from a saucer to a serving platter.
# Leave room for the shadow and foot below the contact point.
func dish(x:float,y:float,width:float)->void:
	var h:float=width/Art.ITEMS["room/dish"][2].aspect()
	pic("room/dish",x,y-h*.04,width,h)

func landing_spot(venue:String,aim:float,y:float)->void:
	var porcelain:=s.cargo.id in ["CA","CF","PZ"]
	if venue=="nest":
		if not s.tray.is_empty():basket(aim,y,133)
	elif self.travel.slot:
		place(self.travel.cells[self.travel.parcel.base],aim,y,144,128)
	elif porcelain:
		# Leave a gap for the fourth cup on the right.
		dish(aim,y,104 if s.id=="07" else 132)
	else:
		pic("pier/mat",aim,y+1,132,14)
	if s.relay.is_empty() and tour_task in ["target","bank"]:
		var size:=2*TourGoals.radius(s)
		var inlay_h:=clampf(size*.19,9,15) if porcelain else 9.0
		pic("pier/inlay",aim,y-(6 if porcelain else 3),size,inlay_h)

func basket(x:float,y:float,width:float)->void:
	var h:=width*46.0/230.0
	pic("travel/basket" if self.travel.number else "mech/nest",x,y+1,width,h)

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
		people(cast[0],218,expr,bottom)
		var xx:=gate+72
		floor_y+=tank_drop
		var shelf:=bottom-16
		var tank_h:=shelf-floor_y+5
		var tank_w:=tank_h*200/90
		pic("pier/cabinet",xx,(bottom+shelf)*.5,tank_w+12,bottom-shelf+3)
		pic("room/fish_tank",xx,(floor_y-3+shelf)*.5,tank_w,tank_h)
		var wave:=sin(time*1.7)
		var fish_x:=xx+7+wave*15
		pic("room/fish",fish_x,floor_y+tank_h*.42+wave*3,tank_h*.82,tank_h*.59,-wave*4)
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
		if cast.size()==2 and s.cargo.id=="CA":
			people(cast[1],220,expr,bottom)
			people(cast[0],-80 if s.id=="05" else -6,expr,bottom,true)
		else:
			var seat:=148.0 if k>0 and not s.bus.is_empty() else 216.0
			if s.id=="05":seat=aim-gate+116
			people(cast[0],seat,expr,bottom)
			if cast.size()==2:people(cast[1],53,expr,bottom)
		if k==0 and s.cargo.id=="AQ" and s.id!="R01" and not self.travel.slot:
			pic("room/bowl",gate+181,floor_y-25,64,51)
			var fish_x:=gate+181
			if response!=3:pic("room/fish",fish_x,floor_y-23,35,23)
			if s.id=="19" and s.relay.is_empty() and not "flip" in facts:pic("room/lamp",s.tx,floor_y-32,40,64)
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
		elif venue=="nest" and not is_moving:
			basket(middle,base_y,width)
		elif venue in ["water","net"]:
			pic("mech/"+venue,middle,base_y+(depth-cart_h)*.5,width,depth-cart_h)
		else:
			var thickness:=bottom-base_y
			pic(counter_style(thickness),middle,(base_y+bottom)*.5,width,thickness)
		if is_moving:
			pic("ride/deck" if self.travel.number else "mech/cart",aim,floor_y+10,154,20)
			for dx in [-52,52]:
				pic("travel/wheel" if self.travel.number else "van/wheel",aim+dx,base_y-8,16,16)
		if k==0 and s.belt>0:
			pic("mech/belt",middle,base_y+7,width,17)
			var progress:=fposmod(physical*s.belt/(width-64),1)
			pic("mech/belt_arrow",middle+(progress-.5)*(width-64),base_y+7,19,12,0,smoothstep(0,.1,minf(progress,1-progress)))
		if highlight_order and s.id=="05" and k==0:
			# The upper tier can land anywhere across the wide serving plate.
			dish(gate+SERVING_X,floor_y,156)
		elif venue=="water":
			if k==0:life_ring(aim,floor_y,pool_scale())
		elif k==0 or venue in ["plate2","plate3"]:
			landing_spot(venue,aim,floor_y)
		if k==0 and s.id in SAUCERS:
			dish(gate+SAUCERS[s.id],base_y,56)

func pool_scale()->float:
	# The inner radius of the painted ring is 54 at its native size.
	return TourGoals.radius(s)/54.0 if tour_task=="target" else 1.0

func life_ring(x:float,y:float,factor:=1.0)->void:
	pic("mech/ring",x,y,138*factor,38*factor)
	pic("pier/buoy",x,y,138*factor,38*factor)

func wedding_photo(x:float,y:float)->void:
	pic("pier/photo",x,y-28,83,56)
	pic("people/bride/joy",x-16,y-29,29,37)
	pic("people/groom/joy",x+14,y-29,29,37)

func souvenir(link:String,x:float,y:float,resolved:bool)->void:
	match link:
		"R01":
			if resolved:pic("room/fish_tank",x,y-23,91,46)
			else:pic("room/bowl",x,y-23,59,46)
			pic("room/fish",x,y-22,34,22)
		"R02":
			# Keep the four playable cups distinct from the souvenir.
			pic("coast/pot",x,y-27,46,54)
		"R03":
			if resolved:
				pic("cargo/tv/body",x,y-25,83,50)
				pic("world/cloud_b",x-5,y-30,39,18)
			else:pic("room/antenna",x,y-24,55,48)
		"R04":
			pic("pier/icebox",x,y-30,50,60)
			pic("cargo/fridge/magnet",x+3,y-21,19,19,-12)
		"R05":
			pic("room/umbrella",x,y-27,103,58)
			if resolved:pic("people/guest/joy",x+21,y-17,27,34)
		"R06":
			pic("cargo/duck/body",x,y-21,48,42)
			if resolved:life_ring(x,y-7,.47)
		"R07":
			pic("pier/songbook",x,y-28,88,56)
			for i in (3 if resolved else 1):
				pic("fx/note",x-19+i*21,y-28+4*sin(i*3.1),18,23)
		"R08":
			pic("pier/pulley",x,y-31,70,60)
			if resolved:pic("cargo/balloons/knot",x+11,y-13,39,26,-8)
		"R09":
			if resolved:
				dish(x,y-8,81)
				for i in 2:pic("cargo/pizza/slice",x-10+i*20,y-24,25,32,i*43-20)
			else:pic("pier/bench",x,y-24,102,48)
		"R10":wedding_photo(x,y)
	if resolved:pic("fx/glint",x+37,y-40,19,19)

# Only the striped edge is a bouncy surface. The shop sits behind it.
func awning_support(x:float,y:float,w:float,angle:float)->void:
	var slope:=tan(deg_to_rad(angle))
	if s.id=="03":
		pic("pier/coffee_bar",x,500,w-14,200)
		words("CAFÉ",x,549,97,28,true)
		dish(x-14,507,46)
		coffee_cup(x-14,490,25,34)
		return
	# One curved bracket reaches back to the masonry, even when the
	# projecting side of the awning lies well outside the facade.
	if y<528:
		var outer:=x-w*.5+9
		var wall:=maxf(facade_left+16,x+4)
		var upper:=y+(outer-x)*slope+11
		pic("pier/bracket",(outer+wall)*.5,upper+30+(wall-outer)*slope*.5,wall-outer,60,angle)
		return
	for side in [-1,1]:
		var dx:float=side*(w*.5-14)
		var start:=y+dx*slope+11
		if start<582:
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
					var top:=y+24
					pic("pier/booth",x,(top+598)*.5,w-16,598-top)
					pic("pier/kiosk_roof",x,y+15,w,30)
				else:
					pic("pier/records",x,499,160,197)
					pic("pier/canopy",x,y+16+deflect,w,32,f[4])
			elif kind=="pad":
				var start:=y+10
				# The ladder stays alongside the lower pool.
				var side:=s.id=="27"
				var support_x:=x-51 if side else x
				pic("pier/ladder",support_x,(start+598+elevation)*.5,83.0 if side else w*.9,598+elevation-start)
				pic("pier/board",x,y+9+deflect,w,18,f[4])
			else:
				awning_support(x,y,w,f[4])
				pic("mech/awning",x,y+12+deflect,w,24,f[4])
		"arm","bus","lift":
			if kind!="bus":
				pic("mech/cable",x,(y+elevation)*.5,4,y-elevation)
				pic("mech/hinge",x,y,29,29)
			pic("mech/"+("lift" if kind=="lift" else "beam"),x,y+(10 if kind=="lift" else -11),w,22)
			if kind=="lift":
				pic("mech/belt_arrow",x+w*.37,y+9,26,15)
				pic("mech/hinge",gate-10,s.floor_y,17,17)
		"fan":
			var hub:=Vector2(x+w*.5,y+float(f[6]))
			var pole:=hub.y+40
			pic("pier/fan_stand",hub.x,(pole+599+elevation)*.5,72,599+elevation-pole)
			pic("pier/fan_fork",hub.x,hub.y+17,86,60)
			pic("pier/fan_guard",hub.x,hub.y,74,74)
			pic("mech/fan",hub.x,hub.y,56,56,physical*250)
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
		"rail":
			# The shelf runs from the jamb to the exact cup-release edge.
			var anchor:=gate+window_left-2
			var edge:=x+w
			pic("pier/cafe_ledge",(edge+anchor)*.5,y+16,edge-anchor,32)
		"lip":
			if s.surface=="water":
				var lower:=sill_y(s.rooms[0])
				pic("pier/pool_step",x+w*.5,(y+lower)*.5,w,lower-y)
			else:pic("mech/lip",x+w*.5,y,w,12)
		"antenna":pic("room/antenna",x+w/2,y,w,74)
		"net":pic("mech/net",x,y+11,w,24)
		"canopy":pic("mech/awning",x+w/2,y+10,w,19)
		_:pic("mech/lip",x+w/2,y,w,12)

const STREAMERS:=["ff2858","ffde21","18f6d8","fffdf3","9462ff","85f642","ff812d"]
const CONFETTI_DURATION:=1.85

func finish_effects()->void:
	if celebrating and age<CONFETTI_DURATION:
		celebrate()
	# Don't freeze shell fragments or impact rays when physics comes to rest.
	var result_time:=age if state.has("hash") else 0.0
	for ev in state.get("events",[]):
		var dt:float=elapsed+result_time-ev[0]
		if dt<0 or dt>.38 or ev[1]=="crash":continue
		var contact:float=lowest_contact if ev[1]=="tank" else ev[3]
		group.origin.y=0.0 if ev[1]=="ground" else -flight_lift(ev[0],contact)
		if ev[1].begins_with("note"):
			pic("fx/note",ev[2],ev[3]-55-86*dt,40,40,9,1-dt*2)
		if ev[1]=="hatch" and not self.travel.slot:
			for j in [-1,1]:
				pic("cargo/egg/shell_"+("left" if j<0 else "right"),ev[2]+j*(26+165*dt),ev[3]-8-192*dt+525*dt*dt,25,21,j*310*dt,1-dt*2.6)
		if not self.travel.slot and ev[1] in ["swing","door"]:
			pic("cargo/fridge/magnet",ev[2]-120*dt,ev[3]+429*dt*dt,25,25,490*dt)
		if not self.travel.slot and ev[1]=="loose_cup":pic("cargo/coffee/lid",ev[2]+83*dt,ev[3]-161*dt+435*dt*dt,21,6,290*dt)
		if ev[4]<75 and ev[1] not in ["pop","detach","hatch"]:continue
		var key:="fx/crumb" if s.cargo.id=="CA" and self.travel.slot in [0,5] else "fx/impact_ray"
		if ev[1]=="water":key="fx/splash"
		for j in 5:
			var a:float=j*.85+1
			pic(key,ev[2]+sin(a)*(34+dt*152),ev[3]+cos(a)*44-dt*136+302*dt*dt,14,14,dt*230,1-dt*2.6)
	group.origin.y=0

func celebrate()->void:
	var n:=int(state.stars)
	var center:=clampf(s.target(physical),window_center-60,window_center+60)
	var top:=s.floor_y-elevation-16.0
	# Two fans frame the delivery. Keep most pieces clear of the receipt
	# on the left and shorten the arc above higher windows.
	var screen_x:=center+position.x
	var reach_left:=clampf(screen_x-623,210,432)
	var reach_right:=clampf(1276-screen_x,168,360)
	var headroom:=clampf(top-12,130,320)
	for j in 40+16*n:
		var side:=1.0 if j%2 else -1.0
		var reach:=reach_right if side>0 else reach_left
		# A short second spray follows the initial pop. All motion is a
		# function of time so pausing and replaying keep the same pattern.
		var t:=age-(0.0 if j%3 else .10+.012*(j%7))
		if t<0:continue
		# Use different strides along each axis so a burst fills the sky
		# instead of sending several strips along the same arc.
		var spread:=posmod(j*29,89)/88.0
		var lift:=posmod(j*37,91)/90.0
		var height:=headroom*(.24+.76*lift)
		var peak:=.32+.0026*posmod(j*29,93)
		var drift:=1.0-exp(-3.6*t)
		var start:=window_width*.39+posmod(j*7,29)
		var radius:=lerpf(start,lerpf(148.0-143.0*lift,reach,spread),drift)
		var x:=center+side*radius+drift*16*sin(7*t+j)
		var rise:=minf(t/peak,1.0)
		var y:=top-height*rise*(2.0-rise)
		var fall:=maxf(0,t-peak)
		y+=(283.0+posmod(j*17,173))*fall*fall
		var alpha:=1.0-smoothstep(1.13+.035*(j%8),CONFETTI_DURATION,age)
		# Let the residents' reactions show through the falling paper.
		for face in faces:
			alpha=minf(alpha,smoothstep(30,58,Vector2(x,y).distance_to(face)))
		var roll:=absf(cos(j*1.7+t*(6+j%6)))
		var w:=6.0+(8+j%6)*roll
		var h:=16.0+posmod(j*7,16)
		var piece:=pic("fx/confetti",x,y,w,h,137*j+side*t*(185+posmod(j*31,296)))
		piece.modulate=Color(STREAMERS[posmod(j*31,89)%STREAMERS.size()],alpha)
	if n==3 and age<1.0:
		for i in 8:
			var a:=float(i)*TAU/8
			var d:=58+108*sqrt(age)
			var r:=38+sin(i+age*18)*13
			pic("fx/glint",center+cos(a)*d,top-52+sin(a)*d*.74,r,r,age*134,1-smoothstep(.48,1,age))
