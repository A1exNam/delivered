extends "res://world/ride_actors.gd"

# All coordinates are in the route's physical space. Only the body under
# the landing edge is variable in height. Wheels, ornaments and actors use
# fixed proportions, even on a short stand or a fully extended lift.
func footing(x:float,w:float)->void:
	var h:=w*56/144
	part("foot",x,FLOOR-h,w,h)

func stand(x:float,top:float,w:float)->void:
	part("column",x,top,w,FLOOR-top-6)
	footing(x,w*1.52)

func deck(x:float,y:float,w:float,angle:=0.0)->void:
	part("deck",x,y,w,w*28/144,angle)

func hinge_pin(x:float,y:float,r:float)->void:
	dot(x,y,r,self.shade)
	dot(x,y,r*.42,CREAM)

func wheel(x:float,y:float,r:float,angle:float)->void:
	draw_set_transform(Vector2(x,y),angle)
	draw_texture_rect(self.travel.textures["travel/wheel"],Rect2(-r,-r,r*2,r*2),false)
	draw_set_transform(Vector2.ZERO)

func booth(x:float,y:float,w:float)->void:
	var cap:=w*.5
	var height:=minf(FLOOR-y-cap*.46,w*1.21)
	var foot:=y+cap*.46+height
	if foot<FLOOR-3:
		# A raised kiosk gets a staircase, not a stretched shop front.
		var count:=ceili((FLOOR-foot)/18)
		var rise:=(FLOOR-foot)/count
		for i in count:
			var width:=w*(1.0-i*.32/count)
			draw_rect(Rect2(x-width*.5,FLOOR-rise*(i+1),width,rise+1),self.shade)
			draw_rect(Rect2(x-width*.5,FLOOR-rise*(i+1),width,rise*.46),self.enamel)
		footing(x,w*1.1)
	part("booth",x,foot-height,w*.89,height)
	part("awning" if self.travel.slot==82 else "canopy",x,y,w,cap)

func stall(x:float,y:float,w:float)->void:
	var r:=w*.16
	var counter:=FLOOR-r*1.6
	var stock_top:=counter-w*.68
	for side in [-1,1]:
		var post:float=x+side*w*.32
		line(post,y+w*.16,post,counter,9,self.enamel)
	part("chest",x,counter-w*.46,w*.95,w*.56)
	part("stock",x,stock_top,w*.85,w*.38)
	part("canopy",x,y,w,w*.5)
	for side in [-1,1]:
		wheel(x+side*w*.29,FLOOR-r,r,x/r)

func scissors(x:float,top:float,bottom:float,w:float)->void:
	var count:=maxi(1,roundi((bottom-top)/80))
	for i in count:
		var a:=lerpf(top,bottom,float(i)/count)
		var b:=lerpf(top,bottom,float(i+1)/count)
		for side in [-1,1]:
			var span:float=side*w*.31
			line(x-span,a,x+span,b,12,self.enamel if side==1 else self.edge)
			hinge_pin(x+span,b,7)
		hinge_pin(x,(a+b)*.5,9)

# Align the top of each illustration with its working surface. Only a
# short plinth or pole fills the remaining distance to the pavement.
func underlay(key:String,x:float,y:float,w:float)->void:
	var size:=minf(FLOOR-y,w)
	var gap:=FLOOR-y-size
	if gap>0:
		stand(x,y+size*.75,size*.64)
	part(key,x,y,size,size)

# A pair of timber braces meets the body below the centre of mass.
# Their feet stay planted as the parcel compresses the drum skin.
func trestle(x:float,seat:float,w:float)->void:
	var foot_y:=FLOOR-9
	var joint:=lerpf(seat,foot_y,.47)
	var timber:=Color("914235")
	var lacquer:=Color("c7422e")
	var brass:=Color("ffb536")
	for side in [-1,1]:
		var foot:float=x+side*w*.32
		var post:float=x-side*w*.25
		var tint:=timber if side==-1 else lacquer
		line(post,seat,foot,foot_y,14,tint)
		bar(foot-18,foot_y-6,36,14,timber)
		bar(foot-13,foot_y-10,26,8,lacquer)
	bar(x-w*.37,seat-7,w*.74,15,timber)
	bar(x-w*.34,seat-10,w*.68,9,lacquer)
	dot(x,joint,10,brass)
	dot(x,joint,4,Color("fff0b0"))
	for side in [-1,1]:
		var pin:float=x+side*w*.26
		dot(pin,seat,3.8,brass)

