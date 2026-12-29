extends Node2D

# Props on the quayside. Tile origins lie on the centre of the top edge.
# Animate the material below the landing point, keeping the route readable.
const SHEET:=preload("res://art/pier/rides.svg")
enum Tile {PARASOL,GLOVE,ICE_CART,FIRE_ENGINE,SEAL,WEIGHT,PIANO,DRUM,
	HYDRANT,DOLPHIN,CANNON,BASKET,TARGET,BIN,PODIUM,CRATE,
	LADDER_BASKET,FLIPPER,BELL,PINWHEEL}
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

var clock:float

# The renderer lives longer than a route. Reset the colours and filtering
# when the existing TravelArt object switches back to the original pier.
var travel:TravelArt
var district:=-1
var outline:=INK
var enamel:=BLUE
var edge:=GOLD
var gleam:=LIGHT
var accent:=TEAL
var shade:=ROSE
var liquid:=Color("32cbdf")
var foam:=Color("acf8eb")

func use_art(art:TravelArt)->void:
	travel=art
	if district==art.number:return
	district=art.number
	texture_filter=TEXTURE_FILTER_LINEAR_WITH_MIPMAPS if district else TEXTURE_FILTER_PARENT_NODE
	var palette:Array=TravelArt.Cuts.PALETTES[district-1] if district else [INK,ROSE,BLUE,LIGHT,GOLD,TEAL]
	outline=palette[0]
	shade=palette[1]
	enamel=palette[2]
	gleam=palette[3]
	edge=palette[4]
	accent=palette[5]
	liquid=Color(["32cbdf","20b9c9","10a699","3fcbf0","f6f7ff","63f4e4","ff7b32","fd649e","69ceff","ff7135"][district])
	foam=liquid.lightened(.61) if district else Color("acf8eb")
	if district==4:foam=Color("bfddfa")
	if district in [6,9]:foam=Color("ffe16d")

# Rides use a normalized pivot (centre of top edge unless otherwise specified).
func part(key:String,x:float,y:float,w:float,h:float,angle:=0.0,ax:=.5,ay:=0.0)->void:
	var region:Texture2D=travel.textures["ride/"+key]
	draw_set_transform(Vector2(x,y),angle)
	draw_texture_rect(region,Rect2(-ax*w,-ay*h,w,h),false)
	draw_set_transform(Vector2.ZERO)

func tile(id:int,x:float,y:float,w:float,squash:=1.0,angle:=0.0,visible_part:=1.0)->void:
	var region:=Rect2((id%4)*320,floori(id/4.0)*320,320,320*visible_part)
	draw_set_transform(Vector2(x,y),angle)
	draw_texture_rect_region(SHEET,Rect2(-w*.5,0,w,w*squash*visible_part),region)
	draw_set_transform(Vector2.ZERO)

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

func ellipse(x:float,y:float,rx:float,ry:float,color:Color)->void:
	draw_set_transform(Vector2(x,y),0,Vector2(1,ry/rx))
	dot(0,0,rx,color)
	draw_set_transform(Vector2.ZERO)

# Rotate a full cell around a hinge expressed in the SVG's 160-unit grid.
func pivot_tile(id:int,at:Vector2,pivot:Vector2,w:float,angle:float)->void:
	var origin:=at+(Vector2(80,0)-pivot).rotated(angle)*w/160.0
	tile(id,origin.x,origin.y,w,1.0,angle)

func beach_ball(x:float,y:float,r:float,angle:float)->void:
	if district>0:
		part("orb",x,y,r*2,r*2,angle,.5,.5)
		return
	var pivot:=Vector2(x,y)+Vector2(-r*.21,-r*.22).rotated(angle)
	for i in 6:
		var shape:=PackedVector2Array([pivot])
		for j in 10:shape.append(Vector2(x,y)+Vector2.from_angle(angle+TAU*(i+j/9.0)/6.0)*r)
		draw_colored_polygon(shape,[GOLD,CREAM,CORAL,CREAM,TEAL,CREAM][i])
	dot(pivot.x,pivot.y,r*.19,CREAM)
	dot(pivot.x,pivot.y,r*.105,BLUE)
	draw_arc(Vector2(x,y),r*.84,-2.62,-1.92,12,Color(1,1,1,.65),r*.075,true)

