extends SceneTree

func run_checked(label:String, args:Array, marker:String="")->bool:
	# --debug exposes GDScript warnings in headless mode. Keep the debugger non-interactive.
	var base:=["--headless","--debug","--skip-breakpoints","--ignore-error-breaks",
		"--path",ProjectSettings.globalize_path("res://")]
	var output:=[]
	var exit_code:=OS.execute(OS.get_executable_path(),base+args,output,true)
	var report:="\n".join(output).strip_edges()
	var failure:=""
	if exit_code!=0:failure="exit code "+str(exit_code)
	elif "ERROR:" in report or "WARNING:" in report:failure="Godot reported errors or warnings"
	elif marker!="" and marker not in report:failure="missing "+marker
	if failure!="":
		print(report)
		push_error("Failed %s (%s)"%[label,failure])
		return false
	print(report.right(900))
	return true

func _init()->void:
	# Check this script too, even if the caller launched it without --debug.
	if not run_checked("test runner",["--check-only","--script",get_script().resource_path]):
		quit(1)
		return
	if not run_checked("startup",["--quit-after","3"]):
		quit(1)
		return
	print("PASS startup")
	if not run_checked("theme reload",["--script","res://tests/theme_reload.gd"],"PASS theme reload"):
		quit(1)
		return
	var cases:={"catalog":"PASS catalog","reference":"Reference:","physics":"Physics checks=","campaign_run":"Campaign checks=","paint":"Painted orders","screens":"Rendered screens=","input_cases":"Input checks="}
	var ok:=0
	for script in cases:
		if not run_checked(script,["--script","res://tests/%s.gd"%script],cases[script]):
			quit(1)
			return
		ok+=1
	print("PASS ",ok," suites · ",Engine.get_version_info().string," · ",OS.get_name()," · rules ",Ballistics.RULES)
	quit(int(ok<7))
