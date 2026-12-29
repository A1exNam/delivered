// Original vector source for the game. A sprite has a logical drawing space
// and a separate PNG resolution. All fills are opaque spot colours by default.
const fs = require("node:fs")
const sharp = require("sharp")
const source = fs.readFileSync("docs/ART_MANIFEST.csv", "utf8").trim().split("\n").slice(1)
const catalog = new Map(source.map(row => {
    const [key,,w,h] = row.split(",")
    return [key, [+w,+h]]
}))
const ink="182e4b", marine="245492", blue="3474da", teal="087d80", sea="32bcb3",
      mint="85dfca", pink="ff99a8", tomato="f04e38", red="cd3540", gold="ffbd35",
      sun="ffdf75", orange="fc823f", milk="fff8e9", white="ffffff", plum="512e47"
const dirs = ["suburbs","downtown","hills","construction","chaos"]
let svg="", serial=0
const keys = new Set(), jobs=[]
const check = process.argv[2] === "--check"
const filter = new RegExp(check ? ".*" : (process.argv[2] || ".*"))
function art(key,w,h,draw,res=catalog.get(key)) {
    if (keys.has(key)) throw Error("Duplicate drawing " + key)
    keys.add(key)
    if (!filter.test(key)) return
    if (!res) throw Error("No dimensions for " + key)
    // High-DPI art for cables, platform edges, water and moving vehicles.
    if(key.startsWith("mech/"))res=res.map(n=>n*(res[0]>=376?2:3))
    svg=""; serial=0
    draw(key.split("/").pop())
    if (!svg || /NaN|undefined/.test(svg)) throw Error("Invalid drawing " + key)
    const xml='<svg xmlns="http://www.w3.org/2000/svg" width="'+res[0]+'" height="'+res[1]+
        '" viewBox="0 0 '+w+' '+h+'" preserveAspectRatio="none" stroke-linejoin="round" stroke-linecap="round">'+svg+'</svg>'
    const file="art/"+key+".png"
    const image=sharp(Buffer.from(xml)).ensureAlpha().png({compressionLevel:9})
    if(check) jobs.push(image.toBuffer().then(bytes=>{
        if(!fs.readFileSync(file).equals(bytes)) throw Error("Modified drawing: "+file)
    }))
    else jobs.push(image.toFile(file))
}
function paint(c,k,s){
    // Keep silhouettes flat. Cords, expressions and open highlights are
    // independent linework, never a stroke around a filled shape.
    if(check && c && s) throw Error("Outline around a filled shape in "+[...keys].at(-1))
    return ' fill="'+(c?"#"+c:"none")+'"'+(s?' stroke="#'+k+'" stroke-width="'+s+'"':"")
}
function rect(x,y,w,h,c,r=0,k,s){
    svg+='<rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'" rx="'+r+'"'+paint(c,k,s)+'/>'
}
function oval(x,y,a,b,c,k,s) {
    svg+='<ellipse cx="'+x+'" cy="'+y+'" rx="'+a+'" ry="'+b+'"'+paint(c,k,s)+'/>'
}
function dot(x,y,r,c,k,s){ oval(x,y,r,r,c,k,s) }
function path(d,c,k,s){svg+='<path d="M'+d+'"'+paint(c,k,s)+'/>'}
function line(d,c,s){path(d,null,c,s)}
function group(t,fn,alpha=1){
    svg+='<g transform="'+t+'" opacity="'+alpha+'">'
    fn()
    svg+="</g>"
}
function at(x,y,scale,fn,angle=0){
    group("translate("+x+" "+y+") rotate("+angle+") scale("+scale+")",fn)
}
// Every atlas cell gets a gutter to prevent cross-sampling in mip levels.
function cell(x,y,w,h,drawWidth,drawHeight,fn){
    const id = "c"+(++serial)
    svg+='<clipPath id="'+id+'"><rect x="'+x+'" y="'+y+'" width="'+w+'" height="'+h+'"/></clipPath><g clip-path="url(#'+id+')">'
    group("translate("+x+" "+y+") scale("+w/drawWidth+" "+h/drawHeight+")",fn)
    svg+='</g>'
}
function star(x,y,size,c=gold){
    at(x,y,size/100,()=>path("0 -47 Q6 -47 9 -40 L19 -20 L42 -17 Q54 -15 45 -5 L28 11 L32 35 Q33 46 23 41 L0 29 L-23 41 Q-33 46 -32 35 L-28 11 L-45 -5 Q-54 -15 -42 -17 L-19 -20 L-9 -40 Q-6 -47 0 -47",c))
}
function heart(x,y,size,c=red) {
    at(x,y,size/100,()=>path("0 43 C-19 30 -47 10 -47 -13 A26 26 0 0 1 0 -28 A26 26 0 0 1 47 -13 C47 10 19 30 0 43",c))
}
function glint(x,y,size,c=white) {
    at(x,y,size/100,()=>path("0 -50 Q6 -6 49 0 Q6 6 0 50 Q-6 6 -49 0 Q-6 -6 0 -50",c))
}
function many(n,fn){for(let i=0;i<n;i++)fn(i)}
function wheel(){
    dot(50,50,50,ink)
    dot(50,50,32,"425575")
    dot(50,50,25,milk)
    dot(50,50,11,ink)
    many(4,i=>group("rotate("+90*i+" 50 50)",()=>dot(50,31,3,"8293aa")))
}
async function finish(){
    await Promise.all(jobs)
    if (!jobs.length) throw Error("No matching art keys")
    for(const key of catalog.keys()) if(!keys.has(key))throw Error("Missing drawing "+key)
    console.log(check?"Verified":"Rendered", jobs.length, "sprites and sheets")
}
module.exports={art,rect,oval,dot,path,line,group,at,cell,star,heart,glint,many,wheel,dirs,finish,
    ink,marine,blue,teal,sea,mint,pink,tomato,red,gold,sun,orange,milk,white,plum}
