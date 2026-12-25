// One drawing for the street, garage and thumbnails. Origin (126,114)
// lies midway between the axles. The lift seats at y=16 on all three.
const {art,cell,rect,oval,dot,path,line,at,group,many,glint,
    ink,teal,sea,mint,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
const glass="295572", lime="a2de43", pine="168562", leaf="4cbd54",
    grape="4d2e96", violet="8459ec", aqua="54f4ec", midnight="24224f", ice="d5fffa"
function arches(rim,w){
    for(const x of [52,200]){
        path(x-27+" 114a27 27 0 0 1 54 0",ink)
        line(x-27+" 112a27 27 0 0 1 54 0",rim,w)
    }
}
function surf(){
    // A long cream camper with a wraparound screen and whitewall tyres.
    path("9 92V49Q9 15 46 15H182Q206 15 216 36L238 74Q243 81 243 97V105Q243 115 232 115H22Q9 115 9 101Z",teal)
    path("9 86V49Q9 15 46 15H182Q206 15 216 36L238 74Q243 81 243 97V105H9Z","17b7a9")
    path("9 68V49Q9 15 46 15H182Q206 15 216 36L235 70C208 56 194 82 164 83C121 85 115 66 66 69Z",milk)
    path("13 36Q21 14 46 14H183Q201 14 210 27H55Q27 27 13 36",white)
    line("26 27Q33 24 53 24H198",gold,4)
    for(const x of [20,64,108]){
        rect(x,33,38,29,glass,7,ink,3)
        path((x+4)+" 51v-11q0 -4 5 -4h25v4z","41809a")
        line((x+8)+" 50l11 -12m-5 15l11 -12","65a8b7",2)
    }
    path("154 65V38Q154 31 162 31H195Q202 31 206 39L221 64Q206 59 187 70Q154 85 154 65",ink)
    path("160 66V37H194L209 58L172 69Z",glass)
    path("196 34L203 39L214 58H206Z",mint)
    path("11 87C85 65 93 98 144 88Q126 84 130 79C153 94 176 85 196 78Q166 101 125 96C75 89 51 84 11 91",mint)
    rect(5,101,242,11,"cce6dc",5)
    rect(4,100,244,6,milk,3)
    arches(milk,5)
    rect(232,76,10,19,ink,5)
    rect(235,77,8,15,sun,4)
    rect(238,78,6,9,white,3)
    rect(8,73,9,21,red,4)
    rect(8,73,9,8,gold,3)
    rect(157,78,13,4,teal,2)
    rect(217,51,13,14,ink,5)
    line("211 68h9v-9",ink,3)
    // Straps on the side rack wrap around a sunset longboard.
    at(23,66,1,()=>{
        path("5 -7L2 -20Q10 -21 19 -8Z",tomato)
        path("2 -8C35 -14 99 -14 123 0C99 13 38 14 2 8Z",tomato,milk,3)
        path("4 1H119Q88 12 4 7Z",orange)
        line("5 0H120",sun,3)
        path("29 -11L40 10H47L36 -11ZM43 -11L54 11H57L46 -11Z",milk)
        for(const x of [21,91]){
            line(x+" -13v26",ink,5)
            rect(x-3,9,6,5,gold,1)
        }
    },-5)
    line("87 102h45m6 0h19",teal,3)
}
function dino(){
    // Tail, three sunlit plates, cream belly and a very toothy grin.
    path("52 105Q14 104 3 49Q0 37 10 46Q26 61 53 56Z",leaf)
    path("10 62Q20 78 48 77L44 100Q22 96 10 62",lime)
    for(const [x,y,a] of [[36,67,-56],[45,43,-35],[71,26,-13],[99,27,5]]){
        at(x,y,1,()=>{
            path("-17 7Q-12 -6 -5 -20Q1 -29 7 -17L17 5Z",orange)
            path("-16 6Q-10 -10 -4 -21Q0 -25 2 -22L3 1Z",gold)
        },a)
    }
    path("28 99V76Q34 16 90 15H182Q211 14 221 45L240 60V98Q240 114 218 114H40Z",leaf)
    path("34 61Q42 15 90 15H182Q211 14 221 45L240 60V94Q227 97 202 87Q146 76 81 88Q52 91 34 61",lime)
    path("39 46Q57 13 90 14H181Q196 14 206 24H83Q61 24 39 46","d0f675")
    path("65 104Q95 74 157 81L210 74L238 81Q243 97 220 106L158 115H75Z","ffdf82")
    for(const x of [92,113,134,155])line(x+" 92l-4 18","f3b35b",5)
    for(const [x,y,r] of [[52,55,7],[59,73,5],[74,47,10],[82,66,5],[23,68,4]]){
        dot(x,y,r,"28ad5c")
        oval(x-1,y-2,r*.76,r*.65,"45c464")
    }
    // Deep round cabin. The driver's head stays clear of the jaws.
    rect(101,27,64,54,pine,23)
    rect(106,29,56,48,ink,20)
    rect(111,33,47,40,glass,15)
    line("103 61Q105 80 129 80H148",pine,5)
    rect(108,80,14,4,pine,2)
    oval(196,41,17,18,white)
    oval(201,42,10,13,ink)
    dot(204,37,3.8,white)
    line("179 30q6 -8 16 -9",pine,3.5)
    path("174 62Q194 70 245 65V76Q231 99 193 84Q183 80 174 62",ink)
    path("189 80Q207 69 227 85Q211 91 189 80",tomato)
    for(const x of [182,198,214,230])path(x+" 66l8 13q1 2 3 -1l4 -12z",milk)
    path("171 63Q188 68 202 51Q210 43 233 44Q250 45 250 62Q250 70 240 70H198Q180 70 171 63",lime)
    line("211 51Q222 46 236 49","d0f675",4)
    for(const x of [228,240])oval(x,59,3.5,4.5,pine)
    line("174 62q0 12 13 16",ink,3)
    oval(177,54,8,4,"ff9971")
    rect(17,103,219,11,pine,5)
    arches(pine,9)
    arches(leaf,4)
    rect(18,86,12,16,red,4)
    rect(18,86,12,6,gold,3)
    at(52,84,1,()=>{
        for(const x of [-12,0,12])path(x+" -3q-2 -8 6 -8l3 9z",milk)
    })
}
function rocket(){
    // Tall swept stabiliser behind a low bubble canopy.
    path("38 88L10 9Q9 2 19 6Q66 18 105 63Z",grape)
    path("22 15Q57 30 88 61L42 70Z",violet)
    path("16 27L10 9Q9 2 19 6Q34 10 54 24L61 40L42 30Z",gold)
    path("7 82L36 91L79 95L19 109Z",orange)
    path("15 78L68 88L13 98Z",gold)
    path("14 55H56V92H14Q7 74 14 55",midnight)
    line("21 60Q18 71 21 86",aqua,5)
    line("30 60Q27 71 30 86","6f5dd7",4)
    path("52 111Q28 99 32 71Q38 35 87 27L118 15H181Q207 18 226 55L234 66Q243 72 246 81Q243 110 196 114H60Z",grape)
    path("35 62Q47 27 96 24L114 16H178Q203 15 226 55L231 65Q208 58 175 78Q100 106 33 75Z",violet)
    path("99 21L109 13H177Q203 11 225 55Q209 28 174 22Z","c6b8ff")
    path("139 67Q132 65 134 54L142 32Q144 23 157 23H177Q200 24 217 56C184 56 174 76 139 67",midnight)
    path("141 63Q137 62 140 53L147 33Q148 28 158 28H177Q195 28 209 52C182 52 166 69 141 63","168fb0")
    path("183 29Q198 33 209 52L193 54Z",aqua)
    line("185 34l9 15",ice,3)
    path("34 79C105 114 195 50 231 61Q239 64 244 73C192 60 136 120 34 86Z",aqua)
    path("32 81C120 112 209 41 240 70C200 58 108 118 32 81",white)
    path("147 96Q200 63 237 73Q253 77 248 87Q242 102 215 107Q193 72 147 96",milk)
    path("229 74Q256 70 248 88L237 98Z",gold)
    line("235 78l6 8",white,4)
    rect(53,102,146,12,midnight,6)
    rect(87,102,78,6,violet,3)
    for(const x of [98,111,124,137,150])line(x+" 105l3 -4",ice,3)
    arches(midnight,7)
    arches("c0aff8",3)
    path("90 68L23 43Q14 39 15 48L23 61L69 74Z",orange)
    path("81 63L23 43Q14 39 15 48L19 54Z",gold)
    // Saturn badge, with a continuous ring in front of the planet.
    at(96,57,1,()=>{
        oval(0,0,31,8,null,milk,3)
        dot(0,0,19,gold)
        path("-17 8Q0 15 19 -1Q14 25 -8 17Z",orange)
        line("-31 0C-30 11 28 11 31 0",milk,4)
        line("-7 -11q6 -5 13 -1",sun,4)
    },-21)
    glint(66,39,12,white)
    glint(125,69,11,aqua)
    dot(75,74,2.4,white)
}
function hub(i){
    const c=[tomato,lime,aqua][i]
    dot(24,24,23,i===2?midnight:ink)
    if(i===1){
        many(12,j=>group("rotate("+j*30+" 24 24)",()=>rect(20,.4,8,5,"394f60",1)))
        dot(24,24,15,"5a7272")
        dot(24,24,12,gold)
        many(6,j=>group("rotate("+j*60+" 24 24)",()=>dot(24,16,2,ink)))
        dot(24,24,5,pine)
    }else if(i===0){
        dot(24,24,17.5,milk)
        dot(24,24,11.5,teal)
        dot(24,24,8,"c7ebe6")
        dot(24,24,5,c)
        dot(22,22,1.5,milk)
    }else{
        dot(24,24,18,grape,c,2)
        many(6,j=>group("rotate("+j*60+" 24 24)",()=>path("22 22L20 9Q23 7 28 10L25 20Z","ad9cf9")))
        dot(24,24,9,midnight)
        dot(24,24,6,c)
        dot(24,24,3,white)
    }
}
function jet(){
    path("64 4Q51 -2 9 2L22 7L0 14L18 17L4 25Q46 29 64 22Z","1ecff0")
    path("64 7Q41 4 22 5L35 11L13 13L38 17L26 21Q54 23 64 19Z",aqua)
    path("64 9Q45 9 32 13L64 17Z",white)
}
// Shared impact parts. Leave a gap between the bent headlamp and bumper
// so the colour of the body underneath still shows through.
function crumple(){
    path("1 11L14 12L9 1L26 10L32 4L42 18L47 15L46 31L54 43L48 54L28 50L23 38L11 33L17 23L6 24L12 17Z",ink)
    path("14 6L23 12L19 15L35 25L14 18L20 13Z","afd2dc")
    path("28 11L35 8L43 22L39 26Z","7096af")
    line("30 35L42 33L36 42L53 50","84b4c6",4)
    at(46,27,1,()=>{
        rect(-10,-11,19,22,ink,6)
        rect(-6,-9,14,17,orange,5)
        rect(-4,-9,12,12,sun,5)
        path("1 -8L-1 -3L4 -1L0 5L1 0L-4 -1Z",ink)
    },-30)
    path("19 39L38 44L43 37L61 49L56 61L46 53L40 58L24 53Z",ink)
    path("19 38L38 44L43 37L61 49L58 56L45 47L40 52L22 46Z","89a5bb")
    line("20 39L38 45L43 38L60 49",ice,3)
    dot(53,49,2,ink)
}
function smoke(){
    path("20 66C0 65 -4 38 14 31C8 13 30 1 43 12C59 0 78 19 70 34C90 44 77 69 60 65Q44 80 20 66","41546c")
    path("13 56C1 52 1 35 14 31C8 13 30 1 43 12C59 0 78 19 70 34C84 40 77 61 63 58C70 49 59 42 54 46C52 60 36 67 26 56C30 48 18 48 13 56","647c90")
    path("15 35C7 17 26 1 43 12C56 2 72 16 70 27C63 20 54 23 51 31C43 23 33 25 30 34C26 30 19 30 15 35","93a9b8")
    line("21 22Q27 14 35 18","c5d4dd",4)
}
function flash(){
    path("5 37L29 32L17 5L41 22L51 1L56 26L84 13L67 41L87 52L63 55L71 84L48 65L27 85L30 60L1 67L21 48Z",orange)
    path("12 40L33 35L24 14L43 29L50 12L54 33L76 20L61 42L76 50L56 52L66 74L47 60L32 77L35 54L12 62L29 47Z",sun)
    path("32 25L45 38L60 30L55 44L65 49L49 51L42 64L39 49L24 44L38 41Z",milk)
}
function nut(){
    path("1 9L5 2L14 2L19 10L14 18L6 18Z",ink)
    path("1 8L5 1L14 1L19 8L14 15L6 15Z","8aa7bb")
    line("3 8L6 2H13","def9fc",2)
    dot(10,8,4,ink)
}
art("pier/fleet",320,512,()=>{
    for(const [i,draw] of [surf,dino,rocket].entries()){
        cell(4,4+140*i,252,132,252,132,draw)
        cell(264,4+140*i,48,48,48,48,()=>hub(i))
    }
    cell(264,344,52,26,64,26,jet)
    cell(4,424,64,64,64,64,crumple)
    cell(76,424,80,76,80,76,smoke)
    cell(164,420,88,88,88,88,flash)
    cell(264,424,20,20,20,20,nut)
},[1280,2048])
