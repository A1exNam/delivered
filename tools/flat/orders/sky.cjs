const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const cloudBlue="8cd2f4",bronze="bf692e",skyBlue="4996dc",peach="ff9680"
    function wing(x,y,s,a=0){
        at(x,y,s,()=>{
            path("0 0 Q-17 -36 -48 -42 Q-49 -26 -35 -21 L-44 -20 Q-39 -8 -24 -8 L-31 -5 Q-16 7 0 0",milk)
            path("0 0 L-29 -22 Q-21 -10 0 0",cloudBlue)
        },a)
    }
    function cloud(x,y,s){
        at(x,y,s,()=>{
            oval(0,0,49,12,cloudBlue)
            rect(-46,-17,92,23,milk,12);dot(-23,-14,17,white);dot(4,-22,23,white);dot(26,-15,14,white)
        })
    }
    function halo(x,y,r){
        oval(x,y,r,r*.34,null,bronze,6);oval(x,y-2,r,r*.34,null,gold,5)
    }
    function sandal(x,y){
        at(x,y,1,()=>{
            path("-38 -2 Q0 16 38 -2 Q33 12 0 14 Q-36 11 -38 -2",bronze)
            line("-33 0 L-16 -23 H6 Q23 -20 26 1",gold,8)
            line("-18 -2 L-5 -23 M-12 -22 L12 0",tan,5)
        })
    }
    order(81,"Winged Sandals","I’m walking on air!","cloud",()=>{
        sandal(57,66);sandal(91,101)
    },()=>{wing(38,51,.7,-6);wing(69,89,.74,-9)})
    order(82,"Rainbow","My own patch of sky!","cloud",()=>{
        ;[tomato,orange,sun,lime,sea,blue,violet].forEach((c,i)=>{
            const r=62-i*7
            line((72-r)+" 100 a"+r+" "+r+" 0 0 1 "+2*r+" 0",c,8)
        })
    },()=>cloud(32,109,.59))
    order(83,"Golden Lyre","A heavenly sound.","cloud",()=>{
        line("47 24 Q18 75 57 89 L72 98 L87 89 Q126 75 97 24",bronze,16)
        line("47 21 Q18 72 57 86 L72 95 L87 86 Q126 72 97 21",gold,11)
        rect(48,99,48,17,bronze,6);rect(53,92,38,12,gold,5)
        rect(40,26,64,8,bronze,4)
        mirror(()=>{dot(45,21,12,gold);dot(45,21,6,sun)})
    },()=>{many(5,i=>line(52+i*10+" 31 V"+(83-5*Math.abs(i-2)),gold,4))})
    function key(c){
        oval(72,52,15,14,null,c,7)
        path("67 63 H77 V93 H94 V102 H86 V107 H96 V115 H67Z",c)
    }
    order(84,"Keys to Paradise","I know just the door.","cloud",()=>{halo(72,27,30);wing(49,33,.58,-16);group("translate(144) scale(-1 1)",()=>wing(49,33,.58,-16))},()=>key(bronze),()=>key(gold),()=>key(sun))
    order(85,"Halo Hatchling","My little sunshine!","cloud",()=>{
        wing(44,79,.78,-8)
        group("translate(144) scale(-1 1)",()=>wing(44,79,.78,-8))
        dot(72,65,35,gold);dot(72,58,31,sun)
        mirror(()=>eye(59,55,5));path("61 65 L72 60 L83 65 L72 74Z",orange)
        cloud(72,103,.71);cloud(44,106,.57);cloud(100,106,.57)
    },()=>halo(72,15,23))
    order(86,"Pearly Gates","Come on in!","cloud",()=>{
        mirror(()=>{
            rect(12,40,17,76,milk,3);rect(7,40,27,10,gold,3)
            rect(7,103,27,13,bronze,3);dot(20,29,12,gold)
        })
        rect(6,108,132,8,gold,3)
    },()=>{
        many(4,i=>rect(27+i*13,44-i*8,6,64+i*8,gold,3))
        line("30 42 Q55 37 69 17 V103 H31",bronze,6)
        line("33 69 Q51 74 68 64",gold,6);dot(59,79,6,bronze)
    })
    order(87,"Cloud Featherbed","Sweet dreams!","cushion",()=>{
        cloud(72,100,1.32);cloud(72,74,1.16)
        path("20 75 Q74 81 126 75 L119 87 Q69 94 27 88",skyBlue)
        star(72,83,24,gold)
    },()=>{at(75,38,1,()=>{
        path("-37 -6 Q-9 -24 42 5 Q15 18 -37 6 L-31 0",milk)
        path("-37 -6 Q-9 -23 42 5 Q-4 -1 -37 -6",cloudBlue)
    },-26)})
    order(88,"Rain Pitcher","Just what my garden needed.","china",()=>{
        line("41 45 C1 21 3 98 48 90",gold,10)
        path("36 31 H131 Q98 48 106 64 Q123 116 73 116 Q24 116 40 68 Q48 48 36 31",skyBlue)
        path("48 62 Q65 53 99 61 Q116 109 74 109 Q33 109 48 62",cloudBlue)
        line("36 30 H129",gold,7)
        cloud(73,85,.48)
    },()=>{
        ;[[113,56],[130,80]].forEach(([x,y])=>at(x,y,1,()=>path("0 -12 Q13 2 4 7 Q0 10 -5 7 Q-13 3 0 -12",skyBlue)))
    })
    function bell(){
        line("72 30 V53",bronze,3);dot(72,97,8,bronze)
        path("56 66 Q72 34 88 66 Q87 78 96 90 Q72 100 48 90 Q57 78 56 66",gold)
        path("58 84 L63 62 L68 59 L67 84",sun)
        rect(47,86,50,9,bronze,4)
    }
    order(89,"Heavenly Bells","Listen to them ring!","cloud",()=>{
        rect(25,107,94,9,bronze,4);rect(68,17,8,94,gold);rect(17,21,110,12,bronze,6);star(72,18,30,gold)
    },bell)
    order(90,"Winged Chariot","The clouds are calling!","cloud",()=>{
        path("18 52 H105 L123 36 L131 41 L115 92 H44Z",bronze)
        path("22 56 H105 L120 46 L108 84 H47Z",gold)
        ;[43,107].forEach(x=>{dot(x,96,20,bronze);dot(x,96,15,sun);dot(x,96,8,skyBlue)})
        wing(44,69,.82)
    },()=>star(72,64,32,sun))
}
