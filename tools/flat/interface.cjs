const {art,rect,oval,dot,path,line,group,at,many,heart,star,glint,
    ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
const {letter}=require("./courier.cjs")
const ui=(key,fn)=>art("ui/"+key,100,100,fn)
const button="e6402b", card="fffdf7"
function award(){
    star(50,52,98,gold)
    path("50 48L76 64L81 86Q83 97 72 92L50 80L28 92Q17 97 19 86L23 64Z","ff9c28")
}
function arrow(){line("14 50H84 M57 21L86 50L57 79",ink,13)}
function note(){
    path("28 74V19L85 7V65H74V29L39 36V74Z",ink)
    oval(24,75,17,14,ink);oval(69,66,17,14,ink)
}
function check(c){line("21 51L42 71L79 30",c,14)}
function replay(){
    line("25 27A36 36 0 1 1 15 60",ink,12)
    path("13 4L10 41L49 34Z",ink)
}
function lock(){
    line("29 43V30A21 21 0 1 1 71 30V43",ink,11)
    rect(13,40,74,52,ink,10)
    dot(50,65,8,milk)
}
ui("app",()=>{
    rect(0,0,100,100,tomato,23)
    for(let i=0;i<3;i++)rect(9+i*6,36+i*10,18-i*2,5,white,2)
    group("translate(33 33) skewX(-11) scale(.88)",letter)
})
ui("pause",()=>{for(const x of [22,57])rect(x,15,21,70,ink,7)})
ui("resume",()=>path("18 17Q18 6 28 12L84 43Q95 50 84 57L28 88Q18 94 18 83Z",ink))
for(const key of ["arrow_left","back"])ui(key,()=>group("translate(100 0) scale(-1 1)",arrow))
for(const key of ["arrow_right","next"])ui(key,arrow)
ui("routes",()=>{
    for(const x of [9,55])for(const y of [9,55])rect(x,y,36,36,x+y==110?tomato:ink,10)
})
ui("core_heart",()=>heart(50,50,97,"ed3555"))
ui("star",award)
ui("heart_plate",()=>dot(50,50,50,white))
ui("heart_dark",()=>heart(50,50,92,ink))
ui("dot",()=>dot(50,50,47,sun))
ui("check",()=>check(teal))
ui("lock",lock)
ui("pin",()=>{path("50 98Q14 57 14 38A36 36 0 1 1 86 38Q86 57 50 98",tomato);dot(50,38,16,white)})
ui("close",()=>line("18 18L82 82 M18 82L82 18",ink,14))
ui("music",note)
ui("retry",replay)
ui("replay",replay)
ui("challenge",()=>{
    for(const side of [-1,1]){
        group("translate(50 0) scale("+side+" 1)",()=>{
            path("13 26H47Q48 60 13 58",null,orange,7)
        })
    }
    rect(44,48,12,35,gold)
    rect(24,81,52,10,ink,3)
    path("18 13H82Q84 70 50 70Q17 70 18 13",gold)
    star(50,38,36,milk)
})
for(const key of ["sound_on","sound_off"])ui(key,()=>{
    path("7 30H25L52 8V92L25 69H7Z",ink)
    if(key=="sound_on")line("65 32Q83 50 65 68M79 18Q110 50 79 82",ink,9)
    else line("65 35L92 63M65 63L92 35",red,9)
})
ui("settings",()=>{
    many(8,i=>group("rotate("+45*i+" 50 50)",()=>rect(40,3,20,24,ink,5)))
    dot(50,50,34,ink)
    dot(50,50,17,white)
})
ui("daily",()=>{
    rect(5,14,90,79,ink,12);rect(12,34,76,52,white,8)
    line("26 5V22 M74 5V22",tomato,10)
    star(50,60,42,gold)
})
ui("garage",()=>{
    path("5 38L50 8L95 38V92H5Z",tomato)
    rect(19,43,62,49,ink,4)
    many(3,i=>rect(23,49+i*14,54,6,white,2))
})
ui("album",()=>{
    rect(7,13,86,73,ink,7)
    dot(62,35,12,gold)
    path("15 78L36 43L57 71L72 55L85 78",milk)
})
ui("speed",()=>{
    line("10 70A40 40 0 1 1 90 70",ink,11)
    path("38 68L76 26L60 79Z",tomato)
    dot(47,73,13,ink)
})
ui("proof",()=>{rect(15,9,70,82,ink,7);check(white)})
ui("hint",()=>{
    dot(50,38,32,gold);rect(30,50,40,23,gold,6)
    rect(33,79,34,12,ink,5)
    line("41 37L50 45L59 37 M50 45V62",white,7)
})
for (const key of ["1","2","3","window","note","wings"])ui("stamp_"+key,()=>{
    dot(50,50,49,key=="1"?teal:key=="2"?"ee4162":gold)
    if(key=="1")check(white)
    if(key=="2")heart(50,51,70,white)
    if(key=="3")star(50,51,74,ink)
    if(key=="note")at(13,12,.75,note)
    if(key=="window"){
        rect(21,19,58,62,ink,6)
        line("27 46H74 M50 25V76",sun,6)
    }
    if(key=="wings")at(17,32,1,letter)
})
// Nine-patch corners stay within the 24 px fixed inset, even on a 58 px badge.
for(const [key,color] of Object.entries({button_primary:button,button_secondary:"ffffff",
    receipt:card,panel:"e1f0ec",hover:"cde5e5",pressed:"ccdedc"})){
    art("ui/"+key,112,112,()=>rect(0,0,112,112,color,22))
}
for(const key of ["frame","frame_corners","frame_perforated","frame_double","frame_ribbon","focus"]){
    art("ui/"+key,112,112,()=>{
        if(key!="frame_corners")rect(2,2,108,108,null,20,
            key=="focus"?ink:key=="frame"?teal:key=="frame_ribbon"?tomato:gold,4)
        if(key=="frame_double")rect(8,8,96,96,null,15,tomato,3)
        many(4,i=>group("rotate("+90*i+" 56 56)",()=>{
            if(key=="frame_corners")line("22 4Q4 4 4 22",blue,7)
            if(key=="frame_perforated")dot(15,15,6,tomato)
            if(key=="frame_ribbon")path("0 21L21 0V13L13 21Z",red)
        }))
    })
}
art("coast/star",100,100,()=>{
    star(50,51,102,white)
    star(50,51,83,"ffac17")
    star(50,47,68,"ffda39")
},[200,200])
art("coast/haze",100,100,()=>{
    glint(17,27,12)
    glint(80,71,16)
    glint(74,19,8)
},[200,200])
art("coast/ring",100,100,()=>dot(50,50,47,null,white,4),[200,200])

// A compact forward-leaning wordmark for the first order. Its three dashes
// match the mail van. It uses no system fonts or browser rendering.
art("coast/title",568,68,()=>{
    const letters={
        D:[59,"0 0H24C69 0 69 68 24 68H0Z M20 17V51H24C43 51 43 17 24 17Z"],
        E:[49,"0 0H45V16H19V25H41V41H19V52H45V68H0Z"],
        L:[46,"0 0H20V50H42V68H0Z"],
        I:[25,"0 0H20V68H0Z"],
        V:[68,"0 0H21L33 42L45 0H66L43 68H23Z"],
        R:[60,"0 0H29C58 0 64 32 44 43L57 68H35L24 47H20V68H0Z M20 16V32H26C37 32 37 16 26 16Z"]
    }
    group("translate(8 0) skewX(-7)",()=>{
        rect(0,6,50,11,tomato,5)
        rect(14,28,36,11,tomato,5)
        rect(29,50,21,11,tomato,5)
        let x=58
        for(const letter of "DELIVERED"){
            const [width,d]=letters[letter]
            at(x,0,1,()=>path(d,ink))
            x+=width
        }
        at(x+3,0,1,()=>{
            path("0 0H23L19 43H4Z",tomato)
            dot(11,58,10,tomato)
        })
    })
},[1136,136])
