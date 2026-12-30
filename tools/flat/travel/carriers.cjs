const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {leaf,lantern,blossom,cloud}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")
const {eye}=require("./giants.cjs")

// Silhouettes for the moving surfaces. Land animals carry their load on
// the small saddle. Airborne silhouettes take the impact directly.
function ride(t){
    const {n,deep,main,accent,shade,trim,light,wall}=t
    switch(n){
    case 1: // red-sailed junk
        l("64 4V82M104 27V80",deep,6)
        p("61 3L60 66L5 72Q24 47 16 19Z",shade)
        p("61 3L61 58L11 62Q20 42 17 20Z",main)
        p("100 20L101 61L72 66Q84 47 74 28Z",main)
        for(let i=0;i<3;i++)l("18 "+(26+i*15)+"L61 "+(15+i*16)+" M79 "+(33+i*12)+"L99 "+(26+i*13),light,3)
        p("2 76Q82 90 140 57L118 100L23 103Z",deep)
        p("4 75Q65 88 136 62L121 85Q71 102 20 91Z",accent)
        l("4 74Q57 89 138 61",trim,6)
        for(const x of [37,62,87])d(x,x>80?84:87,4,trim)
        lantern(t,121,42,.49)
        p("1 96Q13 105 27 94Q44 106 60 96Q76 105 90 93Q108 103 142 89L133 110H10Z","3bbabe")
        l("17 102q7 4 14 0M99 100l21 -2","acf4db",4)
        break
    case 2: // rhinoceros
        l("27 31Q13 23 10 46L5 57",deep,5)
        for(const x of [35,74])r(x,52,21,54,"524459",8)
        o(55,51,43,35,"796681")
        p("84 26Q55 9 23 36C25 22 59 3 84 26","b9a2af")
        for(const x of [23,64]){r(x,60,21,49,"796681",7);r(x-1,99,23,10,"c3a9aa",4)}
        p("36 22Q57 11 80 22L74 55L53 64L40 55Z",accent)
        p("42 24H75L69 51L54 59L44 50Z",main)
        // Leather buckle. The suspended banner above carries the sun.
        r(52,21,10,31,"713441",3)
        r(46,31,22,14,trim,4);r(51,35,12,6,deep,2)
        r(55,30,4,9,milk,2)
        p("77 44Q70 19 96 24Q119 28 120 51L140 63Q141 89 107 83Q70 74 77 44Z","93849b")
        p("80 34Q66 27 71 8Q96 17 89 33Z","796681")
        p("120 61Q135 56 142 26Q146 54 136 66Z M108 49L117 35L119 55Z",milk)
        o(123,70,19,12,"675572");d(132,68,4,deep);eye(101,43,6,deep,2)
        break
    case 3: // roller dachshund
        l("20 50Q1 44 6 22","88412f",8)
        for(const x of [20,75])r(x,56,15,34,"693135",6)
        r(9,39,103,34,"c66836",17)
        for(const x of [31,86])r(x,56,15,34,"d97936",6)
        for(const x of [29,89]){
            for(const a of [-10,10]){d(x+a,101,9,deep);d(x+a,101,4,trim)}
            r(x-18,86,40,9,accent,4)
        }
        p("77 62L84 26Q94 5 113 12Q131 15 127 36L141 38Q141 65 111 59L105 70Z","da7b3b")
        p("113 39L141 36L131 59H110Z",wall)
        o(87,38,14,25,"753037")
        eye(114,28,5,deep,1);d(136,38,8,deep)
        l("116 50q11 6 16 -1",deep,3)
        l("79 58l27 7",main,8);d(98,66,7,trim)
        r(27,30,44,21,shade,6);r(36,31,26,21,main,4)
        break
    case 4: // flying koi, held aloft by its two fins
        p("46 43Q19 27 6 18L12 45L1 71Q29 68 42 54L81 59Q57 94 32 91L41 58Z",accent)
        p("28 47Q64 -8 116 10Q141 16 143 44Q140 73 107 78Q59 88 28 47",accent)
        p("28 47Q70 70 143 44Q140 73 107 78Q59 88 28 47",wall)
        p("86 10Q63 30 88 64L103 62Q83 25 103 8Z",light)
        eye(116,34,11,deep,2)
        for(const x of [57,70])l(x+" 28q-8 9 -1 16",milk,4)
        l("127 48q8 6 13 0",deep,3)
        p("102 62Q99 101 54 102Q77 84 73 62Z",main);l("90 74L77 90",light,4)
        break
    case 5: // magnetic lifter
        r(28,0,88,26,deep,5);r(39,5,66,11,trim,5)
        r(13,17,118,62,main,19)
        r(31,24,82,39,deep,12);l("45 43l9 -5v13M97 43l-9 -5v13",light,6)
        o(72,51,6,3,light);r(3,34,16,27,accent,6);r(125,34,16,27,accent,6)
        for(const x of [22,89]){r(x,70,32,28,shade,5);r(x-5,86,42,13,deep,5);r(x+1,93,30,9,light,4)}
        break
    case 6: // three-horned dinosaur
        p("17 40L1 50Q14 71 37 69L72 51Z",shade)
        for(const x of [43,74])r(x,49,21,61,shade,8)
        o(57,52,43,31,main)
        for(const x of [27,64]){
            r(x,59,23,49,main,9);for(let i=0;i<3;i++)o(x+5+i*7,104,4,5,milk)
        }
        for(const [x,y] of [[36,45],[55,38],[71,49],[50,60]])d(x,y,5,light)
        p("99 69Q67 67 72 45Q55 30 75 20Q74 -2 96 8Q116 -1 123 26Z",accent)
        p("100 59Q64 17 99 14Q118 15 124 39L131 47Z",trim)
        p("82 39Q108 18 123 48Q137 50 142 71Q134 95 101 77Q81 69 82 39Z",main)
        p("93 38Q96 15 120 7L107 37ZM125 59L142 41L139 64Z",milk)
        eye(109,49,7,deep,2);o(125,72,17,12,light);d(132,70,4,deep)
        break
    case 7: // jelly ray
        p("36 39L0 15Q4 71 43 75M109 39L144 15Q141 73 101 74",shade)
        p("11 59Q17 -1 73 0Q122 0 135 59L97 88L41 87Z",main)
        p("20 54Q26 8 74 6Q108 6 121 51Z",accent)
        o(72,56,57,25,deep);o(72,59,45,17,trim)
        for(const x of [50,70,90])eye(x,58,x===70?10:6,deep,1)
        for(const x of [30,110])d(x,30,6,light)
        l("44 74q-17 26 6 30M94 74q23 33 -3 32",accent,9)
        break
    case 8: // angel's chariot
        sides(()=>at(0,28,1,()=>plume(t)))
        p("31 19L91 36L120 7Q143 88 70 95L45 80Z",main)
        p("49 37L105 51L120 37L100 77L60 83Z",milk)
        p("118 39Q126 -3 141 1Q142 37 118 39Z",light)
        star(88,58,40,main)
        d(50,81,29,light);d(50,81,20,main)
        many(8,i=>at(50,81,1,()=>l("0 0v-21",milk,3),45*i));d(50,81,8,deep)
        break
    case 9: // vampire bat
        sides(()=>{
            p("19 34Q39 9 70 10Q58 35 71 68Q47 47 42 83Q29 67 21 102L9 58Z",deep)
            p("28 38L58 21L57 51Q41 44 37 65L21 48Z",main)
        })
        p("39 11L60 16L74 4L91 17L105 3L102 62Q82 103 72 109Q50 94 43 69Z",deep)
        p("39 0Q59 12 55 41ZM106 0L91 36Q86 17 106 0",light)
        sides(()=>{p("4 36L25 28Q24 53 6 49Z",trim);d(12,40,4,deep)})
        l("53 57Q72 72 92 57",light,3)
        p("53 58L66 63L59 79ZM78 63L90 58L85 78Z",white)
    }
}
module.exports={ride}
