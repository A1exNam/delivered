extends SceneTree

func _init()->void:
	call_deferred("test")

func test()->void:
	var view:=WorldView.new()
	root.add_child(view)
	var count:=0
	for k in Book.LEVELS:
		var s:LevelSpec=Book.LEVELS[k]
		view.paint(s,0,-1,[],{},1)
		for n in [0,98,150,184]:
			var r:=ShotSim.simulate(k,n)
			view.paint(s,n,r.time,r.parts,r,2.0)
			count+=1
	print("Painted orders and ",count," results, pool size ",view.get_child_count())
	view.free()
	quit(int(count!=240))
