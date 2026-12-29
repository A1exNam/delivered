// Hanging obstacles. Leave the centre of each shutter free for the live signal.
const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

function chime(t){
    const {n,main,accent,deep,shade,trim,light}=t
    d(48,13,10,null,deep,6)
    if(n===3||n===4){
        r(17,11,62,20,accent,7);r(37,10,22,22,deep,4);r(41,14,14,12,trim,2)
        d(48,59,32,shade);d(48,56,30,trim)
        l("29 54Q46 60 67 54 M48 59V78",deep,6)
        d(48,75,7,deep)
        if(n===4){p("19 47L22 23L38 35 M58 34L75 23L77 46",trim);l("24 42L18 37 M70 42L77 37",shade,4)}
        d(36,39,5,milk)
    }else if(n===2||n===6){
        p("6 34L48 7L90 34Z",shade)
        for(let i=0;i<5;i++){
            const h=65+(2-Math.abs(2-i))*12,x=i*15+18
            r(x-5,28,12,h-24,deep,5);r(x-4,33,8,h-31,i%2?light:trim,4)
            r(x-4,42,8,7,main,2)
        }
        if(n===6){leaf(48,9,.58,119,main);leaf(48,9,.6,243,light)}
        r(4,28,88,9,accent,4)
    }else{
        d(48,81,12,deep);d(48,83,8,trim)
        p("10 70Q20 64 19 43Q19 13 48 13Q77 13 77 43Q76 64 86 70V78H10Z",deep)
        p("17 68Q24 62 24 42C24 10 72 10 72 42Q72 64 79 68Z",n===8?milk:main)
        l("33 34Q30 38 31 50",light,5)
        r(9,65,78,11,trim,5)
        at(48,44,.34,()=>seal(t,n===8?main:trim))
        if(n===1){r(22,18,52,7,trim,2);r(16,54,64,5,trim,2)}
        if(n===5||n===7){r(11,28,74,31,shade,12);r(16,32,64,21,deep,8);for(const x of [37,59])d(x,42,6,light)}
        if(n===9)p("26 24L9 8L19 43 M69 24L85 8L77 43",trim)
    }
}
function paper(t){
    const {n,main,accent,deep,shade,trim,light}=t
    if([1,5,8].includes(n)){
        r(10,4,92,98,shade,6);r(15,9,82,86,n===5?deep:milk,4)
        r(5,95,102,12,trim,5);r(21,101,70,6,main,3)
        if(n===1){
            blossom(24,22,.55);blossom(85,77,.53)
            l("15 82H96M15 88H96",main,3)
        }
        if(n===5)for(const y of [15,81])r(24,y,64,5,light,2)
        if(n===8)for(const x of [24,88])star(x,23,14,main)
    }else if(n===2||n===6){
        p("56 3Q142 46 56 111Q-30 46 56 3",deep)
        p("56 11Q130 48 56 103Q-18 48 56 11",main)
        p("56 16L90 50L56 97L22 50Z",shade)
        l("22 40L11 46L20 53 M90 40L101 46L92 53",trim,4)
    }else{
        p("7 1H105V78L56 110L7 78Z",deep)
        p("12 5H100V74L56 104L12 74Z",main)
        l("20 5V70L56 94L92 70V5",trim,4)
    }
    const ink=n===8?main:n===1?shade:trim
    at(56,51,.59,()=>seal(t,ink))
}
function pane(t){
    const {main,light,trim,deep,accent}=t
    const base="5 6H59V128L49 140H15L5 128Z"
    p(base,"4ddffd77",deep,6)
    p("7 60L57 10V37L7 87Z","ffffffad")
    l("9 102L55 55","e6ffff",5)
    p(base,null,"e6ffff",3)
    r(1,0,62,9,main,4)
    p("2 123H62L51 144H13Z",deep)
    p("9 126H55L47 135H17Z",main)
    for(const x of [18,46])d(x,130,3,trim)
    at(32,99,.29,()=>seal(t,white))
    glint(16,24,17)
}
function shutter(t){
    const {n,main,deep,shade,trim,light,accent}=t
    if(n===7){
        // A living airlock with a blinking signal at (36, 73).
        p("11 0H61L56 40Q86 75 58 110Q65 147 36 156Q3 144 15 105Q-14 66 13 40Z",shade)
        for(const y of [5,23,116,132])r(9,y,54,10,accent,5)
        d(36,74,35,main);d(36,74,30,trim);d(36,74,24,deep)
        return
    }
    p("5 3H67V131L36 155L5 131Z",deep)
    p("10 4H62V125L36 146L10 125Z",shade)
    if(n===6){
        many(3,i=>p((10+i*18)+" 106l9 36 9 -36Z",milk))
        leaf(36,40,.64,28,main);leaf(36,40,.57,-39,light)
    }else if(n===8){
        for(const x of [17,36,55])r(x-4,9,8,121,light,4)
        star(36,112,32,main)
    }else if(n===9){
        p("8 2L38 44L66 2L47 50H22Z",main)
        at(36,116,.55,()=>seal(t))
    }else{
        many(4,i=>p("11 "+(12+i*30)+"l25 13 25 -13v13l-25 13 -25 -13Z",i%2?accent:main))
    }
    for(const y of [2,45,91]){r(0,y,72,13,deep,5);r(3,y+1,66,6,trim,3)}
    d(36,73,25,deep);d(36,73,20,main)
}
function flipper(t){
    const {n,main,deep,shade,trim,light,accent}=t
    p("11 8L105 0Q143 -1 143 26Q143 53 107 51L14 34Q-9 24 11 8",deep)
    if(n===8){
        p("3 10L119 4L94 43L46 36L64 29L25 25L47 20L13 19Z",milk)
        l("48 14L110 10 M75 26L102 19",main,5)
    }else{
        p("4 16L113 2L105 45L51 36L39 26L76 30L23 22Z",main)
        p("1 17L111 3L92 14L44 14L55 18Z",trim)
    }
    d(116,25,21,shade);d(116,25,15,trim);d(116,25,9,deep)
}
module.exports={chime,paper,pane,shutter,flipper}
