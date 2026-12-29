"""Original zero-geometry cabin position. Only the proxy name resolves in base game."""
from pathlib import Path
from struct import pack
out=Path(__file__).resolve().parents[1]/'source/addons/core/art/slpo_place.p3d'
def b(fmt,*a): return pack('<'+fmt,*a)
def tag(name,body):
    return b'\x01'+name.encode('ascii')+b'\0'+b('I',len(body))+body
def lod(points,faces,names,res):
    data=b('4sIIIII',b'P3DM',28,256,len(points),len(faces),len(faces))+b('I',0)
    for x,y,z in points: data+=b('fffI',x,z,y,0)
    for f in faces: data+=b('fff',1,0,0)
    for n,f in enumerate(faces):
        data+=b('I',len(f))
        for i in f: data+=b('IIff',i,n,0,0)
        data+=bytes(16*(4-len(f)))+b('I',0)+(b'#(argb,8,8,3)color(0,0,0,0)' if n else b'')+bytes(2)
    data+=b'TAGG'
    for key,vals in names:
        data+=tag(key,vals)
    return data+tag('#EndOfFile#',b'')+b('f',res)
# Reference an installed passenger proxy. No third-party geometry is embedded.
name=r'proxy:\a3\data_f\proxies\passenger_quadbike\cargo.001'
points=[(0,0,0),(0,0,1),(0,0.5,0)]
# Keep the view volume large enough for an adult occupant at full height.
for s in (-1,1):
    points += [(s,s,2.5*s),(s,s+0.006,2.5*s),(s,s,2.5*s+0.006)]
def visual(level):
    return lod(points,[(0,1,2),(3,4,5),(6,7,8)],[(name,bytes([1,1,1,0,0,0,0,0,0,1,0,0]))],level)
primary=visual(1.0)
view=visual(1000.0)+visual(1100.0)+visual(1200.0)
mem=lod([(0,0,0),(0,0.5,0),(0,-0.5,0)],[],[('pos cargo',bytes([1,0,0])),('pos cargo dir',bytes([0,1,0]))],1e15)
land=lod([(-0.1,0,0),(0.1,0,0),(0,0.1,0),(0,-0.1,0)],[],[],2e15)
geometry=lod([(-1,-1,-2.5),(1,1,2.5)],[],[('#Property#',b('64s64s',b'autocenter',b'0'))],1e13)
out.write_bytes(b('4sII',b'MLOD',257,7)+primary+view+geometry+mem+land)
