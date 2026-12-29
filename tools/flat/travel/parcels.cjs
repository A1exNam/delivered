const {path:p,rect:r,oval:o,dot:d,line:l,at,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,lantern}=require("./motifs.cjs")
const {plume}=require("./stalls.cjs")
const {eye}=require("./giants.cjs")

// Each 110 × 21 layer is a separate physics body. The negative space on
// either side of the filling makes a tower readable even on the van.
function bundle(t){
    const {n,main,accent,deep,shade,trim,light}=t
    switch(n){
    case 1:
        r(4,8,102,12,"9a3e27",6);r(0,8,110,6,"e88e38",3)
        many(3,i=>at(24+i*31,0,1,()=>{
            p("-14 13Q-15 6 -4 3L0 0L6 3Q15 6 13 13Z",milk)
            l("-6 9L-2 4M2 5L6 9","edbb7b",2)
        }))
        r(0,12,110,6,"ffc857",3);r(12,12,9,8,"c36729",2);r(90,12,9,8,"c36729",2)
        r(44,12,22,8,main,2);r(50,14,10,3,trim,1)
        break
    case 2:
        p("0 1H110L99 20H11Z",shade);r(1,1,108,5,trim,2)
        many(7,j=>p((7+14*j)+" 13l7 -6 7 6 -7 6Z",j%2?trim:accent))
        break
    case 3: // meaty ends and a pressed paw stamp
        for(const y of [8,13])for(const x of [9,101])d(x,y,8,"a0532c")
        r(8,4,94,14,"a0532c",6)
        for(const y of [7,12])for(const x of [9,101])d(x,y,7,milk)
        r(7,4,97,11,milk,5)
        r(39,2,32,16,accent,5);at(55,10,.14,()=>seal(t,milk))
        break
    case 5:
        r(2,2,106,17,deep,4);r(4,2,102,12,main,2)
        l("9 10H28L36 5M101 10H82L74 5",light,3)
        r(40,5,30,11,deep,2);r(45,8,20,5,trim,2)
        many(7,i=>r(23+i*10,15,4,6,trim))
        break
    case 6:
        p("8 2L97 0L109 10L100 20H5L0 10Z","a8643b")
        r(7,2,95,14,"dc9050",5)
        for(const x of [12,87])r(x,1,9,19,deep,3)
        l("36 9H67M30 6L34 9L30 13M74 6L70 9L74 13",milk,4)
        break
    case 7:
        o(55,12,54,9,deep);o(55,9,55,7,main)
        p("24 9Q32 -8 86 5L91 9Z",trim);o(55,17,22,4,accent)
        for(const x of [13,29,81,97])d(x,11,2.7,milk)
        break
    case 8:
        many(3,i=>at(19+i*36,9,1,()=>{
            o(0,-4,12,4,null,trim,3);r(-16,1,32,10,"da7141",5)
            r(-14,-4,28,12,milk,6);l("-5 -1L-3 4M4 -2L7 3",main,3)
        }))
        r(0,15,110,5,deep,2);r(6,14,98,4,trim,2)
        break
    default:
        r(1,2,108,18,main,6);r(0,1,110,6,trim,3);r(36,1,38,19,milk,4)
        p("45 5Q62 17 64 6Q74 14 60 17Q48 17 45 5",main)
        l("65 9l4 -5","248052",3)
    }
}

