class_name ArtLayer
extends Node2D

const BOLD=preload("res://text/fonts/Outfit-ExtraBold.ttf")
const INK:=Color("182e4b")
const DISPLAY=preload("res://text/fonts/Outfit-Black.ttf")
const EXTRAS:={
	"pier/bay":preload("res://art/pier/bay.png"),
	"coast/title":preload("res://art/coast/title.png"),
	"coast/blue":preload("res://art/coast/blue.png"),
	"coast/burst":preload("res://art/coast/burst.png"),
	"coast/golden":preload("res://art/coast/golden.png"),
	"coast/gull":preload("res://art/coast/gull.png"),
	"coast/noon":preload("res://art/coast/noon.png"),
	"coast/rail":preload("res://art/coast/rail.png"),
	"coast/shadow":preload("res://art/coast/shadow.png"),
	"coast/trim":preload("res://art/coast/trim.png"),
}
var sprites:Array[Sprite2D]=[]
var labels:Array[Label]=[]
var next:=0
var written:=0
var group:=Transform2D.IDENTITY
var order:=0
var van_skin:=0
var driver_skin:=0
var travel:=TravelArt.new()

func begin() -> void:
	next=0
	written=0
	order=0
	group=Transform2D.IDENTITY

func end() -> void:
	for i in range(next,sprites.size()):sprites[i].visible=false
	for i in range(written,labels.size()):labels[i].visible=false

static func texture_for(key:String)->Texture2D:
	if PierArt.TEXTURES.has(key):return PierArt.TEXTURES[key]
	if EXTRAS.has(key):return EXTRAS[key]
	return Art.ITEMS[key][0]

# All dimensions are game units. Texture resolution can be replaced independently.
func pic(key:String,x:float,y:float,w:float,h:float,deg:=0.0,alpha:=1.0,shade:=1.0) -> Sprite2D:
	if next==sprites.size():
		var created:=Sprite2D.new()
		sprites.append(created)
		add_child(created)
	var item:=sprites[next]
	next+=1
	order+=1
	item.z_index=order
	item.visible=true
	var tex:Texture2D=travel.textures[key] if travel.textures.has(key) else texture_for(key)
	if item.texture!=tex:
		item.texture=tex
		item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC if tex is AtlasTexture or key.begins_with("mech/") else CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	var sz:=tex.get_size()
	var sc:=Vector2(w,h)/sz
	if not tex is AtlasTexture and Art.ITEMS.has(key) and absf(sz.aspect()-Art.ITEMS[key][1].aspect())>.005:
		sc=Vector2.ONE*minf(sc.x,sc.y)
	item.transform=group*Transform2D(deg_to_rad(deg),sc,0,Vector2(x,y))
	item.modulate=Color(shade,shade,shade,alpha)
	return item

func words(value:String,x:float,y:float,width:float,fs:int,light:=false) -> void:
	if written==labels.size():
		var label:=Label.new()
		label.horizontal_alignment=HORIZONTAL_ALIGNMENT_CENTER
		label.vertical_alignment=VERTICAL_ALIGNMENT_CENTER
		label.add_theme_font_override("font",BOLD)
		label.mouse_filter=Control.MOUSE_FILTER_IGNORE
		labels.append(label)
		add_child(label)
	var txt:=labels[written]
	written+=1
	order+=1
	txt.visible=true
	txt.z_index=order
	txt.text=value
	txt.add_theme_font_size_override("font_size",fs)
	txt.add_theme_color_override("font_color",Color.WHITE if light else INK)
	txt.size=Vector2(width,fs*1.6)
	txt.position=group*Vector2(x,y)-txt.size*.5

func part(key:String,x:float,y:float,w:float,h:float,angle:=0.0)->void:
	pic(travel.parcel_key("cargo/"+key),x,y,w,h,angle)

func coffee_cup(x:float,y:float,w:float,h:float)->void:
	part("coffee/cup",x,y,w,h)

