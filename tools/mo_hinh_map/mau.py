# Xuất phiếu mẫu từ dữ liệu game: python mau.py [thư mục game]
import json, math, os, sys
NHA=os.path.dirname(os.path.abspath(__file__))+'/'
G=(sys.argv[1] if len(sys.argv)>1 else NHA+'../../game')+'/data/'
z=json.load(open(G+'zone_1.json'))
O=dict(warm_pool='A4',gravel_flat='B5',before_gap='C4',narrow_gap='C3',lower_run='D4',whirl_pit='D5',open_sky='C2',sun_step='D1',stone_door='E2',second_gap='F3',blind_hollow='F4',rock_cleft='G2',slant='D2',moss_shelf='D3',deep_run='E4',abyss_door='G5')
D=dict(sand='cát',cave='hang',reef='rạn',kelp='rêu',open_water='mở',whirl='xoáy',dark='khóa')
def gap(): # khúc cua từ 85 độ trở lên, Mũi Lao không bẻ kịp (D-098). Ô đã kề nhau thì khỏi ghi
    V={a['id']:a['at'] for a in z['areas']}; N={a['id']:a['links'] for a in z['areas']}; r=[]
    for b in V:
        for a in N[b]:
            for c in N[b]:
                if O[a]<O[c] and c not in N[a]:
                    u=(V[b][0]-V[a][0],V[b][1]-V[a][1]); v=(V[c][0]-V[b][0],V[c][1]-V[b][1])
                    if abs(math.degrees(math.atan2(u[0]*v[1]-u[1]*v[0],u[0]*v[0]+u[1]*v[1])))>=85: r.append(f'gấp {O[a]} {O[b]} {O[c]}')
    return sorted(r)
def phieu(ten,kieu,lv=None):
    d=dict(z); L=json.load(open(G+lv+'.json')) if lv else {}; d.update(L)
    r=['# '+ten,'kiểu '+kieu,f"cần {d['need']}",*([] if 'food' in d else [f"mọc {d.get('regrow',4)}"]),'tổ '+O[d['nest']]]
    g=d.get('groups',[{'at':d['start'],'size':1}])[0]; r.append(f"từ {O[g['at']]}"+(f" {g['size']}" if g['size']>1 else ''))
    for a in z['areas']:
        i=a['id']; p=0 if 'food' in d else L.get('prey',{}).get(i,a['prey'])
        r.append(' '.join(x for x in [O[i],D.get(a['terrain'],'.') if i not in z['locked'] else 'khóa',str(p) if p else '','>'+O[a['flows_to']] if a['flows_to'] else '',':',*[O[k] for k in a['links']]] if x))
    for h in d['hunters']: r.append('quái '+O[h['home']]+(f" {h['awake']}/{h['nap']}" if h.get('nap') else ''))
    r+=gap()
    for c in d['wounded_fish']:
        n=len(c['path']); q=' '.join(f"{O[o]}/{c['last_blood'] if k==n-1 else c['blood']}" for k,o in enumerate(c['path']))
        r.append((f"cá vào {O[c['enter']]}" if 'enter' in c else f"cá sau {O[c['after']]} {c['seasons']}/{c['every']}")+' : '+q)
    return '\n'.join(r)
M=[phieu('Màn mở đầu','đầu'),phieu('Chuyến 1: nuôi Vòm','nuôi Vòm','trip_dome'),phieu('Chuyến 2: nuôi Lướt','nuôi Lướt','trip_glider'),phieu('Chuyến 3: nuôi Trườn','nuôi Trườn','trip_crawler'),phieu('Thế cờ 1, Rễ Xương','thế 5 Rễ Xương','puzzle_1'),phieu('Thế cờ 2, Mai Đá','thế 10 Mai Đá','puzzle_2'),phieu('Thế cờ 3, Hoa Nọc','thế 11 Hoa Nọc','puzzle_3'),phieu('Thế cờ 3, Mũi Lao','thế 11 Mũi Lao','puzzle_3'),phieu('Thế cờ 2, Hàm Cát','thế 10 Hàm Cát','puzzle_2')]
json.dump(M,open(NHA+'mau.json','w',encoding='utf-8'),ensure_ascii=False,indent=1); json.dump(O,open(NHA+'ten.json','w'))
print(len(M),'phiếu')
