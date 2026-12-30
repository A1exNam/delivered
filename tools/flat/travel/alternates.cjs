// Silhouettes for routes where two different stations would otherwise
// share a prop. The physics pivot is the centre of each pendant.
const {art,cell,rect:r,oval:o,dot:d,path:p,line:l,at,group:g,many,glint,star,
    ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flame}=require("../orders/kit.cjs")
const cuts={},pieces=[]
function tile(key,draw,h=144){
    const i=pieces.length
    const box=[(i%8)*232+8,Math.floor(i/8)*232+8,216,Math.round(h*1.5)]
    if(cuts[key]||i>=64)throw Error(key)
    cuts[key]=box
    pieces.push(()=>cell(...box,144,h,draw))
}
// Hanging targets which become free bodies. Keep the centre solid and
// leave room for the retaining clip at twelve o'clock.
tile("knot",()=>{
    at(72,70,1,()=>{
        many(4,i=>g("rotate("+90*i+")",()=>l("-26 -15V-38Q-26 -80 0 -54Q28 -26 -2 -1",red,14)))
        p("0 -52L52 0L0 52L-52 0Z",gold)
        p("0 -34L34 0L0 34L-34 0Z",teal)
        r(-13,-13,26,26,sun,3)
    })
})
tile("gourd",()=>{
    p("61 28 Q55 5 77 2 L84 11 Q67 12 74 31",wood)
    p("68 20 Q86 5 116 25 Q100 47 68 20",leaf)
    // A curled vine and a long stem distinguish the rattle from the
    // orange pitcher on the shelf even when both are seen at thumbnail size.
    p("54 25Q72 14 86 23L94 51C161 92 116 144 66 140C3 136 -5 73 48 53Z","543669")
    p("54 25Q72 14 86 23L89 57C134 103 66 149 28 113Q-5 81 48 53Z","985086")
    l("53 32Q73 37 86 31",gold,10)
    l("94 67C72 47 29 62 34 93C38 122 90 125 91 93C93 72 56 70 59 91Q60 98 68 96",milk,10)
    d(109,86,8,orange);d(107,107,5,gold)
})
tile("squeaker",()=>{
    r(56,5,32,28,milk,9)
    r(30,18,84,66,tomato,33);r(18,54,108,58,red,28)
    r(10,83,124,53,tomato,25)
    o(72,121,40,9,"a52a44")
    l("45 42Q49 31 63 31 M32 101Q36 94 46 94",sun,8)
})
tile("moth",()=>{
    mirror(()=>{
        p("70 62 C25 -14 -12 23 14 67 Q23 82 44 82 C-9 135 59 159 72 88Z",violet)
        p("62 68 Q12 60 17 31 Q47 34 62 68",pink)
        d(47,104,10,sky);l("71 53Q70 19 48 10",milk,5)
    })
    r(60,40,24,76,gold,12);d(72,47,17,sun)
})
tile("bearing",()=>{
    g("rotate(30 72 72)",()=>{
        p("3 72L37 12H107L141 72L107 132H37Z",marine)
        p("3 72L37 12H107L126 45L21 103Z",sky)
        d(72,72,48,ink);d(72,72,31,sea);d(72,72,21,mint)
    })
})
tile("amber",()=>{
    p("38 17L81 3L122 27L139 91L97 137L34 124L5 78Z",orange)
    p("38 17L81 3L102 43L86 85L37 84L5 78Z",sun)
    p("86 85L113 41L139 91L97 137Z","d34e31")
    p("35 107Q33 40 85 25Q105 76 35 107",leaf);l("29 111L74 44",lime,6)
})
tile("probe",()=>{
    l("71 8V33",gold,9);d(72,11,11,pink)
    mirror(()=>p("40 57Q3 64 6 115L42 99",violet))
    r(23,26,98,105,"7563e8",48)
    r(15,42,114,62,mint,31);r(23,48,98,50,"352464",27)
    d(72,73,20,milk);d(78,75,12,teal);d(82,71,5,white)
    r(50,119,44,13,sky,6)
})
tile("peach",()=>{
    p("74 38Q23 50 14 13Q56 -4 74 38",teal)
    p("67 38Q79 0 124 8Q117 36 67 38",sea)
    p("71 41C128 1 173 101 72 139C-27 100 8 4 71 41",pink)
    p("71 41Q107 72 72 126Q145 90 113 48Q103 30 71 41",gold)
    l("30 72Q30 54 46 53",milk,8)
})
tile("hourglass",()=>{
    // Pale glass narrows around a slender stream of hot sand.
    r(19,15,12,114,"c05551",6);r(113,15,12,114,"c05551",6)
    p("35 17H109C109 57 81 53 81 72C81 91 109 87 109 127H35C35 87 63 91 63 72C63 53 35 57 35 17",milk)
    p("41 34H103Q99 47 82 56Q72 64 72 75Q72 64 62 56Q45 47 41 34",orange)
    l("72 55V108",orange,7)
    p("35 125Q39 117 72 98Q105 117 109 125",tomato)
    r(10,4,124,20,gold,9);r(10,120,124,20,gold,9)
    r(15,4,114,8,sun,4)
})
// Objects balanced on a performer's head. Their bases are at y=144.
tile("hoop",()=>{
    d(72,72,71,"ee5447");d(72,72,54,orange);d(72,72,39,marine)
    many(4,i=>g("rotate("+90*i+" 72 72)",()=>p("56 3Q72 -1 88 3L81 34H63Z",milk)))
    d(72,72,26,sky)
})
tile("macaron",()=>{
    r(16,54,112,47,milk,23)
    p("7 66Q6 1 72 1Q138 1 137 66Z",pink)
    p("8 84H136Q128 142 72 143Q16 142 8 84","e56d87")
    r(4,51,136,16,"ed6d8b",7);r(5,82,134,14,pink,6)
    l("33 32Q43 17 62 16",milk,8)
})
tile("cube",()=>{
    r(11,2,122,140,marine,23);r(11,2,122,113,sky,25)
    r(24,16,96,87,ink,18);r(58,70,28,12,mint,5)
    mirror(()=>r(42,40,13,23,mint,6))
    r(42,124,60,8,gold,4)
})
tile("crystal",()=>{
    p("72 1L119 21L136 75L102 139H42L8 75L25 21Z","3b9df3")
    p("25 21L72 1L119 21L98 44H44Z",milk)
    p("44 44H98L111 85L72 143L32 85Z",mint)
    p("25 21L44 44L32 85L8 75ZM98 44L119 21L136 75L111 85",sea)
    p("72 143L111 85L136 75L102 139Z",violet)
})
tile("parcel",()=>{
    mirror(()=>l("72 41C26 -40 -4 44 72 41",gold,12))
    r(18,39,108,103,teal,11);r(10,31,124,33,sea,8)
    r(59,31,26,111,sun);r(59,31,26,33,milk)
})
tile("crown",()=>{
    // The points clear the performer's horns. The band rests on its head.
    p("4 34L43 65L72 2L101 65L140 34L121 124H23Z",gold)
    p("4 34L43 65L72 2L49 105H20Z",sun)
    p("140 34L121 124H95L101 65Z",orange)
    r(17,103,110,39,orange,13);r(17,103,110,27,sun,9)
    p("72 61L94 90L72 117L50 90Z",red)
    p("72 61L72 90H50Z",pink)
})
// Independently shaped substitutes for named orders and second instruments.
tile("blimp",()=>{
    p("32 42L7 21V93L34 74",teal)
    l("50 73L64 122H90L105 73",wood,6)
    r(50,108,52,24,wood,11);r(45,105,62,11,tan,5)
    o(78,48,64,47,red)
    p("15 50C32 0 124 0 142 50C110 82 44 82 15 50",gold)
    p("15 50Q79 30 142 50Q113 57 15 50",milk)
    d(103,46,16,teal);d(103,46,10,mint)
})
tile("pinecone",()=>{
    l("64 100L66 130H81L89 100",wood,6)
    r(56,122,35,19,wood,5)
    p("72 0Q-24 34 58 112H86Q168 34 72 0",leaf)
    for(const [x,y,c] of [[43,38,lime],[97,38,lime],[72,27,sea],[48,68,leaf],[96,68,leaf],[72,61,lime],[72,92,teal]]){
        at(x,y,1,()=>p("-26 -15Q0 -21 26 -15Q25 12 0 24Q-24 12 -26 -15",c))
    }
})
tile("canary",()=>{
    p("32 84Q10 80 4 57L29 62L13 34L43 50",red)
    o(74,76,53,52,gold);d(94,45,41,sun)
    p("121 40L142 52L120 61",red);eye(105,39,7)
    p("76 65Q51 76 18 57Q31 116 78 96Z",orange)
    l("56 133H75M85 133H104",wood,9)
})
tile("congas",()=>{
    mirror(()=>{
        p("6 12H70Q68 58 55 107H22Q8 72 6 12",red)
        p("13 14H46L39 95H26Z",orange)
        l("17 23L24 45L36 24L51 45L59 23",sun,5)
        r(3,1,68,18,milk,7);r(17,99,42,12,plum,5)
    })
},112)
tile("pipes",()=>{
    r(7,11,130,38,marine,7)
    many(6,i=>{
        const x=5+i*23
        r(x,1,19,69-6*i,i%2?sky:mint,9)
        o(x+9,6,6,4,ink)
    })
    r(2,18,140,8,teal,4)
},72)
tile("gong",()=>{
    l("10 67L25 5H118L134 67",wood,8)
    o(72,35,46,35,gold);o(72,35,35,25,orange)
    o(72,34,21,17,sun);o(72,34,12,10,wood)
},72)
tile("strings",()=>{
    p("1 18L121 0L143 46L15 71Z",bark)
    p("1 12L125 0L142 40L12 60Z",orange)
    o(90,25,16,13,bark)
    many(4,i=>l("16 "+(17+i*10)+"L126 "+(9+i*8),milk,3))
    l("31 9L40 52 M111 6L122 42",wood,6)
},72)
tile("cymbals",()=>{
    l("72 10V63",bark,7)
    o(72,49,60,17,orange);o(72,44,60,14,sun)
    p("2 25Q36 23 54 7Q72 -6 90 7Q100 19 142 25Q86 46 2 25",gold)
    l("13 23Q68 35 128 23",milk,5)
},72)
tile("triangle",()=>{
    l("72 5V24",wood,6)
    l("51 108L12 108L72 18L132 108H80",teal,14)
    l("51 104L12 104L72 14L132 104H80",mint,7)
    l("26 134L97 73",orange,8);d(97,73,11,gold)
})
tile("clapper",()=>{
    l("72 8V30",bark,8)
    l("33 102L29 60L72 21L115 60L111 102 M72 24V91",orange,7)
    r(14,56,28,69,red,13);r(102,56,28,69,red,13)
    r(55,74,34,66,gold,15);r(8,46,128,14,wood,6)
})
tile("kite",()=>{
    p("72 1L141 49L72 141L3 49Z",tomato)
    p("72 1V49H3ZM72 49H141L72 141Z",sun)
    l("72 5V132 M11 49H133",milk,5)
    d(72,49,12,teal)
})
tile("prism",()=>{
    p("72 0L136 48L103 134H41L8 48Z","52daf6bd")
    p("8 48L72 0L36 60L74 136H41Z","ccfff5d5")
    p("36 60L109 43L74 136Z","3989d8bf")
    glint(88,36,39,white)
})
tile("sprinkler",()=>{
    r(48,9,48,96,marine,8)
    p("11 0H133L94 39H50Z",blue)
    r(9,0,126,13,sky,6);r(29,91,86,17,ink,6)
    d(72,61,23,orange);d(72,61,15,sun)
},108)
tile("vent",()=>{
    p("11 104L27 64L46 53L54 4H91L106 58L124 74L138 104Z",plum)
    p("52 4H93L101 40L85 26L71 73L62 40L44 65Z",tomato)
    p("52 4H93L97 17L80 12L68 38L63 15L49 22Z",gold)
    p("1 107L35 69L59 88L112 55L136 107Z","934455")
},108)
tile("portal",()=>{
    p("15 102L29 13H115L129 102Z",violet)
    p("28 100L43 20H102L113 100Z",ink)
    o(72,14,57,14,mint);o(72,13,44,8,violet)
    r(4,89,136,19,sky,7);glint(72,58,43,pink)
},108)
tile("starfish",()=>{
    star(72,70,146,gold);star(72,71,99,sun)
    eye(57,69,5);eye(87,69,5)
    l("63 82Q72 91 81 82",wood,5)
})
tile("flask",()=>{
    p("52 11H92V43L131 109Q142 137 112 139H32Q0 136 13 109L52 43Z",milk)
    p("41 83Q70 98 103 83L122 116Q126 127 111 127H34Q17 127 22 116Z",teal)
    d(55,105,7,mint);d(73,73,8,sea);r(43,3,58,14,sky,5)
})
tile("basalt",()=>{
    p("3 141L19 5H123L141 141Z","873649")
    p("9 142L35 11H79L55 142Z",plum)
    p("12 0H130L138 29L97 18L86 46L60 23L6 39Z",red)
    p("22 1H119L85 16L73 46L69 16Z",orange)
})
tile("cliff",()=>{
    p("8 138L19 56L42 34L53 5H104L130 54L139 138Z",teal)
    p("10 129L33 59L48 54L42 138Z",leaf)
    p("16 61Q41 44 68 64L47 77L39 95L30 75Z",lime)
    p("37 0H108L129 42L100 35L89 66L73 29L54 37L24 32Z",leaf)
    p("37 0H108L117 18L62 14L29 21Z",lime)
})
tile("fanleaf",()=>{
    p("72 130C-35 88 -8 12 72 1Q206 5 72 130",leaf)
    p("72 127Q13 61 72 1Q138 36 72 127",lime)
    l("72 137V48 M72 89L38 53 M72 100L106 69",teal,8)
})
tile("awning",()=>{
    p("0 44Q25 41 35 1H109Q119 40 144 44Z",red)
    p("33 46Q56 24 56 1H88Q90 26 111 46Z",milk)
    many(5,i=>p((i*28+2)+" 43h28v8a14 14 0 0 1 -28 0Z",i%2?gold:orange))
},72)
tile("comet",()=>{
    p("8 18L97 31L78 3L136 51L115 115L19 126L54 92L4 79L50 58Z",orange)
    p("35 37L102 55L116 95L48 99L79 80L43 68L77 61Z",gold)
    d(93,73,46,violet);d(80,61,18,"bca4fd");d(113,81,9,"bca4fd")
})
tile("seedling",()=>{
    p("72 83Q13 73 9 9Q77 12 72 83",leaf)
    p("72 82Q69 23 133 25Q124 76 72 82",lime)
    l("73 93V72L104 48 M73 71L41 40",teal,6)
    p("26 82H118L104 140H40Z",orange);r(19,80,106,17,tan,7)
})
art("travel/variants",1856,232*Math.ceil(pieces.length/8),
    ()=>pieces.forEach(draw=>draw()),[1856,232*Math.ceil(pieces.length/8)])
module.exports=cuts