func coffee_tray(units:int)->void:
	# The rightmost cup can fly off. Recovered cups stay on the saucer.
	for slot in units:
		coffee_cup((slot-1.5)*RelayShot.CUP_SPACING,RelayShot.CUP_Y,RelayShot.CUP_SIZE.x,RelayShot.CUP_SIZE.y)
	part("coffee/tray",0,0,126,68)

func cargo_pose(p:Array, clock:=0.0) -> void:
	var save:=group
	var kind:String=p[0]
	var w:float=p[3]
	var h:float=p[4]
	var units:int=p[8]
	var damage:int=p[9]
	var stage:int=p[11]
	group=group*Transform2D(deg_to_rad(p[5]),Vector2(p[1],p[2]))
	match kind:
		"CA":
			# Each band ends at its own support. A little overlap hides the
			# elliptical icing seam, without moving the bottom of the stack.
			if units==3:part("cake/tier_bottom",0,h*.5-22,112,44)
			if units>=2:part("cake/tier_middle",0,44-h*.5,86,40)
			var berries:=16.0*maxf(0,cos(deg_to_rad(p[5])))
			part("cake/tier_top",0,15-h*.5-berries*.5,60,30+berries)
		"bottom","middle":part("cake/tier_"+kind,0,0,w,h)
		"CF":
			coffee_tray(units)
		"cup":
			# Relay cups keep their full size as they leave the tray.
			if h==RelayShot.CUP_SIZE.y:coffee_cup(0,0,w,h)
			else:coffee_cup(0,-6,29,36)
		"TV":
			if units==2:part("tv/stand",0,29,60,19)
			part("tv/body",0,-3,w,h-4)
			part("tv/glass",0,-3,w,h-4)
			if p[14] and not travel.number:pic("van/truck_body",-6,-7,54,27)
			if damage:part("tv/crack",0,0,102,60)
		"stand":part("tv/stand",0,0,w,h)
		"FR":
			part("fridge/body",0,0,w,h)
			if units==2:
				var spread:float=sin(deg_to_rad(p[10]))
				# The local doors cover the entire cabinet. Insetting them
				# exposed the darker backing on all four sides when closed.
				var panel_width:=w if travel.number else 72.0
				var door_width:float=panel_width-14*spread
				var center:float=(door_width-panel_width)*.5-64*spread
				part("fridge/door",center,0,door_width,h if travel.number else h-5)
				part("fridge/handle",center+21,13,11,45)
				if not travel.number:part("fridge/magnet",center-8,-43,17,17,-24)
		"door":part("fridge/door",0,0,w,h)
		"AQ":
			pic("room/fish_tank",0,0,w,h)
			if travel.number:pic(travel.parcel_key("room/fish"),5+7*sin(clock*2.7),1+2*cos(clock*4),42,28)
			if damage:part("tank/crack",0,-2,w*.85,h*.8)
		"PN":
			if stage==0:part("piano/lid",0,-34,w,27)
			var y:=h*.5-36
			part("piano/body",0,y,w,72)
			part("piano/keys",0,y-1,120,18)
			for dx in [-52,52]:part("piano/leg",dx,y+24,15,24)
		"lid":part("piano/lid",0,0,w,h)
		"SO":
			part("sofa/body",0,0,w,h)
			if units>=2:part("sofa/cushion",23,-12,43,38,7)
			if units==3:part("sofa/companion" if travel.number else "sofa/cushion",-22,-12,42,38,-8)
		"cushion":part("sofa/cushion",0,0,w,h)
		"BA":
			for j in units:
				var x:=float([0,-27,27][j])+sin(3*clock+j)*2
				part("balloons/string",x*.5,2,13,80,x*.64)
				if travel.number:part("balloons/local"+str(j),x,-41+absf(x)*.39,39,55,x*.44)
				else:pic("cargo/balloons/bunch",x,-41+absf(x)*.39,39,55,x*.44).modulate=Color(["f34c42","ffbd35","1aa49c"][j])
			part("balloons/weight",0,49,53,30)
		"PZ":
			for j in units:
				part("pizza/bundle",p[12]*j*.25,h*.5-10.6-j*21.2,w,21.2)
		"bundle":part("pizza/bundle",0,0,w,h)
		"EG":
			if stage:
				# Anchor the taller drawing to the base of the physical shell.
				var size:Vector2=Art.ITEMS["cargo/egg/chick"][2]
				part("egg/chick",0,(h-size.y)*.5,size.x,size.y)
			else:
				part("egg/whole",0,0,w,h)
				if damage:part("egg/crack",0,0,w*.74,h*.84)
		"DU":
			part("duck/body",0,0,w,h)
			if travel.number not in [5,6,7]:part("duck/beak",45,-8,24,16)
			if units==2:part("duck/crown",16,-36,31,20)
		"crown":part("duck/crown",0,0,w,h)
		"PO":
			part("pool/"+["folded","stage_1","stage_2","stage_3","open"][stage],0,0,w,h)
			part("pool/valve",0,3,33,33)
			if not travel.number:
				for j in range(4-stage):pic("ui/dot",-15+10*j,22,6,6)
			if damage:part("pool/puncture",w*.33,8,31,28)
	group=save

