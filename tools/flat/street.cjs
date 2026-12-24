// Buildings, window fittings and foliage. The cutaway rooms have a quiet
// centre. Wall art stays high enough to leave the serving counter clear.
const {art,rect,oval,dot,path,line,group,at,many,cell,dirs,ink,marine,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
const paints=[
    ["ffbd81","f89b69","d5654a"], ["77cfc1","56b8b3","287987"],
    ["ffc765","f8a149","bc5c49"], ["ff9584","ee7168","aa4755"],
    ["bcaef3","978fe0","505ba4"]]
function roof(blue=false){
    const [base,light,shade,dark]=blue?["237693","48a8b5","205777","173f60"]:["eb563b","ff8454","bf4041","9d3441"]
    path("2 52 L37 3 H503 L538 52Z",base)
    rect(34,0,472,9,light,4)
    rect(18,49,504,20,dark,2)
    rect(18,63,504,6,shade,1)
    many(18,i=>{
        const dx=15+30*i
        const x=46+i*26.35
        path((dx-14)+" 50 L"+(x-11)+" 8 h22 L"+(dx+15)+" 50Z",shade)
        path((dx-15)+" 49 L"+(x-11)+" 8 h17 L"+(dx+8)+" 49Z",light)
        path((dx-8)+" 51 L"+(x-6)+" 8 h13 L"+(dx+12)+" 51Z",base)
        oval(dx,49,15,10,base)
        oval(dx,51,11,6,dark)
    })
}
function sill(){
    rect(0,0,356,13,milk,3)
    rect(9,9,338,7,"dc795a",1)
    rect(0,5,356,5,"ffe2b9",1)
}
function leaf(x,y,scale,angle,color){
    at(x,y,scale,()=>path("0 0 C-16 -10 -8 -34 0 -40 C16 -26 9 -8 0 0",color),angle)
}
function flower(x,y,r,c){
    at(x,y,r,()=>{
        many(5,i=>group("rotate("+i*72+")",()=>dot(0,-5,4.7,c)))
        dot(0,0,3.4,gold)
    })
}
function hedge(){
    path("1 54 Q7 29 34 31 Q61 -4 92 32 Q116 16 150 37 Q171 10 200 25 Q237 -4 260 29 Q286 14 299 54Z","126c66")
    many(21,i=>leaf(12+13*i,52-(i*7)%16,.55+(i%4)*.17,i%2?24:-43,i%3?"2a9874":"85c676"))
    many(10,i=>flower(32+i*26,20+(i*17)%22,.65+i%4*.1,[tomato,milk,"ff85a0"][i%3]))
}
function palm(){
    path("95 350 Q136 178 155 86 L166 86 Q128 210 131 350","9c4b3f")
    path("95 350 Q130 194 155 86 L163 81 Q120 215 111 350","e38c52")
    many(6,i=>at(138-i*6,139+i*29,.8+i*.1,()=>path("0 0l20 8 -22 5Z","733f47")))
    for (const [dir,angle,z,c] of [[1,45,1,"105d61"],[-1,33,1.24,"116959"],[-1,-23,1.39,"147f63"],[1,-8,1.04,"1a876d"],[-1,5,1.41,"208862"],[1,-66,.86,"218362"],[-1,-52,.91,"289565"]]){
        group("translate(155 96) scale("+dir+" 1) rotate("+angle+") scale("+z+")",()=>{
            path("0 0 C14 -52 101 -46 115 23 Q105 8 85 4 L80 -11 L80 2 L63 -1 L56 -15 L56 -3 L39 -4 L36 -13 L33 -4Z",c)
            path("0 0C17 -30 71 -43 108 9 Q62 -33 0 0","69b653")
        })
    }
    dot(144,95,10,"96513f")
    dot(161,99,9,"b76543")
}
function pot(){
    for (let i=0;i<7;i++)leaf(40,60,1.22,i*18-54,i%3?teal:sea)
    flower(18,35,1.15,tomato)
    flower(57,28,1.2,milk)
    flower(40,18,1.42,pink)
    path("9 57H71L63 94H17Z","be443b")
    path("9 57H51L47 94H18Z","f06e3b")
    rect(5,55,70,12,tomato,4)
}
const furniture=require("./furniture.cjs")
function bowl(){
    oval(39,56,24,3,"236786")
    path("16 5H62C85 23 73 57 54 57H24C4 57 -6 22 16 5",milk)
    path("10 20Q22 16 38 20T68 20Q76 40 56 53H21Q3 40 10 20",sea)
    path("15 46Q29 41 41 46T63 45L56 53H21Z",sun)
    path("53 48Q48 35 56 27Q61 31 56 42Q63 30 66 36Q62 44 53 48",teal)
    rect(10,1,58,7,"b6eddf",3)
    line("14 25Q10 35 16 42M15 5H34",white,3)
    dot(26,26,2,white);dot(32,32,1.7,white)
}
function wheelArrow(){
    path("3 15L15 3Q17 1 19 3L31 15Q33 18 29 18H23V21Q23 23 21 23H13Q11 23 11 21V18H5Q1 18 3 15Z",milk)
}
art("pier/facade",1120,640,()=>{
    cell(10,10,1100,120,540,69,()=>roof(false))
    cell(10,150,1100,120,540,69,()=>roof(true))
    cell(10,290,1100,50,356,16,sill)
    cell(10,360,1100,142,300,54,hedge)
    cell(10,522,432,96,144,32,()=>rect(0,0,144,32,gold,5))
    cell(466,522,70,96,18,20,()=>path("0 0H10L18 20H8Z",sun))
    cell(690,522,114,96,34,24,wheelArrow)
    cell(830,522,252,75,84,25,()=>{
        path("5 7C28 19 54 22 82 8Q56 28 5 12Z",sun)
        line("11 19L4 8L18 5",sun,4)
    })
},[1120,640])
// Enamel floor fan. The fixed fork and guard surround the moving impeller.
function fanStand(){
    rect(31,0,10,208,ink,4)
    rect(33,0,4,162,"80c4c6",2)
    rect(28,114,16,92,"14475b",5)
    rect(31,117,6,82,teal,2)
    rect(28,108,16,9,ink,3)
    rect(29,109,14,4,sun,2)
    path("9 214Q11 203 26 202L29 189H43L46 202Q61 203 63 214Z",ink)
    path("12 211Q16 204 29 204L31 193H39L42 204Q57 204 60 211Z",teal)
    rect(5,211,62,8,ink,4)
    rect(11,211,29,3,sea,1)
}
function fanFork(){
    line("6 14V27Q6 48 32 48H54Q80 48 80 27V14",ink,8)
    line("5 14V27Q5 43 23 46 M80 21V28Q80 38 72 43",teal,3)
    for(const x of [6,80]){dot(x,13,6.6,ink);dot(x,13,3.8,gold)}
    rect(35,47,16,10,ink,3);rect(37,49,12,4,sun,2)
}
function fanGuard(){
    dot(37,37,35,ink)
    dot(37,37,32,teal)
    dot(37,37,29,ink)
    line("11 22Q20 5 41 7","9ce6da",2.4)
    line("53 63Q63 56 66 44",sea,2.4)
}
function cafeLedge(){
    // A maple shelf with a curved brass stay fixed to the left jamb.
    rect(1,6,9,29,"7e413a",3)
    path("7 8H48Q23 10 11 31H6Z","bd602d")
    line("9 28Q21 11 44 8",gold,3)
    rect(1,1,62,10,"894235",4)
    rect(0,0,64,7,"ef9d4a",3)
    rect(3,1,56,2,milk,1)
    dot(5,31,1.8,sun)
}
art("pier/decor",1024,1780,()=>{
    cell(8,8,520,664,275,350,palm)
    cell(544,8,220,272,80,94,pot)
    cell(782,8,232,180,78,60,bowl)
    const [photo,book,bench,icebox,pulley]=furniture.keepsakes
    cell(544,301,249,168,83,56,photo)
    cell(810,301,176,112,88,56,book)
    cell(544,488,240,112,120,56,bench)
    cell(802,454,100,120,50,60,icebox)
    cell(914,454,98,120,70,60,pulley)
    cell(8,704,496,110,248,55,furniture.consoleTable)
    cell(8,834,496,48,248,24,furniture.banquet)
    cell(8,902,496,48,248,24,furniture.cafeTable)
    cell(8,970,496,48,248,24,furniture.worktop)
    cell(8,1038,496,48,248,24,furniture.coachTable)
    cell(8,1106,496,18,248,9,furniture.lip)
    cell(8,1144,396,42,132,14,furniture.mat)
    cell(8,1206,336,30,112,10,furniture.inlay)
    cell(544,704,456,579,152,193,furniture.coffeeBar)
    cell(8,1330,144,440,72,220,fanStand)
    cell(168,1330,258,180,86,60,fanFork)
    cell(450,1330,222,222,74,74,fanGuard)
    cell(694,1330,256,144,64,36,cafeLedge)
},[1024,1780])
for(const [i,dir] of dirs.entries()){
    const [wall,shade,dark]=paints[i]
    art("districts/"+dir+"/facade",500,500,()=>{
        rect(0,0,500,500,wall)
        rect(0,0,500,38,shade)
        rect(0,0,13,500,"ffffff39")
        rect(486,0,14,500,shade)
        rect(0,475,500,25,dark)
        rect(0,462,500,13,shade)
        path("0 38L500 38 500 68 47 68Z","1625440d")
        if(i==2||i==4)many(14,j=>rect(28+j*35,38,5,424,"fffbea24"))
    })
    art("districts/"+dir+"/roof",540,69,()=>roof(i%2||i==4))
}
for (const id of ["window_top","jamb_left","jamb_right","sill","address_plate","table","rail","bowl","lamp","interior","stand","bench","phone","antenna","umbrella"]){
    const tile=(w,h,fn)=>art("room/"+id,w,h,fn)
    switch(id){
        case "window_top": tile(352,13,()=>{
            rect(0,0,352,13,milk,3)
            rect(0,9,352,4,"f5d1a7")
        });break
        case "jamb_left":case "jamb_right":case "rail":tile(10,80,()=>rect(0,0,10,80,milk));break
        case "sill":tile(356,16,sill);break
        case "address_plate":tile(92,60,()=>rect(0,0,92,60,ink,14));break
        case "table":tile(248,55,furniture.consoleTable);break
        case "bowl":tile(78,60,bowl);break
        case "lamp":tile(54,90,()=>{
            rect(24,33,6,52,ink)
            oval(27,85,21,5,ink);oval(27,83,16,3,teal)
            path("27 78C8 73 12 54 27 52C42 54 46 73 27 78",teal)
            line("21 65L21 62",mint,3)
            path("10 2Q27 -1 43 2L53 41H1Z",sun)
            path("31 1H43L53 41H38Z",gold)
            rect(1,39,52,7,orange,3)
            line("43 47V57",ink,2);dot(43,58,3.3,gold)
        });break
        case "interior":tile(320,200,()=>{
            rect(0,0,320,200,"365379")
            rect(0,0,320,16,"243e64")
            rect(0,137,320,63,"263b59")
            rect(0,126,320,8,"537799")
            for(const x of [33,126,217]){
                rect(x,105,73,83,"163452",13)
                rect(x+3,105,67,75,"257783",12)
                rect(x+9,110,55,18,"50a4a8",8)
            }
            rect(10,12,300,5,"a6dcd0",2.5)
            for(const x of [30,119,208,297]){
                line(x+" 13v13",gold,4)
                path((x-8)+" 27q8 -3 16 0q1 14 -8 14t-8 -14Z",null,sun,3.5)
            }
            rect(1,0,7,200,"6c86a3")
            rect(312,0,7,200,"6c86a3")
        });break
        case "bench":case "stand":tile(160,50,()=>{
            rect(0,0,160,50,"c86b50",3)
            rect(0,0,160,12,"ffa56a",3)
            rect(0,43,160,7,"9f4840")
            for(const x of [12,148]){
                dot(x,27,6,"93443e");dot(x,25,5,sun)
            }
            line("28 28Q57 20 80 27T130 24", "e18a5c",3.5)
            rect(52,35,67,3,"a64a42",1.5)
        });break
        case "phone":tile(56,90,()=>{
            rect(0,0,56,90,ink,9)
            rect(5,6,46,69,mint,4)
            dot(28,82,4,white)
        });break
        case "antenna":tile(88,80,()=>{
            line("10 9L48 62L80 17 M10 35L37 16",ink,6)
            dot(10,9,7,tomato)
            dot(80,17,7,tomato)
            path("17 80 Q45 32 73 80",ink)
        });break
        case "umbrella":tile(160,90,()=>{
            rect(76,4,8,85,ink,3)
            rect(78,55,3,32,"c58457",1)
            dot(80,5,5,orange)
            path("1 55Q13 9 80 8T159 55Z",tomato)
            path("36 55Q47 11 80 8Q113 11 124 55Z",milk)
            path("64 55Q65 15 80 8Q95 15 96 55Z",tomato)
            for(const [x,w,c] of [[1,35,red],[36,28,"f6c391"],[64,32,red],[96,28,"f6c391"],[124,35,red]])
                path(x+" 54h"+w+"q-2 17 -"+w/2+" 17T"+x+" 54Z",c)
            line("5 53H155",gold,3)
        })
    }
}
art("coast/palm",275,350,palm,[440,560])
art("coast/pot",80,94,pot,[160,188])
art("coast/flowers",300,54,hedge,[600,108])
