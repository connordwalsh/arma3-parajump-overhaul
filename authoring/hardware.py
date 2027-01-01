"""Original non-colliding cabin props. Metres, X right, Y forward, Z up."""
import struct, math, random, subprocess, hashlib
from pathlib import Path
from math import sin, cos, pi
root = Path(__file__).resolve().parents[1]
out = root/'source/addons/core/art'
out.mkdir(parents=True,exist_ok=True)
import os
hemtt = Path(os.environ['HEMTT']).resolve(strict=True)
(root/'work').mkdir(exist_ok=True)
assert hashlib.sha256(hemtt.read_bytes()).hexdigest()=='3adfa2d61919ae9c28cc8b4b874b180030ce9dc2e46523c4eb307ea4cdb474eb'
base='x\\slpo\\addons\\core\\art\\'
def binary(fmt,*args):
    return struct.pack('<'+fmt,*args)
def weave():
    # 19 mm tube-edge nylon. Edge ribs, biased warp, alternating picks and thread variation.
    rng=random.Random(10341)
    data=bytearray(binary('BBBHHBHHHHBB',0,0,2,0,0,0,0,0,128,256,24,32))
    for y in range(256):
        for x in range(128):
            rib = min(x,127-x)
            delta=round(12*sin(x*pi/2)+8*cos(y*pi/2)*(-1)**(x//4)+rng.uniform(-5,5))
            delta += (-32 if rib<4 else (12 if rib<9 else -21 if rib<12 else 0))
            data.extend(bytes(min(255,max(0,k+delta)) for k in (27,169,218)))
    raw=root/'work/weave_co.tga'
    raw.write_bytes(data)
    subprocess.run([hemtt,'utils','paa','convert',raw,out/'weave_co.paa'],check=True)
import sys
lights_only='--lamps-only' in sys.argv
web_only='--web-only' in sys.argv
if '--pivot-only' not in sys.argv and not lights_only and not web_only: weave()
def color(rgb):
    return '#(argb,8,8,3)color('+rgb+',1,CO)'
alloy=color('0.28,0.29,0.27')
dark=color('0.055,0.067,0.066')
steel=color('0.45,0.46,0.41')
black=color('0.016,0.021,0.016')
def sub(a,b): return [i-j for i,j in zip(a,b)]
def add(a,b): return [i+j for i,j in zip(a,b)]
def cross(a,b):
    return [a[(i+1)%3]*b[(i+2)%3]-a[(i+2)%3]*b[(i+1)%3] for i in range(3)]
def norm(a):
    length=math.sqrt(sum(x*x for x in a))
    assert length>1e-10
    return [x/length for x in a]
def model(name):
    if (lights_only and name not in ("lamp_red","lamp_green")) or (web_only and not name.startswith("web")):
        faces.clear()
        return
    # MLOD visual LOD only. SimpleObjects must not supply roadway or PhysX.
    vs=[]; ns=[]; fs=[]
    for face,texture,material in faces:
        normal=norm(cross(sub(face[1],face[0]),sub(face[2],face[0])))
        ni=len(ns)
        ns.append(normal)
        f=binary('I',len(face))
        for point,uv in zip(face,[(0,0),(1,0),(1,1),(0,1)]):
            if point not in vs: vs.append(point)
            f+=binary('IIff',vs.index(point),ni,*uv)
        f+=bytes((4-len(face))*16)+binary('I',0)+texture.encode()+b'\0'+material.encode()+b'\0'
        fs.append(f)
    data=binary('4sII4sIIIIII',b'MLOD',257,1,b'P3DM',28,256,len(vs),len(ns),len(fs),0)
    data+=b''.join(binary('fffI',x,z,y,0) for x,y,z in vs)
    data+=b''.join(binary('fff',-x,-z,-y) for x,y,z in ns)
    data+=b''.join(fs)+b'TAGG\1#EndOfFile#\0'+binary('If',0,1)
    (out/(name+'.p3d')).write_bytes(data)
    print(name,len(vs),len(fs))
    faces.clear()
faces=[]
def box(center,dims,texture):
    v=[add(center,[dim*(.5 if i & (1<<j) else -.5) for j,dim in enumerate(dims)]) for i in range(8)]
    for f in ((0,2,3,1),(4,5,7,6),(0,1,5,4),(3,2,6,7),(2,0,4,6),(1,3,7,5)):
        faces.append(([v[i] for i in f],texture,''))
def tube(a,b,r,tex,segments=8,mat=''):
    axis=norm(sub(b,a))
    u=norm(cross(axis,[0,0,1] if abs(axis[2])<.8 else [1,0,0]))
    v=cross(axis,u)
    points=[[r*(cos(2*pi*i/segments)*x+sin(2*pi*i/segments)*y) for x,y in zip(u,v)] for i in range(segments)]
    for i,q in enumerate(points):
        p=points[i-1]
        faces.append(([add(a,p),add(a,q),add(b,q),add(b,p)],tex,mat))
        faces.append(([a,add(a,q),add(a,p)],tex,mat))
        faces.append(([b,add(b,p),add(b,q)],tex,mat))
# Invisible rotation reference. No collision, roadway, mass, light or material.
box([0,0,0],[.01,.01,.01],'#(argb,8,8,3)color(0,0,0,0,CA)')
model('slpo_pivot')
if '--pivot-only' in sys.argv: sys.exit(0)
# Uniform object scale applies to all three axes. Precompensate the cross
# section for each subdivision of a metre, allowing 3 mm seam overlap.
for links, name in ((4,'web_low'),(5,'web'),(6,'web_high')):
    ratio=.282/(1/links+.003)
    box([0,0,0],[.01905*ratio,.282,.0027*ratio],base+'weave_co.paa')
    model(name)
if web_only: sys.exit(0)
tube([0,-5.84,0],[0,5.84,0],.006,alloy)
for s in (-1,1):
    tube([0,s*5.7,0],[0,s*5.84,0],.014,steel)
    tube([0,s*5.8,0],[0,s*5.8,.25],.013,alloy)
model('anchor')
# Snap gate, cross-pin, throat and webbing bar
outline=[(-.016,-.047),(-.018,.045),(-.012,.061),(.005,.067),(.017,.057),(.017,.029)]
for a,b in zip(outline,outline[1:]):
    tube([a[0],0,a[1]],[b[0],0,b[1]],.006,alloy)
tube([-.009,0,-.034],[.015,0,.034],.004,steel)
tube([-.011,-.01,-.03],[-.011,.01,-.03],.004,black)
for s in (-1,1):
    box([s*.014,0,-.059],[.005,.011,.025],alloy)
for z in (-.047,-.073):
    tube([-.016,0,z],[.016,0,z],.004,steel)
box([0,0,-.074],[.019,.009,.025],base+'weave_co.paa')
model('snap')
# Jump light. Both states share one envelope and optical centres.
# Keep the pressed back plate, seals and lamp rims free of collision geometry.
def pressed_plate(width,height,depth,cut,texture,edge):
    w,h=width/2,height/2
    outline=[(-w+cut,h),(w-cut,h),(w,h-cut),(w,-h+cut),
             (w-cut,-h),(-w+cut,-h),(-w,-h+cut),(-w,h-cut)]
    back=[[x,-depth/2,z] for x,z in outline]
    front=[[x,depth/2,z] for x,z in outline]
    for i in range(8):
        j=(i+1)%8
        faces.append(([back[i],back[j],front[j],front[i]],edge,''))
        faces.append(([[0,depth/2,0],front[i],front[j]],texture,''))
        faces.append(([[0,-depth/2,0],back[j],back[i]],edge,''))

def lens(z,texture,material):
    # The centre is proud of the gasket. A small step catches grazing light.
    steps=24
    def point(radius,forward,i):
        angle=2*pi*i/steps
        return [radius*cos(angle),forward,z-radius*sin(angle)]
    profile=[(.022,.092),(.049,.088),(.060,.082),(.063,.075),(.063,.068)]
    for i in range(steps):
        a,b=point(*profile[0],i),point(*profile[0],i+1)
        faces.append(([[0,.093,z],a,b],texture,material))
        for j in range(len(profile)-1):
            c,d=point(*profile[j+1],i),point(*profile[j+1],i+1)
            faces.append(([a,c,d,b],texture,material))
            a,b=c,d

for active,rgb,power in [('red','1,0.014,0.005',4.6),('green','0.008,1,0.044',3.5)]:
    emission=','.join(format(power*float(x),'.6g') for x in rgb.split(','))
    (out/(active+'.rvmat')).write_text(f"""ambient[]={{0.36,0.36,0.36,1}};
diffuse[]={{0.54,0.54,0.54,1}};
forcedDiffuse[]={{0,0,0,0}};
emmisive[]={{{emission},1}};
specular[]={{0.32,0.32,0.32,1}};
specularPower=62;
PixelShaderID="Normal";
VertexShaderID="Basic";
""",encoding='ascii',newline='\n')
    pressed_plate(.202,.374,.082,.014,dark,color('0.14,0.145,0.13'))
    # Folded edges and fasteners. No cue depends on painted lettering.
    for x in (-.091,.091):
        box([x,.043,0],[.005,.005,.296],alloy)
        for z in (-.165,.165):
            tube([x*.88,.041,z],[x*.88,.048,z],.006,steel,6)
    box([0,.043,0],[.172,.006,.006],alloy)
    for label,z in [('red',.0875),('green',-.0875)]:
        tube([0,.041,z],[0,.055,z],.082,black,24)
        tube([0,.055,z],[0,.066,z],.077,alloy,24)
        tube([0,.066,z],[0,.071,z],.068,black,24)
        on=label==active
        off=color('0.061,0.010,0.007' if label=='red' else '0.006,0.046,0.018')
        lens(z,color(rgb) if on else off,base+active+'.rvmat' if on else '')
    model('lamp_'+active)
