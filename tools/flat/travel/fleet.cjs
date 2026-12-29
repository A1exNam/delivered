const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,milk,white}=require("../draw.cjs")
const {head}=require("./neighbors.cjs")
const {seal,lantern}=require("./motifs.cjs")

// Axle centres (52,114) and (200,114). The rack rests at y=16.
// Keep the cabin open so the driver and suspension can move separately.
const seats=[[177,50],[180,52],[134,53],[168,47]]
function body(t,k){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    const base=[main,accent,shade,deep][k]
    const edge=[trim,light,trim,accent][k]
    const [x,y]=seats[k]
    const badge=k===2?54:69
    // The scissors on the moving rack sit on a cross rail above the cab.
    r(58,12,148,13,deep,6)
    r(65,13,134,5,edge,2)
    // Each garage model has a distinct tail, deck and windscreen.
    if(k===0){
        p("11 103V30Q11 13 29 13H181Q204 13 217 42L229 66Q243 70 243 92V103Z",base)
        r(20,21,111,62,7===n?shade:wall,12)
        r(25,26,101,52,deep,9)
        p("146 73V26H183Q198 26 204 42L218 73Z",deep)
    }
    if(k===1){
        p("15 102L6 46Q3 14 42 14H183C219 14 230 58 242 82L242 102Z",base)
        p("15 79Q113 57 166 75T229 71L242 99H15",milk)
        p("14 48Q26 26 44 31H131L126 62H19Z",shade)
        p("142 66L149 24H181Q202 24 217 66Z",deep)
        l("29 80Q56 74 105 85Q132 86 149 78",edge,6)
    }
    if(k===2){
        p("19 100L11 37L74 28L91 12H168L188 41L226 48L244 77V100Z",base)
        p("94 70L105 22H156L178 70Z",deep)
        l("192 52L220 58L231 74L206 74",edge,10)
        for(let i=0;i<3;i++)p((25+i*21)+" 37l4 -26 18 21Z",edge)
        p("14 72L102 61L116 99H14Z",main)
    }
    if(k===3){
        p("10 5Q39 13 63 44L119 21Q195 -18 240 65L250 82L240 100H14L0 83L25 57Z",base)
        p("11 14L64 58H23Z",edge)
        r(28,55,90,25,shade,12)
        p("111 61C130 4 192 -5 218 61",light)
        p("123 61C140 11 187 8 206 61",deep)
        p("18 92L123 62Q185 86 243 73L239 91H37Z",edge)
        r(6,63,29,25,main,5)
    }
    // Local bodywork, shaped to clear the lift, sides and axles.
    switch(n){
    case 1:
        p("4 1Q18 19 39 12H125L141 1L135 21H14Z",accent)
        l("15 19H136",trim,5)
        if(k!==2)for(const u of [32,110])at(u,48,.43,()=>lantern(t,0,0,1))
        break
    case 2:
        for(let j=0;j<4;j++)at(98+22*j,90,1,()=>p("-11 0L0 -10L11 0L0 10Z",j%2?trim:deep))
        p("5 29L15 10H94L85 22H19L15 29Z",trim)
        l("23 21L37 10L50 21L63 10L76 21",shade,5)
        break
    case 3:
        p("10 39L52 4L96 33L90 41L53 18L15 49Z",trim)
        p("213 67Q248 58 249 77Q244 92 218 87Z",milk);o(239,71,11,8,deep)
        break
    case 4:
        p("13 32L19 1L48 25M83 24L108 2L112 34",light)
        p("231 79C218 70 207 66 204 60Q220 66 230 65",light)
        l("219 78l27 -5M222 83l24 3",deep,3)
        break
    case 5:
        r(32,14,48,8,light,4);r(101,76,57,15,deep,7)
        for(const a of [109,124,139])r(a,80,11,7,light,2)
        r(12,56,13,23,light,3)
        break
    case 6:
        for(let j=0;j<4;j++)at(20+j*20,24,1,()=>p("-11 0Q-3 -41 11 0Z",accent))
        p("212 66L239 71L228 87L217 76L210 88L201 72Z",milk)
        break
    case 7:
        p("6 88Q114 60 246 83L246 94Q135 118 6 94Z",light)
        l("16 90Q115 103 236 89",trim,6)
        o(33,16,19,10,trim)
        break
    case 8:
        p("56 74Q9 64 1 11L33 28L27 8L81 35Z",milk)
        l("9 33Q26 56 50 53M24 13Q41 36 70 41",trim,5)
        o(x,13,32,8,null,trim,5)
        break
    case 9:
        p("17 56Q3 43 2 6Q20 29 48 36Z",trim)
        p("197 79Q229 67 229 31Q247 60 227 85",trim)
        l("96 78L112 65L113 77L142 71",light,6)
    }
    r(9,94,235,16,deep,7)
    r(91,94,73,9,edge,4)
    for(const hub of [52,200])p((hub-31)+" 111a31 29 0 0 1 62 0Z",deep)
    r(227,86,17,10,milk,5)
    r(7,79,12,14,"ff4932",4)
    d(badge,51,26,deep)
    at(badge,51,.47,()=>seal(t))
    r(x-17,y+10,34,13,edge,7)
    l((x-30)+" "+(y+22)+"h60",edge,5)
}
function driver(t,i,pose){
    head(t,i,pose)
    if(i===4){
        for(const x of [19,125])r(x-9,59,18,38,t.deep,9)
        l("121 90Q115 108 90 108",t.deep,5);d(91,108,6,t.trim)
    }else if(i===5){
        for(const x of [48,95])r(x-22,60,44,33,t.deep+"db",14,t.trim,5)
        l("28 65L39 78M75 64L86 77M71 74H74",milk,5)
    }
    // Courier visor
    if(i<4){
        p("23 56Q61 31 119 50L124 61Q65 49 12 68Z",[t.accent,t.deep,t.main,t.shade][i])
        r(53,42,29,17,t.trim,3)
        l("55 44l12 9 12 -9",t.deep,3)
    }
}
module.exports=(t,add)=>{
    for(let i=0;i<4;i++)add("cab"+i,252,132,()=>body(t,i),2)
    for(let i=0;i<6;i++)for(const pose of ["driver","driver_blink","driver_surprise"]){
        add(pose+i,144,128,()=>driver(t,i,pose.slice(7)),1.12)
    }
    add("wheel",48,48,()=>{
        d(24,24,24,"1d2132");d(24,24,17,t.trim);d(24,24,13,t.deep)
        for(let i=0;i<3;i++)at(24,24,1,()=>r(-3,-13,6,13,t.light,2),120*i)
        d(24,24,6,milk)
    },3)
    add("rack",183,44,()=>{
        r(11,33,154,11,t.deep,4)
        for(const x of [29,99]){
            l(x+" 35l49 -24",t.accent,10);l(x+" 11l49 24",t.deep,10);d(x+24,23,4,t.trim)
        }
        r(0,0,183,12,t.deep,6);r(0,0,183,7,t.trim,3)
    },2)
}
