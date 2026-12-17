class_name Mechanisms
extends RefCounted

static func pos(f: Array, t: float) -> Vector2:
	var p := Vector2(f[1],f[2])
	match f[0]:
		"arm","needles","needle2","bus": p.x+=f[4]*sin(TAU*t/f[5]+f[6])
		"lift": p.y+=f[4]*sin(TAU*t/f[5]+f[6])
	return p

static func speed(f: Array,t: float) -> float:
	return f[4]*TAU/f[5]*cos(TAU*t/f[5]+f[6])

const MATERIALS := {
	"cloth":[0,.5,550,.55], "wood":[.16,.68,430,.9], "glass":[.23,.82,260,.95],
	"stone":[.21,.61,510,1], "metal":[.36,.79,305,1], "rubber":[.62,.89,350,.65],
	"net":[.08,.40,630,.45], "nest":[0,.42,630,.42], "water":[0,.40,640,.4],
	"tank":[0,.29,650,.45], "umbrella":[0,.34,570,.52], "balcony":[0,.49,545,.55],
	"plate2":[0,.36,580,.55],"plate3":[0,.33,590,.55],"bench":[0,.42,490,.75],
	"lift":[0,.32,790,.48], "canopy":[0,.4,610,.79], "antenna":[.15,.42,550,.95],
	"tray":[0,.5,550,.55],"ground":[0,.32,540,.95],"saucer":[0,.3,760,.5]
}

static func hardness(surface: String) -> float:
	return MATERIALS.get(surface,MATERIALS.wood)[3]
