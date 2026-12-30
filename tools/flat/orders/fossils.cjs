const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const bone="ffe5a0",fossil="e5ae67",rock="89604c",slate="554045",fern="14573e"
    function egg(){
        path("72 115 C5 115 34 9 72 9 C110 9 139 115 72 115",lime)
        ;[[60,32,8],[89,46,12],[51,70,13],[88,90,9],[72,62,5],[64,100,6]].forEach(([x,y,r])=>dot(x,y,r,fern))
    }
    order(61,"Dinosaur Egg","A tiny roar!","weave",egg,()=>{
        path("56 84 L31 66 L50 59 L31 43 L49 39 L45 21 L66 30 L75 10 L87 33 L87 84",orange)
        rect(48,24,51,60,sea,22);rect(68,44,52,29,mint,15)
        eye(78,39,6);dot(108,53,3,fern);line("82 62 Q95 70 111 62",fern,3)
        path("32 71 L52 86 L63 72 L79 89 L99 76 L112 87 Q108 116 72 116 Q32 114 32 71",lime)
        dot(59,95,9,fern);dot(88,100,6,fern)
    })
    order(62,"Primeval Fern","A whole forest in a pot.","timber",()=>{
        path("30 85 L52 71 H92 L116 85 L103 115 H42Z",rock)
        path("30 85 L51 74 H78 L57 111 H42Z",fossil)
        path("25 87 Q27 66 64 74 Q89 67 114 77 L119 87 L88 82 L66 94 L51 84",fern)
    },()=>{
        ;[-62,-31,0,31,62].forEach((a,i)=>at(72,79,1-Math.abs(a)*.003,()=>{
            const c=i%2?lime:leaf
            line("0 0 V-49",fern,4)
            for(const sign of [-1,1])many(3,j=>at(0,-11-j*13,1-j*.1,()=>path("0 0 Q"+(sign*19)+" 0 "+(sign*19)+" -21 Q0 -17 0 0",c)))
            oval(0,-55,7,13,c)
        },a))
    })
    order(63,"Fossil Footprint","Look at those claws!","timber",()=>{
        path("10 85 L24 37 L73 9 L119 25 L136 75 L112 115 H35Z",slate)
        path("10 85 L24 37 L73 9 L119 25 L129 70 L102 103 H34Z",rock)
        path("24 37 L73 9 L119 25 L78 23 L38 43 L10 85Z",fossil)
    },()=>{
        path("58 88 Q64 65 34 43 Q52 38 66 58 Q59 36 76 25 Q85 40 81 59 Q99 40 115 48 Q87 65 87 89 Q71 102 58 88",slate)
        path("58 88 Q72 94 87 84 V90 Q73 102 58 90",tan)
    })
    order(64,"Amber Mosquito","A visitor from the past!","timber",()=>{
        path("18 69 L37 21 L80 9 L121 43 L129 91 L91 116 H49Z",orange)
        path("18 69 L37 21 L80 9 L108 45 L108 84 L49 105Z",gold)
        path("37 21 L80 9 L58 33 L18 69Z M98 110 L110 84 L129 91",sun)
        at(74,65,1,()=>{
            oval(-13,-12,8,19,milk);oval(2,-16,7,16,milk)
            line("-32 13 L14 -3 L37 -16 M-16 -8 L-7 5 L-5 24 M19 16 L7 0 L6 -9",bark,3)
            oval(-6,4,18,6,bark);dot(12,-2,7,bark)
        },17)
    },()=>glint(47,36,23,white))
    order(65,"Ammonite","Spirals within spirals.","weave",()=>{
        path("111 31 Q88 5 54 18 C-3 40 20 119 74 116 Q106 115 117 87 H132 L120 61 L107 69",wood)
        path("121 64 C130 24 74 -8 36 27 Q-1 67 39 102 Q76 126 116 85 L134 88 L127 60",fossil)
        many(11,i=>group("rotate("+(-85+i*24)+" 70 62)",()=>path("69 18 L76 18 L68 39",bone)))
    },()=>line("113 69 C107 16 32 26 38 68 C44 104 93 98 92 66 Q88 46 69 55 Q55 65 71 74",wood,8))
    order(66,"T. rex Skull","What big teeth!","timber",()=>{
        path("15 72 L25 31 L61 10 L95 22 L135 47 L131 71 H56 L36 86Z",bone)
        path("26 52 L40 31 L58 27 Q71 42 57 56 L36 61Z M68 59 L81 34 L105 54Z",slate)
        oval(121,49,6,4,slate)
        many(6,i=>path(49+i*14+" 68 l6 18 l7 -18",milk))
    },()=>{
        path("22 76 L44 80 L65 99 L130 91 L121 107 L57 116Z",fossil)
        many(5,i=>path(60+i*13+" "+(101-i*1.5)+" l6 -12 l7 11",milk))
    })
    order(67,"Giant Bloom","Bigger than a boulder!","weave",()=>{
        line("72 110 V53",fern,11);sprout(76,110,1.52,60);sprout(74,110,1.76,-65)
        oval(74,109,32,7,leaf)
    },()=>{
        at(72,53,1,()=>{
            many(6,i=>group("rotate("+i*60+")",()=>{
                oval(0,-26,20,23,i%2?red:tomato)
                path("-7 -21 Q0 -37 7 -21 L0 -10Z",pink)
            }))
            dot(0,0,22,gold);dot(0,0,13,bark)
        })
    })
    order(68,"Bone Xylophone","What a rattling tune!","timber",()=>{
        line("19 61 H125 M19 89 H125",wood,12)
        mirror(()=>line("22 63 L15 112",bark,8))
        many(6,i=>at(22+i*20,72,1,()=>{
            const h=32-i*3
            rect(-5,-h,10,h*2,bone,5)
            for(const sign of [-1,1])for(const x of [-4,4])dot(x,sign*h,5,milk)
        }))
    },()=>{line("26 21 L104 42 M107 17 L44 39",wood,6);dot(24,21,11,teal);dot(109,17,11,orange)})
    order(69,"Toy Triceratops","My first set of horns!","timber",()=>{
        path("40 82 L8 55 Q21 85 48 94",teal)
        rect(26,53,86,52,sea,24);line("39 66 L49 74 M55 63 L65 72",teal,7)
        wheelAt(45,101,15);wheelAt(101,101,15)
    },()=>{
        dot(87,54,34,teal);dot(83,43,17,sea);dot(79,67,15,sea)
        path("76 60 L90 34 L122 53 L134 79 L98 88Z",lime)
        path("84 44 L88 12 L99 40 M103 44 L124 16 L116 51 M121 65 L137 52 L132 74",milk)
        eye(106,59,5)
    })
    order(70,"Diplodocus","It fits! Just barely.","timber",()=>{
        rect(28,108,89,8,bark,3);line("72 109 V69",rock,5)
    },()=>{
        line("42 58 Q61 48 85 58",bone,9)
        many(5,i=>line(45+i*9+" 57 q-6 15 1 "+(16+4*Math.sin(i*.8)),bone,5))
    },()=>{
        line("84 59 C107 60 86 13 111 16",bone,9)
        oval(118,17,15,10,bone);rect(118,16,19,10,bone,5);eye(120,14,4)
    },()=>{
        line("45 58 C26 59 32 86 7 82",bone,6)
    },()=>{
        mirror(()=>{line("55 69 L49 84 L53 105 H61",bone,7);dot(49,84,6,fossil)})
    })
}
