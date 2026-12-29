const {path:p,rect:r,oval:o,dot:d,line:l,at,milk}=require("../draw.cjs")
const {head}=require("./neighbors.cjs")
const {seal,lantern,planet}=require("./motifs.cjs")

// Cargo compartments have their own construction, separate from the cab.
// Coordinates here are centred on the panel, 120 × 80 units.
function loadBox(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 1:
        r(-53,-23,106,58,shade,5)
        p("-63 -38Q-49 -27 -36 -35H36Q49 -27 63 -38Q57 -14 42 -14H-42Q-57 -14 -63 -38",accent)
        r(-49,-18,98,6,trim,3)
        for(const x of [-36,36])lantern(t,x,4,.46)
        at(0,10,.5,()=>seal(t))
        break
    case 2:
        p("-56 -28H56L48 34H-48Z",trim)
        p("-54 -10H54L51 17H-51Z",accent)
        for(const x of [-33,0,33])p(x+" -10l16 14 -16 13 -16 -13Z",milk)
        p("-60 -26Q-55 -41 0 -41T60 -26Z",shade)
        r(-60,-29,120,9,light,4)
        break
    case 3:
        p("-49 34V-11L0 -37L49 -11V34Z",milk)
        l("-57 -9L0 -39L57 -9",accent,10)
        p("-27 34V10A27 27 0 0 1 27 10V34Z",deep)
        at(0,11,.4,()=>seal(t))
        break
    case 4:
        p("-49 26L-47 -40L-18 -26H18L47 -40L49 26Q0 41 -49 26",light)
        p("-47 -6H48V15H-47Z",main)
        p("-43 -30L-25 -21H-43Z M43 -30L25 -21H43Z",shade)
        p("-24 4Q-9 -21 10 -1L26 -10V18L10 9Q-9 29 -24 4",trim)
        d(-12,2,4,deep)
        break
    case 5:
        r(-55,-26,100,58,deep,12);r(45,-8,12,23,light,4)
        for(const x of [-46,-18,10])r(x,-18,23,42,x===10?main:light,4)
        p("-3 -31L-20 7H-5L-9 30L15 -2H1L16 -31Z",trim)
        break
    case 6:
        p("-60 17Q-36 -14 -13 -14H50Q61 2 50 26L-9 34Z",shade)
        for(const [x,y,z] of [[-40,4,.74],[-15,-7,1],[17,-10,1.08],[45,-8,.85]])at(x,y,z,()=>{
            p("-17 5Q-10 -26 11 -27Q17 -23 14 5Z",accent)
        })
        p("-61 13Q-9 -16 53 -9L52 7Q0 0 -52 28",main)
        p("-37 25Q-5 10 54 12V34H-13Z",light)
        break
    case 7:
        p("-46 8Q-45 -34 0 -34Q45 -34 46 8",light)
        p("-34 7Q-34 -21 0 -21Q34 -21 34 7",accent)
        o(0,15,54,19,deep);o(0,6,62,14,trim)
        r(-26,4,52,6,shade,3)
        break
    case 8:
        p("-53 -33Q-18 -22 52 13Q14 44 -18 25L-6 17Q-37 18 -44 0L-26 -1Q-53 -9 -53 -33",milk)
        p("-37 -16L47 15L22 19Z",light)
        break
    case 9:
        p("-56 -33Q-4 -29 56 19Q28 9 10 31Q-3 10 -31 18Q-28 -10 -56 -33",deep)
        p("-28 -22Q-7 -16 18 2L-10 -5L-7 9Z",light)
        at(37,-9,.45,()=>seal(t,trim))
    }
}

function tail(t){
    const {n,main,accent,deep,shade,trim,light}=t
    // On the rocket the local motif is part of the tail plane.
    switch(n){
    case 1:
        p("6 3Q27 29 66 18L101 59H36Z",accent)
        p("23 22Q46 37 63 28L85 52Q41 55 23 22",trim)
        break
    case 2:
        p("9 2Q68 3 102 66L30 62Z",accent)
        at(48,34,.43,()=>seal(t))
        break
    case 3:
        p("16 2Q70 6 102 55L29 69Z",accent)
        at(49,33,.4,()=>seal(t,milk))
        break
    case 4:
        p("16 64L28 2L97 59Z",shade)
        p("33 49L37 22L67 49Z",light)
        break
    case 5:
        p("14 60V5L62 21L87 54Z",shade)
        p("21 14L56 28L60 37L21 23Z",light)
        break
    case 6:
        p("15 57Q16 20 34 3Q54 3 57 46Q66 14 75 13Q98 25 99 59Z",accent)
        p("17 52Q57 32 108 57L17 78Z",shade)
        break
    case 7:
        p("9 3Q54 7 110 57L18 76Z",shade)
        planet(51,37,.58,accent,trim)
        break
    case 8:
        at(57,41,.94,()=>loadBox(t))
        break
    case 9:
        p("6 1Q66 53 99 18Q93 40 77 63L27 68Z",trim)
        p("21 23Q44 50 76 41L61 62H38Z",light)
    }
}

