// Hai việc: đổi phiếu thành file dữ liệu của game (node so.js game phieu.txt), và so mô hình với luật thật (chay.sh gọi tao rồi xem).
const fs=require('fs'),L=require('./luat.js');const O=require('./ten.json'),R=Object.fromEntries(Object.entries(O).map(([a,b])=>[b,a]));
const D={RX:'bone_root',HC:'sand_maw',MD:'stone_shell',HN:'venom_bloom',ML:'lance_fin'},T={T:'crawler',V:'dome',L:'glider'},LONG={canh:'guard',theo:'follow',tim:'search',ve:'return',no:'fed',ket:'held'};
const DAT={cat:'sand',hang:'cave',ran:'reef',reu:'kelp',mo:'open_water',xoay:'whirl',qua:'pass',khoa:'dark'},CH={RX:'clean',HC:'trap',MD:'seal',HN:'venom'};
let hat=+process.argv[3]||1;const ng=()=>{hat=(hat*1103515245+12345)%2147483648;return hat/2147483648},ch=a=>a[Math.floor(ng()*a.length)];
function game(m){ // phiếu -> file dữ liệu của game
 const j={_source:'mau',need:m.can,start:m.tu,nest:m.to,locked:m.thu.filter(o=>L.khoa(m,o)),regrow:m.moc,areas:m.thu.map(o=>({id:o,name:o,at:[o.charCodeAt(0)-65,+o.slice(1)],terrain:o===m.to?'nest':DAT[m.o[o].dat],flows_to:m.o[o].nuoc,links:m.o[o].loi,prey:m.o[o].moi})),
 hunters:m.quai.map((q,i)=>({id:'q'+i,kind:'leech_pack',home:q.o,size:4,awake:q.thuc,nap:q.ngu})),wounded_fish:m.ca.map((c,i)=>Object.assign({id:'c'+i,path:c.duong.map(x=>x.o),blood:c.duong[0].mau,last_blood:c.duong[c.duong.length-1].mau},c.vao?{enter:c.vao}:{after:c.sau,seasons:c.mua,every:c.moi}))};
 if(m.kieu==='nuoi'){j.body=T[m.than];j.food={spare:L.SO.du,pile:L.SO.day,keep:L.SO.chua}} if(m.kieu==='the'){j.limit=m.gioi} if(m.kieu!=='dau')j.groups=[{at:m.tu,size:m.con}]; return j}
