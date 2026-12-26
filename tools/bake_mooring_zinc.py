import numpy as np
from PIL import Image
from pathlib import Path
size=1024
axis=((np.arange(size,dtype=np.float32)+.5)/size*128.0-64.0)
x,y=np.meshgrid(axis,axis)
cell_x=np.floor(x);cell_y=np.floor(y);u=x-cell_x;v=y-cell_y
nearest=np.full_like(x,10.0);second=np.full_like(x,10.0);tint=np.full_like(x,.5)
for i in (-1,0,1):
 for j in (-1,0,1):
  cx=cell_x+i;cy=cell_y+j
  rx=np.mod(np.sin(cx*127.1+cy*311.7)*43758.5453,1.0)
  ry=np.mod(np.sin(cx*269.5+cy*183.3)*43758.5453,1.0)
  dx=i+.12+rx*.76-u;dy=j+.12+ry*.76-v;dist=dx*dx+dy*dy
  better=dist<nearest
  second=np.where(better,nearest,np.minimum(second,dist))
  nearest=np.where(better,dist,nearest)
  tint=np.where(better,rx,tint)
grain=np.clip((second-nearest)/.13,0,1);grain=grain*grain*(3-2*grain)
shade=.48+.17*(tint-.5)-.035*(1-grain)
albedo=np.stack((shade*.93,shade*.97,shade),axis=-1)
# Keep numeric albedo values aligned with the original shader output.
rough=.43+.09*tint+.04*(1-grain)
root=Path(__file__).resolve().parents[1] / 'art/surfaces'
root.mkdir(parents=True,exist_ok=True)
Image.fromarray(np.uint8(np.round(np.clip(albedo,0,1)*255)),'RGB').save(root/'mooring_zinc_albedo.png')
Image.fromarray(np.uint8(np.round(np.clip(rough,0,1)*255)),'L').save(root/'mooring_zinc_roughness.png')
print('saved',root)
