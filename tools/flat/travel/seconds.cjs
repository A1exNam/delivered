const {path:p,rect:r,oval:o,dot:d,line:l,at,star,white,milk}=require("../draw.cjs")
const {seal,blossom}=require("./motifs.cjs")
const {head}=require("./neighbors.cjs")

// Only repeated deliveries in the same chapter need extra parts.
// Keep their cuts common across sheets and the other cells transparent.
module.exports=(t,add)=>{
    const {n,main,deep,shade,trim,light,accent}=t
    add("coffee/special",30,48,()=>{
        if(n===1){
            o(15,27,14,20,shade);r(3,34,24,12,main,4)
            r(6,5,18,8,accent);r(2,2,26,6,trim,3);r(4,43,22,5,trim,2)
            blossom(16,26,.67)
        }else if(n===3){
            r(1,12,28,36,accent,7);r(1,14,28,7,trim,4)
            r(11,26,8,15,milk)
            for(const x of [11,19])for(const y of [26,40])d(x,y,4,milk)
            for(const x of [6,14,23])d(x,x===14?6:9,6,x===14?deep:"b96327")
        }else if(n===7){
            p("1 8H29L25 44H5Z",deep);p("4 15H26L23 40H7Z",shade)
            r(0,5,30,7,trim,3);r(5,41,20,7,accent,3)
            star(15,26,20,trim)
        }
    })
    add("coffee/cosmic",30,48,()=>{
        if(n!==7)return
        l("8 14L16 2h10",trim,4)
        p("1 13H29L25 48H5Z",accent)
        o(15,15,14,6,deep);o(15,12,9,7,light)
        for(const y of [26,34])l("6 "+y+"q9 8 18 0",trim,3)
    })
    add("piano/paws",136,27,()=>{
        if(n!==3)return
        r(1,2,134,25,deep,7);r(4,4,128,14,accent,6)
        for(const x of [22,68,115])at(x,12,.19,()=>seal(t,milk))
    })
    add("fridge/milk",76,128,()=>{
        if(n!==4)return
        r(0,0,76,128,accent,9);r(4,8,68,104,milk,7)
        r(6,13,64,23,light,6);r(6,112,64,9,deep,4)
        for(const x of [17,36,55])d(x,24,7,main)
        p("12 60L23 49H39L50 60V102H12Z",main)
        r(19,46,24,8,deep,3);r(14,70,34,25,light,3)
        at(31,83,.26,()=>seal(t,milk))
    })
    add("fridge/pantry",76,128,()=>{
        if(n!==4)return
        r(0,0,76,128,deep,13);r(5,4,66,117,shade,8)
        r(9,9,58,79,deep,6);r(9,92,58,25,main,6)
        for(let i=0;i<2;i++){
            const y=15+i*36
            for(const x of [13,34]){
                r(x,y,18,30,x===13?accent:light,4);r(x,y,18,5,trim,2)
                at(x+9,y+18,.15,()=>seal(t,white))
            }
            r(8,y+30,48,4,trim)
        }
        r(24,100,28,6,light,3)
    })
    add("tv/kitten",124,72,()=>{
        if(n!==4)return
        at(32,14,.39,()=>head(t,1,"joy"))
        star(29,34,15,trim);star(92,46,12,accent)
    })
    add("tank/nano",42,28,()=>{
        if(n!==5)return
        for(const x of [10,33])l(x+" 13l-6 10",accent,5)
        o(21,12,19,10,trim);r(7,4,28,16,deep,8)
        d(15,11,4,light);d(27,11,4,light)
    })
}
