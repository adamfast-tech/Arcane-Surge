"""Blender -b -P tools/hero_vox/necromancien.py (maillage rigide, pivots en voxels)."""
import math
from pathlib import Path
import bpy
import numpy as np

bpy.ops.wm.read_factory_settings(use_empty=True)
OUT = Path(__file__).resolve().parents[2] / "assets/hero/necromancien_3d/necromancien.glb"
pieces = {}
pivots = {}
parents = {}
colors = {
    "hood": "282036", "fold": "362b47", "rim": "773aab", "lit": "a053d2",
    "lining": "311740", "dark": "161120", "hair": "1a141c", "skin": "9b7061",
    "shade": "805748", "ear": "cb9e82", "inner": "a77762", "eye": "a650df",
    "light": "e4b7ff", "cloth": "302938", "hem": "635374", "leather": "49382f",
    "sole": "251f22", "strap": "342b2c", "gold": "cc913d", "shine": "ffd477",
    "glove": "29262b", "panel": "442654", "rune": "9e46ce",
}


def part(name, pivot, parent=None):
    pivots[name] = pivot
    parents[name] = parent
    pieces[name] = {}
    return pieces[name]


def box(p, x0, x1, y0, y1, z0, z1, color):
    for x in range(x0, x1+1):
        for y in range(y0, y1+1):
            for z in range(z0, z1+1):
                p[x,y,z] = color


def ellipse(p, z, x0, y0, rx, ry, color):
    for x in range(math.floor(x0-rx), math.ceil(x0+rx)+1):
        for y in range(math.floor(y0-ry), math.ceil(y0+ry)+1):
            if ((x-x0)/rx)**2 + ((y-y0)/ry)**2 <= 1:
                p[x,y,z] = color


def curve(z, points):
    return float(np.interp(z, *zip(*points)))


part("Root", (0,0,0))
body = part("Torso", (0,0,48), "Root")
for z in range(43,74):
    width = curve(z, [(43,8),(52,8),(68,11),(73,5)])
    ellipse(body,z,0,0,width,5.5,"cloth" if z<66 else "dark")
# Cuirasse matelassée sous la pèlerine.
for z in range(56,68):
    for x in range(-6,7):
        if (abs(x) + z) % 8 in (0,1) and abs(x) < 6:
            box(body,x,x,-6,-5,z,z,"fold")
for z in range(51,55):
    ellipse(body,z,0,0,9,6.6,"leather")
box(body,-2,2,-7,-7,51,55,"gold")
box(body,-1,1,-7,-7,52,54,"dark")
box(body,-2,1,-7,-7,55,55,"shine")

for side, sign in (("R",-1),("L",1)):
    cx=7*sign
    leg=part("Leg"+side,(cx,0,48),"Root")
    for z in range(2,50):
        r=curve(z,[(2,4.2),(13,3.7),(19,4.1),(22,4.7),(27,5.3),(45,5.4),(49,4)])
        ellipse(leg,z,cx,0,r,4.0,"cloth" if z>22 else "hem" if z>20 else "strap" if z in (8,9,18,19,20) else "leather")
    for z in range(6):
        box(leg,cx-4,cx+4,-10+max(0,z-2)*2,3, z,z,"sole" if z<2 else "leather")
    arm=part("Arm"+side,(11*sign,0,68),"Torso")
    for z in range(38,70):
        ax=sign*curve(z,[(38,16),(48,16),(57,14),(69,10)])
        ellipse(arm,z,ax,curve(z,[(38,-8),(46,-7),(58,-3),(69,0)]),3.7,3.7,"glove" if z<47 else "leather" if z<49 else "strap" if z<53 else "hem" if z<56 else "cloth")
    for finger in range(3):
        box(arm,sign*16-2+finger*2,sign*16-1+finger*2,-10,-7,37+(finger%2),40,"glove")
    box(arm,sign*16-3,sign*16+2,-11,-10,41,43,"strap")
    part("Grip"+side,(sign*16,-8,41),"Arm"+side)

