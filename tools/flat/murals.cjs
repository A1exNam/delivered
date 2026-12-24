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
    // A lemon, blossom and slice. Both sprays curve back into the panel.
    for(const [x,y,a,z] of [[85,99,-87,.88],[92,93,159,.83],[99,101,132,.72],
        [247,84,-10,.99],[261,79,49,.92],[259,91,93,.92],[237,95,115,.69]])sprig(x,y,z,a)
    path("152 60Q162 13 209 11Q204 55 152 60Z",teal)
    path("158 51Q188 11 222 26Q199 60 158 51Z","53a868")
    line("151 56Q176 40 202 33",cream,3)
    path("67 117C45 64 92 31 130 44Q154 48 164 37Q178 36 178 54C203 97 158 153 104 147Q86 146 77 153Q62 155 67 137Z","ef892d")
    path("68 114C52 66 96 33 132 45Q155 48 167 39C207 82 155 143 104 137Q73 133 68 114Z","ffd340")
    line("82 90Q87 66 117 61",cream,8)
    for(const [x,y] of [[87,117],[96,112],[99,123],[108,115],[127,59]])dot(x,y,3.3,"ffac25")
    at(203,109,1,()=>{
        dot(0,0,60,"ef8836");dot(0,0,55,sun);dot(0,0,49,cream)
        many(8,i=>at(0,0,1,()=>{
            path("3 -11L3 -39Q3 -45 11 -43Q18 -42 25 -37Q30 -34 26 -30L8 -9Q3 -5 3 -11Z",i%2?"ffbf27":"ff9e26")
            path("8 -33Q11 -40 16 -36L10 -27Z",butter)
        },i*45-9))
        dot(0,0,6,sun)
    })
    daisy(277,63,.89);daisy(49,92,.71);daisy(298,122,.64)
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
    sprig(104,116,.93,-65);sprig(92,120,.82,191)
    sprig(267,128,.94,18);sprig(247,102,.68,-17)
    oval(170,149,102,18,coral)
    oval(170,144,93,13,cream)
    oval(170,143,69,8,"eb9750")
    oval(240,94,29,25,null,"ffdb96",14)
    oval(241,90,29,25,null,milk,11)
    rect(133,131,75,16,milk,7)
    path("99 67H237C236 122 210 141 168 141S100 123 99 67Z","ffd78e")
    path("99 67H230Q221 128 181 137Q103 142 99 67Z",milk)
    path("100 68H230Q217 111 195 118Q123 124 100 68Z",cream)
    oval(168,67,69,26,milk)
    oval(168,68,60,19,"8e4d44")
    path("168 81Q124 63 150 58Q159 57 168 65Q189 50 198 64Q199 70 168 81Z",cream)
    for(const x of [145,168,191])at(x,35,1,()=>line("0 0Q8 -6 0 -12T1 -24",milk,5))
    for(const [x,y,a] of [[45,48,21],[70,92,-42],[289,37,-31],[302,103,71]])at(x,y,.8,()=>{
        oval(0,0,14,23,"95493f");line("0 -22Q-7 -16 0 0T0 22",cream,3)
    },a)
    daisy(300,127,.77);daisy(32,99,.58)
}
function shoal(){
    for(const [x,y,z,c] of [[111,87,1.03,ocean],[242,51,.77,teal],[278,131,.73,coral]]){
        at(x,y,z,()=>{
            path("-19 -17Q-22 -49 22 -47L34 -24Z M1 22Q-9 53 24 48L42 25Z",c)
            path("-41 0C-11 -50 48 -54 79 -2C50 49 -6 50 -41 0Q-51 26 -85 32Q-75 -1 -85 -33Q-51 -28 -41 0Z",c)
            path("-17 -23Q-6 -33 7 -35Q-5 -3 8 35Q-7 32 -17 23Q-28 -1 -17 -23Z",mint)
            path("21 -36Q35 -36 43 -31Q32 -3 43 29Q32 37 21 36Q10 -3 21 -36Z",cream)
            path("21 4Q-4 -5 -8 15Q11 20 21 4Z",teal)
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
    path("97 117Q198 122 285 103L254 139Q220 161 141 143Z",ocean)
    path("97 117Q201 119 285 103L275 114Q210 128 110 126Z",coral)
    for(const x of [165,195,225,255])dot(x,138-(x-165)*.08,4,cream)
    path("176 16L176 107Q132 99 97 109Q142 75 176 16Z",milk)
    path("176 16Q161 68 110 103Q148 66 176 16Z",butter)
    path("188 12Q242 42 264 99L188 105Z",coral)
    path("188 35Q228 55 247 73L255 85L188 76Z",cream)
    line("183 15V117",teal,5)
    path("182 19Q161 22 143 17Q162 14 182 8Z",coral)
    line("37 144Q56 129 75 144T113 144T151 144T189 144T227 144T265 144T303 144T341 144",teal,12)
    line("75 164Q94 149 113 164T151 164T189 164T227 164T265 164",cream,5)
}
function meadow(){
    for(const [x,y,z,angle] of [[37,139,.83,-46],[57,139,1.1,8],[97,136,.86,63],[222,126,.83,-25],[276,124,.87,6],[267,94,.76,145]])sprig(x,y,z,angle)
    daisy(122,100,1.4);daisy(244,111,1.48);daisy(300,65,.93);daisy(57,66,.68)
    for(const [x,y,z] of [[179,63,.94],[320,124,.53]]){
        at(x,y,z,()=>{
            path("0 0Q-10 -52 -49 -42Q-62 -14 -31 2Q-53 40 -27 43Q-11 45 0 9Q14 45 27 43Q58 39 31 2Q62 -14 49 -42Q10 -52 0 0Z",coral)
            oval(-29,-19,9,11,butter);oval(29,-19,9,11,butter)
            path("-8 15Q-22 8 -32 21Q-19 38 -8 15Z M8 15Q22 8 32 21Q19 38 8 15Z","f79866")
            line("0 -7V17 M-12 -21L0 -9L12 -21",ocean,5)
            dot(-12,-21,4,ocean);dot(12,-21,4,ocean)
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

// Even at half resolution, every leaf and petal must clear its atlas cell.
if(process.argv[2]==="--check"){
    require("sharp")("art/pier/murals.png").extractChannel("alpha").raw().toBuffer().then(alpha=>{
        for(let i=0;i<6;i++){
            const start=10+i%2*740+(10+Math.floor(i/2)*380)*1480
            for(let y=0;y<360;y++)for(let x=0;x<720;x++){
                if(x>=6 && x<714 && y>=6 && y<354)continue
                if(alpha[start+y*1480+x])throw Error("Cropped facade painting "+i)
            }
        }
    })
}
