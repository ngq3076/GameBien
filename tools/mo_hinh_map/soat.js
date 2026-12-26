// Soát phép tính đường đi: node soat.js <hạt> <số map>. Vẽ map bừa, hỏi toan.js, rồi cho máy giải thử hết mọi cách đi để đối chiếu.
// "chắc" mà đi lại bị cắn, hay "không" mà máy giải tìm ra đường, hay máy đi nhanh hơn số mùa ít nhất, thì là phép tính sai.
const L=require('./luat.js'),T=require('./toan.js');
const h=+process.argv[2]||1;const N=+process.argv[3]||60;const ng=require('./sinh.js').ng(h),R=n=>Math.floor(ng()*n);
function map(){const w=3+R(3),c=3+R(2),id=(x,y)=>'ABCDEFG'[x]+(y+1),o=[];for(let x=0;x<w;x++)for(let y=0;y<c;y++)if(R(10)<8)o.push([x,y]);
 const co=new Set(o.map(p=>id(...p))),e={};for(const [x,y] of o)e[id(x,y)]=new Set();for(const [x,y] of o)for(const [dx,dy] of [[1,0],[0,1],[1,1],[1,-1]]){const k=id(x+dx,y+dy);if(x+dx<w&&y+dy<c&&y+dy>=0&&co.has(k)&&R(10)<(dx&&dy?2:7))e[id(x,y)].add(k),e[k].add(id(x,y))}
 const ds=o.map(p=>id(...p)),cu={};for(const k of ds)cu[k]=[];if(R(2))for(const a of ds)for(const b of [...e[a]])if(a<b&&R(4)===0){const t=['kẽ','gai','xiết'][R(3)];e[a].delete(b);e[b].delete(a);cu[a].push(b+'/'+t)}const thu=ds.filter(k=>e[k].size);if(thu.length<6)return map();
 const than=['Trườn','Vòm','Lướt'][R(3)],kieu=['lớn','tầng','dời'][R(3)],dat=['cát','hang','rạn','rêu','mở','xoáy'];const to=thu[R(thu.length)],tu=thu[R(thu.length)];if(to===tu)return map();
 let s=`# x\nkiểu ${kieu} ${than}\ncần ${4+R(2)}\nmọc ${3+R(2)}\ntổ ${to}\ntừ ${tu} ${1+R(4)}\n`;
 for(const k of thu){const a=[...e[k]],f=R(10)<5&&k!==to;s+=`${k} ${f?dat[R(6)]+' '+(1+R(3)):'.'}${R(8)===0?' xa4':''}${R(8)===0?' rậm4':''}${f&&R(5)===0?' vỏ3':''}${R(10)<8?' >'+a[R(a.length)]:''} : ${a.join(' ')} ${cu[k].filter(x=>thu.includes(x.split('/')[0])).join(' ')}\n`}
 for(let i=0;i<1+R(3);i++){const k=thu[R(thu.length)];if(k===to||k===tu)continue;s+=`quái ${k} ${R(3)?`${2+R(4)}/${1+R(4)}`:'dây'}\n`}return s}
const d={map:0,chac:0,khong:0,lieu:0,lieuDiDuoc:0,lieuKhongDuoc:0,chuaBiet:0};let sai=0,tt=0,tg=0;const bao=(t,chu)=>{sai++;console.log('SAI',t+'\n'+chu)};
for(let i=0;i<N;i++){const chu=map(),m=L.doc(chu),ds=L.THAN[m.than].dang,dang=ds[R(ds.length)];d.map++;let t=Date.now();const r=T.kha(m,dang);tt+=Date.now()-t;t=Date.now();const g=L.giai(m,dang,40000);tg+=Date.now()-t;
 if(g.duong&&r.it&&g.duong.length<r.it)bao(`${dang}: ít nhất ${r.it} mùa mà máy đi ${g.duong.length}`,chu);
 if(r.muc==='chắc'){d.chac++;const x=T.thu(m,dang,r.duong);if(x)bao(`${dang}: ${x}`,chu)}
 else if(r.muc==='không'){d.khong++;if(g.duong)bao(`${dang}: bảo không được mà máy đi được`,chu)}
 else{d.lieu++;if(g.duong)d.lieuDiDuoc++;else if(g.het)d.lieuKhongDuoc++;else d.chuaBiet++}}
console.log(`${d.map} map: ${d.chac} chắc, ${d.khong} không, ${d.lieu} liều (${d.lieuDiDuoc} đi được, ${d.lieuKhongDuoc} không, ${d.chuaBiet} chưa biết). Toán ${tt} ms, máy giải ${tg} ms. ${sai} sai`);process.exit(sai?1:0);