func cargo_icon(c:CargoSpec,x:float,y:float,extent:float)->void:
	var size:=extent/maxf(c.w,c.h)
	group=Transform2D(0,Vector2.ONE*size,0,Vector2(x,y))
	cargo_pose([c.id,0,0,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false])
	group=Transform2D.IDENTITY

static func driver_key(index:int,face:="driver")->String:
	return "van/"+face if index==0 else "pier/"+face+str(index)

func courier(index:int,face:="driver")->String:
	return "travel/"+face+str(index) if travel.number else driver_key(index,face)

# Cabin centres and brake lamps relative to the midpoint of the axles.
const CABINS:=[Vector2(51,-64),Vector2(54,-62),Vector2(8,-61),Vector2(42,-67)]
const LAMPS:=[Vector2(-110,-35),Vector2(-113,-27),Vector2(-102,-20),Vector2(-110,-42)]

func chassis(model:int,clock:float,braking:float,moving:bool,still:bool)->void:
	if travel.number:
		pic("travel/cab"+str(model),0,-48,252,132)
	elif model==0:
		pic("van/truck_body",0,-48,236,118).modulate=Color("f04e38")
		pic("coast/trim",0,-48,236,118)
	else:
		if model==3 and braking<0:
			var pulse:=0.0 if still else sin(clock*31)
			var plume:=(clampf((group.origin.x-150)*.68,0,45) if moving else 0.0)+16+3*pulse
			pic("fleet/flame",-111-plume*.5,-41,plume,20+2*pulse)
		pic("fleet/body%d"%model,0,-48,252,132)
	var face:="driver_surprise" if braking>=0 and braking<1 else ("driver_blink" if fmod(clock,3.8)>.0 and fmod(clock,3.8)<.115 else "driver")
	var seat:Vector2=CABINS[model]
	var size:=46 if model<2 else 42
	pic(courier(driver_skin,face),seat.x,seat.y-2*int(clock<.7),size,size*.89 if travel.number else float(size))
	if braking>=0:
		var lamp:Vector2=LAMPS[model]
		pic("van/brake_light",lamp.x,lamp.y,10,13)

func wheels(model:int,center:Vector2,angle:float,crush:=0.0,lift:=0.0)->void:
	var wheel:="van/wheel" if model==0 else "fleet/wheel%d"%model
	if travel.number:wheel="travel/wheel"
	var size:=46 if model==0 else 48
	pic(wheel,center.x-74,center.y-lift,size,size,angle)
	# The front rim folds in and the tyre flattens against the pavement.
	var saved:=group
	var hub:=center+Vector2(74-13*crush,6*crush)
	group=group*Transform2D(0,Vector2(1+.12*crush,1-.26*crush),0,hub)
	pic(wheel,0,0,size,size,angle)
	group=saved

