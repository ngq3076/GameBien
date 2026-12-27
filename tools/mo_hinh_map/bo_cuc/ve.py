import json,sys,math,numpy as np
from scipy.ndimage import gaussian_filter as G,zoom
from PIL import Image,ImageDraw,ImageFont
import glob
t,h=int(sys.argv[1]),sys.argv[2];W=int(sys.argv[3]) if len(sys.argv)>3 else 1300
m=json.load(open('map.json'))[t-1];b=json.load(open(f'bo{t}-{h}.json'));P=np.array(b['P']);r=np.array(b['r']);O=m['o'];n=len(O);R=np.random.default_rng(7)
lo=(P-r[:,None]).min(0)-.55;hi=(P+r[:,None]).max(0)+.55;K=W/(hi[0]-lo[0]);H=int((hi[1]-lo[1])*K);P=(P-lo)
q=2;w,hh=W//q,H//q;k=K/q;Y,X=np.mgrid[0:hh,0:w].astype(np.float32);X/=k;Y/=k
def fbm(s,se,oc=5):
    g=np.random.default_rng(se);a=np.zeros((hh,w),np.float32);am=1
    for i in range(oc):
        c=max(s/2**i,2/k);nx,ny=int(w/k/c)+3,int(hh/k/c)+3;z=zoom(g.normal(size=(ny,nx)).astype(np.float32),(hh/(ny-1.0)*1.02,w/(nx-1.0)*1.02),order=3)[:hh,:w];a+=am*z/ (z.std()+1e-6);am*=.55
    return a/a.std()
wx,wy=fbm(.9,1),fbm(.9,2);A,B=X+.055*wx,Y+.055*wy;ro=fbm(.35,3)
D=np.full((max(o['khu'] for o in O)+1,hh,w),9,np.float32);o_=np.full((n,hh,w),9,np.float32) if n<40 else None
th=R.uniform(0,3.14,n);el=R.uniform(.78,1.0,n)
for i,o in enumerate(O):
    dx,dy=A-P[i,0],B-P[i,1];c,s=math.cos(th[i]),math.sin(th[i]);u,v=dx*c+dy*s,-dx*s+dy*c;o_[i]=np.hypot(u,v/el[i])-r[i];D[o['khu']]=np.minimum(D[o['khu']],o_[i])
def cong(a,c,se):
    g=np.random.default_rng(se);d=P[c]-P[a];mid=(P[a]+P[c])/2+np.array([-d[1],d[0]])*g.choice([-1,1])*g.uniform(.12,.26);s=np.linspace(0,1,26)[:,None];return (1-s)**2*P[a]+2*s*(1-s)*mid+s*s*P[c]
cv={}
for e in b['E']+b['C']:
    cv[tuple(e)]=cong(*e,e[0]*50+e[1])
for a,c in b['E']:
    l=cv[a,c];z=np.full((hh,w),9,np.float32);ww=R.uniform(.075,.17)
    for x,y in l:z=np.minimum(z,np.hypot(A-x,B-y)-ww)
    D[O[a]['khu']]=np.minimum(D[O[a]['khu']],z)
d=D.min(0)+.02*ro
MAU=dict(cat=(196,170,118),hang=(92,78,70),ran=(150,96,112),reu=(84,118,82),mo=(66,116,150),xoay=(48,92,132),qua=(74,92,98))
nen=np.zeros((hh,w,3),np.float32);ww=np.zeros((hh,w,1),np.float32)
for i,o in enumerate(O):
    g=np.exp(-np.maximum(o_[i]+.10,0)*9)[...,None];nen+=g*np.array(MAU[o['dat']],np.float32);ww+=g
nen/=ww+1e-4
tr=1/(1+np.exp(np.minimum(d,2)*42)) # trong vũng
sau=np.clip(-d/.35,0,1)
vat=fbm(.12,5,4);sang=.72+.30*sau+.07*vat
im=nen*(sang*tr)[...,None]
# đá: đen xanh, có gờ sáng sát mép nước, rễ chạy
da=np.array([13,22,29],np.float32)*(1+.22*fbm(.5,8))[...,None]+np.array([10,17,20],np.float32)*(np.exp(-np.maximum(d,0)*11)*(1+.35*vat))[...,None]
re=np.abs(fbm(1.1,11,4));da+=np.array([20,22,18],np.float32)*np.exp(-(re/.055)**2)[...,None]*.55
im+=da*(1-tr)[...,None]
im*=(1-.45*np.exp(-((d+.0)/.045)**2))[...,None] # bóng dưới mép đá
for i,o in enumerate(O):
    e=np.clip(-o_[i]/r[i],0,1);x,y=X-P[i,0],Y-P[i,1]
    if o['dat']=='xoay':
        an=np.arctan2(y,x)+7*np.log(np.hypot(x,y)/r[i]+.12);im+=(np.maximum(0,np.sin(an*3))**5*np.minimum(1,e*3)*38)[...,None]*np.array([.6,.95,1.1])
        im*=(1-.55*np.exp(-(np.hypot(x,y)/(r[i]*.28))**2))[...,None]
    if o['dat']=='mo': im+=(np.exp(-((x+.1)**2+(y+.12)**2)/(r[i]*.62)**2)*55)[...,None]*np.array([.6,.95,1.15])
    if o['dat']=='hang': im*=(1-.72*np.clip(e*1.7,0,1))[...,None]
    if o['dat']=='cat': im+=(np.sin((x*.8+y*.6+.05*wx)*62)*7*np.minimum(1,e*4))[...,None]
    if o['ram']: im=im*(1-.4*np.minimum(1,e*2.5))[...,None]+(np.maximum(0,np.sin((x*.95-y*.3+.07*wy)*58))**2*np.minimum(1,e*3)*30)[...,None]*np.array([.35,.9,.4])
    if o['xa']: im*=(1-.35*np.minimum(1,e*2))[...,None]