tab=part("Tabard",(0,-5,51),"Torso")
for z in range(23,51):
    w=curve(z,[(23,1),(25,3),(29,4.2),(46,4.2),(50,4.8)])
    for x in range(-int(w),int(w)+1):
        rune=abs(abs(x)+abs(z-33)-2)<0.6 or (x==0 and z in (29,30,36,37,44)) or (abs(x)==1 and z in (45,46))
        box(tab,x,x,-7,-6,z,z,"rim" if abs(x)==int(w) else "rune" if rune else "panel")

cape=part("Cape",(0,3,70),"Torso")
for z in range(11,74):
    t=(73-z)/62
    width=10+16*t
    for x in range(-math.ceil(width),math.ceil(width)+1):
        u=abs(x)/width
        if u>1 or z<14+2*math.cos(x*.6)-3*u: continue
        # Dos arrondi, étoffe repliée vers l'avant aux deux bords.
        y=round(6+3*t+2*math.cos(x*.51)-10*u**3)
        lower=z-(14+2*math.cos(x*.6)-3*u)
        c="rim" if lower<2.8 or u>.94 else "lining" if u>.83 or lower<4 else "fold" if math.cos(x*.51)>.45 else "hood"
        box(cape,x,x,y,y+1,z,z,c)
        if u>.85:
            box(cape,x,x,y-1,y-1,z,z,"rim" if u>.94 else "lining")

# Pèlerine superposée : les pans devant divergent depuis le fermoir.
for z in range(49,75):
    w=curve(z,[(49,18),(55,16.5),(62,15),(69,13.8),(74,8)])
    for x in range(-math.ceil(w),math.ceil(w)+1):
        u=abs(x)/w
        if u>1: continue
        y=-round(6.7*math.sqrt(max(0,1-u*u)))
        edge=70-abs(x)*1.13
        if z<edge: continue
        c="lit" if z<edge+1 else "rim" if z<edge+2.6 or abs(z-(71-abs(x)*.63))<1 else "fold" if z in (67,68,72) else "hood"
        box(body,x,x,y-1,-y+2,z,z,c)
box(body,-2,2,-9,-7,68,71,"gold")
box(body,-1,0,-10,-10,70,71,"shine")
part("BackSocket",(0,9,67),"Torso")

head=part("Head",(0,0,71),"Torso")
for z in range(71,92):
    r=curve(z,[(71,3),(74,5.3),(78,6.7),(86,7),(91,4)])
    ellipse(head,z,0,-1,r,6,"hair")
    if z <= 76:
        # Le cou rentre sous la mâchoire, les mèches latérales encadrent la joue.
        for x in range(-4, 5):
            for y in range(-7, -3):
                head.pop((x, y, z), None)
        box(head, -2, 2, -4, -2, z, z, "shade")
    if 75 <= z <= 87:
        # Deux gradins courts dessinent le menton au-dessus du col.
        width = int(curve(z, [(75, 2), (76, 3), (78, 5), (84, 5.8), (87, 3.5)]))
        for x in range(-width, width + 1):
            cheek = abs(x) == width
            front = -7 + int(cheek or z == 75)
            color = "shade" if z == 75 or z >= 86 else "skin"
            box(head, x, x, front, -4, z, z, color)

# L'iris affleure la joue. Son reflet tient dans la même surface de 2 × 2.
for sign in (-1, 1):
    for distance in (2, 3):
        x = sign * distance
        for z in (81, 82):
            color = "light" if distance == 2 and z == 82 else "eye"
            box(head, x, x, -7, -7, z, z, color)