// The intact ball or capsule can split open to reveal a local hatchling.
function shell(t){
    const {n,main,accent,deep,shade,trim,light}=t
    if(n===3){
        r(11,78,48,14,deep,6);r(17,81,36,6,accent,3)
        r(22,0,26,14,deep,6);r(26,3,18,5,trim,2)
        o(35,47,35,36,"8bac28")
        d(34,45,33,"c2e543")
        l("5 33Q26 39 40 14M34 79Q37 50 66 44",milk,5)
        at(33,46,.24,()=>seal(t,deep),-25);o(13,44,4,8,"effc99")
    }else if(n===5){
        r(4,4,62,86,deep,23);r(9,8,52,76,main,20)
        r(1,28,68,31,deep,12);l("21 44l4 -6 5 6M41 44l4 -6 5 6",light,4)
        l("25 18h20",trim,6);r(21,68,28,7,deep,3)
        many(3,i=>d(28+i*7,71,2,light))
    }else if(n===7){
        p("35 0C65 0 95 92 35 92C-25 92 5 0 35 0",main)
        o(35,50,27,34,accent);o(35,52,22,28,deep)
        eye(34,48,14,trim,0);d(30,48,9,deep);d(26,44,4,milk)
        l("13 72Q34 89 59 72",trim,4);o(27,11,7,4,light)
    }else{
        p("35 0C65 0 95 92 35 92C-25 92 5 0 35 0",n===6?"c9ed97":n===9?deep:milk)
        p("4 71Q35 79 66 71C55 101 15 96 4 71",light)
        if(n===6){
            for(const [x,y,a] of [[29,15,7],[49,34,11],[19,44,10],[35,64,7],[54,59,5]])d(x,y,a,main)
        }else if(n===9){
            l("35 3l-5 18 18 14 -9 14 12 23M65 43l-21 1M9 35l12 10 -12 13",light,5)
            at(25,63,.29,()=>seal(t,trim))
        }else{
            if(n===1){
                o(35,50,25,24,"256694");at(35,51,.42,()=>seal(t,white))
                for(const y of [22,73])l("13 "+y+"q22 9 44 0","256694",4)
            }else{
                d(35,47,24,deep);at(35,47,.42,()=>seal(t))
                l("19 12Q35 22 51 12",main,5)
            }
        }
        o(15,27,4,8,white)
    }
}
function buoy(t){
    const {n,main,accent,deep,shade,trim,light}=t
    if(n===7){
        // A little space octopus with curled arms instead of the duck bill.
        for(let i=0;i<4;i++){
            const x=17+i*23
            l(x+" 52q-19 41 4 32q8 -3 3 -9",i%2?main:shade,10)
            d(x+4,84,3,trim)
        }
        p("13 43Q13 4 52 5Q90 2 97 48Q103 72 56 70Q2 73 13 43",main)
        o(52,38,33,26,accent);eye(52,39,19,deep,2);d(55,40,9,trim);d(57,42,6,deep)
        d(20,33,4,light);d(76,54,4,light);d(84,46,3,light)
    }else if(n===5){
        r(11,30,82,56,deep,18);r(15,36,74,40,main,14)
        r(25,8,55,50,milk,15);r(31,13,44,33,deep,12)
        for(const x of [44,63])r(x,21,5,16,light,2)
        r(32,59,41,12,deep,5)
        for(const x of [39,51,63])d(x,65,4,light)
        for(const x of [0,83])r(x,47,20,28,accent,7)
        r(36,80,31,10,trim,4)
    }else if(n===6){
        p("98 52Q108 78 71 87Q31 98 0 43Q30 65 56 47L57 32Q57 3 81 4Q103 7 100 32Z",main)
        p("8 52L11 37L24 54L30 35L41 58L50 35L53 64Z",accent)
        o(83,38,20,13,light);d(93,34,3,deep);eye(78,22,6,deep,1)
        l("88 47Q102 46 100 43",deep,3)
        for(const x of [44,72]){r(x,67,13,23,shade,6);l((x+4)+" 87h9",trim,4)}
    }else{
        p("11 43Q29 55 48 36C51 -4 101 -7 95 34Q90 50 99 56C120 110 -2 98 0 50Q1 35 11 43",n===8?milk:main)
        eye(79,24,6,deep,2)
        o(42,65,29,17,n===8?trim:light)
        if(n===8)at(62,34,.81,()=>plume(t))
        if(n===9)at(37,60,.55,()=>seal(t,trim))
        if(n===2)at(41,63,.46,()=>seal(t))
        if(n===1){
            p("10 49L16 22Q40 52 48 42L24 62Z",accent)
            l("20 68Q48 81 63 58",trim,6);l("56 27Q68 48 88 34",milk,5)
        }
    }
}
function balloon(t,i){
    const {n,main,accent,deep,shade,trim,light}=t,c=[main,accent,trim][i]
    if(n===1){lantern(t,19,24,.66);return}
    p("13 48L19 40L25 48L19 55Z",deep)
    if(n===4){
        p("4 22L2 1L15 10H25L37 1L35 25Q42 45 19 47Q-2 44 4 22",c)
        for(const x of [12,26])l((x-3)+" 26q3 -6 6 0",deep,3)
        p("16 31h7l-4 5",deep);l("0 33h11 M28 33h11",milk,2)
    }else if(n===5){
        r(1,2,37,44,c,12);r(3,10,33,23,deep,9)
        for(const x of [12,25])r(x,15,4,12,light,2)
        r(13,36,13,5,deep,2)
    }else if(n===8){
        star(19,24,41,c);o(19,7,13,4,null,main,3);glint(14,22,12)
        l("19 39V46",trim,3)
    }else if(n===9){
        p("5 16L1 0L14 12H26L38 0L33 17Q45 40 19 47Q-6 39 5 16Z",c)
        p("6 18L15 25L11 30ZM24 25L32 18L28 30ZM10 34Q18 40 29 34Q19 47 10 34",deep)
    }else{
        p("19 51C19 42 0 39 0 21C0 -6 39 -6 39 21C39 39 19 42 19 51",c)
        if(n===6)for(const [x,y,a] of [[21,10,6],[9,26,6],[29,27,6],[18,39,4]])d(x,y,a,shade)
        else at(19,23,.32,()=>seal(t,milk))
        o(9,11,3,5,white)
    }
}
function pool(t,stage,fetch=false){
    const {main,trim,deep,n,accent}=t
    // Seams open as the inflatable unfolds in flight.
    const color=n===3&&!fetch?accent:main
    for(const [j,c] of [deep,color,trim].entries())r(0,43-j*16,96,19,c,9)
    o(48,12,48,12,trim);o(48,12,40,9,n===3?deep:"54ddd9")
    if(fetch){
        o(48,12,44,10,"47e1e9")
        for(const x of [22,68]){
            o(x,11,10,7,"d2e340");l((x-5)+" 6q-3 6 6 10",white,2)
        }
    }else if(n===3)for(let i=0;i<6;i++)at(12+14*i,11-3*(i%2),1,()=>{
        d(0,0,8,[main,"d6e546",accent][(i+1)%3]);l("-5 -4q6 4 11 2",milk,2)
    })
    else for(const x of [25,75]){p((x+4)+" 10l10 -6v12Z",accent);o(x,10,9,6,milk);d(x-4,9,2,deep)}
    many(4-stage,i=>l((8+i*26)+" 27l4 24",deep,3))
    l("11 35h11M74 35h9",milk,4)
}
module.exports={bundle,shell,buoy,balloon,pool}
