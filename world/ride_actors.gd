extends "res://world/ride_art.gd"

# Contact is always at (x, y). The moving parts below it bend independently
# rather than scaling the character to fill the gap above the street.
func winding_neck(x:float,y:float,w:float,pulse:float)->void:
	var serpent:=self.district==1
	var size:=minf(w*1.08,(FLOOR-y)*.77)
	var start:=Vector2(x+size*(.09 if serpent else .21),y+size*(.61 if serpent else .80))
	var end:=Vector2(x-w*.09,FLOOR-14)
	var points:=PackedVector2Array()
	var radius:=size*(.19 if serpent else .179)
	var back:=self.accent if serpent else self.enamel
	var belly:=Color("8ce6ab") if serpent else self.gleam
	for i in 25:
		var t:=i/24.0
		var point:=start.lerp(end,t)
		var beat:=clock*2.7+t*2.0
		point.x+=size*sin(PI*t)*((.26*cos(t*PI)+.07*sin(beat)+.07*pulse) if serpent else (.084+.047*sin(beat)))
		points.append(point)
	for i in range(3,24,4):
		var rib:=points[i]
		var out:=Vector2(radius*1.65,-radius*.82)
		draw_colored_polygon(PackedVector2Array([points[i-3],rib+out,points[i+1]+Vector2(radius*.76,0)]),
			self.enamel if serpent else self.accent)
	draw_polyline(points,back,radius*2+2,true)
	for j in points.size():
		points[j].x-=radius*.61
	draw_polyline(points,belly,radius*.64,true)
	for j in range(3,24,3):
		var pos:=points[j]
		dot(pos.x+radius*(.68 if j%2 else 1.1),pos.y,radius*.14,self.edge)
	part("giant",x,y,size,size,.046*pulse)
	part("foot",x,FLOOR-w*.39,w,w*.39)

func toss_trunk(x:float,y:float,w:float,pulse:float,age:float)->void:
	var size:=minf(w*1.02,FLOOR-y-36)
	var center:=x-w*.11
	var base:=FLOOR-size
	part("giant",center,base,size,size)
	var start:=Vector2(center,base+size*.54)
	var tip:=Vector2(x,y+9)
	var elbow:=Vector2(x+w*.38+6*sin(clock*2.2),start.y+8)
	var path:=PackedVector2Array()
	for i in 18:
		path.append(start.bezier_interpolate(start+Vector2(0,size*.47),elbow+Vector2(-6,size*.42),elbow,i/18.0))
	for i in 19:
		path.append(elbow.bezier_interpolate(elbow+Vector2(6+pulse*10,-size*.58),tip+Vector2(-25,64),tip,i/18.0))
	draw_polyline(path,Color("81a5b1"),size*.18,true)
	for j in range(3,34,4):
		var pt:=path[j]
		var offset:=(path[j+1]-path[j-1]).normalized().orthogonal()*size*.036
		draw_line(pt-offset,pt+offset,Color("597e96"),3,true)
	ellipse(x,tip.y,19,10,Color("597e96"))
	ellipse(x,tip.y-3,12,5,Color("32536c"))
	spray(x,y,age)

func piston(x:float,y:float,w:float,pulse:float)->void:
	var size:=minf(w,FLOOR-y-32)
	var wrist:=Vector2(x,y+size*.85)
	var base:=Vector2(x-16,FLOOR-19)
	var elbow:=wrist.lerp(base,.5)+Vector2(w*(.31+.041*sin(clock*2.8)+pulse*.08),0)
	for joint in [wrist,base]:
		draw_line(joint,elbow,self.enamel,35,true)
		draw_line(joint,elbow,self.gleam,7,true)
	dot(elbow.x,elbow.y,23,self.edge)
	dot(elbow.x,elbow.y,8,self.outline)
	line(elbow.x-4,elbow.y,elbow.x+4,elbow.y,3,CREAM)
	part("foot",base.x,FLOOR-w*.37,w*.95,w*.37)
	part("giant",x,y,size,size,.048*pulse)

