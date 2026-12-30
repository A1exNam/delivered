const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const berry="b52865",rose="ff5885",lilac="d19aff",indigo="4a307e"
    function paw(x,y,s,c){
        at(x,y,s,()=>{
            path("-33 12 Q-35 2 -22 -8 Q0 -42 22 -8 Q43 8 28 22 Q20 29 0 23 Q-20 29 -33 17",c)
            ;[[-34,-16],[-13,-34],[13,-34],[34,-16]].forEach(([a,b])=>oval(a,b,10,14,c))
        })
    }
    function key(x,y){
        at(x,y,1,()=>{
            rect(-4,-12,8,31,wood,3)
            for(const sign of [-1,1])oval(sign*9,-10,9,10,null,gold,6)
        })
    }
    order(41,"Ball of Yarn","Was that the loose end?","cushion",()=>{
        dot(72,65,51,berry);dot(68,61,46,rose)
        line("29 39 Q68 27 109 88 M24 53 Q65 40 95 103 M26 73 Q53 58 79 112",berry,5)
        line("50 24 Q91 8 118 68 M43 92 Q52 107 64 109",pink,6)
    },()=>{
        line("30 85 Q51 39 96 24 M39 98 Q67 47 109 35 M55 107 Q80 68 117 50",berry,12)
        line("27 84 Q51 36 96 21 M38 95 Q67 43 109 32 M54 103 Q80 63 117 47",pink,6)
    })
    order(42,"Windup Fish","It swims on the rug!","timber",()=>{
        path("43 71 L10 46 Q1 80 10 102 L46 85",tomato)
        path("53 53 L79 25 L87 56 M50 97 L66 116 L90 95",red)
        oval(82,77,52,32,orange);oval(103,77,32,31,gold)
        path("79 76 Q40 52 50 89 Q68 93 79 76",tomato)
        eye(111,71,7);line("120 87 Q126 90 132 83",bark,3)
    },()=>key(62,29))
    order(43,"Paw Pillow","Just my size!","cushion",()=>paw(72,79,1.44,lilac),()=>paw(72,80,.92,berry))
    order(44,"Mystery Box","I think it just purred.","timber",()=>{
        rect(24,56,96,60,tan,4);rect(92,56,28,60,"ce6e38",3)
        path("24 55 L92 55 L77 78 H8Z M92 55 L120 55 L137 74 H107Z",sun)
        paw(56,99,.38,wood)
    },()=>{line("74 71 C77 28 128 60 112 18",indigo,18);line("114 30 Q116 26 112 17",milk,17)})
    order(45,"Milk Bottle","One saucer, please.","china",()=>{
        path("51 27 H93 V42 Q113 55 113 73 V100 Q113 116 97 116 H47 Q31 116 31 100 V73 Q31 55 51 42Z",sky)
        path("53 47 Q72 52 91 47 Q106 60 106 75 V101 Q106 109 96 109 H48 Q38 109 38 101 V75 Q38 59 53 47",milk)
        dot(72,80,22,blue);paw(72,84,.34,milk)
    },()=>{rect(45,12,54,19,red,5);rect(45,12,54,11,tomato,4)})
    function feather(x,y,s,c,a){
        at(x,y,s,()=>{
            path("0 0 Q-25 -9 -15 -45 L-7 -32 L-11 -50 Q-6 -62 0 -64 Q18 -56 15 -35 L7 -27 L15 -29 Q16 -13 0 0",c)
            path("0 0 L1 -50 L5 -10Z",milk)
        },a)
    }
    order(46,"Feather Wand","I almost caught it!","cushion",()=>{
        line("17 110 L90 15",indigo,8);line("16 110 L38 81",rose,11)
        line("90 16 Q120 4 113 43",ink,3);dot(90,16,6,gold)
    },()=>{
        feather(113,44,1,sea,207);feather(113,44,1,rose,165);feather(113,44,1,sun,184)
        dot(113,44,7,berry)
    })
    order(47,"Catnip","Smells like trouble.","weave",()=>{
        path("32 66 H112 L100 110 Q99 116 91 116 H53 Q45 116 44 110Z",red)
        rect(27,65,90,14,tomato,6);paw(72,99,.35,sun)
    },()=>{
        ;[[-22,-58],[-9,-26],[12,17],[24,56]].forEach(([dx,a])=>at(72+dx,67,1,()=>{
            line("0 1 V-41",leaf,4);sprout(0,-23,1,0);sprout(0,-8,.89,49);sprout(0,-6,.98,-50)
        },a))
    })
    order(48,"Clockwork Mouse","It squeaks in reverse!","cushion",()=>{
        line("50 91 C7 128 3 55 19 65",pink,6)
        wheelAt(59,105,11);wheelAt(103,105,11)
        path("29 88 Q40 30 88 55 Q106 62 132 93 Q136 101 118 101 H42 Q24 100 29 88","9caace")
        dot(74,61,21,"69789e");dot(74,61,13,pink);eye(102,80,6);dot(131,94,6,rose)
    },()=>{line("46 52 L56 70",wood,7);key(46,41)})
    order(49,"Tuna Tower","I’ll take the whole stack.","china",()=>{
        rect(10,102,124,14,indigo,6);rect(8,99,128,8,lilac,4)
    },()=>{
        rect(50,53,44,23,teal,4);rect(48,51,48,5,"ccebf0",2);rect(48,72,48,5,sky,2)
        oval(75,64,10,6,milk);path("68 64 L58 58 V70",gold)
    })
    order(50,"Cat Tree","Dibs on the top bunk!","timber",()=>{
        rect(20,105,105,11,indigo,5)
        mirror(()=>{rect(39,44,13,64,tan,4);many(5,i=>line("40 "+(53+10*i)+"l11 -5",sun,3))})
        rect(17,68,61,10,lilac,5);rect(68,69,55,38,violet,7);oval(95,90,14,16,indigo)
        rect(25,36,93,13,indigo,6);rect(60,12,59,25,lilac,10)
        path("64 15 L64 4 L77 16 M102 16 L115 4 L115 20",lilac)
    },()=>{line("27 44 V85",berry,3);dot(27,89,10,rose)})
}
