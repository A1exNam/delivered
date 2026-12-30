const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom,cloud}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

// The plume connects at (72, 10). Keep the nozzle and the base in one
// rigid frame, varying only the height of the stream in the game.
function source(t){
    const {n,main,accent,deep,shade,trim,light,wall}=t
    switch(n){
    case 1: // lotus fountain
        sides(()=>{
            p("0 103Q21 60 65 79Q57 115 0 103",accent)
            l("15 95l36 -7","69e2ad",4)
        })
        for(const a of [-62,62,-31,31,0])at(72,88,1,()=>{
            p("0 4Q-40 -23 0 -79Q40 -23 0 4",a===0?"ffc0b0":a%2?"fb7d78":"eb3c5a")
            l("0 -7L0 -47","ffded0",4)
        },a)
        o(72,86,20,11,trim)
        many(5,i=>d(50+i*11,i%2?70:77,5,"fff094"))
        break
    case 2: { // a spring between rocks under the reeds
        for(const [x,y,a] of [[22,90,-18],[21,94,5],[109,87,20],[104,96,7]]){
            leaf(x,y,1,a,"175958");leaf(x,y,.75,a+9,"7fb843")
        }
        p("14 97L6 68L29 37L43 37L57 6H89L116 45L137 84L124 103Z",shade)
        p("18 74L49 32L58 7H87L104 29L72 33L53 64Z",main)
        // The animated jet runs behind the rock. Carry its colour over the
        // crest so no strip of stone cuts the column off from the cascade.
        const water="10a699"
        p("86 27L100 25L88 9L75 11Z",light)
        p("57 9Q69 46 40 95L101 98Q80 66 87 9Z",water)
        o(72,10,23,6,water)
        l("52 10Q54 14 63 14M84 13L90 11","b1f5de",3)
        l("68 24Q70 52 55 76M78 40l3 13","b1f5de",5)
        o(73,95,67,13,accent);o(70,94,43,9,"72e0ca")
        for(const [x,y] of [[22,90],[124,97],[46,102]])o(x,y,15,7,deep)
        break
    }
    case 3: // hydrant
        sides(()=>{
            r(15,38,43,35,shade,6);r(36,33,16,45,deep,5)
            r(38,33,9,38,trim,4);r(52,42,12,25,accent,4)
        })
        r(39,15,66,89,accent,8);r(47,32,8,54,"ff9172",4)
        p("37 29Q39 3 71 3Q104 4 107 29Z",accent)
        l("51 17l8 -5","ffecd0",6)
        for(const y of [23,91]){r(30,y,84,15,"b52e32",6);r(30,y-1,84,10,"fc6950",5)}
        d(72,64,21,"b52e32");d(72,58,21,trim);at(72,61,.28,()=>seal(t,deep))
        break
    case 4: // open milk carton
        p("34 33L50 9H93L114 31V106H34Z",accent)
        p("34 34L50 10H90L80 34Z",milk);p("80 34L91 12L114 31V106H80Z","77dada")
        r(50,2,44,11,accent,3);r(34,34,54,72,milk)
        p("34 79Q64 56 88 78V106H34Z",accent)
        at(62,60,.44,()=>seal(t,main));l("95 38V64M103 38V49",milk,4)
        o(35,100,26,8,white);d(18,88,4,white);d(126,79,6,white)
        break
    case 5: // Tesla coil
        r(59,10,26,85,deep,8);r(65,13,13,80,trim,4)
        for(let i=0;i<4;i++){
            const x=28+4*i,y=20+i*15
            r(x,y,144-2*x,15,main,7);r(x,y+9,144-2*x,6,shade,3)
            r(x+10,y+1,19,6,light,3)
        }
        o(72,16,54,12,main);o(72,11,54,11,light);o(72,6,30,4,white)
        r(18,81,108,27,shade,7)
        many(6,i=>r(29+i*15,86,9,10,i<4?light:accent,2))
        break
    case 6: // lava flow
        p("0 103Q33 74 42 13L103 11Q109 69 143 100L116 108H16Z","643342")
        p("12 99L42 65L52 22L83 38L58 53L64 63L41 97Z","a65141")
        p("36 22Q43 -6 99 5L112 26Q103 20 106 48Q103 67 95 51L85 28Q76 18 73 70Q63 86 60 68L57 34Q45 50 42 32Z",accent)
        o(73,13,35,7,"ffca3c");l("66 19V46M93 19L99 36","ffdf64",5)
        for(const x of [6,126])for(const a of [-32,32,12])leaf(x,107,.46,a,a>20?shade:main)
        break
    case 7: // gravity saucer
        o(72,40,47,37,shade);o(72,32,42,30,accent);o(71,27,32,25,light)
        d(69,29,18,deep);d(65,26,10,trim);d(69,23,4,white)
        p("4 65Q26 39 73 48Q125 39 140 65Q138 106 72 105Q11 106 4 65",shade)
        o(72,64,70,19,deep);o(72,57,61,13,main)
        for(let i=0;i<5;i++)o(20+26*i,71-2*Math.abs(i-2),7,5,i%2?trim:milk)
        o(72,98,36,9,accent);o(72,96,23,6,deep)
        break
    case 8: // scallop
        sides(()=>at(-2,33,.98,()=>plume(t)))
        for(let i=-3;i<=3;i++)at(72,92,1,()=>{
            p("-6 0L-15 -57Q-14 -88 0 -89Q19 -88 15 -57L6 0Z",i%2?light:milk)
            l("1 -19V-65","ffc353",3)
        },i*17)
        d(72,73,25,"81c6fa");d(72,68,22,white);d(64,58,8,light)
        o(72,93,61,13,main);o(72,89,55,9,light)
        break
    case 9: // cauldron
        for(const x of [29,115]){r(x-7,71,16,36,deep,5);d(x,35,23,null,deep,10)}
        p("20 25Q-3 100 72 96Q147 100 124 25",deep)
        p("27 27Q16 84 58 84L45 25Z",shade)
        o(72,26,59,18,deep);o(72,20,56,14,light)
        for(const x of [32,61,91,104])d(x,x%2?14:22,12,trim)
        l("31 23q20 41 22 3 M104 25q9 64 11 -2",light,9)
        at(74,62,.6,()=>seal(t,milk))
    }
}
module.exports={source}