// Axles at (52,114) and (200,114). The rack feet rest at y=16.
// Leave the window open for the independent blink and braking poses.
function body(t,k){
    const {n,main,accent,deep,shade,trim,light}=t
    const base=[main,accent,shade,main][k]
    const paint=[trim,milk,main,accent][k]
    const glass=["","51324a","50304a","22476b","43306a","18385d","1f5050","3e2f79","435999","462543"][n]
    if(k===0){
        p("15 104V28Q15 16 31 16H181Q204 16 217 42L229 66Q243 70 243 92V103Z",base)
        p("143 75V27H182Q197 27 204 43L221 75Z",glass)
        r(142,80,17,5,trim,2)
        at(74,49,1,()=>loadBox(t))
    }else if(k===1){
        // The dog park bus carries a giant biscuit on two straps.
        p("12 99L5 49Q4 14 46 14H183C219 14 230 58 242 82V102Z",milk)
        p("15 61Q60 57 98 67T237 69L243 101H12Z",base)
        p("147 76V24H181Q201 24 222 76Z",glass)
        for(const x of [23,64,105]){
            r(x,26,34,32,shade,7)
            p((x+12)+" 26h12l-15 32h-8Z",light+"88")
        }
        at(78,66,1,()=>{
            for(const x of [-49,49])for(const y of [-7,7])d(x,y,10,trim)
            r(-47,-9,94,18,trim)
            for(const x of [-30,30])r(x,-14,7,28,deep,3)
        },-4)
        at(138,84,.27,()=>seal(t,n===8?deep:milk))
    }else if(k===2){
        // Raised cab and a short, sloped bonnet on the trail truck.
        p("10 64L87 50L99 13H164L186 44L223 49L242 66V99H10Z",base)
        p("100 74L109 24H155L178 74Z",glass)
        p("11 67H94V92H10Z",paint)
        at(51,44,.78,()=>loadBox(t))
        p("179 49L220 55L234 70H194Z",main)
        p("193 71H234L220 86H208Z",milk)
        r(106,76,15,5,trim,2)
        r(82,96,88,16,deep,6)
    }else{
        // A swept tail, single-piece canopy and a twin-port thruster.
        p("31 65Q121 11 163 16Q223 17 248 84Q218 109 121 106H27Z",base)
        tail(t)
        p("113 71Q121 26 165 26Q205 26 219 71Z",glass)
        p("14 68Q97 77 160 72Q213 70 247 70Q226 110 44 91Z",light)
        for(const y of [62,84]){
            r(6,y-9,24,18,deep,5)
            r(2,y-6,9,12,trim,3)
        }
        r(20,54,76,15,shade,7)
        r(12,56,64,7,trim,3)
    }
    const driver=[177,180,134,168][k],bottom=[75,76,74,71][k]
    at(driver,bottom,1,()=>{
        p("-21 0Q-16 -23 0 -18Q15 -21 19 0Z",k===1?main:accent)
        l("15 -5H24L25 -10",milk,6)
        l("22 -13L28 -3",deep,6)
    })
    // A single running board and solid mudguards leave the tyre edge clear.
    r(9,94,235,15,base,7)
    r(88,100,76,8,k===2?trim:paint,4)
    for(const hub of [52,200])p((hub-32)+" 112a32 29 0 0 1 64 0Z",k===2?main:shade)
    r(227,84,20,10,milk,5)
    if(k!==3)r(7,74,12,18,"fb5541",4)
    if(k===2||k===3)r(84,13,103,10,shade,5)
}
function driver(t,i,pose){
    head(t,i,pose,true)
    if(i===4){
        for(const x of [19,125])r(x-9,59,18,38,t.deep,9)
        l("121 90Q115 108 90 108",t.deep,5);d(91,108,6,t.trim)
    }else if(i===5){
        p("17 60H127L121 85Q117 97 94 94Q78 94 75 74H69Q67 96 48 94Q24 96 22 82Z","332951")
        l("35 68l10 12M86 68l10 12","9ddfe9",6)
    }
    if(i===0){
        p("20 54Q19 25 72 25Q116 23 122 54Z",t.accent)
        r(10,48,113,11,t.shade,5)
        r(53,31,29,19,t.trim,3)
        l("55 33l12 9 12 -9",t.deep,3)
    }else if(i===1){
        p("20 49Q77 29 124 48L128 60Q77 46 20 61Z",t.trim)
        p("103 45L122 16L124 35L141 38L116 57Z",t.accent)
    }else if(i===2){
        p("18 49Q26 10 69 14Q118 8 127 49Z",t.main)
        r(12,44,120,14,t.trim,7)
        r(60,12,23,36,t.trim,8)
    }else if(i===3){
        p("17 54Q10 10 84 19Q134 24 118 48Z",t.shade)
        p("20 47L99 41L58 57H4Z",t.light)
        d(102,34,8,t.trim)
    }
}
// One cab and its courier per district. Slot zero uses the original pier art.
const crews=[[0,0],[0,0],[2,1],[1,0],[0,0],[0,4],[2,0],[3,1],[3,0],[2,2]]
module.exports=(t,add)=>{
    const [model,courier]=crews[t.n]
    add("cab",252,132,()=>body(t,model),2)
    for(const pose of ["driver","driver_blink","driver_surprise"]){
        add(pose,144,128,()=>driver(t,courier,pose.slice(7)),1.12)
    }
    add("wheel",48,48,()=>{
        d(24,24,24,"1d2132")
        d(24,24,15,[2,6,9].includes(t.n)?t.trim:milk)
        for(let i=0;i<5;i++)at(24,24,1,()=>p("-4 -13Q-1 -14 4 -13L2 -7H-2Z",t.shade),72*i)
        d(24,24,5,t.main)
    },3)
    add("rack",183,44,()=>{
        r(11,33,154,11,t.deep,4)
        for(const x of [29,99]){
            l(x+" 35l49 -24",t.accent,10);l(x+" 11l49 24",t.deep,10);d(x+24,23,4,t.trim)
        }
        r(0,0,183,12,t.deep,6);r(0,0,183,7,t.trim,3)
    },2)
}
module.exports.models=crews.map(([model])=>model)
