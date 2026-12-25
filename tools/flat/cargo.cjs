// Keep each loose part independent so the same drawing works on the
// launch pad, in flight, inside a room, and in the order thumbnails.
const {art,rect,oval,dot,path,line,group,at,many,star,ink,marine,blue,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white,plum}=require("./draw.cjs")
const part=(key,w,h,fn)=>art("cargo/"+key,w,h,fn)

function coffee(){
    path("5 9H45L40 71Q40 75 35 75H16Q10 75 10 71Z",milk)
    path("6 26H44L42 60H9Z",teal)
    rect(5,0,40,10,ink,3)
    rect(0,6,50,9,ink,3)
    at(25,43,1,()=>{
        oval(0,0,8,12,milk)
        line("0 -11C-6 -2 5 2 0 11",teal,2)
    },31)
}
part("coffee/cup",50,75,coffee)
part("coffee/cup_tipped",72,78,()=>at(0,18,.81,coffee,-20))
part("coffee/lid",30,6,()=>rect(0,0,30,6,ink,2))
part("coffee/spill",70,35,()=>{
    oval(23,18,22,13,"944737")
    oval(46,20,18,9,"944737")
    dot(64,5,4,"944737")
})
part("coffee/tray",126,68,()=>{
    path("1 44H125L120 64Q119 68 114 68H12Q7 68 6 64Z","ae5533")
    rect(0,42,126,7,sun,3)
    path("2 49H124L120 63H6Z","e8964a")
    many(4,i=>rect(5+i*31,49,22,10,"ffbb66",4))
})
part("coffee/cup_row",120,50,()=>many(4,i=>at(30*i,2,.6,coffee)))
part("tv/body",124,72,()=>{
    rect(0,0,124,72,ink,8)
    rect(4,4,116,55,"397895",5)
    rect(5,61,114,6,"2c405d",2)
    dot(112,64,2,tomato)
})
part("tv/glass",124,72,()=>{
    path("32 4H61L29 59H5V53 M74 4H84L52 59H42Z","b0e8eb7c")
    rect(93,9,20,3,mint,1)
})
part("tv/screen_on",45,30,()=>{
    for (const [i,c] of [gold,sea,mint,tomato,ink].entries())rect(i*9,0,9,27,c)
})
part("tv/stand",60,19,()=>{
    rect(22,0,16,16,ink)
    rect(0,13,60,6,ink,3)
})
function crack(){
    line("0 44L20 37L33 42L48 31L57 48L74 49L83 62 M48 31L46 18L65 0 M49 31L74 21L84 24L100 19 M45 28L27 15L14 15",white,3)
}
for(const prefix of ["tv","tank"])part(prefix+"/crack",100,64,crack)
part("tank/base",110,80,()=>rect(1,68,108,12,ink,4))
part("tank/glass",110,80,()=>{
    rect(2,4,106,74,"53cdd7",5,ink,4)
    path("5 45L31 6H45L5 68",mint)
})
part("tank/spring",60,60,()=>line("4 3H56L4 22H56L4 42H56L4 57H56",ink,5))
part("fridge/body",76,128,()=>{
    rect(2,3,72,125,teal,10)
    rect(8,6,60,110,"d4fff4",6)
    for(const y of [41,76,105]){
        rect(20,y-19,11,19,tomato,3)
        rect(36,y-25,13,25,gold,4)
        rect(13,y,51,4,teal,2)
    }
    rect(9,117,58,11,ink,3)
})
part("fridge/door",72,123,()=>{
    rect(0,0,72,123,sea,10)
    rect(0,0,65,119,mint,10)
    rect(0,41,72,5,teal)
    rect(10,10,28,4,milk,2)
    rect(9,103,29,5,sea,2)
    rect(9,110,29,3,sea,2)
})
part("fridge/handle",11,45,()=>{
    rect(0,2,11,43,teal,5)
    rect(0,0,8,40,milk,4)
})
part("fridge/magnet",40,40,()=>{
    rect(1,1,38,38,milk,4)
    rect(5,5,30,26,mint,2)
    dot(25,13,6,gold)
    path("5 25L14 12L27 31H5Z",teal)
    path("15 31L28 19L35 25V31Z",marine)
})
part("piano/body",136,72,()=>{
    rect(9,0,118,61,"482d51",5)
    rect(0,1,136,34,"31365a",5)
    rect(8,3,120,19,ink,3)
    line("14 8H122",gold,2)
    rect(0,33,136,16,ink,2)
    rect(0,46,136,4,"a16859",2)
    for(const x of [61,72])rect(x,58,6,11,gold,3)
})
part("piano/keys",120,18,()=>{
    rect(0,0,120,18,milk,2)
    many(14,i=>{
        const x=i*8.5
        rect(x,0,1,18,"9e9092")
        if([1,2,4,5,6].includes(i%7))rect(x-1.5,0,4,11,ink)
    })
})
part("piano/lid",136,27,()=>{
    rect(4,6,128,21,"3d4567",3)
    rect(0,0,136,9,ink,3)
    rect(7,9,122,3,gold)
    rect(55,16,26,6,gold,3)
})
part("piano/leg",15,24,()=>{
    path("0 0H15L12 23H3Z",ink)
    rect(2,18,11,6,gold,1)
})
part("sofa/body",152,76,()=>{
    rect(16,0,120,55,"126f85",15)
    rect(20,0,55,44,sea,13)
    rect(77,0,55,44,sea,13)
    for(const x of [13,126])rect(x,62,12,14,"823b38",2)
    rect(4,40,144,28,teal,8)
    rect(17,38,118,17,mint,8)
    for(const x of [0,125]){
        rect(x,31,27,34,teal,10)
        dot(x+13.5,34,13.5,sea)
        dot(x+13.5,34,6,teal)
    }
})
part("sofa/cushion",44,38,()=>{
    path("0 2Q23 6 43 0Q39 20 43 38Q20 34 0 38Q4 20 0 2",orange)
    path("0 2Q19 7 42 0Q25 11 33 31Q12 28 0 38Q6 21 0 2",sun)
    path("21 8L31 18L21 28L11 18Z",tomato)
    dot(21,18,4,milk)
})
part("sofa/foot",16,20,()=>path("0 0H16L12 20H4Z",plum))
function balloon(){
    path("19 50 C11 47 1 37 1 22C1 -7 39 -7 39 22 Q39 39 22 50L25 55H15Z",white)
    path("11 43Q34 40 34 8Q48 33 21 50Z","69274a32")
    line("7 20Q8 12 15 9","fff6eb",4)
}
part("balloons/bunch",40,55,balloon)
part("balloons/string",15,80,()=>line("7 0C20 22 0 34 7 80",ink,2))
part("balloons/weight",53,30,()=>{
    rect(2,3,49,27,tomato,3)
    rect(0,0,53,9,gold,2)
    rect(21,0,11,30,milk)
})
part("balloons/knot",60,48,()=>{
    path("30 22C-16 -35 -6 37 28 27L9 46L31 37L53 48L33 28C74 30 62 -27 30 22",red)
    dot(30,24,8,tomato)
})
part("balloons/popped",80,80,()=>star(40,40,78,tomato))

