const {path:p,rect:r,oval:o,dot:d,line:l,at,group:g,milk,white}=require("../draw.cjs")
const {seal,blossom}=require("./motifs.cjs")
const ink="2b2034"
function palette(n,v){
    return [
        ["ffbc83","ffcf9f","f6ac6f","ed996b"],
        ["85402f","ac5437","713731","bd6642"],
        ["ffc572","724038","fff3cd","e88440"],
        ["ff9940","585074","ffedce","aa8166"],
        ["e8fafa","ffc237","72dbd8","ff8466"],
        ["85cc5f","feaa44","48c5c6","f89588"],
        ["79f4c0","ff9cc9","b2a1ff","74dffc"],
        ["fca987","b85f3e","ffddba","894638"],
        ["ff654c","bd89ed","ff9161","ed5268"]
    ][n-1][v%4]
}
function head(t,v,expr,uniform=false){
    const {n,main,light,trim,accent,deep,shade}=t
    const joy=expr==="joy",shock=expr==="surprise",blink=expr==="blink"
    const c=palette(n,v),eye=n===5?"7fffe2":ink
    const hair=n===8?["f2a344","4b262b","ffcf65","693939"][v%4]:n===9?deep:ink
    const fur=["ad5932","452f39","cc7b3b","88412f"][v%4]
    const human=[1,2,8,9].includes(n)
    const wrap=n===2&&v%2===1&&(!uniform||v===5)
    if(human){
        if(n===8){
            for(const x of [38,106])o(x,80,24,39,hair)
            o(72,12,39,9,null,main,7)
        }
        if(n===9){
            for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
                p("20 43Q57 42 57 4Q81 42 49 63",trim)
                p("28 47Q54 44 61 24Q68 48 49 63",light)
            })
        }
        if(n===1){
            if(v%4===0)for(const x of [34,110]){
                d(x,29,21,hair);r(x-18,33,36,9,main,4)
            }
            else if(v===2){
                r(18,33,108,81,hair,32)
                r(51,8,42,26,hair,13);r(52,25,40,8,main,4)
            }
            else r(26,21,92,91,hair,32)
        }
        if(n===2){
            if(v%4===0){
                for(const [x,y,size] of [[30,72,22],[113,72,22],[72,28,26],[40,41,26],[103,41,26]])d(x,y,size,hair)
            }else if(v===2){
                d(41,26,24,hair);d(100,26,24,hair)
                r(23,34,100,11,trim,5)
            }else if(wrap){
                o(72,49,53,43,accent)
                p("20 43Q54 37 115 12Q135 38 114 60H20Z",main)
                l("27 42L111 21M52 53L121 34",trim,6)
            }
        }
        o(72,67,51,46,hair)
        for(const x of [27,117]){
            d(x,82,12,c)
            if(v%2===0||n===2)d(x,96,n===2?7:4,trim)
        }
        r(29,43,86,80,c,37)
        if(wrap){
            p("19 61L24 40Q72 26 120 40L125 61Q72 45 19 61",accent)
            l("31 48Q72 36 113 48",trim,5)
        }else if(v%2===0){
            p("24 75Q16 24 72 24Q127 24 120 72Q103 61 97 42Q75 66 40 56L24 75",hair)
            if(n===1&&v%4===0)blossom(110,45,.69)
        }else{
            p("24 72Q15 34 47 28Q65 9 105 27L120 17Q129 50 91 55Q72 58 47 48L24 72",hair)
        }
    }else if(n===5){
        l("72 48V18",deep,7);d(72,14,10,trim);d(69,11,4,white)
        const corner=[29,13,44,20][v%4]
        r(8,60,128,40,accent,12)
        r(17,27,110,96,c,corner)
        r(21,46,102,58,deep,corner*.77)
    }else{
        if(n===3){
            for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
                if(v%2===0)p("11 47C34 28 51 3 55 17Q66 39 52 75Z",fur)
                else p("14 44Q46 18 61 52C84 105 41 101 34 72Z",fur)
            })
        }
        if(n===4){
            for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
                p("4 47L48 13Q56 9 57 22L54 74Z",c)
                p("20 46L45 25L47 56Z","f88988")
            })
        }
        if(n===6){
            for(const [x,y,a] of [[44,41,-29],[72,34,2],[103,40,24]])at(x,y,1,()=>{
                p("-19 6Q-10 -25 0 -28Q12 -29 18 10",accent)
            },a)
            if(v%2===1)for(const x of [22,122])o(x,76,15,29,trim)
        }
        if(n===7){
            for(const x of [42,102]){
                l("72 53Q"+x+" 47 "+x+" 19",c,7)
                d(x,17,10,trim);d(x+2,14,4,milk)
            }
            o(72,84,66,15,c)
        }
        r(19,35,106,88,c,n===7?43:38)
        if(n===3){
            o(49,75,22,25,fur)
            o(72,102,37,22,milk)
        }
        if(n===4){
            if(v%2===0)for(let j=-1;j<2;j++)p((63+16*j)+" 35h17l-9 "+(j===0?24:15)+"Z",ink+"60")
            else p("43 122Q72 108 72 66Q72 107 103 122Z",milk)
            for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
                l("40 91l24 -5M41 99l22 4",ink,3)
            })
        }
        if(n===6){
            r(24,79,96,46,"e5eea0",23)
            o(61,89,3,4,deep);o(83,89,3,4,deep)
        }
    }
    const ey=n===6?67:n===5?71:78
    for(const x of [52,92]){
        if(shock)l((x-6)+" "+(ey-16)+"q6 -5 12 0",ink,3)
        if(joy||blink)l((x-8)+" "+ey+(joy?"q8 -12 16 0":"h16"),eye,5)
        else{
            if(n!==5&&(shock||n===3||n===2))o(x,ey,12,14,milk)
            o(x-2,ey,n===7?11:7,n===7?14:10,eye)
            if(n!==5)d(x,ey-4,2.7,white)
        }
    }
    if(v===3&&human){
        l("35 74Q37 94 53 94Q68 94 69 77H75Q78 94 91 94Q107 94 109 74",n===2?trim:deep,4)
    }
    if(n===3||n===4){
        p("61 89Q72 85 83 89Q85 93 72 99Q59 93 61 89",n===3?ink:"ac4859")
        if(n===3&&!shock)r(68,102,13,16,"eb6176",7)
    }else if(n!==5&&n!==6)for(const x of [42,102])o(x,92,9,5,"ff76688a")
    const y=n===5?89:103
    if(shock)o(72,y,8,9,eye)
    else if(joy&&n!==5){
        p("55 98H89Q87 117 72 116Q57 117 55 98",ink)
        o(72,111,9,4,"ff7b82")
    }else if([3,4].includes(n))l("57 100q6 10 15 0q8 10 15 0",eye,3)
    else l("62 "+y+"q10 10 20 0",eye,4)
}
// The courier portraits use the full head. In a room the head, shoulders
// and waist follow the original waterfront cast's 144 by 184 frame.
function resident(t,v,expr){
    const {main,trim,accent,light,deep,n,shade}=t
    const coat=[main,accent,deep,main][v],skin=palette(n,v)
    const top=[0,v%2?17:8,v%2?6:2,v%2?33:12.5,12,4,6,7,0,4][n]
    const zoom=81/(123-top)
    if(n===8)for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
        p("26 144Q8 102 70 76Q72 97 60 108L69 106Q68 125 55 130L62 131Q54 149 26 144",milk)
    })
    p("35 146H109L113 184H31Z",n===8?milk:deep)
    p("31 155V113Q30 84 54 81L72 77L91 81Q113 84 113 113L110 155Z",coat)
    if(n===1||n===2||n===9)r(32,146,80,10,n===2?accent:shade,3)
    r(60,66,23,26,skin,8)
    if(n===1){
        l("87 84Q85 97 60 100V145 M60 113H77 M60 129H77",trim,4)
        for(const y of [113,129])d(78,y,3,light)
    }else if(n===2){
        p("39 87L71 141L104 87",trim)
        l("45 85L71 126L98 85",accent,8);d(71,128,7,light)
    }else if(n===3||n===4){
        p("36 88L72 124L108 88",v%2?light:trim);d(72,118,9,deep);d(72,118,5,trim)
    }else if(n===5){
        r(52,99,40,29,deep,6)
        l("59 113H68L73 106L78 119L84 113",light,4)
    }else if(n===6){
        p("48 86Q72 92 96 86Q119 160 72 159Q25 160 48 86","e5eea0")
    }else if(n===7){
        p("29 95Q72 122 115 95L112 108Q72 137 32 108Z",trim)
    }else if(n===8){
        p("29 94L91 151H111L47 82Z",trim)
    }else at(72,117,.42,()=>seal(t,trim))
    for(const side of [-1,1])g("translate(72 0) scale("+side+" 1)",()=>{
        const [x,y]=expr==="joy"?[59,66]:expr==="surprise"?[54,98]:[24,136]
        const elbow=expr==="joy"?107:134
        const sleeve=n===6?skin:coat
        l("29 99L48 "+elbow,sleeve,24)
        l("48 "+elbow+"L"+x+" "+y,skin,17)
        d(x,y,12,skin)
        if([1,2,8,9].includes(n))d(x-8,y-5,6,skin)
    })
    at(72-72*zoom,-top*zoom,zoom,()=>head(t,v,expr))
}
module.exports=(t,add)=>{
    for(let i=0;i<4;i++)for(const pose of ["calm","surprise","joy"])
        add(i+pose,144,184,()=>resident(t,i,pose),1.85)
}
module.exports.head=head
