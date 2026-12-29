// Characters that jump out of the basin, drawn facing the arriving load.
// Their crowns, ears or backs reach the upper edge at impact.
const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,lantern,blossom}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

function eye(t,x,y,size=8){
    d(x,y,size+3,white);d(x-1,y,size,t.deep);d(x-3,y-3,size*.36,white)
}
function jump(t){
    const {n,deep,shade,main,light,trim,accent}=t
    if(n===1){
        // A koi arching out of the river, tail in two rippling lobes.
        p("94 76Q132 63 141 88Q114 84 113 113Q97 147 61 134Q90 123 88 103Z",main)
        p("111 80Q131 71 139 87Q126 84 116 96ZM92 119Q104 117 101 127Q80 141 60 134",light)
        p("39 14Q77 -8 100 8L90 22Q118 15 122 39L88 43",main)
        p("11 49C21 -18 109 -2 111 53Q115 86 103 107L83 101Q89 76 48 78Q17 79 11 49",milk)
        p("13 43Q19 8 52 6Q43 30 55 38Q34 51 13 43M88 15Q119 40 109 70Q74 73 79 56Q64 51 88 15",main)
        p("50 54Q46 94 79 88Q63 70 73 52",light)
        eye(t,32,37);l("7 51Q24 62 35 52",shade,5)
        l("17 56Q2 68 13 78M25 57Q31 75 13 92",trim,3)
    }else if(n===2){
        // A sun bird with an orange bill and blue-green tail.
        p("79 79Q110 50 131 15Q143 49 121 66L143 55Q138 96 87 108L80 140 55 124Z",accent)
        p("67 68C26 44 31 16 87 8L78 21 112 18Q102 27 93 30C111 77 103 109 64 109Q37 90 67 68",deep)
        p("16 44Q14 2 65 0Q95 -2 97 38L58 65Z",main)
        p("23 48Q24 8 70 7Q98 25 86 52L63 70Q38 66 23 48",trim)
        p("45 35Q3 36 2 83Q19 68 50 63Z",shade)
        p("51 37Q8 35 2 78Q17 53 53 54",light)
        eye(t,60,31)
        p("82 63Q116 40 128 23Q137 55 112 69L128 64Q113 99 76 92",accent)
        l("82 85L110 65",trim,5)
        for(const x of [55,76])l(x+" 104l-6 10 5 10",trim,6)
    }else if(n===3||n===4){
        var fur=n===3?"c97749":"f6974c", underside=n===3?milk:"ffde95"
        l("106 92C144 105 145 51 123 55",fur,13)
        o(81,93,43,32,fur);o(98,119,19,15,underside)
        l("68 94L36 114",fur,22);o(30,116,15,11,milk)
        if(n===3){
            p("19 25Q0 21 1 77Q2 92 28 68Z","74352d")
            o(56,44,47,41,fur)
            p("37 11Q53 -1 75 6L53 42 46 64 24 49Z",milk)
            p("82 11Q124 25 111 70Q109 86 94 79Q72 64 82 11","74352d")
            o(34,56,28,21,milk);o(25,46,13,9,deep)
            eye(t,58,33)
            p("26 64Q20 89 40 84Q48 83 46 67","f36473")
        }else{
            p("14 28L12 3Q13 -2 19 2L41 17Q58 13 69 18L91 3Q96 -1 96 5L94 39Q106 85 51 86Q-8 84 14 28",fur)
            p("20 23L19 10 35 20M73 23L89 11 88 31","eb797b")
            l("41 21l3 9M58 19v13M72 22l-5 8","b75236",5)
            eye(t,31,42,6);eye(t,69,42,6)
            o(50,63,25,15,milk);p("43 53h14l-7 9Z",deep)
            l("36 64q7 8 14 -2q7 10 14 2",deep,3)
            l("23 53L3 49M24 61L4 66M78 53l24 -5M79 61l20 5",deep,3)
        }
        l("45 80Q79 92 91 70",n===3?accent:main,8);d(60,86,8,trim)
        l("89 91L73 115",fur,19);o(69,118,13,10,milk)
    }else if(n===5){
        l("68 85Q98 137 129 92",shade,17);l("61 86Q84 134 122 86",light,7)
        p("101 82Q101 48 118 58L138 80 121 102Q113 105 101 82",main)
        r(33,38,77,64,main,24);r(3,3,111,75,white,30);r(12,13,93,53,deep,24)
        r(27,26,12,23,light,6);r(65,26,12,23,light,6)
        l("41 50q8 7 15 0",trim,4);o(106,45,11,17,accent)
        r(34,80,54,23,deep,8);r(43,87,35,7,trim,3)
        for(const x of [43,74])p(x+" 103q-7 13 1 36q11 -11 9 -36",light)
    }else if(n===6){
        p("60 70Q76 56 135 16L123 68Q113 57 84 88Z",shade)
        p("50 72Q88 41 140 26Q124 45 131 84Q110 61 87 101Z",main)
        l("74 66Q101 43 138 28",light,6)
        p("37 45L83 2Q99 -5 92 9L75 37Q93 70 113 111L88 104Q47 125 46 71Z",accent)
        p("56 34Q66 37 74 61L84 94Q58 112 47 76Z",trim)
        p("49 37Q66 40 56 55L4 80Q0 80 6 72Z",trim)
        l("8 75L47 53",shade,4);eye(t,53,35)
        p("77 74Q90 74 95 125Q88 120 78 132Q60 117 63 88",shade)
        l("77 104Q76 84 85 80",light,4)
    }else if(n===7){
        for(const [x,a] of [[37,-16],[64,14],[97,-4],[114,36]])at(x,66,1,()=>{
            l("0 0Q21 39 0 59",main,17);d(0,59,11,accent);d(-2,56,4,milk)
        },a)
        p("15 57Q9 0 66 0Q125 0 124 59L140 79Q105 98 57 81L3 87Z",trim)
        for(const [x,y,a] of [[38,45,1],[68,33,1.3],[100,45,1]])eye(t,x,y,10*a)
        l("53 58Q65 72 82 58",deep,4);d(34,65,6,accent);d(104,64,6,accent)
    }else if(n===8){
        p("37 75Q42 36 65 4Q81 -6 99 9L86 47 139 35Q133 94 95 105L132 119 93 124 86 140 50 105Z","97c9ed")
        p("19 82Q1 24 42 24Q67 25 65 55Q96 88 129 85Q103 121 67 116Q22 116 19 82Z",white)
        p("50 78Q66 44 134 11Q137 34 114 50L133 43Q123 77 94 78L108 80Q76 106 50 78",milk)
        l("64 78Q96 71 110 50","c0e0ff",5)
        eye(t,36,49,6);p("17 52L2 60 21 65Z",main)
        o(43,15,31,8,null,main,5)
    }else{
        p("79 65Q88 17 141 21Q118 39 140 84Q117 66 108 92L70 79",main)
        l("96 63Q117 45 130 40",light,5)
        p("25 29Q27 8 11 1Q36 -1 43 18Q59 12 70 18Q98 14 99 1Q109 22 90 34Z",trim)
        o(55,50,43,33,main)
        l("28 36l14 7M65 43l18 -9",deep,6)
        d(36,47,6,trim);d(72,47,6,trim)
        p("35 59H74Q53 90 35 59",deep);p("41 59h9l-3 10M59 59h9l-7 11",white)
        o(69,98,28,26,main);o(62,95,16,19,light)
        l("73 113Q123 138 119 96",deep,7);p("106 99l13 -16 12 17",trim)
        for(const x of [53,83])o(x,122,10,12,deep)
    }
}
// The visible sphere reaches the collision radius. Shading and seams
// belong to each material rather than to a common border underneath.
function orb(t){
    const {n,main,accent,shade,light,trim}=t
    at(64,64,1,()=>{
        switch(n){
        case 1: // stitched silk
            d(0,0,63,main)
            many(4,i=>at(0,0,1,()=>{
                p("0 -9Q-53 -39 0 -62Q52 -39 0 -9",i%2?trim:accent)
                p("0 -9Q16 -37 0 -62Q52 -39 0 -9",i%2?"ee9424":"35a896")
            },i*90))
            d(0,0,24,"ed6932");d(0,0,15,trim)
            break
        case 2:
            d(0,0,63,accent)
            many(8,i=>at(0,0,1,()=>p("-12 -31L0 -61L12 -31Z",i%2?trim:milk),i*45))
            d(0,0,29,main);d(0,0,16,trim)
            break
        case 3:
            d(0,0,63,"bfdb32")
            p("-60 -16A62 62 0 0 1 36 -51Q63 -14 30 18Q-1 48 -46 34Q-63 13 -60 -16","dbef54")
            l("-56 -21Q-13 -21 9 -58M-4 58Q-2 17 55 -20",milk,8)
            at(-15,3,.5,()=>seal(t,shade))
            break
        case 4: // overlapping bundles of wool
            d(0,0,63,"f78299")
            for(let i=0;i<4;i++)l((-50+i*15)+" "+(-22-i*10)+"q28 26 9 62","ffc496",7)
            p("-63 -1Q-9 -24 62 6Q60 43 23 58Q-55 22 -63 -1","cf477e")
            for(let i=0;i<3;i++)l((-56+i*8)+" "+(1+i*14)+"q54 -9 "+(110-i*6)+" 18","ff91a3",7)
            l("-10 57Q31 20 34 -46M5 57Q49 12 44 -34M28 52Q50 19 54 -18","ffcf88",8)
            break
        case 5:
            d(0,0,63,main)
            d(0,0,39,shade);d(0,0,28,light);d(-6,-6,16,white)
            many(6,i=>at(0,0,1,()=>r(-6,-58,12,11,trim,3),i*60))
            break
        case 6:
            d(0,0,63,"fff1bb")
            p("-57 26Q8 71 60 -15A62 62 0 0 1 -57 26","f2ce85")
            for(const [x,y,s] of [[-13,-35,16],[13,13,20],[39,-14,8],[-35,17,13],[1,43,7]])d(x,y,s,main)
            break
        case 7:
            d(0,0,63,accent)
            p("-63 1Q0 36 62 -12Q63 10 60 18Q-7 54 -60 20Z",trim)
            p("-47 -42Q-11 -24 46 -42L59 -22Q-6 -4 -59 -22Z",shade)
            o(16,-12,16,9,light)
            break
        case 8:
            d(0,0,63,main);d(-7,-8,52,light)
            star(-5,-6,85,white)
            break
        case 9:
            d(0,0,63,main)
            p("-55 -17L-20 -48 -8 -12 14 -21 20 -56 49 -23 16 7 45 39 -6 34 -35 46 -20 11Z",shade)
            l("-42 -36L-27 4 9 -10 19 16 40 38M-27 4L-6 23 -16 49M11 -10L28 -44",trim,6)
        }
    })
}
// The balancing act often shares a scene with the jumper. It has a
// separate pose, silhouette and costume, with the ball over the crown.
function balancer(t){
    const {n,deep,shade,main,accent,light,trim}=t
    if(n===3||n===4){
        const cat=n===4,fur=cat?"4b407a":"efac55"
        l("72 115Q116 154 131 103Q139 84 127 72",fur,15)
        if(cat)l("131 101Q139 84 127 72",milk,13)
        o(71,106,38,34,fur);o(70,102,24,28,milk)
        sides(()=>{
            l("17 93Q31 103 43 75",fur,16);d(43,75,10,milk)
            o(23,126,17,11,milk)
            p(cat?"10 17L46 0Q52 0 49 15L46 41Z":"7 25Q36 1 54 7Q63 23 43 54Z",fur)
            p(cat?"27 18L44 8L42 31Z":"25 23L48 11Q55 23 40 34Z","ff9182")
        })
        o(72,46,49,42,fur)
        p("57 13Q72 -8 87 13Q73 29 99 52L57 59Q74 37 57 13Z",milk)
        if(cat)l("45 27L58 29M84 29L98 27",light,4)
        eye(t,49,40,7);eye(t,94,40,7)
        o(72,60,32,19,milk)
        p("61 51Q60 47 72 47Q84 47 83 51Q72 67 61 51",cat?"e97084":deep)
        l("58 61q8 11 14 -1q6 12 14 1",deep,3)
        if(cat)sides(()=>l("32 56L64 51 M34 60L64 69",deep,3))
        else p("66 64Q72 61 79 65Q77 84 69 75",accent)
        l("42 78Q72 95 102 78",accent,8);d(72,89,9,trim)
    }else if(n===5||n===7){
        const alien=n===7
        for(const x of [51,93])r(x-9,88,18,53,deep,8)
        sides(()=>{
            l("14 110Q60 119 58 64",alien?trim:deep,14)
            d(58,64,12,alien?accent:main)
        })
        r(39,77,66,46,alien?main:shade,19)
        r(54,91,36,13,deep,6);r(61,95,22,5,trim,2)
        if(alien){
            sides(()=>p("13 32L70 20Q67 70 30 55Z",accent))
            o(72,46,44,46,accent);o(72,39,30,31,white)
            eye(t,72,37,18);l("58 72Q72 80 86 72",deep,4)
        }else{
            r(25,1,94,81,trim,24);r(31,13,82,57,deep,21)
            for(const x of [55,88])l(x-7+" 39q6 -17 14 0",light,6)
            l("62 53q10 10 20 0",milk,4)
            for(const x of [17,109])r(x,22,18,35,main,8)
        }
    }else if(n===8||n===9){
        const sky=n===8,coat=sky?milk:"93499b"
        o(72,98,35,38,coat)
        sides(()=>{
            if(sky)at(0,70,1,()=>plume(t))
            else p("16 82L69 54L59 75L68 95L53 92L40 111L17 103Z",shade)
            o(19,122,13,10,trim)
            if(!sky)p("9 20Q44 25 39 1Q61 37 26 41Z",trim)
        })
        o(72,54,46,41,coat)
        if(sky){
            o(72,10,36,8,null,main,5)
            for(const x of [43,63,82,101])d(x,30,14,trim)
        }else p("56 26L72 1L87 25Z",light)
        eye(t,52,55);eye(t,92,55)
        o(72,75,24,13,sky?trim:light)
        if(sky)p("58 73H86L72 83Z",shade)
        else for(const x of [64,80])d(x,72,3,deep)
        star(72,106,22,sky?main:trim)
    }else jump(t)
}
module.exports={jump,orb,eye,balancer}
