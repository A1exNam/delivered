// Three travel posters. Keep the open sky above the bay for the title and arc.
const {art,rect,oval,dot,path,line,group,at,many,glint,star,ink,milk,white,teal,mint,tomato,gold,sun,orange,red}=require("./draw.cjs")
const hours=[
    ["noon","a0e3ef","fffdf1","ffda62","73c8d5","52adc2","1d90a2","39bbc0","96e7d8"],
    ["golden","ffc494","ffe6bd","fff0b6","f9a383","d97477","8d5473","509eac","ffd4a5"],
    ["blue","344977","506498","fff1b9","465f92","354c79","232f55","285381","80b1cb"]
]
function cloud(){
    path("0 0 Q2 -16 23 -16 H53 C50 -45 89 -66 111 -44 C125 -102 204 -92 204 -38 C232 -49 253 -36 255 -20 H298 Q319 -20 326 0Z",white)
}
function sail(){
    path("0 0 H78 L66 11 H13Z",ink)
    path("39 -81 V-6 H3Z",milk)
    path("44 -64 L71 -6 H44Z",tomato)
    path("44 -82 L69 -78 L44 -73Z",gold)
    line("11 17 H58",milk,3)
}
function light(){
    path("0 0 L13 -110 H46 L58 0",milk)
    path("8 -65 L12 -93 H48 L51 -65Z M3 -21 L6 -49 H52 L56 -21Z",tomato)
    path("36 -108 H46 L58 0 H44Z","df513c68")
    rect(24,-79,10,12,ink,4)
    rect(22,-15,14,15,ink,6)
    rect(13,-139,33,31,ink)
    rect(17,-133,24,17,sun)
    line("29 -133 V-117",ink,2.5)
    line("5 -114 V-106 H54 V-114 M5 -113 H54",ink,2)
    rect(2,-110,55,7,ink,2)
    path("6 -137 Q27 -164 53 -137Z",tomato)
    rect(5,-139,49,5,red,2)
    line("29 -149 V-157",red,3)
    dot(29,-158,3,red)
}
function village(){
    const facades=["ffe2ad","fff3d3","ff957b","ffd383"]
    for (const [x,y,w,h] of [[-4,410,86,81],[81,388,42,102],[146,434,71,61],[214,421,55,68],[257,451,54,44],[320,463,40,33],[701,432,69,50],[749,451,51,37]]){
        rect(x,y,w,h,facades[h%4])
        rect(x+w*.72,y,w*.28,h,"ed9977")
        path(x+" "+y+"l"+w*.33+" -19h"+w*.39+"l"+w*.28+" 19Z",tomato)
        for(let v=y+9;v<y+h-7;v+=19){
            for(let u=x+8;u<x+w*.63;u+=16)rect(u,v,7,10,"469295",2)
        }
    }
}
function wheel(){
    dot(0,0,101,null,milk,6)
    dot(0,0,86,null,milk,3)
    many(14,k=>group("rotate("+(k*360/14)+")",()=>{
        line("0 0V-100",milk,3)
        dot(0,-101,9,k%2?tomato:"a94658")
        dot(0,-101,4,milk)
    }))
    line("-46 137L0 0L46 137","95405b",11)
    dot(0,0,17,milk)
    star(0,0,26,tomato)
}
function viaduct(){
    for(const x of [287,652]){
        path(x+" 463 v-135 h18 v135","2a3555")
        rect(x-4,316,26,29,"232f55",3)
        dot(x+9,311,4,"ff9471")
        for(const side of [-1,1]){
            group("translate("+(x+9)+" 323) scale("+side+" 1)",()=>{
                line("0 0 Q66 120 183 120","98a5bb",4)
                for(let j=1;j<9;j++){
                    let f=j/9
                    let xx=132*f+51*f*f
                    line(xx+" "+(120*(2*f-f*f))+"V136","8290b1",2)
                    dot(xx,136,3,sun)
                }
            })
        }
    }
    rect(0,461,1460,10,"1f3254")
}
for(const [hour,sky,fog,disk,far,hills,near,water,foam] of hours){
    const night=hour=="blue", fair=hour=="golden"
    art("coast/"+hour,1460,612,()=>{
        rect(0,0,1460,612,sky)
        if(night) {
            many(43,i=>{
                const x=22+i*37%1460,y=30+i*i*9%302
                if(x>692 || y>238 || y<90)glint(x,y,i%3?5:11,"ffeacc")
            })
            dot(530,64,39,disk)
            dot(512,51,35,sky)
        } else dot(fair?537:559,fair?435:413,fair?99:76,disk)
        for(const [x,y,s] of [[-110,367,.96],[305,358,.5],[709,185,.61],[962,276,1.35],[1304,103,.64]]){
            group("translate("+x+" "+y+") scale("+s+")",()=>{
                cloud()
                rect(204,12,72,7,white,4)
                rect(309,12,42,7,white,4)
            },night?.09:fair?.42:.72)
        }
        path("0 320 Q114 289 273 383 T574 398 Q773 264 920 386 T1460 301 V505 H0Z",far)
        path("0 342 C148 311 272 449 416 443 S583 454 694 404 S917 391 1115 442 L1460 379 V509 H0Z",hills)
        if(night){
            many(36,i=>{
                let x=i*38,y=340+i*i*13%112
                if(i>9&&i<16)y+=77
                rect(x,y,39,490-y,"2d416a")
                if(i%5==0)line(x+24+" "+y+"v-23","2d416a",3)
                for(let row=y+9;row<480;row+=14)
                    for(let j=0;j<3;j++)if((row+i+j)%4<2)rect(x+6+j*10,row,5,6,i%5?fog:sun)
            })
            group("translate(0 94) scale(1 .8)",viaduct)
        } else if(fair) {
            at(428,398,.84,wheel)
            for(const x of [96,221,325,596,686]){
                path(x+" 451 l42 -47 42 47Z",milk)
                path(x+" 451 l42 -47 -12 47Z m42 -47 14 47 h28Z",tomato)
                rect(x,451,85,32,"dc645a")
                rect(x+32,456,19,30,near,9)
                path(x+42+" 410v-27l27 8 -27 7",red)
            }
        } else {
            village()
            at(642,469,.91,light)
            for (let [x,y,h] of [[144,443,51],[245,458,40],[313,486,61],[608,472,43],[621,469,60],[712,467,35],[722,467,44]]){
                oval(x,y-h*.35,h*.16,h*.69,"258b87")
            }
        }
        path("0 458 Q95 415 222 464 Q258 443 329 478 Q362 457 397 492 H518 Q572 458 609 457 Q650 435 720 462 Q793 440 826 465 H1460 V522 H0Z",near)
        rect(0,490,1460,122,water)
        rect(0,490,1460,4,foam)
        path("0 482 H288 L323 507 H0Z M580 469 H784 L819 500 H551Z",near)
        many(35,i=>rect(i*271%1460,499+(i*43%88),13+(37*i%79),i%2?3:5,i%5==0?near:foam,3))
        for(let j=0;j<6;j++)rect(497-12*(j%4),503+10*j,72-j*7,4,fair?disk:foam,2)
        at(fair?351:430,508,.78,sail)
        at(night?530:493,487,.36,sail)
    },[2190,918])
}
art("coast/gull",64,28,()=>path("0 0 Q24 -1 33 13 Q50 2 64 10 Q43 10 32 26 Q21 8 0 0",white),[128,56])
art("coast/rail",274,85,()=>{
    rect(0,25,274,5,"216b80")
    rect(0,53,274,5,"216b80")
    for (const x of [0,137]) {
        rect(x,5,10,80,"175571",1)
        rect(x-1,5,14,8,"133f5c",2)
    }
    rect(0,6,274,10,"155572")
    rect(0,6,274,3,"398297")
},[548,170])
art("coast/shadow",220,40,()=>oval(110,20,108,19,"10254080"),[440,80])
art("world/road",1280,108,()=>{
    rect(0,0,1280,108,"435675")
    rect(0,0,1280,9,"334763")
    rect(0,98,1280,10,"3e5070")
})
art("world/curb",320,24,()=>{
    rect(0,0,320,24,"fce1b7")
    rect(0,0,320,9,"fff4d7")
    many(10,i=>rect(1+i*32,10,15,14,"ef7656"))
})
art("world/lane_mark",120,6,()=>rect(0,0,120,6,milk,3))
for(const key of ["a","b"])art("world/cloud_"+key,326,88,()=>at(0,86,1,cloud))
