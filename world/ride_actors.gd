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
	draw_polyline(points,self.outline if serpent else self.shade,radius*2+4,true)
	draw_polyline(points,back,radius*2,true)
	for j in points.size():
		points[j].x-=radius*.61
	draw_polyline(points,belly,radius*.64,true)
	for j in range(3,24,3):
		var pos:=points[j]
		dot(pos.x+radius*(.68 if j%2 else 1.1),pos.y,radius*.14,self.edge)
	part("giant",x,y,size,size,.046*pulse)
	part("basin" if serpent else "foot",x,FLOOR-w*.39,w,w*.39)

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
	draw_polyline(path,Color("32536c"),size*.191,true)
	draw_polyline(path,Color("81a5b1"),size*.15,true)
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
		draw_line(joint,elbow,self.outline,39,true)
		draw_line(joint,elbow,self.enamel,28,true)
		draw_line(joint,elbow,self.gleam,7,true)
	dot(elbow.x,elbow.y,23,self.outline)
	dot(elbow.x,elbow.y,17,self.edge)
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
		1,6:winding_neck(x,y,w,pulse)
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
				var count:=maxi(1,roundi(depth/(w*.6)))
				var tier:=depth/count
				for i in count:
					part("chest",x+5*(i%2),bottom+tier*i,w,tier+1)
				line(x-w*.59,bottom+16,x-w*.26,bottom-4,10,Color("cc6240"))
				line(x+w*.59,bottom+16,x+w*.26,bottom-4,10,Color("f1ac55"))
			part("giant",x,y,size,size,.049*pulse)
		7,8,9:
			var size:=minf(w,FLOOR-y-28)
			var tip:=y+size*.48
			fountain(x,tip,FLOOR-23,age)
			part("basin",x,FLOOR-w*.39,w,w*.39)
			part("giant",x,y,size,size,.076*pulse)
			if self.district==8:gusts(x,y,w*.41,age)
