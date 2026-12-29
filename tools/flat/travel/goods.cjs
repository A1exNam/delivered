const {rect:r,path:p,line:l,oval:o,dot:d,at,group,glint,milk,white}=require("../draw.cjs")
const {head}=require("./neighbors.cjs")
const {seal,leaf}=require("./motifs.cjs")
const parcels=require("./parcels.cjs")
const keepsakes=require("./keepsakes.cjs")
const instruments=require("./instruments.cjs")
const beds=require("./beds.cjs")
const seconds=require("./seconds.cjs")

function cup(t){
    const {n,main,trim,accent,deep,light}=t
    if(n===1){
        l("15 17l5 -15",deep,4)
        r(3,12,24,36,milk,6);r(5,17,20,29,"f2a45b",5)
        for(const [x,y] of [[10,40],[19,41],[15,34],[21,29],[9,27]])d(x,y,2.7,deep)
        r(1,11,28,5,main,2)
    }else if(n===7){
        // Eye flasks. The four bottles are removed individually by the tray.
        p("7 6H23V17Q37 41 22 47H8Q-7 41 7 17Z",main)
        r(4,3,22,9,trim,4);d(15,32,10,milk)
        d(13,31,6,deep);d(11,29,2.5,trim)
    }else if(n===3){
        r(2,15,26,33,main,5);r(2,24,26,15,milk,2)
        at(15,31,.14,()=>seal(t,deep))
        p("2 17Q1 10 8 10Q7 7 13 6L17 0Q32 8 28 17Z",milk)
        r(1,15,28,6,accent,2)
    }else if(n===4){
        p("2 11L7 3H21L28 11V46H2Z",milk)
        p("21 4L28 11V46H21Z",light)
        r(6,0,16,6,accent,3);r(2,21,26,19,accent)
        at(14,30,.19,()=>seal(t,milk))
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
function tank(t){
    const {n,main,accent,light,trim,deep}=t
    const lava=n===9,metal=n===5,sky=n===8
    const water=lava?"fc7338":metal?"146589":sky?"80c6f0":"48bace"
    r(2,5,106,69,lava?trim:"91e7ee",5)
    p("2 17Q21 12 55 18T108 17V74H2Z",water)
    for(const x of [17,92]){
        if(metal){r(x-7,52,15,17,deep,4);r(x-4,38,7,23,light,3)}
        else {leaf(x,68,.49,-18,main);leaf(x,68,.4,26,trim)}
    }
    p("2 57Q45 73 108 56V74H2Z",lava?deep:trim)
    r(0,0,110,8,main,3);r(0,73,110,7,main,3)
    if(n===1)l("2 2Q55 13 108 2",trim,4)
    if(lava||n===6)for(const x of [12,25,79,90])p(x+" 6l6 10 5 -10Z",milk)
    if(sky)for(const x of [14,96])o(x,64,14,10,milk)
    if(metal)r(32,1,46,5,light,2)
    p("12 39L37 8H48L15 51Z",white+"88")
    for(const [x,y] of [[22,41],[30,27]])d(x,y,4,null,milk,2)
}
function fish(t){
    const {n,main,deep,trim,accent,light}=t
    if(n===5){
        p("28 14L41 3V24Z",accent);r(1,3,33,22,deep,9)
        r(4,8,8,8,light,3);r(18,9,13,9,main,3);d(25,13,3,trim)
    }else{
        const color=n===1||n===8?milk:n===9?deep:trim
        p("23 13Q41 -3 42 3L37 14L42 25Q37 30 23 14",main)
        o(16,14,16,12,color);p("13 14Q23 3 26 14L23 22Z",main)
        if(n===1){d(8,7,4,main);d(23,9,5,main)}
        if(n===6||n===9)p("11 6L23 0L27 8Z",accent)
        if(n===8)o(19,5,8,3,null,main,2)
        d(8,12,5,milk);d(8,12,3,deep)
    }
}
// The beak and both wings stay visible above the broken shell at 64px.
function hatchling(t){
    const colors={
        1:["fff7df","285675","da4136"], // red-crowned crane
        2:["20b6a1","006478","ffca47"], // sunbird
        8:["ffe381","fff9ea","e69532"], // celestial chick
        9:["ffb132","e9363e","ff6032"]  // phoenix
    }[t.n]
    if(colors){
        const [down,wing,crest]=colors
        if(t.n===8)o(32,6,16,4,null,"ffaf27",3)
        else if(t.n===9)p("23 23C8 16 22 9 16 3Q27 8 29 13Q29 5 38 0Q35 8 43 14L44 25Z",crest)
        else p("24 14Q13 11 15 3Q24 4 28 8Q28 0 42 2Q42 11 34 14Z",crest)
        o(32,40,20,19,down)
        for(const side of [-1,1])group("translate(32 0) scale("+side+" 1) translate(-32 0)",()=>{
            p("3 28Q6 35 17 35Q25 37 19 51Q7 49 6 41L10 42Q2 38 3 28Z",wing)
        })
        d(32,29,19,down)
        if(t.n===1)p("17 18Q31 3 47 18Q31 14 17 18Z",crest)
        if(t.n===2)p("22 41Q31 34 42 41L32 54Z",crest)
        for(const x of [23,41]){
            o(x,27,3.8,4.7,"251d39")
            d(x+1,25,1.3,white)
        }
        p("24 34Q32 26 40 34L32 41Z",t.n===9?"9e2b30":"ed6625")
        p("24 34Q32 26 40 34Z","ffac21")
    }else{
        // Only non-human animal, robot and alien capsules use a portrait.
        at(0,0,.444,()=>head(t,1,"joy"))
    }
    p("3 46L15 51L22 45L33 52L42 45L51 52L61 46Q56 64 32 64Q9 64 3 46",milk)
}
module.exports=(t,add)=>{
    const {main,trim,accent,deep,n}=t
    const piece=(key,w,h,fn)=>add("cargo/"+key,w,h,fn,2.5)
    piece("pizza/bundle",110,21,()=>parcels.bundle(t))
    piece("coffee/cup",30,48,()=>cup(t))
    piece("coffee/tray",126,68,()=>{
        p("3 46H123L117 62Q115 68 108 68H18Q11 68 9 62Z",deep)
        r(0,46,126,9,main,4);r(10,58,106,5,trim,2)
    })
    for(const [name,w,h] of [["bottom",112,44],["middle",86,40],["top",60,46]])piece("cake/tier_"+name,w,h,()=>tier(t,w,h,name==="top"))
    piece("egg/whole",70,92,()=>parcels.shell(t))
    piece("egg/chick",64,64,()=>hatchling(t))
    piece("duck/body",104,90,()=>parcels.buoy(t))
    piece("duck/crown",31,20,()=>{
        if(n===8)o(15,10,13,6,null,main,4)
        else if(n===7||n===5){
            r(10,4,10,15,deep,4);d(15,7,7,trim);d(14,5,3,milk)
        }else if(n===6){
            p("2 19L6 3L12 12L19 0L22 11L30 5L28 19Z",accent)
        }else if(n===1)p("0 15L15 0L31 15H20V19H11V15Z",trim)
        else p("0 4L9 9L15 0L22 9L31 4L26 19H5Z",trim)
    })
    piece("fridge/body",76,128,()=>keepsakes.cabinet(t))
    piece("fridge/door",76,128,()=>keepsakes.door(t))
    add("room/fish_tank",110,80,()=>tank(t),2.5)
    add("room/fish",42,28,()=>fish(t),3)
    piece("piano/lid",136,27,()=>instruments.lid(t))
    piece("piano/body",136,72,()=>instruments.body(t))
    piece("piano/keys",120,18,()=>instruments.keys(t))
    piece("piano/leg",15,24,()=>{r(2,0,11,24,deep);r(0,18,15,6,trim,2)})
    piece("tv/body",124,72,()=>keepsakes.theatre(t))
    piece("tv/glass",124,72,()=>keepsakes.screen(t))
    piece("sofa/body",152,76,()=>beds.bed(t))
    piece("sofa/cushion",43,38,()=>beds.cushion(t))
    piece("sofa/companion",43,38,()=>beds.cushion(t,1))
    seconds(t,piece)
    // The string, deflation state and popping are controlled by the simulation.
    for(let i=0;i<3;i++)piece("balloons/local"+i,39,55,()=>parcels.balloon(t,i))
    piece("balloons/weight",53,30,()=>{r(1,2,51,28,main,7);r(21,1,11,29,trim,2);r(0,6,53,6,deep,2)})
    piece("pool/valve",33,33,()=>{d(16,16,16,deep);at(16,16,.29,()=>seal(t))})
    for(const [stage,key] of ["folded","stage_1","stage_2","stage_3","open"].entries()){
        piece("pool/"+key,96,62,()=>parcels.pool(t,stage))
        piece("pool/fetch_"+key,96,62,()=>{
            if(n===3)parcels.pool(t,stage,true)
        })
    }
}
