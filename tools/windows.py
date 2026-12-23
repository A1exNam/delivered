"""Validate sweeps. No reference file is overwritten without --accept."""
from pathlib import Path
import csv, json, hashlib, itertools, collections, argparse

def fingerprint():
    h=hashlib.sha256()
    for folder in ('sim','data','content/levels','content/cargo'):
        for file in sorted(Path(folder).glob('*')):
            if file.suffix in ('.gd','.tres'):h.update(file.read_bytes())
    return h.hexdigest()
def load(path):
    rows=[json.loads(line) for line in open(path)]
    assert len(rows)==12000
    db={(r[0],r[1]):r for r in rows}
    assert len(db)==12000
    return db
def ranges(ns):
    for k,g in itertools.groupby(enumerate(sorted(ns)),lambda j:j[1]-j[0]):
        g=list(g)
        yield g[0][1],g[-1][1]
def wheel(tick):return round(224+70*tick/60+22*(tick/60)**2,3)

def hint_source(hints, intervals):
    photos = {}
    for row in intervals:
        if row[3] == "photo":
            photos.setdefault(row[-1], []).append(row[4:6])
    return ('class_name Hints\nextends RefCounted\n\nconst SOURCE := "' + fingerprint() +
            '"\nconst PHOTO_WINDOWS := ' + json.dumps(photos) +
            '\nconst WINDOWS := ' + json.dumps(hints) + '\n')

def build(db):
    intervals=[]; cases=[]; hints={}; covered=set(); fails=[]
    metrics=[]; tally=collections.defaultdict(set)
    for j,item in enumerate(json.load(open('tools/orders.json'))[0],1):
        id,title,cargo=item[:3]
        rows=[db[id,n] for n in range(199)]
        assert db[id,-1][2]==0 and db[id,-1][8]=='roof'
        stats=collections.defaultdict(list)
        for r in rows:
            _,n,stars,room,path,spec,reply,signature,reason,elapsed,parts,facts,cap,cups=r
            assert cap==0 and 'timeout' not in facts and sum(cups)==(4 if cargo=='CF' else 0),(id,n,cap,facts)
            if cargo in ('PZ','CF'):assert sum(a[8] for a in parts)==(5 if cargo=='PZ' else 4)
            tally[cargo].add(stars)
            if stars:
                stats['delivered'].append(n);stats[path].append(n)
                if stars>=2:stats['intact'].append(n)
                if stars==3:stats['perfect'].append(n)
                if stars==3 and path=='direct':stats['direct_perfect'].append(n)
            else:
                stats['miss'].append(n);stats['miss_'+reason].append(n)
            for k in spec+[reply]:
                if k: stats[k].append(n);covered.add(k)
        a,b=next(limits for mx,limits in [(1,(30,8)),(5,(22,6)),(15,(18,5)),(30,(15,5)),(40,(13,4)),(50,(12,4)),(60,(15,5))] if j<=mx)
        required={'delivered':a,'perfect':b}
        if j in (3,15,20,30,35,47,48):
            required['direct']=5
            required['lift' if j in (20,48) else 'bounce']=5
        if j==3: required['direct_perfect']=1
        windows={}
        for category,ticks in stats.items():
            runs=sorted(ranges(ticks),key=lambda p:p[0]-p[1])
            windows[category]=runs
            if category.startswith(('F','R')):required[category]=3
            for x,y in runs:
                width=y-x+1
                special=category.startswith(('F','R'))
                name=('photo' if category[0]=='F' else 'reply') if special else category
                intervals.append([id,'1.0',cargo,name,x,y,width,round(width*1000/60,2),wheel(x),wheel(y),(x+y)//2,category if special else ''])
            if category in ['delivered','perfect','miss'] or category.startswith(('F','R')):
                x,y=runs[0]
                for n in sorted({(x+y)//2,max(0,x-1),x,y,min(y+1,198)}):
                    r=db[id,n]
                    cases.append(dict(level=id,reason=category,tick=n,hash=r[7],stamps=r[2],middle=n==(x+y)//2,photos=r[5],reply=r[6]))
        width=lambda k:max([y-x+1 for x,y in windows.get(k,[])]+[0])
        for k,m in required.items():
            if width(k)<m:fails.append((id,k,width(k),m))
        hints[id]=[windows.get(k,[]) for k in ('delivered','perfect')]
        metrics.append([id,cargo,*[len(stats[k]) for k in ['delivered','intact','perfect']],width('delivered'),width('perfect'),max(r[9] for r in rows),collections.Counter(r[8] for r in rows if r[2]==0).most_common(1)[0][0]])
    for c,values in tally.items():
        if values!={0,1,2,3}:fails.append((c,values))
    print('Checks',len(cases),'minimum windows',min((m[5],m[0]) for m in metrics),min((m[6],m[0]) for m in metrics),'events',len(covered),'failures',fails)
    assert not fails and len(covered)==30
    return hints,cases,intervals,metrics
if __name__=='__main__':
    args=argparse.ArgumentParser()
    args.add_argument('--accept',action='store_true')
    args.add_argument('normal');args.add_argument('reverse')
    opts=args.parse_args()
    db=load(opts.normal)
    assert db==load(opts.reverse),'non-deterministic'
    hints,cases,windows,summary=build(db)
    if opts.accept:
        for path,fields,rows in [('level_windows','level_id rule_version cargo range_type from_tick to_tick width_ticks width_ms wheel_x_from wheel_x_to representative_tick event_id',windows),('summary','level cargo delivered intact perfect widest_delivery widest_perfect longest_shot_s main_miss',summary)]:
            with open('reports/'+path+'.csv','w') as stream:
                writer=csv.writer(stream,lineterminator='\n');writer.writerow(fields.split());writer.writerows(rows)
        Path('reports/regression_cases.json').write_text(json.dumps(dict(version='1.0',fingerprint=fingerprint(),cases=cases),indent=1)+'\n')
        Path('content/hints.gd').write_text(hint_source(hints,windows))
    else:
        saved=json.load(open('reports/regression_cases.json'))
        assert saved['fingerprint']==fingerprint() and saved['cases']==cases
    print('PASS 12000 + 12000, including NO_BRAKE')
