// Painted facades. No dark openings, ledges or collision silhouettes.
const {art,rect,oval,dot,path,line,at,group,many,cell,glint,ink,marine,teal,sea,mint,
    tomato,gold,orange,milk,white,pink,blue,plum,red,sun}=require("./draw.cjs")
const coral="db5452",leaf="117f76",ocean="206884",cream="fff2c7", butter="ffe7a0"
function sprig(x,y,z,angle){
    at(x,y,z,()=>{
        path("0 0Q-5 -53 72 -64Q62 0 0 0Z",leaf)
        path("0 0Q36 -42 72 -64Q62 0 0 0Z",teal)
        line("1 0L45 -39",mint,3)
    },angle)
}
function daisy(x,y,z){
    at(x,y,z,()=>{
        many(7,i=>at(0,0,1,()=>oval(0,16,10,16,cream),i*360/7))
        dot(0,0,10,orange)
    })
}
function bird(x,y,z,c=milk){
    at(x,y,z,()=>line("-23 -6Q-9 -9 0 4Q8 -9 23 -6",c,5))
}
function groves(){
    for(const [x,y,a,z] of [[48,104,-3,.74],[89,97,145,.9],[131,99,-53,.83],
        [270,83,-8,1.08],[279,82,52,1.08],[250,89,95,.65],[299,90,90,.63]])sprig(x,y,z,a)
    dot(123,94,63,"ec693c");dot(123,94,54,gold)
    path("96 58Q104 50 119 50",null,butter,9)
    sprig(135,41,.79,30)
    at(203,114,1,()=>{
        dot(0,0,59,orange);dot(0,0,52,cream)
        many(8,i=>at(0,0,1,()=>path("3 -9L3 -45Q18 -45 28 -34Z",i%2?gold:orange),i*45))
        dot(0,0,7,sun)
    })
    daisy(277,64,.91);daisy(53,73,.56);daisy(305,121,.68)
}
function sunset(){
    dot(172,89,78,"ef7961");dot(172,89,64,gold)
    line("32 81H94 M65 67H114 M243 58H296 M283 48H327",butter,7)
    bird(111,38,1.1,ocean);bird(154,22,.58,ocean);bird(288,80,.72,ocean)
    path("24 116Q74 55 173 109Q269 156 347 94Q301 185 157 143T24 116Z",teal)
    path("11 133Q82 91 169 130Q238 159 323 128Q262 197 127 151Q44 120 11 133Z",mint)
    path("127 112Q155 98 175 78Q190 61 226 71Q178 70 203 116Z",ocean)
    path("76 120Q115 93 164 112Q233 149 304 123",null,milk,6)
    glint(215,92,25,cream);glint(228,71,13,cream)
}
function coffee(){
    sprig(104,116,.93,-65);sprig(92,126,.86,191)
    sprig(267,128,.94,18);sprig(247,102,.68,-17)
    oval(170,148,114,18,coral)
    oval(170,143,99,13,cream)
    oval(246,90,34,27,null,milk,13)
    path("85 70H249Q244 149 168 149T85 70Z",milk)
    path("85 68H249Q246 110 221 129Q116 122 85 68Z",cream)
    oval(167,70,82,23,milk)
    oval(167,70,70,17,"8e4d44")
    path("167 82Q115 62 146 59Q157 58 167 66Q194 51 203 65Q200 73 167 82Z",butter)
    for(const x of [136,165,194])at(x,41,1,()=>line("0 0Q10 -7 0 -15T1 -32",milk,6))
    for(const [x,y,a] of [[45,48,21],[70,92,-42],[289,37,-31],[302,103,71]])at(x,y,.8,()=>{
        oval(0,0,14,23,"95493f");line("0 -22Q-7 -16 0 0T0 22",cream,3)
    },a)
    daisy(300,127,.77);daisy(32,99,.58)
}
function shoal(){
    for(const [x,y,z,c] of [[111,87,1.03,ocean],[242,49,.78,teal],[278,131,.73,coral]]){
        at(x,y,z,()=>{
            path("-41 0Q18 -82 79 -2Q19 81 -41 0L-88 38Q-75 -1 -88 -37Z",c)
            path("-13 -27Q4 -40 18 -38L-15 24Q-24 18 -29 12Z",mint)
            path("36 -33L49 -26L13 36L-1 32Z",cream)
            dot(55,-7,7,cream);dot(57,-7,3.8,ocean)
        })
    }
    for(const [x,y,r] of [[91,28,8],[110,11,4],[331,85,11],[342,60,6],[186,135,9],[48,155,6]])
        dot(x,y,r,null,milk,4)
    line("15 31q9 -8 18 0t18 0t18 0 M103 152q9 -8 18 0t18 0t18 0",cream,5)
}
function sails(){
    dot(212,81,69,gold)
    bird(55,78,.97,ocean);bird(103,46,.65,ocean);bird(291,29,1.1,ocean)
    path("110 123L275 111L241 145H140Z",ocean)
    path("179 13L179 106H102Z",milk)
    path("188 12Q242 42 264 99L188 105Z",coral)
    path("188 35Q228 55 247 73L255 85L188 76Z",cream)
    line("183 15V117",teal,5)
    path("182 15H149L182 2Z",coral)
    line("37 144Q56 129 75 144T113 144T151 144T189 144T227 144T265 144T303 144T341 144",teal,12)
    line("75 164Q94 149 113 164T151 164T189 164T227 164T265 164",cream,5)
}
function meadow(){
    for(const [x,y,z,angle] of [[37,139,.83,-46],[57,139,1.1,8],[104,149,.9,64],[222,126,.83,-25],[283,124,.95,6],[267,94,.84,145]])sprig(x,y,z,angle)
    daisy(122,100,1.4);daisy(244,111,1.48);daisy(300,65,.93);daisy(57,66,.68)
    for(const [x,y,z] of [[179,56,.98],[324,125,.53]]){
        at(x,y,z,()=>{
            path("0 0Q-10 -52 -49 -42Q-62 -14 -31 2Q-53 40 -27 43Q-11 45 0 9Q14 45 27 43Q58 39 31 2Q62 -14 49 -42Q10 -52 0 0Z",coral)
            oval(-29,-19,9,11,butter);oval(29,-19,9,11,butter)
            line("0 -7V17 M-12 -21L0 -9L12 -21",ocean,5)
        },-13)
    }
}
// Two painted flourishes frame a different emblem on each single-decker.
function coach(){
    for(const dir of [1,-1])group("translate("+(dir===1?0:432)+" 0) scale("+dir+" 1)",()=>{
        path("5 29Q57 12 89 32T143 44Q104 56 70 36T5 29Z",cream)
        path("8 41Q43 24 77 44T139 55Q94 69 60 49T8 41Z",gold)
        bird(102,17,.62,cream)
        bird(129,9,.32,butter)
    })
}
art("pier/murals",1480,1490,()=>{
    [groves,sunset,coffee,shoal,sails,meadow].forEach((fn,i)=>
        cell(10+i%2*740,10+Math.floor(i/2)*380,720,360,360,180,fn))
    cell(10,1150,1440,72,640,32,()=>many(16,i=>at(i*40+20,16,1,()=>{
        path("-19 0L0 -15L19 0L0 15Z",i%2?cream:teal)
        dot(0,0,6,i%2?coral:mint)
    })))
    cell(10,1240,1440,240,432,72,coach)
},[1480,1490])
