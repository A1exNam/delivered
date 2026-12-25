// Cutaway interiors. Most residents stand on the right, with the worktop
// across the lower quarter. Small props stay above that landing area.
const {art,rect,oval,dot,path,line,group,at,many,cell,star,ink,marine,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
const brass="ed9851",wood="984843",walnut="693747",pine="176761",aqua="7cc6bc",
    ivory="fff1c8",jade="348563",shade="252e5926",slate="244669"

function leaf(x,y,z,a,c){
    at(x,y,z,()=>{
        path("0 0Q-16 -19 -2 -38Q14 -26 0 0",c)
        path("0 0L-2 -32Q9 -19 0 0","ffffff24")
    },a)
}
function blossom(x,y,z,c){
    at(x,y,z,()=>{
        many(5,i=>at(0,0,1,()=>oval(0,6,5.3,6.6,c),72*i))
        dot(0,0,4.7,gold)
    })
}
function vase(x,y,z,c,flowers=false){
    at(x,y,z,()=>{
        for(let i=0;i<5;i++)leaf(0,-29,i%2?.63:.9,32*i-64,[pine,jade,"8bbc56"][i%3])
        if(flowers){
            blossom(-13,-46,.77,milk);blossom(10,-53,.91,tomato);blossom(3,-39,.75,pink)
        }
        path("-12 -30H12C8 -22 27 -12 12 0H-12C-27 -12 -8 -22 -12 -30Z",c)
        path("5 -29H12C8 -22 27 -12 12 0H2Q16 -8 5 -29Z",shade)
        rect(-14,-33,28,5,c,2)
        line("-11 -12Q-12 -14 -9 -18",ivory,3)
        line("-13 -6H13",gold,3)
    })
}
function pendant(x,y,z,c=orange){
    at(x,y,z,()=>{
        line("0 0V30",slate,3.7)
        path("-24 46L-47 110H47L24 46Z","fff6b725")
        dot(0,47,10,ivory)
        rect(-6,24,12,10,slate,4)
        path("-24 47C-22 25 22 25 24 47Z",c)
        path("-21 43Q-16 30 0 30Q-8 32 -10 43Z","ffffff4d")
        rect(-26,43,52,6,c==teal?pine:brass,3)
        rect(-22,48,44,2.4,sun,1)
    })
}
function fairyLights(x,y,w,d,n){
    at(x,y,1,()=>{
        line("0 0Q"+w*.5+" "+d*2+" "+w+" 0",slate,2.4)
        many(n,i=>{
            const t=(i+.5)/n
            at(t*w,4*d*t*(1-t),1,()=>{
                rect(-2,-1,4,6,slate,1)
                dot(0,7,8,"fff5bd30");dot(0,7,4.6,i%2?ivory:sun)
            })
        })
    })
}
function shelf(x,y,w){
    rect(x+4,y+4,w,10,shade,3)
    for(const dx of [x+8,x+w-26])path(dx+" "+(y+6)+"h18l-14 14h-4Z",wood)
    rect(x,y,w,8,wood,3)
    rect(x,y,w,4,"f0a362",2)
}
function framedCoast(x,y,z){
    at(x,y,z,()=>{
        rect(4,5,85,59,shade,5)
        rect(0,0,85,59,wood,4)
        rect(4,4,77,51,ivory,2)
        rect(9,9,67,41,"ffb67e")
        dot(53,26,12,sun)
        path("9 20Q27 21 41 36T76 29V50H9Z",teal)
        rect(9,37,67,13,slate)
        line("38 41H61M48 46H54",aqua,2)
        path("16 35H29L26 19H20Z",milk);rect(19,24,8,5,tomato)
        rect(19,17,8,4,ink);path("16 17L23 12L30 17Z",tomato)
        line("33 19q3 -2 6 1q2 -3 5 -2",white,1.8)
    })
}
function clockFace(x,y,z=1){
    at(x,y,z,()=>{
        dot(2,4,30,shade);dot(0,0,30,slate);dot(0,0,26,brass);dot(0,0,23,milk)
        many(12,i=>at(0,0,1,()=>dot(0,-19,i%3?1.4:2.4,marine),i*30))
        line("0 -12V0L12 6",ink,3.7)
        dot(0,0,3.3,tomato)
    })
}
function books(x,y){
    at(x,y,1,()=>{
        for(const [i,d,c,a] of [[0,33,milk,0],[1,40,orange,0],[2,32,red,0],[3,36,slate,-16]]){
            at(i*10+(i==3?8:0),0,1,()=>{
                rect(0,-d,9,d,c,1.5)
                rect(1,-d+5,7,3,i==0?gold:ivory,1)
                rect(2,-6,5,2,i==0?gold:ivory,1)
            },a)
        }
    })
}
function panelling(w,y,bg,trim){
    rect(0,y,w,210-y,bg)
    many(Math.ceil(w/43),i=>{
        rect(3+43*i,y+11,37,54,shade,5)
        rect(5+43*i,y+14,33,51,bg,4)
    })
    rect(0,y,w,7,trim)
    rect(0,y+7,w,4,shade)
}
function drapes(c,fold,edge){
    for(const dir of [1,-1])group("translate("+(dir==1?0:334)+" 0) scale("+dir+" 1)",()=>{
        path("0 0H65C61 42 46 92 27 114Q50 144 47 205H0Z",shade)
        path("0 0H60Q57 74 24 114 Q45 151 38 205H0Z",c)
        path("6 0H23Q26 83 14 110Q23 159 18 205H6Z",fold)
        path("42 0H53Q45 72 24 91Q43 43 42 0 M22 123Q41 159 33 205H27Q29 160 22 123",edge)
        path("0 104Q18 110 26 106L28 114Q13 120 0 113Z",gold)
        line("0 106Q11 110 25 108",sun,2.5)
        line("21 114Q35 118 30 131",gold,3)
        path("30 126Q25 129 23 140L33 141Q36 131 30 126Z",sun)
    })
}
function cottage(warm,open){
    rect(0,0,334,205,warm?"f69c87":"71c7bc")
    path("0 0H334V16H21V205H0Z M315 0H334V205H264Z",shade)
    panelling(334,131,warm?"ba5e5e":"328490",warm?"d7766a":"54a79e")
    if(warm){
        fairyLights(25,1,284,25,9)
        framedCoast(124,48,1.02)
        for(const x of [104,230])at(x,0,1,()=>{
            line("0 0V43 M-11 60L0 39L11 60",wood,2.4)
            path("-14 58H14Q14 71 0 71T-14 58",ivory)
            rect(-15,57,30,5,brass,2)
            for(let i=0;i<4;i++)leaf(-9+i*6,58,.38,i*37-54,i%2?jade:pine)
            blossom(3,53,.54,milk)
        })
    }else{
        shelf(open?95:52,82,open?103:123)
        vase(open?114:79,82,.89,"ed8051",true);books(open?139:111,82)
    }
}
function canister(x,y,h,c){
    at(x,y,1,()=>{
        rect(-12,-h,24,h,c,5)
        path("5 0Q10 -12 5 -"+h+"H12V-5Q12 0 7 0Z",shade)
        rect(-13,-h,26,7,walnut,2)
        rect(-9,-h+1,13,2,brass,1)
        oval(0,-h/2+3,5,7,c==milk?wood:ivory)
        line("-1 "+(-h/2-2)+"q-3 3 1 5t0 5",c==milk?sun:wood,1.6)
    })
}
function cafe(open){
    rect(0,0,334,205,"ffda91")
    many(6,i=>line("0 "+(i*22+5)+"h334","f1bb77",1.3))
    panelling(334,132,"af6155","db8b5b")
    rect(0,0,334,12,"f4b670")
    shelf(48,68,109)
    canister(69,68,36,milk);canister(100,68,30,tomato);canister(132,68,41,teal)
    for(const x of [72,101,130])at(x,76,1,()=>{
        path("0 0V7Q0 14 -6 14",walnut,2.5)
        oval(-5,15,4,6,null,milk,3)
        rect(-14,14,16,15,milk,4)
        rect(-14,18,16,3,x==101?teal:tomato)
    },10)
    at(170,33,1,()=>{
        rect(4,4,74,78,shade,6)
        rect(0,0,74,77,wood,5)
        rect(5,5,64,67,"215760",3)
        // An illustrated pastry special, distinct from the wall mural.
        line("16 14H33 M42 14H57 M17 56H56 M24 63H48",aqua,2)
        dot(37,14,2,gold)
        path("13 46C9 15 62 12 61 46Q61 51 56 47Q37 34 18 48Q13 51 13 46Z",brass)
        path("14 44Q14 29 25 27L29 38Q21 38 14 44M60 44Q59 30 48 27L44 38Q52 39 60 44Z",sun)
        path("22 27Q25 23 32 24L34 38L29 41Q25 36 22 27M52 27Q46 23 42 24L40 38L45 41Q49 36 52 27Z",gold)
        path("29 24Q37 20 45 24L41 40Q37 43 33 40Z",sun)
        line("33 26Q36 24 40 25 M24 29L26 28 M48 28L50 29",ivory,2.4)
    })
    if(open)pendant(275,0,.73,teal)
}
function vinyl(x,y,r,label){
    dot(x+3,y+4,r,shade);dot(x,y,r,ink)
    dot(x,y,r*.76,null,"3c5379",2.5)
    dot(x,y,r*.55,null,"3c5379",1.7)
    dot(x,y,r*.35,label);dot(x,y,r*.085,ivory)
    at(x,y,r/31,()=>path("-26 -10Q-19 -25 -7 -28L-11 -17Q-17 -14 -18 -9Z M26 10Q19 25 7 28L11 17Q17 14 18 9Z","ffffff33"))
}
function music(){
    rect(0,0,334,205,"8caed2")
    path("30 0H275L219 130H6Z","b7cde6")
    panelling(334,130,"42608c","6282ae")
    fairyLights(32,0,270,24,8)
    // Gramophone with a flared brass horn, wood plinth and record.
    at(69,43,1,()=>{
        shelf(-11,67,94)
        rect(-1,46,74,21,wood,4);rect(3,52,66,9,walnut,3)
        rect(27,54,17,5,gold,2.5)
        oval(33,46,31,5,ink);oval(33,45,11,2.7,tomato)
        line("62 49V33Q63 27 51 24",walnut,7)
        path("56 20Q33 20 24 -7L2 15Q30 34 57 29Z","ea8d49")
        path("55 20Q33 19 24 -7L16 2Q33 22 55 24Z",sun)
        at(15,4,1,()=>{oval(0,0,14,25,gold);oval(0,0,10,21,wood);oval(2,0,6,11,walnut)},40)
        line("58 39L44 43",ivory,3)
    })
    line("216 41L216 56M216 41L234 37V53",marine,3.8)
    oval(212,57,6,4,marine);oval(230,54,6,4,marine)
}
function kitchen(){
    rect(0,0,462,205,"ffdda2")
    many(7,i=>rect(0,i*21,462,1.7,"f2bd84"))
    many(19,i=>rect(5+i*30,0,1.7,140,"f2bd84"))
    rect(0,0,462,10,"edab71")
}
function skillet(x,y,z,c){
    at(x,y,z,()=>{
        rect(-3,0,6,36,walnut,3)
        dot(0,5,1.5,sun)
        dot(2,42,19,shade)
        dot(0,38,19,c);dot(0,38,15,slate)
        line("-11 39Q-12 30 -3 27","7996ad",3)
        rect(-5,17,10,5,brass,2)
    })
}
function pastryShop(){
    kitchen()
    panelling(462,96,"bb684c",milk)
    for(const x of [340,397]){
        rect(x,0,55,72,teal,3)
        rect(x+5,4,45,63,sea,4)
        rect(x+11,10,33,50,teal,3)
        rect(x+13,12,30,45,sea,2)
        dot(x==340?383:408,41,4,sun)
    }
    pendant(166,0,1.03)
    rect(354,82,89,13,ivory,4)
    line("361 86H436",brass,2)
}
function breakfast(){
    kitchen()
    panelling(334,132,"408985","68ada0")
    shelf(119,103,97)
    at(141,66,1,()=>{
        line("1 15Q-2 -10 14 -10Q30 -10 27 15",slate,5)
        path("1 16L-10 7L-17 8L0 28Z",teal)
        path("0 10Q-13 22 -6 35H34Q41 23 27 10Z",teal)
        path("1 11Q-6 18 -4 28H28Q30 20 24 11Z",sea)
        line("3 16L1 22",ivory,3)
        rect(-8,32,44,5,slate,2.5)
        rect(-2,8,32,5,slate,2)
        dot(14,6,4,red)
        blossom(16,23,.57,milk)
    })
    vase(194,103,.63,tomato)
    many(14,i=>{
        const x=i*24
        path(x+" 0h24v13q-12 17 -24 0Z",i%2?teal:sea)
        rect(x,0,24,10,i%2?sea:mint)
    })
    pendant(179,0,.87)
}
// A botanical arch frames the wedding couple in the café.
function conservatory(){
    rect(0,0,334,205,"5fa39e")
    panelling(334,131,"39767c","508f90")
    group("translate(35 0) scale(.79 1)",()=>{
        path("75 205V102C75 -15 259 -15 259 102V205Z",ivory)
        path("83 205V102C83 -5 251 -5 251 102V205Z","f78f79")
        path("83 104Q133 70 180 99T251 93V205H83Z","cf6963")
        for(const dir of [1,-1])group("translate("+(dir==1?0:334)+" 0) scale("+dir+" 1)",()=>{
            line("79 100Q81 36 144 20",pine,5)
            for(const [x,y,a] of [[81,93,-65],[82,81,38],[91,54,-58],[100,48,35],[114,31,-53],[137,23,63]])
                leaf(x,y,.76,a,a<0?jade:pine)
            blossom(89,70,.93,milk);blossom(107,40,1.16,pink);blossom(129,25,.8,milk)
        })
    })
    // A small floral swag hangs from the arch, clear of the landing.
    line("137 31Q166 56 195 31",pine,4)
    leaf(148,39,.63,-58,jade)
    leaf(184,39,.63,58,jade)
    blossom(155,40,.90,milk)
    blossom(177,40,.90,milk)
    blossom(166,44,1.14,pink)
    drapes("c84450","9b3749","ed7565")
}
// A free section above the shelf holds the order-specific souvenir.
function gallery(warm){
    rect(0,0,334,205,warm?"f5b592":"83c7bc")
    panelling(334,132,warm?"b45a57":"337d85",warm?"d77e60":"509e9e")
    path("65 104V76Q65 21 117 21H156Q207 21 207 76V104Z",ivory)
    path("72 104V76Q72 28 117 28H156Q200 28 200 76V104Z",warm?"f58b77":"469799")
    shelf(59,104,155)
    pendant(225,0,.67,warm?teal:orange)
    drapes(...(warm?["c84450","9b3749","ed7565"]:["267489","255c76","4da4ad"]))
}
function library(warm){
    rect(0,0,334,205,warm?"f3bf85":"a0b7d8")
    panelling(334,133,warm?"9b5555":"486a91",warm?"cf785a":"648fbb")
    for(const x of [47,96,145,194,243,292])rect(x,0,2,133,"ffffff30")
    fairyLights(25,1,277,19,8)
    shelf(64,104,144)
    at(71,104,.73,()=>books(0,0))
    vase(190,104,.66,warm?teal:tomato)
    drapes(...(warm?["108682","176969","37a895"]:["81547a","653f63","b77688"]))
}
function reception(warm){
    const trim=warm?"ad5055":"247884"
    rect(0,0,462,152,warm?"f5937e":"61bdb5")
    path("0 0H462V10H17V152H0Z M460 0L410 152H462V0",shade)
    panelling(462,100,trim,warm?"ce6262":"409a9b")
    if(warm){
        fairyLights(13,0,218,17,7);fairyLights(231,0,218,17,7)
        shelf(19,81,58);vase(48,81,.94,ivory,true)
        framedCoast(296,35,.83)
    }else{
        pendant(227,0,.91)
        shelf(32,74,108)
        vase(54,74,.81,tomato);books(79,74)
        framedCoast(303,29,.54)
    }
}
function workshop(){
    rect(0,0,334,205,"abd5c8")
    rect(0,0,334,12,"478d92")
    panelling(334,135,"347681","28596c")
    for(const x of [0,311]){
        rect(x,0,23,205,"276375")
        rect(x+6,0,6,205,"448698")
        for(const y of [24,91,157])dot(x+11,y,3.8,"72ada6")
    }
    rect(45,28,139,92,shade,7)
    rect(41,24,139,92,"335a6b",7)
    rect(47,30,127,80,"50949b",4)
    many(9,i=>many(5,j=>dot(54+i*14,38+j*16,1.6,"326276")))
    for(const [x,y,z] of [[72,55,1],[105,56,.82]])at(x,y,z,()=>{
        path("-12 -10L-6 -12V-3H6V-12L12 -10V1L5 8V37Q0 45 -5 37V8L-12 1Z",milk)
        dot(0,35,2.4,marine)
        line("0 13V27","96cccb",2.5)
    })
    rect(133,53,5,45,slate)
    rect(128,49,15,29,tomato,5)
    rect(128,69,15,6,sun,2)
    line("157 51V96",sun,8)
    many(6,i=>line("154 "+(55+7*i)+"h3",wood,1.8))
    pendant(226,0,1.13)
    for(const x of [270,289])rect(x,26,8,84,"609f94",4)
}
function interior(warm,open,variant=false){
    if(variant){
        if(warm)cafe(open)
        else music()
    }else cottage(warm,open)
    if(open)return
    if(variant)drapes(...(warm?["108682","176969","37a895"]:["81547a","653f63","b77688"]))
    else drapes(...(warm?["d13e45","ae3544","ff8271"]:["257389","1f5b7d","52b4bb"]))
}
art("pier/interiors",1400,4000,()=>{
    many(4,i=>cell(10+(i%2)*700,10+Math.floor(i/2)*440,680,420,334,205,()=>interior(i%2==0,i>=2)))
    many(2,i=>cell(10+i*700,890,680,320,462,152,()=>reception(i==0)))
    cell(10,1230,680,320,462,152,pastryShop)
    cell(710,1230,680,320,334,205,workshop)
    many(4,i=>cell(10+(i%2)*700,1570+Math.floor(i/2)*440,680,420,334,205,()=>interior(i%2==0,i>=2,true)))
    cell(10,2450,680,420,334,205,breakfast)
    cell(710,2450,680,420,334,205,conservatory)
    many(2,i=>cell(10+i*700,2890,680,420,334,205,()=>gallery(i==0)))
    many(2,i=>cell(10+i*700,3330,680,420,334,205,()=>library(i==0)))
    // Wall panels can resize independently of the circular wall decor.
    cell(10,3770,204,204,68,68,()=>clockFace(33,32))
    cell(234,3770,204,204,68,68,()=>vinyl(33,32,29,tomato))
    cell(458,3770,330,210,110,70,()=>{
        line("7 5H103",pine,6)
        skillet(34,2,1.1,tomato);skillet(77,2,.82,teal)
    })
    cell(808,3770,580,128,290,64,()=>{
        line("5 5H57M196 5H285",teal,6)
        skillet(25,2,.88,tomato)
        skillet(226,2,.94,teal);skillet(269,2,.76,orange)
    })
},[1400,4000])
