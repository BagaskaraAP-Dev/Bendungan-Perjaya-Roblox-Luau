import json,math
from PIL import Image,ImageDraw
d=json.load(open('osm.json',encoding='utf-8')); LA,LO=-4.3047,104.3825
mx=lambda lo:(lo-LO)*111320*math.cos(math.radians(LA)); my=lambda la:-(la-LA)*110574   # x timur, y selatan (meter)
S=1.0; W,H=1500,1500; im=Image.new('RGB',(W,H),(214,226,196)); g=ImageDraw.Draw(im); P=lambda x,y:(W/2+x*S,H/2+y*S)
def pts(e): return [P(mx(p['lon']),my(p['lat'])) for p in e['geometry']]
urut=[]
for e in d['elements']:
    t=e.get('tags') or {}
    if e['type']=='relation':
        for m in e['members']:
            if m.get('geometry'): g.line([P(mx(p['lon']),my(p['lat'])) for p in m['geometry']],fill=(30,110,200),width=3)
    if e['type']!='way': continue
    q=pts(e); w=t.get('waterway')
    if t.get('building'): g.polygon(q,fill=(170,90,60))
    elif w=='river': g.line(q,fill=(90,150,210),width=14)
    elif w in('canal','ditch','drain'): g.line(q,fill=(40,120,210),width=5)
    elif w in('weir','floodgate'): g.line(q,fill=(220,20,20),width=6)
    elif t.get('man_made'): g.line(q,fill=(120,0,160),width=5)
    elif t.get('highway'): g.line(q,fill=(60,60,60) if t['highway'] in('secondary','tertiary') else (150,150,150),width=6 if t['highway']=='secondary' else 4 if t['highway']=='tertiary' else 2)
    else: g.line(q,fill=(20,150,60),width=3)
for x in range(-700,701,100):
    g.text(P(x,-745),str(x),fill=0); g.text(P(-745,x),str(x),fill=0)
im.save('osm.png')
for e in d['elements']:
    t=e.get('tags') or {}
    if t.get('waterway') in('weir','floodgate','drain') or t.get('man_made') or (t.get('waterway')=='ditch'):
        q=[(round(mx(p['lon'])),round(my(p['lat']))) for p in e['geometry']]; print(t.get('name') or t.get('waterway') or t.get('man_made'),q[0],q[-1],len(q))
    if e['type']=='way' and not any(k in t for k in('building','highway','waterway','man_made')):
        q=[(round(mx(p['lon'])),round(my(p['lat']))) for p in e['geometry']]; print('lain',e['id'],t,q[:4],len(q))
