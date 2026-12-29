// The skin occupies the first row in every frame. The cradle attaches below
// the sound box, leaving the drum, handles and pegs at their drawn proportions.
const {path:p,rect:r,oval:o,dot:d,line:l,at,many,star,milk,white}=require("../draw.cjs")
const {seal,leaf}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

// A carved auspicious cloud, in a single piece of gold leaf.
function cloudScroll(x,y,scale,fill){
    at(x,y,scale,()=>{
        p("0 27C8 27 10 11 24 11Q29 -3 44 2Q57 6 54 18C74 11 74 31 60 32H27Q14 32 0 27",fill)
        l("21 24H36Q49 24 46 14Q41 6 35 15","df3a31",4)
        l("14 39H50",fill,4)
    })
}
function festival(){
    // Lacquered tanggu with hide stretched over a shallow elliptical rim.
    p("13 14Q3 55 18 82Q25 99 72 102Q118 100 126 82Q140 54 131 14Z","de3930")
    p("12 20Q11 53 24 71Q44 91 93 86Q123 84 134 54Q130 102 73 103Q21 102 13 73Q6 48 12 20","b32237")
    p("23 23Q68 32 109 23Q112 36 105 53Q76 74 37 61Q25 57 23 23","ef5038")
    r(19,81,106,12,"f59838",6)
    r(28,92,88,10,"ad2732",5)
    o(72,14,61,14,"ffb749")
    p("10 10Q9 4 25 3Q72 -2 119 3Q135 5 134 10V17Q125 24 71 24Q22 24 10 17Z","ffedb9")
    o(72,9,59,9,"fff8dd")
    for(let i=0;i<7;i++)d(24+i*16,18-2*(i-3)**2/5,2.4,"d6812a")
    sides(()=>{
        d(59,42,7,"ffca56")
        o(62,53,7,10,null,"ffca56",4)
    })
    cloudScroll(31,35,1.04,"ffce57")
}
function drum(t){
    const {n,main,shade,light,trim,accent}=t
    switch(n){
    case 1:return festival()
    case 2: // hand-carved goblet, braided cords and a flared foot
        p("12 9H132Q129 50 96 65Q89 84 113 104Q75 118 31 104Q58 80 46 65Q15 45 12 9","91432f")
        p("14 10H130Q126 46 96 57Q42 73 16 28Z","c36537")
        p("50 73H91L82 100H45Z","bc6138")
        for(let i=0;i<6;i++)l((22+i*20)+" 15L"+(42+i*12)+" 51","ffcc73",5)
        l("36 51Q72 64 108 51",accent,9)
        r(44,63,56,9,trim,4);r(31,98,82,9,accent,4)
        r(7,3,130,15,"efad57",6);o(72,7,65,7,"ffe5ac")
        break
    case 3: // marching band snare
        r(11,7,122,88,"227bc8",16)
        p("12 17H132V60Q83 81 12 70Z",main)
        for(const y of [6,79])r(6,y,132,15,accent,6)
        o(72,7,66,7,milk)
        sides(()=>{
            for(const x of [33,52]){
                r(x-3,22,6,55,light,3)
                for(const y of [20,64])r(x-6,y,12,17,trim,4)
            }
        })
        at(72,48,.5,()=>seal(t,milk))
        break
    case 4: // a tambourine with brass jingles
        p("9 9H135V77Q74 94 9 77Z",shade)
        p("9 9H135V64Q78 76 9 64Z",main)
        r(4,4,136,18,accent,8);o(72,7,68,7,milk)
        for(const x of [30,72,114]){
            r(x-15,28,30,35,shade,11)
            for(const y of [37,49]){o(x,y,16,6,"ed8e44");o(x,y-2,16,4,trim)}
        }
        p("8 69Q76 79 136 69L129 86Q72 97 15 86Z",accent)
        r(47,86,50,12,main,5)
        break
    case 5: // a drum pad with an LED level meter
        p("7 15H137V54L119 80H25L7 54Z",shade)
        r(18,68,108,18,main,7);r(42,82,60,16,shade,5)
        r(0,0,144,26,main,13);r(4,0,136,12,light,6)
        for(let i=0;i<8;i++){
            const h=[9,20,26,12,25,32,14,10][i]
            r(25+12*i,62-h,8,h,i>5?accent:light,4)
        }
        break
    case 6: // hollow tree trunk
        p("11 8Q18 61 5 98L45 90L72 98L108 92L137 99Q123 60 133 8Z","9e512e")
        p("12 8L81 12L74 59L59 77L58 52L38 86L20 75Z","d68140")
        l("30 21L31 52L24 68M94 30L91 61L102 77M114 31L112 47","723a31",6)
        l("46 20V39","ffc267",6)
        r(7,5,130,16,"edab61",8);o(72,8,64,8,"ffe49c")
        leaf(105,79,.65,25,main);leaf(101,82,.6,68,light)
        break
    case 7: // resonating mushroom
        p("38 32Q65 67 34 92Q72 107 110 92Q86 68 106 32Z",main)
        p("49 53Q72 60 91 48L85 75L68 93L52 90Z",light)
        o(72,42,67,25,shade)
        sides(()=>{for(const x of [12,30,49])l(x+" 40l-8 15",accent,6)})
        p("4 44C7 17 39 0 70 0Q133 0 140 44Q67 54 4 44",accent)
        o(72,12,20,7,trim);o(34,30,10,6,milk);o(105,26,13,7,milk)
        break
    case 8: // copper kettle and feathered handles
        sides(()=>at(-1,34,1,()=>plume(t)))
        p("26 8H118Q120 92 72 103Q23 88 26 8",main)
        p("25 10Q67 26 107 14Q104 55 75 82Q26 76 25 10",light)
        star(68,49,46,white)
        r(21,3,102,17,"d68535",8);o(72,7,51,7,white)
        break
    case 9: // cracked basalt
        p("7 8H137L128 64L98 98H41L15 69Z",shade)
        p("10 16H100L72 36L34 73L17 63Z","843155")
        p("33 13L67 47L47 63L72 93L60 65L86 46L102 52L132 21L100 41L91 29L79 33L59 13Z",light)
        p("9 12L63 9L86 6L133 17L118 39L112 22L89 20L76 49L64 25L47 37L43 22L28 30Z",main)
        o(72,10,68,10,light);o(72,7,52,7,trim)
    }
}
function keys(t){
    const {n,main,trim,light,shade,accent}=t
    if([1,2,6,9].includes(n)){
        // Stagger the notes in a single step. Leave real gaps between bars.
        r(4,13,136,26,n===6?"b46642":shade,8)
        r(1,34,142,8,n===2?accent:main,4)
        many(8,i=>at(5+i*17,0,1,()=>{
            const length=65-i*4
            const c=[null,["ffb534","ffd875"],["f39e45","ffd583"],null,null,null,[milk,"ffdf99"],null,null,["ef5138","ffaf31"]][n][i%2]
            r(0,0,14,length,c,6)
            if(n===6){d(4,length-3,4,c);d(10,length-3,4,c)}
            d(7,10,2.4,n===1?"ce5c26":shade)
            l("4 20v"+(length*.26),milk,2.4)
        }))
    }else{
        p("2 4H142V44L127 61H17L2 44Z",shade)
        r(2,27,140,24,main,5)
        many(8,i=>r(5+i*17,0,15,37,n===5||n===7?light:milk,4))
        for(const i of [1,2,4,5,6])r(0.5+i*17,0,7,20,n===8?main:shade,3)
        if(n===8)sides(()=>at(0,27,.88,()=>plume(t)))
        else r(46,45,52,6,n===5?trim:accent,3)
    }
}
module.exports={drum,keys}
