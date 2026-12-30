const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom,cloud}=require("./motifs.cjs")

// Pictures have their own skyline. The other two shelf arrangements are
// freestanding ornaments; their baseline sits directly on the shelf.
function picture(t){
    const {n,deep,shade,main,accent,light,trim,sky,land}=t
    if([1,2,6,8].includes(n)){
        r(11,10,84,101,milk,3)
        r(20,21,66,79,sky,2)
        d(68,39,12,n===8?milk:light)
        if(n===1){
            p("20 75Q37 37 52 65Q61 57 86 76V100H20Z",accent)
            l("18 42L45 61L72 53M32 50L43 36",deep,3)
            for(const [x,y] of [[66,54],[38,44],[31,51]])blossom(x,y,.44)
        }else if(n===2){
            p("20 83Q47 64 86 72V100H20Z",main)
            p("24 78V56Q24 41 39 41H54Q70 41 70 56V64Q75 72 80 61Q80 82 65 73L57 64V82H47V67H36V78Z",deep)
            o(49,54,10,14,accent);d(62,53,2,milk)
        }else if(n===6){
            p("20 67L45 41L86 73V100H20Z",shade)
            p("20 90L72 48L85 65V100H20Z",main)
            for(const a of [-33,0,45])leaf(36,99,.38,a,deep)
        }else{
            cloud(44,79,.3,white);cloud(58,92,.29,milk)
            star(48,52,34,trim)
        }
    }else{
        r(12,18,82,94,deep,7)
        if(n===3){
            p("12 78Q32 61 54 74T94 74V112H12Z",main)
            d(37,43,12,trim)
            l("41 79L71 53",milk,13)
            for(const [x,y] of [[35,74],[45,85],[66,48],[76,59]])d(x,y,8,milk)
        }else if(n===4){
            p("21 72Q41 38 66 64L83 50V90L66 76Q41 99 21 72",trim)
            d(35,68,4,deep);d(27,48,5,light);d(38,36,3,light)
        }else if(n===5){
            r(18,34,69,55,shade,5)
            l("21 62H34L42 46L55 78L68 54L75 62H84",light,5)
            r(26,94,34,4,trim,2)
        }else if(n===7){
            at(52,64,1,()=>{
                p("-14 -1L-26 24L0 15L26 24L14 -1 M-7 16Q0 50 7 16",accent)
                p("-12 16Q-24 -13 0 -36Q24 -13 12 16Z",trim)
                d(0,-7,8,shade)
            },32)
            glint(30,40,14);glint(76,84,10)
        }else{
            d(53,66,34,light)
            p("17 56Q30 46 43 63L45 51L53 57L61 51L63 63Q76 46 89 56Q78 59 78 71Q62 67 53 89Q44 67 28 71Q28 59 17 56",deep)
        }
    }
}
function curio(t){
    const {n,deep,shade,main,accent,light,trim}=t
    switch(n){
    case 1:
        // Celadon teapot and a matching cup.
        l("72 63Q103 49 99 72Q96 88 71 82",accent,8)
        p("34 65L7 50L15 71L36 87Z",accent)
        o(55,75,31,34,accent);o(50,73,23,29,"62c5a1")
        r(29,45,54,9,deep,4);d(55,40,7,trim)
        blossom(45,76,.56);r(34,105,42,7,deep,3)
        p("72 94H106L100 111H78Z",main);r(70,92,36,6,trim,3)
        break
    case 2:case 6:
        for(const a of [-45,-14,22,55])leaf(55,76,.96,a,n===2?(a<0?accent:deep):(a>0?main:shade))
        p("26 62H84Q102 90 76 111H34Q9 89 26 62Z",main)
        p("71 64H84Q102 90 76 111H56Q77 89 71 64Z",shade)
        r(17,58,77,11,shade,4)
        if(n===2){
            p("50 106Q27 103 28 80Q49 81 50 106 M55 106Q52 86 79 75Q78 99 55 106",trim)
            d(51,80,5,milk)
        }
        else p("24 78L41 91L54 78L69 91L88 78L85 89L69 101L54 90L41 101L25 90",light)
        break
    case 3:case 4:
        for(let i=0;i<3;i++){
            const x=5+i*12,h=39+i*9
            r(x,111-h,11,h,i===0?accent:i===1?shade:trim,2);r(x,116-h,11,4,milk)
        }
        d(72,81,30,n===3?"80b93b":accent)
        if(n===3)l("46 79Q69 78 71 52M73 105Q73 83 99 80",milk,6)
        else l("56 59Q91 62 95 93M50 72Q77 68 86 102M48 91Q78 86 81 55",deep,4)
        break
    case 5:case 7:
        r(21,101,65,11,deep,4)
        p("37 102H70L64 65H41Z",shade)
        if(n===5){
            r(9,24,89,61,deep,11);r(15,30,77,43,main,7)
            for(const x of [39,68])r(x,39,9,22,light,4)
            r(34,78,40,4,trim,2)
        }else{
            o(54,56,28,41,accent);o(54,47,19,23,white);d(54,47,13,deep)
            d(49,43,5,trim);r(13,75,83,10,trim,5)
        }
        break
    case 8:case 9:
        l("52 105V60 M20 42Q17 79 52 76Q88 83 86 43",shade,8)
        for(const x of [20,52,86]){
            const y=x===52?19:36
            r(x-8,y,16,27,main,4)
            if(n===9)at(x,y-7,.21,()=>seal(t,trim))
            else star(x,y,29,light)
        }
        r(22,99,62,12,deep,6)
    }
}
function trophy(t){
    const {n,deep,shade,main,accent,light,trim}=t
    if(n===1){
        l("25 107L25 16L74 16",deep,6);r(13,104,75,8,shade,4)
        lantern(t,67,51,1.12)
    }else if(n===2||n===6){
        if(n===2){
            // Slipped clay water jug.
            l("69 43Q98 31 94 58Q90 76 73 79",accent,9)
            p("31 15H69V40Q100 74 68 111H30Q-3 72 31 40Z",main)
            r(25,11,50,12,shade,5)
            p("15 61Q47 75 84 61L86 80Q49 94 13 80Z",accent)
            l("22 91Q49 100 76 91",trim,4)
        }else{
            // A fossil on a wooden stand.
            r(20,101,66,11,shade,5);r(47,80,13,22,shade)
            p("53 98C0 99 -1 19 54 19C88 19 109 55 95 92L72 75Q70 98 53 98",main)
            l("58 60Q59 48 48 54C36 61 48 82 66 66Q85 38 55 29",light,8)
        }
    }else if(n===3||n===8){
        if(n===3){
            l("30 36Q-5 28 20 57L48 62 M75 36Q110 28 85 57L56 62",main,6)
            p("24 22H82Q81 69 60 74V89L77 102H29L46 89V74Q24 69 24 22",trim)
            p("60 22H82Q81 69 60 74H52Q70 53 60 22",main)
            at(53,46,.31,()=>seal(t,shade))
        }else{
            for(let x=28;x<=80;x+=13)l(x+" 43V91",shade,3)
            l("20 26Q47 53 89 23 M16 20Q11 91 55 95Q93 89 90 20",main,9)
            l("55 86V108",main,12)
        }
        r(20,99,67,13,deep,5)
    }else if(n===4||n===5){
        if(n===4)p("10 66L9 12L37 29Q54 22 70 29L96 12V73Z",shade)
        d(53,68,42,shade);d(53,62,42,n===5?light:milk)
        l("53 32v5M53 92v4M23 65h4M80 65h4",main,5)
        l("40 54L53 65L71 47",deep,6);d(53,65,5,main)
        l("24 109l12 -9M80 109l-12 -9",deep,6)
    }else if(n===7){
        at(48,53,1,()=>{o(0,0,44,31,null,trim,4);o(0,0,28,43,null,light,4)},34)
        d(48,53,19,trim);d(86,75,10,accent);d(20,25,11,main)
        r(26,103,60,8,trim,4);r(48,85,11,22,trim,4)
    }else{
        at(52,58,.93,()=>seal(t,main))
        p("12 67H95L71 98H37Z",deep);r(9,67,88,10,shade,5);r(23,100,62,12,deep,5)
    }
}
function counter(t){
    const {n,deep,shade,main,accent,light,trim}=t
    for(const x of [25,251]){
        p(x+" 8h30l-5 31h-19Z",shade)
        r(x+4,33,22,6,trim,2)
    }
    if([2,4,6,9].includes(n)){
        r(15,6,274,18,shade,4)
        if(n===2)l("44 10l18 11 18 -11 18 11 18 -11 18 11 18 -11 18 11 18 -11 18 11 18 -11 18 11 18 -11",trim,5)
        if(n===4)r(48,9,208,8,main,4)
        if(n===9)for(const x of [45,232])p(x+" 10h27l-14 25Z",light)
        if(n===6)for(const x of [29,256])leaf(x,11,.48,140,main)
    }else{
        r(12,7,280,16,main,6);r(47,11,210,7,shade,3)
        if(n===5||n===7)r(61,11,182,6,light,3)
        if(n===1)for(const x of [66,239])blossom(x,16,.47)
        if(n===8)for(const x of [66,239])star(x,16,15,trim)
    }
    r(0,0,304,10,deep,5);r(2,0,300,5,trim,2)
}
function basket(t){
    const {n,deep,shade,main,light,trim,accent}=t
    p("3 21H227Q212 46 184 46H46Q18 46 3 21Z",shade)
    o(115,20,112,19,main)
    o(115,16,96,12,n===8?shade:deep)
    p("19 16Q115 7 211 16Q210 28 115 28Q19 28 19 16",light)
    p("6 24Q114 42 224 24Q215 35 115 36Q15 35 6 24",trim)
}
module.exports={picture,curio,trophy,counter,basket}