im=np.clip(im,0,255).astype(np.uint8);I=Image.fromarray(im).resize((W,H),Image.BICUBIC);dr=ImageDraw.Draw(I,'RGBA');p=lambda v:(v[0]*K,v[1]*K)
def dom(x,y,c,s):dr.ellipse((x-s,y-s,x+s,y+s),fill=c)
for i,o in enumerate(O):
    if o['dat']in('ran','reu','cat'):
        for _ in range(int(r[i]**2*(230 if o['dat']!='cat' else 60))):
            a,q_=R.uniform(0,6.28),r[i]*math.sqrt(R.random())*.9;x,y=p(P[i]+[q_*math.cos(a),q_*math.sin(a)])
            c={'ran':[(232,120,140,150),(240,176,96,140),(130,190,200,130),(190,120,200,130)],'reu':[(120,170,96,130),(70,120,70,150)],'cat':[(226,206,160,90),(120,100,70,110)]}[o['dat']];s=R.uniform(1.5,5.5 if o['dat']!='cat' else 3)*W/1300;dom(x,y,c[R.integers(len(c))],s)
CM=dict(T=(236,196,96),V=(240,128,160),L=(116,206,246));TEN=dict(T='kẽ',V='gai',L='xiết')
F=lambda s:ImageFont.truetype([x for x in glob.glob('/usr/share/fonts/**/*.otf',recursive=True) if x.endswith('Inter-Bold.otf')][0],int(s*W/1300))
id_=[o['id'] for o in O]
for a,c in b['C']:
    th_=O[a]['cua'].get(id_[c]) or O[c]['cua'].get(id_[a]);l=cv[a,c];co=CM[th_];z=W/1300
    pt=[v for v in l if math.dist(v,P[a])>r[a]*.86 and math.dist(v,P[c])>r[c]*.86] or [l[12],l[13]]
    if len(pt)<3: pt=[l[10],l[13],l[15]]
    xy=[p(v) for v in pt]
    if th_=='T': dr.line(xy,fill=(4,8,10,235),width=int(17*z),joint='curve');dr.line(xy,fill=co+(170,),width=int(3*z),joint='curve')
    if th_=='L':
        dr.line(xy,fill=(24,64,88,220),width=int(26*z),joint='curve')
        for o2 in(-8,-2.5,3,8):
            d_=np.array(pt[-1])-pt[0];nn=np.array([-d_[1],d_[0]])/(np.hypot(*d_)+1e-9);dr.line([(x+nn[0]*o2*z,y+nn[1]*o2*z) for x,y in xy],fill=co+(105,),width=int(2*z),joint='curve')
    if th_=='V':
        dr.line(xy,fill=(40,18,28,230),width=int(24*z),joint='curve')
        for x,y in xy[::2]:
            for _ in range(3):
                a_=R.uniform(0,6.28);s=R.uniform(8,19)*z;dr.polygon([(x+3*z*math.cos(a_+1.57),y+3*z*math.sin(a_+1.57)),(x+s*math.cos(a_),y+s*math.sin(a_)),(x-3*z*math.cos(a_+1.57),y-3*z*math.sin(a_+1.57))],fill=co+(150,))
f,g=F(17),F(14)
for i,o in enumerate(O):
    x,y=p(P[i]);dr.text((x,y),o['id'],font=f,fill=(235,240,240,235),anchor='mm',stroke_width=2,stroke_fill=(6,12,16,200))
    for j in range(o['moi']): dom(x+(j*13-6*(o['moi']-1))*W/1300,y+18*W/1300,(255,232,170,235),4.2*W/1300)
for a,l in m['quai']:
    i=id_.index(a);x,y=p(P[i]);y-=22*W/1300;s=9*W/1300;dr.polygon([(x,y-s),(x+s,y),(x,y+s),(x-s,y)] if l=='day' else [(x,y-s),(x+s,y+s*.8),(x-s,y+s*.8)],fill=(236,72,72,240))
for a,tx in((m['tu'],'vào'),(m['to'],'xuống')):
    i=id_.index(a);x,y=p(P[i]);dr.text((x,y+20*W/1300),tx,font=g,fill=(255,236,190,255),anchor='mm',stroke_width=2,stroke_fill=(6,12,16,220))
I.save(f'v{t}-{h}.png');print(I.size)
