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
platform("water",250,32,()=>{
    rect(0,5,250,27,"086393",4)
    path("0 6Q22 1 43 5T88 5T132 4T177 5T225 4L250 6V20H0Z","09a2c6")
    path("0 3Q22 0 43 3T88 3T132 3T177 3T225 3L250 3V10Q219 6 180 11T103 10T35 10L0 11Z","46d9df")
    line("0 3Q22 0 43 3T88 3T132 3T177 3T225 3L250 3",mint,2.4)
    for(const [x,y,w] of [[8,8,24],[33,15,12],[63,6,36],[121,17,13],[156,14,35],[203,7,23],[231,14,11]])rect(x,y,w,2.5,"b6fff1",1.3)
    rect(0,21,250,7,"237eaf")
    many(12,i=>rect(2+i*21,21,17,6,i%2?mint:"76cadd",1))
    rect(0,28,250,4,"124777")
    for(const x of [1,243])rect(x,0,6,29,milk,2)
})
platform("ripple",128,16,()=>{
    line("2 6Q5 11 33 12 M95 12Q123 12 126 7",white,2)
    line("9 2L22 3 M100 3H114 M41 13H60",mint,2)
})
platform("ring",138,38,()=>{
    oval(69,23,67,13,"134c7e")
    oval(69,17,67,14,"ac3245")
    oval(69,14,67,14,tomato)
    oval(69,14,55,6,"972843")
    oval(69,16,52,4,"48cfe4")
    path("15 6L34 2L42 9L29 10Z M123 6L104 2L96 9L109 10Z",milk)
    line("47 4Q68 1 86 4","ff9965",2)
})
platform("awning",190,24,()=>{
    many(10,i=>{
        const offset=9-i*2
        path(i*19+" 15l"+offset+" -15h17L"+(i+1)*19+" 15Z",i%2?milk:tomato)
        oval(19*i+9.5,15,9.5,9,i%2?"f9d7b5":red)
    })
    rect(7,0,176,3,gold,1)
    rect(0,12,190,4,"ea9a56",2)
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
    rect(0,3,232,26,"153e5591",5)
    many(18,i=>at(i*12+6,3,1,()=>{
        line("0 0L12 12L0 24 M12 0L0 12L12 24","bce7d9",1.9)
    }))
    rect(0,0,232,6,tomato,2);rect(0,25,232,5,ink,2)
    for(const x of [0,224]){
        rect(x,0,8,30,ink,3)
        dot(x+4,5,2,gold)
    }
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
