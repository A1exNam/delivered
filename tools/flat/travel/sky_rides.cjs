// The first row of the envelope or the lid is the contact surface.
// Swing and compression are applied by the renderer at that point.
const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,cloud,lantern,blossom}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

function envelope(t){
    const {n,deep,shade,main,light,trim,accent}=t
    // Basket strings behind the balloon.
    if([2,3,4,6].includes(n)){
        sides(()=>l("36 64L14 124",deep,4))
        r(49,113,46,24,shade,8);r(52,117,40,13,main,4)
        r(46,111,52,7,trim,3)
        many(3,i=>p((53+13*i)+" 119l6 9 6 -9Z",light))
    }
    switch(n){
    case 1:
        lantern(t,72,61,1.79)
        r(48,0,48,9,trim,4)
        many(3,i=>at(56+16*i,109,1,()=>{
            r(-4,0,8,26+7*(i%2),main,3);r(-4,0,8,7,trim,3)
        }))
        o(72,59,25,26,shade);at(72,59,.46,()=>seal(t))
        blossom(32,79,.45);blossom(107,33,.37)
        break
    case 2:
        p("57 99C54 92 15 87 15 49C15 -16 129 -16 129 49C129 83 92 94 87 99Z",main)
        p("61 97C15 53 38 0 72 0C106 0 129 53 83 97Z",light)
        p("68 96C44 30 63 0 72 0C82 0 100 30 76 96Z",trim)
        p("18 32Q72 47 126 32L124 63Q72 80 20 63Z",accent)
        l("20 43Q72 56 124 43 M21 61Q72 75 123 61",milk,3)
        // A stitched row of small birds follows the curve of the envelope.
        for(const [x,y] of [[37,49],[72,53],[107,49]])
            at(x,y,1,()=>p("-14 -4Q-4 -5 0 1Q6 -6 14 -4Q4 0 0 7Q-5 0 -14 -4",trim))
        r(55,94,34,8,deep,3)
        break
    case 3: case 4:
        if(n===4)sides(()=>{
            p("26 15L48 1Q55 -2 54 7L53 40Z",shade)
            p("34 18L47 10L47 29Z",light)
        })
        o(72,50,53,50,n===3?"f9ab58":main)
        if(n===3){
            p("44 74Q71 -41 99 74",milk)
            sides(()=>p("37 11C48 3 82 40 66 64Q54 77 43 41Z","9e4b38"))
        }else{
            sides(()=>l("15 7l-4 12 M32 16l-5 8",shade,6))
            sides(()=>l("36 58l28 -6 M36 65l28 3",deep,3))
        }
        o(72,66,33,22,milk)
        sides(()=>{d(22,45,7,deep);d(20,43,2,white)})
        if(n===3)r(65,68,14,18,accent,7)
        l("56 68Q60 78 72 67Q84 78 88 68",deep,4)
        p("62 60Q59 55 72 55Q85 55 82 60Q72 75 62 60",deep)
        break
    case 5:
        r(28,5,88,97,shade,27);r(28,0,88,92,milk,23)
        sides(()=>{
            r(37,34,23,68,main,11);r(41,36,16,46,light,7)
            p("41 100Q35 117 50 135Q65 117 58 100",accent)
            p("46 100L50 120L54 100",trim)
        })
        r(42,14,60,46,deep,17);sides(()=>r(8,27,9,21,light,5))
        r(53,70,38,10,main,5)
        p("53 96Q43 128 72 144Q95 124 91 96Z",light)
        p("63 96Q63 115 72 125Q82 115 81 96Z",white)
        break
    case 6:
        // A prehistoric hanging seed pod with a split shell and a crown of leaves.
        o(72,49,46,46,accent)
        p("26 49C26 22 47 4 72 4C106 5 113 69 75 78Q32 86 26 49",trim)
        p("26 48Q40 52 48 70L58 53L77 72L94 48L103 62L118 41Q121 94 72 98Q27 94 26 48",main)
        p("41 74Q45 80 55 82M73 87L83 79L90 87Z",light)
        sides(()=>{
            p("0 10Q-36 -19 -61 30Q-21 34 0 10",main)
            p("1 10Q-18 -15 -51 25Q-23 23 1 10",light)
        })
        o(48,38,7,10,milk)
        break
    case 7:
        p("38 77L19 140Q72 117 125 140L106 77Z",trim+"55")
        p("62 77L52 126L90 126L82 77Z",trim+"77")
        o(72,46,43,46,trim)
        p("44 45Q45 13 72 13Q99 13 100 45Z",main)
        sides(()=>o(11,31,5,8,deep))
        o(72,56,70,27,deep);o(72,51,70,21,main);o(72,47,47,12,shade)
        many(5,i=>d(18+i*27,64-2*(2-i)**2,5,i%2?accent:trim))
        glint(72,108,31)
        break
    case 8:
        o(72,10,46,10,main);o(72,9,36,5,trim)
        sides(()=>at(0,29,.99,()=>plume(t)))
        d(72,56,33,main);d(72,55,26,trim);star(72,54,37,main)
        sides(()=>l("22 76L22 111",main,3))
        cloud(72,128,.54,accent);cloud(72,122,.54,white)
        glint(27,81,18,light);glint(115,89,21,trim)
        break
    case 9:
        sides(()=>{p("15 53Q37 19 72 31Q59 40 65 76Q50 64 41 83Q33 74 28 95Z",deep)
            p("29 54Q40 34 61 34Q53 41 56 64Q43 58 39 70Z",main)
            p("16 41Q54 11 42 0Q52 32 41 47Z",trim)})
        o(72,53,40,52,shade)
        sides(()=>p("7 56L31 38Q30 66 7 56",trim))
        p("56 69Q72 78 88 69L83 82L78 75L68 76L64 84Z",milk)
        at(72,117,.48,()=>seal(t))
    }
}

