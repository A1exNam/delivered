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
    rect(0,0,80,120,ink,10)
    rect(4,5,72,110,"69b7ce",8)
    path("4 65Q27 29 48 53Q59 62 76 43V95H4Z","418b9f")
    path("4 67Q35 57 53 70Q64 76 76 64V91H4Z","286881")
    rect(4,80,72,31,"298496")
    line("9 86H35M40 95H70",mint,3)
    path("31 5H44L4 76V51 M76 8V26L23 115H10Z","e2fffd64")
    rect(5,94,70,18,"1a4668",5)
    rect(20,99,40,4,"5a87a0",2)
})
platform("bus_wheel",100,100,wheel)
platform("water",250,32,()=>{
    // Keep the entire playable surface clear of white goal posts.
    const crest="1 4Q15 0 31 3T64 3T101 4T138 3T178 4T215 3T249 4"
    rect(0,5,250,27,"125081",5)
    path(crest+"V21H1Z","068ec0")
    path(crest+"V10Q220 7 191 12T137 11T76 13T24 12L1 14Z","29d1d2")
    line(crest,"91f3df",2.5)
    for(const [x,y,w] of [[10,7,18],[25,15,26],[56,7,9],[91,14,28],[161,15,16],[205,8,31],[222,15,8]])rect(x,y,w,2.6,"c0fff3",1.3)
    path("0 4H4L12 21H0Z M250 4H246L238 21H250Z","11789e")
    rect(0,20,250,9,"106e9e",2)
    many(12,i=>rect(1+i*21,21,17,7,i%2?"86dace":"56b4da",1.5))
    rect(0,19,250,2,"8de9e5",1)
})
platform("ripple",128,16,()=>{
    line("2 6Q5 11 33 12 M95 12Q123 12 126 7",white,2)
    line("9 2L22 3 M100 3H114 M41 13H60",mint,2)
})
platform("ring",138,38,()=>{
    oval(69,24,67,13,"0c6388")
    oval(69,20,67,15,"ba3348")
    oval(69,15,67,14,"ff593a")
    oval(69,15,54,6,"a2344d")
    oval(69,17,52,4,"2bbfd2")
    path("13 7Q21 4 35 3L46 10Q32 11 25 12Z M125 7Q117 4 103 3L92 10Q106 11 113 12Z",milk)
    line("48 5Q64 2 88 5","ffab75",3)
    line("52 17Q67 15 83 17","97f4e3",2)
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
    rect(4,4,212,12,"37536a",6)
    for(const x of [10,210]){
        dot(x,10,6,sea)
        dot(x,10,3,ink)
    }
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
platform("nest",230,46,()=>{
    // A rolled willow rim and a bed of straw around the landing point.
    oval(115,41,82,5,"6e353b")
    path("3 16H227Q210 43 174 43H56Q20 43 3 16Z","843d36")
    path("5 16H225Q206 40 170 40H60Q24 40 5 16Z","d57542")
    many(15,i=>at(28+i*12.4,28-6*((i-7)/7)**2,1,()=>{
        path("0 1L4 13H10L7 1Z","a74c37")
        path("1 1L4 11H7L5 1Z","fda358")
    },(7-i)*3.2))
    line("22 29C53 41 177 41 208 29","fcb051",3.4)
    line("29 34C66 43 164 43 201 34","af4a35",2.3)
    oval(115,16,114,16,"a24b31")
    oval(115,15,113,15,"ffbf56")
    oval(115,16,103,12,"9c492c")
    oval(115,19,97,9,"ee9542")
    many(12,i=>at(39+i*13,18+3*Math.sin(i*1.7),1,()=>{
        path("-15 0Q-1 -8 16 0L13 2Q2 -2 -12 4Z",i%2?sun:"ffbb4b")
    },i%2?9:-9))
    many(18,i=>at(3+i*12.3,17+12*Math.sin(i*Math.PI/17),1,()=>{
        path("0 2Q2 -5 13 -2Q10 5 0 2Z","ffd476")
    },12-i*1.5))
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
