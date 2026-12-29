const {rect:r,oval:o,dot:d,path:p,line:l,at,group:g,glint,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,lantern,planet}=require("./motifs.cjs")
const horizon=require("./horizon.cjs")
const furniture=require("./furniture.cjs")

// A repeatable 360-unit verge with the contact line at the lower edge.
function verge(t){
    const {n,deep,shade,main,trim,light,accent,land,road}=t
    if([1,3,4,5,8].includes(n)){
        const c=[null,"b04740",null,"fff4cc","393168","217995",null,null,"d7e3fc"][n]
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
    if(n===8)cloud(196,148,1.45,"d9ddfa")
    r(0,130,360,22,road)
    if([5,7,9].includes(n)){
        p("0 130H153L162 139H282L293 130H360V144H294L284 151H159L149 143H0Z",n===9?light:trim)
    }else{
        r(0,130,360,6,milk)
        for(let i=0;i<4;i++)r(90*i,136,88,16,i%2?shade:main)
    }
}
// The same window opening, sill and shelf anchors serve all nine houses.
// Roofs have a 20-unit overhang. Details on the facade stay on its piers.
function roof(t){
    const {n,deep,shade,main,light,trim,accent}=t
    switch(n){
    case 1:
        r(32,59,464,31,shade,6)
        for(const x of [51,419])p(x+" 86h57l24 -24h-81Z",main)
        p("0 18Q54 66 101 7H427Q474 66 528 18Q517 75 447 75H81Q11 75 0 18",accent)
        for(let i=-5;i<=5;i++)p((258+i*31)+" 12h12l"+(i*7+4)+" 51h-20Z","185968")
        r(93,2,342,13,deep,6)
        p("1 28Q33 61 74 61H454Q495 61 527 28Q509 73 453 73H75Q19 73 1 28",trim)
        break
    case 2:
        r(19,54,490,35,shade,9)
        p("3 72Q55 13 130 11Q260 -6 398 11Q473 13 525 72Z","db782d")
        for(let i=-6;i<=6;i++){
            const start=264+i*26,end=264+i*39,y=3+i*i*.49
            p((start-13)+" "+y+"q13 -5 26 0L"+(end+19)+" 66q-12 24 -38 6Z",i%2?"ffb742":trim)
        }
        break
    case 3: // peaked kennel roof
        p("8 78L68 16H460L520 78Z",shade)
        p("6 69L72 7H456L522 69Z",main)
        for(const x of [124,377])p(x+" 7h27l16 62h-59Z",shade)
        p("176 69L264 3L352 69Z",t.wall)
        l("163 69L264 7L365 69",accent,14)
        d(264,43,15,shade)
        r(3,68,522,16,accent,7)
        break
    case 4:
        r(28,38,472,50,shade,8)
        for(const side of [-1,1])g("translate(264 0) scale("+side+" 1)",()=>{
            p("118 60L220 4Q231 -2 234 12L247 66Z",deep)
            p("159 54L217 21L228 54Z",light)
        })
        p("18 68L129 22Q264 8 399 22L510 68Z",main)
        p("244 17L261 47Q265 54 269 47L284 17 M202 19L218 40L232 17 M296 17L310 40L326 19",shade)
        r(4,61,520,19,light,9)
        break
    case 5:
        p("6 80V43L49 6H479L522 43V80Z",main)
        p("6 80V57H522V80L474 90H54Z",deep)
        for(const x of [48,374])r(x,52,106,12,light,6)
        p("169 6H359L334 36Q326 47 314 47H214Q201 47 194 36Z",shade)
        r(215,17,98,12,light,6)
        break
    case 6: // palm fronds folded over a bamboo ridge
        r(19,58,490,30,shade,8)
        for(const dir of [-1,1])g("translate(264 0) scale("+dir+" 1)",()=>{
            for(let i=3;i>=0;i--)at(51*i,4+4*i,1,()=>{
                p("-16 4Q79 -2 107 65Q61 63 17 42Z",shade)
                p("-8 1Q62 -9 104 56L79 48L90 65Q45 57 2 35Z",i%2?"56a544":main)
            })
        })
        p("264 2Q311 38 264 86Q217 38 264 2","a5cc4c")
        p("264 8L264 85Q232 50 264 8",main)
        break
    case 7:
        p("2 61Q60 29 131 35Q161 0 264 0T397 35Q468 29 526 61Q480 90 264 90T2 61",light)
        p("149 35Q196 2 264 2T379 35Z",accent)
        p("2 61Q258 46 526 61Q472 90 264 90T2 61",shade)
        for(const x of [115,264,413])o(x,66,34,8,trim)
        break
    case 8:
        p("0 75L264 0L528 75Z","fff4d8")
        p("0 75L264 0L528 75H478L264 18L50 75Z",main)
        r(6,70,516,19,main,8)
        at(264,46,.6,()=>seal(t,shade))
        break
    case 9:
        p("3 76L51 25L147 43L190 16L264 50L338 16L381 43L477 25L525 76Z",shade)
        for(const side of [-1,1])g("translate(264 0) scale("+side+" 1)",()=>{
            p("133 61Q233 68 255 2Q253 71 203 86Z",trim)
            p("133 61Q207 69 242 45Q227 85 194 86Z",light)
        })
        r(15,69,498,19,deep,6)
        at(264,42,.86,()=>seal(t,light))
    }
}
function facade(t){
    const {n,deep,main,shade,light,trim,wall,accent}=t
    r(0,0,488,500,wall,15)
    r(0,451,488,49,n===8?light:main,4)
    r(0,481,488,19,shade)
    if(n===4||n===3)for(let y=42;y<441;y+=49)r(0,y,488,4,light+"80")
    for(const dir of [1,-1])g("translate("+(dir>0?0:488)+" 0) scale("+dir+" 1)",()=>{
        switch(n){
        case 1:
            r(0,0,34,458,shade);r(0,0,21,458,main)
            r(0,391,45,56,accent,4);r(0,437,55,19,deep,4)
            l("49 6V67",shade,4);lantern(t,49,101,.88)
            break
        case 2:
            p("0 0H63Q34 252 63 490H0",shade)
            for(const y of [65,190,315])at(0,y,1,()=>{
                p("0 -52L44 0L0 52Z",accent);p("0 -29L24 0L0 29Z",trim)
            })
            break
        case 3:
            r(0,0,29,475,shade)
            for(const y of [20,134,248,362])r(0,y,49,36,main,5)
            break
        case 4:
            r(0,0,34,471,main)
            p("0 0H58L34 97V382L61 456H0Z",shade)
            break
        case 5:
            p("0 0H65V47L28 88V351L62 399V500H0",shade)
            r(8,123,9,180,light,4)
            r(0,397,59,71,deep,9)
            for(const y of [407,425,443])r(10,y,37,8,light,4)
            break
        case 6:
            r(0,0,43,459,"a96b38",6)
            for(const y of [130,266,404])r(0,y,46,13,"d89442",4)
            for(const y of [10,33,56])leaf(8,y,.97,134-y*.6,y===33?shade:main)
            leaf(0,449,1.42,14,shade);leaf(0,449,1.23,45,main)
            break
        case 7:
            p("0 0H68Q27 143 49 243Q76 381 37 459H0",shade)
            p("0 30Q44 95 19 246Q5 343 16 389L0 409",main)
            r(17,128,13,112,trim,7)
            break
        case 8:
            r(0,0,57,457,milk)
            for(const x of [8,25,42])r(x,61,8,331,"ecd4ad",4)
            for(const y of [20,412]){
                r(0,y,66,24,main,7);r(5,y+24,49,6,shade,3)
            }
            break
        case 9:
            p("0 0H61L35 98L60 169L42 299L68 453L48 500H0Z",deep)
            p("0 189L31 272L17 297L24 389L0 341",main)
            p("0 231L17 272L0 315",light)
        }
    })
}
function interior(t){
    const {n,deep,shade,main,light,trim,accent,sky}=t
    const plaster=[null,"fff0ca","ffe2a2","c8edfb","eebcdd","d5f4f4","ffecba","7266bc","ffe5bb","f7904b"][n]
    r(0,0,334,290,plaster)
    r(0,180,334,110,n===7?deep:shade)
    r(0,174,334,10,main)

    // A view through an open arch. The flat lintel and sill are separate
    // surfaces, with no outline enclosing the landscape.
    const round=[1,2,4,6,8].includes(n)
    const pane=n===2?"ffb565":n===8?"78c8ee":sky
    if(round){
        d(234,86,75,pane)
        r(159,86,150,90,pane)
    }else r(159,16,150,162,pane,17)
    if(n===1){
        d(221,62,27,"ff9267")
        p("159 148Q190 138 201 107T242 120Q275 70 308 120V175H159","dc9392")
        p("159 154Q209 124 246 143T309 134V175H159",accent)
        r(159,157,150,18,"75cabc")
        r(227,13,9,161,shade)
        for(const y of [81,131])r(159,y,150,6,shade)
    }else if(n===2){
        d(238,78,33,"fff3bd")
        p("159 133L193 90L235 93L268 122L309 99V176H159",main)
        p("159 151Q207 119 309 146V176H159",shade)
    }else if(n===3){
        cloud(213,86,.44,milk)
        p("159 131Q217 85 309 123V176H159","68bca1")
        p("159 130Q238 115 309 160V176H159","3d9d89")
        r(228,16,10,160,milk);r(159,94,149,9,milk)
    }else if(n===4){
        d(227,67,30,trim);d(241,58,27,sky)
        p("159 150V125L181 108L206 125V140H221V127L256 104L290 127V148H309V174H159",shade)
        r(172,131,12,22,light,5);r(251,127,11,20,trim,5)
    }else if(n===5){
        for(const [x,y] of [[159,118],[193,72],[227,92],[261,54]])r(x,y,41,176-y,t.far,9)
        p("159 143L309 107V120L159 156",white)
        r(286,45,7,92,shade)
    }else if(n===6){
        d(240,76,26,milk)
        p("159 157L215 89L272 135L309 113V176H159","5ab69a")
        for(const a of [-33,0,37])leaf(203,174,1.04,a,a===0?shade:main)
    }else if(n===7){
        planet(231,83,1.23,accent,trim)
        glint(185,60,14,milk);glint(274,109,17,milk)
        p("159 155Q258 131 309 153V176H159",shade)
    }else if(n===8){
        cloud(246,107,.56,milk);cloud(207,133,.4,white)
        p("159 159Q201 130 246 150Q276 128 309 146V176H159","bdc9f8")
    }else{
        d(239,71,35,trim)
        p("159 155L211 82L242 130L274 78L309 131V176H159",main)
        p("159 160L183 129L222 150L265 127L309 155V176H159",shade)
    }
    r(150,165,166,13,n===7?light:n===8?milk:main,5)
    if(n===5||n===7){
        for(const dir of [1,-1])g("translate("+(dir===1?0:334)+" 0) scale("+dir+" 1)",()=>{
            p("0 0H82L58 23H21V153L0 184Z",shade)
            r(6,7,46,6,light,3)
        })
    }else{
        const drape=n===1?accent:n===2?shade:n===8?milk:n===9?deep:main
        for(const dir of [1,-1])g("translate("+(dir===1?0:334)+" 0) scale("+dir+" 1)",()=>{
            p("0 0H49Q46 79 16 132Q37 194 29 259L0 279Z",drape)
            p("0 0H25Q22 67 5 122L0 121Z",deep+"38")
            r(-3,126,30,11,n===8?main:trim,4)
        })
    }
    r(41,132,108,11,n===7?light:shade,4)
    for(const x of [51,121])p(x+" 143h15l-15 16",n===7?main:deep)
}
function crest(t){
    // Wide murals use the width under the window, including on the short bus.
    const {n,deep,trim,main,shade,accent,light}=t
    switch(n){
    case 1:
        for(const [x,y,z] of [[33,68,1],[190,68,1],[93,86,.68]])r(x,y,z*131,7,accent,4)
        p("114 60Q182 61 227 57L253 40Q243 73 221 74H146Z",shade)
        r(172,6,6,56,shade)
        p("167 8L128 53H167Z",main);p("183 10Q216 28 222 51H183Z",accent)
        break
    case 2:
        d(193,46,39,trim)
        p("1 76Q92 39 186 70T359 72Q305 99 170 85T1 76",shade)
        p("127 71L132 47L91 30L132 39L170 14L142 49L145 71",deep)
        o(167,20,47,10,accent);o(93,30,34,8,accent)
        break
    case 3:
        p("100 28Q73 -2 57 23Q47 38 62 50Q47 65 57 78Q73 104 100 72H260Q287 104 303 78Q313 65 298 50Q313 38 303 23Q287 -2 260 28Z",milk)
        at(180,51,.72,()=>seal(t,shade))
        break
    case 4:
        l("21 77C81 77 69 21 117 44C146 59 92 77 102 49C126 -2 204 91 267 63",shade,8)
        d(269,48,42,main)
        l("238 29Q274 39 279 81 M250 18Q290 30 292 69 M238 66Q243 48 257 44",light,8)
        break
    case 5:
        r(94,16,162,69,shade,13);r(255,35,14,30,main,4)
        for(const x of [106,142,178,214])r(x,26,28,49,x===214?main:light,6)
        break
    case 6:
        for(const [x,y,a] of [[66,65,58],[139,36,82],[220,66,79],[295,34,62]])at(x,y,.69,()=>seal(t,shade),a)
        break
    case 7:
        planet(180,49,1.34,shade,trim)
        glint(66,57,38,deep);glint(290,35,28,deep)
        break
    case 8:
        cloud(136,83,.93,"a6caec");cloud(231,83,.74,"85b1e4")
        at(181,48,.94,()=>seal(t,shade))
        break
    case 9:
        p("0 73L84 47L116 56L158 21H203L235 53L270 36L360 74Q194 104 0 73",deep)
        p("158 21H203L227 46L197 39L191 66L175 37L131 58Z",light)
        p("167 21H193L204 34L179 27L156 37Z",trim)
    }
}
module.exports=(t,add)=>{
    add("sky",1460,612,()=>horizon(t))
    add("verge",360,152,()=>verge(t),1.5)
    add("house",488,500,()=>facade(t),1.33)
    add("room",334,290,()=>interior(t),2)
    add("roof",528,90,()=>roof(t),1.24)
    add("crest",360,100,()=>crest(t),1.5)
    const display=[furniture.picture,furniture.curio,furniture.trophy]
    display.forEach((draw,i)=>add("shelf"+i,106,112,()=>draw(t),2))
    add("counter",304,39,()=>furniture.counter(t),2)
    add("basket",230,46,()=>furniture.basket(t),2)
    add("road",160,108,()=>{
        r(0,0,160,108,t.road)
        r(0,95,160,14,t.deep)
    })
}
