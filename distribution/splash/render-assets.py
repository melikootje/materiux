#!/usr/bin/env python3
# Asset generator; Pillow is needed only for development, not boot/build.
from pathlib import Path
from PIL import Image, ImageDraw
import gzip, math, shutil

HERE=Path(__file__).resolve().parent
THEME=HERE.parents[1]/'packages/materiux-plymouth-theme/theme'
W,H=1440,3120
N=48
# Coordinates in original 1152x1536 artwork.
SOURCE_SIZE=(1152,1536)
X0,Y0,X1,Y1=440,1102,711,1155
CENTER_Y=1127
TOP,BOTTOM=400,1190
SW,SH=340,60
SX,SY=(W-SW)//2,round(H/2+(CENTER_Y-768)*1.25)-SH//2

def clean_art():
    im=Image.open(HERE/'reference.png').convert('RGB')
    assert im.size==SOURCE_SIZE
    # Reconstruct only the tiny loader region by interpolating the adjacent
    # background pixels. Leave the logo, typography and edge art intact.
    for y in range(Y0,Y1):
        t=(y-Y0+1)/(Y1-Y0+1)
        for x in range(X0,X1):
            a=im.getpixel((x,Y0-1)); b=im.getpixel((x,Y1))
            im.putpixel((x,y),tuple(round(v*(1-t)+z*t) for v,z in zip(a,b)))
    return im

def native_art(im):
    top=round(H/2+(TOP-768)*1.25)
    bottom=round(H/2+(BOTTOM-768)*1.25)
    dst=Image.new('RGB',(W,H))
    for a,b,c,d in [(0,TOP,0,top),(TOP,BOTTOM,top,bottom),(BOTTOM,1536,bottom,H)]:
        dst.paste(im.crop((0,a,1152,b)).resize((W,d-c),Image.Resampling.LANCZOS),(0,c))
    return dst

def frame(i):
    # Four-pill indeterminate indicator, smoothly transferring emphasis.
    # The last pill returns to the first, with continuous width and colour.
    p=i*4/N; k=int(p); t=p-k; t=.5-.5*math.cos(math.pi*t)
    weights=[0.0]*4; weights[k]=1-t; weights[(k+1)%4]=t
    s=3; im=Image.new('RGBA',(SW*s,SH*s)); d=ImageDraw.Draw(im)
    widths=[48+24*v for v in weights]; gap=18; x=(SW-sum(widths)-3*gap)/2
    for w,v in zip(widths,weights):
        col=tuple(round(a+(b-a)*v) for a,b in zip((226,184,248),(89,46,192)))+(255,)
        hh=27; y=(SH-hh)/2
        d.rounded_rectangle((round(x*s),round(y*s),round((x+w)*s)-1,round((y+hh)*s)-1),radius=round(hh*s/2),fill=col)
        x+=w+gap
    return im.resize((SW,SH),Image.Resampling.LANCZOS)

def compose(bg, sprite):
    out=bg.copy();out.paste(sprite,(SX,SY),sprite);return out

def main():
    THEME.mkdir(parents=True,exist_ok=True)
    bg=native_art(clean_art());bg.save(THEME/'background.png',optimize=True)
    for i in range(N):frame(i).save(THEME/f'pill-{i}.png',optimize=True)
    first=compose(bg,frame(0))
    with open(HERE/'cheetah.bgra.gz','wb') as f, gzip.GzipFile(filename='',fileobj=f,mode='wb',mtime=0,compresslevel=9) as g:
        g.write(first.convert('RGBA').tobytes('raw','BGRA'))
    first.resize((480,1040),Image.Resampling.LANCZOS).save(HERE/'preview.png')
    preview=[compose(bg,frame(i)).resize((360,780),Image.Resampling.LANCZOS) for i in range(N)]
    palette=preview[0].quantize(colors=256,method=Image.Quantize.MEDIANCUT)
    preview=[im.quantize(palette=palette,dither=Image.Dither.NONE) for im in preview]
    preview[0].save(HERE/'preview.gif',save_all=True,append_images=preview[1:],duration=40,loop=0,optimize=True,disposal=1)
    print('sprite',SX,SY,SW,SH,'frames',N)
if __name__=='__main__':main()