func pool(x:float,w:float)->void:
	# Back wall, water and a continuous inflated rim.
	var rim:=FLOOR-30
	bar(x-w*.5+4,rim+8,w-8,22,BLUE)
	bar(x-w*.5,rim,w,18,TEAL)
	ellipse(x,rim+2,w*.5,13,TEAL)
	ellipse(x,rim,w*.5,11,LIGHT)
	ellipse(x,rim,w*.435,7,Color("219fc8"))

func spray(x:float,y:float,age:float)->void:
	if age<0 or age>.58:return
	for side in [-1,1]:
		for i in 3:
			var speed:=270-68*i
			var velocity:=Vector2(side*(72+52*i),870*age-speed)
			var point:=Vector2(x+side*14,y)+Vector2(velocity.x,435*age-speed)*age
			if point.y>FLOOR-6:continue
			var size:=(6-i)*(1-smoothstep(.22,.58,age))
			var color:=CREAM if i==1 else (foam if district>0 else LIGHT)
			var tail:=point-velocity.normalized()*size*1.6
			draw_line(point,tail,color,size*1.65,true)
			dot(point.x,point.y,size,color)

func fountain(x:float,top:float,base:float,age:float)->void:
	var pulse:=sin(PI*clampf(age/.31,0,1))
	var h:=base-top
	var water:=liquid
	var shine:=foam if district>0 else LIGHT
	var lip:=top+13+sin(clock*6)*2
	var width:=minf(24,h*.28)+5*pulse
	# A narrow throat opens into a crest. The two outer streams spill
	# back over the sides instead of hanging in parallel above the nozzle.
	var shape:=PackedVector2Array()
	var sheen:=PackedVector2Array()
	for i in 13:
		var u:=i/12.0
		var axis:=x+sin(u*6-clock*4)*u*3
		var y:=lerpf(base,lip,u)
		var r:=width*(.58-.18*sin(PI*u)+.42*u*u*u)
		shape.append(Vector2(axis-r,y))
		shape.insert(0,Vector2(axis+r,y))
		if i>1 and i<11:sheen.append(Vector2(axis-r*.55,y))
	draw_colored_polygon(shape,water)
	draw_polyline(sheen,shine,4,true)
	for side in [-1,1]:
		var phase:float=clock*5+side
		var reach:=minf(38,h*.46)+pulse*5+3*sin(phase)
		var fall:=clampf(h*.40,35,39)*(1+.2*sin(phase))
		var curl:=PackedVector2Array()
		for j in 13:
			var t:=j/12.0
			curl.append(Vector2(x+side*(reach*t+3),lip+12-54*t+fall*1.6*t*t))
		draw_polyline(curl,water,10,true)
		draw_polyline(curl.slice(3,10),shine,4,true)
		dot(curl[-1].x,curl[-1].y,5,water)
		var drop:=fposmod(clock*2.1+side*.24,1.0)
		var end:=curl[-1]+Vector2(side*(5+drop*12),10+drop*(19+drop*47))
		if end.y<base-4:ellipse(end.x,end.y,3.8,5.8,Color(water,1-drop))
	ellipse(x,lip+3,width+4,12,water)
	ellipse(x-width*.43,lip,width*.69,10,foam)
	ellipse(x+width*.39,lip-3,width*.64,12,foam)
	spray(x,top,age)

func bubble(x:float,y:float,r:float,age:float)->void:
	if age>=0:
		spray(x,y+r*.48,age)
		if age<.19:draw_arc(Vector2(x,y+r),r+91*age,0,TAU,36,Color(CREAM,1-age/.19),5,true)
		return
	var center:=Vector2(x,y+r)
	dot(x,y+r,r,Color("69f3ef66"))
	draw_arc(center,r,0,TAU,40,LIGHT,4,true)
	draw_arc(center,r-.5,.2,1.84,20,Color("ffbfe1"),6,true)
	draw_arc(center,r*.78,-2.8,-1.7,16,CREAM,7,true)
	dot(x+r*.49,y+r*.47,r*.13,CREAM)
	dot(x+r*.6,y+r*.8,r*.07,CREAM)
	for i in 4:
		var t:=fposmod(clock*.45+i*.25,1.0)
		var side:=1 if i%2 else -1
		var p:=Vector2(x+side*r*(.61+.28*t)+5*cos(clock+i),lerpf(FLOOR-32,y+r,t))
		draw_arc(p,7+i,0,TAU,16,Color(LIGHT,.87*sin(PI*t)),2,true)

