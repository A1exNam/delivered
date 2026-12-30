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
        rect(36,76,72,10,tan,4)
        path("47 87H97L93 105H51Z",teal)
        for(const x of [60,72,84])oval(x,96,3,6,raffia)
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
        // A heavy shoulder, a low belly and a polished bevel along the back.
        line("24 55 Q12 59 12 78",bark,5)
        path("12 70 Q3 78 9 87 L15 78",bark)
        path("39 82 H57 L58 108 H39Z M86 77 H101 L105 108 H86Z",bark)
        path("19 71 C15 44 31 34 48 34 Q66 34 78 27 Q94 26 97 51 L91 87 L94 116 H71 L68 95 Q56 99 40 92 L39 116 H17 L23 87Z",wood)
        path("22 68 Q21 38 47 37 Q68 36 78 29 L85 39 Q68 46 64 68 Q57 89 40 85Z","c86b37")
        path("23 55 Q29 35 48 34 L62 33 Q40 40 37 50Z",tan)
        path("68 89 Q61 58 79 46 Q69 73 79 87Z",bark)
    },()=>{
        path("86 52 Q72 47 72 26 Q90 26 93 47 M90 44 Q89 29 107 26 L101 49Z",bark)
        path("76 33 Q86 33 88 47Z",tan)
        path("73 66 Q72 36 98 41 L116 62 L132 70 Q141 80 134 94 Q115 102 98 89 L78 85Z","d5773a")
        path("104 55 Q112 49 112 37 L119 56 Q130 41 133 20 Q142 48 126 70Z",milk)
        path("75 65 Q86 84 111 78 L115 95 Q99 94 79 83Z",wood)
        path("109 79 Q121 70 136 74 L136 92 Q119 100 112 94Z",bark)
        eye(97,61,4.6);oval(128,80,4,3,tan)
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
        // A bolt on a wooden dowel. The return underneath the free end
        // keeps the fabric continuous when the fringe lifts in flight.
        rect(5,30,134,13,bark,6)
        rect(15,9,97,54,dyed,24)
        oval(112,36,23,27,dyed)
        oval(112,36,16,20,sea);oval(112,36,10,14,dyed)
        oval(112,36,6,8,tan)
        path("15 36 Q14 9 38 9 H112 Q86 9 89 41 L98 92 Q104 111 126 104 Q119 116 101 116 H30Z",teal)
        path("23 28 Q26 16 39 15 H95 L90 21 H43 Q31 21 23 28",sea)
        path("62 77 H102 Q104 111 126 104 Q120 116 96 116 H61Z",dyed)
    },()=>{
        // Woven sunset over two hills, with the selvedge following the fold.
        many(10,i=>line(12+9*i+" 98 l-2 14",i%2?raffia:tan,4))
        path("15 35 H90 C97 55 81 80 101 104 H6 Q23 76 15 35",tomato)
        path("15 35 H90 Q92 41 91 45 H16Z",raffia)
        dot(59,67,16,sun)
        path("16 57 Q35 52 63 77 L94 89 L99 101 H9 Q17 82 16 57",clay)
        path("13 80 C46 85 59 51 90 61 Q87 83 101 104 H6Z",dyed)
        path("10 90 Q38 97 61 82 Q75 73 90 76 L93 87 Q80 85 60 95 Q39 106 8 97Z",sea)
        path("10 95 Q38 102 64 90 Q79 84 93 86 L95 91 Q81 89 65 96 Q40 108 8 100Z",raffia)
        path("8 100 Q39 106 64 96 Q81 90 95 91 L101 104 H6Z",teal)
    })
}
