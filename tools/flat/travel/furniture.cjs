const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,many,glint,star,milk,white}=require("../draw.cjs")
const {seal,leaf,lantern,blossom,cloud}=require("./motifs.cjs")

// Pictures have their own skyline. The other two shelf arrangements are
// freestanding ornaments; their baseline sits directly on the shelf.
function picture(t){
    const {n,deep,shade,main,accent,light,trim,sky,land}=t
    if([1,2,6,8].includes(n)){
        p("15 16L53 0L91 16",null,shade,4)
        r(8,10,90,101,deep,4);r(13,15,80,89,milk,2)
        r(20,21,66,79,sky,2)
        d(68,39,12,n===8?milk:light)
        if(n===1){
            p("20 75Q37 37 52 65Q61 57 86 76V100H20Z",accent)
            l("18 42L45 61L72 53M32 50L43 36",deep,3)
            for(const [x,y] of [[66,54],[38,44],[31,51]])blossom(x,y,.44)
        }else if(n===2){
            p("20 83Q47 64 86 72V100H20Z",main)
            p("47 92L51 53L32 44H38L52 50L66 35L58 53L56 90Z",deep)
            o(37,41,17,7,shade);o(60,37,29,8,shade);o(72,52,14,5,shade)
        }else if(n===6){
            p("20 67L45 41L86 73V100H20Z",shade)
            p("20 90L72 48L85 65V100H20Z",main)
            for(const a of [-33,0,45])leaf(36,99,.38,a,deep)
        }else{
            cloud(44,79,.3,white);cloud(58,92,.29,milk)
            star(48,52,34,trim)
        }
    }else{
        r(7,15,92,96,shade,10);r(12,21,82,84,deep,6)
        if(n===3){
            o(52,65,33,33,main);at(52,64,.55,()=>seal(t,milk))
        }else if(n===4){
            d(60,51,21,trim);d(67,44,18,deep)
            p("22 99V59L43 72Q55 67 62 72L84 59V99Z",main)
            l("36 83h5 M62 83h5",milk,4)
        }else if(n===5){
            r(18,34,69,55,shade,5)
            l("21 62H34L42 46L55 78L68 54L75 62H84",light,5)
            r(26,94,34,4,trim,2)
        }else if(n===7){
            d(50,63,22,accent);at(50,63,1,()=>o(0,0,36,9,null,trim,4),-33)
            glint(29,40,17);glint(75,84,12)
        }else{
            d(50,63,33,main)
            p("25 90L43 46H60L82 90Z",deep);p("43 45L38 71L51 60L64 78L60 45Z",light)
            for(const x of [38,53,64])glint(x,x%2?34:41,10,trim)
        }
    }
}
function curio(t){
    const {n,deep,shade,main,accent,light,trim}=t
    switch(n){
    case 1:
        // Celadon teapot and a matching cup.
        l("72 63Q103 49 99 72Q96 88 71 82",accent,8)
        p("34 65L7 50L15 71L36 87Z",accent)
        o(55,75,31,34,accent);o(50,73,23,29,"62c5a1")
        r(29,45,54,9,deep,4);d(55,40,7,trim)
        blossom(45,76,.56);r(34,105,42,7,deep,3)
        p("72 94H106L100 111H78Z",main);r(70,92,36,6,trim,3)
        break
    case 2:case 6:
        for(const a of [-45,-14,22,55])leaf(55,76,.96,a,n===2?(a<0?accent:deep):(a>0?main:shade))
        p("26 62H84Q102 90 76 111H34Q9 89 26 62Z",main,deep,4)
        r(17,58,77,11,shade,4)
        if(n===2)many(4,i=>p((20+18*i)+" 80l9 -9 9 9 -9 9Z",i%2?trim:milk))
        else for(const [x,y] of [[39,79],[63,93],[74,78]])d(x,y,7,light)
        break
    case 3:case 4:
        for(let i=0;i<3;i++){
            const x=5+i*12,h=39+i*9
            r(x,111-h,11,h,i===0?accent:i===1?shade:trim,2);r(x,116-h,11,4,milk)
        }
        d(72,79,30,n===3?"beda44":accent,deep,3)
        if(n===3)l("46 79Q69 78 71 52M73 105Q73 83 99 80",milk,6)
        else l("56 59Q91 62 95 93M50 72Q77 68 86 102M48 91Q78 86 81 55",deep,4)
        break
    case 5:case 7:
        r(21,101,65,11,deep,4)
        p("37 102H70L64 65H41Z",shade)
        if(n===5){
            r(9,24,89,61,deep,11);r(15,30,77,43,main,7)
            for(const x of [39,68])r(x,39,9,22,light,4)
            r(34,78,40,4,trim,2)
        }else{
            o(54,56,28,41,accent);o(54,47,19,23,white);d(54,47,13,deep)
            d(49,43,5,trim);r(13,75,83,10,trim,5)
        }
        break
    case 8:case 9:
        l("52 105V60 M20 42Q17 79 52 76Q88 83 86 43",shade,8)
        for(const x of [20,52,86]){
            const y=x===52?19:36
            r(x-8,y,16,27,main,4)
            if(n===9)at(x,y-7,.21,()=>seal(t,trim))
            else star(x,y,29,light)
        }
        r(22,99,62,12,deep,6)
    }
}
function trophy(t){
    const {n,deep,shade,main,accent,light,trim}=t
    if(n===1){
        l("25 107L25 16L74 16",deep,6);r(13,104,75,8,shade,4)
        lantern(t,67,51,1.12)
    }else if(n===2||n===6){
        o(53,66,43,46,shade);o(53,63,38,41,main)
        at(53,63,.74,()=>seal(t,trim))
        if(n===2)for(const x of [9,97])l(x+" 48v34",accent,6)
        else l("26 86L19 93 M78 87L84 95",deep,6)
        r(22,103,63,9,deep,4)
    }else if(n===3||n===8){
        if(n===3){
            l("30 36Q-5 28 20 57L48 62 M75 36Q110 28 85 57L56 62",main,6)
            p("24 22H82Q81 69 60 74V89L77 102H29L46 89V74Q24 69 24 22",trim,shade,4)
            at(53,46,.31,()=>seal(t,shade))
        }else{
            for(let x=28;x<=80;x+=13)l(x+" 43V91",shade,3)
            l("20 26Q47 53 89 23 M16 20Q11 91 55 95Q93 89 90 20",main,9)
            l("55 86V108",main,12)
        }
        r(20,99,67,13,deep,5)
    }else if(n===4||n===5){
        if(n===4)p("10 66L9 12L37 29Q54 22 70 29L96 12V73Z",shade)
        d(53,65,44,deep);d(53,65,37,n===5?light:milk)
        l("53 32v5M53 92v4M23 65h4M80 65h4",main,5)
        l("40 54L53 65L71 47",deep,6);d(53,65,5,main)
        l("24 109l12 -9M80 109l-12 -9",deep,6)
    }else if(n===7){
        at(48,53,1,()=>{o(0,0,44,31,null,trim,4);o(0,0,28,43,null,light,4)},34)
        d(48,53,19,trim);d(86,75,10,accent);d(20,25,11,main)
        r(26,103,60,8,trim,4);r(48,85,11,22,trim,4)
    }else{
        at(52,58,.93,()=>seal(t,main))
        p("12 67H95L71 98H37Z",deep);r(9,67,88,10,shade,5);r(23,100,62,12,deep,5)
    }
}
function counter(t){
    const {n,deep,shade,main,accent,light,trim}=t
    for(const x of [25,251]){
        p(x+" 8h30l-5 31h-19Z",shade)
        r(x+4,33,22,6,trim,2)
    }
    if([2,4,6,9].includes(n)){
        r(15,6,274,18,shade,4)
        many(13,i=>at(32+i*20,13,1,()=>{
            if(n===2||n===9)p("-10 0L0 14L10 0Z",i%2?trim:light)
            if(n===4)o(0,5,9,7,i%2?accent:main)
            if(n===6)leaf(0,0,.24,i%2?150:185,i%2?main:light)
        }))
    }else{
        r(12,7,280,16,main,6);r(47,11,210,7,shade,3)
        for(const x of [22,275])d(x,14,4,trim)
        if(n===3)for(const x of [71,127,183,239]){
            l(x+" 15h13",milk,5);for(const y of [12,17]){d(x,y,3,milk);d(x+13,y,3,milk)}
        }
        if(n===5||n===7)many(5,i=>r(61+i*39,11,26,6,i%2?accent:light,3))
        if(n===1)for(const x of [66,239])blossom(x,16,.47)
        if(n===8)for(const x of [66,239])star(x,16,15,trim)
    }
    r(0,0,304,10,deep,5);r(2,0,300,5,trim,2)
}
function basket(t){
    const {n,deep,shade,main,light,trim,accent}=t
    p("3 21H227Q212 46 184 46H46Q18 46 3 21Z",deep)
    o(115,20,112,19,shade);o(115,22,97,11,light);o(115,19,85,8,trim)
    p("7 27Q114 44 223 27L208 38Q119 52 22 38Z",main)
    many(12,i=>at(27+16*i,32,1,()=>p("-6 0L0 6L6 0Z",i%2?trim:accent)))
}
module.exports={picture,curio,trophy,counter,basket}
