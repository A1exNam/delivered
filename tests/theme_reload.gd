extends SceneTree

# The editor may compile a changed child before updating its cached base.
# Simulate the old field layout in this process only. Keep the disk sources
# intact so the analyzer sees the new API, as it does after a Git update.
var cached:Array[GDScript]=[]

func _init()->void:
	var fields:=RegEx.create_from_string('(?<!")\\b(travel|parcel_art|district|outline|enamel|edge|gleam|accent|shade|liquid|foam)\\b')
	for path in ["res://world/ride_art.gd","res://world/art_layer.gd"]:
		var base:GDScript=load(path)
		if base==null:
			quit(1)
			return
		base.source_code=fields.sub(base.source_code,"cached_$1",true)
		if base.reload()!=OK:
			push_error("Cannot prepare cached base "+path)
			quit(1)
			return
		cached.append(base)
	var ok:=true
	for path in ["res://world/ride_actors.gd","res://world/travel_rides.gd","res://ui/hud.gd","res://world/relay_view.gd","res://world/world_view.gd"]:
		var child:GDScript=load(path)
		if child==null or not child.can_instantiate():
			push_error("Reload failed for "+path)
			ok=false
	if ok:print("PASS theme reload")
	quit(int(not ok))
