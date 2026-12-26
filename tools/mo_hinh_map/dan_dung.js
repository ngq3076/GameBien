// Dựng một tầng cho CẢ ĐÀN: node dan_dung.js <tầng 1|2|3> <hạt> <giây> <file.json>. File có sẵn thì tìm tiếp từ đó. In phiếu: thêm chữ "phiếu" ở cuối.
// Cách chia khu, cửa, mồi mượn của tang.js. Khác ở chỗ chấm: cả ba nhóm phải cùng qua, thân nào cũng tới được mọi ô, có chỗ nấp cạnh trùm.
var DanDung = (function (L, T, G, S, DT) {
  const YEU = {
    1: { ten: 'tầng 1, Mái Tán', w: 7, h: 5, da: 9, khu: 4, tu: 4, can: 5, moc: 5, mua: [29, 36], noi: [1, 1], mut: 2, day: 1, xa: 1, ram: 1, vo: 0, mui: [45, 65, 85], T0: 14 },
    2: { ten: 'tầng 2, Lưng Rừng', w: 8, h: 5, da: 6, khu: 5, tu: 5, can: 6, moc: 5, mua: [38, 46], noi: [2, 1], mut: 2, day: 2, xa: 2, ram: 2, vo: 1, mui: [60, 90, 120], T0: 18 },
    3: { ten: 'tầng 3, Lòng Rễ', w: 9, h: 6, da: 13, khu: 6, tu: 6, can: 8, moc: 5, mua: [47, 56], noi: [2, 1], mut: 3, day: 2, xa: 3, ram: 3, vo: 2, mui: [80, 120, 160], T0: 24, rong: 2, trum: 'cả hai' } };
  const TT = ['V', 'L', 'T'], DS = [['V', 'MD'], ['V', 'HN'], ['L', 'ML'], ['T', 'RX'], ['T', 'HC']], lay = (R, a) => a[Math.floor(R() * a.length)];
  const xy = o => [o.charCodeAt(0), +o.slice(1)], canh = (a, b) => { const [p, q] = xy(a), [r, s] = xy(b); return Math.abs(p - r) + Math.abs(q - s) === 1; };
  // Mỗi thân một bộ cửa đủ nối mọi khu, nên chỉ còn một thân cũng không kẹt
  function noi(R, b, y) {
    for (let lan = 0; lan < 60; lan++) {
      b.cua = {}; let ok = true;
      for (const t of [...TT].sort(() => R() - .5)) { const co = new Set([0]); while (co.size < y.khu) { const ds = []; for (const z in b.vach) { const [a, c] = z.split(',').map(Number); if (co.has(a) !== co.has(c)) for (const e of b.vach[z]) if (!b.cua[e] && !(b.trum && e.includes(b.trum))) ds.push([e, co.has(a) ? c : a]); } if (!ds.length) { ok = false; break; } const [e, k] = lay(R, ds); b.cua[e] = t; co.add(k); } if (!ok) break; }
      if (ok) return b;
    } return null;
  }
  const cam = (b, y) => new Set([b.tu, b.to, b.tru, ...(y.trum ? Object.keys(b.co).filter(o => b.co[o] === y.khu - 1) : [])]); // chỗ không được để mồi, quãng xa, quái
  function dung(R, y) {
    const b = G.dung(R, y); if (!b) return null;
    if (y.trum) {
      const cuoi = y.khu - 1, o = Object.keys(b.co), vuc = o.filter(k => b.co[k] === cuoi), so = i => o.filter(k => b.co[k] === i).length; for (let i = 0; i < cuoi; i++) if (so(i) >= vuc.length) return null;
      b.trum = vuc.sort((p, q) => xy(q)[0] - xy(p)[0])[0]; const ke = vuc.filter(k => canh(k, b.trum)); b.cat = b.cat.filter(e => b.co[e.slice(0, 2)] !== cuoi);
      const thay = new Set([ke[0]]), q = [ke[0]]; while (q.length) { const u = q.pop(); for (const k of vuc) if (k !== b.trum && !thay.has(k) && canh(k, u)) { thay.add(k); q.push(k); } } if (thay.size !== vuc.length - 1) return null;
      b.to = lay(R, ke); const tru = o.filter(k => b.co[k] !== cuoi && k !== b.tu && vuc.some(v => canh(v, k))); if (!tru.length) return null; b.tru = y.trum === 'hốc' ? '' : lay(R, tru); if (y.trum === 'trú') b.to = b.tru;
      G.chay(R, b);
    }
    const c = cam(b, y), con = () => lay(R, Object.keys(b.co).filter(k => !c.has(k) && !b.moi[k]));
    for (const k of Object.keys(b.moi)) if (c.has(k)) { const z = con(); b.moi[z] = b.moi[k]; delete b.moi[k]; } for (const k in b.moi) b.moi[k][1] = 2; b.vo = b.vo.filter(k => b.moi[k]); while (b.vo.length < y.vo) { const z = lay(R, Object.keys(b.moi)); if (!b.vo.includes(z)) b.vo.push(z); }
    for (const r of b.ram) if (c.has(r[0])) r[0] = con(); for (const q of b.quai) if (c.has(q[0])) q[0] = con();
    return noi(R, b, y);
  }
  const hop = (b, y) => { const c = cam(b, y); return ![...Object.keys(b.moi), ...b.ram.map(r => r[0]), ...b.quai.map(q => q[0])].some(o => c.has(o)) && !(b.trum && Object.keys(b.cua).some(e => e.includes(b.trum))); };
  function doi(R, b, y) { for (let i = 0; i < 30; i++) { let x = G.doi(R, b, y); if (R() < .4) x = G.doi(R, x, y); if (R() < .1) lay(R, Object.values(x.moi))[1] = 1 + Math.floor(R() * 3); if (hop(x, y)) return x; } return b; }
  function phieu(b, y) {
    let p = G.phieu(b, y, 'V').split('\n').filter(l => !l.startsWith('kiểu')); p[0] = '# Rừng Tảo Trôi, ' + y.ten; const them = ['kiểu đàn', 'mùi ' + y.mui.join(' ')];
    if (b.trum) { them.push('trùm ' + b.trum); if (y.trum !== 'trú') them.push(`nấp ${b.to} hốc`); if (b.tru) them.push(`nấp ${b.tru} trú`); p = p.map(l => l.startsWith(b.trum + ' ') ? l.replace(' .', ' khóa') : l); }
    p.splice(1, 0, ...them); return L.viet(L.doc(p.join('\n')));
  }
  function toi(m, t, tu, xa = 99) { const f = { [tu]: 0 }, q = [tu]; while (q.length) { const u = q.shift(); if (f[u] >= xa) continue; for (const k of [...m.o[u].loi, ...Object.keys(m.o[u].cua).filter(k => !t || m.o[u].cua[k] === t)]) if (!(k in f) && !L.khoa(m, k)) { f[k] = f[u] + 1; q.push(k); } } return f; }
  // Hai cách qua tầng khác nhau khi dùng khác ít nhất một cửa. Bịt từng cửa đã dùng rồi tính lại.
  function cach(m, ds, r, T0, du = 10, nhieu = 6) {
    const cua = r => { const c = new Set(); let h = m.tu; for (const o of r.viec) { if (o !== h && !m.o[h].loi.includes(o)) c.add(h < o ? h + o : o + h); h = o; } return [...c].sort(); };
    const co = new Map([[cua(r).join(), r]]), hang = [[[], r]], thay = new Set(); let tinh = 0;
    while (hang.length && co.size < nhieu && tinh < 14) { const [c, x] = hang.shift(); for (const e of cua(x)) { const n = [...c, e].sort(), k = n.join(); if (thay.has(k) || tinh >= 14) continue; thay.add(k); tinh++; const z = DT.tinh(m, ds, { T0, cam: n, toi: 15000, dai: r.mua + du }); if (z.em) { co.set(cua(z).join(), z); hang.push([n, z]); } } } return [...co.values()].sort((a, b) => a.mua - b.mua);
  }
  function cham(b, y, sau) {
    const m = L.doc(phieu(b, y)); if (m.loi.length) return { diem: -1e6, loi: m.loi }; let d = 0; const o = m.thu.filter(k => !L.khoa(m, k)), kq = {};
    for (const t of TT) d -= 4 * (o.length - Object.keys(toi(m, t, m.tu)).length); d -= 0.5 * Math.max(0, Object.keys(b.cua).length - (y.khu - 1) * 3 - 3);
    for (const n of Object.keys(m.nap)) if (!Object.keys(toi(m, '', n, 3)).some(k => m.o[k].moi)) d -= 6;
    for (const t of TT) { const c = L.THAN[t].dat.map(z => o.reduce((a, k) => a + (m.o[k].dat === z ? m.o[k].moi : 0), 0)); d -= 4 * Math.max(0, Math.ceil(Math.max(...L.THAN[t].dang.map(x => (y.can - y.tu) * 2 * L.may(L.CHISO[x].sinh, 3))) / 2) - c[0] - c[1]); }
    if (d < -20) return { diem: d - 400, kq };
    const it = DT.tinh(m, DT.TEAM[0], { chiIt: true }).it; if (!it) return { diem: d - 300, kq }; kq.it = it; d -= 3 * Math.max(0, y.mua[0] - 6 - it) + 3 * Math.max(0, it - y.mua[1]); if (d < -12) return { diem: d - 200, kq };
    kq.em = {}; for (const ds of DT.TEAM) { const r = DT.tinh(m, ds, { T0: y.T0, toi: 15000 }); if (!r.em) { d -= 25; if (d < -40) return { diem: d - 100, kq }; continue; } kq.em[ds] = r.mua; d -= Math.max(0, y.mua[0] - r.mua) + 2 * Math.max(0, r.mua - y.mua[1]); }
    if (d < -12) return { diem: d - 50, kq };
    const muon = y.mui[2] + 5; for (const T0 of [0, y.T0 + 7, muon, muon + 11]) for (const ds of [DT.TEAM[0], DT.TEAM[3]]) if (!DT.tinh(m, ds, { T0, toi: 15000 }).em) d -= 5;
    const lon = { ...m, quai: [] }; for (const ds of [DT.TEAM[0], DT.TEAM[3]]) { const r0 = DT.tinh(lon, ds, { T0: y.T0, toi: 15000 }), r = DT.tinh(m, ds, { T0: y.T0, toi: 15000 }); if (r.em) { d += Math.min(3, r.mua - r0.mua); const c = cach(m, ds, r, y.T0); kq.cach = Math.min(kq.cach || 99, c.length); d += Math.min(4, c.length) - 3; } }
    if (d > -8) { kq.mot = {}; for (const [t, x] of DS) { const n = L.doc(L.viet({ ...m, kieu: 'tang', than: t, trum: '', nap: {}, mui: [] })); for (const q of n.quai) if (q.loai !== 'day') q.thuc += 3; const r = T.tinh(n, x, { toi: 20000, dai: 90 }); kq.mot[x] = r.em ? r.mua : 0; if (!r.em) d -= 5; } }
    return { diem: d, kq };
  }
  function tim(tang, hat, giay, cu) {
    const y = YEU[tang], R = S.ng(hat), het = Date.now() + giay * 1000; let so = 0, b = null, d = null;
    const bat = () => { b = null; d = { diem: -1e9 }; for (let i = 0; i < 300 || !b; i++) { const x = dung(R, y); if (!x) continue; const e = cham(x, y); so++; if (e.diem > d.diem) { b = x; d = e; } if (Date.now() > het && b) break; } };
    if (cu) { b = cu; d = cham(b, y); } else bat(); let nh = [b, d], ket = 0;
    while (Date.now() < het) { const x = doi(R, b, y), e = cham(x, y); so++; const nong = 3 * Math.max(.05, (het - Date.now()) / giay / 1000); if (e.diem >= d.diem - nong * R()) { if (e.diem > d.diem) ket = 0; b = x; d = e; } else ket++; if (d.diem > nh[1].diem) nh = [b, d]; if (ket > 200) { if (nh[1].diem < -20) bat(); else [b, d] = nh; ket = 0; } }
    return { b: nh[0], d: nh[1], so, y };
  }
  return { YEU, DS, dung, doi, phieu, cham, cach, toi, tim };
})(...['luat', 'toan', 'tang', 'sinh', 'dan_toan'].map(f => require(`./${f}.js`)));
module.exports = DanDung;
if (require.main === module) {
  const [t, h, g, f, in_] = process.argv.slice(2), fs = require('fs'), cu = f && fs.existsSync(f) ? JSON.parse(fs.readFileSync(f)).b : null;
  if (in_) console.log(DanDung.phieu(cu, DanDung.YEU[t]));
  else { const r = DanDung.tim(+t, +h || 1, +g || 60, cu); if (f) fs.writeFileSync(f, JSON.stringify({ b: r.b, diem: r.d.diem, kq: r.d.kq })); console.log(`tầng ${t} hạt ${h}: điểm ${r.d.diem.toFixed(1)}, thử ${r.so}, ${Object.keys(r.b.co).length} ô`, JSON.stringify(r.d.kq)); }
}