func tentacle(root:Vector2,tip:Vector2,side:float,phase:float,radius:float)->void:
	var offset:=Vector2(side,0)
	var reach:=root.distance_to(tip)
	var sway:=sin(clock*3.4+phase)
	var a:=root+offset*(reach*.38+12*sway)+Vector2(0,-reach*.25)
	var b:=tip+offset*(reach*.16-9*sway)+Vector2(0,reach*.59)
	var shape:=PackedVector2Array()
	var rim:=PackedVector2Array()
	var spots:=PackedVector2Array()
	for i in 21:
		var t:=i*.05
		var v:=root.bezier_interpolate(a,b,tip,t)
		var normal:=(root.bezier_interpolate(a,b,tip,t+.01)-v).normalized().orthogonal()*side
		var half_width:=radius*(1-.67*t)
		shape.append(v+normal*half_width)
		shape.insert(0,v-normal*half_width)
		rim.append(v+normal*half_width*.73)
		if i%4==2:spots.append(v-normal*half_width*.45)
	draw_colored_polygon(shape,self.shade)
	draw_polyline(rim,self.accent,5,true)
	for i in spots.size():dot(spots[i].x,spots[i].y,4-.42*i,self.edge)
	dot(tip.x,tip.y,radius*.4,self.accent)

func juggle_planet(x:float,y:float,w:float,pulse:float)->void:
	var radius:=w*.34
	var size:=minf(w*.9,FLOOR-y-radius*1.6)
	var base:=Vector2(x,FLOOR-size*.58)
	for side in [-1,1]:
		var grip:=Vector2(x+side*radius*(.83+.23*pulse),y+radius*(1.36+pulse*.44))
		tentacle(base,grip,side,side+1.5,17)
	beach_ball(x,y+radius,radius,.14*sin(clock*2)+pulse*.64)
	for side in [-1,1]:
		var finger:=Vector2(x+side*radius*(.4+pulse*.32),y+radius*(1.59+.24*pulse))
		tentacle(base+Vector2(side*19,0),finger,side,side-1.6,13)
	part("giant",x,FLOOR-size,size,size)

func rising_actor(x:float,y:float,w:float,age:float)->void:
	var pulse:=sin(PI*clampf(age/.29,0,1))
	match self.district:
		1:
			if self.travel.slot==11:
				var bud:=minf(FLOOR-y,w)
				helix(x,y+bud*.65,FLOOR-18,w*.16,3)
				part("foot",x,FLOOR-w*.39,w,w*.39)
				part("jumper",x,y,bud,bud,.05*pulse)
			else:winding_neck(x,y,w,pulse)
		6:
			var size:=minf(FLOOR-y,w*1.08)
			# A gliding pterosaur rises from the fern patch.
			part("foot",x,FLOOR-w*.39,w,w*.39)
			part("jumper",x,y,size,size,.11*sin(clock*4)+.3*pulse)
			gusts(x,y+size,w*.34,age)
		2:toss_trunk(x,y,w,pulse,age)
		5:piston(x,y,w,pulse)
		3,4:
			var size:=minf(w,FLOOR-y-34)
			var bottom:=y+size*.78
			var dog:=self.district==3
			var depth:=FLOOR-bottom
			if dog:
				var body_height:=minf(depth-20,w*1.04)
				if depth>body_height+24:
					part("column",x,bottom+24,w*.68,depth-22)
					part("foot",x,FLOOR-w*.38,w,w*.38)
				part("booth",x,bottom+21,w,body_height)
				part("canopy",x,bottom-10,w*1.12,w*.56)
			else:
				cargo_tower(x,bottom,FLOOR,w)
				line(x-w*.59,bottom+16,x-w*.26,bottom-4,10,Color("cc6240"))
				line(x+w*.59,bottom+16,x+w*.26,bottom-4,10,Color("f1ac55"))
			part("giant",x,y,size,size,.049*pulse)
		7:
			var size:=minf(FLOOR-y,w*1.15)
			var base:=y+size*.81
			helix(x,base,FLOOR-18,w*.15,3)
			part("foot",x,FLOOR-w*.39,w,w*.39)
			part("stage",x,y,size,size,.043*sin(clock*2)+.09*pulse)
		8,9:
			var size:=minf(w,FLOOR-y-28)
			var tip:=y+size*.48
			fountain(x,tip,FLOOR-23,age)
			part("basin",x,FLOOR-w*.39,w,w*.39)
			part("giant",x,y,size,size,.076*pulse)
			if self.district==8:gusts(x,y,w*.41,age)

