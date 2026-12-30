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
var release_at:=INF
var loose_index:=0
var units:=0

func sample(seconds:float,state:Dictionary,result_age:float,release:=INF)->void:
	release_at=release
	loose_index=0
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
	units=p[8]
	icon=canvas.travel.active_set==TravelArt.SetType.ICON
	wave=0.0 if icon else sin(clock*4.8)
	var foot:float=p[4]*.5
	var mount:=Vector2(0,0.0 if icon else foot)
	var stretch:=0.0 if icon else pulse*.049
	var origin:=CENTER if icon else Vector2(72,116)
	var size:=Vector2(1+stretch,1-stretch)
	layer.group*=Transform2D(0,size,0,mount-origin*size)
	if p[0]=="cup" and slot>=31:
		unit(loose_index,true)
		loose_index+=1
	elif p[0].length()>2 and slot!=5:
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
			37,39,42,44,48,51,53:
				var pin:Vector2={37:Vector2(72,82),39:Vector2(130,92),42:Vector2(62,23),44:Vector2(97,42),48:Vector2(46,34),51:Vector2(22,99),53:Vector2(21,88)}[slot]
				part(1,pin,0,Vector2(72,99)-pin,Vector2(.6,.6))
	elif slot==5:
		cupcakes(p)
	elif slot<=20:
		festival(p)
	elif slot<=30:sunweave()
	elif slot<=40:dogs(p)
	elif slot<=50:cats()
	else:robots()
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

func sunweave()->void:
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

# The four loose bodies are still simulated individually. Arrange them
# over their launch positions just before the last spring releases them.
func unit(index:int,loose:=false)->void:
	var align:=smoothstep(release_at-.24,release_at,flight) if is_finite(release_at) else 0.0
	if not airborne and not loose:align=0.0
	var x:=(index-1.5)*RelayShot.CUP_SPACING
	var target:=Vector2(72+x,72)
	var pos:=target
	var angle:=0.0
	var scale:=1.0
	var bottom:=24.0
	match slot:
		32:
			pos=Vector2(72+x*.83,62-14*sin(index*PI/3))
			bottom=19
		38:
			pos=[Vector2(37,76),Vector2(53,53),Vector2(91,53),Vector2(107,76)][index]
			angle=[-163,75,105,163][index]
		49:
			if index<3:align=0.0
			pos=Vector2(72,88-index*25)
			bottom=13
		59:
			pass
	if loose:
		pos=Vector2(72,116-bottom)
		angle=0
	else:
		pos=pos.lerp(target,align)
		angle*=1-align
	part(1,CENTER,angle,pos-CENTER,Vector2.ONE*scale)

func pack()->void:
	part(0)
	for i in units:unit(i)

func dogs(p:Array)->void:
	var lift:=Vector2(0,-pulse*8)
	match slot:
		31,40:
			part(0)
			part(1,Vector2(72,42),wave*1.4,lift-Vector2(0,6*sin(PI*p[11]*.25)))
		32,38:pack()
		33:
			part(0)
			part(1,Vector2(38,63),wave*7+11*pulse)
		34:
			part(0)
			part(1,CENTER,0,Vector2.ZERO,Vector2.ONE,.55+.45*wave)
		35:
			part(0)
			part(1,Vector2(70,54),pulse*66,lift*2)
		36:
			var center:=Vector2(72,76)
			var stretch:=1-.35*absf(sin(flight*11)) if airborne else 1.0
			part(0,center,0,Vector2.ZERO,Vector2(1,stretch))
			part(1,center,flight*400 if airborne else 0.0,Vector2.ZERO,Vector2(.74,stretch*.65))
		37:
			part(0)
			if units>1:part(1,CENTER,wave*2,lift)
		39:
			part(0)
			if units>1:part(1,Vector2(120,71),wave*12+pulse*10)

func cats()->void:
	var lift:=Vector2(0,-pulse*7)
	match slot:
		41:
			var spin:=clampf(flight-maxf(0,landed),0,10)*263
			var size:=Vector2.ONE*(1-.12*smoothstep(0,1.3,flight)*(1-smoothstep(0,.23,landed)))
			for i in 2:part(i,Vector2(72,65),spin,Vector2.ZERO,size)
		42,48:
			part(0)
			var pin:=Vector2(62,34) if slot==42 else Vector2(46,45)
			if units>1:part(1,pin,0,Vector2.ZERO,Vector2(.24+.76*absf(cos(flight*11)) if airborne else 1.0,1))
		43:
			part(0)
			part(1,Vector2(72,76),wave*2,Vector2.ZERO,Vector2.ONE*(1+pulse*.11))
		44:
			if units>1:part(1,Vector2(76,60),wave*23-9*pulse)
			part(0)
		45:
			part(0)
			part(1,Vector2(72,32),pulse*11,lift)
		46:
			part(0)
			part(1,Vector2(113,44),wave*17+pulse*16)
		47:
			part(1,Vector2(72,68),wave*4-pulse*10)
			part(0)
		49:pack()
		50:
			part(0)
			part(1,Vector2(27,44),wave*19+pulse*15)

func robots()->void:
	match slot:
		51:
			part(0)
			if units>1:part(1,Vector2(22,99),flight*360 if airborne else wave*30)
		52:
			part(0)
			part(1,CENTER,0,Vector2.ZERO,Vector2.ONE,.6+.4*wave)
		53:
			part(0)
			if units>1:part(1,Vector2(51,73),wave*9+16*pulse)
		54:
			var unfold:=1.0 if icon else smoothstep(0,.35,hit)
			var slide:=Vector2(0,24*(1-unfold))
			part(0,Vector2(72,116),0,Vector2.ZERO,Vector2(1,.24+.76*unfold))
			part(3,CENTER,0,slide+Vector2(0,27*(1-unfold)))
			for side in [-1,1]:
				var pin:=Vector2(72,50)
				part(2,pin,-side*18*unfold,slide+Vector2(-side*lerpf(29,6,unfold),0),Vector2(-side,1))
			part(1,CENTER,0,slide)
		55:
			part(0)
			part(1,Vector2(82,26),wave*11+pulse*24)
		56:
			part(0)
			part(1,CENTER,0,Vector2.ZERO,Vector2(1,.95+.1*wave),.68+.3*sin(flight*54) if airborne else 1.0)
		57:
			part(0)
			part(1,CENTER,0,Vector2(13*floori(fposmod(flight*9,8)) if airborne else 0,0))
		58:
			part(0)
			for side in [-1,1]:
				var span:=.72+.28*wave if not airborne else .51+.49*absf(cos(flight*41))
				part(1,Vector2(24,34),0,Vector2(96 if side>0 else 0,0),Vector2(span,1))
		59:pack()
		60:
			if airborne:part(1,Vector2(72,114),0,Vector2.ZERO,Vector2(1,1.8+.6*sin(flight*33)))
			part(0)