func music(x:float,y:float,age:float)->void:
	if age<0 or age>.62:return
	for side in [-1,1]:
		image("fx/note",x+side*(40+97*age),y-136*age-9*sin(9*age),29,33,side*19,1-smoothstep(.33,.6,age))

func pedestal(x:float,top:float,w:float)->void:
	# Tapered sides and a hem make this a circus plinth even at low heights.
	var h:=FLOOR-top
	tile(Tile.PODIUM,x,top,w,h/(w*.61))

func elastic(x:float,y:float,w:float,bend:float)->void:
	var r:=w*.41
	var anchor:=y-12
	for side in [-1,1]:
		var post:float=x+side*r
		var foot:float=post+side*4
		if district>0:
			part("column",post,anchor,38,FLOOR-anchor-4)
			part("foot",post,FLOOR-23,60,23)
			continue
		line(post,anchor,foot,FLOOR-9,14,Color("9e573d"))
		line(post-2,anchor,foot-2,FLOOR-9,7,Color("ffb263"))
		dot(post,anchor,8,Color("ffda8a"))
		line(foot,FLOOR-27,foot,FLOOR-10,21,enamel)
		bar(foot-16,FLOOR-13,32,13,outline)
	# The top cord stays taut between the posts. The lower cord sags
	# with it and the same mesh stretches when the parcel hits.
	var upper:=PackedVector2Array()
	var lower:=PackedVector2Array()
	for i in 9:
		var u:=i*.25-1
		var height:=anchor+(12+bend)*(1-u*u)
		upper.append(Vector2(x+r*u,height))
		lower.append(Vector2(x+r*u,height+5+19*(1-u*u)))
		if i>0:
			draw_line(upper[i-1],lower[i],enamel,3,true)
			draw_line(lower[i-1],upper[i],gleam,3,true)
	draw_polyline(lower,accent,5,true)
	draw_polyline(upper,CREAM,6,true)
	for side in [-1,1]:
		bar(x+side*r-10,anchor-3,20,10,edge if district>0 else CORAL)

func gelato(x:float,y:float,w:float,bend:float)->void:
	var top:=FLOOR-w*.63
	var depth:=(37.0-bend)*w/120
	for side in [-1,1]:
		var post:float=x+side*w*.31
		line(post,top+5,post,y+14,8,INK)
		line(post-1,top+5,post-1,y+14,3,LIGHT)
	# The rounded canopy has a scalloped edge that compresses on contact.
	for j in 7:
		var tint:=TEAL if j%2==0 else CREAM
		var a:=w*(j/7.0-.5)
		var b:=a+w/7
		draw_colored_polygon(PackedVector2Array([Vector2(x+a*.72,y),Vector2(x+b*.72,y),
			Vector2(x+b,y+depth),Vector2(x+a,y+depth)]),tint)
		dot(x+(a+b)*.5,y+depth,w/14,tint.darkened(.1))
	bar(x-w*.4,y,w*.8,7,TEAL)
	# Lidded tubs on the counter, with the flavour sign on the cart itself.
	for side in [-1,1]:
		var center:float=x+side*w*.135
		bar(center-4,top-13,8,9,INK)
		bar(center-w*.12,top-9,w*.24,12,BLUE)
		bar(center-w*.11,top-9,w*.22,5,LIGHT)
	tile(Tile.ICE_CART,x,top,w)
	var radius:=w*.17
	var hub:=Vector2(x-w*.16,FLOOR-radius)
	dot(hub.x,hub.y,radius,INK)
	dot(hub.x,hub.y,radius-4,CREAM)
	for i in 4:
		var dir:=Vector2.from_angle(PI*i*.25+RelayLayout.TRAVEL.cart*sin(clock*2.7)/radius)*(radius-4)
		draw_line(hub-dir,hub+dir,TEAL,3,true)
	dot(hub.x,hub.y,6,CORAL)

