class_name OutcomeResolver
extends RefCounted

static func resolve(m: CargoRules) -> Dictionary:
	var s:=m.spec
	var b:=m.core
	var e:=m.facts
	var now:=m.t+m.start
	var x:=s.gate_x(now)
	var angle:=absf(wrapf(b.angle,-180,180))
	var delivered:bool=b.room==0 and b.resting and not b.lost and b.support not in ["ground","lift",""] and b.x>=x+maxf(8,b.rx()*.5)
	if delivered and s.open:
		var width:=minf(b.x+b.rx(),x+s.backstop-12)-maxf(b.x-b.rx(),x+12)
		delivered=width>=1.10*b.rx()
	var count:=b.units if delivered else 0
	if delivered and b.kind=="CF":count+=m.recovered
	var separated:={}
	for a in m.bodies:
		if a==b:continue
		separated[a.kind]=a
		if a.resting and a.room==0 and delivered and b.kind in ["CA","PZ","SO"]:count+=a.units
	var intact:bool=delivered and count==m.cargo.units and b.damage==0
	match b.kind:
		"CA":intact=intact and b.units==3
		"FR":intact=intact and b.joint<=10
		"PO":intact=intact and b.stage==4
	var d:=absf(b.x-s.target(now))
	var precision:bool=intact and d<=s.tolerance and angle<=m.cargo.angle_limit and (s.tray.is_empty() or b.support=="tray")
	if b.kind=="PN":precision=precision and b.stage==1
	if b.kind=="SO":precision=precision and b.units==3
	if b.kind=="PZ":precision=precision and m.max_slide<=10 and b.units==m.cargo.units
	if b.kind=="BA":precision=precision and b.y-b.ry()>s.edges(now).x
	var stars:=int(delivered)+int(intact)+int(precision)
	var photos:=[]
	var claim:=""
	var door_out:bool=separated.has("door") and separated.door.room<0 and separated.door.resting
	var cup:BodyState=separated.get("cup")
	var late:bool=cup!=null and cup.resting and cup.caught_at>=b.caught_at+.25
	var part:BodyState=separated.get("bundle")
	var spilled:bool=e.has("tank") or b.room>0 or m.lost_cups>0
	match s.order:
		1:
			if e.has("tank"):photos.append("F01")
		2:
			if b.resting and b.room==1:photos.append("F02")
		3:
			if delivered and e.has("awning"):photos.append("F03")
		5:
			if delivered and b.units==1 and separated.has("middle") and separated.middle.resting and separated.bottom.resting and separated.middle.support=="plate2" and separated.bottom.support=="plate3":photos.append("F04")
		7:
			if delivered and count==m.cargo.units-1 and m.lost_cups==1:photos.append("F05")
			if intact and cup!=null and cup.support=="saucer":photos.append("F06")
		12:
			if delivered and count==m.cargo.units-1 and part!=null and part.room==1 and part.resting:photos.append("F07")
		14:
			if delivered and b.damage>0:photos.append("F08")
		17:
			if delivered and door_out:photos.append("F09")
		19:
			if delivered and angle>=165 and absf(b.x-s.tx)<=b.rx():photos.append("F10")
		20:
			if delivered and m.lift_ride and e.has("dock"):photos.append("F11")
		21:
			if b.resting and b.support=="umbrella":photos.append("F12")
		24:
			if delivered and e.has("hatch") and e.hatch<e.entry0 and b.support=="nest":photos.append("F13")
		27:
			if b.room==1 and b.support=="water" and b.units==2 and b.resting:photos.append("F14")
		29:
			if e.has("jam") and b.room<0:photos.append("F15")
		35:
			if m.notes.slice(0,3)==["pad","awning","cloth"] and m.note_times[1]-m.note_times[0]>=.075 and m.note_times[2]-m.note_times[1]>=.075:photos.append("F16")
		38:
			if delivered and b.units==1:photos.append("F17")
		42:
			if intact and e.has("away"):photos.append("F18")
		49:
			if intact and late:photos.append("F19")
		50:
			if precision and not e.has("wall") and not e.has("awning") and not e.has("sill") and b.support=="tray":photos.append("F20")
	if not s.reply.is_empty():
		match s.order:
			1,50:
				if e.has("tank"):claim=s.reply
			10:
				if spilled:claim=s.reply
			13:
				if e.has("antenna"):claim=s.reply
			18:
				if door_out and e.has("sign"):claim=s.reply
			21,27:
				if not photos.is_empty():claim=s.reply
			32:
				if e.has("canopy"):claim=s.reply
			38:
				if e.has("needles") and e.has("pop"):claim=s.reply
			42:
				if e.has("bench"):claim=s.reply
	var reason:="ok"
	if not delivered:
		reason="outside"
		if e.has("wall"):reason="wall"
		if b.room>0:reason="floor"
		if e.has("exit"):reason="exit"
		if e.has("timeout"):reason="timeout"
		if m.n<0:reason="roof"
	var time:=m.t
	for key in ["jam","hatch","detach","wall","awning","tray","cloth"]:
		if key in e:
			time=e[key]
			break
	if not photos.is_empty() or not claim.is_empty():time=m.t
	var route:="lift" if e.has("dock") else ("bounce" if e.has("awning") or e.has("pad") else "direct")
	var parts:=[]
	for obj in m.bodies: parts.append(obj.pose())
	var dist:=roundi(d if delivered else m.closest) if m.n>=0 else 9999
	var error:=roundi(angle if delivered else m.closest_angle) if m.n>=0 else 360
	var fraction:=roundi(1000.0*maxi(0,count-int(b.damage>0))/m.cargo.units)
	var vector:=[stars,fraction,-dist,-error]
	var sig:=str([s.id,m.n,parts,m.events,vector,photos,claim]).sha256_text().left(16)
	return {"id":s.id,"n":m.n,"stars":stars,"parts":parts,"photos":photos,"reply":claim,"time":m.t,"photo_time":time,"count":count,"score":vector,"events":m.events,"facts":e,"reason":reason,"path":route,"hash":sig,"invalid":m.invalid,"limits":m.contact_cap,"version":Ballistics.RULES,"room":b.room,"cups":[m.secured,m.loose,m.recovered,m.lost_cups],"angle":error,"distance":dist}