function phieu(i){ // một map ngẫu nhiên
 const n=6+Math.floor(ng()*13),id=[];for(let k=0;k<n;k++)id.push('ABCDE'[k%5]+(1+Math.floor(k/5)));const loi=id.map(()=>new Set());for(let k=1;k<n;k++){const q=Math.floor(ng()*k);loi[k].add(q);loi[q].add(k)}for(let k=0;k<n/2;k++){const a=Math.floor(ng()*n),b=Math.floor(ng()*n);if(a!==b){loi[a].add(b);loi[b].add(a)}}
 const ki=ch(['dau','nuoi','nuoi','nuoi','the']);const d=id.map((o,k)=>k===0?'.':ng()<.05?'khóa':ch(['cát','hang','rạn','rêu','mở','xoáy','.']));
 const r=['# ngẫu nhiên '+i,'kiểu '+(ki==='dau'?'đầu':ki==='nuoi'?'nuôi '+ch(['Trườn','Vòm','Lướt']):'thế '+(8+Math.floor(ng()*12))+' '+ch(['Rễ Xương','Hàm Cát','Mai Đá','Hoa Nọc','Mũi Lao'])),'cần '+(2+Math.floor(ng()*4)),'mọc '+(2+Math.floor(ng()*3)),'tổ '+id[0],'từ '+(ki==='nuoi'?id[0]:id[1])+' '+(ki==='dau'?1:1+Math.floor(ng()*4))];
 if(ng()<.3)r.push('giáp '+(1+Math.floor(ng()*2)));
 id.forEach((o,k)=>r.push([o,d[k],k&&d[k]!=='khóa'?Math.floor(ng()*4)||'':'',ng()<.8?'>'+id[ch([...loi[k]])]:'',':',...[...loi[k]].map(x=>id[x])].filter(x=>x!=='').join(' ')));
 const vt=k=>[id[k].charCodeAt(0),+id[k].slice(1)];for(let b=0;b<n;b++)for(const a of loi[b])for(const c of loi[b])if(a<c&&!loi[a].has(c)){const[A,B,C]=[a,b,c].map(vt),u=[B[0]-A[0],B[1]-A[1]],v=[C[0]-B[0],C[1]-B[1]];if(Math.abs(Math.atan2(u[0]*v[1]-u[1]*v[0],u[0]*v[0]+u[1]*v[1]))*180/Math.PI>=85)r.push(`gấp ${id[a]} ${id[b]} ${id[c]}`)}
 const xa=id.slice(2).filter((o,k)=>d[k+2]!=='khóa'),qs=new Set();for(let k=0;k<ch([0,1,1,2,2,3]);k++)if(xa.length)qs.add(ch(xa));for(const q of qs)r.push('quái '+q+(ki==='nuoi'||ng()<.4?` ${1+Math.floor(ng()*4)}/${1+Math.floor(ng()*4)}`:''));
 if(ng()<.5)for(let k=0;k<2;k++){const p=[Math.floor(ng()*n)];for(let z=0;z<2;z++)p.push(ch([...loi[p[p.length-1]]]));r.push((ng()<.5?'cá vào '+ch(id):`cá sau ${ch(id)} ${3+Math.floor(ng()*5)}/${4+Math.floor(ng()*5)}`)+' : '+`${id[p[0]]}/3 ${id[p[1]]}/3 ${id[p[2]]}/4`)}
 return r.join('\n')}
const cap=o=>Object.entries(o).sort((a,b)=>a[0]<b[0]?-1:1).map(([k,v])=>k+':'+v).join(',');
function in_(m,s,E){const e=o=>o&&E?E[o]:o;const mp=v=>cap(Object.fromEntries([...v].map(([k,n])=>[e(k),n])));
 return [s.mua,e(s.at),s.con,s.an,e(s.yen),s.nha,s.dan,s.ke,T[s.than]||'',D[s.dang]||'',D[s.ngam]||'',s.met,[s.swims,s.in_blood,s.still,s.lurk,s.near].join(' '),s.xong.map(x=>D[x]).sort().join(','),cap(Object.fromEntries(Object.entries(s.song).map(([k,v])=>[DAT[k],v]))),s.giap,mp(Object.entries(s.moi)),mp(s.mau),mp(s.noc),s.quai.map(q=>[e(q.at),LONG[q.long],q.kien,q.nghi].join(' ')).join('; '),s.ca?m._ca[s.ca.i]+s.ca.b:'',s.ve,s.thua,m.thu.filter(o=>L.can(m,s,o)==='').map(e).sort().join(','),!!s.dang&&s.dang!=='ML'&&L.can(m,s,'chieu')===''].join('|')}
