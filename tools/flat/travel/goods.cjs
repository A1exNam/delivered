const {rect:r,path:p,line:l,oval:o,dot:d,at,glint,milk,white}=require("../draw.cjs")
const {head}=require("./neighbors.cjs")
const {seal,lantern,leaf}=require("./motifs.cjs")

// Keep each detachable part in its own frame, including a single cup or lid.
function box(t){
    const {n,main,accent,deep,shade,trim,light}=t
    if(n===7){
        p("0 10Q19 3 33 4Q55 -4 77 4Q91 3 110 10Q55 30 0 10",light)
        r(36,16,38,5,deep,2)
        r(5,9,100,6,deep,3);r(34,9,42,5,trim,2)
    }else if(n===1||n===2){
        r(4,3,102,18,n===1?"df923e":"b44a24",5)
        r(0,0,110,7,n===1?"ffe290":"faca65",3)
        if(n===1){
            r(6,9,98,4,"ffc86c")
            r(16,6,7,15,"b36032");r(87,6,7,15,"b36032")
            r(47,6,16,12,main,3);r(51,9,8,6,trim,2)
        }else for(let j=0;j<7;j++)p((7+14*j)+" 14l7 -6 7 6 -7 6Z",j%2?trim:accent)
    }else{
        r(3,3,104,18,main,4);r(0,0,110,7,n===8?milk:deep,3)
        if(n===3){
            r(32,10,46,6,milk,3);for(const x of [32,78])for(const y of [10,16])d(x,y,4,milk)
        }else if(n===5){
            l("9 13H28L36 8M101 13H82L74 8",light,3)
            r(40,5,30,11,deep,2);r(45,8,20,5,trim,2)
        }else if(n===6){
            for(const x of [10,95])r(x,2,6,18,trim,2)
            l("32 13h46",deep,6)
        }else if(n===8){
            for(let j=0;j<5;j++)o(17+j*19,13,9,5,null,milk,3)
        }else{
            r(12,9,86,8,trim,4)
            // A single chilli on the sleeve of the extra hot box.
            r(38,1,36,19,milk,4)
            p("45 5Q62 17 64 6Q74 14 60 17Q48 17 45 5",main)
            l("65 9l4 -5","248052",3)
        }
    }
}
function cup(t){
    const {n,main,trim,accent,deep,light}=t
    if(n===1||n===7){
        l("15 17l5 -15",deep,4)
        r(3,12,24,36,milk,6);r(5,17,20,29,n===1?"f2a45b":accent,5)
        for(const [x,y] of [[10,40],[19,41],[15,34],[21,29],[9,27]])d(x,y,2.7,n===1?deep:trim)
        r(1,11,28,5,main,2)
    }else if(n===2){
        p("6 7H24L22 18Q38 44 15 48Q-8 44 8 18Z",main)
        r(4,5,22,6,trim,3);r(3,27,24,10,deep,5)
        p("15 27l6 5 -6 5 -6 -5",trim)
    }else if(n===8){
        p("1 7H29Q29 28 18 29V41L27 46H3L12 41V29Q1 28 1 7",main)
        o(15,9,14,6,trim);o(15,9,10,3,"ed845a");glint(8,18,9)
    }else{
        r(2,7,26,41,main,6);r(2,5,26,9,deep,4);r(5,2,20,5,trim,2)
        if(n===5){r(7,16,16,28,deep,4);p("17 17L9 32H15L12 42L22 26H16Z",light)}
        else{
            r(2,18,26,23,milk)
            at(15,29,.22,()=>seal(t,n===9?main:deep))
        }
    }
}
function tier(t,w,h,top){
    const {n,shade,main,light,trim,deep,accent}=t
    const cap=top?18:4
    r(2,cap,w-4,h-cap,main,6)
    r(2,h-10,w-4,6,trim,3)
    const frosting=[null,"fff5cc","ffdb79",milk,"ffbdde","b4fff6","f9e48e","e3d3ff",milk,"ffb43d"][n]
    if(n===1){
        p("0 "+cap+"q"+w/2+" 12 "+w+" 0l-7 11h-"+(w-14)+"Z",accent)
        r(10,cap+3,w-20,4,trim)
    }else if(n===5){
        for(let i=0;i<Math.floor(w/11);i++)r(i*11+3,cap,9,i%2?12:19,frosting)
        r(2,cap-2,w-4,6,frosting,3)
    }else{
        const m=Math.round(w/14)
        for(let j=0;j<m;j++)o((j+.5)*w/m,cap+5,w/(2*m),j%2?7:11,frosting)
        r(1,cap-2,w-2,10,frosting,5)
    }
    if(top){
        if(n===8)o(30,8,22,6,null,shade,5)
        else if(n===9)for(let j=0;j<3;j++)at(15+15*j,10+(j%2?0:3),.24,()=>seal(t,"ff6521"))
        else if(n===4||n===6)at(17,-1,.18,()=>head(t,0,"joy"))
        else at(30,13,.29,()=>seal(t,n===1?main:trim))
    }
}
function egg(t){
    const {main,trim,shade,light,deep,n}=t
    p("35 0C65 0 95 92 35 92C-25 92 5 0 35 0",n===6?"c9ed97":milk)
    p("4 71Q35 79 66 71C55 101 15 96 4 71",light)
    if(n===6){
        for(const [x,y,a] of [[29,15,7],[49,34,11],[19,44,10],[35,64,7],[54,59,5]])d(x,y,a,main)
    }else{
        d(35,47,24,deep);at(35,47,.42,()=>seal(t))
        if(n===5||n===7)r(23,11,24,7,main,3)
        else l("19 12Q35 22 51 12",main,5)
    }
    o(15,27,4,8,white)
}
function duck(t){
    const {main,trim,shade,light,deep,n}=t
    p("11 43Q29 55 48 36C51 -4 101 -7 95 34Q90 50 99 56C120 110 -2 98 0 50Q1 35 11 43",n===8?milk:main)
    if(n===5){
        r(51,9,47,34,deep,12);r(80,16,7,16,light,3)
    }else{
        d(79,24,10,white);d(81,24,6,deep);d(83,21,2.5,milk)
    }
    o(39,66,28,16,n===8?trim:light)
    for(const x of [17,26])l(x+" 61l7 6",shade,3)
    if(n===7){l("58 16L48 7",trim,4);d(48,6,6,trim)}
    if(n===9||n===6)for(let j=0;j<3;j++)p((14+j*11)+" 46l4 -14 10 11Z",trim)
    if(n===1)l("6 50Q32 61 46 41",trim,5)
}
function fridge(t,door){
    const {main,accent,deep,trim,light}=t
    r(0,0,76,128,door?main:deep,11)
    if(!door){
        for(const y of [19,57,94]){
            r(6,y-9,64,33,light,3)
            r(34,y,17,22,accent,4);r(12,y-4,16,26,trim,3)
        }
    }else{
        r(0,32,76,5,deep)
        r(7,7,62,18,deep,8)
        l("14 16h26",light,4)
        d(59,16,4,trim)
        if(t.n===4){
            // A fish-shaped handle for the freezer compartment.
            p("8 82Q17 61 39 78L51 67V96L39 85Q16 102 8 82Z",milk)
            d(18,81,3,deep)
        }else{
            r(9,53,43,52,milk,20)
            at(31,80,.4,()=>seal(t,deep))
        }
        r(11,114,52,5,light,2)
    }
}
function tank(t){
    const {main,light,trim,deep}=t
    r(1,0,108,80,deep,12);r(6,8,98,65,"91e7ee",5);r(6,19,98,53,"48bace",3)
    for(const x of [17,92]){leaf(x,68,.49,-18,main);leaf(x,68,.4,26,trim)}
    p("6 57Q45 73 104 56V71H6Z",trim)
    r(0,0,110,8,main,3);r(0,73,110,7,main,3)
    p("12 39L37 8H48L15 51Z",white+"99")
    for(const [x,y] of [[61,36],[68,27]])d(x,y,4,null,milk,2)
}
module.exports=(t,add)=>{
    const {main,trim,shade,light,accent,deep,n}=t
    const piece=(key,w,h,fn)=>add("cargo/"+key,w,h,fn,2.5)
    piece("pizza/bundle",110,21,()=>box(t))
    piece("coffee/cup",30,48,()=>cup(t))
    piece("coffee/tray",126,68,()=>{
        p("3 46H123L117 62Q115 68 108 68H18Q11 68 9 62Z",deep)
        r(0,46,126,9,main,4);r(10,58,106,5,trim,2)
    })
    for(const [name,w,h] of [["bottom",112,44],["middle",86,40],["top",60,46]])piece("cake/tier_"+name,w,h,()=>tier(t,w,h,name==="top"))
    piece("egg/whole",70,92,()=>egg(t))
    piece("egg/chick",64,64,()=>{
        at(0,0,.444,()=>head(t,1,"joy"))
        p("3 46L15 51L22 45L33 52L42 45L51 52L61 46Q56 64 32 64Q9 64 3 46",milk)
    })
    piece("duck/body",104,90,()=>duck(t))
    piece("duck/crown",31,20,()=>{
        if(n===8)o(15,10,13,6,null,main,4)
        else if(n===1)p("0 15L15 0L31 15H20V19H11V15Z",trim)
        else p("0 4L9 9L15 0L22 9L31 4L26 19H5Z",trim)
    })
    piece("fridge/body",76,128,()=>fridge(t,false))
    piece("fridge/door",76,128,()=>fridge(t,true))
    add("room/fish_tank",110,80,()=>tank(t),2.5)
    add("room/fish",42,28,()=>{
        p("25 14L41 2V26Z",main);o(16,14,16,12,trim)
        p("21 12L30 7L28 21Z",main);d(9,12,5,milk);d(8,12,3,deep)
    },3)
    piece("piano/lid",136,27,()=>{
        r(0,1,136,26,deep,6);r(0,1,136,10,main,5);l("21 17h94",trim,3)
    })
    piece("piano/body",136,72,()=>{
        r(3,0,130,54,main,6);r(12,4,112,22,deep,4)
        for(const x of [24,111])l((x-8)+" 15h15",trim,4)
        at(68,15,.24,()=>seal(t))
        r(0,45,136,10,shade,3)
    })
    piece("piano/leg",15,24,()=>{r(2,0,11,24,deep);r(0,18,15,6,trim,2)})
    piece("tv/body",124,72,()=>{
        r(0,2,124,70,main,15);r(3,0,116,65,light,12)
        r(7,6,89,54,deep,10)
        for(const y of [17,34])d(107,y,6,deep)
        r(102,44,9,13,main,3)
    })
    piece("tv/glass",124,72,()=>{
        if(n===5){
            for(const x of [34,64])r(x,18,8,18,light,4)
            l("44 43q10 10 20 0",trim,4)
        }else if(n===7){
            l("14 37H28L39 24L54 50L66 14L74 37H87",trim,5)
        }else at(51,33,.52,()=>seal(t))
        p("9 35L33 8H46L12 48Z",white+"55")
    })
    piece("sofa/body",152,76,()=>{
        r(18,0,116,61,shade,18);r(25,4,102,54,main,18)
        r(12,41,128,24,light,10)
        for(const x of [1,122])r(x,20,29,44,main,14)
        r(6,58,140,11,deep,4)
        for(const x of [17,118])r(x,68,15,8,trim,3)
    })
    piece("sofa/cushion",43,38,()=>{r(1,1,41,36,milk,11);at(21,19,.33,()=>seal(t,shade))})
    // The string, deflation state and popping are controlled by the simulation.
    for(let i=0;i<3;i++)piece("balloons/local"+i,39,55,()=>{
        const c=[main,accent,trim][i]
        if(n===1)at(19,24,.66,()=>lantern(t,0,0,1))
        else{
            p("19 53C19 42 0 39 0 21C0 -6 39 -6 39 21C39 39 19 42 19 53",c)
            at(19,23,.32,()=>seal(t,n===8?deep:milk));o(9,11,3,5,white)
        }
    })
    piece("balloons/weight",53,30,()=>{r(1,2,51,28,main,7);r(21,1,11,29,trim,2);r(0,6,53,6,deep,2)})
    piece("pool/valve",33,33,()=>{d(16,16,16,deep);at(16,16,.29,()=>seal(t))})
    for(const key of ["folded","stage_1","stage_2","stage_3","open"])piece("pool/"+key,96,62,()=>{
        for(const [j,c] of [deep,main,trim].entries())r(0,43-j*16,96,19,c,9)
        o(48,12,48,12,trim);o(48,12,40,8,"54ddd9")
    })
}