func fire_engine(x:float,y:float,w:float)->void:
	var width:=minf(158,w+16)
	var base:=FLOOR-width*.57
	var bottom:=Vector2(x-width*.27,base+width*.11)
	var top:=Vector2(x+w*.12,y+w*.33)
	# Straight rungs bridge both rails and the ladder seats in the basket.
	for side in [-1,1]:
		var shift:=Vector2(13*side,0)
		draw_line(bottom+shift,top+shift,INK,9,true)
		draw_line(bottom+shift,top+shift,CREAM,4,true)
	var steps:=maxi(3,roundi((bottom.y-top.y)/17))
	for j in range(1,steps):
		var p:=bottom.lerp(top,j/float(steps))
		line(p.x-11,p.y,p.x+11,p.y,5,GOLD)
	tile(Tile.FIRE_ENGINE,x,base,width)
	dot(bottom.x,bottom.y,10,INK)
	dot(bottom.x,bottom.y,5,GOLD)
	tile(Tile.LADDER_BASKET,x,y,w)
	var lamp_x:=x+width*.21
	bar(lamp_x-8,base-6,16,8,CORAL if sin(clock*10)<0 else BUTTER)
	bar(lamp_x-10,base,20,4,INK)

func blower(x:float,y:float,w:float,age:float)->void:
	var r:=minf(w*.43,56)
	var hub:=y+r+18
	image("pier/fan_stand",x,(hub+26+FLOOR)*.5,65,FLOOR-hub-26)
	image("pier/fan_fork",x,hub+18,r*2.3,r*1.65)
	image("pier/fan_guard",x,hub,r*2,r*2)
	image("mech/fan",x,hub,r*1.58,r*1.58,clock*445)
	gusts(x,y,r,age)

func gusts(x:float,y:float,r:float,age:float)->void:
	var force:=sin(PI*clampf(age/.41,0,1))
	for j in 3:
		var u:=fposmod(clock*.89+j*.32,1.0)
		var side:=j-1
		var reach:=(57+48*force)*(1.4 if j==1 else 1.0)
		var start:=Vector2(x+side*r*.28,y+15-reach*u)
		var path:=PackedVector2Array()
		for i in 13:
			var t:=i/12.0
			path.append(start+Vector2(side*r*.29*t+5*sin(TAU*t+u*3),-46*t))
		draw_polyline(path,Color(CREAM,.93*sin(PI*u)),5,true)

func concert(x:float,y:float,w:float,drum:bool,age:float)->void:
	if drum:
		# A telescoping snare stand, with the three feet below its collar.
		var collar:=lerpf(y+w*.56,FLOOR,.55)
		line(x,y+w*.5,x,FLOOR-10,14,INK)
		line(x-1,y+w*.5,x-1,collar,6,LIGHT)
		for side in [-1,1]:
			var foot:float=x+side*w*.36
			line(x,collar,foot,FLOOR-7,10,INK)
			line(x,collar-1,foot,FLOOR-9,4,LIGHT)
			bar(foot-11,FLOOR-10,22,10,INK)
			line(x,y+w*.69,x+side*w*.32,y+w*.52,9,INK)
		bar(x-14,collar-4,28,11,GOLD)
		tile(Tile.DRUM,x,y,w)
		# A ripple spreads across the skin where the parcel struck.
		if age>=0 and age<.27:
			var u:=age/.27
			ellipse(x,y+w*.09,w*(.10+.32*u),w*(.025+.04*u),Color(CREAM,1-u))
	else:
		var shoulder:=y+w*.31
		var pivot:=lerpf(shoulder,FLOOR-7,.5)
		for side in [-1,1]:
			var foot:float=x+side*w*.35
			line(x-side*w*.35,shoulder,foot,FLOOR-7,13,INK)
			line(x-side*w*.35,shoulder,foot,FLOOR-7,5,LIGHT)
			bar(foot-15,FLOOR-11,30,11,INK)
		dot(x,pivot,12,INK)
		dot(x,pivot,6,GOLD)
		tile(Tile.PIANO,x,y,w)
		var step:=w*.85/10
		for j in 10:
			var key:=x-w*.425+step*j
			var played:=j in [3,5,7] and age>=0 and age<.19
			draw_rect(Rect2(key,y+w*.055,step-1,w*(.16 if played else .19)),GOLD if played else CREAM)
			if j in [1,2,4,5,6,8,9]:
				draw_rect(Rect2(key-step*.3,y+w*.05,step*.54,w*.12),INK)
	music(x,y,age)

