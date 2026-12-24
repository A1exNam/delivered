// Original vector scenery, drawn at the proportions of the visible surfaces.
const {art,rect,oval,dot,path,line,at,group,cell,many,star,ink,marine,teal,sea,mint,
    tomato,gold,orange,milk,white,pink,blue,plum,red,sun}=require("./draw.cjs")
const pool="1483a5", deep="115573", foam="a3f6e8", sky="98e3ed", cherry="ac3245"
function poolRoom(sunset){
    const tile=sunset?"4dbfc2":"63b3dd",shade=sunset?"228e9f":"357ab2"
    rect(0,0,334,185,tile)
    for(let i=0;i<13;i++)rect(i*28,0,2,185,shade)
    for(let i=0;i<6;i++)rect(0,i*28,334,2,shade)
    rect(0,0,334,9,deep)
    rect(0,9,9,176,shade);rect(325,9,9,176,shade)
    rect(0,118,334,15,milk)
    rect(0,133,334,52,deep)
    if(sunset){
        // Open arches to the seafront and a row of swimming pennants.
        for(const x of [25,124,223])at(x,0,1,()=>{
            path("0 112V66A41 41 0 0 1 82 66V112Z",milk)
            path("7 104V66A34 34 0 0 1 75 66V104Z","ffbd8b")
            if(x===25){
                dot(49,63,15,"ffea94")
                path("7 64Q23 68 35 78T75 80V97H7Z","f38372")
            }else if(x===124){
                path("7 80Q24 70 42 79T75 74V98H7Z","f38372")
                path("31 80L48 52V80Z M51 62L61 80H51Z",milk)
                path("25 82H66L59 90H31Z",cherry)
            }else{
                path("7 74Q27 64 43 72T75 54V98H7Z","f38372")
                line("20 51q5 -6 11 0q5 -6 11 0",milk,3)
            }
            rect(7,84,68,20,pool)
            rect(x===25?38:14,88,23,3,x===25?"ffe5a0":sky,1.5)
            rect(x===25?18:40,95,25,3,sky,1.5)
        })
        line("0 9Q167 61 334 9",deep,3)
        many(11,i=>at(17+i*30,34-(i-5)**2*.81,1,()=>{
            path("-12 1H12L0 22Z",[milk,tomato,gold][i%3])
        },(5-i)*3.1))
    }else{
        // A low shelf of rolled towels and a sunburst mosaic.
        dot(158,62,38,marine);dot(158,62,32,milk);dot(158,64,18,gold)
        path("129 66Q141 60 158 68T187 66Q179 93 158 93T129 66Z",pool)
        line("132 75Q141 70 154 76T182 75",foam,4)
        rect(22,99,81,8,deep,3)
        for(let i=0;i<3;i++){
            const t=[tomato,sun,milk][i]
            rect(31+i*3,84-i*15,60-i*3,15,t,7)
            rect(63,84-i*15,6,15,shade)
        }
        line("238 29H299",deep,7)
        for(let i=0;i<2;i++){
            rect(243+26*i,26,21,62,i?mint:gold,5)
            rect(243+26*i,73,21,5,white)
        }
    }
}
function buoyFront(){
    // The front seam is drawn again over the duck after it lands.
    path("2 15C2 34 136 34 136 15V22C136 41 2 41 2 22Z",cherry)
    path("2 15C2 34 136 34 136 15H123C123 23 15 23 15 15Z","fa5038")
    path("13 23Q21 26 35 27L46 20Q32 19 25 18Z M125 23Q117 26 103 27L92 20Q106 19 113 18Z",milk)
    path("13 23V30Q21 33 35 34V27Z M125 23V30Q117 33 103 34V27Z","ffb897")
    line("48 24Q64 26 79 25","ffa069",2.5)
}
function board(){
    rect(0,0,115,17,deep,7)
    rect(1,1,113,12,"1db6b3",5)
    rect(0,0,115,9,milk,4)
    rect(0,0,115,5,sun,2)
    for(const x of [9,21,33])path(x+" 0h7l-4 9h-7Z",orange)
    rect(48,9,46,3,mint,1.5)
    rect(98,9,9,3,mint,1.5)
}
function ladder(){
    oval(54,181,53,6,deep)
    // Tapered concrete pier, steel braces, pool ladder.
    path("64 14H83L92 174H53Z",pool)
    path("64 14H74L70 174H53Z",foam)
    path("54 48L90 64L91 75L53 61Z M51 98L90 114L91 125L51 111Z",deep)
    line("24 18L68 62 M96 13L78 37",deep,9)
    line("23 16L66 59",sky,4)
    rect(6,173,96,10,milk,5)
    rect(14,167,82,9,deep,3)
    for(const x of [10,37]){
        line(x+" 165V31q0 -12 12 -12",deep,10)
        line((x-1)+" 165V31q0 -12 12 -12",milk,5)
    }
    many(7,i=>{
        rect(10,39+i*19,28,8,deep,3)
        rect(10,38+i*19,28,5,sun,2)
    })
    rect(14,13,87,10,deep,3)
    rect(35,0,58,14,teal,6)
    for(const x of [42,84])dot(x,8,3,milk)
}
function vinyl(x,y,r,label){
    dot(x,y,r,ink)
    dot(x,y,r*.79,null,"395473",2)
    dot(x,y,r*.6,null,"395473",2)
    dot(x,y,r*.36,label)
    dot(x,y,r*.09,milk)
}
function note(x,y,z,c){
    at(x,y,z,()=>{
        line("7 25V2L30 -3V21",c,5)
        line("7 9L29 4",c,4)
        oval(0,26,9,6,c);oval(23,21,9,6,c)
    },-9)
}
function keys(){
    rect(0,0,124,27,plum,6)
    rect(0,0,124,6,gold,3)
    rect(2,5,120,4,cherry,1)
    many(14,i=>{
        rect(7+i*8,9,7,14,milk,1)
        if(i>0&&![0,3].includes(i%7))rect(4+i*8,9,5,9,ink,1)
    })
    rect(0,25,124,5,tomato,2)
}
function booth(){
    // Single closed ticket kiosk. The roof itself is the first instrument.
    rect(7,0,94,189,cherry,5)
    rect(13,0,82,177,"de5745")
    rect(18,17,72,103,plum,8)
    rect(22,22,64,92,"56c9bd",4)
    dot(54,54,24,milk);vinyl(54,54,20,tomato)
    note(47,46,.42,milk)
    many(5,i=>star(32+11*i,88,8,sun))
    rect(32,98,44,4,milk,2);rect(37,105,34,3,milk,1)
    for(const x of [12,96])many(6,i=>dot(x,24+i*17,2.4,sun))
    rect(1,121,106,11,gold,4)
    rect(6,132,95,5,cherry)
    rect(21,143,66,33,cherry,5)
    rect(28,148,52,5,plum,2)
    path("39 150H68L64 171H35Z",milk)
    star(51,161,13,tomato)
    rect(4,184,100,14,plum,5)
    rect(1,194,106,8,ink,3)
}
function recordShop(){
    // The music shop is closed. Its painted shutter is flush with the facade.
    rect(4,0,152,188,"883648",4)
    rect(13,17,134,170,plum)
    rect(20,29,120,147,"256980")
    many(12,i=>rect(20,37+i*12,120,2,"1c536a"))
    path("23 129Q71 108 137 67V99L23 157Z",mint)
    dot(80,96,46,milk)
    vinyl(80,96,41,tomato)
    note(73,88,.45,milk)
    for(const x of [9,145])rect(x,27,7,151,tomato)
    rect(1,178,158,12,"9b3e4c",3)
    rect(0,188,160,9,plum,3)
}
function canopy(){
    rect(0,0,172,8,"9f3544",3)
    many(9,i=>{
        const w=172/9
        rect(i*w,0,w+.4,19,i%2?milk:tomato)
        path(i*w+" 18h"+w+"v4q-"+w*.5+" 16 -"+w+" 0Z",i%2?"ffdb9d":cherry)
    })
    rect(0,0,172,5,sun,2)
    rect(0,14,172,4,gold,1)
}
function musicWall(){
    // Painted staff and a brass horn. No extra opening in the wall.
    const plumRed="ae4753", warm="ffbe80"
    dot(209,99,81,warm)
    for(let i=0;i<5;i++)line("7 "+(106+i*12)+"C94 "+(180+i*12)+" 184 "+(9+i*12)+" 324 "+(58+i*12),plumRed,3)
    note(47,108,.87,plum);note(235,31,.91,plum);note(282,105,.72,plum)
    at(117,123,.88,()=>{
        path("98 22Q146 18 174 -20V80Q148 40 95 39Z",orange)
        path("98 22Q147 16 168 -15V32H98Z",sun)
        rect(165,-24,14,109,gold,6)
        line("3 30H98Q124 30 124 55T98 80H42Q12 80 12 55T42 30",gold,15)
        line("4 26H102M43 75H98",sun,5)
        for(const x of [44,66,88]){
            rect(x,0,9,65,plum,3)
            rect(x-5,-2,19,8,milk,3)
            rect(x-2,18,14,38,orange,3)
        }
        rect(-3,16,10,26,milk,5)
    },-26)
    star(100,48,20,milk);star(72,73,11,milk);star(217,180,22,milk)
}
art("pier/venues",2048,1024,()=>{
    cell(10,10,668,370,334,185,()=>poolRoom(true))
    cell(698,10,668,370,334,185,()=>poolRoom(false))
    cell(1386,10,414,114,138,38,buoyFront)
    cell(1386,147,345,54,115,18,board)
    cell(1386,222,372,90,124,30,keys)
    cell(1830,10,174,150,58,50,()=>{
        rect(0,0,58,50,deep)
        rect(0,0,58,6,milk)
        rect(0,6,58,6,sky)
        rect(0,12,22,38,pool)
        path("23 12H47L23 34Z",teal)
        many(3,i=>rect(5,16+i*11,12,7,sky,2))
    })
    cell(1780,240,240,180,120,60,()=>{
        path("0 2H119V57H109Q87 13 0 11Z","764451")
        path("54 10H107V40Q83 19 54 10",tomato)
        line("4 10Q79 12 111 52",ink,5)
        rect(108,0,12,59,ink,3)
        dot(114,12,3,sun);dot(114,47,3,gold)
    })
    cell(10,405,324,561,108,187,ladder)
    cell(354,405,324,606,108,202,booth)
    cell(698,405,480,591,160,197,recordShop)
    cell(1198,405,516,96,172,32,canopy)
    cell(1198,528,660,408,330,204,musicWall)
},[2048,1024])
