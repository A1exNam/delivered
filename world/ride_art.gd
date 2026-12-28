extends Node2D

# Props on the quayside. Tile origins lie on the centre of the top edge.
# Animate the material below the landing point, keeping the route readable.
const SHEET:=preload("res://art/pier/rides.svg")
enum Tile {PARASOL,GLOVE,ICE_CART,FIRE_ENGINE,SEAL,WEIGHT,PIANO,DRUM,
	HYDRANT,DOLPHIN,CANNON,BASKET,TARGET,BIN,PODIUM,CRATE}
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

func beach_ball(x:float,y:float,r:float,angle:float)->void:
	var pivot:=Vector2(x,y)+Vector2(-r*.21,-r*.22).rotated(angle)
	for i in 6:
		var shape:=PackedVector2Array([pivot])
		for j in 10:shape.append(Vector2(x,y)+Vector2.from_angle(angle+TAU*(i+j/9.0)/6.0)*r)
		draw_colored_polygon(shape,[GOLD,CREAM,CORAL,CREAM,TEAL,CREAM][i])
	dot(pivot.x,pivot.y,r*.19,CREAM)
	dot(pivot.x,pivot.y,r*.105,BLUE)
	draw_arc(Vector2(x,y),r*.84,-2.62,-1.92,12,Color(1,1,1,.65),r*.075,true)

func pool(x:float,w:float)->void:
	var left:=x-w*.5
	bar(left+3,FLOOR-20,w-6,20,BLUE)
	bar(left,FLOOR-33,w,21,TEAL)
	bar(left+3,FLOOR-32,w-6,11,LIGHT)
	draw_set_transform(Vector2(x,FLOOR-32),0,Vector2(1,17/w))
	dot(0,0,w*.5,LIGHT)
	dot(0,0,w*.44,Color("25b9d6"))
	draw_set_transform(Vector2.ZERO)
	for j in 3:
		var phase:=clock*3+j*5
		bar(left+w*(.16+.24*j)+3*sin(phase),FLOOR-34+cos(phase)*2,w*.17,4,CREAM)

func spray(x:float,y:float,age:float)->void:
	if age<0 or age>.62:return
	for j in 12:
		var side:=1 if j%2 else -1
		var u:=x+side*(18+age*(47+j*13))
		var v:=y-age*(138+j%5*45)+449*age*age
		if v>FLOOR:continue
		dot(u,v,(4+j%4)*(1-age),Color(CREAM if j%3==0 else LIGHT,1-age*age*2.5))

