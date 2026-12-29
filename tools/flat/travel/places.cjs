const {rect:r,oval:o,dot:d,path:p,line:l,at,group:g,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,blossom}=require("./motifs.cjs")
const horizon=require("./horizon.cjs")

// A repeatable 360-unit verge with the contact line at the lower edge.
function verge(t){
    const {n,deep,shade,main,trim,light,accent,land,road}=t
    if([1,3,4,5,8].includes(n)){
        const c=[null,"b04740",null,"fff4cc","393168","217995",null,null,"fff8e4"][n]
        if(n===3){
            for(let i=0;i<9;i++)p((i*40+5)+" 136v-79l15 -17 15 17v79Z",c)
        }else for(let i=0;i<6;i++)r(i*60+17,58,12,83,c,5)
        for(const y of [65,110])r(0,y,360,10,c)
        if(n!==3)for(const x of [23,203]){
            r(x-10,46,20,91,c,5)
            if(n===5)r(x-16,42,32,12,light,5)
            else d(x,44,12,n===1?trim:c)
        }
    }
    if([2,6,7,9].includes(n)){
        p("0 109 Q71 91 175 110 T360 109V142H0Z",land)
        for(const [x,y,z] of [[74,128,.87],[269,130,1.12]])at(x,y,z,()=>{
            if(n===9){
                p("-55 0L-39 -41L-10 -30L0 -90L23 -102L40 -34L66 -19L76 0",deep)
                p("-10 -30L0 -90L14 -96L6 -34L19 -15","543057")
            }else if(n===7){
                for(const [a,b,size] of [[-21,-52,24],[9,-81,35],[35,-24,16]]){
                    r(a-6,b,12,-b,shade,6)
                    o(a,b,size,size*.46,light)
                    p((a-size)+" "+b+"q"+size+" "+(-size*1.6)+" "+2*size+" 0q-"+size+" "+size*.3+" -"+2*size+" 0",accent)
                }
            }else{
                for(const a of [-68,66,21,-24])leaf(0,0,1.3,a,n===2?shade:deep)
                for(const a of [-52,4,45])leaf(0,0,.98,a,n===2?"c66730":"51aa58")
            }
        })
    }
    if(n===8)cloud(196,148,1.45,milk)
    r(0,130,360,22,road)
    if([5,7,9].includes(n)){
        p("0 130H153L162 139H282L293 130H360V144H294L284 151H159L149 143H0Z",n===9?light:trim)
    }else{
        r(0,130,360,6,milk)
        for(let i=0;i<4;i++)r(90*i,136,88,16,i%2?shade:main)
    }
}
function roof(t){
    const {n,deep,shade,main,light,trim,accent}=t
    r(24,62,480,28,deep,9)
    switch(n){
    case 1:
        p("0 23Q44 54 97 6H431Q484 54 528 23Q515 73 465 73H63Q13 73 0 23",accent)
        for(let x=72;x<475;x+=32)l(x+" 12l"+(x-264)*.23+" 47","155662",6)
        l("5 36Q30 66 66 66H462Q498 66 523 36",trim,8)
        r(72,3,384,13,deep,6)
        break
    case 2:
        p("4 75L60 8H468L524 75Z","d99032")
        for(let i=0;i<16;i++){
            const x=64+26*i,y=20+i%3*3
            p(x+" 8h26l"+(i-7)*6+" 65q-17 20 -34 0Z",i%2?"f7b348":"ffd06c")
        }
        r(53,3,422,13,shade,6)
        break
    case 3:case 4:
        p("6 79L86 13H442L522 79Z",shade)
        for(const x of [45,427])at(x,0,1,()=>{
            if(n===3)p("0 67Q-11 0 33 4Q64 6 72 69Z",deep)
            else p("-15 76L0 6Q4 -2 16 6L84 71Z",deep)
            p("1 61L9 26L45 61Z",n===3?main:light)
        })
        r(111,11,306,62,main,18)
        for(const x of [129,368])r(x,18,26,47,shade,13)
        r(3,68,522,16,n===3?accent:main,8)
        break
    case 7:
        p("0 68Q60 36 137 44Q154 0 264 0Q374 0 391 44Q468 36 528 68Q264 104 0 68",light)
        p("157 40Q170 9 264 9T371 40Z",accent)
        o(264,65,247,20,deep)
        for(const x of [118,264,410])o(x,65,33,8,trim)
        break
    case 5:
        p("5 80V43L44 8H484L523 43V80Z",main)
        r(12,48,504,34,deep,10)
        for(const x of [43,369])r(x,57,116,8,light,4)
        r(200,20,128,45,deep,23)
        for(const x of [232,296])r(x-6,29,12,23,n===7?trim:light,6)
        break
    case 6:
        for(let j=0;j<13;j++)at(28+j*39,34,1,()=>{
            p("-29 41Q-26 -21 0 -29Q26 -21 29 41",j%2?main:shade)
            l("-12 11L-6 2",light,5)
        })
        r(7,66,514,18,shade,9)
        break
    case 8:
        p("0 78L264 1L528 78Z",trim)
        l("12 74L264 7L516 74",main,10)
        r(5,69,518,19,main,8)
        at(264,43,.66,()=>seal(t,shade))
        break
    case 9:
        p("5 72L84 31L139 41L199 16L264 33L322 16L384 41L444 31L523 72Z",deep)
        for(const s of [-1,1])g("translate(264 0) scale("+s+" 1)",()=>{
            p("136 61Q231 66 252 1Q255 73 211 81Z",trim)
            p("136 61Q199 74 246 37Q224 93 178 82Z",light)
        })
        l("24 76H504",main,10)
        p("231 72L264 11L297 72Z",main)
        p("252 60L264 34L276 60Z",trim)
    }
}
function facade(t){
    const {n,deep,main,shade,light,trim,wall,accent}=t
    r(0,0,488,500,wall,18)
    r(0,435,488,65,n===8?light:main,5)
    r(0,476,488,24,shade)
    if(n===4||n===3)for(let y=42;y<441;y+=47)r(0,y,488,5,light+"80")
    for(const s of [1,-1])g("translate("+(s>0?0:488)+" 0) scale("+s+" 1)",()=>{
        r(0,0,22,470,main)
        switch(n){
        case 1:
            r(29,0,22,447,shade);r(32,0,8,443,main)
            r(18,405,43,41,accent,5);r(10,437,59,15,deep,4)
            l("41 1V122L68 95 M40 173L68 144",trim,8)
            break
        case 2:
            r(0,0,58,472,shade)
            for(let i=0;i<5;i++)at(29,62+i*79,.88,()=>{
                p("-27 0L0 -37L27 0L0 37Z",i%2?accent:main)
                p("-13 0L0 -16L13 0L0 16Z",trim)
            })
            break
        case 3:case 4:
            r(13,0,19,475,shade)
            for(let y=20;y<436;y+=82)r(0,y,49,32,main,4)
            break
        case 7:
            p("0 0H63Q22 88 60 160Q80 222 40 315Q7 356 59 500H0",shade)
            o(29,203,18,81,deep)
            o(29,195,9,57,trim)
            break
        case 5:
            p("0 0H63V34L39 66V367L62 399V500H0",shade)
            l("16 44V192L29 219V325",n===7?trim:light,7)
            r(3,404,58,67,deep,9)
            for(let i=0;i<3;i++)r(13,414+18*i,38,7,light,3)
            break
        case 6:
            r(0,0,47,442,shade,21)
            for(let i=0;i<5;i++)at(25,65+i*72,.92,()=>{
                leaf(0,0,.81,-21,main);leaf(0,0,.75,33,light)
            })
            break
        case 8:
            r(0,0,58,440,milk)
            for(const x of [7,24,41])r(x,61,9,331,"ecd4ad",4)
            for(const y of [20,406]){
                r(-2,y,66,24,main,7);r(5,y+24,49,6,shade,3)
            }
            break
        case 9:
            p("0 0H68L41 95L53 125L38 211L61 267L45 388L70 452V500H0",deep)
            l("17 39L33 89L19 173L33 205L16 265",light,6)
        }
    })
}
function interior(t){
    const {n,deep,shade,main,light,trim,wall,accent,sky}=t
    r(0,0,334,290,n===9?"ffb255":n===4?"b690d2":n===7?"6463ae":milk)
    r(0,173,334,117,main)
    r(0,178,334,84,shade)
    // The light from the inner window frames a resident on the right.
    r(158,14,146,176,deep,n===1?70:21)
    r(165,21,132,162,sky,n===1?65:16)
    if(n===7){o(221,91,36,36,trim);o(221,91,45,11,null,accent,6)}
    else if(n===9)p("164 138L195 77L214 104L254 63L299 115V180H164Z",main)
    else cloud(232,108,.57,white)
    if(n!==7){
        r(227,19,7,166,deep);r(162,96,137,6,deep)
    }
    r(147,171,166,14,deep,7)
    if([5,7,9].includes(n)){
        p("0 0H95L68 28H32V212H0 M334 0H239L266 28H302V212H334Z",deep)
        for(const x of [0,283])r(x,7,51,7,n===5?light:trim,3)
    }else{
        for(const s of [1,-1])g("translate("+(s>0?0:334)+" 0) scale("+s+" 1)",()=>{
            p("0 0H52Q58 60 17 141Q41 188 38 290H0Z",n===1?accent:main)
            p("0 0H25Q22 67 5 122L0 121Z",deep+"50")
            r(-2,128,31,11,trim,4)
        })
    }
    r(40,132,110,12,deep,4)
    for(const x of [47,127])p(x+" 142h15l-15 17",shade)
}
function display(t,i){
    const {deep,shade,main,trim,accent}=t
    if(i===0){
        r(9,8,88,104,shade,4);r(14,14,78,92,milk,2)
        r(19,19,68,82,deep)
        d(41,42,13,trim)
        p("19 86L59 41L87 77V101H19Z",main)
        p("19 75Q47 67 87 88V101H19Z",accent)
        l("29 93H52",milk,3)
    }else if(i===1){
        for(let j=0;j<3;j++){
            const h=[48,59,36][j],x=12+j*13
            r(x,111-h,12,h,[accent,shade,trim][j],2)
            r(x,119-h,12,4,milk)
        }
        for(const a of [-49,0,53])leaf(76,80,.72,a,a===0?shade:main)
        p("51 73H101L95 99Q94 111 86 111H66Q59 111 57 99Z",deep)
        r(49,72,54,10,trim,4)
    }else{
        d(53,63,46,deep);d(53,63,39,milk)
        l("53 31v4M53 91v4M21 63h4M81 63h4",main,5)
        l("40 52L53 63L71 45",deep,6)
        d(53,63,5,main)
        l("25 109l12 -9M81 109l-12 -9",deep,6)
    }
}
function crest(t){
    const {n,deep,trim,main,shade,accent}=t
    if(n===2){
        for(let i=0;i<9;i++)at(28+i*38,50,.78,()=>p("-26 0L0 -37L26 0L0 37Z",i%2?accent:shade))
    }else{
        for(const s of [1,-1])g("translate(180 50) scale("+s+" 1)",()=>{
            if(n===1){l("45 16 Q66 -27 137 -9L159 -27",shade,5);blossom(117,-13,.83);blossom(151,-22,.59)}
            if(n===3){l("78 0h61",milk,25);for(const x of [78,139])for(const y of [-12,12])d(x,y,14,milk)}
            if(n===4){l("35 0Q52 32 92 2T148 5",shade,5);d(139,-7,26,main);l("123 -14l24 14M132 -24l17 11",trim,5)}
            if([5,7,9].includes(n))l("46 0H99L119 -18H162",n===9?trim:shade,9)
            if(n===6||n===8)for(const x of [66,103,140])leaf(x,11,.77,33,n===6?main:trim)
        })
    }
    d(180,50,48,deep);at(180,50,.82,()=>seal(t))
}
module.exports=(t,add)=>{
    add("sky",1460,612,()=>horizon(t))
    add("verge",360,152,()=>verge(t),1.5)
    add("house",488,500,()=>facade(t),1.33)
    add("room",334,290,()=>interior(t),2)
    add("roof",528,90,()=>roof(t),1.24)
    add("crest",360,100,()=>crest(t),1.5)
    for(let i=0;i<3;i++)add("shelf"+i,106,112,()=>display(t,i),2)
    add("road",160,108,()=>{
        r(0,0,160,108,t.road)
        r(0,95,160,14,t.deep)
    })
}
