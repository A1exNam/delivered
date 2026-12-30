const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const coal="331f40",basalt="573454",steel="9c5972",lava="ff5426",ember="ff9122",wine="9a2340"
    function spire(x,y,s){
        at(x,y,s,()=>{
            rect(-13,-47,26,47,basalt,3)
            path("-17 -49 L0 -82 L17 -49",wine)
            path("-17 -49 L0 -82 L-2 -49",tomato)
            rect(-17,-52,34,8,coal,3);rect(-4,-38,8,20,gold,4)
        })
    }
    function horn(x,y,s,flip){
        at(x,y,s,()=>group("scale("+flip+" 1)",()=>path("0 0 Q-23 0 -19 -28 Q-11 -12 6 -14",gold)))
    }
    order(91,"Lava Cauldron","That’s the perfect simmer!","basalt",()=>{
        mirror(()=>{dot(25,63,14,null,basalt,7);rect(34,90,16,26,coal,6)})
        path("23 46 Q9 111 72 112 Q135 111 121 46",coal)
        oval(72,48,57,18,basalt);oval(72,46,49,13,lava)
        path("29 48 Q74 35 115 48 Q111 73 97 55 L87 54 V76 Q80 91 73 76 V54 Q65 62 47 54 V64 Q37 71 35 58Z",ember)
        oval(72,43,33,7,sun)
    },()=>{dot(49,31,9,gold);dot(75,16,6,lava);dot(96,26,8,ember)})
    order(92,"Trident","Three points for style!","basalt",()=>{
        at(72,60,1,()=>{
            rect(-6,-46,12,108,tomato,4)
            path("-13 -32 L0 -58 L13 -32Z M-39 -24 L-31 -47 L-21 -24Z M21 -24 L31 -47 L39 -24Z",gold)
            line("-31 -26 Q-31 6 0 6 Q31 6 31 -26",tomato,9)
            rect(-10,12,20,8,gold,3)
        },35)
    },()=>glint(99,23,20,milk))
    order(93,"Forge Bellows","That got the fire going!","timber",()=>{
        path("16 66 L50 42 L123 74 L95 113 L38 87Z",wine)
        path("55 48 L112 47 L126 71 L104 61 L111 77 L53 65Z",tomato)
        path("14 60 L102 89 L121 84 L125 95 L103 111 L37 81Z",wood)
        path("8 47 L44 56 L34 82 L5 60Z",steel)
        line("44 74 L95 91",tomato,6)
    },()=>{
        path("30 53 L94 13 L119 18 L133 12 L138 23 L107 40 L43 70",tan)
        dot(47,58,8,coal);line("64 49 L96 29",wood,6)
    })
    order(94,"Obsidian Throne","A seat fit for a demon.","basalt",()=>{
        path("28 92 L19 18 L48 36 L72 6 L96 36 L125 18 L116 92Z",coal)
        path("44 81 L39 39 L55 49 L72 21 L90 49 L106 39 L99 81",wine)
        rect(27,73,90,28,red,9);rect(19,88,106,16,basalt,4)
        mirror(()=>{rect(17,63,24,53,coal,3);rect(13,62,32,12,steel,4)})
    },()=>flame(72,67,1))
    function pup(x,y,s){
        at(x,y,s,()=>{
            path("-14 -20 Q-36 -29 -35 5 Q-40 20 -23 15 L-15 2 M15 -20 Q33 -29 34 4 Q40 19 23 15",coal)
            dot(0,0,26,basalt);eye(-11,-4,4);eye(11,-4,4)
            oval(0,9,16,11,steel);oval(0,5,7,5,coal)
            rect(-4,12,8,10,pink,4)
            horn(-13,-16,.69,1);horn(13,-16,.69,-1)
        })
    }
    order(95,"Cerberus Plush","Three heads, one cuddle.","cushion",()=>{
        oval(72,85,54,30,coal)
        mirror(()=>{oval(42,105,19,11,steel);pup(34,65,.82)})
        rect(42,65,60,17,tomato,7);dot(72,83,9,gold)
    },()=>pup(72,42,1))
    order(96,"Fire Organ","Now for the encore!","basalt",()=>{
        many(7,i=>{
            const h=Math.abs(3-i)*9
            rect(18+i*16,31+h,13,64-h,steel,4);rect(16+i*16,30+h,17,7,coal,3)
            oval(24+i*16,30+h,7,3,ember)
        })
        rect(13,79,118,37,coal,7);rect(9,74,126,10,basalt,5)
        many(10,i=>rect(23+i*10,86,9,20,milk,2))
        ;[1,2,4,5,6,8,9].forEach(i=>rect(19+i*10,86,7,13,coal))
    },()=>many(7,i=>flame(24+i*16,31+Math.abs(3-i)*9,.68)))
    order(97,"Ball and Chain","What a workout!","basalt",()=>{
        dot(87,76,40,coal);dot(78,66,27,basalt);oval(68,58,9,6,steel);dot(79,50,5,steel)
        oval(70,34,13,12,null,coal,8)
    },()=>{
        ;[[57,25,61],[35,31,-43],[26,54,26],[28,79,-22],[49,94,-64]].forEach(([x,y,a],i)=>{
            at(x,y,1,()=>oval(0,0,9,17,null,i%2?steel:basalt,7),a)
        })
    })
    order(98,"Inferno Pepper","Pass the milk!","basalt",()=>{
        path("10 87 C72 109 40 14 100 23 C164 37 103 151 10 87",red)
        path("15 90 Q52 99 65 54 Q79 22 104 36 Q119 54 87 82 Q53 108 15 90",tomato)
        path("76 38 Q90 15 106 23 Q109 8 130 9 L130 17 Q115 16 114 28 L129 46 L103 36 L91 49 L92 35",leaf)
        line("65 77 Q77 65 78 54",pink,6)
        path("11 103 Q72 110 133 103 L112 116 H32Z",basalt)
    },()=>flame(72,82,1.08))
    order(99,"Phoenix Egg","From a single spark!","basalt",()=>{
        path("72 116 C8 116 38 11 72 11 C106 11 136 116 72 116",wine)
        path("34 80 Q50 94 48 59 L65 77 L78 27 L93 78 L108 60 Q121 109 75 116 Q39 114 34 80",tomato)
        flame(72,113,1.4)
    },()=>{
        flame(64,39,.94,-23)
        oval(72,75,25,35,lava);dot(74,38,21,ember)
        path("91 35 L114 44 L90 49",gold);eye(80,34,5)
        path("37 82 L55 94 L68 81 L85 94 L110 79 Q107 116 72 116 Q42 115 37 82",wine)
        flame(73,116,.85)
    },()=>{
        path("55 74 Q17 82 6 21 L30 44 L29 19 L48 48 L53 39Z",lava)
        path("54 71 Q30 70 21 45 L40 56 L38 39Z",gold)
    })
    order(100,"Volcano Castle","We lit up the whole sky!","basalt",()=>{
        spire(32,113,.91);spire(111,113,.91)
        path("6 116 L14 88 L34 95 L52 34 H92 L113 89 L136 103 L139 116Z",basalt)
        path("6 116 L34 95 L60 65 L77 96 L100 69 L116 92 L137 102 V116Z",coal)
        path("51 34 H93 L105 77 L91 63 L83 44 L72 64 L68 47 L46 84 L48 61 L28 97Z",lava)
        oval(72,34,21,6,ember);oval(72,33,15,4,sun)
        rect(48,85,48,31,basalt,5);path("59 116 V104 A13 13 0 0 1 85 104 V116",ember)
        many(4,i=>rect(46+i*14,78,10,12,basalt,2))
    },()=>flame(72,34,.81),()=>{dot(72,64,7,lava);dot(71,63,4,sun)})
}
