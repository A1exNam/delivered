// Original cutout artwork. Run from the project root with Node and Inkscape 1.4.
// Pass a key pattern to render a subset. Outputs replace the specified sprites.
const {readFileSync,writeFileSync} = require("node:fs")
const {execFileSync} = require("node:child_process")

const files = new Map(readFileSync("docs/ART_MANIFEST.csv","utf8").trim().split("\n").slice(1).map(line=>{
    const [key,,w,h]=line.split(",")
    return [key,[Number(w),Number(h)]]
}))
const extra={ "coast/trim":[512,256],"coast/flowers":[320,150],"coast/gull":[144,65],"coast/haze":[320,320],"coast/shadow":[380,76],"coast/palm":[350,620],"coast/star":[192,192],"coast/ring":[200,200],"coast/rail":[550,170],"coast/pot":[120,162],"coast/burst":[300,300] }
const filter=process.argv[2]
let out="",defs="",colors={}
const N="243250",ink="282545",brown="7f3642",C="fff4d5",W="ffffff",R="fc5445",Y="ffd64c",T="138e9c",P="f98094",cream="fff9ed"
const color=c=>c=="none"||c.startsWith("url")?c:"#"+c
function grad(...cs){
    const list=cs.join()
    if(colors[list])return colors[list]
    const id="g"+Object.keys(colors).length
    defs+=`<linearGradient id="${id}" x1="0" x2="0" y1="0" y2="1">${cs.map((c,i)=>`<stop offset="${i/(cs.length-1)}" stop-color="${color(c)}"/>`).join("")}</linearGradient>`
    colors[list]=`url(#${id})`
    return colors[list]
}
const attr=(c,k,s)=>`fill="${color(c)}" stroke="${s?color(k):"none"}" stroke-width="${s||0}"`
const box=(x,y,w,h,c,r=0,k=N,s=0)=>out+=`<rect x="${x}" y="${y}" width="${w}" height="${h}" rx="${r}" ${attr(c,k,s)}/>`
const oval=(x,y,w,h,c,k=N,s=0)=>out+=`<ellipse cx="${x}" cy="${y}" rx="${w}" ry="${h}" ${attr(c,k,s)}/>`
const dot=(x,y,r,c,k=N,s=0)=>oval(x,y,r,r,c,k,s)
const path=(d,c,k=N,s=0)=>out+=`<path d="M${d}" ${attr(c,k,s)}/>`
const line=(d,c,w)=>path(d,"none",c,w)
const group=(t,fn,a=1)=>{out+=`<g transform="${t}" opacity="${a}">`;fn();out+="</g>"}
const place=(x,y,size,fn,angle=0)=>group(`translate(${x} ${y}) rotate(${angle}) scale(${size}) translate(-50 -50)`,fn)
const opacity=(a,fn)=>group("",fn,a)
function star(x,y,r,c=Y,n=5,q=.55,k=N,s=0){
    const coords=Array.from({length:n*2},(_,i)=>[x+r*Math.sin(i*Math.PI/n)*(i%2?q:1),y-r*Math.cos(i*Math.PI/n)*(i%2?q:1)])
    path(coords.map(p=>p.join(" ")).join("L")+"Z",c,k,s)
}
function heart(c,k=N,s=0){path("50 89C29 75 6 56 7 33C8 10 35 4 50 26C65 4 92 10 93 33C94 56 71 75 50 89Z",c,k,s)}
function rays(x,y,n,r,fn){
    for(let i=0;i<n;i++)group(`translate(${x} ${y}) rotate(${360*i/n}) translate(0 ${-r})`,fn)
}
function paint(key,fn,w=100,h=100) {
    if(filter&&!key.match(filter))return
    const [width,height]=extra[key]||files.get(key)
    out="";defs="";colors={}
    fn(key.split("/").pop())
    if(!out)return
    const input=`<svg xmlns="http://www.w3.org/2000/svg" width="${width}" height="${height}" viewBox="0 0 ${w} ${h}" preserveAspectRatio="none" stroke-linecap="round" stroke-linejoin="round"><defs>${defs}</defs>${out}</svg>`
    const src=`art/${key}.png`
    const file=execFileSync("inkscape",["--pipe","--export-type=png","--export-filename=-"],{input})
    writeFileSync(src,file)
    built[key]=true
}
const built={}
function medal(){
    star(50,52,46,grad("fff87f","ffb72a","ec6516"),5,.58,brown,6)
    star(50,49,46,"none",5,.59,C,3)
    star(50,48,32,grad("ffffa1","ffd436","ff9d0a"),5,.57,"ef9225",2)
    line("26 43L42 40L49 26",W,4)
    star(77,19,13,W,4,.32)
}
function badge(){
    path("1 37Q9 57 27 59Q23 67 37 71L62 69Q80 65 74 58Q92 55 99 37Z",C,N,4)
    line("15 48H30M70 48H87",N,3)
    place(50,50,.68,medal)
}
// Painted shell, fixed trim and driver animate independently.
paint("van/truck_body",()=>{
    path("4 90V27Q4 6 24 6H127Q147 6 148 23H177Q190 23 196 34L211 64Q230 64 231 78V98Q231 102 224 102H11Q4 102 4 90",grad(W,W,"f6e4e7","dbabba","b89eb3"),"382743",5)
},236,118)
paint("coast/trim",()=>{
    box(7,14,134,59,grad(W,"ffeaba"),11)
    box(3,74,142,4,"ffe396",1)
    path("149 64V36Q149 29 156 29H177Q186 29 190 37L202 63Z",grad("265071","5fadb9"),N,4)
    path("187 36L192 46L177 63H166Z","94e7e7")
    box(143,23,4,64,"96394d",2)
    line("156 74h9",N,4)
    line("172 74h21",C,2.4)
    path("3 86H235V98H3Z",N)
    box(2,88,233,7,"68718a",3)
    box(4,88,228,2,C,1)
    for(let x of [44,192]) {
        path(`${x-28} 100a28 28 0 0 1 56 0`,N)
        line(`${x-28} 97a28 28 0 0 1 56 0`,C,4)
    }
    box(213,68,15,13,Y,3,N,3);box(214,70,10,5,W,2)
    box(3,64,10,19,R,3,N,3)
    for(let i=0;i<3;i++)box(19+i*6,29+i*9,28-i*6,5,R,2.5)
    place(80,41,.66,badge,-9)
    line("20 11H123","fff1ba",3)
    box(192,46,9,17,N,3)
},236,118)
for (const key of ["van/wheel","mech/bus_wheel"])paint(key,()=>{
    dot(50,50,49,N);dot(50,50,43,"37506a")
    rays(50,50,14,40,()=>box(-4,-5,8,10,N,2))
    dot(50,50,35,N);dot(50,50,27,C);dot(50,50,20,"96b5c3")
    rays(50,50,5,16,()=>dot(0,0,3,N));dot(50,50,10,R,N,3)
})
for(let name of ["driver","driver_blink","driver_surprise"])paint("van/"+name,()=>{
    path("10 47L7 4L40 25H59L83 6L86 48Q103 93 54 95Q-1 94 10 47Z",grad("ffbe51","ff713e"),ink,6)
    path("21 64Q43 74 51 50Q59 33 73 57Q96 56 88 74Q58 105 21 79Z",cream)
    for(let x of [44,78]){
        if(name=="driver_blink")line(`${x-6} 56l6 -5l6 5`,ink,5)
        else oval(x,54,4,name=="driver"?7:10,ink)
    }
    dot(60,65,5,ink)
    line("46 72Q54 80 60 70Q68 80 76 72",ink,4)
    if(name.endsWith("surprise"))dot(60,81,7,ink)
    line("20 62L3 60M23 71L2 75",ink,4)
    path("12 36Q15 -6 49 5Q73 5 80 30L93 33Q98 42 61 40Z",T,ink,5)
    star(49,21,10,Y)
})
paint("van/ramp",()=>{
    path("3 29L146 3L157 6L156 15L5 38Z",N,N,3)
    line("6 30L152 5","93e2ec",4)
    for(let x=16;x<145;x+=14)line(`${x} ${34-x*.16}l4 -6`,Y,4)
},160,40)
paint("van/ramp_support",()=>{
    path("12 78L74 21L91 80Z",T,N,9)
    box(3,74,94,21,N,5)
})
paint("van/brake_light",()=>box(1,1,98,98,"ffddc5",14))
for(let [i,id] of ["heart","pizza","balloons"].entries())paint("van/decal_"+id,()=>{
    dot(50,50,46,cream,T,5)
    if(!i)place(50,50,.88,()=>heart(R))
    if(i==1){path("23 30Q50 14 77 30L50 82Z",Y,brown,4);dot(42,39,8,R);dot(57,56,6,R)}
    if(i==2){line("34 50L56 88L68 55",N,3);oval(36,43,18,24,T);oval(61,40,19,24,R)}
})
for(const type of ["stripe","checker"])paint("van/wrap_"+type,()=>{
    for(let i=0;i<15;i++)for(let j=0;j<2;j++)box(15+i*8,55+j*7,8,7,(type=="stripe"?j:(i+j)%2)?T:Y)
},236,118)
const palettes=[["ffd097","f28064","ff8454","a43a43"],["85e7d3","37aeb6","267a9d","294468"],["ffdf76","eb9968","f65a54","ad3659"],["9cd9f4","8884ce","585397","392956"],["ffb3c4","f7768f","25899e","304478"]]
for(let [i,id] of ["suburbs","downtown","hills","construction","chaos"].entries()){
    const [light,shadow,cap,base]=palettes[i]
    paint("districts/"+id+"/facade",()=>{
        box(0,0,600,480,grad(shadow,light,light,shadow))
        box(0,0,8,480,"fff4d0")
        box(8,0,13,480,light)
        opacity(.35,()=>{
            for(let j=0;j<14;j++) {
                let x=(19*j*j+53*j)%488+23,y=j*30+29
                box(x,y,46,14,shadow,4)
                box(x+13,y+16,39,12,shadow,3)
                box(x+55,y+16,32,12,shadow,3)
                box(6,y-(j%2)*4,25+(j%2)*18,24,C,2)
            }
            box(0,0,600,34,base)
        })
        box(0,450,600,30,base);box(0,447,600,8,C)
    },600,480)
    paint("districts/"+id+"/roof",()=>{
        path("3 49L27 6H573L597 49Z",grad(cap,base),brown,3)
        box(7,48,586,11,base,3)
        box(2,44,596,8,C,4,brown,2)
        for(let j=0;j<23;j++){
            let x=25+j*24
            path(`${x} 6 q10 -8 22 0 l10 34 q-14 18 -25 0Z`,grad(cap,cap,base),base,3)
            line(`${x+6} 8 l6 25`,"ffbe82",2)
        }
        box(17,0,565,6,cap,3)
    },600,60)
}
paint("world/road",()=>{
    box(0,0,800,108,grad("494460","747893","525b7d"))
    box(0,0,800,9,"393b5a");box(0,74,800,3,"8a92a8")
    for(let i=1;i<66;i++)opacity(.16,()=>box((i*169)%798,12+i*i%94,5+i%20,2,i%2?N:C,1))
    box(0,100,800,8,"343b55")
},800,108)
paint("world/curb",()=>{
    box(0,0,800,28,grad("ffc886","fb9f6b"))
    box(0,0,800,8,C)
    for(let i=0;i<40;i++){
        box(i*20,10,19,18,i%2?"ffedc2":"ea6c5a",1)
    }
    box(0,24,800,4,"b16061")
},800,28)
paint("world/lane_mark",()=>box(0,0,100,100,cream))
paint("coast/rail",()=>{
    for(let x=13;x<=270;x+=31)box(x,17,6,68,"407285",2)
    box(0,42,275,3,"61939a");box(0,63,275,3,"61939a")
    box(0,12,275,7,"29556a",2);box(0,11,275,3,"fcd69c",1)
    box(0,75,275,10,"996b69");box(0,73,275,5,C)
    box(4,9,14,72,"3b5b6c",3)
    dot(11,9,8,"355d66");dot(10,7,5,"ffce69")
},275,85)
paint("coast/gull",()=>path("1 20Q25 -14 51 49Q69 12 99 30Q69 31 53 96Q25 22 1 20Z",cream))
for(const [id,col] of [["haze","fff8d0"],["shadow","1c1b41"]])paint("coast/"+id,()=>{
    defs+=`<radialGradient id="rad"><stop stop-color="#${col}"/><stop offset="1" stop-color="#${col}" stop-opacity="0"/></radialGradient>`
    dot(50,50,50,"url(#rad)")
})
function blooms(){
    for(let i=0;i<30;i++){
        const x=10+(i*33)%176,y=42+(i*i*71)%34
        oval(x,y,11+i%4,10,["117374","168b75","379b68"][i%3])
    }
    for(let j=0;j<9;j++){
        const x=16+j*21,y=40+13*Math.sin(j*15)
        place(x,y,.36,()=>{rays(50,50,5,18,()=>dot(0,0,17,[R,"ff7095","fb487c",C][j%4]));dot(50,50,9,Y)})
        oval(x+5,y+19,8,4,"8ac755")
    }
}
paint("coast/flowers",blooms,200,95)
paint("coast/pot",()=>{
    path("15 56H85L74 96H26Z",grad("cd3642","f78549"),brown,4);box(10,52,80,10,"fc9a59",3,brown,3)
    for(let i=0;i<7;i++)group(`rotate(${i*22-65} 50 50)`,()=>{oval(50,35,11,22,i%2?"318566":"77bb68");line("50 37v14",T,2)})
})
paint("coast/palm",()=>{
    path("40 180Q68 104 48 44L55 46Q71 88 57 180",grad("915664","b77451"),"674454",2)
    for(let i=0;i<9;i++)line(`${58-i*i*.08} ${70+13*i}l7 1`,"e09257",3)
    for(let a of [-132,-103,-69,-25,22,65,107,139])group(`translate(52 48) rotate(${a})`,()=>{
        path("0 1C-18 -14 -16 -37 10 -46L3 -34L9 -36L4 -26L10 -28L7 -15L10 -18Z",grad("8cc35b","249575","166e66"))
        line("0 1Q-8 -23 10 -46","277d5d",1.5)
    })
    dot(45,50,5,brown);dot(55,50,5,"bf6a45")
},104,180)
paint("room/interior",()=>{
    box(0,0,330,190,grad("492c50","97505f","e78a65"))
    for(let x=0;x<330;x+=19)opacity(.09,()=>box(x,20,5,150,"ffb574"))
    path("0 0H330V190L303 154V22H30V154L0 190Z","5d3656")
    box(20,146,300,44,"773f59")
    box(27,144,275,4,"f5ad7e")
    for(let i=0;i<6;i++)dot(41+47*i,21+9*Math.sin(.58*i),4,"ffe79c")
    line("0 13Q165 45 330 13","63314b",2)
},330,190)
for(let id of ["jamb_left","jamb_right","rail","window_top","sill","bench","stand","table"])paint("room/"+id,()=>{
    const horizontal=id.startsWith("jamb")
    box(0,0,100,100,["table","stand","bench","rail"].includes(id)?grad("ffd293","d46541","854250"):grad("fff7d2","ffe0a3","da8173"))
    if(id=="table"){
        box(0,0,100,38,C);box(0,12,100,9,"ff9773")
        for(let i=0;i<13;i++)oval(i*8+2,32,4,14,C)
    }else if(horizontal)box(65,0,35,100,"c67863")
    else box(0,73,100,27,"9a5459")
})
for(let side of ["left","right"])paint("room/curtain_"+side,()=>group(side=="left"?"":"translate(100 0) scale(-1 1)",()=>{
    path("0 0H100Q84 34 40 61Q62 70 66 98L0 100Z",grad("fa6260","ab2948","e9444c"),"762340",3)
    path("16 0H59L22 59L39 98H13L9 56Z","f67566")
    box(0,56,50,6,"ffd767",2)
}))
paint("room/dish",()=>{oval(50,51,50,46,"d47628");oval(50,37,50,35,"fffceb");oval(50,36,38,16,"ffbf2d")})
paint("room/address_plate",()=>box(1,1,98,98,N,17))
paint("room/fish_tank",()=>{
    box(1,2,98,96,grad("97ecf5","1dc5d2","197eaa"),7,N,3)
    box(2,5,96,7,C,2)
    for(let x of [11,85,20,74]){line(`${x} 95q-7 -13 0 -22t0 -21`,"0b887a",6);dot(x,24+(x*5)%23,3,W)}
    box(0,89,100,11,T,2)
})
for(let id of ["fish","fish_cream"])paint("room/"+id,()=>{
    path("61 50L97 22L95 84Z","fa4c4c",brown,4)
    oval(40,49,36,33,grad("ffe45e","ff642d"),brown,4)
    dot(25,44,11,W);dot(23,45,6,ink)
    line("47 38l16 11l-16 11","fe8a4c",6)
})
paint("room/lamp",()=>{box(45,6,10,90,Y);box(16,87,68,10,T,5);path("29 8H72L95 64H5Z",grad(Y,C),brown,4)})
paint("mech/water",()=>{
    box(0,9,100,91,grad("80f9f8","18bddc","106aa0"))
    for(let i=0;i<7;i++){
        oval(i*15,10,9,10,"acfdfa")
        oval(i*14+7,i*23%60+24,1.6,5,"8ce3ef")
    }
    box(0,90,100,10,"14a9be")
})
paint("mech/ring",()=>{oval(50,50,44,28,"none",R,12);for(let i of [18,74])box(i,12,9,74,C,2)})
for(let id of ["awning","pad","lift","beam","cart","gate","belt","lip","cable","spring","hinge","net"])paint("mech/"+id,()=>{
    box(0,0,100,100,N,3)
    if(id=="spring"){box(20,0,60,100,Y);for(let i=8;i<100;i+=22)line(`8 ${i}l84 10`,R,12);return}
    if(id=="cable")return
    if(id=="hinge"){dot(50,50,40,Y);dot(50,50,22,N);return}
    box(1,7,98,76,id=="pad"?grad(Y,"e45326"):id=="awning"?R:grad("55d5ca",T),4)
    for(let i=2;i<97;i+=12){
        if(id=="pad")line(`${i} 55l5 -24l5 24`,C,4)
        else path(`${i} 6h6l-2 71q-3 18 -6 0Z`,id=="awning"?C:Y)
    }
})
paint("mech/bus_body",()=>{
    box(1,1,98,98,grad("fe805d","e43649","9f2840"),6,N,1)
    box(2,2,96,3,C,1);box(2,92,96,4,Y,1);box(2,48,96,2,"ffad52")
    box(2,12,96,30,"762a45",1);box(2,57,96,30,"762a45",1)
})
paint("mech/bus_window",()=>box(0,0,100,100,grad("6befed","317194"),8))
const haircuts={bride:"813b36",groom:"47243a",neighbor:"ebe6cb",barista:"472333",chef:"a24932",mover:"573649",guest:"ca5946",worker:"3e2a39",passenger:"53324f",waiter:"3b2444",conductor:"815241"}
for(const [id,hair] of Object.entries(haircuts))for(const mood of ["body","calm","joy","surprise"])paint(`people/${id}/${mood}`,()=>{
    const skin=["worker","barista","mover","waiter"].includes(id)?"c57957":"ffc088"
    const tint={bride:C,groom:N,guest:Y,passenger:R,neighbor:"9385df",barista:T,chef:W,worker:R,waiter:N,conductor:ink,mover:"55c6c0"}[id]
    if(mood=="body"){
        path("9 100L11 25Q13 5 43 5H59Q85 5 89 25L91 100Z",tint,ink,5)
        path("28 4H72L51 53Z",id=="bride"?skin:W)
        if(id=="groom"||id=="waiter")path("32 11L67 31V11L32 31Z",R)
        line("24 42V97M76 42V97",id=="bride"?"ffb08f":"3a3658",4)
        return
    }
    if(id=="bride")path("26 32Q82 14 98 92L69 89Z",cream,ink,3)
    oval(53,52,41,41,hair,ink,5)
    dot(86,62,11,skin,ink,3)
    oval(47,61,36,33,grad(skin,skin,"f08667"),ink,4)
    if(["guest","bride","barista","neighbor"].includes(id)){
        for(let x of [20,40,62,78])dot(x,x==20?37:30,17,hair)
        dot(80,54,11,hair);dot(80,73,6,Y)
        if(id=="bride"){dot(64,14,13,hair);place(68,33,.44,()=>{rays(50,50,5,18,()=>dot(0,0,16,W));dot(50,50,15,Y)})}
    }else path("7 41Q7 8 52 11Q101 7 85 65L72 64L59 37Q28 55 7 41Z",hair)
    oval(27,69,7,4,"f67462");oval(64,69,7,4,"f67462")
    for(let x of [27,54]){
        if(mood=="joy")line(`${x-6} 60q6 -12 12 0`,ink,5)
        else {
            oval(x,58,5,mood=="surprise"?9:7,ink);dot(x+1,55,1.65,W)
        }
        if(id=="neighbor")dot(x,58,12,"none",N,3)
    }
    if(mood=="joy"){path("28 70H54Q44 96 28 70Z",ink);oval(42,79,6,3,R)}
    else if(mood=="calm")line("35 72q7 9 14 0",ink,4)
    else oval(40,76,7,8,ink)
    if(id=="groom"||id=="conductor"){
        box(19,3,62,33,N,8,ink,4);box(22,23,57,8,id=="groom"?R:Y)
        box(7,30,88,10,ink,4)
    }
    if(id=="chef"){
        for(let x of [25,50,75])dot(x,x==50?17:23,16,cream,ink,3)
        box(17,22,65,18,C,5);box(17,34,65,6,"efa375",1)
        path("41 70Q22 62 15 79Q37 78 41 72Q53 82 66 78Q59 60 41 70Z",brown)
    }
    if(["passenger","mover","worker"].includes(id)){
        path("13 36Q14 4 50 4Q88 4 89 36Z",tint,ink,4)
        box(5,29,85,10,id=="worker"?Y:T,4,ink,3)
    }
})
for(const id of ["bottom","middle","top"])paint("cargo/cake/tier_"+id,()=>{
    const w={bottom:112,middle:86,top:60}[id]
    box(2,4,w-4,28,grad("ffb084","ef5475","ca3351"),6,brown,3)
    box(4,15,w-8,8,"ffdf9f",2);box(4,18,w-8,3,"fa9a52",1)
    for(let x=8;x<w;x+=12)oval(x,11,6,6+x%4,cream)
    box(2,2,w-4,9,W,5,brown,2.5)
    for(let i=7;i<w;i+=10)dot(i,29,4,cream)
    for(let i=12;i<w;i+=18)dot(i,6,2,R)
}, {bottom:112,middle:86,top:60}[id],34)
paint("cargo/cake/berry",()=>{
    path("50 95Q-21 34 25 19L77 21Q121 29 50 95Z",R,brown,7)
    star(48,24,24,"138851");dot(34,53,6,C)
})
paint("cargo/coffee/cup",()=>{
    path("7 14H93L82 96H18Z",grad(C,W,"fbc68f"),brown,6)
    path("10 32H90L85 75H15Z",T)
    box(2,5,96,15,ink,6);dot(49,53,16,C)
})
paint("cargo/duck/body",()=>{
    path("7 33Q18 53 48 47C38 3 93 0 94 34Q96 52 84 63Q87 98 43 96Q2 96 5 52Z",grad("fff88b","ffd73a","ff9c11"),brown,4)
    path("22 57Q47 69 59 56C70 90 20 90 22 57Z","ffb016","e97715",3)
    dot(77,33,5,N);dot(78,31,1.8,W);oval(67,44,7,4,"f57a45")
    line("54 27q3 -6 10 -8",W,4)
})
paint("cargo/duck/beak",()=>path("18 20Q40 42 87 24Q110 91 15 89Z",R,brown,9))
paint("cargo/duck/crown",()=>{path("5 21L31 44L50 6L72 44L95 21L84 94H16Z",Y,brown,8);dot(49,64,13,R)})
for(let key of ["bundle","box","lid"])paint("cargo/pizza/"+key,()=>{
    box(1,1,108,20,grad(C,"ffbd66"),3,brown,2)
    box(2,3,106,6,R,2)
    for(let i=5;i<105;i+=12)box(i,3,6,6,C)
    box(43,11,25,4,brown,2);box(8,13,21,3,T,1)
},110,22)
for(let key of ["body","lid","keys","leg"])paint("cargo/piano/"+key,()=>{
    box(1,3,98,94,grad("744357","272843",ink),6,ink,3);box(2,62,96,8,Y,2)
    if(key=="keys"){for(let x=0;x<100;x+=5){box(x,1,4.7,96,C);if(![2,6].includes((x/5)%7))box(x+3,0,2.75,60,N)}}
    if(key=="body")star(50,22,14,Y,4)
})
for(let key of ["body","stand","screen_on","glass"])paint("cargo/tv/"+key,()=>{
    if(key=="glass")opacity(.3,()=>path("33 15H56L26 82H9Z",W))
    else{box(2,4,96,92,N,9,ink,3);box(8,13,74,72,grad("a0eff1",T),7);dot(89,28,5,Y);dot(89,46,5,R)}
})
for(let key of ["body","door","handle","magnet"])paint("cargo/fridge/"+key,()=>{
    if(key=="magnet"){heart(R,brown,6);return}
    box(3,2,94,96,key=="door"?grad("b3ffe6","38c7b6",T):"35557a",10,N,4)
    if(key=="door"){box(3,30,94,5,N);box(13,6,13,19,C,4);box(13,35,9,31,C,4)}
})
for(let key of ["base","glass"])paint("cargo/tank/"+key,()=>{
    if(key=="glass"){
        box(2,2,96,96,grad("9af4ee","48cabf"),6,N,4)
        path("29 8H52L24 94H10Z","d5ffff")
    }else for(let y of [0,89])box(0,y,100,11,N,4)
})
for(let key of ["body","cushion"])paint("cargo/sofa/"+key,()=>{
    box(2,4,96,92,grad("ffb07e",R,"c72960"),17,brown,4)
    if(key=="body")for(let x of [4,76])box(x,29,20,61,R,9,brown,4)
    else{box(7,7,86,86,grad("fff183","ffbe36"),17);dot(50,50,6,R)}
})
paint("cargo/balloons/bunch",()=>{oval(50,47,47,44,grad("ff939f","ff4276","d22758"),brown,4);path("50 90L60 99H40Z",brown);oval(29,27,9,11,W)})
paint("cargo/balloons/weight",()=>box(2,4,96,92,grad("bba1fa","724ad3"),11,N,5))
paint("cargo/egg/whole",()=>{path("49 3C12 3 -33 97 49 97C134 97 87 3 49 3Z",grad(W,C,"ffb56f"),brown,5);oval(33,40,9,14,W)})
paint("cargo/egg/chick",()=>{oval(50,54,46,41,Y,brown,4);dot(38,48,5,N);dot(76,49,5,N);path("46 56H72L59 65Z",R)})
for(let [i,key] of ["folded","stage_1","stage_2","stage_3","open"].entries())paint("cargo/pool/"+key,()=>{
    for(let y of [68,42,16])box(2,y,96,29,y==42?Y:T,13,N,3)
    oval(50,19,47,17,R);oval(50,18,34,9,N)
})
paint("cargo/pool/valve",()=>{dot(50,50,45,Y,N,6);dot(50,50,25,R)})
paint("ui/star",medal)
paint("coast/star",medal)
paint("coast/ring",()=>{dot(50,50,46,"none",C,3);dot(50,50,41,"none",Y,5)})
paint("coast/burst",()=>{rays(50,50,14,0,()=>path("0 -48L-4 -20L4 -20Z",C))})
paint("ui/app",()=>{box(0,0,100,100,grad("42d6d3",T),22);place(50,52,.98,badge,-10)})
paint("ui/heart_plate",()=>dot(50,50,49,cream))
paint("ui/core_heart",()=>heart("f7345d",brown,5))
paint("ui/heart_dark",()=>dot(50,50,49,N))
for(let id of ["button_primary","button_secondary","panel","receipt"])paint("ui/"+id,()=>{
    if(id=="panel"){box(0,0,112,112,"ffe3b6",21);return}
    const main=id=="button_primary"
    box(0,2,112,110,N,23)
    box(3,3,106,102,main?"ac2946":"e59856",20)
    box(3,3,106,96,main?"ee4640":"fffae7",20)
    path("8 24Q8 8 24 8H89Q102 8 103 22", "none",main?"ff9170":W,4)
},112,112)
for(let id of ["frame","focus","frame_corners","frame_double","frame_perforated","frame_ribbon"])paint("ui/"+id,()=>{
    box(4,4,104,104,"none",20,id=="focus"?T:"feae24",7)
    if(id=="frame_double")box(12,12,88,88,"none",14,Y,3)
    if(id=="frame_corners")for(let x of [14,98])for(let y of [14,98])dot(x,y,9,Y)
    if(id=="frame_perforated")for(let x of [14,98])for(let y of [14,98])dot(x,y,7,R)
    if(id=="frame_ribbon")path("72 0H112V40Z",R)
},112,112)
for(let [i,id] of ["1","2","3","window","note","wings"].entries())paint("ui/stamp_"+id,()=>{
    dot(50,50,48,N);dot(50,48,42,[T,"f64065","ffb617",T,R,T][i])
    dot(50,48,38,"none",cream,3)
    if(i==0)line("24 46l17 18l34 -35",W,11)
    if(i==1)place(50,48,.64,()=>heart(cream))
    if(i==2)star(50,49,31,W,5,.53,brown,3)
    if(i==3){box(28,25,43,49,C,4);box(33,32,33,37,T)}
    if(i==4){line("57 64V22L76 32",C,9);oval(43,64,18,13,C)}
    if(i==5)place(50,49,.8,badge)
})
paint("ui/pause",()=>{for(let x of [23,56])box(x,15,22,66,N,6)})
paint("ui/routes",()=>{path("6 21L34 10L66 22L95 9V77L67 90L34 77L6 90Z",T,N,5);line("34 12V75M66 24V86",C,5);dot(48,42,15,R,cream,4)})
for(let id of ["arrow_left","arrow_right","back","next"])paint("ui/"+id,()=>group(id=="back"||id=="arrow_left"?"translate(100 0) scale(-1 1)":"",()=>line("15 50H82L49 18M82 50L49 83",N,15)))
paint("fx/puff",()=>{for(let x of [23,50,72])dot(x,60-x%25,22,cream)})
paint("fx/skid",()=>box(0,0,100,100,ink,32))
paint("fx/trail_dot",()=>dot(50,50,49,W))
paint("fx/glint",()=>star(50,50,49,Y,4,.28))
paint("fx/impact_ray",()=>star(50,50,49,C,4,.35))
paint("fx/drop",()=>oval(50,50,35,49,"57ede2"))
paint("fx/crumb",()=>box(10,10,80,80,P,18))
paint("fx/note",()=>{line("59 72V12L87 29",Y,13);oval(39,77,27,18,Y)})
paint("fx/confetti",()=>box(0,0,100,100,W,17))
for(const name of ["egg","tv","tank"])paint(`cargo/${name}/crack`,()=>{
    line("14 1L44 34L29 55L69 65L50 97M69 65L73 40L96 42",N,7)
    line("14 1L44 34L29 55L69 65L50 97M69 65L73 40L96 42",C,2)
})
for(const side of ["left","right"])paint("cargo/egg/shell_"+side,()=>group(side=="right"?"":"translate(100 0) scale(-1 1)",()=>path("8 6L37 26L45 20L20 55L34 81L14 94Q106 89 75 50Z",C,brown,6)))
paint("cargo/pizza/slice",()=>{path("6 23Q50 -9 94 20L54 97Z",Y,brown,4);line("14 22Q57 7 88 21",R,9);dot(36,37,10,R);dot(61,60,8,R)})
paint("cargo/coffee/lid",()=>box(1,5,98,90,N,22))
paint("cargo/coffee/spill",()=>oval(50,50,48,37,brown))
paint("cargo/balloons/string",()=>line("50 0Q12 42 48 55T59 100",ink,11))
paint("cargo/balloons/knot",()=>path("7 4L92 97L94 3L8 97Z",R,brown,5))
paint("cargo/pool/puncture",()=>star(50,50,50,ink,9,.52))
paint("fx/splash",()=>{oval(54,50,28,49,"50ebfe",T,5);line("39 58l4 -23",W,7)})
paint("fx/cream",()=>{for(let j=0;j<4;j++)oval(24+j*19,58,21,31,cream)})
for(let id of ["arm_catch","arm_phone"])paint("people/"+id,()=>{line("83 77L48 41",N,35);dot(36,33,24,"ffbd89",brown,5)})
paint("mech/belt_arrow",()=>path("5 7L59 50L5 93H52L98 50L52 7Z",C,N,6))
paint("mech/fan_ribbon",()=>{line("3 50L89 50M63 23L89 50L63 77",N,22);line("3 50L89 50M63 23L89 50L63 77",C,9)})
paint("mech/fan",()=>{
    dot(50,50,47,T,ink,5)
    rays(50,50,4,15,()=>oval(5,-10,12,16,C))
    dot(50,50,12,Y,N,4)
})
paint("mech/pin",()=>path("4 7H96L50 95Z",R,N,8))
paint("mech/ripple",()=>oval(50,49,45,38,"none",W,9))
paint("mech/nest",()=>{
    box(2,15,96,69,grad("ffcc57","b76039"),17,brown,4)
    for(let i=0;i<9;i++)line(`${i*11} 9l12 66`,"f09848",4)
    oval(50,18,45,12,"934a34")
})
paint("room/antenna",()=>{line("50 96V39L3 5M50 39L97 6",N,8);box(16,81,68,16,Y,5,N,5)})
paint("room/phone",()=>{box(7,2,86,96,N,14);box(16,9,68,71,"6cdef1",8);dot(50,90,5,C)})
paint("room/bowl",()=>path("17 8H83Q116 67 79 96H17Q-15 67 17 8Z",grad("e8fcff","35cee7"),T,5))
paint("room/umbrella",()=>{
    path("2 75Q42 -55 98 75Q54 63 2 75Z",R,brown,4)
    path("31 70Q39 12 51 14Q63 10 72 69Z",C)
    line("51 76v21",N,5)
})
paint("ui/challenge",()=>{
    path("19 12H81Q90 72 50 72T19 12Z",Y,N,5)
    line("47 70V92M22 92H76",brown,8);star(49,36,20,R)
})
paint("ui/dot",()=>dot(50,50,47,Y,N,5))
paint("world/cloud_b",()=>{for(let x of [25,50,75])oval(x,x==50?38:62,24,35,W)})
console.log(Object.keys(built).length, 'sprites rendered')
