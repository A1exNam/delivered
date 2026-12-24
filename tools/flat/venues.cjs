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
function kioskRoof(){
    // Copper cap with standing seams. The flat coping spans the full contact.
    rect(0,0,124,9,deep,3)
    rect(1,0,122,4,mint,2)
    path("7 7H117L124 21H0Z",teal)
    path("9 7H115L117 11H7Z",sea)
    for(const x of [12,35,62,89,112]){
        const end=x+(x-62)*.1
        line(x+" 8L"+end+" 20",deep,3)
        line((x+1)+" 8L"+(end+1)+" 18","57c5b7",1.6)
    }
    rect(0,19,124,8,deep,3)
    rect(0,19,124,4,"58c5b6",2)
    rect(6,25,112,5,ink,2)
    rect(6,25,112,2,sun)
}
function booth(){
    // Seafront box office. A brass speaking grille sits on the closed glass.
    const dark="134957",green="126669",wood="a45633",ivory="ffe9b9"
    rect(4,0,100,196,dark,3)
    rect(7,3,94,188,teal)
    rect(12,7,84,119,ivory,3)
    rect(17,12,74,110,wood,3)
    rect(20,15,68,104,"24677c")
    rect(20,15,68,35,"17475c")
    // Curtains gathered against the frame, behind the glazing.
    for(const left of [true,false])group(left?"":"translate(108 0) scale(-1 1)",()=>{
        path("20 23H42Q41 58 26 82Q34 93 35 119H20Z",cherry)
        path("20 23H35Q35 57 23 78L27 119H20Z",tomato)
        rect(20,78,10,5,gold,2)
    })
    group("",()=>{
        path("20 69L48 39H63L20 87Z M48 119L88 75V90L62 119Z",mint)
        line("20 97L70 43",mint,4)
    },.24)
    // An enamel ticket sign, under the eave rather than on the roof.
    rect(12,6,84,36,dark,4)
    rect(14,8,80,31,green,3,gold,2)
    at(54,24,1,()=>{
        path("-20 -10H20V-4A4 4 0 0 0 20 4V10H-20V4A4 4 0 0 0 -20 -4Z",sun)
        star(-4,0,16,wood)
        many(3,i=>rect(10,-8+i*6,2,4,wood))
    },-9)
    for(const x of [22,86])dot(x,23,2.4,milk)
    dot(54,76,15,dark);dot(54,75,13,gold);dot(54,75,10,ivory)
    dot(54,75,2.2,wood)
    many(6,i=>at(54,75,1,()=>dot(0,6,1.8,wood),60*i))
    path("39 121V115A15 15 0 0 1 69 115V121Z",gold)
    path("43 121V115A11 11 0 0 1 65 115V121Z",dark)
    for(const x of [6,94]){
        rect(x,33,8,89,green)
        rect(x,33,3,89,"54b7a6")
    }
    rect(4,127,100,10,dark)
    rect(0,119,108,11,wood,3)
    rect(0,119,108,6,ivory,2)
    rect(13,141,82,39,dark,3)
    rect(17,145,74,31,green,2)
    many(7,i=>rect(20+i*10,146,3,28,teal,1))
    rect(6,182,96,5,gold,1)
    rect(3,186,102,10,green,2)
    rect(0,193,108,9,dark,2)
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
    cell(1386,222,372,90,124,30,kioskRoof)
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
