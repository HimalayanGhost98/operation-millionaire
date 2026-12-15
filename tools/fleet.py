"""Build fleet.glb from the output of reduce_concept.py. Requires NumPy."""
import json
import math
import struct
import sys
from pathlib import Path
import numpy as np

fleet = json.loads(Path(sys.argv[1]).read_text())
# X right, Y up, Z nose. The first UV component indexes one shared finish shader.
def face(a,b,c,d,code):
    a,b,c,d = [np.array(p) for p in (a,b,c,d)]
    normal = np.cross(b-a,c-a)
    normal /= max(1e-8,np.linalg.norm(normal))
    for p in (a,b,c,c,d,a):
        vertices.append([*p,*normal,code])

def box(x,y,z,w,h,l,code):
    r=[]
    for t in (-1,1):
        r.append([(x+sx*w/2,y+sy*h/2,z+t*l/2) for sx,sy in ((-1,-1),(1,-1),(1,1),(-1,1))])
    face(*r[1],code)
    face(*reversed(r[0]),code)
    for k in range(4):
        face(r[0][k-1],r[0][k],r[1][k],r[1][k-1],code)

def body(name,L,W,H,B,R,axle,tail,front):
    global vertices
    vertices=fleet[name]=[]
    zset=[-L,-L+.05,-L+.15,-L+.35,0,L-.4,L-.16,L-.06,L]
    for axle_z in (-axle,axle):
        for i in range(17):
            zset.append(axle_z+(R+.055)*math.cos(math.pi*i/16))
    def outer(z):
        return W-.14*max(0,1-(L-abs(z))/.36)**2
    def arch(z):
        d=abs(abs(z)-axle)
        return .194 if d>R+.056 else R+math.sqrt(max(0,(R+.055)**2-d*d))
    def belt(z):
        return B-.12*max(0,z/L)**4-.045*max(0,-z/L)**7
    zset=sorted(zset)
    prev=None
    for z in zset:
        w,h,g=outer(z),belt(z),arch(z)
        ring=[(-w+.06,g,z),(-w,g+.02,z),(-w,h-.124,z),(-w+.022,h-.061,z),
              (-w+.075,h-.012,z),(-w+.22,h+.012,z),(0,h+.027,z)]
        ring+= [(-p[0],p[1],p[2]) for p in ring[-2::-1]]
        if prev:
            for i in range(len(ring)-1):
                face(prev[i],ring[i],ring[i+1],prev[i+1],0 if i not in (0,11) else 1)
        prev=ring
        if abs(z)==L:
            for j in range(6):
                a=ring[j+1];b=ring[-2-j]
                if abs(a[0])>.1:
                    face((a[0],.19,z),(b[0],.19,z),b,a,0)
    box(0,.234,0,W*1.54,.16,L*1.92,2)
    stub=name in ('Van','Pickup')
    estate=name in ('SUV','Van','Compact')
    rz=-L+(.19 if estate else .79) if name!='Pickup' else -.68
    fz=L-(.58 if name=='Van' else 1.12)
    w=W-.105
    # Roof profile, pillars and individually inset panes.
    roof=[(rz,w,B-.047),(rz+.1,w-.026,B+.047),(tail-.11,w-.13,H-.079),
          (tail,w-.14,H-.012),((front+tail)/2,w-.13,H+.024),
          (front,w-.15,H-.014),(front+.12,w-.14,H-.061),(fz-.09,w-.011,B+.012),(fz,w,B-.05)]
    for i,(a,b) in enumerate(zip(roof,roof[1:])):
        def at(sec,s):
            z,width,y=sec
            return (width*s,y+.024*(1-s*s),z)
        for s,t in zip([-1,-.92,0,.92],[-.92,0,.92,1]):
            glass=i in [1,6] and abs(s+t)<1.5 and not (name=='Van' and i==1)
            face(at(a,s),at(b,s),at(b,t),at(a,t),3 if glass else 0)
    for side in (-1,1):
        for (a,x,y),(b,u,v) in zip(roof,roof[1:]):
            face((w*side,B-.08,a),(w*side,B-.08,b),(side*u,v,b),(side*x,y,a),0)
        def pane(z,k):
            y=B+.043+k*(H-B-.12)
            return (side*(w-.133*k+.014),y,z)
        split=.04 if not stub else -.16
        panes=[(split+.04,fz-.22,front,split+.04)]
        if name!='Van': panes.append((rz+.19,split-.044,split-.044,tail+.04))
        for a,b,c,d in panes:
            face(pane(a,0),pane(b,0),pane(c,.94),pane(d,.94),3)
            face(pane(a,-.045),pane(b,-.045),pane(b,0),pane(a,0),4)
            box(side*(W+.008),B-.19,a+.13,.045,.042,.195,4)
        box(side*W,B+.09,fz-.34,.24,.08,.078,1)
        box(side*(W+.099),B+.124,fz-.38,.207,.128,.224,0)
        box(side*(W+.099),B+.124,fz-.499,.173,.083,.015,4)
        box(side*W,.216,0,.063,.11,2*(axle-R-.05),1)
        for axle_z in [-axle,axle]:
            # A lip follows the cutout instead of intersecting the tires.
            for i in range(16):
                def lip(j,k):
                    angle=math.pi*j/16
                    return (side*(W+.006),R+(R+k)*math.sin(angle),axle_z+(R+k)*math.cos(angle))
                face(lip(i,.02),lip(i+1,.02),lip(i+1,.062),lip(i,.062),1 if estate else 0)
        if name in ('SUV','Van'):
            box(side*(w-.22),H+.074,(tail+front)/2,.051,.052,front-tail,.99)
        if name=='Pickup':
            box(side*(w-.03),B+.06,(-L+rz)/2,.134,.18,L+rz,0)
        # Distinct DRLs, bumper vents, parking lights, turn signals and tail lenses.
        for sign in [-1,1]:
            z=sign*L
            x=side*(W-.32)
            y=B-(.263 if sign==1 else .207)
            box(x,y,z,.389,.145,.052,2)
            box(x,y+.026,z+sign*.032,.355,.051,.018,5 if sign==1 else 6)
            box(x+side*.137,y-.031,z+sign*.035,.082,.041,.018,7)
            box(x-side*.06,y-.031,z+sign*.04,.166,.027,.022,5 if sign==1 else 6)
            box(x,.329,z,.313,.103,.06,1)
        box(side*(W-.28),.229,-L,.165,.075,.1,4)
        box(side*(W-.28),.229,-L-.058,.137,.05,.018,2)
    if name=='Pickup':
        box(0,B+.035,(-L+rz)/2,w*1.78,.058,L+rz,2)
        box(0,B+.11,-L+.06,w*1.91,.24,.12,0)
    if name=='Taxi':
        box(0,H+.13,0,.64,.21,.27,11)
    box(0,.482,L,.816,.39,.036,1)
    for i in range(6):
        box(0,.337+i*.057,L+.021,.77,.014,.017,4 if name=='Executive' or i==5 else 10)
    box(0,.627,L+.043,.133,.068,.033,4)
    for end in [-1,1]:
        box(0,.21,end*L,W*1.7,.108,.085,1)
        box(0,.47,end*(L+.046),.344,.126,.024,4)
        box(0,.476,end*(L+.061),.278,.025,.01,2)
    box(0,B-.26,-L,.76,.042,.025,4 if name!='Executive' else 6)
    if name=='Executive': box(0,H+.037,-.07,1.025,.019,1.12,3)

