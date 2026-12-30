class_name TravelNames
extends RefCounted

# Public stop order. CargoSpec is shared with the physics library and replays.
const COURIERS:=["Cat","Mei","Kito","Scout","Ginger","Echo","Rex","Vega","Dawn","Ash"]

static func goods(spec:LevelSpec,coast:bool)->String:
	var slot:=TravelArt.order_slot(spec.id) if coast else 0
	if slot:return TravelArt.Orders.ITEMS[slot].name
	return spec.cargo.title

static func title(spec:LevelSpec,coast:bool)->String:
	var slot:=TravelArt.order_slot(spec.id) if coast else 0
	if slot:return TravelArt.Orders.ITEMS[slot].name
	return spec.title
