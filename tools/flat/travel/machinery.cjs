const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,lantern,blossom}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

// Fan blades and small garden spinners pivot about the same registration point.
function rotor(t,small=false){
    const {n,main,accent,deep,shade,trim,light}=t
    const count=small?4:[0,5,7,5,5,6,5,3,6,4][n]
    many(count,i=>at(72,72,1,()=>{
        const c=i%2?main:accent,tip=i%2?trim:light
        if(small){
            // Impact spinners leave a very different outline at rest from
            // the large fan blades. The swept area stays inside radius 70.
            switch(n){
            case 1:
                l("0 -9V-42",deep,6)
                at(0,-46,.66,()=>lantern(t,0,0,1),90);break
            case 2:
                // Swept leaves beside the woven chair or painted drum.
                p("-3 -7Q-29 -45 15 -66Q11 -52 20 -38L11 -31L20 -32Q15 -16 -3 -7",c)
                l("0 -14Q-1 -31 8 -47",trim,5);break
            case 3:
                l("0 -9Q18 -29 0 -49",deep,6)
                d(0,-49,19,"d2e246");l("-15 -57q17 7 28 1",milk,4);break
            case 4:
                p("0 -7L-11 -48L11 -48Z",accent)
                at(0,-48,.47,()=>seal(t,i%2?light:trim),90);break
            case 5:
                p("-10 -4L-8 -47L7 -64H34L12 -37L7 -8Z",light)
                d(5,-44,7,deep);break
            case 6:
                // Three-toed tracks at the tips of the little wooden vanes.
                l("0 -7V-38",shade,8)
                at(0,-38,.53,()=>seal(t,accent));break
            case 7:
                l("0 -4Q-32 -27 13 -48",accent,12)
                d(14,-46,17,deep);d(14,-46,13,trim);d(16,-43,9,deep);d(12,-48,4,milk);break
            case 8:
                l("0 -9V-45",shade,6);star(0,-45,50,main);break
            case 9:
                // A ring of little ghosts, distinct from the furnace fan.
                p("0 -8C8 -24 -20 -17 -20 -44C-20 -71 18 -75 20 -47Q21 -26 0 -8","c3abfa")
                p("0 -8Q13 -21 -7 -36Q-25 -53 -4 -64C-32 -58 -20 -29 -10 -26Q1 -22 0 -8",milk)
                for(const x of [-7,6])r(x-3,-51,6,13,deep,3)
            }
        }else switch(n){
        case 1:case 6:
            p(n===1?"0 -6Q-47 -40 3 -65Q45 -33 0 -6":"-6 -6Q-42 -53 15 -66L9 -49L21 -53Q22 -23 -6 -6",n===1?"fc8879":main)
            l("-4 -17Q-14 -36 2 -52",n===1?milk:light,4);break
        case 2:
            p("-6 -6L-14 -49L-5 -68L12 -49L8 -8Z",light)
            p("-7 -48L-5 -59L5 -47L0 -29Z",accent);break
        case 3: case 4:
            if(n===3){
                r(-9,-54,18,48,milk,8)
                for(const u of [-8,8])d(u,-54,11,milk)
                l("-4 -20V-38",trim,4)
            }else{
                // A feather teaser. A fish here would repeat the wind-up order.
                p("-6 -8Q-32 -44 17 -66Q21 -48 14 -37L4 -32L12 -32Q11 -20 -6 -8",accent)
                p("-6 -8Q-5 -43 17 -66Q-19 -48 -17 -27L-10 -25L-15 -20Z",light)
                l("-4 -10L4 -40",milk,3)
            }
            break
        case 5:case 7:
            p("-9 -6Q-9 -49 23 -65L43 -48Q16 -44 9 -10Z",c)
            l("9 -30L21 -51L30 -52",tip,5);break
        case 8:
            p("0 -5Q-22 -35 19 -68Q12 -51 24 -36L10 -39L17 -28L8 -30L11 -19Z",white)
            l("0 -14Q1 -32 10 -50",light,4);break
        case 9:
            p("0 1Q-32 -54 31 -62Q-6 -40 27 -14Z",main)
            p("-2 -24Q-7 -50 18 -55Q1 -42 6 -29Z",trim)
        }
    },360*i/count))
    d(72,72,small?15:19,trim);d(72,72,small?5:7,shade);d(69,69,2,white)
}
const {drum,keys}=require("./band.cjs")
function basin(t){
    const {n,main,shade,trim,accent}=t
    const fluid=liquid(t)
    if(n===8){
        cloud(72,50,.67,accent);cloud(72,43,.67,white)
    }else if(n===2||n===6){
        p("0 33Q26 10 57 21L101 12L138 23L130 47L102 52L24 48Z",shade)
        o(71,38,53,15,n===6?"177f73":"ca6735")
    }else{
        p("2 16H142Q130 56 72 54Q13 55 2 16Z",main)
        p("10 33Q60 51 129 38Q71 74 10 33",shade)
    }
    o(72,15,70,14,fluid)
    l("25 14Q41 20 68 18 M95 18L108 16",milk,4)
    if([1,2,6].includes(n)){
        for(const x of [22,109]){leaf(x,30,.43,-46,"138677");leaf(x,30,.46,22,"71b848")}
        if(n===1)blossom(24,20,.62)
    }else if(n===9){
        sides(()=>p("31 49L52 22L57 34L70 19L57 44Z",shade))
    }else if(n!==8)r(48,35,48,5,trim,2)
}
function liquid(t){
    return ["","20b9c9","10a699","3fcbf0","45e1db","63f4e4","45c4ce","fd649e","69ceff","ff7135"][t.n]
}
function pearl(t){
    const fluid=liquid(t)
    d(64,64,63,fluid+"94")
    p("3 53A62 62 0 0 1 124 48Q94 11 51 24Q22 32 3 53","ffffff8c")
    p("12 84Q66 130 116 84Q67 155 12 84",fluid)
    l("19 52Q26 26 48 21",white,9);d(64,16,4,white)
    glint(99,80,22);glint(89,96,10)
    g("translate(62 63) scale(.5)",()=>seal(t,white),.6)
}
// Goods behind a market stall's awning or on the back of a service truck.
function stock(t){
    const {n,main,accent,deep,shade,trim,light}=t
    for(const i of [0,2,1])at(28+i*44,i===1?0:8,1,()=>{
        switch(n){
        case 1:
            p("-20 34Q-26 20 -2 6Q21 15 20 34Z",milk)
            p("-24 28L24 28L14 44H-14Z",accent)
            l("-21 30H21",trim,4);break
        case 2:case 6:
            leaf(0,18,.31,65,light);o(0,28,19,17,i===1?accent:trim)
            o(-4,22,6,4,milk);break
        case 3:
            at(0,26,1,()=>{r(-7,-12,14,27,milk);for(const x of [-6,6])for(const y of [-12,13])d(x,y,7,milk)},34);break
        case 4:
            o(-2,26,17,13,accent);p("7 27L22 15V37Z",light);d(-10,22,3,deep);break
        case 5:
            r(-17,16,34,28,deep,5);r(-11,21,22,17,light,3)
            for(const x of [-11,0,11])l(x+" 17V9",trim,4)
            break
        case 7:
            d(0,27,19,i===1?accent:light);d(0,23,11,white);d(-1,23,6,deep);break
        case 8:star(0,26,44,trim);break
        case 9:at(0,26,.42,()=>seal(t,i===1?trim:light))
        }
    })
    r(4,43,136,18,main,6);r(10,55,124,7,shade,3)
    for(const x of [18,124])d(x,52,4,trim)
}
module.exports={rotor,drum,keys,basin,pearl,stock}