func fountain(x:float,top:float,base:float,age:float)->void:
	var pulse:=sin(PI*clampf(age/.31,0,1))
	for i in 5:
		var phase:=clock*7+i*2.3
		var spread:=(i-2)*(12+6*pulse)
		var from:=Vector2(x+(i-2)*4,base)
		var crest:=Vector2(x+spread,top+8+sin(phase)*5)
		draw_line(from,crest,Color("3bcddd"),15,true)
		dot(crest.x,crest.y,11,LIGHT)
		var stripe:=from.lerp(crest,fposmod(clock*1.7+.23*i,1.0))
		draw_line(stripe,stripe.lerp(crest,.34),Color("e2fffa"),4,true)
	for side in [-1,1]:
		for i in 5:
			var t:=fposmod(clock*1.6+i*.2,1.0)
			var y:=top+6-61*t+144*t*t
			if y<base:dot(x+side*(21+42*t),y,6-4*t,LIGHT)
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
	var r:=w*.45
	for side in [-1,1]:
		var post:float=x+side*r
		line(post,y-9,post+side*7,FLOOR-10,13,Color("9e573d"))
		line(post,y-9,post+side*7,FLOOR-16,6,Color("ffb263"))
		dot(post,y-8,9,Color("ffda8a"))
		for j in 3:bar(post-10,y+6*j,21,5,CREAM)
		dot(post,FLOOR-16,16,CORAL)
		dot(post,FLOOR-16,10,CREAM)
		dot(post,FLOOR-16,6,BLUE)
	var depth:=14.0+bend
	for i in 12:
		var a:=i/6.0-1
		var b:=a+1.0/6
		var end_a:=y-14+depth*(1-a*a)
		var end_b:=y-14+depth*(1-b*b)
		line(x+r*a,end_a,x+r*b,end_b+26*(1-b*b),3,LIGHT)
		line(x+r*b,end_b,x+r*a,end_a+26*(1-a*a),3,BLUE)
		line(x+r*a,end_a,x+r*b,end_b,5,CREAM)
		line(x+r*a,end_a+26*(1-a*a),x+r*b,end_b+26*(1-b*b),5,TEAL)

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
	for j in 3:
		var u:=x+(j-1)*w*.15
		draw_colored_polygon(PackedVector2Array([Vector2(u-8,top-12),Vector2(u+8,top-12),Vector2(u,top+3)]),GOLD)
		dot(u,top-15,9,[CORAL,CREAM,LIGHT][j])
		dot(u-3,top-18,3,CREAM)
	tile(Tile.ICE_CART,x,top,w)
	var radius:=w*.17
	var hub:=Vector2(x-w*.16,FLOOR-radius)
	dot(hub.x,hub.y,radius,INK)
	dot(hub.x,hub.y,radius-4,CREAM)
	for i in 4:
		var dir:=Vector2.from_angle(PI*i*.25+sin(clock*2.7))*(radius-4)
		draw_line(hub-dir,hub+dir,TEAL,3,true)
	dot(hub.x,hub.y,6,CORAL)

func fire_engine(x:float,y:float,w:float)->void:
	var width:=minf(158,w+16)
	var base:=FLOOR-width*.57
	tile(Tile.FIRE_ENGINE,x,base,width)
	var bottom:=Vector2(x-width*.27,base+width*.11)
	var top:=Vector2(x+width*.14,y+11)
	for side in [-1,1]:
		var shift:=Vector2(12*side,0)
		draw_line(bottom+shift,top+shift,INK,8,true)
		draw_line(bottom+shift,top+shift,CREAM,4,true)
	var steps:=maxi(2,roundi((bottom.y-top.y)/18))
	for j in steps:
		var p:=bottom.lerp(top,j/float(steps))
		line(p.x-12,p.y,p.x+12,p.y,4,GOLD)
	dot(bottom.x,bottom.y,10,INK)
	dot(bottom.x,bottom.y,5,CREAM)
	bar(x-w*.44,y,w*.88,19,CORAL)
	for i in 5:bar(x-w*.4+i*w*.17,y+2,w*.11,8,CREAM)
	dot(x+width*.17,base,6,BUTTER if sin(clock*12)>0 else CORAL)

func blower(x:float,y:float,w:float,age:float)->void:
	var r:=minf(w*.43,56)
	var hub:=y+r+18
	image("pier/fan_stand",x,(hub+26+FLOOR)*.5,65,FLOOR-hub-26)
	image("pier/fan_fork",x,hub+18,r*2.3,r*1.65)
	image("pier/fan_guard",x,hub,r*2,r*2)
	image("mech/fan",x,hub,r*1.58,r*1.58,clock*445)
	var force:=sin(PI*clampf(age/.41,0,1))
	for j in 7:
		var u:=fposmod(clock*1.42+j*.23,1.0)
		var dx:=x+(j%3-1)*r*.58
		var ty:=y+8-u*(83+77*force)
		var dir:=1 if j%2 else -1
		var c:=Color(CREAM if j%2 else LIGHT,.9*sin(PI*u))
		line(dx,ty+28,dx,ty,5,c)
		draw_arc(Vector2(dx+dir*7,ty),7,PI if dir==1 else 0.0,TAU if dir==1 else -PI,12,c,5,true)