func spring(x:float,y:float,w:float,bend:float,age:float)->void:
	var size:=minf(w*.83,(FLOOR-y)*.57)
	var base:=FLOOR-minf(55,(FLOOR-y)*.25)
	var recoil:=sin(PI*clampf(age/.24,0,1))
	var scale_y:=1-bend*.013+recoil*.18
	var cap:=y-14*recoil+size*scale_y*.89
	var radius:=size*.17
	helix(x,cap,base,radius,roundi((FLOOR-y+bend)*.017))
	pedestal(x,base,w*.88)
	tile(Tile.GLOVE,x,y-14*recoil,size,scale_y)

func helix(x:float,cap:float,base:float,radius:float,revolutions:int)->void:
	# A continuous helix held at both ends by the sockets. Keep the
	# number of turns fixed throughout compression and rebound.
	var turns:=clampi(revolutions,2,6)
	var points:=PackedVector2Array()
	for i in range(turns*16+1):
		var angle:=TAU*i/16.0
		var height:=lerpf(cap,base,i/(turns*16.0))
		points.append(Vector2(x-radius*cos(angle),height))
	draw_polyline(points,outline,9,true)
	draw_polyline(points,enamel,4,true)
	for turn in turns:
		draw_polyline(points.slice(turn*16+8,turn*16+17),gleam,4,true)
	bar(x-radius-4,base-5,radius*2+8,11,outline)
	bar(x-radius-3,cap-5,radius*2+6,10,outline)

func cannon(x:float,y:float,w:float,recoil:float,age:float)->void:
	# The muzzle is the contact surface. Keep the carriage on the ground.
	var radius:=w*.31
	var axle:=FLOOR-radius
	var size:=minf(w*1.22,FLOOR-y)
	var angle:=.21-.11*recoil
	var rise:=axle-y-9*recoil
	var center:=x-rise*tan(angle)
	tile(Tile.CANNON,x,y+9*recoil,size,rise/(size*.76*cos(angle)),angle)
	draw_set_transform(Vector2(x,y+9*recoil+3),angle,Vector2(1,.17))
	dot(0,0,size*.41,CORAL)
	dot(0,0,size*.34,INK)
	draw_set_transform(Vector2.ZERO)
	bar(center-42,axle-24,98,31,INK)
	bar(center-37,axle-20,88,11,GOLD)
	for side in [-1,1]:
		var hub:float=center+side*w*.27+13
		dot(hub,axle,radius,INK)
		dot(hub,axle,radius-6,CORAL)
		dot(hub,axle,radius-12,ROSE)
		for j in 6:
			var end:=Vector2(hub,axle)+Vector2.from_angle(j*TAU/6+recoil*.35)*(radius-10)
			line(hub,axle,end.x,end.y,5,GOLD)
		dot(hub,axle,12,INK)
		dot(hub,axle,7,BUTTER)
	if age>=0 and age<.52:
		var t:=age/.52
		for i in 5:
			var spread:=(i-2)*(10+26*t)
			var lift:=t*(98-14*absi(i-2))
			var d:=(27+11*(i%2))*(1+t)
			image("fx/puff",x+spread+lift*.2,y-lift,d,d,17*i,1-t*t)

