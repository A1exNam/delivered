extends SceneTree

func _init()->void:
	var cases:={"catalog":"PASS catalog","reference":"Reference:","physics":"Physics checks=","campaign_run":"Campaign checks=","paint":"Painted orders","screens":"Rendered screens=","input_cases":"Input checks="}
	var ok:=0
	for script in cases:
		var log:=[]
		var exit:=OS.execute(OS.get_executable_path(),["--headless","--path",ProjectSettings.globalize_path("res://"),"--script","res://tests/%s.gd"%script],log,true)
		var report:="\n".join(log)
		print(report.strip_edges().right(900))
		if exit!=0 or not cases[script] in report or "ERROR:" in report or "WARNING:" in report:
			push_error("Failed "+script+" child exit="+str(exit))
			quit(1)
			return
		ok+=1
	print("PASS ",ok," suites · ",Engine.get_version_info().string," · ",OS.get_name()," · rules ",Ballistics.RULES)
	quit(int(ok<7))
