const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,star,milk,white}=require("../draw.cjs")
const {seal,leaf,blossom}=require("./motifs.cjs")
const {plume}=require("./stalls.cjs")
const {eye}=require("./giants.cjs")

// Portrait goods. A swinging door, glass, keyboard, feet and passengers
// keep the exact local origins of the corresponding physical parts.
function door(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 1:
        // Celadon enamel, lacquered freezer compartment and a plum branch.
        r(0,0,76,128,accent,10)
        p("0 33V10Q0 0 10 0H66Q76 0 76 10V33Z",main)
        r(0,30,76,5,shade);r(13,15,28,6,trim,3)
        d(31,74,25,wall)
        p("3 96Q31 75 37 53Q38 76 8 103Z",shade)
        l("21 82L16 63 M30 73L44 77",shade,3)
        blossom(43,77,.53);blossom(37,57,.61);blossom(15,66,.49)
        leaf(16,87,.28,-46,light)
        r(0,116,76,12,shade,5)
        break
    case 2:
        r(0,0,76,128,main,13)
        p("0 19Q21 60 11 126Q0 127 0 110Z",shade)
        for(const y of [9,95]){
            r(0,y,76,23,shade,3)
            for(const x of [0,25,50])p(x+" "+y+"l13 11 -13 12 12 0 13 -12 -13 -11Z",x===25?trim:accent)
        }
        at(32,64,.55,()=>seal(t,milk))
        break
    case 4:
        r(0,0,76,128,main,12)
        p("0 44V6L21 23Q39 16 54 23L76 4V44Z",shade)
        for(const x of [22,52])l(x-7+" 29q7 -10 14 0",milk,4)
        p("31 33h12l-6 7Z",accent)
        r(0,46,76,6,deep)
        r(0,53,76,68,accent,5)
        o(27,83,19,12,milk);p("38 84L51 71V95Z",milk);d(18,81,3,deep)
        r(10,106,32,5,shade,2)
        break
    case 6:
        r(0,0,76,128,"be582b",13)
        p("0 33L27 0H53L76 23V82L33 121L0 89Z",trim)
        p("0 33L27 0L18 37L0 89Z M76 23V82L33 121L54 77Z",light)
        p("21 44Q12 21 32 19Q55 13 54 47L40 46L30 58L11 50Z",shade)
        d(31,32,8,trim);d(18,40,4,trim)
        l("43 47Q19 89 46 92Q54 87 49 81M19 54L39 66M17 66L41 76M21 79L35 86",shade,5)
        l("15 34L22 20M47 24l6 9",milk,4)
        break
    case 7:
        r(0,0,76,128,shade,21)
        r(0,12,76,86,deep,19)
        for(const x of [18,31,44])l(x+" 55q-10 33 4 25",accent,7)
        o(32,46,22,22,accent);eye(32,46,13,deep,0)
        p("5 44L25 14H34L6 55Z",white+"61")
        r(17,107,42,9,trim,5)
        break
    case 8:
        r(0,0,76,128,milk,10)
        p("0 114V46A38 38 0 0 1 76 46V114Z","77b5dc")
        p("0 92Q6 77 17 81Q24 62 37 78Q51 76 55 95Q67 83 76 94V116H0Z",white)
        for(const x of [5,20,35,50,65]){
            const y=58-Math.min(x,70-x)
            r(x,y,6,115-y,main,3)
        }
        p("0 112V77Q38 56 76 77V112Z",main)
        p("0 112V87Q36 67 36 83V112Z M76 112V87Q40 67 40 83V112Z",light)
        star(38,45,38,trim);r(0,113,76,13,main,4)
        break
    case 9:
        r(0,0,76,128,shade,10)
        r(0,10,76,12,main,4);r(21,12,34,7,trim,3)
        p("0 100V66A38 38 0 0 1 76 66V100Z",deep)
        at(34,66,.66,()=>seal(t,light))
        r(0,100,76,8,main,4)
        break
    default:r(0,0,76,128,main,10);at(38,63,.58,()=>seal(t))
    }
}
function cabinet(t){
    const {n,main,accent,deep,light,trim,shade}=t
    // The closed door hides the shelves, leaving a shadow under the unit.
    r(0,0,76,128,shade,n===7?23:11)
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
        at(114,11,.72,()=>plume(t));o(62,38,48,34,main);o(62,32,47,31,deep)
        return
    }
    if(n===7){
        p("1 31Q19 1 64 1Q111 1 123 31Q123 70 64 70Q2 70 1 31",main)
        o(62,35,53,28,deep);return
    }
    r(0,0,124,72,light,15);r(0,0,94,72,deep,14)
    for(const y of [17,34])d(108,y,6,deep)
    r(102,44,12,13,accent,3)
}
function screen(t){
    const {n,deep,main,accent,trim,light}=t
    if(n===2){
        d(54,34,26,main);d(56,30,17,trim)
        p("28 51Q45 42 46 27L39 26Q57 14 74 28L52 30L49 45L85 52Z",deep)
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