function pizza(){
    path("1 16Q42 -4 81 16L41 98Z",gold)
    line("7 17Q41 0 75 17","cb5d31",14)
    for(const [x,y] of [[23,33],[56,32],[42,55]])dot(x,y,10,tomato)
}
function box(){
    rect(3,0,104,21,"ac3639",3)
    rect(3,3,104,14,"ffe8af")
    rect(0,0,110,6,tomato,2)
    for(const x of [6,72])many(5,i=>rect(x+i*6,6+(i%2)*5,5,5,tomato))
    path("38 6 H71L67 12H42Z",red)
}
part("pizza/box",110,21,box)
part("pizza/bundle",110,21,box)
part("pizza/lid",110,10,()=>rect(0,0,110,10,tomato,2))
part("pizza/slice",82,100,pizza)
part("egg/whole",70,92,()=>{
    path("35 0C73 0 91 92 35 92C-21 92 -3 0 35 0",milk)
    path("53 10C79 36 77 92 34 92C21 92 10 86 6 77Q63 92 53 10","f9cf89")
    for(const [x,y,r] of [[24,22,4],[34,17,2],[48,36,6],[18,61,5],[35,73,3],[14,40,2]])dot(x,y,r,"f1ab60")
})
part("egg/crack",50,80,()=>line("18 1L36 30L24 37L37 48L25 63L34 78 M26 37L10 31L0 38",plum,4))
for(const side of ["left","right"])part("egg/shell_"+side,52,44,()=>path("0 4L13 14L19 0L30 11L46 0L52 21Q13 71 0 4",milk))
part("egg/chick",64,64,()=>{
    // Wings, breast and a pair of swept feathers above the round head.
    for(const flip of ["","translate(64 0) scale(-1 1)"])group(flip,()=>{
        path("21 44C13 42 5 33 2 35Q-1 39 5 44Q0 45 8 50Q14 54 21 51Z","ef8b28")
        path("21 44C13 41 5 32 2 35Q0 39 8 44Q3 45 12 48L19 49Z",sun)
    })
    oval(32,44,18,14,gold)
    oval(32,50,12,8,sun)
    path("30 14C14 2 26 -6 33 8C40 -5 49 6 36 14Z",orange)
    oval(32,26,23,18,"f29224")
    oval(32,25,23,17.5,"ffd339")
    path("14 18Q22 6 38 10Q25 10 18 19Q14 23 14 18Z","ffed8e")
    for(const x of [22,42]){
        dot(x,24,4.1,ink)
        dot(x-1,22.5,1.45,white)
        oval(x<32?17:47,31,4.5,2.8,"ff8963")
    }
    path("25 30H39Q32 42 25 30",red)
    path("24 30Q32 22 40 30L32 32Z",orange)
    // A shallow, speckled shell leaves both wings and the belly visible.
    path("10 48L18 53L24 48L32 54L41 48L47 53L54 49Q52 64 32 64Q14 64 10 48Z",milk)
    path("43 50L47 53L54 49Q52 64 32 64Q21 64 16 59Q37 65 43 50Z","f9cf89")
    dot(24,56,1.9,"f1ab60")
    dot(33,59,1.3,"f1ab60")
})
part("duck/body",104,90,()=>{
    path("54 22 C65 -1 104 6 99 37 Q99 48 87 54 C112 70 85 90 55 90 Q5 90 1 36 Q20 54 54 43 Q47 33 54 22",gold)
    path("2 36Q16 63 42 59Q61 54 57 39 C50 17 90 7 95 25 Q80 1 57 17Q43 26 54 43Q17 52 2 36",sun)
    path("15 54Q46 61 50 50C76 46 75 76 43 74Q27 74 15 54",orange)
    path("15 51 Q37 59 52 48Q68 48 64 60Q47 81 15 51",sun)
    path("19 80Q49 90 92 74Q87 91 54 90Q30 90 19 80","fa932d")
    dot(80,30,6,ink)
    dot(82,28,2,white)
    oval(71,40,7,4,"ff876b")
})
part("duck/beak",24,16,()=>{
    path("1 1Q8 4 22 1Q23 7 18 9Q22 16 8 15Q-2 15 1 1",tomato)
    path("0 1L24 0Q25 9 3 9",orange)
})
part("duck/crown",34,24,()=>{
    path("2 5L11 12L17 2L23 12L32 5L29 23H5Z",sun,red,2)
    for(const x of [2,17,32])dot(x,x==17?3:5,2.3,red)
    dot(17,16,3,tomato)
})
for(const [i,key] of ["folded","stage_1","stage_2","stage_3","open"].entries()){
    part("pool/"+key,160,108,()=>{
        const n=5+i*3
        for(let j=0;j<3;j++){
            let y=73-j*32
            rect(3,y,154,34,teal,n)
            rect(3,y,154,26,[sea,blue,sea][j],n)
            rect(17,y+4,48,5,mint,3)
        }
        oval(80,16,77,16,mint)
        oval(80,16,63,9,marine)
        if(i<4)for(const x of [44,106])rect(x,3,10,104,ink,4)
    })
}
part("pool/valve",32,32,()=>{dot(16,16,16,milk);dot(16,16,12,tomato)})
part("pool/puncture",40,40,()=>{star(20,20,40,sun);line("12 29L27 12",ink,6)})
