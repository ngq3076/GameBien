// Dựng một tầng rừng từ yêu cầu bằng số: node tang.js <tầng 1|2|3> <hạt> <giây> [file.json]. File có sẵn thì tìm tiếp từ đó.
// Thay hạt bằng T, V hoặc L thì chỉ thử giao thêm cửa cho thân đó, dùng khi thân đó còn ít cách giải.
//
// Tầng là một lưới ô, chia thành vài khu. Trong khu thì ô nào sát cạnh là đi được, không có lối chéo. Giữa hai khu là vách,
// trên vách chỉ có cửa riêng của từng thân. Vì vậy không dùng chiêu thì không ra khỏi được khu đầu, đó là điều chắc chắn
// ngay từ cách dựng. Phần còn lại máy tìm: đặt cửa, mồi, quái, nước ở đâu để đường đủ dài, đủ khác nhau, đủ nhiều cách.
var Tang = (function (L, T, S, N) {
  // tu, can: tới với mấy con, cửa xuống đòi mấy con. mua: đường êm ngắn nhất phải nằm trong khoảng này.
  const YEU = {
    1: { ten: 'tầng 1, Mái Tán', w: 6, h: 4, da: 2, khu: 4, tu: 3, can: 4, moc: 5, mua: [13, 20], cach: 3, noi: [1, 1], mut: 1, day: 1, xa: 1, ram: 1, vo: 0 },
    2: { ten: 'tầng 2, Lưng Rừng', w: 7, h: 5, da: 5, khu: 5, tu: 4, can: 6, moc: 5, mua: [19, 29], cach: 4, noi: [2, 1], mut: 2, day: 2, xa: 2, ram: 2, vo: 1 },
    3: { ten: 'tầng 3, Lòng Rễ', w: 8, h: 5, da: 6, khu: 6, tu: 6, can: 8, moc: 5, mua: [25, 38], cach: 5, noi: [2, 2], mut: 3, day: 2, xa: 3, ram: 3, vo: 2, lon: true } };
  const DAT = { T: ['cat', 'hang'], V: ['ran', 'reu'], L: ['mo', 'xoay'] }, TH = ['T', 'V', 'L'], DS = [['T', 'RX'], ['T', 'HC'], ['V', 'MD'], ['V', 'HN'], ['L', 'ML']];
  const id = (x, y) => String.fromCharCode(65 + x) + (y + 1), xy = o => [o.charCodeAt(0) - 65, +o.slice(1) - 1];
  const ke4 = (o, co) => { const [x, y] = xy(o); return [[1, 0], [-1, 0], [0, 1], [0, -1]].map(([a, b]) => id(x + a, y + b)).filter(k => k in co); };
  const lay = (R, a) => a[Math.floor(R() * a.length)];

  // Chia lưới thành khu, mỗi khu liền nhau và cỡ gần bằng nhau. Khu đầu ở mép trái, khu cuối ở mép phải.
  function chia(R, y) {
    for (let lan = 0; lan < 300; lan++) {
      const co = {}; for (let a = 0; a < y.w; a++) for (let b = 0; b < y.h; b++) co[id(a, b)] = -1;
      for (let i = 0; i < y.da; i++) delete co[lay(R, Object.keys(co))];
      const o = Object.keys(co), goc = [lay(R, o.filter(k => xy(k)[0] === 0) || [])]; if (!goc[0]) continue;
      for (let i = 2; i < y.khu; i++) goc.push(lay(R, o.filter(k => !goc.includes(k)))); const c = lay(R, o.filter(k => xy(k)[0] === y.w - 1 && !goc.includes(k))); if (!c) continue; goc.push(c);
      goc.forEach((k, i) => co[k] = i); const cd = goc.map(() => 1);
      for (let con = true; con;) { con = false; for (const i of cd.map((n, i) => [n + R() - (i === y.khu - 1 ? y.rong || 0 : 0), i]).sort((a, b) => a[0] - b[0]).map(z => z[1])) { const m = Object.keys(co).filter(k => co[k] === -1 && ke4(k, co).some(z => co[z] === i)); if (m.length) { co[lay(R, m)] = i; cd[i]++; con = true; break; } } }
      if (Object.values(co).includes(-1) || Math.min(...cd) < 4 || Math.max(...cd) > 8 + (y.rong || 0)) continue;
      return { co, tu: goc[0], to: c };
    }
    return null;
  }
  function dung(R, y) {
    const k = chia(R, y); if (!k) return null; const o = Object.keys(k.co), b = { ...k, cua: {}, moi: {}, nuoc: {}, ram: [], quai: [], cat: [] };
    const vach = {}; for (const a of o) for (const c of ke4(a, k.co)) if (a < c && k.co[a] !== k.co[c]) { const z = [k.co[a], k.co[c]].sort().join(); (vach[z] = vach[z] || []).push(a + c); }
    b.vach = vach; for (const z in vach) for (const t of TH) if (R() < 0.62) datCua(R, b, z, t);
    // Một phần lối trong khu bị rễ chặn, để khu có hình dạng chứ không phải ô bàn cờ
    for (const a of o) for (const c of ke4(a, k.co)) if (a < c && k.co[a] === k.co[c] && R() < 0.22) { b.cat.push(a + c); if (!lien(b)) b.cat.pop(); }
    const trong = () => lay(R, o.filter(x => x !== b.tu && x !== b.to && !b.moi[x]));
    for (const t of TH) DAT[t].forEach((d, i) => { for (let n = 0; n < (y.noi[i] || 1); n++) b.moi[trong()] = [d, y.khu > 4 ? 1 + (R() < 0.5) : 2]; });
    for (const [n, x] of [['xa', y.xa], ['ram', y.ram]]) for (let i = 0; i < x; i++) { const q = trong(); if (q && !b.ram.some(r => r[0] === q)) b.ram.push([q, n]); }
    for (let i = 0; i < y.mut; i++) b.quai.push([trong(), 'mut', 2 + Math.floor(R() * 3), 2 + Math.floor(R() * 3)]); for (let i = 0; i < y.day; i++) b.quai.push([trong(), 'day']);
    b.vo = Object.keys(b.moi).filter(() => R() < 0.3).slice(0, y.vo); chay(R, b); return b;
  }
  const loi = (b, a) => ke4(a, b.co).filter(c => b.co[a] === b.co[c] && !b.cat.includes(a < c ? a + c : c + a));
  function lien(b) { const thay = new Set(), so = new Set(); for (const o in b.co) if (!thay.has(o)) { if (so.has(b.co[o])) return false; so.add(b.co[o]); const q = [o]; thay.add(o); while (q.length) for (const c of loi(b, q.pop())) if (!thay.has(c)) { thay.add(c); q.push(c); } } return true; }
  function datCua(R, b, z, t) { const c = b.vach[z].filter(e => !b.cua[e]); if (c.length) b.cua[lay(R, c)] = t; }
  // Nước trong một khu chảy dồn về một chỗ, nên nhìn là đoán được máu trôi đi đâu
  function chay(R, b, chi) { for (const i of new Set(Object.values(b.co))) { if (chi !== undefined && i !== chi) continue; const o = Object.keys(b.co).filter(k => b.co[k] === i), day = lay(R, o), f = { [day]: '' }, q = [day]; while (q.length) { const h = q.shift(); for (const c of loi(b, h)) if (!(c in f)) { f[c] = h; q.push(c); } } Object.assign(b.nuoc, f); } }

  function phieu(b, y, than, ten) {
    const xem = Object.keys(b.co).sort(), r = [`# ${ten || 'Rừng Tảo Trôi, ' + y.ten + ', ' + L.THAN[than].ten}`, `kiểu ${y.lon ? 'lớn' : 'tầng'} ${L.THAN[than].ten}`, 'cần ' + y.can, 'mọc ' + y.moc, 'tổ ' + b.to, `từ ${b.tu} ${y.tu}`];
    for (const o of xem) { const m = b.moi[o], x = b.ram.filter(z => z[0] === o).map(z => (z[1] === 'xa' ? 'xa' : 'rậm') + '4').join(' '), c = Object.keys(b.cua).filter(e => e.startsWith(o)).map(e => `${e.slice(o.length)}/${L.CUA[b.cua[e]]}`);
      r.push([o, m ? L.DAT[m[0]][0] : '.', m ? m[1] : '', x, m && b.vo.includes(o) ? 'vỏ3' : '', b.nuoc[o] ? '>' + b.nuoc[o] : '', ':', ...loi(b, o), ...c].filter(z => z !== '').join(' ')); }
    for (const q of b.quai) if (b.co[q[0]] !== undefined) r.push(q[1] === 'day' ? `quái ${q[0]} dây` : `quái ${q[0]} ${q[2]}/${q[3]}`); return r.join('\n');
  }
  // Có mấy cách giải: hai cách khác nhau khi dùng khác ít nhất một cửa. Lần lượt bịt từng cửa đã dùng rồi tính lại (cách Yen).
  const quaCua = (m, d) => { const r = []; let h = m.tu; for (const o of d) { if (o !== h && !m.o[h].loi.includes(o)) r.push(h < o ? h + o : o + h); h = o; } return r; };
  function cach(m, dang, du, nhieu = 12, toi = 60000) {
    const bo = r => [...new Set(quaCua(m, r.duong))].sort().join(), dau = T.tinh(m, dang, { toi }); if (!dau.em) return null; const co = new Map(), thay = new Set(['']), q = [[]]; co.set(bo(dau), dau); const het = dau.mua + du; let tinh = 0;
    const hang = [[[], dau]]; while (hang.length && tinh < 40 && co.size < nhieu) { const [cam, r] = hang.shift(); for (const c of new Set(quaCua(m, r.duong))) { const n = [...cam, c].sort(), k = n.join(); if (thay.has(k)) continue; thay.add(k); tinh++; const s = T.tinh(m, dang, { cam: n, toi, dai: het }); if (s.em && s.mua <= het) { const z = bo(s); if (!co.has(z)) co.set(z, s); hang.push([n, s]); } } }
    return [...co.values()].sort((a, b) => a.mua - b.mua);
  }
  // Điểm của một tầng, càng cao càng tốt. Dưới 0 là còn thiếu một điều bắt buộc.
  function cham(b, y, sau) {
    let diem = 0; const kq = {}, dung_ = new Set(), noi = {};
    for (const [t, d] of DS) { const m = noi[t] || (noi[t] = L.doc(phieu(b, y, t))); if (m.loi.length) return { diem: -1e6, loi: m.loi };
      const it = T.san(m, d); if (!it) { diem -= 100; continue; } if (it < y.mua[0] - 5) diem -= 6 * (y.mua[0] - 5 - it); kq[d] = { it }; }
    if (diem < -150) return { diem: diem - 400, kq };
    for (const [t, d] of DS) { if (!kq[d]) continue; const r = T.tinh(noi[t], d, { toi: 25000 }); if (!r.em) { diem -= 60; continue; } kq[d].em = r; if (r.mua < y.mua[0]) diem -= 5 * (y.mua[0] - r.mua); if (r.mua > y.mua[1]) diem -= 4 * (r.mua - y.mua[1]); }
    if (diem < -40) return { diem: diem - 200, kq };
    for (const [t, d] of DS) { const c = cach(noi[t], d, 7, 10, 25000) || []; kq[d].cach = c; diem += 3 * Math.min(0, c.length - y.cach) * 2 + Math.min(c.length, y.cach + 3); c.forEach(r => r.duong.forEach(o => dung_.add(o))); }
    // Mỗi thân một con đường: đường tốt nhất của hai thân càng ít ô chung càng tốt
    const bo = t => { const r = new Set(); for (const [z, d] of DS) if (z === t && kq[d].em) kq[d].em.duong.forEach(o => r.add(o)); return r; }; let chung = 0;
    for (const [p, q] of [['T', 'V'], ['T', 'L'], ['V', 'L']]) { const a = bo(p), c = bo(q), g = [...a].filter(o => c.has(o)).length / Math.min(a.size, c.size || 1); chung = Math.max(chung, g); diem -= 25 * Math.max(0, g - 0.45); }
    // Không ô nào thừa: ô nào cũng nằm trên ít nhất một cách giải của một thân nào đó
    const thua = Object.keys(b.co).filter(o => !dung_.has(o)); diem -= 2.5 * thua.length;
    // Quái phải nằm chỗ làm người ta đổi đường, không nằm cho có
    let nga = 0; for (const [t, d] of DS) { const m = noi[t], tr = T.tinh({ ...m, quai: [] }, d, { toi: 25000 }); if (tr.em && kq[d].em.mua > tr.mua) nga++; kq[d].khong = tr.mua; diem -= 4 * Math.max(0, y.mua[0] - tr.mua) + 6 * Math.max(0, 3 - quaCua(m, kq[d].em.duong).length);
      // Người gặp gì ăn nấy vẫn qua được, nhưng phải dài hơn hẳn người biết tính
      const c = kq[d].thuong = N.choi(m, d, 'thường', 40, S.ng(3), 110); if (c.xong < 0.65) diem -= 12 + 20 * (0.65 - c.xong); else diem -= 40 * Math.max(0, 1.35 - c.mua / tr.mua); } diem += 2.5 * nga;
    return { diem, kq, chung, thua, nga };
  }
  function doi(R, b0, y) {
    const b = JSON.parse(JSON.stringify(b0)), o = Object.keys(b.co), trong = () => lay(R, o.filter(x => x !== b.tu && x !== b.to && !b.moi[x])), k = Math.floor(R() * 9);
    if (k < 2) { const e = Object.keys(b.cua); if (R() < 0.4 && e.length > 6) delete b.cua[lay(R, e)]; else if (R() < 0.6 && e.length) { const x = lay(R, e), t = b.cua[x], z = Object.keys(b.vach).find(v => b.vach[v].includes(x)); delete b.cua[x]; datCua(R, b, z, t); } else datCua(R, b, lay(R, Object.keys(b.vach)), lay(R, TH)); }
    else if (k < 5) { const x = lay(R, Object.keys(b.moi)), z = R() < 0.35 ? lay(R, Object.keys(b.moi)) : trong(), q = b.moi[x]; if (b.moi[z]) b.moi[x] = b.moi[z]; else delete b.moi[x]; b.moi[z] = q; b.vo = b.vo.map(v => v === x && !b.moi[x] ? z : v); }
    else if (k === 5 && b.quai.length) { const q = lay(R, b.quai); if (R() < 0.5 || q[1] === 'day') q[0] = trong(); else { q[2] = 2 + Math.floor(R() * 3); q[3] = 2 + Math.floor(R() * 3); } }
    else if (k === 6 && b.ram.length) lay(R, b.ram)[0] = trong(); else if (k === 7) chay(R, b, b.co[lay(R, o)]);
    else { const a = lay(R, o), c = lay(R, ke4(a, b.co).filter(z => b.co[z] === b.co[a])); if (c) { const e = a < c ? a + c : c + a; if (b.cat.includes(e)) b.cat = b.cat.filter(z => z !== e); else { b.cat.push(e); if (!lien(b)) b.cat.pop(); } } chay(R, b, b.co[a]); }
    const cho = new Set(); b.quai = b.quai.map(q => { while (!q[0] || cho.has(q[0])) q[0] = lay(R, o.filter(x => x !== b.tu && x !== b.to)); cho.add(q[0]); return q; }); return b;
  }
  function tim(tang, hat, giay, bao = () => {}, dauVao) {
    const y = YEU[tang], R = S.ng(hat), het = Date.now() + giay * 1000; let nhat = null, so = 0;
    const bat = () => { let b = null, d = { diem: -1e9 }; for (let i = 0; i < 25 && Date.now() < het; i++) { const x = dung(R, y); if (!x) continue; const e = cham(x, y); so++; if (e.diem > d.diem) { b = x; d = e; } } return [b, d]; };
    let [b, d] = dauVao ? [dauVao, cham(dauVao, y)] : bat(), ket = 0; nhat = [b, d];
    while (Date.now() < het) { const x = doi(R, b, y), e = cham(x, y); so++; const nong = 3 * Math.max(0.05, (het - Date.now()) / giay / 1000); if (e.diem >= d.diem - nong * R()) { if (e.diem > d.diem) ket = 0; b = x; d = e; } else ket++; if (d.diem > nhat[1].diem) { nhat = [b, d]; bao(d.diem, so); } if (ket > 90) { [b, d] = nhat[1].diem < -20 ? bat() : nhat; ket = 0; } }
    return { b: nhat[0], d: nhat[1], so, y };
  }
  // Bước cuối, cho thân nào còn ít cách giải: thử giao cho nó thêm một hoặc hai chỗ trên vách, chấm lại từng bản
  function va(b0, tang, than, giay) {
    const y = YEU[tang], het = Date.now() + giay * 1000, cho = Object.values(b0.vach).flat().filter(e => b0.cua[e] !== than), bo = [...cho.map(e => [e]), ...cho.flatMap((e, i) => cho.slice(i + 1).map(g => [e, g]))];
    let nhat = [b0, cham(b0, y)], so = 0; for (const es of bo) { if (Date.now() > het) break; const b = JSON.parse(JSON.stringify(b0)); es.forEach(e => b.cua[e] = than); const d = cham(b, y); so++; if (d.diem > nhat[1].diem) nhat = [b, d]; }
    return { b: nhat[0], d: nhat[1], so, y };
  }
  return { YEU, DS, dung, chay, doi, phieu, cach, cham, tim, va, quaCua };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat, typeof module !== 'undefined' ? require('./toan.js') : Toan, typeof module !== 'undefined' ? require('./sinh.js') : Sinh, typeof module !== 'undefined' ? require('./nguoi.js') : Nguoi);
if (typeof module !== 'undefined') {
  module.exports = Tang;
  if (typeof require !== 'undefined' && require.main === module) {
    const [t, h, g, f] = process.argv.slice(2), fs = require('fs'), cu = f && fs.existsSync(f) ? JSON.parse(fs.readFileSync(f)).b : undefined;
    const r = cu && 'TVL'.includes(h) ? Tang.va(cu, +t, h, +g || 60) : Tang.tim(+t, +h || 1, +g || 60, () => {}, cu);
    if (f) fs.writeFileSync(f, JSON.stringify({ b: r.b, diem: r.d.diem }));
    console.log(`tầng ${t} hạt ${h}: điểm ${r.d.diem.toFixed(1)}, thử ${r.so} bản, chung ${(r.d.chung * 100 || 0).toFixed(0)}%, ô thừa ${r.d.thua && r.d.thua.length}, quái đổi đường ${r.d.nga} | ` + Object.entries(r.d.kq || {}).map(([k, v]) => `${k} ${v.it}/${v.khong}/${v.em ? v.em.mua : '-'} x${v.cach ? v.cach.length : 0} thường ${v.thuong ? (v.thuong.xong * 100).toFixed(0) + '%/' + v.thuong.mua.toFixed(0) : ''}`).join(', '));
  }
}