if(process.argv[2]==='game'){const m=L.doc(fs.readFileSync(process.argv[3],'utf8'));if(m.loi.length){console.error(m.loi);process.exit(1)}console.log(JSON.stringify(game(m),null,1));process.exit(0)}
const M=require('./mau.json');const FILE=['','trip_dome','trip_glider','trip_crawler','puzzle_1','puzzle_2','puzzle_3','puzzle_3','puzzle_2'];
function chay(chu,E,file,zone,ghi){const m=L.doc(chu);m._ca=m.ca.map((c,i)=>'c'+i);if(E){m._ca=JSON.parse(fs.readFileSync(process.env.GAME+'/data/zone_1.json')).wounded_fish.map(x=>x.id)}
 const s=L.dau(m),nuoi=m.kieu==='nuoi',lai=nuoi&&ng()<.35;const gifts={size:m.con,armor:m.giap};if(m.kieu==='the'){gifts.kin=D[m.dang]}else if(lai){const d=ch(L.THAN[m.than].dang);s.than=m.than;s.dang=s.ngam=d;s.quai.forEach(q=>{q.nghi=q.ngu;q.long=q.ngu>0?'no':'canh'});L.rai(m,s);gifts.body=T[m.than];gifts.kin=gifts.aim=D[d]}
 if(m.kieu==='the')s.ngam='';const giap=ng()<.2?1:0;s.giap+=giap;gifts.armor+=giap;
 const g=E||null,e=o=>o==='chieu'?CH[s.dang]:g?g[o]:o,buoc=[],ra=[in_(m,s,g)];
 let muon=nuoi&&!lai?ch(L.THAN[m.than].dang):'',san=ng()<.7&&!process.env.NGAU?L.giai(m,muon,8000,s).duong:null,lech=ng()<.5?0:.12;
 for(let k=0;k<45&&!s.ve&&!s.thua;k++){if(s.than&&!s.dang&&!s.ngam||(s.than&&!s.dang&&ng()<.05)){const d=muon&&ng()<.8?muon:ch(L.THAN[s.than].dang);L.chon(s,d);buoc.push('aim:'+D[d]);ra.push(in_(m,s,g))}
  let n;if(san&&san.length&&ng()>=lech&&L.can(m,s,san[0])==='')n=san.shift();else{san=null;const c=L.nuocDi(m,s);n=c.includes('chieu')&&ng()<.4?'chieu':ng()<.2?s.at:ch(c)}
  buoc.push(e(n));L.di(m,s,n);ra.push(in_(m,s,g))}
 return {job:{zone,level:file,gifts,steps:buoc},ra}}
const v=[];const N=+process.argv[4]||60,X=+process.argv[5]||300;
M.forEach((t,i)=>{for(let k=0;k<N;k++)v.push(chay(t,R,FILE[i],'zone_1'))});
for(let i=0;i<X;i++){const t=phieu(i);const m=L.doc(t);if(m.loi.length){console.log(m.loi,t);process.exit(1)}if(process.argv[2]==='tao')fs.writeFileSync('g/data/r'+i+'.json',JSON.stringify(game(m)));for(let k=0;k<3;k++)v.push(chay(t,null,'','r'+i))}
if(process.argv[2]==='tao'){fs.writeFileSync('jobs.json',JSON.stringify(v.map(x=>x.job)));const mua=v.reduce((a,x)=>a+x.job.steps.length,0),het=v.map(x=>x.ra[x.ra.length-1].split('|'));console.log('lượt',v.length,'bước',mua,'về',het.filter(x=>x[21]==='true').length,'bị cắn/thua',het.filter(x=>x[22]==='true').length,'có dạng',het.filter(x=>x[9]).length)}
else{const g=fs.readFileSync('ra.txt','utf8').split('\n=\n');let hong=0,buoc=0;const ten='mùa ở con ăn yên nhà đàn kế thân dạng ngắm mệt đếm xong sống giáp mồi máu nọc quái cá về thua đi chiêu'.split(' ');v.forEach((x,i)=>{const a=g[i].split('\n');for(let k=0;k<x.ra.length;k++){buoc++;if(a[k]!==x.ra[k]&&!(x.job.gifts.kin&&!x.job.gifts.body&&a[k].split('|')[22]==='true'&&x.ra[k].split('|')[22]==='true')){const A=a[k]?a[k].split('|'):[],B=x.ra[k].split('|');if(hong++<6)console.log('LỆCH',x.job.zone,x.job.level,'bước',k,x.job.steps[k-1],ten.filter((_,z)=>A[z]!==B[z]).map((t)=>{const z=ten.indexOf(t);return t+': game '+A[z]+' / mẫu '+B[z]}).join(' ; '));break}}});console.log('so',v.length,'lượt,',buoc,'thế, lệch',hong)}
