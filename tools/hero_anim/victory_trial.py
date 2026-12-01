"""Construit l’épreuve de victoire dans les huit directions."""
import argparse
from pathlib import Path
import json
from PIL import Image
from pose_trial import CELL, TOP, SOURCE, SHOULDERS, body_pose, casting_arm, view_source
from walk_trial import apply_front_face

parser=argparse.ArgumentParser(description=__doc__)
parser.add_argument('output', type=Path)
out=parser.parse_args().output
out.mkdir(parents=True,exist_ok=True)
reference=json.loads((SOURCE/'hero.json').read_text())
poses=(
    (None,((7,34),(8,31)),((7,28),(4,25)),((6,27),(3,23)),((6,27),(3,23)),((7,29),(5,26)),((7,30),(6,27))),
    (None,((5,34),(5,31)),((4,29),(3,26)),((4,28),(3,24)),((4,28),(3,24)),((4,30),(4,26)),((5,31),(4,27))),
    (None,((6,35),(3,32)),((5,30),(1,26)),((5,28),(0,24)),((5,28),(0,24)),((5,30),(1,26)),((5,31),(2,27))),
    (None,((20,34),(23,31)),((21,29),(24,26)),((21,28),(25,24)),((21,28),(25,24)),((21,30),(24,26)),((20,31),(23,27))),
    (None,((25,34),(26,31)),((27,28),(29,25)),((27,27),(30,23)),((27,27),(30,23)),((27,29),(28,26)),((27,30),(27,27))),
    (None,((19,34),(20,31)),((20,29),(22,26)),((20,28),(23,24)),((20,28),(23,24)),((20,30),(22,26)),((19,31),(21,27))),
    (None,((12,35),(15,32)),((12,30),(17,26)),((13,28),(18,24)),((13,28),(18,24)),((13,30),(17,26)),((12,31),(16,27))),
    (None,((12,34),(13,31)),((13,29),(14,26)),((13,28),(15,24)),((13,28),(15,24)),((13,30),(14,26)),((12,31),(14,27))),
)
dy=(0,0,-1,-1,0,0,0)
w,h=CELL
sheet=Image.new('RGBA',(7*w,8*h))
plan={k:[[] for _ in range(8)] for k in ['hands','neck','back','skin_pixels']}
plan.update(sheet='victory-trial.png',cell=CELL,views=list(range(8)),angles=list(range(0,360,45)),static_equipment_frames=[0])
for view in range(8):
    source,clean,anchors=view_source(reference,view)
    ox=(w-source.width)//2
    for f,joints in enumerate(poses[view]):
        def place(point):
            return [point[0]+ox,point[1]+TOP+dy[f]]
        image=body_pose(clean if joints else source,dy[f])
        hands=[place(p) for p in anchors['hands']]
        if joints:
            elbow,grip=joints
            hands[0]=place(grip)
            arm=casting_arm(tuple(place(SHOULDERS[view])),tuple(place(elbow)),tuple(hands[0]))
            if view==0 or view>=5:
                image.alpha_composite(arm)
            else:
                arm.alpha_composite(image)
                image=arm
        sockets=dict(hands=hands,neck=place(anchors['neck']),back=place(anchors['back']),skin_pixels=[place(p) for p in anchors['skin_pixels']])
        if view==0:
            apply_front_face(image,sockets)
        sheet.alpha_composite(image,(f*w,view*h))
        for key,value in sockets.items():
            plan[key][view].append(value)
sheet.save(out/'victory-trial.png')
(out/'victory-trial.json').write_text(json.dumps(plan))
