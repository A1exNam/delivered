// The three cake bands are separate rigid bodies. The cherries travel
// with the top. The aquarium does not bake the swimming fish into the glass.
const {art,rect,oval,dot,path,line,group,at,many,cell,ink,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
function berry(){
    path("0 10C-4 9 -11 -4 -6 -6Q-2 -9 0 -6Q12 -10 5 4Z",tomato)
    path("0 -5Q-10 -5 -9 -10Q-2 -11 0 -7Q5 -15 8 -12Q7 -6 0 -5",teal)
    dot(-2,-1,1.3,sun);dot(2,2,1.2,milk)
}
function cake(w,h,n){
    const top=w===60, y=top?15:4
    const base=h-y
    rect(3,y,w-6,base,"de7046",6)
    rect(3,y+2,w-6,base-6,"ffb655",5)
    rect(3,h-17,w-6,7,"fb6270")
    rect(3,h-14,w-6,4,milk)
    rect(2,h-6,w-4,5,"ff8f83",2.5)
    const pitch=(w-4)/n
    many(n,i=>oval(2+pitch*(i+.5),y+9,pitch*.5+1,i%2?9:12,"f8a5a5"))
    many(n,i=>oval(2+pitch*(i+.5),y+7,pitch*.5+1,i%2?8:11,milk))
    rect(1,y,w-2,12,milk,6)
    if(top){
        oval(30,22,27,6,pink)
        at(16,12,.76,berry,-25)
        at(46,12,.74,berry,26)
        at(31,11,.95,berry)
    }else{
        for(const x of [9,w-9])at(x,9,.73,berry,x==9?-26:25)
        many(n-2,i=>dot(2+pitch*(i+1.5),y+8,2.6,i%2?tomato:pink))
    }
}
function fish(){
    path("37 27Q61 -5 76 9Q74 25 64 32Q76 39 74 51Q58 56 38 34",orange)
    path("15 22Q23 -2 40 4L47 24Q60 58 23 55L16 42",tomato)
    oval(29,30,28,20,gold)
    path("20 12Q38 8 51 19Q68 37 39 47Q48 26 20 12",orange)
    path("34 31Q49 26 48 39Q39 43 34 31",tomato)
    dot(15,26,9,milk)
    dot(13,26,5,ink)
    line("4 35q6 6 11 0",red,2.2)
    oval(23,36,4,2.5,"ff8878")
}
function tank(){
    rect(4,5,192,82,ink,4)
    rect(9,8,182,73,"a2f1e6",3)
    rect(9,15,182,66,"39c2ce")
    path("15 81L56 15H74L33 81 M42 81L83 15H89L49 81 M149 81L190 15V47L166 81","fffefa52")
    for(const side of [1,-1]){
        group("translate("+(side>0?33:164)+" 76) scale("+side+" 1)",()=>{
            path("0 0Q-18 -12 -14 -36Q-8 -32 -4 -19Q-9 -48 7 -51Q14 -37 4 -17Q13 -31 22 -28L12 0",teal)
            line("15 0Q23 -9 18 -22 M19 -11L29 -16 M20 -8L11 -14",tomato,5)
        })
    }
    path("9 68Q35 63 84 73T191 67V81H9Z",sun)
    for(const [x,y,r] of [[62,49,3],[57,35,4],[67,25,2],[144,39,2],[173,23,3]])dot(x,y,r,null,milk,2)
    rect(0,0,200,9,ink,3)
    rect(0,80,200,10,ink,3)
    rect(6,81,188,3,teal,1)
}
function dish(){
    // A wide, shallow bowl seen from just above its rim. The recessed
    // centre, spun blue edge and small foot all use the same perspective.
    oval(66,34,41,3.8,"58344755")
    oval(66,32,36,4.7,"196580")
    path("1 14Q8 31 43 34Q66 36 89 34Q124 31 131 14Z","4aabb4")
    path("1 13Q9 29 42 32Q66 34 90 32Q122 29 131 13Z","ade3df")
    path("1 13Q12 28 44 30Q66 32 88 30Q120 28 131 13Z",milk)
    oval(66,14,66,14,"328795")
    oval(66,13,66,13,milk)
    oval(66,13,60,10.8,"f9af44")
    oval(66,13,56,9.3,"fff5da")
    oval(66,13,47,7.7,"e6bb86")
    oval(66,14,46,6.6,"ffebc1")
    line("11 10Q18 7 28 6M102 20Q112 19 118 16",white,2.1)
}
function platform(){
    rect(11,32,154,12,ink,5)
    for(let i=0;i<2;i++){
        const x=27+67*i
        line(x+" 35l51 -26","3f6789",10)
        line(x+" 9l51 26",ink,10)
        dot(x+25.5,22,4,milk)
    }
    rect(0,1,183,12,ink,5)
    rect(0,1,183,7,gold,3)
    for(const x of [9,19,155,165])path(x+" 1 h6l-4 7h-6Z",ink)
}
function base(){
    rect(4,0,192,24,"a14540")
    rect(4,4,192,18,"c26449")
    rect(0,1,200,5,orange)
    rect(99,6,2,18,"954340")
    for(const x of [89,111])dot(x,13,3,sun)
}
const pieces=[
    ["cargo/cake/tier_bottom",112,44,()=>cake(112,44,7)],
    ["cargo/cake/tier_middle",86,40,()=>cake(86,40,5)],
    ["cargo/cake/tier_top",60,46,()=>cake(60,46,3)],
    ["room/fish",78,56,fish],["room/fish_tank",200,90,tank],["room/dish",132,38,dish],
    ["van/ramp",183,44,platform],[null,200,24,base]
]
art("pier/kit",1024,1024,()=>{
    pieces.forEach(([,w,h,fn],i)=>cell(8+(i%2)*512,8+Math.floor(i/2)*256,496,240,w,h,fn))
},[1024,1024])
for(const [key,w,h,fn] of pieces)if(key)art(key,w,h,fn)
art("cargo/cake/berry",20,24,()=>at(10,13,1,berry))
art("cargo/cake/icing_drop",32,36,()=>path("16 0Q32 15 32 23C32 40 0 40 0 23Q0 12 16 0",milk))
art("room/fish_cream",78,56,()=>{fish();oval(23,10,20,8,milk)})
