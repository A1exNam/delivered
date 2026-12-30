# Legacy booster trajectories use the original levels and contact goals.
# GameFlow now selects different routes and scores by wheel position.
extends SceneTree

func _init()->void:
	var baking:bool="--bake" in OS.get_cmdline_user_args()
	var count:=0
	var errors:=0
	var routes:={}
	for id in Coast.ORIGINAL:
		var scene:LevelSpec=Book.LEVELS[id]
		var bands:Array=TourWindows.BANDS[id][0]
		var jobs:=[]
		var learning:=TourGoals.task(id)=="learn"
		var early:=38 if learning else 16
		var late:=24 if learning else 16
		for n in range(45,199):
			var impulse:=AirMail.power(id,n)
			if baking:
				if bands.any(func(b):return n>=b[0] and n<=b[1]):continue
				if not bands.any(func(b):return n>=b[0]-early and n<=b[1]+late):continue
			elif not impulse:continue
			elif TourGoals.grade(scene,ShotSim.simulate(id,n)).stars!=0:
				push_error("Already delivered without boost at %s / %d"%[id,n])
				errors+=1
			var success:=false
			for force in AirMail.IMPULSES if baking else [impulse]:
				var sim:=ShotSim.new(scene,n)
				for j in AirMail.FIRE:sim.step()
				if sim.core.room!=-1 or sim.core.resting or sim.core.lost or sim.core.x>=scene.x-12:break
				AirMail.launch(sim,force)
				var r:=TourGoals.grade(scene,sim.run())
				if not r.invalid and r.stars>0 and r.limits==0:
					if not jobs.is_empty() and jobs.back()[1]==n-1 and jobs.back()[2]==force:
						jobs.back()[1]=n
					else:jobs.append([n,n,force])
					count+=1
					success=true
					break
			if not baking and not success:
				push_error("Boost failed at %s / %d"%[id,n])
				errors+=1
		if jobs:routes[id]=jobs
		if baking:print(id," ",jobs.size())
	print("Rescues ",count," / ",routes.size()," levels, errors=",errors)
	if baking:
		var src:=FileAccess.get_file_as_string("res://flow/airmail.gd")
		var rows:PackedStringArray=[]
		for id in routes:rows.append('\t"'+id+'":'+JSON.stringify(routes[id])+',')
		var body:="const JOBS:={\n"+"\n".join(rows)+"\n}"
		var output:=FileAccess.open("res://flow/airmail.gd",FileAccess.WRITE)
		output.store_string(src.substr(0,src.find("const JOBS"))+body+src.substr(src.find("\n\nstatic func power")))
		output.close()
	quit(int(count==0 or errors>0))