func concert(x:float,y:float,w:float,drum:bool,age:float)->void:
	if drum:
		# A telescoping snare stand, with the three feet below its collar.
		var collar:=lerpf(y+w*.56,FLOOR,.55)
		line(x,y+w*.5,x,FLOOR-10,15,INK)
		line(x-2,y+w*.5,x-2,collar,6,LIGHT)
		for side in [-1,1]:
			var foot:float=x+side*w*.36
			line(x,collar,foot,FLOOR-10,10,INK)
			line(x,collar-1,foot,FLOOR-12,4,LIGHT)
			bar(foot-11,FLOOR-10,22,10,INK)
			line(x,y+w*.74,x+side*w*.29,y+w*.52,9,INK)
		bar(x-14,collar-4,28,11,GOLD)
		tile(Tile.DRUM,x,y,w)
		# The sticks flick up off the rim after contact.
		var strike:=sin(PI*clampf(age/.30,0,1))
		for side in [-1,1]:
			var pivot:=Vector2(x+side*w*.43,y+w*.40)
			var tip:=pivot+Vector2(-side*.19,-.36).rotated(side*.9*strike)*w
			draw_line(pivot,tip,INK,8,true)
			draw_line(pivot,tip,GOLD,4,true)
			dot(tip.x,tip.y,7,BUTTER)
			dot(pivot.x,pivot.y,7,ROSE)
			dot(pivot.x,pivot.y,4,CREAM)
	else:
		var shoulder:=y+w*.32
		var pivot:=lerpf(shoulder,FLOOR-7,.5)
		for side in [-1,1]:
			var foot:float=x+side*w*.35
			line(x-side*w*.35,shoulder,foot,FLOOR-7,13,INK)
			line(x-side*w*.35,shoulder,foot,FLOOR-7,5,LIGHT)
			bar(foot-15,FLOOR-11,30,11,INK)
		dot(x,pivot,13,INK)
		dot(x,pivot,7,GOLD)
		tile(Tile.PIANO,x,y,w)
		bar(x-w*.5,y,w,38,INK)
		var step:=(w-14)/11
		for j in 11:
			var key:=x-w*.5+7+step*j
			var played:=absf(j-5)<2 and age>=0 and age<.19
			draw_rect(Rect2(key,y+5,step-1,26),GOLD if played else CREAM)
			if j in [1,2,4,5,6,8,9]:draw_rect(Rect2(key-3,y+4,6,16),INK)
	music(x,y,age)

func spring(x:float,y:float,w:float,bend:float,age:float)->void:
	var size:=minf(w*.83,(FLOOR-y)*.57)
	var base:=FLOOR-minf(55,(FLOOR-y)*.25)
	var cap:=y+size*.87
	for i in 8:
		var a:=lerpf(cap,base,i/8.0)
		var b:=lerpf(cap,base,(i+1)/8.0)
		var side:=1 if i%2 else -1
		line(x-side*18,a,x+side*18,b,9,INK)
		line(x-side*18,a,x+side*18,b,4,LIGHT if i%2 else BLUE)
	pedestal(x,base,w*.88)
	var recoil:=sin(PI*clampf(age/.24,0,1))
	tile(Tile.GLOVE,x,y-14*recoil,size,1-bend*.013+recoil*.18)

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
	var dir:=1 if kind=="sling" else -1
	if kind=="vault":
		cannon(x,y,w,bounce,age)
		return
	if kind=="sling":
		# The fork telescopes out of the pavement once the return stroke starts.
		var r:=minf(w*.41,(FLOOR-y)*.39)
		var pivot:=y+r*1.43
		line(x,pivot,x,FLOOR-8,23,INK)
		line(x,pivot,x,FLOOR-8,14,GOLD)
		bar(x-33,FLOOR-12,66,12,INK)
		for side in [-1,1]:
			var fork:float=x+r*side
			line(x,pivot,fork,y-8,17,INK)
			line(x,pivot,fork,y-8,10,GOLD)
			dot(fork,y-8,12,ROSE)
			dot(fork,y-8,7,CORAL)
			line(fork,y-8,x+13*bounce,y+5-26*bounce,8,INK)
		bar(x-22+13*bounce,y-26*bounce,44,12,TEAL)
		return
	# A swinging pinball flipper with a pivot on the outside of the bend.
	var hinge:=x-dir*w*.32
	line(hinge,y+12,hinge,FLOOR-19,16,INK)
	line(hinge,y+12,hinge,FLOOR-19,8,BLUE)
	bar(hinge-24,FLOOR-42,48,32,BLUE)
	bar(hinge-30,FLOOR-20,60,20,INK)
	for i in 3:dot(hinge-12+12*i,FLOOR-29,4,BUTTER if u>0 else CORAL)
	var tip:=x+dir*w*.44
	line(hinge,y+18,tip,y+3+10*(1-u)-37*bounce,27,CORAL)
	dot(hinge,y+18,24,ROSE)
	dot(hinge,y+18,16,CREAM)
	dot(hinge,y+18,10,BLUE)
	dot(tip,y+3+10*(1-u)-37*bounce,14,CORAL)
	line(hinge+dir*20,y+13,tip,y+8-35*bounce,5,BUTTER)

