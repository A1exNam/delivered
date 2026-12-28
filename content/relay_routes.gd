class_name RelayRoutes
extends RefCounted

# A station is a real support. A suffix names an object in the incoming
# arc. Rows are in map order, not original library or replay order.
const REMIX:={
	6:"airship:pinwheel",
	9:"shade bubble",
	11:"roof spring",
	12:"keys drum:bell",
	13:"jet fan:pinwheel",
	14:"crane spring:paper",
	15:"board dolphin ball",
	16:"airship net:paper",
	17:"roof shade:pinwheel",
	18:"jet dolphin bubble",
	19:"cart ball:balloon",
	20:"bubble dolphin spring:bell",
	21:"dolphin:balloon ball spring",
	22:"cart fan:paper belt",
	23:"shade airship:pinwheel net",
	24:"truck jet:paper crane",
	25:"keys drum:bell keys",
	26:"cart ball:balloon shade",
	27:"fan:pinwheel bubble airship",
	28:"spring:bell jet cart",
	29:"truck crane:paper board",
	30:"net spring:balloon roof board",
	31:"lift fan:pinwheel airship:paper",
	32:"cart jet:glass dolphin cups",
	33:"keys:bell crane drum:paper",
	34:"roof truck:balloon jet:pinwheel",
	35:"truck jet:bell ball net",
	36:"crane:bell keys:paper drum",
	37:"lift board:pinwheel bubble:balloon",
	38:"shade cart:bell ball cups",
	39:"steel:paper lift:glass crane",
	40:"board jet:balloon bubble fan:pinwheel",
	41:"steel belt:paper crane:glass fan",
	42:"fan:pinwheel airship crane:paper net",
	43:"lift belt:glass spring truck:paper",
	44:"cart:balloon crane fan:pinwheel airship",
	45:"roof spring:paper fan net:balloon",
	46:"truck jet:pinwheel bubble:paper airship",
	47:"crane belt:glass truck jet:paper",
	48:"board fan:pinwheel net ball:balloon",
	49:"cart:bell board dolphin:balloon cups",
	50:"keys:bell drum fan:paper cart"
}
const NEW:=[
	["Glass Arcade","DU","board:glass dolphin bubble shade:balloon"],
	["Paper Route","PZ","roof net:paper spring:paper airship"],
	["Crash Test","TV","steel:paper crane truck:glass spring"],
	["Pop the Top","EG","keys:glass drum:bell bubble spring"],
	["Window Wash","AQ","lift:glass jet dolphin:balloon shade:pinwheel"],
	["Tank Transfer","AQ","truck:pinwheel jet lift belt:glass"],
	["Sheet Music","PN","keys:paper drum:bell keys:glass board"],
	["Sky Lanterns","BA","crane:paper airship net:pinwheel fan:paper"],
	["Soda Shop","CF","airship:glass cart ball:balloon cups:paper"],
	["Breakthrough","CA","board:glass lift:paper spring:glass drum"],
	["Bell Hop","EG","switch:bell keys:gate drum airship:paper"],
	["Drawbridge","SO","roof:paper switch lift:gate net:pinwheel"],
	["Domino Dash","PZ","domino:paper cart:gate spring:balloon drum"],
	["Clock Tower","TV","crane:bell switch drum:gate keys:bell"],
	["Catapult","AQ","lever:glass vault:gate jet dolphin:pinwheel"],
	["Door Service","FR","truck:bell lever belt:gate crane:paper"],
	["Wind Chimes","BA","fan:bell switch shade:gate airship net:pinwheel"],
	["Off Beat","PN","keys:bell domino drum:gate board keys:paper"],
	["Chain Drive","DU","ball:balloon lever:bell net:gate shade dolphin"],
	["Fireworks","CA","switch:glass vault:gate drum:paper spring keys:bell"],
	["Beach Party","DU","ball:balloon board:paper dolphin jet:pinwheel truck"],
	["Pizza Rally","PZ","cart:balloon ball board:paper jet:pinwheel roof"],
	["Four to Go","CF","ball:balloon shade:paper dolphin jet cups:bell"],
	["Billiard Hall","TV","steel:balloon ball:glass spring:paper crane drum"],
	["Head Start","EG","lever ball:gate crane:balloon truck jet:paper"],
	["Tug of War","SO","crane:bell switch ball:gate net:balloon airship"],
	["Solo Chorus","PN","keys:balloon ball:bell keys drum:paper airship"],
	["High Tea","CF","roof:glass cart:balloon shade jet:bell cups"],
	["House Move","FR","truck:balloon steel crane:glass belt:paper spring"],
	["Flying Brunch","CF","switch:balloon ball:gate board:paper dolphin cups:bell"],
	["Switchback","DU","turn:paper sling:bell fan airship:pinwheel net"],
	["Rooftop Run","PZ","roof:paper lever:glass belt:gate spring:balloon cart"],
	["U Turn","TV","turn:glass sling cart:bell ball:balloon truck:paper"],
	["Wind Tunnel","BA","belt:paper fan:balloon airship bubble:pinwheel fan:glass"],
	["Two Towers","EG","turn:paper sling:bell roof shade:balloon net:pinwheel"],
	["Reverse Gear","FR","turn:bell sling truck:glass jet:pinwheel crane:paper"],
	["Through Town","SO","truck:paper lift:glass belt:bell fan crane:pinwheel"],
	["Bounce Back","AQ","turn:paper sling ball:balloon jet:pinwheel dolphin:bell"],
	["Round Trip","PN","turn:bell sling keys drum:paper spring:bell keys:glass"],
	["Spiral Café","CF","turn:paper sling:bell cart ball:balloon jet cups:glass"],
	["Rush Hour","PZ","roof:glass switch:balloon belt:gate board truck:paper jet"],
	["Disco Duck","DU","ball:balloon keys:bell fan:glass bubble dolphin:pinwheel drum"],
	["Freight Train","FR","lever:glass cart:gate belt:bell truck crane:paper spring"],
	["Bounce House","SO","shade:paper spring:bell ball:glass net jet airship:pinwheel"],
	["Crystal Reef","AQ","fan:glass domino:bell lift:gate jet:pinwheel dolphin bubble"],
	["Encore","PN","keys:bell lever:paper drum:gate fan:glass keys drum:bell"],
	["Sky Parade","BA","net:balloon crane:paper fan:glass airship:pinwheel shade bubble"],
	["Last Orders","CF","switch:bell cart:gate ball:balloon jet:pinwheel dolphin cups:glass"],
	["Golden Egg","EG","turn:glass sling:bell board jet:paper bubble:pinwheel dolphin"],
	["Grand Finale","CA","truck jet:pinwheel dolphin:balloon switch:glass vault:gate drum:paper keys"]
]

