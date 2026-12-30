class_name OrderArt
extends RefCounted

# A read-only view of the current throw. Every pose, including a separated
# piece, is reconstructed from timestamps, so replay and pause stay in sync.
var flight:=-1.0
var facts:={}
var hit:=-1.0
var landed:=-1.0
var pulse:=0.0
var airborne:=false
var icon:=false
var wave:=0.0
var slot:=0
var layer:ArtLayer

func sample(seconds:float,state:Dictionary,result_age:float)->void:
	flight=seconds+(result_age if state.has("hash") else 0.0)
	facts=state.get("facts",{})
	hit=flight-facts.get("stage0",INF)
	landed=-1
	var impact:=-INF
	for event in state.get("events",[]):
		if event[4]>=60 or event[1].begins_with("stage"):impact=event[0]
		if event[1] in ["cloth","tray","nest","ground"] and event[5].length()==2:
			landed=flight-event[0]
	var dt:=flight-impact
	pulse=sin(PI*clampf(dt/.22,0,1))
	airborne=seconds>=0 and landed<0 and not state.has("hash")

const CENTER:=Vector2(72,64)
func part(index:int,pivot:=CENTER,angle:=0.0,delta:=Vector2.ZERO,scale:=Vector2.ONE,opacity:=1.0)->void:
	var turn:=Transform2D(deg_to_rad(angle),scale,0,Vector2.ZERO)
	var center:=pivot+delta+turn*(CENTER-pivot)
	var cell:int=layer.travel.parcel.parts[index]
	layer.place(layer.travel.cells[cell],center.x,center.y,144*scale.x,128*scale.y,angle,opacity)

func paint(canvas:ArtLayer,p:Array,clock:float)->void:
	layer=canvas
	slot=canvas.travel.slot
	icon=canvas.travel.active_set==TravelArt.SetType.ICON
	wave=0.0 if icon else sin(clock*4.8)
	var foot:float=p[4]*.5
	var mount:=Vector2(0,0.0 if icon else foot)
	var stretch:=0.0 if icon else pulse*.049
	var origin:=CENTER if icon else Vector2(72,116)
	var size:=Vector2(1+stretch,1-stretch)
	layer.group*=Transform2D(0,size,0,mount-origin*size)
	if p[0].length()>2 and slot!=5:
		# Keep the position and rotation of the loose body, with its own
		# artwork. The lid, tassel and stopper come off on a hard landing.
		match slot:
			13:part(1,CENTER,0,Vector2(0,83))
			15:part(1)
			19:part(1,CENTER,0,Vector2(-51,54))
			21:part(1,CENTER,0,Vector2(0,61),Vector2(.42,.42))
			22:part(1,CENTER,0,Vector2(0,94))
			23:part(1,CENTER,0,Vector2(0,44),Vector2(.6,.65))
			24:part(1,CENTER,0,Vector2(-15,36),Vector2(.45,.45))
	elif slot==5:
		cupcakes(p)
	elif slot<=20:
		festival(p)
	else:
		sunweave(p[8])
	layer=null

func cupcakes(p:Array)->void:
	if p[0]=="bottom":part(2)
	elif p[0]=="middle":part(1,CENTER,0,Vector2(0,33))
	else:
		for i in p[8]:part(i,CENTER,0,Vector2(0,33*(3-p[8])))

func festival(p:Array)->void:
	match slot:
		10:
			part(0)
			part(1,Vector2(72,33),wave*2,Vector2(0,-pulse*5))
		11:
			var beat:=flight*14
			part(0,Vector2(42,72),-19*cos(beat) if airborne else wave*7)
			part(1,Vector2(79,64),12*sin(beat) if airborne else 0.0)
			part(2,Vector2(85,59),-6*cos(beat) if airborne else -wave*2,Vector2(0,-5*pulse))
		12:
			part(0)
			part(1,Vector2(72,28),wave*4-pulse*9)
			part(2,Vector2(129,106),pulse*-20)
		13,14:
			part(0)
			if slot==13 and p[8]<4:return
			part(1,Vector2(72,32),wave*2+pulse*10,Vector2(0,-pulse*(8 if slot==13 else 6)))
		15:
			var spread:=1.0 if icon else .19+.81*smoothstep(0,.29,hit)
			for i in range(-4,5):part(0,Vector2(72,106),i*14.8*spread)
			if p[8]==2:part(1)
		16,19:
			part(0)
			if slot==19 and p[8]<4:return
			var pin:=Vector2(72,90) if slot==16 else Vector2(123,25)
			part(1,pin,wave*(28 if airborne else 10)+pulse*22)
		17:
			part(1,CENTER,0,Vector2(0,pulse*8+wave*2))
			part(0)
		18:
			part(0)
			part(1,Vector2(77,70),wave*4+pulse*7)
		20:
			if p[11]==0:part(0)
			else:part(1,Vector2(72,116),0,Vector2.ZERO,Vector2(1,1+.1*pulse))

func sunweave(units:int)->void:
	var lift:=Vector2(0,-pulse*8)
	part(0)
	if (slot==22 and units<4) or (slot==23 and units<2):return
	match slot:
		21:part(1,Vector2(72,42),wave*3+9*pulse)
		22:part(1,Vector2(72,20),pulse*14,lift)
		23:part(1,CENTER,0,lift)
		24:part(1,Vector2(81,56),wave*3+pulse*10)
		25:part(1,Vector2(63,30),wave*5-15*pulse,lift)
		26:part(1,CENTER,0,Vector2(wave*5,cos(flight*11)*4))
		27:part(1,CENTER,0,Vector2(0,pulse*6))
		28:part(1,Vector2(72,74),wave*6,lift)
		29:part(1,CENTER,0,Vector2(wave*14,0))
		30:part(1,Vector2(65,62),wave*5+12*pulse)