func instrument(x:float,y:float,w:float,age:float,is_drum:bool,repeated:bool)->void:
	var strike:=sin(PI*clampf(age/.25,0,1))
	var height:=w*(.78 if is_drum else .5)
	var base:=y+height*(.84 if is_drum else .64)
	if is_drum and self.district==1:
		trestle(x,y+height*(1.0-.09*strike)*.89,w)
	elif repeated and not is_drum:
		# A second keyboard in one relay is carried by a musician.
		underlay("balancer",x,base-9,w*.96)
	elif repeated or (self.district==8 and not is_drum):
		for side in [-1,1]:
			stand(x+side*w*.29,base-18,w*.31)
		deck(x,base-7,w*.93)
	elif not is_drum:
		var join:=base-17 if self.district==7 or self.travel.slot in [61,70,96] else base-8
		underlay("stage",x,join,w*1.1)
		if self.district==7:deck(x,base-6,w*.87)
	elif self.district==3:
		underlay("giant",x,base-4,w*.94)
	else:
		# The goblet's foot narrows below the skin. Support that foot,
		# not the wider head, and let the rim overlap the socket.
		var socket:=base-17
		stand(x,socket,w*.51)
		bar(x-w*.23,socket,w*.46,14,self.shade)
	var instrument_key:="drum" if is_drum else "keys"
	if repeated:
		instrument_key="congas" if is_drum else ("gong" if self.travel.slot in [57,96] else "pipes")
	part(instrument_key,x,y,w,height*(1-.09*strike))
	if strike>0:
		for i in 3:
			var dx:=(i-1)*w*.27
			var lift:=strike*(18 if i%2 else 10)
			ellipse(x+dx,y-lift,5*strike,3*strike,self.edge)
	music(x,y,age)

func district_fan(x:float,y:float,w:float,age:float)->void:
	var r:=w*.455
	var hub:=y+r+6
	if self.district in [2,4]:
		underlay("balancer" if self.district==4 else "stage",x,hub+r-6,w*.92)
	else:
		stand(x,hub,w*.4)
	dot(x,hub,r,self.shade)
	var spin:=clock*3.1+smoothstep(0,.64,age)*4.2
	part("rotor",x,hub,r*1.93,r*1.93,spin,.5,.5)
	gusts(x,y,r,age)

func leap(x:float,y:float,w:float,age:float)->void:
	var up:=smoothstep(-.46,0,age)*(1.0-smoothstep(0,.52,age))
	var size:=minf(w,FLOOR-y)
	var pool_y:=FLOOR-w*.34
	var now:=lerpf(FLOOR-size+3*sin(clock*4),y,up)
	var turn:=.09*sin(clock*3)*(1-up)
	if up>0:turn+=.29*sin(PI*clampf(age*2,-1,1))
	# Water and back rim first. The bird is in front of the water surface,
	# with just a small ripple at the waterline in front of its feet.
	part("basin",x,FLOOR-w*.39,w,w*.39)
	var waterline:=FLOOR-w*.245
	var section:Texture2D=self.travel.textures["ride/jumper"]
	var ratio:=clampf((waterline-now)/size,0,1)
	turn*=smoothstep(.72,1.0,ratio)
	draw_set_transform(Vector2(x,now),turn)
	draw_texture_rect_region(section,Rect2(-size*.5,0,size,size*ratio),
		Rect2(0,0,section.get_width(),section.get_height()*ratio))
	draw_set_transform(Vector2.ZERO)
	if ratio<1.0:
		var ripple:=w*.29*smoothstep(1.0,.91,ratio)
		ellipse(x,waterline,ripple,3.8,self.foam)
	spray(x,pool_y,age+.45 if age<0 else age-.27)

func pearl(x:float,y:float,w:float,age:float)->void:
	var size:=minf(w*.91,FLOOR-y-31)
	# A bubble wand stands in its own short neck.
	bar(x-w*.18,FLOOR-20,w*.36,20,self.shade)
	draw_set_transform(Vector2(x,FLOOR-21),0,Vector2(1,.35))
	draw_arc(Vector2.ZERO,w*.29,0,TAU,32,self.edge,7,true)
	draw_set_transform(Vector2.ZERO)
	if age<0:
		part("bubble",x,y,size,size,.05*sin(clock*2))
		for i in 4:
			var u:=fposmod(clock*.53+i*.25,1)
			var dx:=size*(.32+.17*u)*(1 if i%2 else -1)
			var center:=Vector2(x+dx+4*sin(clock*3+i),lerpf(FLOOR-29,y+size*.5,u))
			draw_arc(center,6+i,0,TAU,20,Color(self.foam,.92*sin(PI*u)),2,true)
	elif age<.63:
		if age<.19:draw_arc(Vector2(x,y+size*.5),size*.5+85*age,0,TAU,38,Color(self.foam,1-age/.19),5,true)
		spray(x,y+size*.27,age)

func turret(x:float,y:float,w:float,age:float)->void:
	var recoil:=sin(PI*clampf(age/.23,0,1))
	var angle:=.25-recoil*.12
	var height:=FLOOR-y-w*.25
	var center:=x-sin(angle)*height
	# The barrel is a tree trunk in the jungle, split basalt in the caldera.
	part("column",x,y,w*1.22,height,angle)
	var axle:=FLOOR-w*.24
	bar(center-w*.36,axle-20,w*.87,28,self.outline)
	for side in [-1,1]:wheel(center+side*w*.245+10,axle,w*.24,recoil*.34)
	draw_set_transform(Vector2(x,y+3),angle,Vector2(1,.2))
	dot(0,0,w*.43,self.edge)
	dot(0,0,w*.32,self.outline)
	draw_set_transform(Vector2.ZERO)
	if age>=0 and age<.52:
		var t:=age/.52
		for i in 5:
			var spread:=(i-2)*(10+26*t)
			var lift:=t*(98-14*absi(i-2))
			var d:=(27+11*(i%2))*(1+t)
			image("fx/puff",x+spread+lift*.2,y-lift,d,d,17*i,1-t*t)

