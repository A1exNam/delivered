const {rect,oval,dot,path,line,at,group,glint,star,many,ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum,
    wood,bark,tan,leaf,lime,sky,violet,mirror,eye,flower,sprout,flame,wheelAt,face}=require("./kit.cjs")
module.exports=order=>{
    const jade="12736c",porcelain="d7f0f3",cobalt="2553a6",scarlet="ed3830",wine="9a2143"
    function cloud(x,y,s,c){
        at(x,y,s,()=>path("-22 5 Q-11 0 -7 -3 Q-4 -14 5 -10 Q10 -9 11 -3 Q22 -4 23 5Z",c))
    }
    function tassel(x,y,h){
        line(x+" "+y+"v9",wine,3);dot(x,y+7,5,gold)
        at(x,y+10,h/30,()=>{path("0 0 Q7 1 8 30 H-8 Q-6 2 0 0",scarlet);rect(-5,3,10,5,sun,2)})
    }
    order(11,"Paper Dragon","Make way for the parade!","lacquer",()=>{
        path("47 82 Q15 84 9 46 L23 54 L24 31 Q42 45 34 57 L51 46 Q41 68 60 68",scarlet)
        path("38 77 L21 54 L31 61 L30 47 L45 71",gold)
    },()=>{
        line("48 94 L44 112 H52 M68 92 L68 112 H76",gold,7)
        line("37 76 C60 119 76 72 85 61",wine,35)
        line("37 72 C60 115 76 68 85 57",gold,28)
        ;[[39,75,-33],[53,88,-6],[69,82,28],[80,67,30]].forEach(([x,y,a])=>at(x,y,1,()=>{
            path("-10 -20 Q2 -29 12 -22 L8 0 Q1 13 -9 4Z",scarlet)
            path("-7 3 Q3 13 8 0 L6 11 L-5 15Z",jade)
        },a))
    },()=>{
        line("88 47 L74 23 L64 21 M74 23 L77 13 M100 43 L96 14 L105 10",gold,6)
        path("80 40 L48 24 L58 42 L42 44 L62 63 L55 74 L90 64",jade)
        path("78 64 Q80 100 115 97 L108 84 L125 83 L117 66",orange)
        rect(66,33,49,44,scarlet,20);rect(92,59,39,19,wine,8)
        path("92 60 L106 60 L100 73Z M113 60 H125 L120 68Z",milk)
        dot(98,46,13,milk);eye(102,46,7)
        line("85 35 Q92 28 106 33",gold,5)
        rect(108,48,28,15,gold,7);dot(126,54,3,plum)
        line("112 54 Q143 36 133 24 Q128 19 124 25",sun,3)
    })
    order(12,"Temple Gong","I felt that in my toes!","lacquer",()=>{
        mirror(()=>{rect(18,19,10,95,wine,4);rect(9,107,30,9,bark,3);line("47 24 L58 48",ink,3)})
        path("6 10 Q72 26 138 10 L131 25 Q72 34 13 25Z",scarlet)
        mirror(()=>rect(14,32,18,6,gold))
    },()=>{
        dot(72,69,39,wood);dot(72,67,37,gold);dot(72,67,29,"d87a29");dot(72,67,25,sun)
        dot(72,67,14,"bb642b");dot(69,64,11,gold);glint(56,44,14,milk)
    },()=>{line("130 106 L103 78",tan,7);dot(102,78,11,wine);line("94 76 L102 70",gold,4)})
    order(13,"Dumpling Baskets","Save me the last dumpling!","lacquer",()=>{
        many(3,i=>at(72,116-21*i,1,()=>{
            rect(-46,-22,92,22,tan,6);rect(-49,-21,98,6,"ffcf74",3)
            rect(-43,-5,86,5,"c26533",2)
            rect(i%2?-28:19,-13,10,9,wood,2)
        }))
        oval(72,53,49,11,"ffcd75");oval(72,53,43,8,wood)
        ;[46,95,71].forEach((x,i)=>at(x,54+(i===2?4:0),1,()=>{
            path("-17 0 Q-20 -13 -10 -16 L-3 -23 L1 -19 L8 -22 Q6 -18 13 -14 Q24 3 0 3Z",milk)
            path("-6 -17 L-7 -7 L-2 -15 L2 -9 L2 -17Z","f5c377")
        }))
    },()=>{
        rect(24,22,96,11,tan,5);rect(31,18,82,8,sun,4);line("62 20 V10 H82 V20",wood,5)
    })
    order(14,"Porcelain Teapot","Just in time for tea.","china",()=>{
        line("47 59 C8 30 4 95 47 93",cobalt,10)
        path("87 79 Q105 73 120 49 L136 50 Q119 68 115 86 Q112 98 88 100",porcelain)
        rect(117,46,20,7,cobalt,3)
        rect(46,107,54,9,cobalt,4)
        path("44 45 H100 C96 59 122 73 108 95 Q98 114 72 111 C23 111 27 79 38 66 Q46 56 44 45",milk)
        rect(41,42,62,7,cobalt,3)
        line("41 95 Q75 118 105 93",cobalt,5)
        flower(65,70,14,cobalt);sprout(71,89,.76,42,jade);line("66 72 Q62 86 79 92",cobalt,3)
    },()=>{path("42 42 Q72 15 102 42Z",porcelain);dot(72,28,8,cobalt);rect(39,39,66,5,cobalt,2)})
    function panel(){
        path("72 106 L58 26 Q72 20 86 26Z",scarlet)
        path("72 106 L61 39 Q72 35 83 39Z",gold)
        path("72 106 L62 43 Q72 39 82 43Z",wine)
        path("72 106 L65 64 Q72 59 79 64Z",milk)
        line("72 106 L60 28",tan,3)
    }
    order(15,"Folding Fan","What a lovely breeze!","lacquer",panel,()=>{dot(72,108,8,wood);dot(72,106,5,sun)})
    order(16,"Silk Lantern","Our street is glowing!","lacquer",()=>{
        line("49 31 Q72 -9 95 31",wine,4)
        rect(52,21,40,13,wine,5)
        oval(72,56,48,34,wine);oval(72,56,38,34,scarlet);oval(72,56,22,34,"ff7037")
        flower(72,56,14,sun)
        rect(50,84,44,10,gold,4);rect(50,24,44,7,gold,3)
    },()=>tassel(72,90,16))
    order(17,"Lion Dance Mask","Let the drums begin!","cushion",()=>{
        mirror(()=>{
            path("35 49 Q6 45 9 21 Q33 10 46 36",scarlet)
            oval(24,32,9,7,gold)
        })
        path("21 62 Q23 19 72 20 Q121 19 123 62 L103 91 H41Z",scarlet)
        path("64 22 Q55 12 77 5 L74 12 L83 19 L72 32",gold)
        dot(72,34,10,jade);dot(72,34,6,mint)
        mirror(()=>{
            dot(40,56,26,milk);dot(41,56,20,jade);dot(41,57,15,sun);eye(45,58,11)
            line("15 47 Q25 23 52 32",milk,10)
            dot(26,79,10,milk)
        })
        rect(55,59,34,17,wine,9);mirror(()=>dot(64,68,4,gold))
    },()=>{
        rect(35,79,74,32,scarlet,14);rect(43,79,58,20,wine,9)
        many(5,i=>rect(47+i*10,79,10,10,milk,3))
        mirror(()=>dot(48,103,10,milk));oval(72,105,19,11,milk)
    })
    order(18,"Wooden Junk","All aboard!","timber",()=>{
        line("77 20 V92 M111 40 V87",bark,5)
        path("102 46 L130 53 L129 77 L103 81Z",tan)
        path("7 74 Q60 96 138 76 L126 101 L111 115 H40 Q21 103 7 74",bark)
        path("8 78 Q69 100 136 80 L130 88 Q80 107 17 89Z",gold)
        rect(47,103,58,5,wood,2)
    },()=>{
        path("36 21 L90 11 Q105 48 90 79 L23 76 Q40 54 36 21",scarlet)
        line("38 32 L93 24 M37 45 L96 40 M34 59 L96 56 M26 73 L92 71",wine,4)
        path("37 20 L89 10 L88 17 L37 27",gold)
    })
    order(19,"Mountain Scroll","A window to the peaks.","lacquer",()=>{
        rect(27,21,90,86,jade);rect(35,25,74,77,milk)
        dot(84,46,12,scarlet)
        path("35 65 L57 38 L73 66 L87 54 L109 83 V95 H35Z","89c6b6")
        path("35 85 L55 64 L68 73 L93 59 L109 80 V101 H35Z",jade)
        path("39 101 Q51 88 80 87 L66 81 Q116 88 75 94 L60 101",porcelain)
        cloud(54,58,.8,milk)
        ;[21,109].forEach(y=>{rect(15,y-6,114,12,bark,6);rect(24,y-7,96,14,tan,3)})
    },()=>tassel(123,25,27))
    order(20,"Porcelain Egg","Those are crane wings!","china",()=>{
        path("72 116 C10 116 40 14 72 14 C104 14 134 116 72 116",milk)
        line("47 39 Q72 48 97 39 M43 101 Q72 110 101 101",cobalt,5)
        flower(70,71,16,cobalt);mirror(()=>sprout(57,89,.54,-43,jade))
    },()=>{
        oval(72,86,27,25,milk);line("73 82 Q57 51 77 36",milk,16)
        dot(79,35,18,milk);path("91 35 L130 42 L91 45",gold)
        path("63 30 Q78 6 94 28",scarlet);eye(84,34,4)
        path("64 71 Q58 93 23 83 L34 78 L21 69 Q49 55 64 71",cobalt)
        path("35 85 L52 94 L63 84 L82 93 L99 83 L109 90 Q104 116 72 116 Q41 115 35 85",porcelain)
        line("48 105 Q72 114 96 105",cobalt,5)
    })
}
