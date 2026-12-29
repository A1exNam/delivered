const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom,cloud}=require("./motifs.cjs")
const {sides,plume}=require("./stalls.cjs")

// The crown is the impact edge. Each head has its own attachment below it.
// The engine flexes their spines, trunks or arms separately.
function eye(x,y,rad,c="291b31",dx=-2){
    d(x,y,rad+3,white);d(x+dx,y,rad,c);d(x+dx-rad*.29,y-rad*.4,rad*.34,white)
}
function dragon(t){
    const {deep,accent,main,trim,light,shade}=t
    // A ribbon of mane curls back from the temples to the neck.
    p("63 39Q75 16 117 20L105 33Q133 31 141 21Q142 46 122 56L141 52Q136 73 111 78Q122 84 138 78Q126 109 88 110L66 130L42 106Z",shade)
    p("56 48Q95 23 125 40L108 54L129 55L105 72Q103 88 123 88Q107 107 81 96L55 120Z",main)
    for(const [x,y,a] of [[43,38,-24],[80,32,28]])at(x,y,.97,()=>{
        p("-8 6Q-15 -11 -3 -32L4 -16L18 -24L12 -7L23 0L6 10Z",trim)
        l("-3 -14L-2 2L8 -2",milk,3)
    },a)
    p("80 51Q111 31 123 43L97 73Z",accent)
    p("92 51L116 43L97 59Z","89edbb")
    p("19 71C14 17 70 15 89 47Q108 91 70 101L28 100Z",accent)
    p("29 54Q31 39 61 39Q90 50 86 83L58 85L41 63Z","48cc98")
    p("30 73Q62 65 87 76Q81 101 52 106L12 100Z",deep)
    p("22 93Q52 80 61 100L24 105Z","ff7780")
    p("5 92Q28 104 70 93Q46 128 11 109Q3 105 5 92",trim)
    p("17 107Q27 127 21 142Q45 137 44 115Q55 122 56 135Q73 116 59 102Z",main)
    p("6 81L16 100L25 79L48 82L58 95L66 75Z",milk)
    p("8 82Q-5 53 24 54L47 63L66 66Q62 88 8 82","7ee5ac")
    o(15,66,7,5,accent);o(33,69,5,4,accent)
    eye(54,50,12,deep,-3)
    p("26 31Q39 7 62 25Q75 39 91 24Q89 55 65 41L50 35Q32 37 26 31",main)
    l("35 26Q47 15 64 32",trim,5)
    l("42 78C103 40 77 110 127 93Q142 83 126 80",trim,4)
    d(124,80,4,trim)
    for(const [x,y] of [[87,75],[95,65],[85,87]])d(x,y,3,trim)
}
function elephant(t){
    const {deep,main,light,trim,accent}=t
    const hide="597e96",ear="32536c"
    // The trunk attaches to the lighter patch between the tusks.
    sides(()=>{
        p("11 35C25 7 73 8 71 60Q59 105 24 91Z",ear)
        p("26 44C43 20 65 17 63 58Q54 86 33 82Z","bb7781")
        r(9,88,31,53,ear,10);r(10,124,30,16,"a9c5cb",6)
        o(26,104,15,28,hide)
    })
    o(72,79,47,51,hide);o(72,59,38,53,"81a5b1")
    p("32 33Q72 4 112 33L72 71Z",accent)
    p("35 31Q72 6 109 31L72 55Z",trim)
    p("56 33L72 15L88 33L72 46Z",main)
    leaf(72,26,.42,0,accent)
    sides(()=>{
        eye(19,64,6,deep,0)
        p("9 81Q20 118 54 83Q46 115 20 110L7 101Z",milk)
    })
    o(72,78,13,9,hide)
}
function dog(t){
    const brown="9b482b",fur="f3a448"
    sides(()=>{
        p("6 31Q42 -13 62 4L58 63Z",brown)
        p("20 29L54 11L48 48Z","ff8973")
    })
    p("37 118Q4 101 14 63Q18 20 72 8Q128 17 130 75Q139 101 106 119Z",fur)
    p("62 15Q70 5 81 15Q71 50 97 70L47 70Q74 39 62 15",milk)
    o(72,92,55,33,milk)
    sides(()=>{eye(28,58,9,t.deep,1);l("21 38L32 35",brown,5)})
    p("42 92Q73 108 102 92Q94 127 72 131Q47 124 42 92",t.deep)
    p("57 108Q72 102 87 108V125A15 15 0 0 1 57 125Z","f36675")
    l("72 108v10","b72a50",3)
    o(50,84,24,15,white);o(94,84,24,15,white)
    p("55 73Q55 64 72 65Q89 65 89 73Q72 100 55 73",t.deep)
    l("63 71l7 -1","93d7ec",3)
    sides(()=>{d(28,85,2,brown);d(38,80,2,brown)})
}
function cat(t){
    const fur="ffae55",stripe="c26136"
    p("22 55L21 6Q21 -2 29 1L58 24H85L117 1Q125 -2 124 8L122 51C142 123 10 126 22 55",fur)
    sides(()=>{
        p("27 31L44 13L44 41Z","f77c74")
        l("8 29L6 38M27 27L21 37",stripe,5)
        l("37 71l32 -5 M39 77l29 9",t.deep,3)
        eye(23,57,10,t.deep,1)
    })
    o(72,81,31,17,milk)
    p("64 71h16l-8 9Z",t.deep)
    l("57 82q8 11 15 -2q9 13 16 1",t.deep,3)
    sides(()=>{
        o(38,109,20,30,fur)
        o(40,117,20,23,milk)
        l("32 117v8M46 117v8","ebb895",3)
    })
    r(50,101,44,10,t.accent,5);d(72,117,11,t.trim);l("68 118h8M72 118v8",t.shade,3)
}
function claw(t){
    const {main,trim,light,shade,deep,accent}=t
    r(39,81,66,52,shade,12);r(48,99,48,41,deep,8)
    for(const x of [51,69,86])r(x,106,7,24,light,3)
    r(13,17,114,83,deep,26);r(18,18,104,74,main,19)
    for(let i=0;i<4;i++)at(9+i*30,i===1?2:6,1,()=>{
        r(0,0,30,51,deep,9);r(3,-1,24,45,white,8);r(7,8,16,6,"71b6d6",3)
        r(3,27,24,14,"c0e0ec",5)
    })
    r(74,49,66,33,deep,13);r(80,51,57,24,trim,11);l("106 56v14",accent,5)
    r(27,59,37,17,deep,5);r(33,64,24,6,light,3)
    r(25,88,95,16,deep,6);r(26,89,92,8,trim,4)
}
function saur(t){
    const {deep,main,light,trim}=t
    for(const [x,y,a] of [[55,42,-20],[84,38,14],[109,54,46],[115,78,89]])at(x,y,1,()=>{
        p("-17 2Q-8 -31 0 -36Q19 -18 13 0Z",t.accent)
    },a)
    p("60 98Q82 117 77 140H127Q109 119 122 73Q124 30 85 22Q43 10 27 59L11 72Q-9 85 20 104Z",t.shade)
    p("70 92Q98 111 92 141H119Q108 107 117 76Q122 36 83 25Q41 13 35 65Z",main)
    p("13 89Q81 70 100 141H83L65 118L32 116Z",light)
    o(40,84,38,31,light)
    eye(66,53,13,deep,-3)
    l("15 91Q45 111 78 79",deep,5)
    p("35 99L46 99L43 110Z",white)
    for(const x of [18,34])o(x,74,4,6,t.shade)
    for(const [x,y] of [[94,63],[101,77],[86,69]])d(x,y,4,trim)
}
function visitor(t){
    const {deep,main,light,trim,accent,shade}=t
    p("23 69C12 17 47 0 72 0Q126 1 122 55L141 83Q122 103 102 87Q71 114 43 90Q22 109 3 82Z",main)
    p("36 62Q25 7 76 5Q112 9 111 49L127 76Q110 88 98 72Q75 103 40 78L23 85Z",accent)
    d(72,48,34,deep);d(72,47,29,milk);d(63,46,22,trim);d(61,48,16,deep)
    d(54,38,7,white);d(68,53,3,white)
    for(const [x,y] of [[35,33],[104,22],[116,60]])d(x,y,4,light)
    sides(()=>{
        l("35 86Q7 127 49 127Q70 126 60 108",shade,17)
        l("34 85Q16 113 40 121",light,5);d(58,107,9,trim)
    })
    p("51 81Q68 90 91 80Q74 120 51 81",deep)
    p("61 84l12 1 -8 9 M81 84l7 -1 -4 9",milk)
}
function zephyr(t){
    const {deep,light,main}=t
    o(72,12,44,9,null,main,6)
    p("43 122C4 139 -10 95 19 75Q7 42 46 45Q63 7 93 30Q127 19 124 71Q158 77 133 119Z","8ab8eb")
    p("6 92Q3 70 29 71Q14 39 49 42Q63 11 93 29Q130 30 119 64C153 75 136 119 104 108Q36 134 6 92",white)
    l("25 70q12 -10 20 1 M65 70q9 -12 23 -6",deep,5)
    o(50,88,7,9,deep);o(90,85,11,6,"ffb18e")
    l("42 92C-2 99 32 137 14 140M50 99Q50 118 69 117Q88 117 81 106","54b5da",6)
    glint(107,41,27,main)
}
function devil(t){
    const {main,deep,trim,light,shade}=t
    sides(()=>{
        p("22 28Q49 36 66 0Q70 60 29 67Z",trim)
        p("38 32Q53 28 59 21L54 39Z",milk)
    })
    p("16 70Q7 14 75 3Q130 11 127 68L136 99L113 95Q93 132 72 141L29 98L5 104Z",deep)
    p("27 58Q23 19 74 9Q120 17 118 64L97 107L72 127L39 108Z",main)
    sides(()=>{
        p("6 54L45 37Q48 73 12 70Z",trim)
        o(24,56,4,9,deep);l("9 51L47 29",deep,8)
    })
    p("30 78Q62 96 114 77Q97 138 72 115Q44 132 30 78Z",deep)
    p("36 81L54 85L46 102ZM88 86L108 80L99 102Z",white)
    at(72,26,.32,()=>seal(t))
}
const cast=[null,dragon,elephant,dog,cat,claw,saur,visitor,zephyr,devil]
module.exports={draw:t=>cast[t.n](t),eye,dragon,dog,cat,saur,visitor,zephyr}