func route_station(kind:String,x:float,y:float,w:float,age:float,repeated:bool)->void:
	if self.district<=0:
		super.station(kind,x,y,w,age)
		return
	var bend:=sin(PI*clampf(age/.18,0,1))*8.0
	var top:=y+bend
	var h:=FLOOR-top
	if kind=="spring" or (kind=="lift" and self.district==3 and self.travel.slot!=31) or (kind=="fan" and self.district==8 and not repeated):
		rising_actor(x,top,w,age)
		return
	if self.district==7 and kind=="ball":
		juggle_planet(x,top,w,bend/8.0)
		return
	if self.district==6 and kind=="switch":
		winding_neck(x,top,w,bend/8.0)
		signal_lamp(x,FLOOR-22,smoothstep(0,RelayLayout.GATE_OPEN_TIME,age)>.9)
		return
	match kind:
		"roof":
			if self.district==1 and self.travel.slot!=17:
				underlay("stage",x,top+w*.21,w*.95)
				part("canopy",x,top,w,w*.5)
			elif self.district==7:underlay("stage",x,top,w*1.06)
			else:booth(x,top,w)
		"shade":
			stand(x,top+w*.17,w*.33)
			if self.district==7:
				part("weight",x,top,w,w*.86)
			else:part("awning",x,top,w,w*.5)
		"steel":
			cargo_tower(x,top,FLOOR,w)
		"board":
			stand(x-w*.19,top+9,w*.52)
			line(x-w*.19,top+76,x+w*.33,top+10,10,self.edge)
			deck(x,top,w,bend*.012)
		"cart":
			if self.district in [1,4]:convey(x,top,w,age)
			else:stall(x,top,w)
		"truck":convey(x,top,w,age)
		"crane":
			var swing:=sin(3.4*clock)
			var size:=minf(w,h)
			line(x-17*swing*(1-CEILING/top),CEILING,x,top+4,6,self.outline)
			draw_arc(Vector2(x,top),10,0,TAU,22,self.outline,5,true)
			part("weight",x,top,size,size*.86,swing*.06)
		"lift":
			if self.district in [4,6,8,9]:
				underlay("stage",x,top,w*1.09)
				return
			var rail:=top+w*.455
			scissors(x,rail+8,FLOOR-11,w)
			deck(x,FLOOR-16,w*.89)
			# A scissor lift carries a padded seat, distinct from stacked freight.
			bar(x-w*.35,top+8,w*.7,w*.43,self.shade)
			bar(x-w*.42,top,w*.84,w*.23,self.enamel)
			bar(x-w*.27,top+w*.27,w*.54,w*.06,self.edge)
			deck(x,rail,w)
		"fan":district_fan(x,y,w,age)
		"keys","drum":instrument(x,top,w,age,kind=="drum",repeated)
		"airship":
			var sway:=.046*sin(clock*2)
			if age>0:sway+=.2*sin(age*12)*exp(-age*3)
			part("airship",x,top,w,w*(1-bend*.012),sway)
		"jet":district_jet(x,top,w,age)
		"ball":
			var radius:=minf(w*.43,(h-40)*.46)
			var lip:=FLOOR-w*.22
			bar(x-w*.33,lip,w*.66,FLOOR-lip,self.shade)
			ellipse(x,lip,w*.42,w*.09,self.enamel)
			fountain(x,top+radius*1.75,lip,age)
			bar(x-w*.22,lip,w*.44,7,self.edge)
			beach_ball(x,top+radius,radius,.14*sin(clock*2)+bend*.065)
		"dolphin":leap(x,top,w,age)
		"bubble":pearl(x,y,w,age)
		"cups":
			var size:=minf(w,(h-34)*.73)
			var radius:=(h-size-28)*.5
			bar(x-w*.38,FLOOR-24,w*.76,24,self.shade)
			bar(x-w*.46,FLOOR-32,w*.92,14,self.edge)
			part("balancer",x,top+radius*2,size,size)
			part("balance",x,top+radius,2*radius,2*radius,.09*sin(clock*2)+bend*.035,.5,.5)
		"net":elastic(x,y,w,bend)
		"vault":turret(x,top,w,age)
		"turn":
			launch_pad(kind,x,top,w,age)
			if self.district==8:
				part("foot",x+16,FLOOR-64,163,64)
				part("foot",x-18,FLOOR-41,103,41)
		"sling":lyre(x,top,w,age)
		"belt":conveyor(x,top,w,age)
		"switch","lever","domino":trigger_pad(kind,x,y,w,age)
		_:assert(false,"Unknown obstacle "+kind)