static func build(slot:int,source:LevelSpec,load_spec:CargoSpec)->LevelSpec:
	var level:=LevelSpec.new()
	var recipe:String
	if slot<=50:
		recipe=REMIX[slot]
		level.id=source.id
		level.order=source.order
		level.title=source.title
		level.cargo=source.cargo
		level.reply=source.reply
	else:
		var row:Array=NEW[slot-51]
		recipe=row[2]
		level.id=str(slot)
		level.order=slot
		level.title=row[0]
		level.cargo=load_spec
	level.district=posmod(slot*3+floori(slot/5.0),5)
	level.route=posmod(slot*7+floori(slot/10.0),10)
	level.difficulty=slot
	level.goal="%d%s"%[1+slot%7,["A","B","C","D"][slot%4]]
	level.floor_y=float([366,408,353,390,428,380,416][slot%7])
	level.y=level.floor_y-106
	level.h=290
	level.tx=level.x+109
	level.tolerance=18
	level.surface="nest" if level.cargo.id=="EG" else "cloth"
	level.rooms=[[level.goal,level.y,level.h,level.surface,level.floor_y,-48,255]]
	level.reaction="Right on cue!"
	if slot in [19,35,44,46,54,63,69,71,79,86,91,97]:
		level.x=946
		level.tx=level.x+109
		level.bus=[32,3.8,slot*.85]
	elif slot in [26,28,32,38,50,53,58,65,68,72,77,83,87,93,95,98,100]:
		level.tray=[29,3.2,slot*.61]
	elif slot==49:
		# Leave the right-hand saucer clear of the rolling tray.
		level.tx=level.x+89
		level.tray=[9,2.25,2]
	level.relay=RelayLayout.plan(level,recipe.split(" "),slot)
	return level
