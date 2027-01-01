"""Original motion generator. Blender 5.3, launch from the repository root.
Solve in metres, right/forward/up. BI bind markers are reference pivots only.
"""
import bpy, hashlib
from pathlib import Path
import os
p = Path(os.environ['ARMA3_TOOLS'])/'FBXToRTM/bindPoseMan.fbx'
assert hashlib.sha256(p.read_bytes()).hexdigest() == '97d253ea57affc261c3e45b1ff4d127cc14fe5a971f13ce5af3d5aebf32d21db'
bpy.ops.wm.read_factory_settings(use_empty=True)
bpy.ops.wm.fbx_import(filepath=str(p))
joints = {o.name[1:].lower():o.matrix_world.translation.copy() for o in bpy.context.scene.objects if o.type == 'MESH' and o.name.startswith('e')}

from math import radians, sin, cos, pi, sqrt
from mathutils import Vector as V, Matrix as M
from struct import pack
out = Path('source/addons/core/art')
out.mkdir(parents=True,exist_ok=True)
bind = {n: V((-v.x,v.z,v.y)) for n,v in joints.items() if not n.startswith(('wpn','slot'))}
def rot(deg, axis='X'):
    return M.Rotation(radians(deg),3,axis)
def pose(kind,t):
    # Hips shift back slightly as the sternum goes past the frame.
    lean = kind == 'brace'
    h = sin(pi*t)**2
    reach = (1-cos(pi*t))/2
    pitch = 59+1.0*h if lean else 16+10*h
    drop = 0.162 if lean else 0.17-0.11*reach
    base = V((0,-0.2 if lean else 0.02,-drop))
    hook = kind == 'hook'
    rise = kind == 'rise'
    check = kind == 'harness'
    if check:
        pitch=0
        base=V((0,0,0))
    if hook or rise:
        pitch=8-17*h if hook else 8+23*(1-reach)
        drop=.042 if hook else .042+.32*(1-reach)
        base = V((0,.03,-drop))
    # Fold into flight after clearing the frame. The rig stays in metres
    # relative to the same moving origin through the handoff to freefall.
    air=0.0
    if kind == 'exit':
        f=min(1,max(0,(t-.43)/.57))
        air=f*f*(3-2*f)
        pitch*=1-air
    matrices = {}
    def place(bone,R,dst):
        matrices[bone] = (R,dst-R@bind[bone])
    def at(n,parent):
        r,d = matrices[parent]
        return r@bind[n]+d
    def orient(bone,child,start,end):
        R=(bind[child]-bind[bone]).rotation_difference(end-start).to_matrix()
        place(bone,R,start)
        return at(child,bone)
    def solve(root,mid,tip,src,dst,hint):
        a=(bind[mid]-bind[root]).length
        b=(bind[tip]-bind[mid]).length
        length=min(a+b-0.0001,max(abs(a-b)+0.001,(dst-src).length))
        axis=(dst-src).normalized()
        offset=(a*a-b*b+length*length)/(2*length)
        tv=(hint-axis*axis.dot(hint)).normalized()
        elbow=src+axis*offset+tv*sqrt(max(0,a*a-offset*offset))
        elbow=orient(root,mid,src,elbow)
        return orient(mid,tip,elbow,src+axis*length)
    place('hips',M.Identity(3),base)
    place('pelvis',M.Identity(3),base)
    parent='hips'
    for n,f in zip(['spine','spine1','spine2','spine3','neck','neck1','head'],[0.6,0.88,1,1,0.84,0.65,0.45]):
        place(n,rot(-pitch*f),at(n,parent))
        parent=n
    matrices['camera']=matrices['spine2']
    for s,side in ((-1,'left'),(1,'right')):
        shoulder,arm,elbow,wrist,thigh,knee,foot=[side+n for n in ('shoulder','arm','forearm','hand','upleg','leg','foot')]
        matrices[shoulder]=matrices['spine3']
        armroot=at(arm,shoulder)
        grip = V((s*0.49,0.148,0.19)) if lean else V((s*.094,.32,.18+reach*.05))
        if air:
            # Keep the elbows close until the shoulders have cleared.
            spread=max(0,(air-.24)/.76)
            grip=grip.lerp(V((s*(.15+.46*spread),-.05,.82)),air)
        if hook:
            grip = V((s*(.133+.067*h),.30-.23*h,.19+.84*h)) if s==1 else V((s*.10,.29,.11+.38*h))
        if rise:
            grip = V((s*.14,.26,.09-.19*(1-reach)))
        if check and s == -1:
            # Reach out in front of the vest, close on the harness and draw
            # down along the strap. Ease out on the same side of the rifle.
            def ease(a,b):
                q=max(0,min(1,(t-a)/(b-a)))
                return q*q*(3-2*q)
            grasp=ease(.01,.37)*(1-ease(.64,.98))
            pull=ease(.38,.64)
            rest=V((-.275,.052,-.186))
            contact=V((-0.226,0.224+.016*pull,0.43-.060*pull))
            grip=rest.lerp(contact,grasp)
            grip.y+=.168*4*grasp*(1-grasp)
            grip.x-=.079*4*grasp*(1-grasp)
        guide=V((s*.86,-1,-.8))
        if check and s == -1:
            guide=V((-.62,-.32,-.88))
        tip=solve(arm,elbow,wrist,armroot,grip,guide)
        # hand travels up the jamb, or inward over the reserve
        digit=wrist+'index1'
        if lean:
            # Orient the palm using the full width of the knuckles. Pointing
            # just the index finger leaves roll (and the little finger) free.
            def basis(up,across):
                up=up.normalized()
                normal=up.cross(across).normalized()
                return M((normal.cross(up),normal,up)).transposed()
            u=bind[wrist+'middle2']-bind[wrist]
            span=bind[wrist+'pinky1']-bind[digit]
            forward=V((s*0.1,0.06,1))
            gripWidth=V((s*cos(radians(77)),-sin(radians(77)),0))
            place(wrist,basis(forward,gripWidth)@basis(u,span).transposed(),tip)
        elif check and s == -1:
            # Keep the fingertips along the webbing. The thumb is at the
            # inboard edge of the strap, with the palm facing the chest.
            def plane(finger,span):
                finger=finger.normalized()
                normal=finger.cross(span).normalized()
                return M((normal.cross(finger),normal,finger)).transposed()
            ray=bind[wrist+'middle2']-bind[wrist]
            width=bind[wrist+'pinky1']-bind[digit]
            angle=radians(125*grasp)
            toward=V((sin(angle),-.12*grasp,-cos(angle)))
            across=V((-.8*grasp,-1+grasp,-.98*grasp))
            place(wrist,plane(toward,across)@plane(ray,width).transposed(),tip)
        else:
            orient(wrist,digit,tip,tip+(V((-.1*s,.23,1)) if hook else V((-s,.10,.56))))
        for name in bind:
            if name.startswith(wrist) and name!=wrist: matrices[name]=matrices[wrist]
        # Curl the fingers toward the chest during the short pull, leaving
        # the thumb free and each knuckle fixed to its parent.
        if check and s == -1:
            close=ease(.26,.43)*(1-ease(.60,.78))
            axis=toward.cross(V((0,-1,0))).normalized()
            for group in ('index','middle','ring','pinky'):
                parent=wrist
                for j,degrees in enumerate((13,26,21),1):
                    name=wrist+group+str(j)
                    turn=M.Rotation(radians(degrees*close),3,axis)
                    place(name,turn@matrices[parent][0],at(name,parent))
                    parent=name
        # The cabin sill is well inboard of the pivot. Stagger both
        # soles on the flat floor with the knees aligned to the toes.
        ankle=V((s*0.186,-0.535-s*0.033,-0.895)) if lean else V((s*(.13-.05*reach),s*.19*(1-reach),-.891+.11*reach))
        if hook or rise:
            ankle=V((s*.145,s*.083+(.22*(1-reach) if rise else 0),-.891))
        if air:
            ankle=ankle.lerp(V((s*(.28+.09*s),-.495,-.72)),air)
            ankle.z+=.112*sin(pi*min(1,air*1.58))
        ankle=solve(thigh,knee,foot,at(thigh,'pelvis'),ankle,V((s*.12,1,0)))
        place(foot,rot(-25*reach if kind == 'exit' else 0),ankle)
        matrices[side+'toebase']=matrices[foot]
        for n in (arm,elbow,thigh,knee):
            matrices[n+'roll']=matrices[n]
    if air:
        turn=rot(-87*air)
        # Trail the boots through the opening before lowering the hips.
        center=base.lerp(V((0,0,-.802)),air**1.65)
        matrices={n:(turn@r,turn@(d-base)+center) for n,(r,d) in matrices.items()}
        # Keep upper cervical extension separate from the torso rotation.
        parent='spine3'
        for n,limit in (('neck',65),('neck1',47),('head',26)):
            r,_=matrices[n]
            place(n,rot((87-limit)*air)@r,at(n,parent))
            parent=n
        # Preserve the unpitched view at the native-looking horizon.
        r,d=matrices['camera']
        place('camera',rot(87*air)@r,r@bind['camera']+d)
    return matrices

def write(name,count):
    keys=sorted(set(pose(name,0))-{'hips'})
    key=lambda n:pack('<32s',n.encode())
    data=bytearray(pack('<8s3fII',b'RTM_0101',0,0,0,count,len(keys)))
    data.extend(b''.join(map(key,keys)))
    for frame in range(count):
        t=frame/(count-1)
        mats=pose(name,t)
        data.extend(pack('<f',t))
        for n in keys:
            r,d=mats[n]
            # RTM uses reversed horizontal axes and an origin at the soles.
            flip=M.Diagonal(V((-1,-1,1)))
            r=flip@r@flip
            d=flip@d + V((0,0,1.017))
            axes=(0,2,1)
            assert abs(r.determinant()-1)<.001
            data.extend(key(n)+pack('<12f',*[r[i][j] for j in axes for i in axes],*[d[i] for i in axes]))
    (out/(name+'.rtm')).write_bytes(data)
    print(name,len(keys),count,len(data))
write('brace',8)
write('exit',24)
write('hook',17)
write('rise',11)
write('harness',21)
