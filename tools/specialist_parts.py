"""Common running gear, operator fittings and Bob import for specialist vehicles.

Positive X is right and negative Z is forward in the game. Bob plan views
use (x, z) and the extrusion height becomes game Y.
"""
from pathlib import Path
from math import cos, sin, tau
import json
import subprocess
import tempfile

import bmesh
import bpy
from mathutils import Vector
from ice_geometry import ROOT, Batch, pivot, finish, attach, save

STEEL, LIGHT, TYRE, DARK, TRIM = "83929b", "cad7df", "212731", "1a2431", "374353"
AMBER, RED, WHITE, LENS = "ffac14", "e53424", "ebece1", "d3f0ff"


def bob_parts(name):
    with tempfile.TemporaryDirectory() as work:
        source=Path(work)/"shells.obj"
        result=subprocess.check_output(["bob","eval","--scene","--full","--json","--out",source,
                                        ROOT/"tools"/(name+".bob")],text=True)
        for label,info in json.loads(result)["parts"].items():
            assert info["watertight"] and info["volume"]>0 and not info["non_manifold_edges"], label
        sections={}
        count=0
        for line in source.read_text().splitlines():
            values=line.split()
            if not values: continue
            if values[0]=="o":
                label=values[1]
                sections[label]=([],[])
                start=count+1
            if values[0]=="v":
                x,z,y=map(float,values[1:])
                sections[label][0].append((x,y,z))
                count+=1
            if values[0]=="f":
                sections[label][1].append(tuple(int(f)-start for f in values[1:]))
        return sections


