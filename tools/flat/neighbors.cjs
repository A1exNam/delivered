// 144 by 184, from the top of the hat to the hips. Hands can extend
// 22 units beyond either side of the original 100-unit face drawing.
const {art,rect,oval,dot,path,line,group,at,cell,many,ink,marine,blue,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white,plum}=require("./draw.cjs")
const peach="ffb689", tan="e78654", cocoa="98503c", copper="bc613e", curls="392942"
const cast=[
    ["bride",peach,"6b3038",milk],["groom",tan,ink,marine],["neighbor",peach,"e5defa","8053ab"],["barista",cocoa,curls,teal],
    ["chef",tan,"602639",white],["mover",peach,"b34628",orange],["waiter",copper,curls,teal],["guest",copper,curls,pink],
    ["conductor",peach,"f7efdb",ink],["worker",cocoa,curls,"ff9d23"],["passenger",tan,"843140","c73451"],["tourist",peach,ink,sea]
]
function costume(name,skin,shirt){
    const dress=name=="bride"||name=="guest"||name=="neighbor"
    path("15 135H84L91 184H8Z",dress?shirt:ink)
    path("15 153L12 107Q11 79 48 79Q88 79 88 104L82 155Q51 162 15 153Z",shirt)
    path("18 106L28 137L77 133L84 106L83 153Q50 159 15 153Z",plum+"25")
    rect(14,145,70,10,dress?milk:ink,4)
    rect(42,145,14,10,gold,2)
    if(["waiter","groom","conductor"].includes(name)){
        path("27 85L45 133L67 83Z",white)
        path("19 88L32 80L45 133L21 103L28 97Z M79 84L61 81L45 133L73 103L65 95Z",name=="groom"?ink:marine)
    }
    path("35 66H58V87Q48 101 35 88",skin)
    path("35 76H58V83Q50 88 35 88",plum+"54")
    switch(name){
        case "bride":
            path("23 85Q42 105 65 84L72 105L56 116H28Z",skin)
            path("15 152L19 100Q37 94 46 107Q59 94 79 101L83 152L91 184H8Z",white)
            rect(15,143,69,9,"ffd9d9",4)
            many(7,i=>dot(29+i*5.7,91+7*Math.sin(i*Math.PI/6),2.5,white))
            break
        case "groom":case "waiter":case "conductor":
            path("29 88Q26 97 29 103L43 97L57 103Q61 96 57 88L44 94Z",tomato)
            dot(43,96,4,red)
            rect(67,102,12,5,milk,2)
            dot(45,136,3,gold)
            break
        case "neighbor":
            path("22 86Q23 110 44 96Q64 110 70 84L60 82Q46 102 32 83",milk)
            dot(44,99,4,gold);dot(44,115,3,milk);dot(44,130,3,milk)
            break
        case "chef":
            path("31 82Q44 95 62 82L54 99L43 96L39 110L32 108L34 94Z",tomato)
            for(const x of [37,56])many(3,i=>dot(x,110+13*i,2.7,ink))
            break
        case "barista":
            line("27 86V113M65 85V113",sun,6)
            path("23 100H69L84 173H12Z",gold)
            oval(47,116,8,10,plum)
            line("51 108Q44 111 47 125",gold,2.4)
            rect(29,134,36,19,orange,5)
            break
        case "mover":case "worker":
            line("23 88L31 123M73 88L60 123",ink,10)
            path("23 106H72L79 148H17Z",marine)
            path("35 117H58V132L47 137L35 132Z",blue)
            dot(32,110,2.5,gold);dot(62,110,2.5,gold)
            break
        case "passenger":
            path("54 96Q57 115 73 123L59 130L44 100",orange)
            line("26 87Q42 105 69 87",sun,12)
            break
        default:
            path("27 82L44 97L33 103L24 87 M66 82 L44 97 L57 104 L72 89",milk)
            dot(45,110,3,milk)
            if(name=="tourist"){
                line("22 89L46 130L72 88",ink,5)
                rect(27,119,41,26,ink,5)
                rect(32,115,12,5,milk,1);dot(50,132,9,milk);dot(50,132,6,marine)
            }
    }
}
function rose(x,y,c){
    at(x,y,1,()=>{
        many(5,i=>group("rotate("+72*i+")",()=>dot(0,-5,4.5,c)))
        dot(0,0,3.5,gold)
    })
}
// Draw the far and near arms in the same local coordinates. Bent elbows
// keep the forearms above the counter even in the downstairs bus seats.
function arm(name,skin,shirt,pose){
    const bare=["bride","guest"].includes(name)
    const cuff=["groom","waiter","conductor"].includes(name)?gold:milk
    const lift=pose=="wave"||pose=="cheer"
    const startled=pose=="gasp"
    const elbow=lift?"1 111":"6 131"
    const sleeve="24 96Q12 97 "+elbow
    line(sleeve,plum+"35",26)
    line(sleeve,bare?skin:shirt,23)
    if(!bare)line(lift?"4 101L15 109":"0 117L17 122",cuff,5)
    let [x,y,angle]=({wave:[-6,75,-12],cheer:[-8,78,-18],gasp:[18,94,15],
                      fold:[38,134,84],ready:[31,117,43],hold:[23,131,75]})[pose]
    line(elbow+" L"+x+" "+y,skin,16)
    at(x,y,1,()=>{
        if(pose=="wave"||startled){
            rect(-10,-9,21,21,skin,8)
            for(const [a,b] of [[-8,-13],[-2,-19],[4,-17],[10,-12]])
                line(a*.75+" -3L"+a+" "+b,skin,5)
            line("6 5L14 -4",skin,6)
        }else{
            rect(-10,-11,22,22,skin,8)
            line("6 3L12 "+(pose=="ready"?"-12":"-5"),skin,7)
            line("-5 -5L-5 0M0 -7L0 -2",plum+"45",1.9)
        }
    },angle)
    if(["bride","neighbor","passenger"].includes(name))
        line(lift?"-12 94L3 91":startled?"4 106L20 111":"11 121L17 134",gold,4)
}
function portrait(actor,mood){
    at(22,0,1,()=>resident(actor,mood))
}
function resident([name,skin,hair,shirt],mood){
    const shock=mood==1,joy=mood==2
    const bun=name=="neighbor"||name=="bride", afro=name=="guest"||name=="barista"
    const blush=skin==cocoa?"c75b4d":"ef735b"
    if(name=="bride")path("58 10Q97 16 103 184H42Q29 30 58 10",milk)
    if(afro)many(10,i=>dot(51+Math.cos(i*.63)*29,44+Math.sin(i*.63)*28,15+i%4,hair))
    if(bun){
        dot(73,24,21,hair)
        line("60 12 Q79 13 81 32",name=="neighbor"?"c0afdf":"9e4d43",5)
    }
    if(name=="bride"||name=="passenger"){
        path("27 22Q83 -8 84 58Q84 84 95 85Q86 100 59 92L46 55L20 67Q1 28 27 22",hair)
        dot(25,63,17,hair)
    }
    if(name=="tourist")oval(47,36,46,15,"ea9a3b")
    if(name=="worker")dot(78,62,20,hair)
    dot(50,42,36,hair)
    costume(name,skin,shirt)
    const greeting=["neighbor","mover","passenger","worker","waiter"].includes(name)
    const left=joy?"cheer":shock?"gasp":greeting?"wave":name=="tourist"?"hold":"ready"
    const right=joy?"wave":shock?"gasp":name=="bride"||name=="tourist"?"hold":"fold"
    arm(name,skin,shirt,left)
    group("translate(100 0) scale(-1 1)",()=>arm(name,skin,shirt,right))
    if(name=="bride"&&!mood){
        path("39 121Q11 113 20 94Q36 98 43 114Q53 96 72 99Q67 120 46 124L54 143L44 144Z",teal)
        rose(31,113,tomato);rose(47,104,pink);rose(54,118,red);rose(41,122,milk)
    }
    // Turn the chin slightly towards the van. The nose is off centre.
    path("20 38 Q26 17 51 21 Q78 22 77 52 Q74 82 44 82 Q15 82 15 54 Q15 45 20 38",skin)
    dot(72,58,10,skin)
    line("71 60Q71 54 76 56",plum+"65",3)
    if(bun||afro||name=="worker"||name=="passenger")dot(74,68,4.7,gold)
    if(name=="neighbor"){
        path("10 41Q10 10 50 7Q86 5 87 45L74 51Q58 47 48 27Q34 41 10 41",hair)
        line("53 21Q68 39 77 36","b6a6d5",4)
    } else if(afro) {
        for(const [x,y,r] of [[14,28,11],[24,22,12],[34,19,11],[45,20,13],[55,24,12],[67,32,12],[76,41,10]])dot(x,y,r,hair)
    } else {
        path("12 40 Q10 7 53 9 Q85 9 84 47 L69 52 Q64 26 50 30 Q34 42 12 40",hair)
        if(["bride","passenger"].includes(name)){
            path("11 48Q1 6 50 10Q40 30 11 48",hair)
            path("44 28Q50 50 68 53Q68 32 57 22",hair)
        }
    }
    switch(name){
        case "bride":
            path("11 25Q8 5 37 24 Q53 1 77 13 Q87 21 87 35 Q58 20 11 25",teal)
            rose(29,17,milk);rose(47,12,tomato);rose(63,18,white);rose(74,30,pink)
            break
        case "waiter":
            path("11 31Q17 0 49 5Q76 3 84 36Q64 39 44 24Q30 38 11 31",hair)
            line("40 12Q60 15 68 27","794255",4)
            break
        case "groom":
            path("48 30Q12 43 7 18 Q29 22 41 5 Q60 -5 69 16 Q79 2 83 14L80 38",hair)
            line("24 24Q38 23 47 14","385074",4)
            break
        case "chef":
            rect(15,7,61,26,milk,7)
            dot(20,19,14,white);dot(44,18,18,white);dot(69,19,14,white)
            rect(15,28,61,7,"dae5ea",3)
            break
        case "barista":case "mover":
            path("14 29Q14 4 48 4Q78 4 82 34L76 37Z",shirt)
            path("5 34Q16 23 51 28L66 35H5",name=="barista"?ink:red)
            rect(36,11,15,12,milk,5)
            break
        case "worker":
            path("10 32Q13 6 48 5Q79 4 84 34",gold)
            rect(33,2,15,30,sun,6)
            rect(2,28,86,10,orange,4)
            break
        case "tourist":
            path("16 29Q17 1 34 6H58Q75 6 75 29",gold)
            rect(16,20,59,11,tomato,4)
            rect(0,28,96,10,sun,5)
            break
        case "guest":rose(80,24,sun);break
        case "passenger":line("8 24Q51 -15 80 34",pink,8);break
    }
    oval(20,61,6,4,blush);oval(57,62,7,4,blush)
    if(name=="passenger"||name=="neighbor"||name=="conductor"){
        const frame=name=="neighbor"?"853e67":ink
        for(const x of [23,51])dot(x,52,12,"fffcf135",frame,3.2)
        line("35 51h4M64 50L72 48",frame,3)
    }
    for (const x of [24,50]){
        const y=shock?38:42
        if(!joy)line(x-5+" "+y+"q5 -4 10 -1",hair==milk?ink:curls,2.8)
        if(joy)line(x-6+" 54q5 -10 11 0",curls,3.8)
        else{
            if(shock)dot(x-1,51,8,white)
            oval(x-2,51,shock?4:3.6,5.7,curls)
            dot(x-1,49,1.4,white)
        }
    }
    path("36 52 Q24 62 36 62",blush)
    if(shock)oval(36,71,5.5,7,curls)
    else if(joy){
        path("26 65H50Q48 79 37 79Q28 78 26 65",curls)
        path("28 65H48L46 69H30",white)
        path("31 76Q35 71 44 75Q37 82 31 76",pink)
    } else line("30 68Q35 74 44 66",curls,3.2)
    if(["chef","mover","conductor"].includes(name)){
        path("36 63Q24 55 16 69Q12 70 10 65Q13 80 36 68Q54 79 62 66Q54 70 49 63Q41 58 36 63",hair)
    }
}
// Register the top of each hat or hairstyle at y=0, feet at the sill.
const crown=[2,1.5,3,0,0,4,4,0,6,2,3,5.5]
function seated(actor,i,mood){
    const scale=184/(184-crown[i])
    group("translate(0 184) scale(1 "+scale+") translate(0 -184)",()=>portrait(actor,mood))
}
for(const [mood,title] of ["town","shock","laugh"].entries()){
    art("pier/"+title,1024,900,()=>{
        cast.forEach((actor,i)=>cell((i%4)*256+8,Math.floor(i/4)*300+8,240,284,144,184,()=>seated(actor,i,mood)))
    },[1024,900])
    for(const actor of cast.slice(0,-1)){
        art("people/"+actor[0]+"/"+["calm","surprise","joy"][mood],144,184,()=>portrait(actor,mood))
        if(!mood)art("people/"+actor[0]+"/body",144,184,()=>portrait(actor,0))
    }
}
for(const key of ["arm_catch","arm_phone"]){
    art("people/"+key,60,60,()=>{
        path("56 60Q11 58 6 26L27 21Q35 36 55 32",milk)
        path("6 27Q0 9 4 6Q8 0 13 11Q16 -4 20 5L23 13Q32 4 32 13L29 23Q23 31 6 27",peach)
    })
}
