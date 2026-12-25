class_name PierArt
extends RefCounted

# Keep the original transparent sheets. Each sprite is a view into one of
# them so the game can draw a detached tier without its neighbours.
const FLEET:=preload("res://art/pier/fleet.png")
const DRIVERS:=preload("res://art/pier/drivers.png")
const WALL_ART:=preload("res://art/pier/murals.png")
const MURALS:=["groves","sunset","coffee","shoal","sails","meadow"]
const VENUES:=preload("res://art/pier/venues.png")
const SEAFRONT:={
	"pier/pool_arch":Rect2(10,10,668,370),
	"pier/pool_tile":Rect2(698,10,668,370),
	"pier/buoy":Rect2(1386,10,414,114),
	"pier/pool_step":Rect2(1830,10,174,150),
	"pier/board":Rect2(1386,147,345,54),
	"pier/kiosk_roof":Rect2(1386,222,372,90),
	"pier/ladder":Rect2(10,405,324,561),
	"pier/booth":Rect2(354,405,324,606),
	"pier/records":Rect2(698,405,480,591),
	"pier/canopy":Rect2(1198,405,516,96),
	"pier/bracket":Rect2(1780,240,240,180),
	"pier/music":Rect2(1198,528,660,408),
}
const KIT:=preload("res://art/pier/kit.png")
const STREET:=preload("res://art/pier/facade.png")
const WALLS:=preload("res://art/pier/interiors.png")
const DETAILS:=preload("res://art/pier/decor.png")
const INTERIORS:={
	"pier/rose":Rect2(10,10,680,420),
	"pier/sea":Rect2(710,10,680,420),
	"pier/open_rose":Rect2(10,450,680,420),
	"pier/open_sea":Rect2(710,450,680,420),
	"pier/wide_rose":Rect2(10,890,680,320),
	"pier/wide_sea":Rect2(710,890,680,320),
	"pier/wide_kitchen":Rect2(10,1230,680,320),
	"pier/workshop":Rect2(710,1230,680,320),
	"pier/cafe":Rect2(10,1570,680,420),
	"pier/music_room":Rect2(710,1570,680,420),
	"pier/open_cafe":Rect2(10,2010,680,420),
	"pier/open_music_room":Rect2(710,2010,680,420),
	"pier/breakfast":Rect2(10,2450,680,420),
	"pier/conservatory":Rect2(710,2450,680,420),
	"pier/gallery_rose":Rect2(10,2890,680,420),
	"pier/gallery_sea":Rect2(710,2890,680,420),
	"pier/library_gold":Rect2(10,3330,680,420),
	"pier/library_blue":Rect2(710,3330,680,420),
}
const WALL_PROPS:={
	"pier/clock":Rect2(10,3770,204,204),
	"pier/vinyl":Rect2(234,3770,204,204),
	"pier/pans":Rect2(458,3770,330,210),
	"pier/wide_pans":Rect2(808,3770,580,128),
}
const DECOR:={
	"pier/fan_stand":Rect2(8,1330,144,440),
	"pier/fan_fork":Rect2(168,1330,258,180),
	"pier/fan_guard":Rect2(450,1330,222,222),
	"pier/cafe_ledge":Rect2(694,1330,256,144),
	"coast/palm":Rect2(8,8,520,664),
	"coast/pot":Rect2(544,8,220,272),
	"room/table":Rect2(8,704,496,110),
	"pier/cloth":Rect2(8,834,496,48),
	"pier/cafe_table":Rect2(8,902,496,48),
	"pier/worktop":Rect2(8,970,496,48),
	"pier/coach_table":Rect2(8,1038,496,48),
	"pier/ledge":Rect2(8,1106,496,18),
	"pier/mat":Rect2(8,1144,396,42),
	"pier/inlay":Rect2(8,1206,336,30),
	"pier/coffee_bar":Rect2(544,704,456,579),
	"room/bowl":Rect2(782,8,232,180),
	"pier/photo":Rect2(544,301,249,168),
	"pier/songbook":Rect2(810,301,176,112),
	"pier/bench":Rect2(544,488,240,112),
	"pier/icebox":Rect2(802,454,100,120),
	"pier/pulley":Rect2(914,454,98,120),
}
const FACES:={
	"calm":preload("res://art/pier/town.png"),
	"surprise":preload("res://art/pier/shock.png"),
	"joy":preload("res://art/pier/laugh.png"),
}
const PROPS:={
	"cargo/cake/tier_bottom":Rect2(8,8,496,240),
	"cargo/cake/tier_middle":Rect2(520,8,496,240),
	"cargo/cake/tier_top":Rect2(8,264,496,240),
	"room/fish":Rect2(520,264,496,240),
	"room/fish_tank":Rect2(8,520,496,240),
	"room/dish":Rect2(520,520,496,240),
	"van/ramp":Rect2(8,776,496,240),
	"pier/cabinet":Rect2(520,776,496,240),
}
const EXTERIOR:={
	"pier/clay":Rect2(10,10,1100,120),
	"pier/glaze":Rect2(10,150,1100,120),
	"room/sill":Rect2(10,290,1100,50),
	"pier/flowers":Rect2(10,360,1100,142),
	"pier/brake":Rect2(10,522,432,96),
	"pier/stripe":Rect2(466,522,70,96),
	"pier/wheel_arrow":Rect2(690,522,114,96),
	"pier/swoop":Rect2(830,522,252,75),
}
# Four columns and three rows. The three sheets share one registration.
const PEOPLE:=["bride","groom","neighbor","barista","chef","mover","waiter","guest","conductor","worker","passenger","tourist"]
static var TEXTURES:=make_atlas()