box(head, 0, 0, -8, -8, 79, 79, "skin")
for z in range(70,101):
    rx=curve(z,[(70,3),(73,10),(76,13),(85,12),(90,11),(94,8),(98,4),(100,1)])
    ry=curve(z,[(70,5),(73,9),(79,10),(90,9),(96,6),(100,1.8)])
    cy=2+max(0,z-91)*.27
    opening=curve(z,[(70,0),(73,4.5),(76,7.8),(84,7.8),(88,7),(91,4.4),(93,0),(100,0)])
    for x in range(-int(rx),int(rx)+1):
        v=math.sqrt(max(0,1-(x/rx)**2))
        front=round(cy-ry*v)-2
        back=round(cy+ry*v)
        for y in range(front,back+1):
            if abs(x)<opening and y<1: continue
            trim=(opening>0 and abs(x)<opening+1.6 and y<=front+1) or (z==93 and abs(x)<3 and y<=front+1)
            head[x,y,z]="rim" if trim else "fold" if (z in (73,74,96) or (x+2*y-z)//6%6==0) else "hood"
for sign in (-1,1):
    for i in range(9):
        x=(9+i)*sign
        top=85+i*.71
        bottom=80+i*1.27
        for z in range(round(bottom),round(top)+1):
            box(head,x,x,-2,-1+(i<4),z,z,"inner" if z<top-1 and i>1 else "ear")
part("HeadSocket",(0,0,91),"Head")

# Fusion des faces coplanaires de même couleur, intérieur des volumes omis.
materials={}
for key,code in colors.items():
    srgb=[int(code[i:i+2],16)/255 for i in (0,2,4)]
    linear=[((v+.055)/1.055)**2.4 if v>.04045 else v/12.92 for v in srgb]
    mat=bpy.data.materials.new(key)
    mat.diffuse_color=(*linear,1)
    mat.use_nodes=True
    shader=mat.node_tree.nodes.get("Principled BSDF")
    shader.inputs["Base Color"].default_value=(*linear,1)
    shader.inputs["Roughness"].default_value=.94
    if key in ("eye","light"):
        shader.inputs["Emission Color"].default_value=(*linear,1)
        shader.inputs["Emission Strength"].default_value=0.85
    materials[key]=mat

objects={}
for name,vox in pieces.items():
    vertices=[]; faces=[]; ids=[]
    used=sorted(set(vox.values()))
    for axis in range(3):
        b,c=(axis+1)%3,(axis+2)%3
        for sign in (-1,1):
            planes={}
            for pos,color in vox.items():
                neighbor=list(pos);neighbor[axis]+=sign
                if tuple(neighbor) in vox: continue
                planes.setdefault(pos[axis],{})[pos[b],pos[c]]=color
            for plane,grid in planes.items():
                while grid:
                    (x,y),color=next(iter(grid.items()))
                    w=h=1
                    while grid.get((x+w,y))==color:w+=1
                    while all(grid.get((xx,y+h))==color for xx in range(x,x+w)):h+=1
                    for xx in range(x,x+w):
                        for yy in range(y,y+h):del grid[xx,yy]
                    indices=[]
                    for dx,dy in [(0,0),(w,0),(w,h),(0,h)]:
                        pt=list(pivots[name]);pt[axis]=plane+sign*.5;pt[b]=x+dx-.5;pt[c]=y+dy-.5
                        indices.append(len(vertices)); vertices.append(tuple((a-o)*.02 for a,o in zip(pt,pivots[name])))
                    faces.append(indices if sign>0 else indices[::-1]);ids.append(used.index(color))
    mesh=None
    if faces:
        mesh=bpy.data.meshes.new(name)
        mesh.from_pydata(vertices,[],faces)
        for color in used:mesh.materials.append(materials[color])
        mesh.polygons.foreach_set('material_index',ids)
    obj=bpy.data.objects.new(name,mesh);bpy.context.collection.objects.link(obj)
    parent=parents[name];obj.parent=objects.get(parent)
    obj.location=tuple((a-b)*.02 for a,b in zip(pivots[name],pivots.get(parent,(0,0,0))))
    objects[name]=obj
bpy.ops.export_scene.gltf(filepath=str(OUT),export_format="GLB",export_animations=False,export_yup=True)
