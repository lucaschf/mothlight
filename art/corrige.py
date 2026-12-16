import sys
from PIL import Image
import numpy as np
O='C:/Users/Lucas/Projects/lampiao/art/assets/orig/'; D='C:/Users/Lucas/Projects/lampiao/art/assets/'
def sprite(a):
    rgb=a[...,:3]; L=rgb.mean(2,keepdims=True)
    ws=np.clip((0.45-L)/0.45,0,1); wm=np.clip(1-np.abs(L-0.55)/0.3,0,1)
    rgb=rgb+wm*np.array([-0.06,0.015,0.04])+ws*np.array([-0.06,0.01,0.035])
    L2=rgb.mean(2,keepdims=True); rgb=L2+(rgb-L2)*1.08          # um pouco mais de cor depois de tirar o sépia
    rgb=rgb*(1-0.45*ws**1.6)                                        # traço e sombras mais fundos
    rgb=0.5+(rgb-0.5)*1.06
    a[...,:3]=np.clip(rgb,0,1); return a
def mapa(a, lo, hi):
    rgb=a[...,:3]; rgb=(rgb-lo)/(hi-lo)                              # níveis
    rgb=np.clip(rgb,0,1); rgb=rgb+0.18*np.sin(np.pi*(rgb-0.5))/np.pi*2*np.clip(1-rgb,0,1)*0  # (reservado)
    L=rgb.mean(2,keepdims=True); s=1/(1+np.exp(-(L-0.42)*7)); s0=1/(1+np.exp(0.42*7)); s1=1/(1+np.exp(-0.58*7))
    Ln=((s-s0)/(s1-s0))**1.25; rgb=rgb*(Ln/np.maximum(L,1e-4))**0.85        # curva S, preservando a cor
    L2=rgb.mean(2,keepdims=True); rgb=L2+(rgb-L2)*0.92
    a[...,:3]=np.clip(rgb,0,1); return a
def run(f, kind, **k):
    im=Image.open(O+f).convert('RGBA'); a=np.asarray(im).astype(float)/255
    a=sprite(a) if kind=='s' else mapa(a,**k)
    out=Image.fromarray((a*255+0.5).astype('uint8'))
    if f.endswith('.webp'): out.convert('RGB').save(D+f, quality=85)
    else: out.save(D+f)
P=np.asarray(Image.open(O+'praca.webp').convert('RGB')).astype(float)/255
plo,phi=np.percentile(P,1.5),np.percentile(P,99.7)
F=np.asarray(Image.open(O+'plat-fundo.webp').convert('RGB')).astype(float)/255
flo,fhi=np.percentile(F,1.5),np.percentile(F,99.7)
print('praca',plo,phi,'fundo',flo,fhi)
import os
for f in sorted(os.listdir(O)):
    if f=='praca.webp' or f.startswith('camada-'): run(f,'m',lo=plo,hi=phi)
    elif f=='plat-fundo.webp': run(f,'m',lo=flo,hi=fhi)
    elif f.startswith(('plat-casa','plat-chao','plat-caixote','plat-tabua','plat-poste')): run(f,'s')
    else: run(f,'s')
print('ok')
