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
function bench(){
    rect(18,22,13,33,"754047")
    rect(217,22,13,33,"754047")
    rect(3,0,242,25,"bb5151",4)
    rect(0,0,248,9,"fff5d8",3)
    rect(1,9,246,7,"f4a854")
    many(12,i=>oval(12+i*20.4,16,10.3,8,milk))
}
function bowl(){
    path("16 5H62Q92 35 60 60H18Q-11 35 16 5",milk)
    path("13 20H65Q77 39 57 55H20Q4 42 13 20",sea)
    rect(10,1,58,7,"b6eddf",3)
    line("14 25Q10 35 16 42",white,3)
}
function brakeEnd(){
    // The inside edge coincides with the first/last successful wheel position.
    path("13 0V32H5Q0 32 0 27V5Q0 0 5 0Z",ink)
    path("13 3V29H6Q3 29 3 26V6Q3 3 6 3Z",gold)
    rect(8,3,5,26,milk,1)
}
function wheelArrow(){
    // A single, constant-sized arrow joins the underside of the painted strip.
    path("17 3Q19 1 21 3L35 17Q39 22 33 22H26V29Q26 32 23 32H15Q12 32 12 29V22H5Q-1 22 3 17Z",ink)
    path("19 7L31 19H23V28H15V19H7Z",white)
}
art("pier/facade",1120,640,()=>{
    cell(10,10,1100,120,540,69,()=>roof(false))
    cell(10,150,1100,120,540,69,()=>roof(true))
    cell(10,290,1100,50,356,16,sill)
    cell(10,360,1100,142,300,54,hedge)
    cell(10,522,432,96,144,32,()=>rect(0,0,144,32,ink))
    cell(466,522,70,96,20,24,()=>{
        path("0 0H11L20 24H9Z",gold)
        path("0 0H11L12.5 4H1.5Z",sun)
    })
    cell(562,522,39,96,13,32,brakeEnd)
    cell(625,522,39,96,13,32,()=>group("translate(13 0) scale(-1 1)",brakeEnd))
    cell(690,522,114,96,38,32,wheelArrow)
},[1120,640])
art("pier/decor",1024,944,()=>{
    cell(8,8,520,664,275,350,palm)
    cell(544,8,220,272,80,94,pot)
    cell(782,8,232,180,78,60,bowl)
    cell(8,704,984,220,248,55,bench)
},[1024,944])
function light(){
    line("0 0 V33",ink,3)
    dot(0,47,9,"fff6ba")
    path("-19 46 Q-17 29 0 29 Q17 29 19 46",gold)
    rect(-22,42,44,6,orange,3)
}
function plant(){
    many(5,i=>leaf(0,0,i%2?.48:.64,i*28-56,i%2?"91c75c":"2d9861"))
    path("-11 -1H11L8 13H-8Z",milk)
    rect(-13,-3,26,6,milk,2)
}
function landscape(x,y,color,water){
    group("translate("+x+" "+y+")",()=>{
        rect(4,4,74,57,"1c28383d",1)
        rect(0,0,74,57,color,2)
        rect(4,4,66,49,milk)
        rect(9,9,56,39,"ffb97c")
        dot(45,22,8,sun)
        path("9 19Q22 17 37 29L65 39 V48H9Z",water)
        path("65 25 L56 25 Q51 35 9 44 V48H65Z",ink)
        line("33 37h10",milk,2)
    })
}
function clockFace(x,y){
    at(x,y,1,()=>{
        dot(0,0,29,teal);dot(0,0,24,milk)
        many(12,i=>at(0,0,1,()=>dot(0,-19,1.8,marine),i*30))
        line("0 -12V0L12 6",ink,4)
        dot(0,0,3,tomato)
    })
}
function pastryShop(){
    rect(0,0,462,152,"ffd487")
    many(12,i=>rect(0,i*16,462,1.3,"eab170"))
    many(18,i=>rect(5+i*28,0,1.3,112,"eab170"))
    rect(0,95,462,57,"bc6849")
    rect(0,97,462,7,milk)
    rect(0,0,462,11,"eab170")
    line("30 24H143 M222 24H311",teal,7)
    for(const x of [51,100,249,291]){
        line(x+" 24v24",ink,6)
        dot(x,59,x==100?20:16,x>200?teal:"b44e40")
        dot(x,59,x==100?14:11,x>200?sea:orange)
    }
    for(const x of [340,397]){
        rect(x,0,55,75,teal,3)
        rect(x+5,4,45,63,sea,4)
        dot(x==340?383:408,41,4,sun)
    }
    at(161,0,1.1,light)
    rect(354,82,89,13,milk,4)
}
function studio(cafe){
    if(cafe){
        rect(0,0,334,205,"ffd588")
        rect(0,135,334,70,"bc7160")
        rect(0,127,334,10,"ea9867")
        rect(50,66,117,10,"94444a",4)
        for(let i=0;i<4;i++){
            const size=i%2?25:32
            rect(58+26*i,66-size,22,size,[milk,tomato,teal,milk][i],4)
            rect(58+26*i,64-size,22,6,ink,2)
            dot(69+26*i,56,4,gold)
        }
        at(167,0,1,light)
        rect(200,24,76,71,"b06044",3)
        rect(205,29,66,61,"2a6167",2)
        oval(252,59,9,7,null,milk,4)
        path("219 53H249Q248 74 234 74T219 53Z",milk)
        line("218 76H252 M229 46L227 39 M239 46L237 39",milk,3)
    }else{
        rect(0,0,334,205,"80a7cc")
        rect(0,132,334,73,"385d87")
        rect(0,126,334,8,"6481ac")
        line("48 6Q160 67 286 4",marine,2)
        many(6,i=>dot(59+43*i,35-22*((i-2.5)/2.5)**2,5,milk))
        for(const x of [62,210])at(x,42,1,()=>{
            rect(0,0,62,63,marine,3)
            rect(4,4,54,55,milk)
            dot(31,31,23,ink);dot(31,31,17,null,"404c70",3)
            dot(31,31,10,x==62?gold:tomato)
            dot(31,31,3,milk)
        })
    }
}
function room(warm,open,variant=false){
    const [wall,shade,skirt,cloth,fold,edge]=variant?
        (warm?["ffd588","efa864","bc7160","108682","176969","37a895"]:
            ["80a7cc","5c87b6","385d87","81547a","653f63","b77688"]):warm ?
        ["f5937e","ce6262","ad5055","d13e45","ae3544","ff8271"] :
        ["61bdb5","409a9b","247884","257389","1f5b7d","52b4bb"]
    rect(0,0,334,205,wall)
    path("0 0H334V19H23V205H0Z",shade)
    path("312 0 H334V205H260Z",shade)
    rect(0,145,334,60,skirt)
    rect(0,141,334,6,shade)
    if(variant)studio(warm)
    else if(warm){
        landscape(64,45,"b54543",teal)
        line("35 2Q167 60 300 2",ink,2)
        many(9,i=>dot(47+30*i,35-23*Math.pow((i-4)/4,2),4.4,sun))
        at(242,76,1.2,plant)
        rect(221,90,47,6,"ae4b41",2)
    }else{
        at(175,0,1,light)
        clockFace(238,71)
        rect(53,76,88,8,skirt,3)
        oval(75,63,11,13,orange)
        rect(69,43,12,13,orange,3)
        for(let i=0;i<4;i++)rect(94+9*i,39+5*(i%3),8,37-5*(i%3),[milk,gold,tomato,ink][i],1)
    }
    if(open)return
    for(const dir of [1,-1]){
        group("translate("+(dir==1?0:334)+" 0) scale("+dir+" 1)",()=>{
            path("0 0H62Q57 74 24 114 Q45 151 38 205 H0Z",cloth)
            path("6 0H23Q26 83 14 110Q23 159 18 205H6Z",fold)
            path("42 0 H53Q45 72 24 87Q43 43 42 0",edge)
            rect(0,108,28,10,gold,4)
            line("22 117Q38 122 30 135",sun,3)
        })
    }
}
// Reception and dining floors sit above a tiled pastry kitchen.
function reception(warm){
    const wall=warm?"f5937e":"61bdb5", shade=warm?"ce6262":"409a9b"
    const trim=warm?"ad5055":"247884"
    rect(0,0,462,152,wall)
    path("0 0H462V10H17V152H0Z M460 0L410 152H462V0",shade)
    rect(0,105,462,47,trim)
    rect(0,100,462,6,shade)
    if(warm){
        line("13 0Q122 38 231 1Q340 38 449 0",ink,2)
        for(const x of [122,340])many(7,i=>dot(x+30*(i-3),21-13*((i-3)/3)**2,4.2,sun))
        at(40,54,1.15,plant)
        rect(21,68,43,6,trim,2)
        at(263,36,.89,()=>landscape(0,0,trim,teal))
    }else{
        at(159,0,.98,light)
        clockFace(376,49)
        rect(32,74,95,6,trim,2)
        oval(52,61,11,13,tomato)
        rect(46,45,12,9,tomato,3)
        many(5,i=>rect(72+9*i,47+4*(i%3),8,27-4*(i%3),[milk,gold,tomato,ink,milk][i],1))
    }
}
// Workshop wall in the spare cell next to the wedding kitchen.
function workshop(){
    rect(0,0,334,205,"b6decf")
    rect(0,0,334,13,"478d92")
    rect(0,133,334,72,"347681")
    rect(0,128,334,8,"28596c")
    for(const x of [0,311]){
        rect(x,0,23,205,"276375")
        rect(x+6,0,6,205,"448698")
    }
    rect(47,30,123,86,"34677a",6)
    rect(53,36,111,74,"50949b",3)
    many(7,i=>many(4,j=>dot(62+i*15,44+j*18,1.8,"326276")))
    // Two hanging spanners and a red-handled screwdriver.
    for(const [x,y,z] of [[76,58,1],[108,62,.82]])at(x,y,z,()=>{
        path("-12 -10L-6 -12V-3H6V-12L12 -10V1L5 8V37Q0 45 -5 37V8L-12 1Z",milk)
        dot(0,35,2.4,marine)
    })
    rect(139,53,5,45,ink)
    rect(134,49,15,29,tomato,5)
    rect(134,69,15,6,sun)
    line("221 0V37",ink,5)
    dot(221,53,10,milk)
    path("190 53Q195 28 221 28Q247 28 252 53Z",gold)
    rect(188,51,66,6,"e78130",3)
    rect(292,24,8,84,"609f94",4)
}
art("pier/interiors",1400,2440,()=>{
    many(4,i=>cell(10+(i%2)*700,10+Math.floor(i/2)*440,680,420,334,205,()=>room(i%2==0,i>=2)))
    many(2,i=>cell(10+i*700,890,680,320,462,152,()=>reception(i==0)))
    cell(10,1230,680,320,462,152,pastryShop)
    cell(710,1230,680,320,334,205,workshop)
    many(4,i=>cell(10+(i%2)*700,1570+Math.floor(i/2)*440,680,420,334,205,()=>room(i%2==0,i>=2,true)))
},[1400,2440])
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
        case "table":tile(248,55,bench);break
        case "bowl":tile(78,60,bowl);break
        case "lamp":tile(54,90,()=>{
            rect(24,33,6,52,ink)
            rect(9,81,36,9,ink,4)
            path("10 2H43L53 41H1Z",sun)
            rect(1,39,52,7,orange,3)
        });break
        case "interior":tile(320,200,()=>{
            rect(0,0,320,200,"365379")
            rect(0,0,320,16,"243e64")
            rect(0,137,320,63,"263b59")
        });break
        case "bench":case "stand":tile(160,50,()=>{
            rect(0,0,160,50,"c86b50",3)
            rect(0,0,160,12,"ffa56a",3)
            rect(0,43,160,7,"9f4840")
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
            line("80 5V85",ink,6)
            path("1 57Q17 8 80 8T159 57 Q130 46 114 57Q80 48 48 57Q23 45 1 57",tomato)
            path("48 57 Q54 15 80 8 Q106 15 114 57 Q80 48 48 57",milk)
        })
    }
}
art("coast/palm",275,350,palm,[440,560])
art("coast/pot",80,94,pot,[160,188])
art("coast/flowers",300,54,hedge,[600,108])
