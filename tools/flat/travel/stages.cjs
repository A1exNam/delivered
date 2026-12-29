const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom,cloud}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")
const {eye}=require("./giants.cjs")

// Musical supports have a wide lip at the top or a place for a keyboard.
// They also work on their own as a prop, a cargo or a landing surface.
function stage(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 1: // festive lion head under the chimes
        sides(()=>{
            p("19 61Q71 62 70 17Q48 5 20 24Z",main)
            p("28 53L59 29Q59 51 28 53",trim)
        })
        p("15 71Q9 18 42 17L72 4L102 17Q135 18 129 71Q141 121 72 140Q3 121 15 71",main)
        p("5 76Q21 60 41 74L72 63L103 74Q123 60 139 76Q132 132 72 143Q12 132 5 76",shade)
        sides(()=>{
            // Soft brows curve outward over large, offset pupils.
            d(31,53,24,"fff6d8");d(27,54,17,deep);d(31,47,5,white)
            p("8 33Q31 -2 61 24L52 22L57 31Q35 21 8 33",trim)
            o(51,77,12,8,main)
        })
        d(72,20,13,trim);d(72,20,7,accent)
        p("26 96Q72 74 118 96Q111 123 72 125Q34 123 26 96",deep)
        p("47 116Q74 99 97 116Q73 130 47 116",main)
        p("32 92H112L101 107L92 95H52L44 107Z",milk)
        p("9 100Q18 76 41 76L72 71L103 76Q126 76 135 100Q120 88 102 93Q87 98 72 87Q57 98 42 93Q24 88 9 100",milk)
        p("49 69Q53 55 72 61Q91 55 95 69Q97 84 72 84Q47 84 49 69",accent)
        d(60,73,4,deep);d(84,73,4,deep)
        l("43 125Q72 139 101 125",trim,6)
        break
    case 2: // a many-layered sunbird mask carved out of wood
        for(let i=-3;i<=3;i++)at(72,71,1,()=>{
            p("-6 -9L-16 -46L0 -70L14 -47L7 -27L0 -31L5 -12Z",i%2?accent:main)
            p("-9 -44L0 -60L9 -44L0 -32Z",trim)
        },i*25)
        p("13 61H131L107 115L72 143L37 115Z",deep)
        p("22 69H122L103 109L72 133L40 110Z",main)
        sides(()=>{
            p("7 83L44 65Q39 100 8 95Z",milk);o(23,83,7,9,deep)
            l("9 98L27 108M10 109L21 115",deep,4)
        })
        p("61 77L72 61L84 77L72 118Z",trim)
        p("72 86L84 77L72 118Z",shade)
        d(72,53,14,deep);d(72,53,9,trim)
        break
    case 3: // a dish full of kibble
        at(70,43,.86,()=>{
            r(-47,-11,94,22,milk)
            for(const x of [-47,47])for(const y of [-12,12])d(x,y,16,milk)
        },-19)
        for(let i=0;i<8;i++)d(24+i*14,71-9*(i%2),13,i%3?"a64b34":trim)
        p("4 137L22 73H122L140 137Z",main)
        p("4 137L8 119Q70 142 134 107L140 137Z",shade)
        r(14,69,116,13,light,6)
        at(72,106,.47,()=>seal(t,milk))
        r(0,132,144,12,accent,5)
        break
    case 4: // fish tail in a ring-pull can
        p("84 91Q96 32 41 21L53 41L18 37Q83 56 57 99Z",accent)
        p("52 44Q46 1 4 2Q8 38 52 44Q2 21 3 64Q41 75 52 44",light)
        l("50 43Q21 39 15 17M47 48L19 54",main,4)
        at(97,46,1,()=>{
            r(-34,-29,68,88,shade,32);r(-29,-26,58,87,"92b5da",28)
            r(-12,-19,24,60,"63729b",10);o(0,-2,7,10,deep)
        },25)
        r(12,75,120,67,main,13);r(20,86,15,37,light,6)
        r(7,70,130,13,milk,6);r(8,132,128,12,"9fc7e8",5)
        o(66,108,24,15,milk);p("80 109L105 91V123Z",milk);d(57,105,4,deep)
        break
    case 5: // rack synthesizer
        r(16,0,112,143,shade,14);r(20,130,104,13,deep,6)
        r(29,13,86,52,deep,7)
        l("37 42h17l8 -19 13 32 9 -20 7 7h14",light,5)
        many(4,i=>{d(40+i*21,79,8,deep);d(40+i*21,78,5,i%2?accent:trim)})
        r(28,92,88,36,deep,7);many(6,i=>r(35+i*13,99,9,22,i%3===0?main:light,4))
        for(const x of [7,116])r(x,25,21,27,main,7)
        break
    case 6: // a hatchling in a nest
        o(72,79,53,62,"80a177")
        p("19 71Q42 -41 108 26L128 56L110 48L98 64L78 43L63 59L41 40Z",wall)
        o(78,22,12,9,shade);d(53,26,6,shade);d(108,38,7,shade)
        o(85,77,34,32,main);o(63,80,30,18,light);eye(80,66,9,deep,-1)
        d(46,79,4,deep);d(59,76,3,deep)
        p("16 70L42 92L68 78L79 95L105 81L123 68Q140 140 70 141Q18 138 16 70Z",milk)
        o(40,108,9,11,main);o(94,103,10,7,shade);d(76,120,7,main)
        for(const x of [13,126])for(const a of [-30,28,0])leaf(x,143,.55,a,a?shade:main)
        break
    case 7: // coral symbiote
        for(let i=-2;i<=2;i++)at(72,130,1,()=>{
            p("-14 4C-19 -58 8 -67 -9 -101C25 -93 8 -36 15 5Z",i%2?main:accent)
            l("0 -7Q-12 -40 3 -60",i%2?light:shade,6)
            d(0,-96,17,deep);eye(0,-97,11,trim,0);d(0,-97,6,deep)
        },i*15)
        o(72,127,68,17,shade);o(72,120,55,9,light)
        break
    case 8: // golden lyre
        sides(()=>{
            p("0 103Q59 88 37 31Q21 1 51 3Q84 7 64 41L54 29Q88 123 0 124Z",shade)
            l("0 107Q59 101 46 36Q30 2 58 13Q69 18 60 31",main,11)
            d(53,19,6,milk)
        })
        r(28,18,88,10,main,5)
        many(7,i=>l((41+10*i)+" 25v84",i%2?milk:light,4))
        p("22 96Q72 113 122 96L104 121H40Z",main)
        r(42,121,60,14,shade,6);r(26,132,92,12,main,5);star(72,104,37,milk)
        break
    case 9: // infernal organ with a horned skull
        for(let i=0;i<5;i++){
            const x=24+i*20,y=18*Math.abs(i-2)
            r(x,y,17,118-y,deep,7);r(x+3,y,10,106-y,main,4)
            r(x-1,y,19,12,trim,5);o(x+8,y+7,6,4,shade)
        }
        sides(()=>p("27 76Q62 69 67 29Q78 92 32 103Z",trim))
        p("47 124Q16 101 37 72Q72 37 107 72Q128 101 97 124V141H47Z",milk)
        sides(()=>{p("8 95L33 84Q39 112 8 109Z",deep);l("10 130v12",wall,5)})
        p("65 120L72 108L79 120Z",shade)
    }
}
module.exports={stage}
