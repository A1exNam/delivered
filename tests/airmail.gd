# Recompute with -- --bake. Uses actual collision and campaign rules.
extends SceneTree

func _init():
	var baking:bool="--bake" in OS.get_cmdline_user_args()
	var count:=0
	var g:=GameFlow.new()
	g.session.coast=true
	var routes:={}
	for id in Coast.ORIGINAL:
		g.prepare(id)
		g.guide=0
		var bands:=g.goal_bands()
		var jobs:=[]
		var learning:=TourGoals.task(id)=="learn"
		var early:=38 if learning else 16
		var late:=24 if learning else 16
		for n in range(45,199):
			var impulse:=AirMail.power(id,n)
			if not baking and not impulse:continue
			var band:=g.closest_band(Ballistics.wheel(n))
			if baking and (n<band[0]-early or n>band[1]+late or bands.any(func(b):return n>=b[0] and n<=b[1])):continue
			if not baking:
				assert(g.grade_order(ShotSim.simulate(id,n)).stars==0)
			var success:=false
			for force in AirMail.IMPULSES if baking else [impulse]:
				var sim:=ShotSim.new(g.level,n)
				for j in AirMail.FIRE:sim.step()
				if sim.core.room!=-1 or sim.core.resting or sim.core.lost or sim.core.x>=g.level.x-12:break
				AirMail.launch(sim,force)
				var r:=g.grade_order(sim.run())
				if not r.invalid and r.stars>0 and r.limits==0:
					if not jobs.is_empty() and jobs.back()[1]==n-1 and jobs.back()[2]==force:
						jobs.back()[1]=n
					else:jobs.append([n,n,force])
					count+=1
					success=true
					break
			assert(baking or success)
		if jobs:routes[id]=jobs
		if baking:print(id," ",jobs.size())
	print("Rescues ",count," / ",routes.size()," levels")
	if baking:
		var src:=FileAccess.get_file_as_string("res://flow/airmail.gd")
		var rows:PackedStringArray=[]
		for id in routes:rows.append('\t"'+id+'":'+JSON.stringify(routes[id])+',')
		var body:="const JOBS:={\n"+"\n".join(rows)+"\n}"
		var output:=FileAccess.open("res://flow/airmail.gd",FileAccess.WRITE)
		output.store_string(src.substr(0,src.find("const JOBS"))+body+src.substr(src.find("\n\nstatic func power")))
		output.close()
	quit(int(count==0))
