// Soát một bộ phiếu trước khi dựng map: node kiem.js map-2
// Mỗi dạng, từ 1 tới 5 con đều phải về được mà không bị cắn. Lỡ đi bừa hay bị cắn mà còn từ 2 con thì vẫn phải còn đường về, không có ngõ cụt.
const fs = require('fs'), path = require('path'), L = require('./luat.js'), T = require('./toan.js');
const cho = process.argv[2] || 'map-2', bua = +process.argv[3] || 60;
let hat = 7, hong = 0; const ng = () => { hat = (hat * 1103515245 + 12345) % 2147483648; return hat / 2147483648; };
const bao = t => { hong++; console.log('  HỎNG', t); };
for (const f of fs.readdirSync(path.join(__dirname, cho)).filter(x => x.endsWith('.txt')).sort()) {
  const chu = fs.readFileSync(path.join(__dirname, cho, f), 'utf8'), m0 = L.doc(chu); console.log(m0.ten); m0.loi.forEach(bao);
  if (L.doc(L.viet(m0)).loi.length || L.viet(L.doc(L.viet(m0))) !== L.viet(m0)) bao('viết ra rồi đọc lại không giống');
  // Map phải đủ rối: không ô cụt, không ô nào bịt là đứt đôi, từ tổ tới chỗ nào phải ghé cũng có hai đường không chung ô
  const h = T.hinh(m0), noi = m0.thu.filter(o => m0.o[o].moi || o === m0.tu).filter(o => o !== m0.to);
  if (h.khoi !== 1 || h.that.length || h.cut.length || h.vong < 10) bao(`hình map: ${h.vong} vòng, chỗ thắt ${h.that}, ô cụt ${h.cut}`);
  for (const o of noi) if (T.roi(m0, m0.to, o) < 2) bao(`từ tổ tới ${o} chỉ có một đường`);
  for (const dang of L.THAN[m0.than].dang) {
    // Toán phải nói "chắc" với mọi số con, và đi lại đúng đường đó bằng luật thật thì không bị cắn
    const em = [1, 2, 3, 4, 5].map(con => { const r = T.kha(m0, dang, { con }); if (r.muc !== 'chắc') bao(`${dang} ${con} con: ${r.muc}`); else { const x = T.thu(m0, dang, r.duong, con); if (x) bao(`${dang} ${con} con: ${x}`); } return r.mua || r.muc; });
    const mua = []; let mau = '';
    for (const con of m0.kieu === 'doi' ? [1, 5] : [1, 2, 3, 4, 5]) { const m = L.doc(chu); m.con = con; const r = L.giai(m, dang, 300000); mua.push(r.duong ? r.duong.length : 'không'); if (!r.duong) bao(`${dang} từ ${con} con không về được`); if (con === m0.con || (m0.kieu === 'doi' && con === 5)) mau = r.duong ? r.duong.join(' ') : ''; }
    let can = 0, ket = 0, cut = 0; // đi bừa
    for (let k = 0; k < bua; k++) { const m = L.doc(chu), s = L.dau(m, dang); let bi = false; for (let i = 0; i < 14 && !s.ve && !s.thua; i++) { const c = L.nuocDi(m, s), n = c[Math.floor(ng() * c.length)]; bi = L.di(m, s, n).some(x => x[0] === 'can' && x[2] > 0) || bi; if (s.vua < L.ket(m, s, s.at)) ket++; } can += bi; if (!s.ve && !s.thua && s.con > 1) { const v = L.giai(m, dang, 60000, s, true); if (!v.duong && v.het) cut++; } }
    if (cut) bao(`${dang} có ${cut} thế cụt đường`);
    console.log(`  ${L.DANG[dang].ten.padEnd(8)} ${mua.join('/')} mùa | đường êm ${em.join('/')} | đi bừa 14 mùa: ${can}/${bua} lượt mất con, kẹt ${ket} mùa | ${mau}`);
  }
}
console.log(hong ? `${hong} hỏng` : 'Không hỏng'); process.exit(hong ? 1 : 0);
