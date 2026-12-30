const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    function bone(x,y,s,a){
        at(x,y,s,()=>{
            rect(-45,-11,90,22,milk)
            for(const sign of [-1,1])for(const v of [-10,10])dot(sign*44,v,14,milk)
            rect(-28,3,56,6,"efcb91",3)
        },a)
    }
    function ball(x,y){
        at(x,y,1,()=>{
            dot(0,0,15,lime)
            path("-14 4 Q3 10 9 -12 Q-8 -21 -15 -3",sun)
            line("-10 -10 Q-10 4 5 13 M12 7 Q0 0 0 -13",milk,3)
        })
    }
    order(31,"Doghouse","Home sweet home!","timber",()=>{
        path("23 56 L72 21 L121 56 V116 H23Z",tomato)
        path("47 116 V90 A25 25 0 0 1 97 90 V116Z",ink)
        mirror(()=>rect(23,64,10,52,red))
        bone(72,51,.39,0)
    },()=>{line("11 65 L72 13 L133 65",marine,14);line("11 60 L72 10 L133 60",blue,12)})
    order(32,"Kibble Mountain","Dinner is served!","china",()=>{
        rect(15,76,114,40,blue,17);oval(72,79,61,14,sky);oval(72,78,54,10,bark)
        many(7,i=>dot(36+i*12,74+3*(i%2),9,i%2?tan:wood))
        bone(72,101,.44,0)
    },()=>{
        ;[[-8,4],[4,2],[9,12],[-5,13],[-2,-10],[7,-6],[0,2]].forEach(([x,y],i)=>dot(72+x,64+y,8,[wood,tan,"ce6630"][i%3]))
    })
    order(33,"Tug Rope","One end each!","cushion",()=>{
        line("32 81 Q67 139 105 78 C136 25 45 9 44 58",marine,20)
        line("32 77 Q67 135 105 74 C136 21 45 5 44 54",sea,15)
        ;[[60,103,23],[86,96,0],[108,62,-55],[93,32,14],[59,29,53]].forEach(([x,y,a])=>at(x,y,1,()=>line("-4 8 L4 -8",milk,6),a))
    },()=>{
        line("32 82 L13 68 M29 84 L13 85 M43 54 L29 37 M49 53 L46 33",gold,9)
        ;[[32,79],[48,53]].forEach(([x,y])=>at(x,y,1,()=>{
            dot(0,0,18,red);line("-9 -9 L8 9 M-1 -13 L13 1",tomato,8)
        }))
    })
    order(34,"Giant Bone","This could take a while.","cushion",()=>bone(72,65,1.08,-25),()=>glint(33,69,21,white))
    order(35,"Tennis Balls","Throw them all!","timber",()=>{
        line("25 76 Q32 3 71 21 Q109 3 119 76",marine,7)
        ball(43,54);ball(73,40);ball(101,54);ball(62,68);ball(89,72)
        path("16 62 H128 L115 109 Q114 116 102 116 H41 Q30 116 29 109Z",orange)
        rect(13,59,118,12,gold,5)
        many(5,i=>rect(38+i*15,79,7,26,"b14b33",4))
    },()=>ball(70,54))
    order(36,"Flying Disc","Again! Again!","timber",()=>{
        oval(72,80,68,34,red);oval(72,74,68,33,tomato);oval(72,73,53,24,sun);oval(72,73,48,20,orange)
    },()=>bone(72,73,.64,0))
    order(37,"Puppy Bed","Five more minutes.","cushion",()=>{
        rect(11,39,122,75,marine,29);rect(21,51,102,53,ink,23)
        rect(9,83,126,33,blue,16);bone(72,101,.39,0)
    },()=>{oval(72,82,49,17,gold);oval(68,77,43,13,sun);oval(72,77,7,3,tan)})
    order(38,"Sausage Links","A whole string for me?","china",()=>{
        oval(72,103,67,13,marine);oval(72,99,69,13,milk);oval(72,99,56,8,sky)
    },()=>{
        path("67 49 L66 39 L77 39 L75 52 M69 82 L68 88 L79 88 L75 81",red)
        path("68 43 C46 48 59 91 78 84 Q89 80 82 70 Q76 63 81 53 Q81 41 68 43",red)
        line("67 50 Q60 62 70 73",tomato,10);line("68 49 Q64 54 65 58",pink,3)
    })
    order(39,"Retractable Leash","Walkies!","timber",()=>{
        path("12 71 Q8 94 32 102 L66 108 L77 42 L42 36 Q13 32 12 71",marine)
        line("36 54 Q23 65 30 85",sky,10)
        dot(71,73,43,blue);dot(71,73,31,milk);dot(71,73,21,orange)
        rect(43,23,29,13,tomato,5);rect(103,64,21,14,ink,5)
    },()=>{line("120 71 Q142 75 131 93",ink,5);rect(123,89,13,14,"b6dedd",5);line("131 100 C146 116 114 120 122 106",milk,4)})
    order(40,"Fire Hydrant","I know just the spot.","timber",()=>{
        rect(40,39,64,72,red,12);rect(46,45,43,63,tomato,10)
        rect(14,59,116,24,red,6);mirror(()=>rect(13,53,14,36,tomato,5))
        rect(31,102,82,14,tomato,4);dot(72,71,24,gold);dot(72,71,16,red)
        path("62 65 L72 59 L82 65 V77 L72 83 L62 77Z",tomato)
    },()=>{
        rect(62,9,20,18,red,4);path("38 39 A34 24 0 0 1 106 39",tomato)
        rect(32,34,80,12,red,6);line("52 29 L60 24",pink,4)
    })
}
