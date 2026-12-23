// Single-layer alternatives kept in Art.ITEMS for the editor and the
// original district catalogue. Use the same palette as the complete scenes.
const {art,rect,oval,dot,path,line,group,at,many,dirs,ink,marine,teal,sea,mint,
    pink,tomato,red,gold,sun,orange,milk,white}=require("./draw.cjs")
function tree(){
    oval(50,63,35,60,teal)
    oval(44,65,27,56,sea)
    line("50 55V173 M50 102L32 84 M50 78L62 64",ink,6)
}
function streetLamp(){
    rect(18,18,6,140,ink)
    rect(10,140,22,20,ink,5)
    rect(3,9,36,40,ink,8)
    rect(8,14,26,30,sun,3)
    rect(0,4,42,9,ink,4)
}
function skyline(seed){
    const colors=[marine,teal,"376591","287f9c","615c96"]
    many(26,i=>{
        let h=19+(i*39+seed*21)%69
        let x=19*i
        let tone=colors[seed]
        rect(x,100-h,21,h,tone,2)
        if(i%3==0)path(x+" "+(100-h)+"l10 -11 10 11Z",tone)
        for (let y=106-h;y<96;y+=12)rect(x+5,y,5,6,i%2?sun:mint,1)
    })
}
art("world/sky",320,180,()=>{
    rect(0,0,320,180,"a0e3ef")
    dot(222,120,30,sun)
})
art("world/lamp",42,160,streetLamp)
art("world/tree",100,180,tree)
art("world/mailbox",64,64,()=>{
    rect(27,22,9,42,ink)
    rect(2,4,60,31,tomato,8)
    rect(10,11,38,5,ink,2)
    rect(44,2,16,9,gold,2)
})
for (const key of ["bush_a","bush_b"])art("world/"+key,100,44,()=>{
    const leaf=key=="bush_a"?teal:sea
    path("0 43Q1 13 29 24Q46 -21 68 16Q80 12 81 26Q95 20 100 43Z",leaf)
    for(const x of [15,43,65,77])dot(x,20+x%15,4,key=="bush_a"?tomato:sun)
})
art("world/skyline",490,100,()=>skyline(0))
for(const [i,key] of dirs.entries()){
    const fill=[tomato,marine,teal,red,"8869b6"][i]
    art("districts/"+key+"/skyline",490,100,()=>skyline(i))
    art("districts/"+key+"/landmark",140,140,()=>{
        dot(71,46,42,[sun,pink,orange,sun,sea][i])
        rect(47,53,48,87,milk)
        path("29 54L71 9L112 54Z",fill)
        dot(71,74,13,ink)
        line("71 65V74L78 76",white,3)
        rect(62,106,18,34,fill,6)
    })
    art("districts/"+key+"/ground_prop",140,140,()=>{
        if(i%2)at(51,2,.85,streetLamp)
        else at(30,0,.77,tree)
        rect(20,122,100,18,fill,8)
    })
}
for(const side of ["left","right"]){
    art("room/shutter_"+side,62,212,()=>{
        rect(0,0,62,212,teal,4)
        many(13,i=>rect(5,6+i*15,52,10,sea,2))
    })
    art("room/curtain_"+side,64,202,()=>{
        group(side=="left"?"":"translate(64 0) scale(-1 1)",()=>{
            path("0 0H64Q60 63 22 114L42 202H0",red)
            path("11 0H28L12 119Z",tomato)
            rect(0,108,29,10,gold,4)
        })
    })
}
art("room/wall",140,100,()=>{
    rect(0,0,140,100,"ffbd81")
    rect(0,78,140,22,"d5654a")
})
art("room/tablecloth",210,30,()=>{
    rect(0,0,210,15,milk)
    many(10,i=>oval(i*21+10,14,10.5,16,milk))
})
art("room/mat",170,65,()=>{
    rect(4,4,162,57,tomato,6)
    rect(13,12,144,41,null,6,sun,4)
})
art("room/balcony",170,52,()=>{
    many(12,i=>rect(6+i*14,5,4,47,ink))
    rect(0,0,170,7,ink,3)
    rect(0,45,170,7,ink)
})
