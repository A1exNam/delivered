const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,star,milk,white}=require("../draw.cjs")
const {seal}=require("./motifs.cjs")
const {plume}=require("./stalls.cjs")
// The lid can come off on impact. The tops of the keys sit at y=26
// inside the 136 × 72 instrument frame in the renderer.
function lid(t){
    const {n,main,accent,deep,shade,trim,light}=t
    if(n===1){
        p("0 1Q30 11 68 2Q110 11 136 1L128 21L8 21Z",accent)
        l("5 9Q32 17 68 11Q109 19 131 9",trim,4)
        r(9,19,118,8,shade,3)
    }else if(n===3){
        r(13,5,109,17,milk,6)
        for(const x of [11,125])for(const y of [8,19])d(x,y,8,milk)
        at(68,13,.22,()=>seal(t,accent))
    }else if(n===6){
        p("5 8Q66 -6 131 8L119 18H16Z",shade)
        many(8,i=>p((10+i*15)+" 11l9 15 7 -16Z",milk))
    }else if(n===8){
        at(68,1,.97,()=>plume(t));at(68,1,.97,()=>g("scale(-1 1)",()=>plume(t)))
        star(68,12,25,main)
    }else{
        r(0,1,136,26,deep,6);r(0,1,136,10,main,5)
        if(n===7){o(68,13,48,13,main);o(68,10,32,8,trim)}
        else many(8,i=>r(12+i*15,13,9,8,i%2?light:trim,3))
    }
}
function body(t){
    const {n,main,deep,shade,trim,light,accent}=t
    if(n===2){
        for(let i=0;i<5;i++){
            const size=13-i
            o(18+i*25,48,size,size+5,shade);o(17+i*25,48,size-3,size+1,main)
            l((10+i*25)+" 51h13",trim,3)
        }
        r(5,2,126,37,deep,5);r(7,8,122,6,accent,3)
    }else if(n===8){
        p("2 5Q15 11 22 0H110Q121 11 134 5L122 54H14Z",main)
        r(12,4,112,42,deep,8);many(11,i=>r(15+i*10,5,5,26,i%2?trim:main,2))
        r(4,44,128,9,light,5);star(68,15,28,white)
    }else if(n===7){
        p("0 31Q68 -33 136 32Q135 64 68 61Q3 64 0 31",main)
        o(68,27,51,25,deep)
        many(6,i=>d(40+i*11,15,4,i%2?trim:accent))
        o(68,52,29,6,trim)
    }else if(n===9){
        r(3,28,130,25,deep,6)
        many(8,i=>{const x=10+i*15,y=4+Math.floor(Math.abs(3.5-i)*3)
            r(x,y,12,38,shade,3);r(x,y,11,30,main,3);o(x+5,y,6,4,trim);o(x+5,y,4,2,deep)
        })
        r(3,46,130,10,main,4)
    }else{
        r(3,0,130,54,main,6);r(12,4,112,22,deep,4)
        if(n===5){
            l("38 15h13l6 -6 8 12 7 -14 5 9h20",light,3)
            for(const x of [21,110])d(x,14,6,accent)
        }else{
            for(const x of [24,111])l((x-8)+" 15h15",trim,4)
            at(68,15,.24,()=>seal(t))
        }
        r(0,45,136,10,shade,3)
    }
}
function keys(t){
    const {n,trim,main,deep,light,accent}=t
    const bars=n===2||n===6
    r(0,0,120,18,deep,3)
    many(12,i=>{
        const color=bars?(n===6?milk:i%2?main:trim):n===7?light:n===5?(i%2?light:accent):milk
        r(1+i*10,1,8,bars?16-i*.46:16,color,3)
        if(bars){d(5+i*10,4,2,deep);if(n===6)d(5+i*10,14,4,milk)}
    })
    if(!bars)for(const i of [1,2,4,5,6,8,9,11])r(10*i-3,0,6,11,deep,1)
}
module.exports={lid,keys,body}