func district_jet(x:float,y:float,w:float,age:float)->void:
	var size:=minf(w*1.1,(FLOOR-y)*.77)
	var lip:=FLOOR-size*.75
	var pulse:=sin(PI*clampf(age/.25,0,1))
	if self.district==5:
		# Two point-to-point electric arcs with a bright common terminal.
		for side in [-1,1]:
			var arc:=PackedVector2Array()
			for i in 12:
				var u:=i/11.0
				var travel_y:=lerpf(y+6,lip+8,u)
				var wave:=sin(i*14.23+floorf(clock*15)*side)
				arc.append(Vector2(x+side*(u*16+sin(PI*u)*(14+wave*23)),travel_y))
			draw_polyline(arc,self.gleam,10+4*pulse,true)
			draw_polyline(arc,CREAM,3,true)
		ellipse(x,y+5,23+pulse*10,8,self.gleam)
		ellipse(x,y+4,14,4,CREAM)
	elif self.district==7:
		# Tractor rings accelerate as they leave the saucer.
		var cone:=PackedVector2Array([Vector2(x-39,y),Vector2(x+39,y),Vector2(x+12,lip+15),Vector2(x-12,lip+15)])
		draw_colored_polygon(cone,Color(self.edge,.28))
		for i in 5:
			var u:=fposmod(clock*.93+i*.2+pulse*.11,1)
			var pos:=Vector2(x,lerpf(lip+18,y+4,u))
			draw_set_transform(pos,0,Vector2(1,.26))
			draw_arc(Vector2.ZERO,14+25*u,0,TAU,32,Color(self.edge,sin(PI*u)),5,true)
			draw_set_transform(Vector2.ZERO)
		ellipse(x,y+4,39,7,self.edge)
		ellipse(x,y+4,30,4,CREAM)
	else:
		fountain(x,y,lip+size*.14,age)
	part("source",x,lip,size,size*.75)

# One decorated lid over a stack of plain parcels, with a single
# pair of vertical straps. Never stamp the same picture on every tier.
func cargo_tower(x:float,top:float,base:float,w:float)->void:
	var head:=minf(base-top,w*.58)
	var rest:=base-top-head
	var count:=maxi(1,roundi(rest/(w*.56)))
	if rest>1:
		for i in count:
			var width:=w*(.91+.055*(i%2))
			var tint:=self.shade if i%2 else self.enamel
			var y:=top+head+i*rest/count
			bar(x-width*.5,y,width,rest/count+1,tint)
			bar(x-width*.52,y,width*1.04,minf(9,rest/count),self.gleam)
		for side in [-1,1]:
			var u:float=x+side*w*.26
			line(u,top+head,u,base,w*.058,self.edge)
	part("chest",x,top,w,head)