function weight(t){
    const {n,deep,shade,main,light,trim,accent}=t
    if(n===4){
        r(57,4,30,17,deep,6);l("72 17L90 32",trim,6)
        at(72,60,1,()=>{
            p("-6 -34Q32 -29 16 21L31 48L1 39L-28 47L-15 17Q-27 -25 -6 -34",accent)
            l("-16 -3Q2 7 16 0M-13 9q13 8 25 0",milk,5)
            d(-6,-16,6,deep);d(-8,-18,2,white)
        },51)
        return
    }
    const base=n===8?main:deep
    switch(n){
    case 1: // suspended gong
        sides(()=>l("24 6L34 23",deep,6))
        d(72,66,55,trim);d(72,66,41,"e68027")
        d(72,66,32,accent);at(72,66,.49,()=>seal(t))
        l("30 57Q33 36 51 29",milk,5)
        break
    case 2: case 6:
        sides(()=>l("22 14Q76 9 48 53",deep,10))
        p("47 6C52 29 6 36 18 77Q26 113 72 116Q120 113 126 77C138 36 92 29 97 6Z",shade)
        o(65,61,46,46,n===6?"f58b3f":main)
        p("23 42Q72 54 121 42L128 68Q72 86 16 68Z",n===6?"be5336":shade)
        if(n===2)l("24 56Q48 42 71 59T120 56",trim,7)
        else sides(()=>{leaf(8,76,.73,31,light);leaf(8,75,.56,55,trim)})
        r(44,13,56,8,trim,4);r(45,109,54,10,deep,4)
        break
    case 3: case 4:
        p("28 5H116L108 29Q139 103 110 114Q72 124 33 114Q5 103 36 29Z",shade)
        p("36 6H108L102 27Q129 85 109 98Q72 105 35 98Q14 90 42 26Z",main)
        p("35 37Q59 43 109 37L119 85Q72 96 24 85Z",trim)
        d(72,63,29,milk);at(72,64,.47,()=>seal(t,shade))
        l("37 27H108",deep,7)
        break
    case 5: case 7:
        r(20,3,104,75,shade,21)
        sides(()=>{r(27,32,28,79,main,5);r(27,81,28,30,light,4);r(29,88,23,7,trim,2)})
        r(29,15,86,42,deep,14)
        many(3,i=>l((52+20*i)+" 31l-4 12",i===1?accent:trim,7))
        if(n===7){o(72,83,60,17,accent);o(72,87,59,14,deep);o(72,88,46,7,trim)}
        break
    case 8:
        sides(()=>{l("22 6L51 70",main,4);at(0,46,1,()=>plume(t))})
        p("19 59H125Q119 97 72 103Q25 97 19 59",main)
        r(17,54,110,11,trim,5);star(72,79,34,milk)
        p("72 92l13 13 -13 14 -13 -14Z",accent)
        break
    case 9:
        sides(()=>{l("27 4L52 61",deep,6);at(22,48,.67,()=>seal(t,light))})
        at(72,46,.86,()=>seal(t))
        p("13 60H131L106 106L72 120L38 106Z",deep)
        p("23 64H121L103 94L72 108L41 94Z",shade)
        many(5,i=>l((35+i*18)+" 69l5 14",light,5));r(9,53,126,13,deep,5)
    }
    r(35,0,74,11,base,5);r(42,0,60,5,trim,2)
}
module.exports={envelope,weight}
