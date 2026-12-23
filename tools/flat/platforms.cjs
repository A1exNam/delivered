// Surfaces use a strong leading edge at the point of contact.
const {art,rect,oval,dot,path,line,group,at,many,glint,wheel,
    ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
const platform=(id,w,h,fn)=>art("mech/"+id,w,h,fn)
platform("bus_body",500,550,()=>{
    rect(0,0,500,550,"ab3248",32)
    rect(0,4,500,513,tomato,30)
    rect(0,40,500,8,"f77350")
    rect(0,235,500,22,"be343e")
    rect(0,444,500,18,milk)
    rect(0,471,500,10,sun)
    rect(0,518,500,22,ink,11)
    rect(13,17,59,7,milk,3)
    rect(448,7,33,16,gold,7)
})
platform("bus_window",80,120,()=>{
    rect(0,0,80,120,"539daf",10)
    path("28 0H45L0 78V51 M76 8V26L20 119H7Z","aadbe1")
    rect(0,86,80,34,marine,6)
})
platform("bus_wheel",100,100,wheel)
platform("water",240,32,()=>{
    rect(0,3,240,29,teal,4)
    rect(0,3,240,22,"27c2dc",4)
    let wave="0 5"
    many(8,()=>wave+="q7.5 -7 15 0 t15 0")
    line(wave,mint,6)
    for(const [x,y,w] of [[10,16,28],[61,12,17],[94,20,52],[168,13,20],[210,16,18]])rect(x,y,w,3,milk,2)
})
platform("ripple",128,16,()=>oval(64,8,61,6,null,white,3))
platform("ring",134,20,()=>{
    oval(67,10,62,6,null,tomato,8)
    for(const x of [32,94])rect(x,2,11,16,milk,3)
})
platform("awning",190,24,()=>{
    rect(0,0,190,16,tomato,3)
    many(10,i=>{
        rect(19*i,0,19,14,i%2?milk:tomato)
        oval(19*i+9.5,14,9.5,10,i%2?"f9d7b5":red)
    })
})
platform("awning_stripe",20,24,()=>rect(0,0,20,24,milk,4))
platform("belt",220,20,()=>{
    rect(0,0,220,20,ink,10)
    many(11,i=>dot(10+i*20,10,7,"37536a"))
})
platform("belt_arrow",18,14,()=>path("0 3H8V0L18 7L8 14V11H0Z",sun))
platform("pad",115,24,()=>{
    rect(0,0,115,23,ink,7)
    rect(0,0,115,7,tomato,4)
    many(4,i=>at(12+i*25,9,1,()=>path("0 11L9 0L18 11H12L9 7L6 11Z",gold)))
})
for(const key of ["lift","tray","cart","lip","beam"])platform(key,140,22,()=>{
    rect(0,0,140,22,ink,5)
    rect(0,0,140,9,key=="cart"?sea:gold,3)
    for(const x of [11,20,116,125])path(x+" 0h6l-3 9h-6Z",ink)
    rect(42,13,56,4,milk,2)
})
platform("cable",12,140,()=>{
    rect(0,0,12,140,ink)
    rect(2,0,3,140,"64819b")
})
platform("gate",16,130,()=>{
    rect(0,0,16,130,red,3)
    many(7,i=>path("0 "+i*19+"l16 7v9l-16 -7Z",milk))
})
platform("hinge",40,40,()=>{dot(20,20,20,ink);dot(20,20,12,gold);dot(20,20,6,ink)})
platform("spring",40,32,()=>line("20 0V4H2L37 11L2 20L37 28H20V32",ink,4))
platform("pin",28,26,()=>{
    path("6 1L26 24L1 8",ink)
    dot(7,7,7,tomato)
})
platform("net",232,30,()=>{
    many(13,i=>at(i*18,0,1,()=>{
        line("0 0l16 29M16 0L0 29",milk,3)
    }))
    rect(0,0,232,5,tomato);rect(0,25,232,5,ink)
})
platform("nest",160,38,()=>{
    path("0 3Q72 -3 160 3L141 33Q80 43 19 33","9e513f")
    many(10,i=>line(i*13+4+" 5l20 19",orange,6))
    line("23 31L140 7M36 6L129 32",gold,6)
})
platform("fan",80,80,()=>{
    dot(40,40,40,ink)
    many(4,i=>group("rotate("+i*90+" 40 40)",()=>path("40 39C3 8 52 -7 50 19Q49 28 40 39",sea)))
    dot(40,40,9,sun)
})
platform("fan_ribbon",44,25,()=>path("0 7L22 7V0L44 13L22 25V18H0Z",milk))

const fx=(key,fn)=>art("fx/"+key,64,64,fn)
fx("puff",()=>{for(const [x,y,r] of [[15,38,15],[33,27,20],[48,37,16]])dot(x,y,r,milk)})
fx("skid",()=>rect(0,0,64,64,ink,15))
fx("trail_dot",()=>dot(32,32,31,milk))
fx("crumb",()=>path("12 9L48 4L62 35L33 58L5 45Z",gold))
fx("cream",()=>{many(4,i=>oval(i*15+9,32,10,i%2?29:19,milk))})
fx("splash",()=>path("33 62Q7 43 6 2Q45 29 33 62 M40 38Q40 8 61 15Q63 39 40 38","51eaf6"))
fx("drop",()=>path("32 0C34 14 57 27 57 41A25 22 0 0 1 7 41Q7 25 32 0",mint))
fx("impact_ray",()=>path("31 64L11 0H55Z",sun))
fx("confetti",()=>rect(0,0,64,64,white,5))
fx("note",()=>{
    path("15 48V9L57 2V43H50V15L22 20V48Z",ink)
    oval(12,50,11,9,ink);oval(46,45,11,9,ink)
})
fx("glint",()=>glint(32,32,64))
fx("flag",()=>path("9 64V0L62 12L16 26V64",tomato))
fx("crack",()=>line("4 38L39 29L57 7 M38 31L55 61",ink,4))
art("coast/burst",164,164,()=>many(10,i=>group("rotate("+36*i+" 82 82)",()=>{
    path("82 34L74 2H90Z",i%2?sun:milk)
})),[328,328])
