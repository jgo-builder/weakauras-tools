"""Optional: decode Wowhead Forever talent strings.

Usage: python3 tests/decode_builds.py [path/to/talent-data.json]
The talent data is a JSON object with talents, hashLayouts and hashVersion.
The main build and tests do not need this script.
"""
import json, re, sys
d=json.load(open(sys.argv[1] if len(sys.argv) > 1 else 'work/wh-talents.json'))
TREES=['182','181','183']; TREENAME={'182':'Assassination','181':'Combat','183':'Subtlety'}
cur={t:sorted(d['talents'][t].values(), key=lambda x:(x['row'],x['col'])) for t in TREES}

def decode_points(h):
    # h like 'vohgvt...' or 'v2...'
    keys=sorted(list(d['hashLayouts'].keys())+[d['hashVersion']], key=len, reverse=True)
    ver=None
    for k in keys:
        if h.startswith(k): ver=k; break
    body=h[len(ver):] if ver else h
    parts=body.split('_')
    pts=parts[0].split('-')
    extra=parts[1:]
    if ver==d['hashVersion'] or ver in ('vgakgd','vkndmh'):
        layout={t:[(x['row'],x['col'],len(x['ranks']),x['ranks'][0],x['name']) for x in cur[t]] for t in TREES}
    else:
        layout=None
    return ver, pts, extra, layout

def decode_order(order, layout_trees):
    MIN="abcdefghjkmnpqrstvwzxyilou468-~!"
    MAX="ABCDEFGHJKMNPQRSTVWZXYILOU579_^."
    ranks={}
    tree=None
    i=0
    seq=[]
    while i < len(order):
        ch=order[i]
        if ch in '012':
            tree=int(ch); i+=1; continue
        if ch in MIN:
            idx=MIN.index(ch); ranks[(tree,idx)]=ranks.get((tree,idx),0)+1; seq.append((tree,idx))
        elif ch in MAX:
            idx=MAX.index(ch)
            mx=len(layout_trees[TREES[tree]][idx]['ranks'])
            ranks[(tree,idx)]=mx; seq.extend([(tree,idx)]*mx)
        else:
            raise ValueError('bad char '+ch)
        i+=1
    return ranks, seq

if __name__=='__main__':
    links=[
     ('Combat leveling','v202510320201-3200330112012321551_t0','1B0B1AffEjKfhPQsRntVwtttt0cccFccGJdm'),
     ('Subtlety Ambush leveling','v202-320033021201212122-0250230313010011_t0','1B0B2CFbeKhhnhjebsr1AffEjKfhPnhqsRttvv'),
     ('Assassination leveling','vkndmh00530311201551031-3023030202-005_t2','0CFDhgJmnnnnqPSnt2C1AccDFKH'),
     ('Subtlety Solo Dungeon Farming','vgakgd00502-324030001-304230231301101151_t2','1ABccccEj0CE2AccccEDjKHnGpsrTv'),
    ]
    for name,h,order in links:
        ver, pts, extra, layout = decode_points(h)
        print('==', name, 'ver', ver, 'pts', pts, 'extra', extra)
        for ti,t in enumerate(TREES):
            s=pts[ti] if ti < len(pts) else ''
            out=[]
            for j,ch in enumerate(s):
                if ch!='0':
                    x=cur[t][j]; out.append(f"{x['name']} {ch}/{len(x['ranks'])}")
            print('  ', TREENAME[t], sum(int(c) for c in s), ':', ', '.join(out))
        r, seq = decode_order(order, cur)
        # compare with points
        mism=[]
        for ti,t in enumerate(TREES):
            s=pts[ti] if ti < len(pts) else ''
            for j in range(len(cur[t])):
                p=int(s[j]) if j < len(s) else 0
                if r.get((ti,j),0)!=p: mism.append((TREENAME[t], cur[t][j]['name'], p, r.get((ti,j),0)))
        print('   order-hash mismatches:', mism, 'order total', len(seq))
