const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,star,milk,white}=require("../draw.cjs")
const {seal,leaf,blossom}=require("./motifs.cjs")
const {plume}=require("./stalls.cjs")
const {eye}=require("./giants.cjs")

// Portrait goods. A swinging door, glass, keyboard, feet and passengers
// keep the exact local origins of the corresponding physical parts.
function door(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 1:
        r(0,0,76,128,shade,7);r(5,6,66,114,accent,5,trim,3)
        for(const y of [10,99])r(9,y,58,16,main,3)
        o(36,61,29,33,deep);o(36,59,25,28,wall)
        l("16 66Q32 61 39 36M29 56L42 61",shade,3)
        blossom(43,57,.64);blossom(35,42,.53);blossom(24,62,.48)
        leaf(37,84,.34,-53,accent);leaf(37,84,.37,35,accent)
        for(const y of [17,107])d(37,y,5,trim)
        break
    case 2:
        r(0,0,76,128,shade,18)
        p("6 8H70Q59 70 70 120H6Q20 61 6 8",main)
        for(const y of [12,91]){
            r(6,y,64,26,deep,4)
            many(4,i=>p((6+i*16)+" "+(y+12)+"l8 -11 8 11 -8 12Z",i%2?trim:accent))
        }
        at(32,64,.55,()=>seal(t,milk))
        break
    case 4:
        r(0,0,76,128,main,12)
        p("0 44V6L21 23Q39 16 54 23L76 4V44Z",shade)
        for(const x of [22,52])l(x-7+" 29q7 -10 14 0",milk,4)
        p("31 33h12l-6 7Z",accent)
        r(0,46,76,6,deep)
        r(4,56,68,64,accent,6)
        o(27,83,19,12,milk);p("38 84L51 71V95Z",milk);d(18,81,3,deep)
        for(const x of [12,24,36])r(x,106,7,5,deep,2)
        break
    case 6:
        r(0,0,76,128,deep,13);r(5,6,66,113,"be582b",20)
        p("9 43L32 10L63 19L57 86L38 110L12 87Z",trim)
        p("21 44Q12 21 32 19Q55 13 54 47L40 46L30 58L11 50Z",shade)
        d(31,32,8,trim);d(18,40,4,trim)
        l("43 47Q19 89 46 92Q54 87 49 81M19 54L39 66M17 66L41 76M21 79L35 86",shade,5)
        l("15 34L22 20M47 24l6 9",milk,4)
        break
    case 7:
        r(0,0,76,128,deep,25);r(4,5,68,116,shade,21);r(8,10,60,94,trim,24);r(12,14,52,84,deep,23)
        o(36,45,19,23,accent);eye(35,42,11,deep,0)
        l("27 60Q13 85 32 82M43 57Q59 88 41 83",accent,6)
        d(24,23,3,milk);d(48,68,3,milk)
        r(21,109,32,7,deep,3);r(23,110,15,4,accent,2)
        break
    case 8:
        r(0,0,76,128,main,12);r(4,4,68,117,milk,10)
        p("10 114V43A28 28 0 0 1 66 43V114Z",deep)
        for(const x of [18,31,44,57])r(x-2,34,5,76,light,2)
        for(const y of [40,89])r(8,y,60,6,main,3)
        at(33,62,.55,()=>seal(t,white))
        star(38,18,26,main)
        break
    case 9:
        r(0,0,76,128,shade,10)
        r(3,5,70,23,deep,4);many(5,i=>r(8+i*13,9,7,14,i%2?main:trim,3))
        p("4 100V66A34 34 0 0 1 72 66V100Z",deep)
        at(34,66,.66,()=>seal(t,light))
        r(4,107,68,15,deep,6);r(21,111,34,6,main,3)
        break
    default:r(0,0,76,128,main,10);at(38,63,.58,()=>seal(t))
    }
}
function cabinet(t){
    const {n,main,accent,deep,light,trim}=t
    r(0,0,76,128,deep,n===7?23:11)
    for(const y of [19,57,94]){
        r(6,y-9,64,33,n===7?main:light,6)
        for(const x of [23,50])at(x,y+12,.68,()=>{
            if(n===4){
                o(-3,0,12,8,accent);p("6 0L14 -7V7Z",main);d(-9,-2,2,deep)
            }else if(n===1){
                o(0,0,15,12,main);r(-12,-11,24,5,accent);d(0,-14,4,trim)
            }else if(n===9)at(0,-4,.32,()=>seal(t,main))
            else {r(-12,-17,24,29,accent,6);r(-9,-21,18,6,deep,3);d(0,-3,6,trim)}
        })
    }
}
function theatre(t){
    const {n,main,deep,accent,trim,light,shade}=t
    if(n===3){
        p("6 70V21L61 1L118 23V70Z",accent)
        l("3 22L61 3L121 23",milk,7)
        r(17,21,90,50,deep,12);return
    }
    if(n===4){
        p("4 62L1 3L33 13H92L122 1L121 61Q65 78 4 62",main)
        p("7 12L27 17L9 31M112 11L98 20L114 31",light)
        r(17,16,90,51,deep,18);return
    }
    if(n===6){
        p("4 45L12 0L43 14L67 0L89 14L110 0L121 63L11 70Z",accent)
        r(0,13,124,59,shade,17);r(11,17,102,50,deep,12)
        for(let i=0;i<6;i++)p((17+i*16)+" 16l7 10 5 -10Z",milk)
        return
    }
    if(n===8){
        at(10,11,.72,()=>g("scale(-1 1)",()=>plume(t)))
        at(114,11,.72,()=>plume(t));o(62,37,48,35,main);o(62,37,42,30,deep)
        return
    }
    if(n===7){
        p("1 31Q19 1 64 1Q111 1 123 31Q123 70 64 70Q2 70 1 31",main)
        o(62,35,53,28,deep);return
    }
    r(0,2,124,70,main,15);r(3,0,118,65,light,12);r(7,6,89,54,deep,10)
    for(const y of [17,34])d(108,y,6,deep)
    r(102,44,12,13,accent,3)
}
function screen(t){
    const {n,deep,main,accent,trim,light}=t
    if(n===2){
        d(54,34,22,main);d(53,34,16,trim)
        l("21 52L46 49L52 28",deep,3)
        p("34 31Q30 24 48 23Q57 15 68 27Q56 32 34 31",deep)
        l("28 47H78",deep,3)
    }else if(n===5){
        for(const x of [34,64])r(x,18,8,18,light,4)
        l("44 43q10 10 20 0",trim,4)
    }else if(n===7){
        o(62,34,35,24,accent);eye(62,33,17,deep,-3)
        d(56,36,9,trim);d(55,37,5,deep)
        for(const x of [21,103])d(x,35,6,trim)
    }else if(n===6){
        p("27 58Q50 29 94 33L99 58Z",main)
        o(51,46,19,11,light);eye(72,40,7,deep)
        l("45 50q8 6 17 2",deep,3)
    }else if(n===4){
        o(56,40,20,13,accent);p("69 40L93 24V52Z",light)
        eye(48,37,4,deep);d(33,28,4,milk)
    }else at(62,n===3?46:38,.44,()=>seal(t,n===8?milk:trim))
    if(n!==7)p("26 43L43 22H51L31 50Z",white+"45")
}
module.exports={door,cabinet,theatre,screen}
