const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,milk}=require("../draw.cjs")

// The back half of the orbit passes behind the planet.
function planet(x,y,size,body,band){
    at(x,y,size,()=>{
        p("-49 0C-49 -21 49 -21 49 0C38 -12 -38 -12 -49 0",band)
        d(0,0,31,body)
        p("-49 0C-49 -4 -43 -8 -34 -10Q-49 -2 -32 1Q0 8 32 1Q49 -2 34 -10C43 -8 49 -4 49 0C49 19 -49 19 -49 0",band)
    },-26)
}

// Signs are drawn around the origin, in a 100 × 100 square.
function seal(t,c=t.trim){
    switch(t.n){
    case 1: // lotus
        for(const side of [-1,1])g("scale("+side+" 1)",()=>{
            p("1 31Q7 -2 48 -5Q42 29 1 31",c)
            p("2 22Q-3 -18 31 -30Q34 -14 30 -5Q13 1 2 22",t.light)
        })
        p("0 23Q-23 -10 0 -45Q23 -10 0 23",c)
        p("-29 35Q0 38 29 35Q0 50 -29 35",c)
        break
    case 2: // woven sun
        many(8,i=>at(0,0,1,()=>p("-6 -28 L0 -48 L6 -28Z",c),i*45))
        d(0,0,20,c);d(0,0,11,t.main)
        break
    case 3:
        p("-27 2C-50 13 -39 41 -17 34Q0 28 16 34C41 42 46 12 27 2C11 -17 -11 -17 -27 2",c)
        for(const [x,y,a] of [[-36,-12,-30],[-14,-29,-10],[14,-29,10],[36,-12,30]])at(x,y,1,()=>o(0,0,10,14,c),a)
        break
    case 4:
        p("-39 -3L-41 -39Q-41 -46 -32 -40L-13 -26Q0 -30 13 -26L32 -40Q41 -46 41 -39L39 -3C64 57 -62 55 -39 -3",c)
        l("-28 7q9 -14 18 0 M10 7q9 -14 18 0",t.deep,5);p("-6 13h12q-6 14 -12 0",t.deep)
        break
    case 5:
        many(8,i=>at(0,0,1,()=>r(-8,-46,16,24,c,3),45*i))
        d(0,0,35,c);d(0,0,18,t.deep);d(0,0,9,t.light)
        break
    case 6: // three-toed track
        p("0 -7C-18 -9 -39 31 -22 38Q0 44 22 38C39 31 18 -9 0 -7",c)
        for(const a of [-44,0,44])at(0,11,1,()=>p("-10 -34Q-11 -46 0 -59Q11 -46 10 -34C10 -16 -10 -16 -10 -34",c),a)
        break
    case 7:
        planet(0,0,1,c,c===t.accent?t.trim:t.accent)
        break
    case 8:
        for(const side of [1,-1])g("scale("+side+" 1)",()=>{
            p("0 17C0 -25 28 -12 48 -34Q50 -17 38 -7L48 -10Q43 8 29 10L37 10Q24 29 0 23",c)
        })
        o(0,-29,19,6,null,c,6)
        break
    case 9:
        p("0 46C-44 45 -44 6 -29 -15Q-29 1 -18 3Q-24 -23 -1 -48Q-1 -27 19 -12Q28 -7 27 -25C52 8 35 46 0 46",c)
        p("0 46Q-21 45 -6 21L3 1Q30 42 0 46",milk)
    }
}
function leaf(x,y,s,a,c){
    at(x,y,s,()=>p("0 0Q-24 -33 0 -65Q22 -30 0 0",c),a)
}
function cloud(x,y,s,c){
    at(x,y,s,()=>p("-108 0Q-104 -24 -70 -22Q-70 -50 -35 -42C-16 -96 54 -80 53 -34Q96 -36 103 0Z",c))
}
function blossom(x,y,s){
    at(x,y,s,()=>{
        many(5,i=>at(0,0,1,()=>o(0,-10,8,11,"ff9b9b"),72*i))
        d(0,0,5,"fff1ac")
    })
}
function lantern(t,x,y,s){
    at(x,y,s,()=>{
        l("0 19v27",t.trim,6);r(-12,-34,24,7,t.deep,2)
        r(-13,24,26,8,t.trim,2);r(-26,-28,52,54,t.shade,21)
        o(-2,-2,18,26,t.main);o(-4,-2,10,26,t.light)
        r(-20,-23,40,4,t.trim,2);r(-20,17,40,4,t.trim,2)
    })
}
module.exports={seal,leaf,cloud,blossom,lantern,planet}