body('Touring',2.22,.916,1.49,1.01,.348,1.382,-.883,.34)
body('SUV',2.31,.994,1.78,1.154,.39,1.45,-1.79,.58)
body('Pickup',2.52,1.,1.81,1.185,.394,1.54,-.43,.67)
body('Van',2.57,1.,2.16,1.15,.385,1.597,-2.22,1.18)
body('Taxi',2.21,.915,1.56,1.02,.35,1.371,-.911,.34)
body('Compact',1.87,.851,1.48,.967,.317,1.161,-1.31,.231)
body('Executive',2.46,.957,1.448,.987,.356,1.525,-1.042,.38)

# Indexed glTF with one primitive per model and no external texture dependencies.
doc=dict(asset=dict(version="2.0"),nodes=[],meshes=[],accessors=[],bufferViews=[],scene=0,scenes=[dict(nodes=[])])
blob=bytearray()
def accessor(a,kind):
    blob.extend(bytes(-len(blob)%4))
    index=len(doc["accessors"])
    doc["bufferViews"].append(dict(buffer=0,byteOffset=len(blob),byteLength=a.nbytes))
    doc["accessors"].append(dict(bufferView=index,type=kind,componentType=5126 if a.dtype.kind=='f' else 5123,
        count=len(a),min=a.min(axis=0).reshape(-1).tolist(),max=a.max(axis=0).reshape(-1).tolist()))
    blob.extend(a.tobytes())
    return index
for i,(key,verts) in enumerate(fleet.items()):
    a=np.array(verts,dtype='<f4')
    a[:,6]=a[:,6].round()
    values,indices=np.unique(a.round(5),axis=0,return_inverse=True)
    assert len(values)<65536
    uv=np.column_stack([values[:,6],np.zeros(len(values),dtype='<f4')])
    attrs=dict(POSITION=accessor(values[:,:3],'VEC3'),NORMAL=accessor(values[:,3:6],'VEC3'),TEXCOORD_0=accessor(uv,'VEC2'))
    doc["meshes"].append(dict(name=key,primitives=[dict(attributes=attrs,indices=accessor(indices.astype('<u2').reshape(-1),'SCALAR'))]))
    doc["nodes"].append(dict(mesh=i,name=key))
    doc["scenes"][0]["nodes"].append(i)
doc["buffers"]=[dict(byteLength=len(blob))]
blob.extend(bytes(-len(blob)%4))
meta=json.dumps(doc,separators=(',',':')).encode()
meta+=b' '*(-len(meta)%4)
Path('assets/motors/fleet.glb').write_bytes(struct.pack('<4sIII4s',b'glTF',2,28+len(meta)+len(blob),len(meta),b'JSON')+meta+struct.pack('<I4s',len(blob),b'BIN\0')+blob)
