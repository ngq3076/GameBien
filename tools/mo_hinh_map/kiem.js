// Soát một bộ phiếu tầng trước khi dựng map: node kiem.js map-2 [số ván cho hai người chơi máy]
// Bộ phiếu là t<tầng>-<thân>.txt. Ba thân cùng đi một map, chỉ khác mình là ai.
const fs = require('fs'), path = require('path'), L = require('./luat.js'), T = require('./toan.js'), G = require('./tang.js'), N = require('./nguoi.js'), S = require('./sinh.js');
const cho = process.argv[2] || 'map-2', van = +process.argv[3] || 100; let hong = 0, tong = {};
const bao = t => { hong++; console.log('  HỎNG', t); }, doc = f => L.doc(fs.readFileSync(path.join(__dirname, cho, f), 'utf8')), than = m => L.viet({ ...m, ten: '', than: 'T', kieu: 'tang' });
const ds = fs.readdirSync(path.join(__dirname, cho)).filter(x => /^t\d-.*\.txt$/.test(x)).sort(), tangs = [...new Set(ds.map(f => f[1]))]; let truoc = null;
if (ds.length !== tangs.length * 3) bao(`có ${ds.length} phiếu cho ${tangs.length} tầng, mỗi tầng phải đủ ba thân`);
for (const t of tangs) {
  const ms = ds.filter(f => f[1] === t).map(doc), m = ms[0], dung = new Set(), duong = {}; console.log(m.ten.replace(/, [^,]*$/, ''));
  for (const x of ms) { x.loi.forEach(bao); if (than(x) !== than(m)) bao(`${x.ten}: khác map với hai thân kia`); if (L.viet(L.doc(L.viet(x))) !== L.viet(x)) bao('viết ra rồi đọc lại không giống'); if (x.quai.some(q => q.loai !== 'day' && !q.ngu)) bao('có Bầy Mút không bao giờ ngủ'); }
  if (truoc && m.con !== truoc) bao(`tầng này đi từ ${m.con} con mà cửa tầng trước đòi ${truoc}`); truoc = m.can;
  console.log(`  ${m.thu.length} ô, ${T.khu(m).so} khu, ${new Set(m.thu.flatMap(o => Object.keys(m.o[o].cua).map(k => [o, k].sort().join()))).size} cửa`);
  for (const x of ms) for (const d of L.THAN[x.than].dang) {
    const ten = L.DANG[d].ten; if (T.san(x, d, { khongchieu: true })) bao(`${ten} không cần chiêu vẫn qua được`);
    const it = T.san(x, d); let r = null;
    for (const con of [x.con, x.con + 1, x.con + 2]) { const k = T.kha(x, d, { con }); if (k.muc !== 'chắc') bao(`${ten} ${con} con: ${k.muc}`); else { const h = T.thu(x, d, k.duong, con); if (h) bao(`${ten} ${con} con: ${h}`); } if (con === x.con) r = k; }
    if (!r.duong) continue; const c = G.cach(x, d, 7) || [], cua = G.quaCua(x, r.duong).length; duong[x.than] = new Set([...(duong[x.than] || []), ...r.duong]); c.forEach(z => z.duong.forEach(o => dung.add(o)));
    if (cua < 3) bao(`${ten} chỉ qua ${cua} cửa`); if (c.length < 2) bao(`${ten} chỉ có ${c.length} cách giải`);
    const a = N.choi(x, d, 'thường', van, S.ng(5)), b = N.choi(x, d, 'bừa', van, S.ng(6)), pt = z => Math.round(z * 100) + '%'; if (a.xong < 0.5) bao(`${ten}: người chơi thường chỉ qua ${pt(a.xong)}`); if (b.xong > 0.25) bao(`${ten}: bấm bừa mà qua ${pt(b.xong)}`);
    tong[d] = (tong[d] || 0) + r.mua;
    console.log(`  ${ten.padEnd(8)} ít nhất ${it}, đường êm ${r.mua} mùa, ${cua} lần dùng chiêu, ${c.length} cách | người thường qua ${pt(a.xong)}, ${Math.round(a.mua)} mùa, mất con ${pt(a.dau)} ván | bấm bừa qua ${pt(b.xong)}`);
  }
  const p = Object.keys(duong), g = p.flatMap((a, i) => p.slice(i + 1).map(b => [...duong[a]].filter(o => duong[b].has(o)).length / Math.min(duong[a].size, duong[b].size))); console.log(`  đường của hai thân chung nhau nhiều nhất ${Math.round(100 * Math.max(...g))}% số ô`);
  const thua = m.thu.filter(o => !dung.has(o)); if (thua.length) bao('ô thừa, không cách giải nào dùng tới: ' + thua.join(' '));
}
console.log('Cả vùng: ' + Object.entries(tong).map(([d, n]) => `${L.DANG[d].ten} ${n} mùa`).join(', '));
console.log(hong ? `${hong} hỏng` : 'Không hỏng'); process.exit(hong ? 1 : 0);
