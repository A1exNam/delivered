class_name ArtLayer
extends Node2D

const BOLD=preload("res://text/fonts/OpenSans-ExtraBold.ttf")
const INK:=Color("252440")
const DISPLAY=preload("res://text/fonts/LilitaOne-Regular.ttf")
const EXTRAS:={
	"coast/blue":preload("res://art/coast/blue.png"),
	"coast/burst":preload("res://art/coast/burst.png"),
	"coast/golden":preload("res://art/coast/golden.png"),
	"coast/gull":preload("res://art/coast/gull.png"),
	"coast/haze":preload("res://art/coast/haze.png"),
	"coast/noon":preload("res://art/coast/noon.png"),
	"coast/rail":preload("res://art/coast/rail.png"),
	"coast/ring":preload("res://art/coast/ring.png"),
	"coast/shadow":preload("res://art/coast/shadow.png"),
	"coast/star":preload("res://art/coast/star.png"),
	"coast/trim":preload("res://art/coast/trim.png"),
}
const COFFEE=preload("res://content/cargo/CF.tres")
var sprites:Array[Sprite2D]=[]
var labels:Array[Label]=[]
var next:=0
var written:=0
var group:=Transform2D.IDENTITY
var order:=0
var paint_job:=0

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
		created.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR
		sprites.append(created)
		add_child(created)
	var item:=sprites[next]
	next+=1
	order+=1
	item.z_index=order
	item.visible=true
	var tex:=texture_for(key)
	if item.texture!=tex:
		item.texture=tex
		item.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC if tex is AtlasTexture else CanvasItem.TEXTURE_FILTER_LINEAR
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

func heart(x:float,y:float,diameter:=29.0) -> void:
	pic("ui/heart_plate",x,y,diameter,diameter)
	pic("ui/core_heart",x,y+1,diameter*.84,diameter*.84)

func part(key:String,x:float,y:float,w:float,h:float,angle:=0.0)->void:
	pic("cargo/"+key,x,y,w,h,angle)

func coffee_cup(x:float,y:float,w:float,h:float)->void:
	part("coffee/cup",x,y,w,h)
	# Raised cap and a bean on the sleeve, readable at phone size.
	pic("room/address_plate",x,y-h*.442,w*.72,h*.154)
	pic("ui/heart_plate",x,y+h*.045,w*.24,h*.23,32)
	pic("room/address_plate",x,y+h*.045,w*.054,h*.21,32)

func coffee_tray(poses:Array,show_count:bool)->void:
	# Scoring includes recovered cups. Draw only what is still attached in
	# this frame, even if a released cup was caught or left the screen.
	var units:int=COFFEE.units
	var count_x:=-4.0
	for p in poses:
		if p[0] not in ["cup","group"]:continue
		units-=int(p[8])
		if p[0]=="cup" and not p[13]:
			var tray:Array=poses[0]
			var offset:=Vector2(p[1]-tray[1],p[2]-tray[2]).rotated(-deg_to_rad(tray[5]))
			if absf(offset.x-count_x)<29 and absf(offset.y-20)<32:count_x=39.0
	# One loose cup on the right. The other slots empty from the left as
	# bundles of ten detach, leaving up to 30, 30 and 39 cups respectively.
	if units==COFFEE.units:coffee_cup(48,-13,28,45)
	var remaining:=units
	for col in 3:
		if remaining<=0:break
		var slot:=mini(remaining,39 if col==0 else 30)
		remaining-=slot
		var h:=32.0+floori(slot/10.0)*4
		coffee_cup(16-32*col,10-h*.5,28,h)
	pic("room/address_plate",0,21,126,26)
	if show_count:words(str(units),count_x,20,56,23,true)