func launch_pad(kind:String,x:float,y:float,w:float,age:float)->void:
	var u:=smoothstep(0,.15,age)
	var bounce:=sin(PI*clampf(age/.22,0,1))
	if kind=="vault":
		cannon(x,y,w,bounce,age)
		return
	if kind=="sling":
		# The fork telescopes out of the pavement once the return stroke starts.
		var r:=minf(w*.41,(FLOOR-y)*.39)
		var pivot:=y+r*1.43
		line(x,pivot,x,FLOOR-8,20,outline)
		line(x,pivot,x,FLOOR-8,10,edge)
		line(x,FLOOR-32,x,FLOOR-10,32,outline)
		bar(x-18,FLOOR-34,36,8,accent)
		bar(x-33,FLOOR-12,66,12,outline)
		for side in [-1,1]:
			var fork:float=x+r*side
			line(x,pivot,fork,y-8,17,outline)
			line(x,pivot,fork,y-8,10,edge)
			dot(fork,y-8,12,shade)
			dot(fork,y-8,7,gleam if district>0 else CORAL)
			line(fork,y-8,x+13*bounce,y+5-26*bounce,8,outline)
		bar(x-15,pivot-7,30,12,outline)
		bar(x-22+13*bounce,y-26*bounce,44,12,accent)
		if district>0:
			part("deck",x+13*bounce,y-26*bounce,52,15)
			part("foot",x,FLOOR-32,84,32)
		return
	# A swinging pinball flipper with a pivot on the outside of the bend.
	var hinge:=x+w*.30
	line(hinge,y+20,hinge,FLOOR-10,23,outline)
	line(hinge-2,y+20,hinge-2,FLOOR-10,11,enamel)
	line(hinge,FLOOR-37,hinge,FLOOR-10,34,outline)
	bar(hinge-19,FLOOR-41,38,9,accent)
	bar(hinge-27,FLOOR-13,54,13,outline)
	var tilt:=.065+.08*u+.43*bounce
	if district>0:
		part("flipper",hinge,y+w*.19,w,w*.36,tilt,.806,.48)
		part("foot",hinge,FLOOR-34,87,34)
	else:pivot_tile(Tile.FLIPPER,Vector2(hinge,y+w*.19),Vector2(128,36),w,tilt)

func conveyor(x:float,y:float,w:float,age:float)->void:
	var half:=w*.31
	var speedup:=smoothstep(0,.35,age)
	for side in [-1,1]:
		var foot:float=x+side*half
		line(foot,y+66,x,y+23,9,accent)
		line(foot,y+19,foot,FLOOR-5,13,outline)
		line(foot-1,y+19,foot-1,FLOOR-6,6,enamel)
		bar(foot-15,FLOOR-11,30,11,outline)
	if district>0:
		for side in [-1,1]:
			part("column",x+side*half,y+20,38,FLOOR-y-26)
			part("foot",x+side*half,FLOOR-23,56,23)
	bar(x-w*.5,y,w,34,outline)
	bar(x-w*.5+5,y+5,w-10,24,enamel)
	for side in [-1,1]:
		var cx:float=x+side*(w*.5-17)
		var axle:=Vector2(cx,y+17)
		dot(cx,y+17,12,accent)
		var slit:=Vector2.from_angle(clock*4.5+speedup*2.7)*7
		draw_line(axle-slit,axle+slit,CREAM,4,true)
	# One belt splice travels along the top run, then returns underneath.
	var u:=fposmod(clock*.72+speedup*.44,2.0)
	var pos:=(1-absf(1-u))*(w-48)
	bar(x-w*.5+17+pos,y if u<1 else y+29,14,5,gleam)
	image("mech/belt_arrow",x,y+17,23,16)

