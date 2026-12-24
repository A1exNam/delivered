// The five new couriers share the cat's cab, gaze and braking poses.
const {art,rect,oval,dot,path,line,at,cell,many,star,ink,marine,teal,sea,mint,
    tomato,gold,orange,milk,white,pink,blue,plum}=require("./draw.cjs")
function courier(index,mood){
    const fur=["ce793e","e3ebec",milk,"9cafbb","ffd043"][index]
    const patch=[plum,ink,pink,"475a74",orange][index]
    const hat=[gold,tomato,marine,"9144aa",sea][index]
    const bird=index===4, bunny=index===2
    if(index===1){
        dot(21,27,17,ink);dot(80,27,17,ink)
    }else if(bunny){
        oval(30,26,12,25,milk);oval(72,26,12,25,milk)
        oval(30,25,6,17,pink);oval(72,25,6,17,pink)
    }else if(index===3){
        path("13 49Q0 24 11 8Q28 9 44 26L84 10L87 58Z",patch)
        path("12 16L26 25L14 37Z",pink)
    }else if(bird){
        path("39 32Q39 23 25 13Q39 10 46 18Q44 10 52 4Q64 18 61 26Z",fur)
    }
    rect(10,22,82,74,fur,34)
    if(index===0){
        path("34 25Q9 18 4 57T21 81L32 44Z",patch)
        oval(38,57,15,19,milk)
        path("86 29Q99 42 95 63L88 52Z",patch)
    }else if(index===1){
        for(const x of [38,78])at(x,56,1,()=>oval(0,0,13,16,ink),x===38?32:-32)
    }else if(index===3){
        path("6 43L49 46L57 53L64 46H94L90 57L96 59Q63 83 54 62Q35 78 3 57L12 54Z",patch)
    }
    if(!bird){
        oval(57,78,27,18,milk)
        path("49 69Q58 64 66 69Q62 78 58 77Q53 77 49 69",ink)
        if(mood===1)oval(58,85,6,7,ink)
        else line("47 81Q54 87 58 78Q63 87 70 80",ink,3.8)
    }else{
        path("47 67Q56 60 65 64L92 71Q83 82 59 82Q40 81 47 67",tomato)
        line("55 73H85",mood===1?ink:"bb4430",mood===1?7:2)
    }
    for(const x of [38,78]){
        const eye=index===1||index===3?white:ink
        if(mood===2)line((x-5)+" 58h10",eye,4)
        else{
            oval(x,55,5.4,mood===1?9:7,eye)
            dot(x+1.5,53,2,eye===white?ink:white)
        }
    }
    if(bird||bunny)for(const x of [23,87])oval(x,69,6.5,4,bird?orange:pink)
    if(!bunny&&!bird){
        path("17 32C21 -7 66 -10 78 28Z",hat)
        star(51,17,16,milk)
    }
    const y=bunny?30:26
    rect(13,y,73,9,hat,4)
    rect(46,y,52,10,ink,5)
    rect(46,y,51,6,hat,3)
}
art("pier/drivers",1100,660,()=>many(3,m=>many(5,i=>
    cell(i*220+10,m*220+10,200,200,100,100,()=>courier(i,m))
)),[1100,660])

// View through an open garage, with a rounded doorway and the same coastline.
art("pier/bay",480,405,()=>{
    rect(0,0,480,405,"94e1ef",38)
    dot(339,113,73,"ffde78")
    path("41 117Q59 99 84 104C97 64 151 66 164 94Q199 92 213 117Z",white)
    rect(108,127,45,6,white,3)
    path("0 213Q83 102 199 180T433 141Q464 134 480 156V292H0Z","68c8bf")
    path("0 232Q92 166 215 204T418 183L480 193V290H0Z","25889b")
    rect(0,234,480,94,teal)
    many(12,i=>rect(12+i*38,252+i%4*11,26,4,mint,2))
    rect(0,275,480,13,milk)
    many(9,i=>rect(8+i*57,281,6,50,milk))
    path("0 318H480V367Q480 405 442 405H38Q0 405 0 367Z","55718a")
    rect(0,318,480,11,"395878")
    for(let i=0;i<5;i++)rect(17+i*96,374,60,6,milk,3)
    for(const side of [0,1])at(side?466:14,318,1,()=>{
        rect(-14,-144,28,144,"165571",3)
        many(4,i=>path("-14 "+(-120+i*32)+"l28 -10v14l-28 10Z",gold))
    })
    path("0 38Q0 0 38 0H442Q480 0 480 38V54H0Z","315579")
    rect(0,43,480,11,ink)
    for(const x of [64,312])rect(x,16,104,10,white,5)
},[960,810])
