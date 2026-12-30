// Structures seen at street level. The load touches the top edge of each
// roof, rail or deck. Flexible sections have their own cells so decorations
// and hardware stay round when the support height changes.
const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,lantern,blossom}=require("./motifs.cjs")

function sides(fn){
    for(const dir of [1,-1])g("translate(72 0) scale("+dir+" 1)",fn)
}
function plume(t){
    const {deep,shade,trim,light,main}=t
    p("0 9C-12 -1 -43 13 -67 0Q-62 15 -47 20L-58 17Q-51 32 -34 31L-43 34Q-28 48 -12 39L2 25",shade)
    p("0 7Q-41 13 -67 0Q-61 16 -45 15L-56 16Q-47 27 -30 24L-40 29Q-22 38 -5 26",light)
    l("-7 17Q-25 23 -47 13",trim,4)
}
function roof(t){
    const {n,deep,shade,main,light,trim,accent}=t
    switch(n){
    case 1:
        p("0 12Q30 20 52 3H92Q117 20 144 12L135 36Q74 53 9 36Z","145457")
        p("2 10Q31 18 51 2H93Q114 18 142 10L126 28Q73 39 18 28Z",accent)
        sides(()=>{for(const x of [13,26,39])l(x+" 11l"+x*.36+" 16","43a597",3)
            lantern(t,48,50,.48)})
        l("3 13Q36 44 141 13",trim,4)
        r(48,0,48,7,trim,3);r(36,31,72,16,main,4)
        at(72,38,.22,()=>seal(t))
        break
    case 2:
        p("1 38L58 0H86L143 38V52H1Z",shade)
        for(let i=0;i<11;i++)at(12+i*12,32,1,()=>{
            p((-6+(5-i)*7)+" -30L8 4 5 22 -6 15 -9 6Z",i%2?trim:light)
        })
        l("19 25Q72 31 125 25",deep,6)
        for(const x of [32,72,112]){
            r(x-5,24,10,16,accent,5);d(x,26,4,milk)
        }
        r(50,0,44,10,deep,4)
        break
    case 3:
        p("4 47L53 5H91L140 47H117L70 20 29 47Z",shade)
        p("14 44L56 5H88L130 44V56H14Z",milk)
        l("6 46L55 7H89L138 46",accent,12)
        l("6 42L55 3H89L138 42","ff8063",5)
        at(72,32,.31,()=>seal(t,main))
        break
    case 4:
        p("7 38L16 2Q17 -2 23 3L45 18Q72 8 99 18L121 3Q127 -2 128 2L137 38Q132 61 113 51H31Q12 62 7 38",shade)
        sides(()=>p("37 22L50 10 54 29Z",light))
        r(21,27,102,24,main,10);r(45,0,54,24,main,11)
        r(52,0,40,9,trim,4)
        at(72,35,1,()=>{p("-22 0Q-6 -19 11 -3L23 -10V10L11 3Q-6 19 -22 0",trim);d(-10,-2,2,deep)})
        break
    case 5:
        p("2 23L24 0H120L142 23V39L125 54H19L2 39Z",deep)
        p("6 21L26 0H118L138 21H105L94 34H50L39 21Z",main)
        l("24 9H120",light,5);r(52,18,40,9,deep,4)
        sides(()=>{l("32 33h27",trim,6);l("24 44h19",light,4)})
        break
    case 6:
        p("69 3Q13 3 2 61Q19 40 33 49Q49 36 66 44Q93 32 107 52Q125 41 142 61Q131 0 69 3",shade)
        sides(()=>{p("0 0Q55 0 69 50Q47 27 26 34L14 25 12 35 0 39Z",main)
            l("4 6Q35 8 54 29",light,4);l("18 11l5 14",light,3)})
        p("72 0Q51 19 70 53Q94 29 72 0",light)
        break
    case 7:
        p("2 44Q30 -9 87 2Q130 8 142 44L118 54H26Z",accent)
        o(72,45,70,17,deep);o(72,44,57,9,shade)
        for(const [x,y,a] of [[37,26,-32],[79,13,9],[113,25,35]])at(x,y,1,()=>o(0,0,10,5,milk),a)
        many(5,i=>d(26+i*23,44,4,trim))
        break
    case 8:
        sides(()=>at(0,11,1,()=>plume({...t,light:white,shade:trim})))
        cloud(72,43,.62,white);o(72,8,33,6,null,main,4)
        l("23 45Q72 59 121 45",main,6)
        at(72,42,.22,()=>seal(t,shade))
        break
    case 9:
        p("7 57L0 6 24 24 31 12 48 32 64 1H80L96 32 113 12 120 24 144 6 137 57Z",deep)
        sides(()=>{p("29 34L51 40 70 8Q62 44 51 49L22 43Z",main);p("42 39L69 11 56 41Z",trim)})
        r(48,0,48,10,light,3);at(72,34,.5,()=>seal(t,trim))
    }
}
// The two halves of the footing vary independently of the platform top.
function foot(t){
    const {n,deep,main,shade,trim,light,accent}=t
    o(72,47,63,7,deep)
    if(n===8){
        cloud(49,45,.44,white);cloud(92,45,.43,milk);o(72,44,52,5,trim)
        l("20 43H124",main,5)
    }else if(n===9){
        p("7 48L20 26 28 31 44 3 72 16 101 7 113 31 129 22 139 48Z",deep)
        p("18 43L46 23 39 37 74 31 90 43 114 34 128 45 68 47Z",light)
        l("33 42L66 39 87 44 103 41",trim,3)
    }else if([2,6,7].includes(n)){
        sides(()=>{
            for(const a of [-20,23,56])leaf(31,46,.63,a,n===6?"1a8270":shade)
            if(n===7){l("49 39V19",trim,5);o(49,18,13,8,accent);d(45,15,3,milk)}
            else leaf(35,47,.56,43,n===6?main:light)
        })
        r(25,36,94,15,deep,6);r(32,33,80,10,main,5)
    }else{
        p("14 50L26 23H118L130 50Z",shade)
        r(8,41,128,11,deep,5);r(21,28,102,12,main,5)
        if(n===1){blossom(30,27,.71);blossom(111,38,.59)}
        if(n===3){for(const x of [28,112]){d(x,34,7,milk);d(x+4,28,7,milk)}}
        if(n===4){d(32,32,15,accent);l("17 32Q28 21 43 26M20 40Q26 26 33 46",deep,3)}
        if(n===5){r(42,32,60,5,light,2);r(10,38,10,8,trim,2);r(124,38,10,8,trim,2)}
    }
}
function column(t){
    const {n,deep,main,light,shade,trim,accent}=t
    switch(n){
    case 1:
        r(20,0,40,140,main,4);r(50,0,10,140,shade)
        for(const y of [12,118])r(16,y,48,10,trim,3)
        break
    case 2:
        p("12 0H68L58 24V112L68 140H12L22 112V24Z",shade)
        // Turned posts with tied collars. Keep the carved grain legible
        // on a narrow net support as well as a wider diving board.
        p("23 16Q35 55 25 117H39Q47 67 34 16Z",main)
        for(const y of [12,104]){
            r(18,y,44,19,accent,5)
            r(17,y+4,46,5,trim,2)
        }
        break
    case 3:
        r(22,0,36,140,"efa457",7);r(25,0,9,140,trim)
        for(const y of [19,120])r(15,y-6,50,12,shade,4)
        r(32,29,16,82,milk,8)
        for(const y of [35,105])for(const x of [32,48])o(x,y,9,7,milk)
        break
    case 4:
        r(19,0,42,140,"ffc575",8)
        many(9,i=>l("23 "+(13+i*14)+"l34 -6","d48650",5))
        r(13,0,54,18,main,5);r(13,122,54,18,main,5)
        break
    case 5:case 7:
        r(14,0,52,140,shade,8)
        r(30,0,20,140,n===5?light:trim,5)
        for(const y of [17,102]){r(8,y,64,18,main,6);r(10,y,34,6,light,3)}
        if(n===7)many(3,i=>o(40,48+21*i,19,6,accent))
        break
    case 6:
        p("8 140Q24 70 15 0H58Q48 88 71 140",shade)
        p("20 140Q29 68 24 0H47Q39 83 51 140","648741")
        l("50 0Q80 49 36 73Q12 84 23 140",deep,8)
        for(const [x,y,a] of [[48,63,47],[24,95,-34],[28,117,64]])leaf(x,y,.49,a,main)
        break
    case 8:
        r(16,0,48,140,milk);for(const x of [26,39,52])r(x,17,5,106,"eec787",3)
        for(const y of [0,122]){r(6,y,68,18,main,5);r(10,y+6,60,5,trim,3)}
        break
    case 9:
        p("3 140L19 49 11 0H69L62 60 77 140Z",deep)
        p("16 0H47L34 82 22 100 23 52Z",shade)
        l("44 3L36 42 46 69 32 95 36 137",light,5)
        l("46 65L56 51",trim,4)
    }
}
function lip(t){
    const {n,main,shade,trim,light,accent}=t
    r(1,0,142,25,shade,8)
    r(1,0,142,13,n===8?white:n===6?main:trim,6)
    if(n===3||n===4){
        for(const x of [18,114])r(x,1,12,23,accent,4)
    }else if(n===5||n===7)r(32,14,80,5,n===5?light:accent,2)
    else r(13,2,43,5,n===1?milk:light,2)
}
function booth(t){
    const {n,deep,shade,main,trim,light,accent,wall}=t
    if(n===3){
        // Open kennel, with a round door cut through the planks.
        r(4,0,108,140,"c14f34",6)
        for(let i=0;i<5;i++)r(7+i*21,1,18,134,"ea6840",3)
        p("20 140V85A38 38 0 0 1 96 85V140Z","ffe1ab")
        p("28 140V86A30 30 0 0 1 88 86V140Z",deep)
        o(55,126,27,8,shade);o(55,122,27,7,light)
        r(2,0,112,13,accent,4);r(0,136,116,8,shade,3)
        r(34,22,48,13,trim,6)
        return
    }
    r(9,0,98,141,n===8?"fff5d5":main,6)
    if(n===2){
        // Baked clay grain store.
        p("9 86Q52 95 107 86V139H9Z",shade)
        p("28 88V49A30 30 0 0 1 88 49V88Z",deep)
        // Ventilation openings in the clay, below the service hatch.
        for(const x of [24,51,78]){
            p(x+" 117v-9a7 7 0 0 1 14 0v9Z",deep)
            r(x-2,116,18,4,light,2)
        }
        r(29,70,21,24,accent,9);r(52,62,26,32,trim,8)
    }else if(n===6){
        p("9 0L107 0L95 140H16Z",shade)
        o(59,76,34,41,deep);at(58,72,.5,()=>seal(t,milk))
        leaf(29,143,.83,-26,main);leaf(80,144,.89,33,light)
    }else if(n===8){
        p("30 138V62A28 28 0 0 1 86 62V138Z",accent)
        cloud(56,134,.42,white)
        star(59,68,34,light)
        for(const x of [13,93])r(x,20,10,100,light,4)
    }else if(n===9){
        r(12,26,92,116,shade,9)
        p("23 118V70A35 35 0 0 1 93 70V118Z",deep)
        at(58,87,.66,()=>seal(t,light))
        r(13,117,90,13,main,5)
    }else{
        r(17,12,82,77,deep,14)
        at(58,50,.51,()=>seal(t,trim))
        if(n===1){lantern(t,17,35,.54);lantern(t,99,35,.54)}
        if(n===4){o(43,113,22,12,light);p("60 111L80 96V124Z",light);d(31,111,3,deep)}
        else for(const x of [26,44,62,80])r(x,101,10,18,x===80?accent:light,4)
    }
    r(4,134,108,10,n===8?main:shade,4)
}
function chest(t){
    const {n,deep,main,light,shade,trim,accent}=t
    if(n===4){
        // Taped cardboard with a fish stamp and punched-out handles.
        r(6,0,132,83,"ec975a",6)
        r(6,0,102,83,"ffb76a",4);r(57,0,22,25,"ffe0ad")
        for(const x of [18,94])r(x,13,19,7,deep,3)
        o(62,50,21,13,deep);p("76 50L93 36V65Z",deep)
        d(52,47,3,milk);l("65 42q-6 7 0 15","ffba6c",3)
        return
    }
    if(n===2||n===6){
        p("6 2H138L124 83H20Z",n===2?"ca6836":"b76835")
        r(2,0,140,16,trim,6)
        for(let i=0;i<4;i++)r(20,20+i*15,104,11,i%2?"f7b564":"d6833d",4)
        l("28 6l10 69M112 6l-9 69",shade,8)
        return
    }
    r(7,0,130,83,main,10)
    r(7,65,130,18,shade,7)
    if(n===5||n===7){
        r(36,14,72,48,deep,10)
        if(n===5)l("46 43L57 34L70 45L93 27",light,5)
        else for(const i of [0,1,2])r(49+17*i,39-i*7,9,15+i*7,trim,4)
        for(const x of [15,118])r(x,23,10,30,light,4)
    }else{
        r(3,0,138,16,shade,6)
        for(const x of [22,109])r(x,0,12,79,n===3?light:trim,4)
        r(50,22,44,13,shade,5);r(55,25,34,5,light,2)
    }
}
module.exports={roof,column,foot,booth,lip,chest,plume,sides}