class Vehicle:
    def __init__(self,key):
        bpy.ops.wm.read_factory_settings(use_empty=True)
        self.key=key
        self.root=pivot(key.replace("_"," ").capitalize())
        self.paint=finish("Powder coat and castings",.14,.42)
        self.glass=finish("Tinted safety glass",.04,.18,.18)
        self.static=Batch()
        self.windows=Batch()
        self.parts=bob_parts(key)
        self.wheels={}

    def shell(self,label,colour,target=None,offset=(0,0,0),scale=(1,1,1)):
        points,faces=self.parts[label]
        (target or self.static).add([tuple(x*s+d for x,s,d in zip(p,scale,offset)) for p in points],
                                    faces,colour)

    def save(self, *, closed_shells=False):
        if self.static.faces:
            self.static.build("Body and fittings",self.root,self.paint,smooth=True)
        if self.windows.faces:
            self.windows.build("Fixed glazing",self.root,self.glass)
        if closed_shells:
            # Shared wheels only need one check. Reject open seams or flipped
            # faces before allowing a future rebuild to hide their reverse side.
            meshes = {obj.data for obj in self.root.children_recursive if obj.type == "MESH"}
            for mesh in meshes:
                bm = bmesh.new()
                try:
                    bm.from_mesh(mesh)
                    if any(not edge.is_contiguous for edge in bm.edges):
                        raise ValueError(f"{mesh.name} requires a closed, consistently wound surface")
                finally:
                    bm.free()
                for material in mesh.materials:
                    material.use_backface_culling = True
        save(self.key,"vehicles",self.root)

    def wheel(self,label,at,r,w,colour,*,parent=None,terrain=False,steer=True):
        base=parent or self.root
        if steer:
            base=pivot(label+" steering",base,at)
            at_spin=(0,0,0)
        else:
            at_spin=at
        spin=pivot(label+" wheel",base,at_spin)
        key=(r,w,colour,terrain)
        if key in self.wheels:
            node=attach(bpy.data.objects.new("Tread and rim",self.wheels[key]),spin,(0,0,0))
        else:
            mesh=Batch()
            step=32
            shoulder=.925 if terrain else 1.0
            profile=[(-.44,.50),(-.49,.62),(-.50,.79),(-.426,.889),(-.28,shoulder),
                     (.28,shoulder),(.426,.889),(.50,.79),(.49,.62),(.44,.50)]
            mesh.loft([[(x*w,r*d*sin(t),r*d*cos(t)) for x,d in profile]
                       for t in (tau*i/step for i in range(step))],TYRE,True)
            if terrain:
                for i in range(16):
                    for sign in [-1,1]:
                        rings=[]
                        for x,angle,outer in [(.02,.0,1/cos(.06)),(.28,.067,.985),(.48,.16,.91)]:
                            t=tau*i/16+angle
                            rings.append([(sign*x*w,r*d*sin(t+a),r*d*cos(t+a))
                                          for a,d in [(-.06,.81),(.06,.81),(.06,outer),(-.06,outer)]])
                        mesh.loft(rings,"303742")
            mesh.rod((-.41*w,0,0),(.39*w,0,0),r*.54,TRIM,24)
            mesh.rod((.378*w,0,0),(.45*w,0,0),r*.504,colour,24)
            mesh.ring((w*.441,0,0),(1,0,0),r*.472,r*.039,LIGHT,24,6)
            mesh.rod((.43*w,0,0),(.535*w,0,0),r*.233,TRIM,14)
            mesh.rod((.52*w,0,0),(.555*w,0,0),r*.148,STEEL,12)
            for i in range(6):
                a=tau*i/6
                y,z=r*.313*cos(a),r*.313*sin(a)
                mesh.rod((.444*w,y,z),(.493*w,y,z),r*.038,DARK,6)
            node=mesh.build("Tread and rim",spin,self.paint,smooth=True)
            self.wheels[key]=node.data
        if at[0]<0: node.rotation_euler.z=tau*.5
        return spin

    def operator(self,seat,*,parent=None,target=None,lever=True,wheel=True):
        """Reference actual seated pelvis and shoe clearance at full player stature."""
        x,y,z=seat
        deck=y-.447
        p=parent or self.root
        body=target or self.static
        pivot("Operator seat",p,seat)
        pivot("Operator deck",p,(x,deck,z-.47))
        body.box((x,y-.30,z),(.38,.319,.386),TRIM,.036)
        for i in range(4):
            body.box((x,y-.239+.031*i,z),(.410,.019,.41),TYRE,.033)
        body.box((x,y-.088,z),(.514,.18,.45),DARK,.057)
        body.box((x,y+.305,z+.26),(.485,.714,.107),DARK,.043)
        body.box((x,y+.318,z+.203),(.438,.614,.039),"414e5e",.015)
        body.box((x,y+.715,z+.25),(.295,.154,.139),DARK,.057)
        if wheel:
            at=Vector((x,y+.409,z-.62))
            direction=Vector((0,.698,.716)).normalized()
            body.rod(at-direction*.43,at,.036,TRIM,12)
            body.box((x,y+.045,z-.879),(.252,.247,.165),DARK,.05)
            body.box((x,y-.224,z-.904),(.127,.482,.119),TRIM,.024)
            steering=pivot("Steering wheel",p,at)
            rim=Batch()
            rim.ring((0,0,0),direction,.18,.015,TYRE,24,6)
            rim.rod(-direction*.026,direction*.021,.044,TRIM,12)
            for a in [0,tau*.5,tau*.75]:
                end=Vector((cos(a),sin(a)*direction.z,-sin(a)*direction.y))
                rim.rod(end*.035,end*.18,.013,STEEL)
            rim.build("Steering rim",steering,self.paint,smooth=True)
            for s,name in [(-1,"Left grip"),(1,"Right grip")]:
                pivot(name,steering,(s*.173,.038,-.037))
        for s in ([1] if wheel else [-1,1]):
            if not lever: continue
            body.box((x+s*.315,y+.049,z-.30),(.119,.093,.37),TRIM,.031)
            body.rod((x+s*.315,deck-.012,z-.18),(x+s*.315,y+.044,z-.18),.033,STEEL)
            handle=pivot("Drive lever" if s==1 else "Left lever",p,(x+s*.315,y+.087,z-.334))
            stick=Batch()
            stick.rod((0,0,0),(0,.184,-.055),.016,STEEL)
            stick.rod((0,.149,-.043),(0,.246,-.073),.033,AMBER,12)
            stick.build("Control handle",handle,self.paint,smooth=True)
            pivot("Lever grip" if s==1 else "Left grip",handle,(0,.201,-.058))

    def beacon(self,at,target=None):
        x,y,z=at
        batch=target or self.static
        batch.rod((x,y-.022,z),(x,y+.049,z),.088,DARK,16)
        batch.rod((x,y+.045,z),(x,y+.16,z),.073,AMBER,16)

    def lights(self,x,y,z,front=True):
        s=-1 if front else 1
        self.static.box((x,y,z),(.301,.134,.097),DARK,.029)
        self.static.box((x,y,z+s*.055),(.218,.088,.027),LENS if front else RED,.013)
        self.static.box((x+(.129 if x>0 else -.129),y,z+s*.053),(.03,.086,.022),AMBER,.008)

    def cab(self,seat,colour,*,width=.977,height=1.338,parent=None,target=None,windows=None,
            wheel=True,front=-1.11,back=.538,slant=.203,guard=False):
        x,y,z=seat
        deck=y-.447
        top=y+height
        p=parent or self.root
        body=target or self.static
        glass=windows or self.windows
        self.operator(seat,parent=p,target=body,wheel=wheel)
        a,b,c=z+front,z+front+slant,z+back
        left,right=x-width*.5,x+width*.5
        body.box((x,deck-.053,(a+c)*.5),(width+.035,.106,c-a+.057),colour,.072)
        body.box((x,top+.036,(b+c)*.5),(width+.082,.079,c-b+.112),DARK,.084)
        body.box((x,top+.087,(b+c)*.5),(width+.043,.042,c-b+.077),colour,.09)
        for side in [left,right]:
            body.rod((side,deck-.024,a),(side,top+.043,b),.046,TRIM)
            body.rod((side,deck-.024,c),(side,top+.043,c),.059,DARK)
        for at,offset in [(a,slant),(c,0)]:
            glass.loft([[(xx,yy,zz+dz) for xx,dz in [(left+.019,-.006),(right-.019,-.006),(right-.019,.006),(left+.019,.006)]]
                        for yy,zz in [(deck+.015,at),(top-.013,at+offset)]],"80b3c9")
        body.box((x,deck+.242,c),(width-.064,.486,.086),TRIM,.03)
        body.box((x,deck+.123,a+.032),(width-.062,.245,.09),DARK,.03)
        body.rod((x,deck+.227,a-.006),(x+.177,deck+.988,a+.089),.014,DARK)
        body.rod((x+.162,deck+.722,a+.061),(x+.191,deck+1.23,a+.116),.015,DARK)
        hinge=(left,deck,c-.061)
        door=pivot("Cab door hinge",p,hinge)
        frame,pane=Batch(),Batch()
        for side,batch,last in [(left,pane,c-.058),(right,glass,c)]:
            batch.loft([[(side+dx,yy,zz) for dx,zz in [(-.006,first),(.006,first),(.006,last),(-.006,last)]]
                        for yy,first in [(deck+.03,a+.046),(top-.024,b+.046)]],"72a8c7")
        for point,other in [((deck+.053,a+.06),(top-.041,b+.06)),
                            ((deck+.053,c-.06),(top-.041,c-.06)),
                            ((deck+.053,a+.06),(deck+.053,c-.06)),
                            ((top-.041,b+.06),(top-.041,c-.06))]:
            frame.rod((left,*point),(left,*other),.027,DARK)
        frame.box((left,deck+.136,(a+c)*.5),(.047,.181,c-a-.164),colour,.019)
        frame.rod((left-.051,y+.124,a+.217),(left-.051,y+.399,a+.252),.021,LIGHT)
        for h in [.124,.399]:
            frame.rod((left-.051,y+h,a+.204+h*.12),(left,y+h,a+.106+h*.12),.018,TRIM)
        frame.build("Door surround",door,self.paint,hinge,True)
        pane.build("Door window",door,self.glass,hinge)
        if guard:
            for i in range(7):
                at=b+i*(c-b)/6
                body.rod((left,top+.127,at),(right,top+.127,at),.026,TRIM)
            for side in [left,right]:
                body.box((side,top+.111,(b+c)*.5),(.069,.076,c-b+.098),TRIM,.02)
        for side in [left+.119,right-.119]:
            body.box((side,top+.014,b-.051),(.186,.107,.079),TRIM,.022)
            body.box((side,top+.014,b-.093),(.164,.084,.013),LENS)
        return door