func station(kind:String,x:float,y:float,w:float,age:float)->void:
	var bend:=sin(PI*clampf(age/.18,0,1))*8.0
	var left:=x-w*.5
	var top:=y+bend
	var h:=FLOOR-top
	match kind:
		"roof":
			image("pier/booth",x,top+h*.5+6,w-14,h-12)
			image("pier/kiosk_roof",x,top+14,w,28)
		"shade":
			line(x,y+15,x,FLOOR-10,10,Color("9e573d"))
			line(x-1,y+15,x-1,FLOOR-10,5,Color("ffb263"))
			bar(x-26,FLOOR-14,52,14,BLUE)
			tile(Tile.PARASOL,x,top,w,1-bend*.016)
		"steel":
			var size:=minf(w,h)
			var bottom:=top+size*.94
			if bottom<FLOOR-6:tile(Tile.CRATE,x,bottom-7,w*.93,(FLOOR-bottom+7)/(w*.53))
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
			line(x-17*dir,-2,x,top+22,7,INK)
			line(x-17*dir+2,-2,x+2,top+22,2,BLUE)
			draw_arc(Vector2(x,top+2),14,0,TAU,22,INK,7,true)
			tile(Tile.WEIGHT,x,top,size,1,.05*dir)
		"lift":
			var bottom:=top+w*.47
			for i in 2:
				var a:=lerpf(bottom,FLOOR-10,i*.5)
				var b:=lerpf(bottom,FLOOR-10,i*.5+.5)
				line(x-42,a,x+42,b,12,BLUE)
				line(x+42,a,x-42,b,12,TEAL)
				dot(x,(a+b)*.5,9,INK)
				dot(x,(a+b)*.5,5,GOLD)
			bar(x-55,FLOOR-14,110,14,INK)
			tile(Tile.CRATE,x,top,w*.84)
			bar(left,bottom,w,14,INK)
			bar(left,bottom,w,6,GOLD)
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
			var base:=FLOOR-size*.69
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
			dot(flame.x,flame.y,6+sin(clock*16)+bend*.61,GOLD)
			dot(flame.x,flame.y+1,4+bend*.21,CREAM)
		"bubble":
			pool(x,w*.72)
			bubble(x,y,minf(w*.46,(FLOOR-y-32)*.5),age)
		"cups":
			var size:=minf(w,(h-18)*.9)
			var radius:=(h-size*.92-9)*.5
			pool(x,w)
			tile(Tile.SEAL,x,FLOOR-size*.92-9,size)
			beach_ball(x,top+radius,radius,.15*sin(clock*2)+bend*.063)
			spray(x,FLOOR-40,age)
		"net":elastic(x,y,w,bend)
		"spring":spring(x,top,w,bend,age)
		"turn","sling","vault":launch_pad(kind,x,top,w,age)
		"belt":
			for side in [-1,1]:
				var foot:float=x+side*w*.32
				line(x-side*w*.32,top+25,foot,FLOOR-12,7,TEAL)
				line(foot,top+20,foot,FLOOR-7,10,BLUE)
				bar(foot-15,FLOOR-10,30,10,INK)
			image("mech/belt",x,top+15,w,30)
			for side in [-1,1]:
				var cx:float=x+side*(w*.5-13)
				var angle:=clock*5
				dot(cx,top+15,13,INK)
				dot(cx,top+15,9,TEAL)
				line(cx-6*cos(angle),top+15-6*sin(angle),cx+6*cos(angle),top+15+6*sin(angle),4,CREAM)
			for j in 4:
				image("mech/belt_arrow",left+30+(w-60)*fposmod(clock*.53+j*.25,1.0),top+14,14,12)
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
	var h:=FLOOR-y
	match kind:
		"switch":
			var r:=w*.38
			var base:=y+39
			# A push button on a striped crossing bollard.
			line(x,base,x,FLOOR-16,42,INK)
			for i in range(ceili((h-62)/22)):
				var v:=base+20+i*22
				line(x-15,v,x+15,v-9,11,GOLD)
			bar(x-32,FLOOR-25,64,15,BLUE)
			bar(x-42,FLOOR-14,84,14,INK)
			draw_set_transform(Vector2(x,base),0,Vector2(1,(39-19*fired)/r))
			dot(0,0,r,color)
			draw_arc(Vector2.ZERO,r*.76,-2.61,-1.7,16,CREAM,7,true)
			draw_set_transform(Vector2.ZERO)
			bar(x-w*.48,base-6,w*.96,14,INK)
			signal_lamp(x,lerpf(base,FLOOR-18,.5),open)
		"lever":
			# Open A-frame and two seats let the player see the seesaw tip.
			var pivot:=y+24
			var angle:=deg_to_rad(13-26*fired)
			for side in [-1,1]:
				var foot:float=x+side*w*.36
				line(x,pivot,foot,FLOOR-8,16,INK)
				line(x,pivot,foot,FLOOR-8,7,TEAL)
				bar(foot-14,FLOOR-11,28,11,INK)
			image("mech/beam",x,pivot-1,w,18,rad_to_deg(angle))
			for side in [-1,1]:
				var seat:float=x+side*w*.37
				var v:float=pivot-17+side*w*.37*sin(angle)
				bar(seat-w*.13,v,w*.26,13,color)
				bar(seat-w*.1,v+2,w*.2,4,CREAM)
			signal_lamp(x,pivot,open)
		"domino":
			var ledge:=y+44
			for side in [-1,1]:
				var leg:float=x+side*w*.34
				line(leg,ledge,leg,FLOOR,13,Color("904357"))
				line(leg-3,ledge,leg-3,FLOOR,5,Color("d7794c"))
				line(leg,ledge+62,x,ledge,9,Color("904357"))
				bar(leg-12,FLOOR-10,24,10,INK)
			bar(x-w*.5,ledge,w,22,Color("904357"))
			bar(x-w*.5,ledge,w,9,GOLD)
			signal_lamp(x,ledge+13,open)
			for j in 5:
				var f:=smoothstep(.028*j,.028*j+.074,age)
				draw_set_transform(Vector2(x+w*(j*.168-.415),y+44),1.39*f)
				draw_rect(Rect2(-8,-44,17,44),INK)
				draw_rect(Rect2(-7,-44,14,42),CREAM)
				line(-7,-23,7,-23,2,INK)
				dot(0,-34,3,ROSE)
				for k in 2:dot(-3+k*6,-16+k*9,2.4,INK)
				draw_set_transform(Vector2.ZERO)
