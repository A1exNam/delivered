extends SceneTree

var checks:=0
var failed:=0
func expect(ok:bool,tag:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<10:push_error(tag)

func check_braking()->void:
	var run:=BrakeRun.new(Book.LEVELS["01"])
	run.pressed_at=114
	var last_speed:=run.speed(114)
	var last_x:=run.center(114)
	var last_slip:=0.0
	for tick in range(115,114+BrakeRun.STOP+1):
		var slip:=run.rack_x(tick)-run.center(tick)-BrakeRun.RACK_X
		expect(run.speed(tick)<last_speed and run.center(tick)>last_x,"Progressive braking")
		expect(slip>last_slip and slip<52,"Rack travel")
		last_speed=run.speed(tick)
		last_x=run.center(tick)
		last_slip=slip
	expect(last_speed==0 and run.center(300)==last_x,"Rest without rolling backwards")
	var reach:=[]
	for hold in [6,BrakeRun.PEAK,BrakeRun.STOP+6]:
		var tick:int=run.pressed_at+hold
		var shot:=ShotSim.new(run.level,tick,false,run)
		expect(shot.n==tick and shot.core.x==run.rack_x(tick),"Release from current rack position")
		var x:=shot.core.x
		for i in 48:shot.step()
		reach.append(shot.core.x-x)
	expect(reach[1]>reach[0]+90 and reach[0]>reach[2]+30,"Range from timing")
	for id in Book.LEVELS:
		var level:LevelSpec=Book.LEVELS[id]
		var tick:=Coast.ideal(id)
		var road:=BrakeRun.new(level)
		road.pressed_at=tick-BrakeRun.PEAK
		var shot:=ShotSim.new(level,tick,false,road)
		expect(shot.run().hash==ShotSim.simulate(id,tick).hash,"Peak trajectory "+id)
		for frame in range(road.pressed_at,road.pressed_at+BrakeRun.STOP+1):
			road.advance_to(frame)
		expect(not road.crashed(),"Room to stop "+id)
		var runaway:=BrakeRun.new(level)
		for frame in 275:
			if runaway.advance_to(frame):break
		expect(runaway.crashed() and absf(runaway.hit_x+BrakeRun.NOSE-runaway.wall_x(runaway.hit_at))<.001,"Bumper contact "+id)

func _init()->void:
	check_braking()
	var report:Dictionary=JSON.parse_string(FileAccess.get_file_as_string("res://reports/regression_cases.json"))
	expect(report.cases.size()>=210 and report.fingerprint==Hints.SOURCE,"Cases")
	for sample in report.cases:
		var r:=ShotSim.simulate(sample.level,sample.tick)
		expect(not r.invalid and r.hash==sample.hash and r.stars==sample.stamps,sample.level+" "+str(sample.tick))
		expect(not r.limits and "timeout" not in r.facts,"contact stability")
	var controls:=ShotSim.simulate("01",150)
	expect(controls.stars==3 and absf(controls.parts[0][1]-1076.583)<.1,"real 01")
	var other:=ShotSim.simulate("01",98)
	expect(other.stars==0 and "F01" in other.photos and other.reply=="R01","Fish Cake")
	for j in 100:
		var test:=ShotSim.simulate(Book.LEVELS.keys()[j%60],(j*31)%199)
		expect(not test.invalid and controls.hash==ShotSim.simulate("01",150).hash,"100 interleaved")
	for c in ["01","05","07","20","29","35","38","42","49","50"]:
		for tick in [0,1,100,150,197,198,-1]:
			var r:=ShotSim.simulate(c,tick)
			for rate in [30,60,90,120,144]:
				var sim:=ShotSim.new(Book.LEVELS[c],tick,true)
				var fraction:=0
				while sim.result.is_empty():
					fraction+=120
					while fraction>=rate and sim.result.is_empty():
						sim.step()
						fraction-=rate
					if sim.frames:GameFlow.poses_at(sim,sim.t-.001)
				expect(sim.result.hash==r.hash,"%s @ %d"%[c,rate])
	var outward:=ShotSim.new(Book.LEVELS["01"],150)
	outward.core.room=0
	outward.core.x=989
	outward.core.y=252
	outward.core.vx=-442
	outward.core.vy=1
	expect(outward.run().stars==0 and "exit" in outward.facts,"return through opening")
	var high:=ShotSim.new(Book.LEVELS["01"],100)
	high.core.y=-200
	high.core.vx=20
	high.core.vy=-200
	expect(high.run().parts[0][2]>0 and not high.invalid,"gravity return")
	var egg:=ShotSim.new(Book.LEVELS["24"],100)
	egg.impact(egg.core,"edge",401,true)
	expect(egg.core.stage==1 and egg.bodies.size()==1,"unique heart")
	var bouquet:=ShotSim.new(Book.LEVELS["36"],140)
	for j in 3:bouquet.pop(bouquet.core)
	expect(bouquet.core.units==0,"no balloon lift")
	for k in ["20","48"]:
		var lift:=false
		var direct:=false
		for i in range(199):
			var r:=ShotSim.simulate(k,i)
			if not r.stars:continue
			if r.path=="direct":direct=true
			if r.path=="lift" and r.parts[0][6]==0 and r.parts[0][7]!="lift":lift=true
		expect(lift and direct,"alternative "+k)
	print("Physics checks=",checks," errors=",failed)
	quit(int(failed>0 or checks<1000))
