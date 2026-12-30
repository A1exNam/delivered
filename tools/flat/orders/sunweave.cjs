const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const clay="ca5637",dyed="433266",raffia="ffd376"
    function weave(x,y,w,h){
        at(x,y,w/80,()=>{
            rect(-40,-h/2,80,h,teal)
            many(4,i=>at(i*20-30,0,1,()=>path("0 -7 L10 0 L0 7 L-10 0",raffia)))
        })
    }
    function tub(){
        path("40 78 H104 L93 110 Q91 116 84 116 H60 Q52 116 50 110Z",clay)
        rect(36,76,72,10,tan,4);weave(72,95,54,14)
    }
    order(21,"Young Baobab","Plenty of room to grow.","weave",()=>{
        path("53 80 Q70 56 48 40 L32 33 L56 35 L65 44 L71 14 L76 45 L102 25 L87 49 L82 64 L92 80Z",wood)
        tub()
    },()=>{
        ;[[39,33,26],[99,35,29],[75,20,32]].forEach(([x,y,r])=>{
            oval(x,y,r,14,leaf);oval(x-5,y-6,r*.78,10,lime)
        })
    })
    order(22,"Clay Water Jug","A sip for the road?","weave",()=>{
        line("91 42 C140 34 120 86 98 89",wood,11)
        path("50 23 H89 Q83 44 99 58 C127 83 105 116 71 116 Q25 116 30 80 Q32 65 48 50 Q58 40 50 23",clay)
        path("57 29 H77 Q76 46 86 59 C113 96 65 117 44 95 Q31 78 52 54 Q63 41 57 29",orange)
        rect(43,19,51,13,tan,6);weave(70,78,79,18)
        line("48 97 Q69 105 93 98",raffia,4)
    },()=>{rect(56,10,26,12,bark,3);rect(53,8,32,7,wood,3)})
    order(23,"Woven Chair","A seat in the shade!","timber",()=>{
        mirror(()=>line("44 74 L32 112 M50 81 L67 99",wood,8))
        rect(31,9,82,80,tan,36)
        many(7,i=>line(42+i*10+" 71 L"+(42+i*10)+" "+(19+Math.abs(i-3)*6),raffia,4))
        mirror(()=>line("35 88 Q-5 28 40 64",wood,8))
        rect(22,74,100,16,wood,8);weave(72,78,84,12)
    },()=>{rect(40,39,64,35,teal,14);weave(72,57,58,14);rect(27,69,90,9,mint,4)})
    order(24,"Carved Rhino","Carved from a single log!","timber",()=>{
        line("23 56 Q10 57 10 82",wood,5)
        ;[28,48,72,91].forEach((x,i)=>path(x+" 75 h17 v40 h-15 l-4 -5Z",i%2?bark:wood))
        path("24 92 Q4 39 48 35 L76 36 L97 55 L96 88 Q69 103 24 92",wood)
        path("23 61 L41 40 H70 L84 55 L53 49",tan)
        weave(55,69,49,17)
    },()=>{
        path("80 46 L72 24 L96 36 L101 49 L127 67 L135 91 L109 98 L77 79Z","cd6932")
        path("107 64 L108 44 L119 58 L136 27 L135 71Z",milk);eye(102,66,4)
        path("115 81 L130 76 L137 89 L121 94",bark)
    })
    order(25,"Balafon","Strike up the band!","timber",()=>{
        ;[22,45,68,91,114].forEach((x,i)=>{oval(x,85,12,25-3*i,orange);oval(x-4,83,4,10,raffia)})
        mirror(()=>line("14 112 L27 56",bark,7));rect(13,62,118,12,wood,6)
        many(7,i=>rect(15+i*16,31+3*i,14,53-4*i,i%2?tan:raffia,4))
    },()=>{line("36 13 L110 39 M81 13 L25 48",wood,5);dot(36,13,9,dyed);dot(81,13,9,teal)})
    order(26,"Honeycomb","Fresh from the hive!","weave",()=>{
        ;[[0,0],[0,32],[0,-32],[-28,-16],[-28,16],[28,-16],[28,16]].forEach(([x,y],i)=>at(72+x,66+y,1,()=>{
            path("-19 0 L-9 -16 H9 L19 0 L9 16 H-9Z",sun)
            path("-14 0 L-7 -12 H7 L14 0 L7 12 H-7Z",i%3?gold:orange)
            line("-9 0 L-5 -7 H1",milk,3)
        }))
        line("99 85 V103",gold,9)
    },()=>{oval(112,21,6,12,milk);oval(122,18,8,12,mint);oval(121,30,14,10,gold);rect(116,20,6,20,ink);dot(131,30,6,ink)})
    order(27,"Painted Drum","I can hear the rhythm!","weave",()=>{
        path("30 35 H114 Q113 68 87 76 L103 115 H41 L57 76 Q31 67 30 35",wood)
        path("38 32 H106 L92 66 L72 80 L52 66Z",clay)
        many(4,i=>line(33+i*19+" 41 L"+(48+i*16)+" 61 L"+(52+i*19)+" 41",raffia,4))
        weave(72,97,48,16);rect(39,108,66,8,bark,3)
    },()=>{rect(26,22,92,18,tan,6);oval(72,24,46,12,milk);oval(72,24,32,7,raffia)})
    order(28,"Sunbird Nest","I can hear them singing.","weave",()=>{
        path("15 69 Q72 52 129 69 Q120 117 72 116 Q23 114 15 69",wood)
        oval(72,70,57,15,bark);sprout(36,79,.9,-64);sprout(101,86,1.3,53)
        line("22 76 Q66 110 121 77 M38 79 Q61 102 104 102",tan,7)
        line("36 93 Q65 111 111 88",raffia,5)
    },()=>{
        oval(72,61,23,20,teal);dot(72,41,20,sea);path("84 39 Q120 33 130 54 Q113 43 84 47",ink)
        path("68 55 Q51 39 28 52 L38 56 L23 62 Q49 74 68 55",dyed);eye(78,36,5)
        path("78 63 Q90 54 94 52 L90 70 L70 78",gold)
    })
    order(29,"Hand Loom","Time to weave!","timber",()=>{
        rect(28,12,88,23,wood,6);rect(29,88,86,22,bark,3)
        many(13,i=>line(36+i*6+" 23 v84",raffia,3))
        mirror(()=>rect(18,9,14,107,tan,6))
        rect(12,13,120,10,wood,4);rect(10,99,124,11,wood,4)
        rect(36,60,72,53,clay);weave(72,75,72,16);weave(72,96,72,16)
    },()=>{path("26 47 L50 39 H95 L119 47 L95 55 H50Z",bark);rect(53,39,38,16,sea,4)})
    order(30,"Festival Cloth","What beautiful colours!","weave",()=>{
        rect(20,24,87,92,teal,9);oval(105,70,27,46,leaf)
        oval(105,70,25,46,raffia);oval(106,70,17,35,teal);oval(106,70,10,24,tan);oval(106,70,5,14,bark)
        many(3,i=>at(34+i*19,70,1,()=>{
            path("0 -46 L9 -23 L0 0 L-9 -23Z M0 0 L9 23 L0 46 L-9 23Z",i===1?orange:raffia)
        }))
        rect(71,24,7,92,clay,3)
    },()=>{
        path("19 61 H78 Q80 100 90 112 H10 Q22 86 19 61",clay);weave(49,83,65,21)
        many(8,i=>line(16+i*10+" 108 v6",raffia,4))
    })
}
