// Furniture is drawn from the top down. The first pixel of a counter is
// the contact plane, even when only a slim shelf fits above the sill.
const {rect,oval,dot,path,line,at,group,many,ink,teal,sea,mint,
    tomato,gold,orange,milk,white,red,sun}=require("./draw.cjs")
const walnut="804342", oak="c56a44", honey="eda65e", ivory="fff3d3"

// A turned wooden console, with slightly splayed legs and brass pulls.
function consoleTable(){
    for(const dir of [1,-1])group("translate("+(dir==1?0:248)+" 0) scale("+dir+" 1)",()=>{
        path("18 21H34L29 37Q31 41 27 44L25 55H15L16 43Q12 39 16 34Z",walnut)
        path("18 27H27L22 53H16Z",oak)
        rect(14,34,17,5,honey,2)
        rect(14,52,13,3,walnut,1)
    })
    rect(9,3,230,26,walnut,6)
    for(const x of [14,126]){
        rect(x,10,108,15,oak,4)
        line(x+6+" 13h78m6 0h8",honey,2)
        rect(x+41,16,26,6,walnut,3)
        rect(x+43,15,22,4,sun,2)
    }
    lip()
}
function lip(){
    rect(0,0,248,9,walnut,4.5)
    rect(0,0,248,6,honey,3)
    line("6 2H81M90 2H107M220 2H240",ivory,2)
}
// A scalloped linen runner pinned to rose-coloured swags.
function banquet(){
    rect(6,1,236,23,walnut,4)
    rect(10,4,228,20,"b4434d",2)
    for(const x of [4,84,164])at(x,0,1,()=>{
        path("0 1H80Q76 18 40 22Q4 19 0 1Z","ef7270")
        path("0 1H80C65 18 22 17 0 1Z","ffafa0")
        path("0 1H80Q43 24 0 1Z",ivory)
        line("13 11Q43 23 68 10",milk,1.9)
    })
    for(const x of [7,84,164,241])at(x,7,1,()=>{
        path("-4 0L-8 15L-3 13L0 17L4 2L8 13L3 11Z","ffbd56")
        oval(-4,1,5,4,red);oval(4,1,5,4,red)
        dot(0,0,4,sun)
    })
    rect(0,0,248,6,milk,3)
    rect(4,4,240,2.4,gold,1)
}
function cafeTable(){
    rect(6,2,236,22,walnut,4)
    rect(10,7,228,14,oak,3)
    line("19 12Q58 8 85 12M179 11q15 -2 41 1M166 17h30m10 0h20M30 17h34",honey,2)
    for(const x of [13,219])at(x,3,1,()=>{
        path("0 0H16L14 17H2Z",teal)
        dot(8,10,2.5,sun)
    })
    lip()
    path("41 0H207L205 17Q201 21 198 18Q192 15 184 18T160 18T136 18T112 18T88 18T64 18T43 17Z",ivory)
    for(const x of [51,190]){
        path(x+" 0h7l-1 19h-5Z",tomato)
        line((x+10)+" 2v14",tomato,1.7)
    }
    line("45 5H201","ffd9a1",2)
}
function worktop(){
    rect(9,2,230,22,ink,4)
    rect(13,10,222,10,"396481",3)
    rect(0,0,248,12,"9f5143",4)
    rect(1,0,246,7,"fbb05c",3)
    for(const x of [7,213]){
        rect(x,0,28,14,"cedfcb",3)
        path(x+" 6h28v5q0 3 -3 3h-22q-3 0 -3 -3Z","679da7")
        for(const dx of [6,21])dot(x+dx,9,2,ink)
    }
    for(const x of [58,125])rect(x,13,61,4,"76aeae",2)
    line("45 2H102M111 2H119",ivory,2)
}
function coachTable(){
    path("14 4H234Q222 22 203 22H45Q26 22 14 4Z","123858")
    rect(29,9,190,10,"52798d",4)
    for(const x of [38,203])dot(x,14,3,ivory)
    rect(0,0,248,12,"89c5bf",6)
    rect(0,0,248,7,ivory,3)
    line("64 15H184",ink,3)
}
// A padded mat for loads that do not belong on a china plate.
function mat(){
    path("4 1H128Q132 1 131 5L122 12Q120 14 116 14H16Q12 14 10 12L1 5Q0 1 4 1Z","ac4743")
    rect(0,0,132,9,ivory,4.5)
    rect(6,6,120,5,"f59c4f",2.5)
    for(const x of [13,25,103,115])line(x+" 8h4",milk,1.8)
}
// A single inset follows the full playable width, with no upright posts.
function inlay(){
    oval(56,5,56,5,"075d6b")
    oval(56,4,52,3.8,sea)
    path("9 5Q37 -1 87 3Q36 3 19 6Z",mint)
}

