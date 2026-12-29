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
                p("0 -9L-17 -41L0 -66L17 -41Z",c,deep,3)
                p("-8 -41L0 -55L8 -41L0 -24Z",trim);break
            case 3:
                l("0 -9Q18 -29 0 -49",deep,6)
                d(0,-49,19,"d2e246",deep,3);l("-15 -57q17 7 28 1",milk,4);break
            case 4:
                p("0 -7L-11 -48L11 -48Z",accent)
                at(0,-48,.47,()=>seal(t,i%2?light:trim),90);break
            case 5:
                p("-10 -4L-8 -47L7 -64H34L12 -37L7 -8Z",light,deep,4)
                d(5,-44,7,deep);break
            case 6:
                p("0 -8Q-32 -60 22 -61Q7 -49 16 -31L7 -33L9 -21Z",main,deep,3)
                l("0 -19L4 -48",light,4);break
            case 7:
                l("0 -4Q-32 -27 13 -48",accent,12)
                d(14,-46,17,deep);d(14,-46,13,trim);d(16,-43,9,deep);d(12,-48,4,milk);break
            case 8:
                l("0 -9V-45",main,6);star(0,-45,50,trim);star(0,-45,28,main);break
            case 9:
                p("0 -6Q-37 -36 2 -62Q-4 -46 13 -47L20 -61Q32 -24 0 -6",main,deep,3)
                p("0 -12Q-15 -41 4 -46Q17 -32 0 -12",trim)
            }
        }else switch(n){
        case 1:case 6:
            p(n===1?"0 -6Q-47 -40 3 -65Q45 -33 0 -6":"-6 -6Q-42 -53 15 -66L9 -49L21 -53Q22 -23 -6 -6",n===1?"fc8879":main,deep,3)
            l("-4 -17Q-14 -36 2 -52",n===1?milk:light,4);break
        case 2:
            p("-6 -6L-14 -49L-5 -68L12 -49L8 -8Z",light,deep,3)
            p("-7 -48L-5 -59L5 -47L0 -29Z",accent);break
        case 3: case 4:
            if(n===3){
                r(-9,-54,18,48,milk,8)
                for(const u of [-8,8])d(u,-54,11,milk)
                l("-4 -20V-38",trim,4)
            }else{
                p("0 -5Q-39 -30 0 -58Q34 -36 0 -5",accent,deep,3)
                p("0 -48L-16 -65L16 -65Z",light)
                d(1,-22,4,deep);l("-9 -31Q-1 -37 8 -31",milk,3)
            }
            break
        case 5:case 7:
            p("-9 -6Q-9 -49 23 -65L43 -48Q16 -44 9 -10Z",c,deep,3)
            l("9 -30L21 -51L30 -52",tip,5);break
        case 8:
            p("0 -5Q-22 -35 19 -68Q12 -51 24 -36L10 -39L17 -28L8 -30L11 -19Z",white,main,3)
            l("0 -14Q1 -32 10 -50",light,4);break
        case 9:
            p("0 1Q-32 -54 31 -62Q-6 -40 27 -14Z",main,deep,4)
            p("-2 -24Q-7 -50 18 -55Q1 -42 6 -29Z",trim)
        }
    },360*i/count))
    d(72,72,small?16:21,deep);d(72,72,small?10:15,trim);d(69,68,5,white)
}
function drum(t){
    const {n,deep,shade,main,trim,light,accent}=t
    const drumShape=n===2?"14 12H130Q128 61 98 72L113 110H31L46 72Q13 59 14 12":
        n===3||n===4?"21 9H123L141 85H3Z":"14 9H130Q154 51 115 96H29Q-10 56 14 9"
    p(drumShape,shade,deep,5)
    p("23 12H121L114 61Q72 74 30 61Z",main)
    if([3,4,7,8].includes(n)){
        sides(()=>{d(38,42,6,light);d(38,59,3,trim)})
        at(72,47,.48,()=>seal(t,n===8?milk:trim))
        if(n===8)sides(()=>at(0,53,1,()=>plume(t)))
    }else{
        many(5,i=>at(20+i*26,18,1,()=>{
            p("0 0L13 43L26 0Z",i%2?accent:deep)
            p("5 0L13 25L21 0Z",i%2?light:trim)
        }))
    }
    const base=n===2?98:84
    r(19,base-8,106,14,deep,6);r(24,base-5,96,5,trim,2)
    if(n===2)r(30,104,84,8,accent,4)
    if(n===3||n===4)r(1,82,142,12,deep,5)
    r(6,5,132,18,deep,8);r(6,0,132,16,n===5?light:milk,8)
    many(8,i=>d(19+15*i,13,3,shade))
}
function keys(t){
    const {n,deep,main,shade,trim,light,accent}=t
    r(2,7,140,43,deep,7);r(5,11,134,32,shade,6)
    if(n===1||n===2||n===6||n===9){
        many(8,i=>at(8+i*16,0,1,()=>{
            const length=65-i*4
            r(0,5,14,length,deep,6)
            r(1,0,12,length,i%2?main:trim,5)
            r(3,3,8,4,light,2);d(7,length-9,3,shade)
        }))
    }else{
        many(8,i=>r(9+i*16,0,14,36,n===5||n===7?light:milk,3))
        for(const i of [1,2,4,5,6])r(4+i*16,0,9,21,deep,3)
        p("6 43L138 43L127 61H17Z",main)
        r(41,49,62,7,accent,3)
        if(n===8)sides(()=>at(0,27,.88,()=>plume(t)))
    }
}
function basin(t){
    const {n,main,shade,light,trim,deep,accent}=t
    const fluid=liquid(t)
    if(n===8){cloud(72,49,.67,accent);cloud(72,43,.67,white)}
    else{
        p("3 16H141L119 51H25Z",deep)
        p("11 19H133L117 40H27Z",main)
        r(18,44,108,10,deep,5)
    }
    o(72,18,70,16,shade);o(72,15,68,13,fluid)
    l("23 16Q37 22 74 20 M97 19L110 17",milk,4)
    if([1,2,6].includes(n)){
        for(const x of [22,109]){leaf(x,30,.43,-46,"138677");leaf(x,30,.46,22,"71b848")}
        if(n===1)blossom(24,20,.62)
    }else if(n===9){
        sides(()=>p("31 49L52 22L57 34L70 19L57 44Z",shade))
    }else many(5,i=>d(36+i*18,35,3,i%2?trim:deep))
}
function liquid(t){
    return ["","20b9c9","10a699","3fcbf0","45e1db","63f4e4","45c4ce","fd649e","69ceff","ff7135"][t.n]
}
function pearl(t){
    const fluid=liquid(t)
    d(64,64,61,fluid+"59",t.deep,4);d(64,64,59,null,white,4)
    p("12 84Q66 130 116 84Q67 155 12 84",fluid)
    l("19 52Q26 26 48 21",white,9);d(64,16,4,white)
    glint(99,80,22);glint(89,96,10)
    g("translate(62 63) scale(.6)",()=>seal(t,white),.6)
}
// Goods behind a market stall's awning or on the back of a service truck.
function stock(t){
    const {n,main,accent,deep,shade,trim,light}=t
    for(const i of [0,2,1])at(28+i*44,i===1?0:8,1,()=>{
        switch(n){
        case 1:
            p("-20 34Q-26 20 -2 6Q21 15 20 34Z",milk,shade,3)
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
            r(-9,6,18,14,trim,3);r(-16,12,32,33,deep,5);r(-10,18,20,19,light,3);break
        case 7:
            d(0,27,19,i===1?accent:light);d(0,23,11,white);d(-1,23,6,deep);break
        case 8:star(0,26,44,trim);break
        case 9:at(0,26,.42,()=>seal(t,i===1?trim:light))
        }
    })
    r(4,43,136,18,deep,6);r(4,43,136,9,main,4)
    for(const x of [18,124])d(x,52,4,trim)
}
module.exports={rotor,drum,keys,basin,pearl,stock}