static func region(sheet:Texture2D,bounds:Rect2)->AtlasTexture:
	var sprite:=AtlasTexture.new()
	sprite.atlas=sheet
	sprite.region=bounds
	sprite.filter_clip=true
	return sprite

static func make_atlas()->Dictionary:
	var result:={}
	# Three rows in tools/flat/fleet.cjs, drawn at 4x.
	for i in 3:
		result["fleet/body%d"%(i+1)]=region(FLEET,Rect2(16,16+i*560,1008,528))
		result["fleet/wheel%d"%(i+1)]=region(FLEET,Rect2(1056,16+i*560,192,192))
	result["fleet/flame"]=region(FLEET,Rect2(1056,1376,208,104))
	result["fleet/crumple"]=region(FLEET,Rect2(16,1696,256,256))
	result["fleet/smoke"]=region(FLEET,Rect2(304,1696,320,304))
	result["fleet/flash"]=region(FLEET,Rect2(656,1680,352,352))
	result["fleet/nut"]=region(FLEET,Rect2(1056,1696,80,80))
	for i in 5:
		for mood in 3:
			var face:String=["driver","driver_surprise","driver_blink"][mood]
			result["pier/%s%d"%[face,i+1]]=region(DRIVERS,Rect2(i*220+10,mood*220+10,200,200))
	for i in MURALS.size():
		result["mural/"+MURALS[i]]=region(WALL_ART,Rect2(10+i%2*740,10+floori(i/2.0)*380,720,360))
	result["mural/tiles"]=region(WALL_ART,Rect2(10,1150,1440,72))
	result["mural/coach"]=region(WALL_ART,Rect2(10,1240,1440,240))
	for key in SEAFRONT:result[key]=region(VENUES,SEAFRONT[key])
	for key in PROPS:result[key]=region(KIT,PROPS[key])
	for key in EXTERIOR:result[key]=region(STREET,EXTERIOR[key])
	for key in DECOR:result[key]=region(DETAILS,DECOR[key])
	for key in INTERIORS:result[key]=region(WALLS,INTERIORS[key])
	for key in WALL_PROPS:result[key]=region(WALLS,WALL_PROPS[key])
	for i in PEOPLE.size():
		var bounds:=Rect2(i%4*256+8,floori(i/4.0)*300+8,240,284)
		for emotion in FACES:
			result["people/"+PEOPLE[i]+"/"+emotion]=region(FACES[emotion],bounds)
	return result