func convey(x:float,y:float,w:float,age:float)->void:
	var kick:=sin(PI*clampf(age/.36,0,1))
	var tilt:=.032*sin(clock*3.1)+.14*kick
	var width:=w*1.15
	var height:=width*112/144
	if self.travel.slot==24:
		# A travelling handcart keeps the carving unique to the order.
		var radius:=w*.17
		var axle:=FLOOR-radius
		var base:=axle-radius*.6
		line(x+w*.33,base,x+w*.69,base-w*.32,9,self.outline)
		for i in 5:
			var u:=x+(i-2)*w*.15
			line(u,y+6,u+(x-u)*.2,base,w*.15,Color("d6813a") if i%2 else Color("ffc767"))
			ellipse(u,y+5,w*.075,4,Color("9b452d"))
		for t in [.19,.76]:bar(x-w*.41,lerpf(y,base,t),w*.82,8,self.accent)
		bar(x-w*.49,base-10,w*.98,19,self.shade)
		for side in [-1,1]:
			var hub:float=x+side*w*.31
			draw_set_transform(Vector2(hub,axle),x/radius)
			draw_texture_rect(self.travel.textures["travel/wheel"],Rect2(-radius,-radius,2*radius,2*radius),false)
			draw_set_transform(Vector2.ZERO)
		return
	if self.district in [2,3,6]:
		# Saddles sit behind the animals' heads. A goods rack moves with them.
		var dx:=width*(.14 if self.district!=3 else .18)
		var base:=FLOOR-height+width*(.22 if self.district==3 else .15)
		var rack:=w*.82
		cargo_tower(x,y,base,rack)
		part("carrier",x+dx,FLOOR-height,width,height)
		return
	if self.district==1:
		# The boat bobs on waves right below the sail.
		var end:=y+height-5
		for side in [-1,1]:
			var start:float=x+side*width*.26
			line(start,end,start,FLOOR-4,9,self.enamel)
		part("foot",x,FLOOR-w*.39,w,w*.39)
		lantern_cord(x,y+height-8,w)
	else:
		# Lift trails, bubbles and embers disappear before reaching the road.
		for side in [-1,1]:
			for i in 4:
				var u:=fposmod(i*.25+clock*.91+side*.05,1)
				var pos_y:=lerpf(y+height*.76,FLOOR-7,u)
				var pos_x:float=x+side*(width*.24+sin(u*7+clock*3)*6)
				var tint:Color=self.gleam if self.district!=7 else self.edge
				if self.district==4:
					draw_arc(Vector2(pos_x,pos_y),4+6*u,0,TAU,16,Color(tint,1-u),2.7,true)
				else:
					ellipse(pos_x,pos_y,6*(1-u),12*(1-u),Color(tint,1-u))
	part("carrier",x,y,width,height,tilt)

func lantern_cord(x:float,y:float,w:float)->void:
	var drop:=minf(43.0,FLOOR-y-15)
	for i in 3:
		var middle:=x+(i-1)*w*.22
		var sway:=sin(clock*3+i)*4
		line(middle,y,middle+sway,y+drop,3,self.outline)
		ellipse(middle+sway,y+drop-9,11,15,self.enamel)
		ellipse(middle+sway-3,y+drop-11,4,11,self.gleam)
		line(middle+sway-6,y+drop+5,middle+sway+6,y+drop+5,4,self.edge)

func lyre(x:float,y:float,w:float,age:float)->void:
	var size:=minf(w*1.18,FLOOR-y)
	var angle:=sin(PI*clampf(age/.25,0,1))
	var seat:=y+size*.86
	if FLOOR-seat>32 or self.travel.slot==83 or self.district==9:
		part("column",x,seat,w*.63,FLOOR-seat-6)
		part("foot",x,FLOOR-w*.47,w*1.21,w*.47)
	if self.district==9 or self.travel.slot==83:
		# A Y-shaped slingshot has a real fork under the two cord ends.
		line(x,seat,x,y+size*.46,17,self.shade)
		for side in [-1,1]:line(x,y+size*.51,x+side*size*.35,y+7,15,self.enamel)
		bar(x-size*.17,seat-7,size*.34,14,self.edge)
	else:part("stage",x,y,size,size)
	# Deflection of the elastic cord follows the contact instead of the frame.
	var a:=size*.35
	for side in [-1,1]:
		line(x+side*a,y+7,x+angle*7,y+3+angle*13,5,self.outline)
		dot(x+side*a,y+7,7,self.edge)
	if age>0:music(x,y,age)
