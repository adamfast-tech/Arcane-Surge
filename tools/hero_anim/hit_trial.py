"""Construit le coup reçu aux huit angles depuis la planche de repos générée."""
from pathlib import Path
import argparse
import json
from PIL import Image, ImageOps

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('output', type=Path)
out=parser.parse_args().output
base=out
idle=json.loads((base/'idle-trial.json').read_text())
source=Image.open(base/'idle-trial.png').convert('RGBA')
w,h=idle['cell']
hit=Image.new('RGBA',(5*w,8*h))
recoil=((0,2,1,1,0),(0,3,2,1,0),(0,3,2,1,0),(0,3,2,1,0),(0,0,0,0,0),(0,-3,-2,-1,0),(0,-3,-2,-1,0),(0,-3,-2,-1,0))
keys=['hands','neck','back','skin_pixels']
plan={k:[[] for _ in range(8)] for k in keys}
plan.update(sheet='hit-trial.png',cell=[w,h],views=list(range(8)),angles=list(range(0,360,45)),static_equipment_frames=[0,4])
for view in range(8):
    mirrored=view>4
    src=8-view if mirrored else view
    body=source.crop((0,src*h,w,(src+1)*h))
    if mirrored:
        body=ImageOps.mirror(body)
    for f,force in enumerate(recoil[view]):
        im=Image.new('RGBA',(w,h))
        # Le haut du corps recule, puis le décalage se résorbe au niveau des hanches.
        def shift(y):
            return round(force*min(1,max(0,(55-y)/24)))
        for y in range(h):
            im.alpha_composite(body.crop((0,y,w,y+1)),(shift(y),y))
        hit.alpha_composite(im,(f*w,view*h))
        def move(point):
            x,y=point
            return [(w-1-x if mirrored else x)+shift(y),y]
        for k in keys:
            original=idle[k][src][0]
            if mirrored and k=="hands":
                original=original[::-1]
            plan[k][view].append(move(original) if k in ['neck','back'] else [move(p) for p in original])
out.mkdir(parents=True,exist_ok=True)
hit.save(out/'hit-trial.png')
(out/'hit-trial.json').write_text(json.dumps(plan))