func thumbnail(model:int,x:float,y:float,zoom:float)->void:
	group=Transform2D(0,Vector2.ONE*zoom,0,Vector2(x,y+43*zoom))
	chassis(model,1.3,-1,false,true)
	wheels(model,Vector2.ZERO,0)
	group=Transform2D.IDENTITY

func van(center:float,clock:float,braking:float,moving:bool,still:bool,flight:=-1.0,impact:=-1.0,road:BrakeRun=null,road_mark:Sprite2D=null)->void:
	var precision:=road.precision if road!=null else 0.0
	var perfect:=road!=null and road.perfect and impact<0
	var pressure:=smoothstep(-.02,.09,braking)*(1-smoothstep(.11,.34,braking))
	var dip:=pressure*(1.0 if perfect else .32+.45*precision)
	var lift:=14.0*dip if perfect else 0.0
	var roll:=.9*sin(clock*12) if moving else 0.0
	var tilt:=deg_to_rad(6.6*dip-(1.4 if moving else 0.0))
	if perfect and (road==null or road.zone.classic):
		# Keep the front tyre on the road while the rear suspension unloads.
		center-=8*sin(PI*clampf((braking-.11)/.24,0,1))
	pic("coast/shadow",center,611,284,20,0,.76)
	# Paint above the cast shadow but underneath the tyres and skid effects.
	if road_mark!=null and road_mark.visible:
		order+=1
		road_mark.z_index=order
	if braking>0 and braking<.42 and impact<0:
		for side in [-1,1]:
			var x:float=center+74*side
			var width:=minf(76,braking*615)*(.45+.55*precision)
			pic("fx/skid",x-width*.5,614,width,6,0,.78*dip)
			for j in (4 if perfect else 2):
				var f:float=(braking-j*.024)/.34
				if f<=0 or f>=1:continue
				var drift:=f*(44+48*precision)
				var opacity:=(.42+.56*precision)*sin(PI*sqrt(f))*(1-f*f)
				pic("fx/puff",x-16-drift,607-(36+j*12)*f,18+66*f,15+58*f,0,opacity)
	var crush:=smoothstep(0,.085,impact)
	if impact>=0:
		dip=0
		tilt=deg_to_rad(crush*(5+8*exp(-impact*6)*sin(impact*27)))
		roll=crush*5
	var heave:=roll+dip*3-lift*.5
	group=Transform2D(tilt,Vector2(1-.09*crush,1),0,Vector2(center-6*crush,589+heave))
	chassis(van_skin,clock,0.0 if impact>=0 else braking,moving,still)
	if crush>0:
		pic("fleet/crumple",103,-28,61,60,-10*crush,crush)
	group=Transform2D.IDENTITY
	wheels(van_skin,Vector2(center,589),rad_to_deg((center-150)/23),crush,lift)
	var rack:="travel/rack" if travel.number else "van/ramp"
	if impact>=0:
		group=damaged_rack(center,impact)
		pic(rack,0,19,183,43)
		group=Transform2D.IDENTITY
		return
	var recoil:=0.0
	if flight>=0 and flight<.21:
		recoil=sin(flight*PI/.21)*(24.0 if perfect else 9.0+9.0*precision)
	var bed_top:=447.0-recoil
	var mount:=(495.0 if travel.number else 491.0)+heave+sin(tilt)*24
	pic(rack,center+24+8*dip,(bed_top+mount)*.5,183,mount-bed_top)
	if flight<0:pic("coast/shadow",center+53,450,118,11,0,.59)

# Use the same hinge for the broken lift and any cargo still on it.
func damaged_rack(center:float,t:float)->Transform2D:
	var bend:=smoothstep(0,.12,t)*(1+.7*exp(-5*t)*sin(24*t))
	return Transform2D(deg_to_rad(9*bend),Vector2(center+24-7*bend,450+9*bend))
