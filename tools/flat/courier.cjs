// 236 × 118 in game units, wheel centres at (44,107) and (192,107).
// Only the body accepts paint. Windows, tyres and driver keep their colours.
const {art,rect,oval,dot,path,line,group,at,many,star,wheel,heart,
    ink,marine,teal,sea,mint,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
function letter(){
    rect(1,0,62,39,ink,6)
    path("4 5L32 24L60 5 M4 36L23 20 M60 36L41 20",null,milk,3.5)
}
function courier(){
    for(let i=0;i<3;i++)rect(2+i*7,6+i*10,37-i*5,5,tomato,2)
    group("translate(48 1) skewX(-11) scale(.87)",letter)
}
art("van/truck_body",236,118,()=>{
    path("4 95V29Q4 7 26 7H172Q185 7 192 21L209 56L220 59Q232 62 232 80V97Q232 105 224 105H13Q4 105 4 95Z",white)
})
art("coast/trim",236,118,()=>{
    path("4 76V30Q4 7 27 7H136V68Q136 76 128 76Z",milk)
    path("4 30Q4 7 27 7H174Q186 7 190 18H26Q10 18 4 30",white)
    rect(3,91,230,15,ink,6)
    rect(1,86,234,11,"dce3e2",5)
    rect(0,91,236,8,ink,4)
    path("141 68V23Q141 17 149 17H175Q182 17 187 29L202 59Q206 68 197 68Z",ink)
    path("150 64V26H177L195 64Z","2a5b76")
    path("182 24L201 58L197 62Z",mint)
    rect(141,73,17,5,ink,2)
    rect(217,65,16,14,sun,6)
    rect(224,65,9,14,milk,5)
    rect(2,65,9,21,red,3)
    rect(2,65,9,9,gold,3)
    rect(199,48,13,14,ink,5)
    line("190 62H203V56",ink,4)
    for(const x of [44,192]){
        path(x-29+" 106a29 29 0 1 1 58 0",ink)
        path(x-30+" 105a30 30 0 1 1 60 0",null,milk,5)
    }
    at(21,29,.91,courier)
},[708,354])
art("van/wheel",100,100,wheel)
art("van/brake_light",10,20,()=>{
    rect(0,0,10,20,"ff3d30",4)
    rect(1,1,8,11,sun,4)
})
for(const mood of ["driver","driver_surprise","driver_blink"]){
    art("van/"+mood,100,100,()=>{
        path("10 45L9 8Q12 4 40 23H63L82 9L90 51Q100 95 52 98C12 99 0 80 10 45",orange)
        path("9 67Q15 61 27 66Q52 80 58 48Q71 60 90 59Q99 78 82 90Q41 111 12 86",milk)
        line("15 43L28 48M13 53L23 57","cc5632",5)
        if(mood=="driver_blink")line("35 58h10 M75 55h9",ink,6)
        else for(const x of [40,79])oval(x,55,5,mood=="driver"?7:10,ink)
        if(mood=="driver_surprise")oval(62,80,7,9,ink)
        else line("49 73Q54 82 62 72Q68 80 74 72",ink,4)
        path("56 65Q62 61 68 65L62 73Z",ink)
        line("22 71L4 67M23 77L3 81",ink,3)
        path("17 31C21 -5 69 -11 78 29Z",sea)
        rect(15,24,82,11,teal,5)
        rect(43,11,17,12,milk,4)
    })
}
for(const pattern of ["stripe","checker"]){
    art("van/wrap_"+pattern,236,118,()=>{
        if(pattern=="stripe")path("70 81H182L165 89H76Z",ink)
        else many(12,i=>rect(72+i*8,i%2?82:78,8,8,ink))
    })
}
art("van/decal_heart",100,100,()=>{dot(50,50,48,milk);heart(50,50,88,tomato)})
art("van/decal_pizza",100,100,()=>{
    path("2 18Q39 -15 96 18L52 98Z",gold)
    line("9 19Q46 -3 90 20",tomato,14)
    for(const [x,y] of [[30,37],[65,30],[52,62]])dot(x,y,10,red)
})
art("van/decal_balloons",100,100,()=>{
    line("22 35L51 98L78 47 M51 98L54 22",ink,3)
    oval(24,35,22,29,sea);oval(76,38,22,28,red);oval(49,26,23,26,gold)
})
art("van/suspension",80,60,()=>line("3 5H77L3 22H77L3 40H77L3 56H77",ink,6))
art("van/ramp_support",60,60,()=>line("5 4L56 55M4 55L55 4",ink,8))
module.exports={letter}
