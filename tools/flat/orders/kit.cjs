const d=require("../draw.cjs")
const {at,rect,path,line,group,dot,oval,many,glint,ink,milk,teal,white,orange,red,sun,gold,pink}=d
const wood="a44c34",bark="66303b",tan="ec9d56",leaf="288857",lime="8fd448",sky="64ceef",violet="8251d6"
function mirror(fn){fn();group("translate(144) scale(-1 1)",fn)}
function eye(x,y,r=5){
    dot(x,y,r,ink);dot(x+r*.26,y-r*.35,r*.34,white)
}
function flower(x,y,r,hue=red){
    at(x,y,r/10,()=>{many(5,i=>group("rotate("+i*72+")",()=>dot(0,-6,5,hue)));dot(0,0,4,gold)})
}
function sprout(x,y,s,a,c=leaf){
    at(x,y,s,()=>{path("0 0 Q-18 -14 0 -33 Q19 -14 0 0",c);path("0 0 Q-18 -14 0 -33 Z",lime)},a)
}
function flame(x,y,s,a=0){
    at(x,y,s,()=>{
        path("0 0 Q-20 -2 -12 -23 L-7 -16 Q-7 -25 3 -37 Q2 -25 11 -18 Q19 -3 0 0","ff6526")
        path("0 0 Q-11 -1 1 -21 Q15 -3 0 0",sun)
    },a)
}
function wheelAt(x,y,r){
    dot(x,y,r,ink);dot(x,y,r*.61,"7089a9");dot(x,y,r*.36,milk)
}
function face(x,y,w=20){
    eye(x-w/2,y,3.8);eye(x+w/2,y,3.8);line(x-4+" "+(y+5)+" q4 5 8 0",ink,2.4)
}
module.exports={...d,wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}
