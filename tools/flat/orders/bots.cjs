const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const cyan="60f6ea",iron="476b92",chrome="bdeafa",navy="154577",hot="ff5251"
    function visor(x,y,s){
        at(x,y,s,()=>{
            rect(-25,-13,50,26,ink,11)
            for(const sign of [-1,1])rect(10*sign-3,-7,7,14,cyan,4)
        })
    }
    function bolt(x,y,s,c){
        at(x,y,s,()=>path("3 -24 L-16 4 H-2 L-6 23 L17 -6 H4 L11 -24",c))
    }
    function gear(x,y,r){
        at(x,y,r/30,()=>{
            many(8,i=>group("rotate("+45*i+")",()=>rect(-5,-31,10,14,gold,2)))
            dot(0,0,24,gold);dot(0,0,13,ink);dot(0,0,7,chrome)
        })
    }
    order(51,"Robot Vacuum","It found my last screw!","dock",()=>{
        rect(10,65,124,32,ink,10);oval(72,90,62,26,navy)
        oval(72,68,62,26,chrome);oval(72,67,48,18,iron)
        rect(47,45,50,21,blue,10);oval(72,46,25,11,sky);oval(72,45,15,6,ink)
        visor(72,92,.94)
    },()=>gear(22,99,15))
    order(52,"Giant Magnet","Everything’s sticking to it!","dock",()=>{
        path("21 28 H50 V65 A22 22 0 0 0 94 65 V28 H123 V65 A51 51 0 0 1 21 65Z",hot)
        mirror(()=>{rect(21,17,29,25,chrome,3);rect(21,17,29,8,iron,2)})
    },()=>{mirror(()=>{line("9 39 L16 46 L7 51 L15 61",sun,5)})})
    order(53,"Cable Reel","Now I can reach the outlet.","dock",()=>{
        oval(41,63,29,53,navy);rect(40,25,58,77,ink,12)
        many(5,i=>oval(45+i*9,64,16,39,null,orange,7))
        oval(95,63,33,53,sky);oval(99,63,29,53,chrome);oval(99,63,14,23,iron);oval(102,63,9,16,ink)
    },()=>{line("51 73 Q39 108 18 98",ink,6);rect(10,80,20,20,gold,5);line("15 82 V73 M24 82 V73",ink,4)})
    order(54,"Folding Robot","Hello, little helper!","dock",()=>{
        mirror(()=>{rect(48,56,17,51,iron,6);rect(36,96,32,20,navy,7);rect(35,97,32,10,blue,5)})
    },()=>{
        rect(34,26,76,66,chrome,12);rect(34,58,76,35,blue,10)
        visor(72,47,1.14);bolt(72,75,.62,sun)
    },()=>{rect(12,40,25,45,gold,11);rect(12,66,25,19,navy,6)},()=>{
        line("72 26 V10",ink,5);dot(72,10,7,hot)
    })
    order(55,"Robot Arm","High five!","dock",()=>{
        rect(16,97,72,19,navy,6);rect(24,87,56,16,iron,6)
        line("50 87 L31 44 L82 26",ink,22);line("50 87 L31 44 L82 26",gold,17)
        dot(31,44,16,navy);dot(31,44,8,chrome);dot(82,26,14,iron)
    },()=>{
        line("82 26 L109 44",gold,19);rect(91,41,36,14,navy,6)
        mirrorClaw()
    })
    function mirrorClaw(){
        line("97 52 L89 69 L102 80 M121 52 L130 69 L118 80",iron,8)
    }
    order(56,"Tesla Coil","Now that’s a spark!","dock",()=>{
        rect(28,92,88,24,navy,6);bolt(72,105,.43,sun)
        rect(54,30,36,62,red,6);many(7,i=>rect(50,38+8*i,44,5,orange,2))
        rect(31,13,82,24,iron,12);rect(32,12,80,14,chrome,7)
    },()=>{
        line("31 24 L9 46 L28 46 L13 70 M112 25 L135 47 H117 L129 70",cyan,6)
    })
    order(57,"Sequencer","Loop that beat!","dock",()=>{
        rect(8,21,128,95,ink,12);rect(8,12,128,95,iron,12);rect(17,21,110,30,ink,5)
        many(8,i=>rect(23+i*13,36-(i*7%12),7,8+(i*7%12),cyan,2))
        many(16,i=>rect(18+i%8*14,60+20*Math.floor(i/8),10,16,[sky,gold,hot,chrome][i%3],3))
    },()=>rect(21,56,5,43,white,2))
    order(58,"Quadcopter","Clear for takeoff.","dock",()=>{
        line("36 111 L46 88 H98 L110 111",ink,7)
        line("22 48 L53 74 H91 L122 48",iron,12)
        rect(35,60,74,35,chrome,16);visor(72,77,1)
        mirror(()=>rect(15,35,15,24,blue,7))
    },()=>{oval(24,34,21,5,cyan);dot(24,34,6,ink)})
    order(59,"Battery Pack","Back to full power!","dock",()=>{
        rect(7,86,130,30,ink,8);rect(7,85,130,8,iron,4);rect(41,101,62,7,cyan,3)
    },()=>{
        rect(65,40,14,12,chrome,3);rect(59,46,26,42,teal,5);rect(59,46,26,10,cyan,3);bolt(72,71,.52,sun)
    })
    order(60,"Jetpack","See you in orbit!","dock",()=>{
        rect(45,28,54,69,iron,6)
        mirror(()=>{rect(20,14,37,85,blue,18);rect(20,39,37,33,chrome,5);path("26 91 H50 L58 115 H18Z",ink);rect(23,89,32,9,hot,3)})
        rect(51,42,42,42,navy,14);bolt(72,63,.68,cyan)
    },()=>{mirror(()=>path("26 114 H51 L45 122 L39 127 L35 121Z",gold))})
}
