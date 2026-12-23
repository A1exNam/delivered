class_name PierArt
extends RefCounted

# Keep the original transparent sheets. Each sprite is a view into one of
# them so the game can draw a detached tier without its neighbours.
const KIT:=preload("res://art/pier/kit.png")
const STREET:=preload("res://art/pier/facade.png")
const WALLS:=preload("res://art/pier/interiors.png")
const DETAILS:=preload("res://art/pier/decor.png")
const INTERIORS:={
	"pier/rose":Rect2(0,2,1254,617),
	"pier/sea":Rect2(0,628,1254,625),
	"pier/open_rose":Rect2(165,2,914,617),
	"pier/open_sea":Rect2(155,628,942,625),
}
const DECOR:={
	"coast/palm":Rect2(51,11,546,627),
	"coast/pot":Rect2(623,61,610,557),
	"room/table":Rect2(9,850,670,222),
	"pier/cloth":Rect2(9,850,670,115),
	"pier/ledge":Rect2(9,850,670,50),
	"room/bowl":Rect2(695,705,515,440),
}
const FACES:={
	"calm":preload("res://art/pier/town.png"),
	"surprise":preload("res://art/pier/shock.png"),
	"joy":preload("res://art/pier/laugh.png"),
}
const PROPS:={
	"cargo/cake/tier_bottom":Rect2(12,122,493,217),
	"cargo/cake/tier_middle":Rect2(552,132,437,205),
	"cargo/cake/tier_top":Rect2(94,442,342,295),
	"room/fish":Rect2(548,407,461,337),
	"room/fish_tank":Rect2(10,862,489,222),
	"room/dish":Rect2(527,931,485,83),
	"van/ramp":Rect2(11,1261,490,189),
	"pier/cabinet":Rect2(522,1231,491,243),
}
const EXTERIOR:={
	"pier/clay":Rect2(20,95,1214,181),
	"pier/glaze":Rect2(20,348,1214,183),
	"room/sill":Rect2(9,612,1236,119),
	"pier/flowers":Rect2(10,781,1232,205),
	"pier/brake":Rect2(25,1044,1202,172),
	"pier/chevron":Rect2(529,1044,209,172),
	"pier/left":Rect2(25,1044,100,172),
	"pier/right":Rect2(1119,1044,108,172),
}
# Resting, startled and cheering. Align to the bottom of each bust.
const PEOPLE:={
	"bride":[Rect2(11,4,343,352),Rect2(48,29,300,320),Rect2(26,13,325,342)],
	"groom":[Rect2(367,6,341,350),Rect2(395,34,306,315),Rect2(378,13,315,342)],
	"neighbor":[Rect2(720,15,347,341),Rect2(750,30,300,319),Rect2(726,25,324,330)],
	"barista":[Rect2(1100,4,334,352),Rect2(1122,15,278,334),Rect2(1099,12,314,343)],
	"chef":[Rect2(1,364,348,355),Rect2(26,375,322,334),Rect2(16,372,324,345)],
	"mover":[Rect2(361,369,361,350),Rect2(384,378,333,331),Rect2(363,375,349,342)],
	"waiter":[Rect2(740,372,315,347),Rect2(753,388,297,321),Rect2(744,375,297,342)],
	"guest":[Rect2(1104,368,328,351),Rect2(1107,376,314,333),Rect2(1104,376,316,341)],
	"conductor":[Rect2(3,729,336,355),Rect2(29,744,303,325),Rect2(23,728,309,345)],
	"worker":[Rect2(369,727,315,357),Rect2(397,739,280,330),Rect2(382,728,302,345)],
	"passenger":[Rect2(721,736,354,348),Rect2(734,745,325,324),Rect2(728,743,333,330)],
	"tourist":[Rect2(1102,737,337,347),Rect2(1122,749,297,320),Rect2(1111,738,318,335)],
}

static var TEXTURES:=make_atlas()

static func region(sheet:Texture2D,bounds:Rect2)->AtlasTexture:
	var sprite:=AtlasTexture.new()
	sprite.atlas=sheet
	sprite.region=bounds
	sprite.filter_clip=true
	return sprite

static func make_atlas()->Dictionary:
	var result:={}
	for key in PROPS:result[key]=region(KIT,PROPS[key])
	for key in EXTERIOR:result[key]=region(STREET,EXTERIOR[key])
	for key in DECOR:result[key]=region(DETAILS,DECOR[key])
	for key in INTERIORS:result[key]=region(WALLS,INTERIORS[key])
	for name in PEOPLE:
		var i:=0
		for emotion in ["calm","surprise","joy"]:
			result["people/"+name+"/"+emotion]=region(FACES[emotion],PEOPLE[name][i])
			i+=1
	return result
