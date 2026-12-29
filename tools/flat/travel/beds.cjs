const {path:p,rect:r,oval:o,dot:d,line:l,at,many,star,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud}=require("./motifs.cjs")
const {head}=require("./neighbors.cjs")

function bed(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 3: // dog bed
        r(8,5,136,68,shade,34);r(18,9,116,48,deep,24)
        l("9 39Q8 67 34 66H118Q143 68 142 39",main,17)
        l("33 65h88",light,5)
        r(62,55,28,17,accent,4);at(76,64,.15,()=>seal(t,milk))
        break
    case 4: // basket
        p("11 19L24 0L42 15H110L126 1L140 19V50H11Z",shade)
        p("1 36Q77 50 151 36L137 72H16Z","b6613b")
        for(let i=0;i<8;i++)l((11+i*17)+" 45l10 23","eea662",6)
        r(1,36,150,13,main,6);r(14,66,125,9,deep,4)
        o(71,56,12,8,milk);p("80 56l11 -9v17Z",milk);d(66,55,2,deep)
        break
    case 6: // palm cradle
        p("0 10Q66 76 150 7Q117 91 61 74Q16 66 0 10",shade)
        for(let i=0;i<9;i++)leaf(24+13*i,57,1-(i%3)*.1,(i-4)*9,i%2?light:main)
        p("5 25Q70 69 151 18L125 59L77 74L49 61L40 50L33 52Z",main)
        l("17 35Q73 83 143 33",light,6)
        for(const x of [24,126])d(x,43,9,accent)
        break
    case 7: // two-seater shuttle
        o(76,37,59,37,accent);o(76,36,55,32,deep)
        p("0 38H152L129 63L93 71H58L18 60Z",shade)
        o(76,46,76,15,main);o(76,63,29,12,accent);o(76,65,21,7,deep)
        many(7,i=>d(16+i*20,48,5,i%2?light:trim))
        break
    case 8:
        cloud(77,55,.69,deep);cloud(79,51,.7,milk)
        cloud(78,75,.69,light);cloud(74,69,.68,white)
        star(76,58,27,main);star(29,53,18,main)
        break
    case 9:
        p("24 62L4 2Q43 30 77 3Q106 24 149 1L130 63Z",deep)
        p("12 14L27 25L45 22H111L139 15L123 68H26Z",main)
        for(const x of [14,138]){
            p(x-10+" 38l9 -34 11 34Z",trim);r(x-11,34,22,32,shade,8);d(x,37,7,light)
        }
        r(7,55,138,20,deep,6)
        many(7,i=>p((20+i*16)+" 56l10 14 6 -14Z",milk))
        break
    default:
        r(18,0,116,61,shade,18);r(25,4,102,54,main,18)
        r(12,41,128,24,light,10)
        for(const x of [1,122])r(x,20,29,44,main,14)
        r(6,54,140,15,deep,4)
        many(8,i=>p((13+i*16)+" 61l7 -6 7 6 -7 6Z",i%2?accent:trim))
        for(const x of [17,118])r(x,68,15,8,trim,3)
    }
}
function cushion(t,variant=0){
    const {n,deep,trim,accent,main,light,shade}=t
    if([3,4,7].includes(n)){
        at(1,0,.285,()=>head(t,variant,variant?"calm":"joy"))
        if(n===7){l("5 31q15 11 32 0",trim,4)}
    }else if(n===6){
        o(22,18,17,18,milk);o(14,13,6,6,variant?accent:main);o(28,24,8,6,variant?trim:shade);d(27,8,3,main)
    }else if(n===8){
        star(21,19,40,variant?accent:main);star(21,18,22,trim)
    }else if(n===9){
        at(21,19,.4,()=>seal(t,variant?trim:light))
    }else{
        r(1,1,41,36,milk,11);at(21,19,.34,()=>seal(t,variant?shade:accent))
    }
}
module.exports={bed,cushion}