function coffeeBar(){
    // The top edge follows the underside of the playable, inclined awning.
    path("8 24L144 6V193H8Z","16435b")
    path("17 32L135 15V109H17Z","217578")
    path("17 33L135 17V32L17 53Z","1c5e67")
    for(const x of [10,132]){
        rect(x,x==10?27:13,10,170,"9a4940",3)
        rect(x+2,x==10?27:13,4,162,honey,2)
    }
    rect(20,54,62,7,"144653",2)
    rect(20,54,62,3,honey,1)
    for(const x of [26,44,62])at(x,36,1,()=>{
        rect(0,2,14,16,x==44?tomato:ivory,3)
        rect(0,0,14,5,walnut,2)
        oval(7,11,3,4,x==44?ivory:oak)
    })
    // Pendant, enamel coffee pot and a sprig in a blue vase.
    line("112 18V38",ink,3)
    dot(112,47,7,sun)
    path("95 46Q96 33 112 33T129 46Z",orange)
    rect(94,45,36,5,gold,2.5)
    for(const x of [100,113,125])at(x,56,1,()=>line("0 0V4",sun,2),x-113)
    at(88,65,1,()=>{
        oval(22,20,10,9,null,ink,5)
        path("2 16L-6 7L-12 8L0 26H5Z",ivory)
        path("3 8H22L25 33Q24 38 20 38H2Q-2 37 -1 33Z",ivory)
        path("18 9L22 9L25 33Q24 38 20 38H12Z","e8ba86")
        rect(1,6,23,5,tomato,2.5);dot(12,4,4,ink)
        rect(0,27,24,4,tomato,2)
    })
    path("32 91Q16 84 23 73Q33 74 34 85Q30 69 39 67Q46 79 36 87Q42 77 48 81Q49 88 34 93Z",mint)
    path("23 90H43L40 104H26Z",sea)
    rect(4,106,144,82,walnut,6)
    rect(9,112,134,74,oak,3)
    many(8,i=>rect(15+i*16,116,3,66,"a85541",1.5))
    rect(0,103,152,11,walnut,5)
    rect(0,102,152,7,ivory,3)
    rect(14,122,124,54,walnut,22)
    rect(14,119,124,54,teal,22,sun,3)
    line("54 127H98M54 165H98",mint,2)
    for(const x of [24,128])dot(x,146,2.4,gold)
    rect(1,184,150,9,walnut,4)
    rect(6,183,140,4,honey,2)
}
module.exports={consoleTable,lip,banquet,cafeTable,worktop,coachTable,mat,inlay,coffeeBar}

// Mementos sit in the recessed shelves of the neighbours' apartments.
function photo(){
    rect(3,3,80,54,"573647",5)
    rect(0,0,80,54,"efad4c",4)
    rect(4,4,72,46,ivory,2)
    rect(8,8,64,38,"e68478",2)
    for(const x of [3,67])rect(x,49,10,7,walnut,2)
}
function songBook(){
    path("1 5Q21 -1 44 6Q65 -1 87 5V54Q67 50 44 56Q24 50 1 54Z",red)
    for(const x of [4,45])at(x,0,1,()=>{
        path("0 2Q19 -2 39 5V52Q19 46 0 50Z",milk)
        many(5,i=>line("5 "+(15+i*6)+"q12 -2 28 1","cfa47e",1.3))
    })
}
function bench(){
    for(const x of [15,98]){
        rect(x,4,8,50,ink,3)
        rect(x-4,51,16,5,ink,2)
    }
    for(const y of [0,14,30]){
        rect(1,y,118,12,walnut,4)
        rect(1,y,118,9,y==30?honey:oak,3)
        for(const x of [19,102])dot(x,y+5,2,sun)
    }
    for(const x of [6,108])rect(x,22,6,17,teal,3)
}
function icebox(){
    rect(3,0,44,58,"387a88",7)
    rect(4,0,38,56,mint,6)
    rect(4,20,39,3,teal,1.5)
    for(const y of [8,28])rect(8,y,4,10,ivory,2)
    for(const x of [11,33])rect(x,56,6,4,ink,2)
    line("17 4H32",ivory,2.4)
}
function pulley(){
    rect(31,1,8,26,ink)
    path("23 1H47L44 14H26Z",orange)
    line("35 34v9q4 12 -7 12q-8 0 -7 -8",ink,5)
    dot(35,27,14,teal);dot(35,27,9,gold);dot(35,27,4,ink)
}
module.exports.keepsakes=[photo,songBook,bench,icebox,pulley]
