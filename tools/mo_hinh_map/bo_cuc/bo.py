# bo.py <tầng> <hạt>: từ phiếu ra bố cục tự nhiên, giữ nguyên ô nào nối ô nào
import json,sys,numpy as np,math
t=int(sys.argv[1]);R=np.random.default_rng(int(sys.argv[2]));m=json.load(open('map.json'))[t-1]
O=m['o'];ix={o['id']:i for i,o in enumerate(O)};n=len(O);khu=np.array([o['khu'] for o in O])
P=np.array([[ord(o['id'][0])-65,int(o['id'][1:])-1] for o in O],float)
E=sorted({tuple(sorted((ix[o['id']],ix[k]))) for o in O for k in o['loi']});C=sorted({tuple(sorted((ix[o['id']],ix[k]))) for o in O for k in o['cua']})
song=np.array([o['dat'] in('cat','hang','ran','reu','mo','xoay') for o in O])
# cỡ ô: chỗ ở to, lối qua nhỏ, lệch nhau nhiều
r=np.where(song,R.uniform(.34,.60,n),R.uniform(.17,.33,n))
for i,o in enumerate(O):
    if o['dat']=='hang': r[i]=R.uniform(.26,.36)
    if o['xa']: r[i]=max(r[i],R.uniform(.38,.5))
    if o['id'] in(m['tu'],m['to']): r[i]=R.uniform(.36,.44)
L={e:r[e[0]]+r[e[1]]+abs(R.normal(0,.55)) for e in E};L.update({c:r[c[0]]+r[c[1]]+.22+abs(R.normal(0,.22)) for c in C})
A=E+C;ke=[[] for _ in range(n)]
for a in A: ke[a[0]].append(a);ke[a[1]].append(a)
S=1.25;P=P*S;ph=R.uniform(0,6.28,8)
P=P+np.c_[.75*np.sin(P[:,1]*1.1+ph[0])+.45*np.sin(P[:,0]*1.9+ph[1]),.8*np.sin(P[:,0]*.95+ph[2])+.45*np.sin(P[:,1]*2.1+ph[3]+P[:,0])]
noi={frozenset(a) for a in A}
def cat(p,q,a,b):
    f=lambda u,v,w:(v[0]-u[0])*(w[1]-u[1])-(v[1]-u[1])*(w[0]-u[0]);return f(p,q,a)*f(p,q,b)<0 and f(a,b,p)*f(a,b,q)<0
def doan(p,a,b):
    d=b-a;t=np.clip(((p-a)@d)/(d@d+1e-9),0,1);return np.hypot(*(p-a-t*d))
def gia(i):
    c=0;p=P[i]
    d=np.hypot(P[:,0]-p[0],P[:,1]-p[1]);d[i]=9
    for j in range(n):
        if j==i:continue
        g=r[i]+r[j]+(.10 if khu[i]==khu[j] else .30 if frozenset((i,j)) not in noi else .16);c+=30*max(0,g-d[j])**2*(3 if khu[i]!=khu[j] else 1)
    for a in ke[i]:c+=2.2*(math.dist(P[a[0]],P[a[1]])-L[a])**2
    for a in ke[i]:
        for b in A:
            if len({*a,*b})==4 and cat(P[a[0]],P[a[1]],P[b[0]],P[b[1]]):c+=40
        for j in range(n):
            if j not in a:
                h=r[j]+(.12 if khu[j]==khu[i] else .28)-doan(P[j],P[a[0]],P[a[1]]);c+=25*max(0,h)**2
    for b in A:
        if i not in b:
            h=r[i]+(.12 if khu[b[0]]==khu[i] else .28)-doan(p,P[b[0]],P[b[1]]);c+=25*max(0,h)**2
    # không cho ba ô liền nhau thẳng hàng
    for a in ke[i]:
        j=a[0]+a[1]-i
        for v in [(i,a2[0]+a2[1]-i) for a2 in ke[i] if a2>a]:
            u1=P[j]-p;u2=P[v[1]]-p;cs=u1@u2/(np.hypot(*u1)*np.hypot(*u2)+1e-9);c+=.55*max(0,-cs-.80)*5
        dv=np.abs(P[j]-p);c+=.35*max(0,.22-min(dv)/ (max(dv)+1e-9))*4
    return c
N=int(sys.argv[3]) if len(sys.argv)>3 else 16000
for s in range(N):
    T=.6*(1-s/N)**2+.002;i=R.integers(n);o=P[i].copy();a=gia(i);P[i]=o+R.normal(0,.06+.35*(1-s/N),2);b=gia(i)
    if b>a and R.random()>math.exp((a-b)/T):P[i]=o
x=sum(cat(P[a[0]],P[a[1]],P[b[0]],P[b[1]]) for q,a in enumerate(A) for b in A[q+1:] if len({*a,*b})==4)
dai=[math.dist(P[a[0]],P[a[1]]) for a in A]
hang=0
for i in range(n):
    for a in ke[i]:
        for b in ke[i]:
            if a<b:
                u,v=P[a[0]+a[1]-i]-P[i],P[b[0]+b[1]-i]-P[i];hang+=u@v/(np.hypot(*u)*np.hypot(*v))<-math.cos(math.radians(8))
ov=min(math.dist(P[i],P[j])-r[i]-r[j] for i in range(n) for j in range(i))
print('tầng',t,'lối cắt nhau',x,'| ô to/nhỏ %.1f'%(r.max()/r.min()),'| lối dài/ngắn %.1f'%(max(dai)/min(dai)),'| ba ô thẳng hàng',hang,'| hở nhỏ nhất %.2f'%ov)
json.dump(dict(P=P.tolist(),r=r.tolist(),E=E,C=C),open(f'bo{t}-{sys.argv[2]}.json','w'))