func cargo_pose(p:Array, clock:=0.0, show_core:=true, poses:=[]) -> void:
	var save:=group
	var kind:String=p[0]
	var w:float=p[3]
	var h:float=p[4]
	var units:int=p[8]
	var damage:int=p[9]
	var stage:int=p[11]
	group=group*Transform2D(deg_to_rad(p[5]),Vector2(p[1],p[2]))
	var mark:=Vector2.ZERO
	match kind:
		"CA":
			# Each band ends at its own support. A little overlap hides the
			# elliptical icing seam, without moving the bottom of the stack.
			if units==3:part("cake/tier_bottom",0,h*.5-22,112,44)
			if units>=2:part("cake/tier_middle",0,44-h*.5,86,40)
			var berries:=16.0*maxf(0,cos(deg_to_rad(p[5])))
			part("cake/tier_top",0,15-h*.5-berries*.5,60,30+berries)
			mark.y=15-h*.5
		"bottom","middle":part("cake/tier_"+kind,0,0,w,h)
		"CF":
			coffee_tray(poses,show_core)
			mark=Vector2(-47,19)
		"cup":coffee_cup(0,-6,29,36)
		"group":
			for x in [-10,10]:part("coffee/cup",x,-11,20,26)
			pic("room/address_plate",0,4,40,22)
			words(str(units),0,3,40,18,true)
		"TV":
			if units==2:part("tv/stand",0,29,60,19)
			part("tv/body",0,-3,w,h-4)
			part("tv/glass",0,-3,w,h-4)
			if p[14]:pic("van/truck_body",-6,-7,54,27)
			if damage:part("tv/crack",0,0,102,60)
			mark.x=37
		"stand":part("tv/stand",0,0,w,h)
		"FR":
			part("fridge/body",0,0,w,h)
			if units==2:
				var spread:float=sin(deg_to_rad(p[10]))
				var door_width:float=72-14*spread
				var center:float=-36+door_width*.5-64*spread
				part("fridge/door",center,0,door_width,h-5)
				part("fridge/handle",center+21,13,11,45)
				part("fridge/magnet",center-8,-43,17,17,-24)
			mark=Vector2(-11,10)
		"door":part("fridge/door",0,0,w,h)
		"AQ":
			pic("room/fish_tank",0,0,w,h)
			if damage:part("tank/crack",0,-2,w*.85,h*.8)
			mark.y=19
		"PN":
			if stage==0:part("piano/lid",0,-34,w,27)
			var y:=h*.5-36
			part("piano/body",0,y,w,72)
			part("piano/keys",0,y-1,120,18)
			for dx in [-52,52]:part("piano/leg",dx,y+24,15,24)
			mark=Vector2(-35,y-17)
		"lid":part("piano/lid",0,0,w,h)
		"SO":
			part("sofa/body",0,0,w,h)
			if units>=2:part("sofa/cushion",23,-12,43,38,7)
			if units==3:part("sofa/cushion",-22,-12,42,38,-8)
			mark.y=17
		"cushion":part("sofa/cushion",0,0,w,h)
		"BA":
			for j in units:
				var x:=float([0,-27,27][j])+sin(3*clock+j)*2
				part("balloons/string",x*.5,2,13,80,x*.64)
				part("balloons/bunch",x,-41+absf(x)*.39,39,55,x*.44)
			part("balloons/weight",0,49,53,30)
			mark.y=48
		"PZ":
			for j in int(units/10.0):
				part("pizza/bundle",p[12]*j*.25,h*.5-10.6-j*21.2,w,21.2)
			mark.y=h*.5-15
		"bundle":part("pizza/bundle",0,0,w,h)
		"EG":
			part("egg/chick" if stage else "egg/whole",0,0,w,h)
			if damage and not stage:part("egg/crack",0,0,w*.74,h*.84)
			mark=Vector2(-6,9)
		"DU":
			part("duck/body",0,0,w,h)
			part("duck/beak",45,-8,24,16)
			if units==2:part("duck/crown",16,-36,31,20)
			mark=Vector2(-12,16)
		"crown":part("duck/crown",0,0,w,h)
		"PO":
			part("pool/"+["folded","stage_1","stage_2","stage_3","open"][stage],0,0,w,h)
			part("pool/valve",0,3,33,33)
			for j in range(4-stage):pic("ui/dot",-15+10*j,22,6,6)
			if damage:part("pool/puncture",w*.33,8,31,28)
	if show_core:heart(mark.x,mark.y,26)
	group=save

func cargo_icon(c:CargoSpec,x:float,y:float,extent:float)->void:
	var size:=extent/maxf(c.w,c.h)
	group=Transform2D(0,Vector2.ONE*size,0,Vector2(x,y))
	cargo_pose([c.id,0,0,c.w,c.h,0,-1,"",c.units,0,0,0,0,false,false],0,false)
	group=Transform2D.IDENTITY

func van(center:float, clock:float, braking:float, moving:bool, cosmetics:Array, small_motion:bool) -> void:
	var dip:=0.0
	if braking>=0 and not small_motion:
		dip=clampf(braking/.073,0,1)*clampf((.32-braking)/.25,0,1)
	var roll:=.9*sin(clock*12) if moving and not small_motion else 0.0
	pic("coast/shadow",center,611,333,36,0,.85)
	if braking>=0:
		for x in [-74,74]:
			pic("fx/skid",center+x-30,610,66,5)
			if braking<.4 and not small_motion:pic("fx/puff",center+x-22-70*braking,596-30*braking,44,25,0,1-braking*2.5)
	var tilt:=deg_to_rad(5*dip-(1.4 if moving else 0.0))
	group=Transform2D(tilt,Vector2(center,589+roll-74*sin(tilt)))
	var paint:=Color(Coast.COLORS[paint_job])
	if paint_job==8 and not small_motion:paint=Color.from_hsv(fmod(clock*.12,1.0),.77,.99)
	pic("van/truck_body",0,-48,236,118).modulate=paint
	pic("coast/trim",0,-48,236,118)
	for k in cosmetics:
		if k in [4,8]:pic("van/"+("wrap_stripe" if k==4 else "wrap_checker"),0,-48,236,118)
		if k in [0,2,7]:pic("van/"+{0:"decal_heart",2:"decal_pizza",7:"decal_balloons"}[k],-9,-56,46,46)
	var face:="driver_surprise" if braking>=0 and braking<1 else ("driver_blink" if fmod(clock,3.8)>.0 and fmod(clock,3.8)<.115 else "driver")
	pic("van/"+face,51,-64-2*int(clock<.7),46,46)
	if braking>=0:pic("van/brake_light",-110,-35,10,13)
	group=Transform2D.IDENTITY
	# The cargo starts at center+55, with its underside at y=450.
	# The scissor bed stays seated on the roof while the springs release.
	var recoil:=0.0
	if braking>=0 and braking<.25 and not small_motion:
		recoil=sin(braking*PI/.25)*14.0
	var bed_top:=447.0-recoil
	var mount:=491.0+roll-5.0*dip
	pic("van/ramp",center+24,(bed_top+mount)*.5,183,mount-bed_top)
	if braking<0:pic("coast/shadow",center+53,450,118,11,0,.59)
	for i in [-1,1]:
		pic("van/wheel",center+74*i,589-(8*dip if i==-1 else 0.0),46,46,rad_to_deg((center-150)/23))
