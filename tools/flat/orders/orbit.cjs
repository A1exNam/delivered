const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const space="38206c",ice="67ffe4",steel="aca6f6",cosmos="6545d7",orchid="eb4d98"
    function window(x,y,s){
        at(x,y,s,()=>{oval(0,0,26,23,space);path("-19 1 Q-16 -23 12 -14 Q-9 -9 -19 1",ice)})
    }
    function planet(color){
        return ()=>{
            dot(72,64,14,color)
            path("59 62 Q71 68 85 61 L84 67 Q72 73 59 67Z",sun)
            dot(68,57,3,milk)
        }
    }
    order(71,"Comet","That was a close one!","dock",()=>{
        path("85 39 Q46 39 7 11 L24 43 L6 42 L36 73 L13 66 Q42 106 88 109",orchid)
        path("85 61 L31 38 L55 67 L31 62 L81 99",pink)
    },()=>{
        dot(95,78,38,cosmos);dot(101,73,30,steel);dot(86,59,9,violet);dot(110,69,6,cosmos);dot(97,95,11,space)
    })
    order(72,"Flying Saucer","Park it by the moon.","dock",()=>{
        mirror(()=>line("44 82 L32 110 H25",space,8))
        path("33 71 Q34 19 72 19 Q110 19 111 71Z",ice)
        line("72 48 V34",space,4);dot(72,33,5,orchid)
        oval(72,56,22,17,cosmos);eye(72,51,9)
        oval(72,79,67,23,space);oval(72,70,68,17,steel);oval(72,67,51,11,cosmos)
    },()=>{mirror(()=>rect(25,84,21,6,ice,3));rect(61,89,22,6,ice,3)})
    order(73,"Zero-G Liquid","It pours uphill!","dock",()=>{
        rect(10,33,124,80,space,24);rect(14,32,116,65,cosmos,18)
        rect(10,23,124,20,steel,8);rect(47,15,50,12,space,6)
        rect(8,94,128,22,steel,9);rect(44,100,56,10,space,5)
    },()=>{
        path("72 40 Q74 49 84 62 A15 15 0 1 1 60 62 Q70 50 72 40",ice)
        oval(67,66,4,7,milk)
    })
    order(74,"Moon Telescope","I can see your house!","dock",()=>{
        line("73 61 L41 111 M73 61 L73 111 M73 61 L105 111",steel,8)
        dot(73,64,13,space)
    },()=>{
        at(72,51,1,()=>{
            rect(-58,-9,45,18,cosmos,4);rect(-64,-14,9,28,ice,4)
            rect(-32,-17,52,34,steel,4);rect(-3,-23,54,46,violet,5)
            rect(41,-27,15,54,ice,6);rect(51,-21,6,42,space,3)
        },-21)
    })
    order(75,"Cyclops Orchid","It saw you coming.","cushion",()=>{
        path("39 81 H105 Q101 116 72 116 Q43 116 39 81",cosmos)
        rect(34,76,76,12,steel,6);line("72 73 V50",ice,8)
        mirror(()=>{line("55 76 Q23 58 22 42",sea,6);dot(22,42,9,ice)})
    },()=>{
        at(72,41,1,()=>{many(6,i=>group("rotate("+i*60+")",()=>oval(0,-21,15,17,orchid)))})
        dot(72,41,24,milk);eye(72,41,15)
    })
    order(76,"Moon Rover","Off to the crater!","dock",()=>{
        line("21 94 L44 70 H99 L121 94 M71 72 V96",steel,8)
        rect(19,53,106,28,cosmos,8);rect(26,49,60,13,ice,4);rect(95,60,23,6,gold,3)
        ;[24,72,120].forEach(x=>wheelAt(x,97,19))
    },()=>{
        line("72 55 V26",space,7);rect(53,12,59,29,steel,12)
        dot(70,26,10,ice);eye(70,26,6);dot(94,26,10,ice);eye(94,26,6)
    })
    order(77,"Theremin","Play it with no hands!","dock",()=>{
        line("111 80 V14 M49 80 H19 Q2 80 10 57 H37",ice,6)
        rect(29,69,99,47,space,10);rect(26,67,104,15,steel,6)
        dot(53,96,11,violet);dot(53,96,5,ice);rect(74,92,39,9,orchid,4)
    },()=>{line("38 44 C49 44 49 19 58 19 S67 57 77 57 S86 33 96 33",pink,5)})
    order(78,"Floating Crystals","No shelf required.","dock",()=>{
        path("8 96 H136 L117 116 H27Z",space);oval(72,96,64,12,steel);oval(72,96,44,7,cosmos)
    },()=>{
        path("72 39 L86 55 L81 78 L72 88 L60 75 L58 54Z",ice)
        path("72 39 L69 59 L72 88 L60 75 L58 54Z",sky)
        path("69 59 L86 55 L81 78 L72 88Z",violet)
    })
    order(79,"Space Suit","Ready for launch.","dock",()=>{
        rect(41,36,62,56,cosmos,9)
        mirror(()=>{line("48 50 L26 75 M60 87 L56 105",milk,20);rect(17,70,19,17,steel,6);rect(38,99,30,16,violet,5)})
        rect(48,43,48,50,milk,12);rect(56,58,32,21,steel,5);rect(62,62,20,6,space,3);dot(66,74,3,orchid)
    },()=>{rect(38,10,68,44,steel,19);dot(72,31,29,milk);window(72,31,.85)})
    order(80,"Solar System","My own little universe.","dock",()=>{
        oval(72,107,48,9,cosmos);rect(68,55,8,53,steel,4)
        many(10,i=>group("rotate("+i*36+" 72 57)",()=>path("64 37 L72 21 L80 37",orange)))
        dot(72,57,25,gold);dot(69,54,19,sun)
    },planet(sky),planet(tomato),planet(mint),planet(orchid))
}
