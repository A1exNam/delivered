const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    function cake(x,y,c){
        at(x,y,1,()=>{
            path("-12 -14 H12 L9 0 H-9Z",c)
            path("-7 -12 H0 L-2 -2 H-6Z",white)
            path("-13 -14 Q-16 -21 -8 -23 Q-5 -29 2 -29 Q0 -25 8 -24 Q14 -22 13 -14 Q8 -10 3 -14 Q-6 -10 -13 -14",milk)
            dot(2,-28,4,red)
        })
    }
    function tier(n){
        const y=110-33*n,w=112-25*n
        if(n<2)rect(68,y-38,8,40,gold)
        else {oval(72,y-32,7,8,null,gold,4);rect(70,y-31,4,29,gold)}
        rect(72-w/2,y,w,6,"29888f",3)
        rect(70-w/2,y-2,w+4,5,mint,2.5)
        many(4-n,i=>cake(72+(i-(3-n)*.5)*26,y-1,[tomato,sea,pink][(n+i)%3]))
    }
    order(5,"Cupcake Stand","A little cake on every floor!","china",()=>tier(2),()=>tier(1),()=>tier(0))
    order(10,"Ice Cream Cart","Two scoops, please!","timber",()=>{
        line("37 70 V35 M107 70 V35",teal,6)
        line("32 75 H21 L12 64 H6",ink,6)
        rect(25,65,95,36,sea,7);rect(21,62,103,10,milk,5)
        rect(27,95,90,7,teal,3)
        wheelAt(46,102,14);wheelAt(106,107,9)
        path("67 82 H86 L76 99Z",sun)
        dot(76,80,10,pink);dot(76,73,4,red)
        many(3,i=>{dot(50+i*21,57,9,[pink,gold,mint][i]);rect(40+i*21,57,20,6,white,2)})
    },()=>{
        path("13 36 Q72 -17 131 36Z",red)
        path("36 36 Q72 -17 108 36Z",milk);path("60 36 Q72 -17 84 36Z",tomato)
        many(5,i=>rect(12+i*24,33,24,12,i%2?milk:tomato,6))
    })
}