func station(kind:String,x:float,y:float,w:float,age:float)->void:
	var bend:=sin(PI*clampf(age/.18,0,1))*8.0
	var left:=x-w*.5
	var top:=y+bend
	var h:=FLOOR-top
	match kind:
		"roof":
			# Keep the sign below the eaves, even on a short booth.
			image("pier/booth",x,top+h*.5+12,minf(w-14,h*.57),h-24)
			image("pier/kiosk_roof",x,top+14,w,28)
		"shade":
			line(x,y+15,x,FLOOR-10,10,Color("9e573d"))
			line(x-1,y+15,x-1,FLOOR-10,5,Color("ffb263"))
			bar(x-26,FLOOR-14,52,14,enamel)
			tile(Tile.PARASOL,x,top,w,1-bend*.016)
		"steel":
			var size:=minf(w,h)
			var bottom:=top+size*.94
			# Stack short crates instead of stretching one tall enough to reach the lid.
			var count:=maxi(1,roundi((FLOOR-bottom)/(w*.53)))
			var height:=(FLOOR-bottom+3)/count
			for j in count:
				tile(Tile.CRATE,x,FLOOR-height*(j+1),w*.93,height/(w*.535))
			tile(Tile.BIN,x,top,size)
			if age>0 and age<.48:
				var u:=age/.48
				for side in [-1,1]:
					var py:=top-sin(u*PI)*64
					image("fx/glint",x+side*size*.48,py,22*(1-u),28*(1-u),age*360)
		"board":
			image("pier/ladder",x-w*.16,top+h*.5+5,w*.66,h-10)
			image("pier/board",x,top+10,w,20,bend*.56)
		"cart":gelato(x,top,w,bend)
		"truck":fire_engine(x,top,w)
		"fan":blower(x,y,w,age)
		"crane":
			var dir:=sin(3.4*clock)
			var size:=minf(141.0,w)
			line(x-17*dir,-2,x,top+22,7,outline)
			line(x-17*dir+2,-2,x+2,top+22,2,enamel)
			draw_arc(Vector2(x,top+2),14,0,TAU,22,outline,7,true)
			tile(Tile.WEIGHT,x,top,size,1,.05*dir)
		"lift":
			var bottom:=top+w*.47
			for i in 2:
				var a:=lerpf(bottom,FLOOR-10,i*.5)
				var b:=lerpf(bottom,FLOOR-10,i*.5+.5)
				line(x-42,a,x+42,b,12,enamel)
				line(x+42,a,x-42,b,12,accent)
				dot(x,(a+b)*.5,9,outline)
				dot(x,(a+b)*.5,5,edge)
			for side in [-1,1]:
				dot(x+side*42,(bottom+FLOOR-10)*.5,7,outline)
			bar(x-55,FLOOR-14,110,14,outline)
			tile(Tile.CRATE,x,top,w*.84)
			bar(left,bottom,w,14,outline)
			bar(left,bottom,w,6,edge)
		"keys","drum":concert(x,top,w,kind=="drum",age)
		"ball":
			# One big ball on a ring or on the surface of a fountain.
			var radius:=minf(w*.43,(h-20)*.50)
			var surface:=top+radius*1.72
			fountain(x,surface,FLOOR-16,age)
			pool(x,w)
			beach_ball(x,top+radius,radius,.14*sin(clock*2)+bend*.065)
		"jet":
			var size:=minf(125,h*.71)
			var base:=FLOOR-size*.73
			fountain(x,top,base+6,age)
			tile(Tile.HYDRANT,x,base,size)
		"dolphin":
			var size:=minf(w,h)
			var jump:=smoothstep(-.46,0,age)*(1.0-smoothstep(0,.52,age))
			var body:=lerpf(FLOOR-size*.84+5*sin(clock*4),top,jump)
			tile(Tile.DOLPHIN,x,body,size,1,.04*sin(clock*5),minf(1,(FLOOR-body-9)/size))
			pool(x,w)
			spray(x,FLOOR-42,age+.45 if age<0 else age-.27)
		"airship":
			var size:=minf(w,h)
			var sway:=.025*sin(clock*2)
			if age>0:sway+=.19*sin(age*12)*exp(-age*3)
			var scale_y:=1-bend*.012
			tile(Tile.BASKET,x,top,size,scale_y,sway)
			var flame:=Vector2(x,top)+Vector2(0,size*.77*scale_y).rotated(sway)
			dot(flame.x,flame.y,6+sin(clock*16)+bend*.61,edge)
			dot(flame.x,flame.y+1,4+bend*.21,CREAM)
		"bubble":
			pool(x,w*.72)
			bubble(x,y,minf(w*.46,(FLOOR-y-32)*.5),age)
		"cups":
			var size:=minf(w,(h-32)*.85)
			var radius:=(h-size*.91-26)*.5
			tile(Tile.SEAL,x,top+radius*2,size)
			pool(x,w)
			beach_ball(x,top+radius,radius,.15*sin(clock*2)+bend*.063)
			spray(x,FLOOR-40,age)
		"net":elastic(x,y,w,bend)
		"spring":spring(x,top,w,bend,age)
		"turn","sling","vault":launch_pad(kind,x,top,w,age)
		"belt":conveyor(x,top,w,age)
		"switch","lever","domino":trigger_pad(kind,x,y,w,age)
		_:assert(false,"Unknown obstacle "+kind)

