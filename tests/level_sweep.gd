extends SceneTree

func _init() -> void:
	var selected:=""
	var tick:=-2
	var path:=""
	var reverse:=false
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--level="):selected=a.get_slice("=",1)
		if a.begins_with("--tick="):tick=a.get_slice("=",1).to_int()
		if a.begins_with("--out="):path=a.get_slice("=",1)
		if a=="--reverse":reverse=true
	var out:=FileAccess.open(path,FileAccess.WRITE) if path else null
	var keys:=Book.LEVELS.keys()
	var ticks:=range(-1,199)
	var failures:=0
	var total:=0
	if reverse:
		keys.reverse()
		ticks.reverse()
	for id in keys:
		if selected!="" and not id in selected.split(","):continue
		var rows:=[]
		for n in ticks:
			if tick!=-2 and tick!=n:continue
			var r:=ShotSim.simulate(id,n)
			total+=1
			if tick!=-2:print(JSON.stringify(r))
			var row:=[id,n,r.stars,r.room,r.path,r.photos,r.reply,r.hash,r.reason,snappedf(r.time,.001),r.parts,r.facts,r.limits,r.cups]
			if r.invalid or r.limits or r.cups.reduce(func(a,b):return a+b)!=(4 if r.parts[0][0]=="CF" else 0):failures+=1
			if out:out.store_line(JSON.stringify(row))
			rows.append(row)
		print(id," ",rows.size()," attempts / ",rows.filter(func(a):return a[2]==3).size()," perfect")
	if out:out.close()
	print("Sweep attempts=",total," failures=",failures)
	quit(int(total==0 or failures!=0 or (path!="" and not out)))
