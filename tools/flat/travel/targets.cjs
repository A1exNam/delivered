const {path:p,rect:r,oval:o,dot:d,line:l,at,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,blossom}=require("./motifs.cjs")

// Live signals and cords are drawn separately, at the pivots of these pieces.
function chime(t){
    const {n,main,accent,deep,shade,trim,light}=t
    l("42 18V10A6 6 0 0 1 54 10V18",shade,5)
    if(n===3||n===4){
        r(17,12,62,18,accent,7);r(40,12,16,22,light,4)
        d(48,58,33,trim)
        p("17 65Q52 95 78 54Q78 90 45 91Q26 89 17 65","e58639")
        l("29 54Q46 60 67 54 M48 59V78","9a482e",5);d(48,75,7,"9a482e")
        if(n===4)p("19 47L22 23L38 35 M58 34L75 23L77 46",trim)
        o(36,39,7,5,milk)
    }else if(n===2||n===6){
        p("6 34L48 7L90 34Z",shade)
        for(let i=0;i<5;i++){
            const h=65+(2-Math.abs(2-i))*12,x=i*15+18
            r(x-6,29,11,h-24,i%2?light:trim,5)
            r(x-6,42,11,7,main,2)
        }
        if(n===6){leaf(48,9,.58,119,main);leaf(48,9,.6,243,light)}
        r(4,28,88,9,accent,4)
    }else{
        d(48,82,12,n===8?main:trim)
        p("9 70Q20 64 18 43Q18 13 48 13Q78 13 78 43Q76 64 87 70V78H9Z",n===8?milk:main)
        p("9 70Q20 64 18 43Q18 20 38 15Q21 39 33 68Z",n===8?light:shade)
        r(8,65,80,13,n===8?main:trim,6)
        if(n===5||n===7){
            r(10,27,76,33,deep,13)
            for(const x of [37,59])r(x-4,34,8,17,light,4)
        }else l("32 45Q32 33 41 30",light,5)
        if(n===1){r(22,18,52,7,trim,2);r(16,54,64,5,trim,2)}
        if(n===9)p("26 24L9 8L19 43 M69 24L85 8L77 43",trim)
    }
}
function paper(t){
    const {n,main,shade,trim,light,accent}=t
    // A scroll, little pennants, a chip and a leaf target. No framing stroke.
    switch(n){
    case 1:
        r(14,7,84,93,"fff0c4")
        for(const y of [5,94]){
            r(2,y+2,108,10,trim,4);r(11,y,90,14,main,6)
        }
        blossom(32,32,.46);blossom(82,78,.53)
        at(56,58,.68,()=>seal(t,main));break
    case 2:
        p("7 12Q56 -5 105 12V76L56 110L7 76Z",shade)
        p("7 23Q56 8 105 23V62L56 92L7 62Z",main)
        at(56,48,.66,()=>seal(t,trim));break
    case 3:case 4:
        p("6 5H106V77L56 110L6 77Z",main)
        p("6 67L56 97L106 67V78L56 110L6 78Z",shade)
        r(3,3,106,12,n===3?accent:trim,5)
        if(n===3)l("27 42L56 61L85 42",milk,11)
        else {d(58,51,25,trim);d(68,42,21,main)}
        break
    case 5:
        r(10,5,92,102,shade,15);r(10,5,92,27,main,10)
        many(3,i=>d(28+i*14,18,4,i===2?accent:light))
        at(56,65,.61,()=>seal(t));break
    case 6:
        p("56 2Q146 54 56 110Q-34 54 56 2",main)
        p("56 2Q-34 54 56 110Z",shade)
        l("48 81L64 36M54 61L39 49M58 48L78 43",trim,6);break
    case 7:
        o(56,55,47,51,main);o(60,48,38,43,shade)
        p("24 40L93 29L67 84L52 55L24 40",trim)
        p("36 79L52 55L93 29L59 65Z",light);break
    case 8:
        p("6 1H106V80L56 109L6 80Z",milk)
        p("6 65L56 90L106 65V79L56 109L6 79Z",main)
        star(23,21,17,main);star(89,21,17,main)
        at(56,45,.76,()=>seal(t,main));break
    case 9:
        p("8 2H104V74L82 107L62 89L34 111L8 83Z",shade)
        p("8 2H104L56 27Z",main);at(56,59,.7,()=>seal(t))
    }
}
function pane(t){
    const {main,trim}=t
    p("5 6H59V128L49 140H15L5 128Z","71def5bc")
    p("5 61L59 7V32L5 86ZM5 97L59 43V51L5 105Z","f1fffcce")
    r(1,0,62,10,main,4)
    p("2 123H62L51 144H13Z",main)
    for(const x of [18,46])d(x,131,3,trim)
    glint(43,98,15)
    glint(16,24,17)
}
function shutter(t){
    const {n,main,shade,trim,light,accent}=t
    if(n===7){
        p("11 0H61L56 40Q86 75 58 110Q65 147 36 156Q3 144 15 105Q-14 66 13 40Z",shade)
        for(const y of [5,23,116,132])r(9,y,54,10,accent,5)
        d(36,74,35,main)
        return
    }
    p("6 3H66V131L36 155L6 131Z",shade)
    if(n===6){
        many(3,i=>p((10+i*18)+" 105l9 36 9 -36Z",milk))
        leaf(36,40,.64,28,main);leaf(36,40,.57,-39,light)
    }else if(n===8){
        for(const x of [17,36,55])r(x-4,9,8,112,light,4)
        star(36,114,32,main)
    }else if(n===9){
        p("6 2L38 44L66 2L47 50H22Z",main)
        d(36,114,12,trim);p("31 118L26 135H46L41 118",trim)
    }else{
        for(const y of [12,103])p("6 "+y+"l30 17 30 -17v15l-30 17 -30 -17Z",main)
    }
    for(const y of [2,41,95])r(0,y,72,12,trim,5)
    r(4,50,64,47,n===8?main:shade,6)
}
function flipper(t){
    const {n,main,shade,trim}=t
    if(n===8){
        p("3 10Q50 11 109 1L128 2Q145 3 143 26Q139 55 111 50L61 43L68 34L36 33L47 25L14 22Z",milk)
        l("29 17Q87 12 111 19 M74 27L105 22",main,5)
    }else{
        p("1 17L111 1Q145 -2 142 30Q139 57 112 49L52 37L74 28L36 29Z",main)
        p("1 17L111 3L92 14L44 14L55 18Z",trim)
    }
    d(116,25,22,n===8?main:shade);d(116,25,12,trim)
}
module.exports={chime,paper,pane,shutter,flipper}