# The gate and its trigger share the same stop / go signal.
func signal_lamp(x:float,y:float,open:bool)->void:
	dot(x,y,19,INK)
	dot(x,y,14,TEAL if open else CORAL)
	if open:
		line(x-7,y,x-2,y+5,4,CREAM)
		line(x-4,y+5,x+7,y-6,4,CREAM)
	else:bar(x-9,y-3,18,6,CREAM)

func trigger_pad(kind:String,x:float,y:float,w:float,age:float)->void:
	var fired:=smoothstep(0,.1,age)
	var open:=smoothstep(0,RelayLayout.GATE_OPEN_TIME,age)>.9
	var color:=TEAL if open else CORAL
	match kind:
		"switch":
			var r:=w*.38
			var base:=y+39
			# A push button on a striped crossing bollard.
			line(x,base,x,FLOOR-16,42,outline)
			for v in [base+26,FLOOR-43]:
				line(x-19,v+5,x+19,v-5,11,edge)
			bar(x-32,FLOOR-25,64,15,enamel)
			bar(x-42,FLOOR-14,84,14,outline)
			if district>0:
				part("column",x,base,99,FLOOR-base-12)
				part("foot",x,FLOOR-41,107,41)
			# The cap slides into the housing, with its lower half hidden.
			var cap:=base-39+19*fired
			bar(x-r+4,cap+7,r*2-8,base-cap,color.darkened(.22))
			bar(x-r,cap,r*2,base-cap-3,color)
			bar(x-r+14,cap+5,r*.86,5,CREAM)
			bar(x-w*.45,base-6,w*.9,15,outline)
			bar(x-w*.33,base+6,w*.66,8,enamel)
			signal_lamp(x,lerpf(base,FLOOR-18,.5),open)
		"lever":
			# Open A-frame and two seats let the player see the seesaw tip.
			var pivot:=y+24
			var angle:=deg_to_rad(13-26*fired)
			for side in [-1,1]:
				var foot:float=x+side*w*.36
				line(x,pivot,foot,FLOOR-8,16,outline)
				line(x,pivot,foot,FLOOR-8,7,accent)
				bar(foot-14,FLOOR-11,28,11,outline)
				if district>0:part("foot",foot,FLOOR-23,59,23)
			draw_set_transform(Vector2(x,pivot),angle)
			bar(-w*.5,-9,w,18,outline)
			bar(-w*.5,-9,w,8,edge)
			for side in [-1,1]:
				var seat:float=side*w*.35
				bar(seat-w*.14,-19,w*.28,13,color)
			draw_set_transform(Vector2.ZERO)
			signal_lamp(x,pivot,open)
		"domino":
			var ledge:=y+44
			for side in [-1,1]:
				var leg:float=x+side*w*.34
				if district>0:
					part("column",leg,ledge,43,FLOOR-ledge-4)
					part("foot",leg,FLOOR-24,62,24)
					continue
				line(leg,ledge,leg,FLOOR,13,Color("904357"))
				line(leg-3,ledge,leg-3,FLOOR,5,Color("d7794c"))
				line(leg,ledge+62,x,ledge,9,Color("904357"))
				bar(leg-12,FLOOR-10,24,10,outline)
			bar(x-w*.5,ledge,w,22,outline if district>0 else Color("904357"))
			bar(x-w*.5,ledge,w,9,edge)
			signal_lamp(x,ledge+13,open)
			for j in 5:
				var f:=smoothstep(.028*j,.028*j+.074,age)
				draw_set_transform(Vector2(x+w*(j*.168-.415),y+44),1.39*f)
				draw_rect(Rect2(-8,-44,17,44),outline)
				draw_rect(Rect2(-7,-44,14,42),CREAM)
				line(-7,-23,7,-23,2,outline)
				dot(0,-34,3,shade)
				for k in 2:dot(-3+k*6,-16+k*9,2.4,outline)
				draw_set_transform(Vector2.ZERO)
