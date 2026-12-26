// Người chơi máy cho cả đàn: đội trinh sát tự mò, đàn đi theo đường êm, và người bấm bừa để dò lỗi luật.
var DanNguoi = (function (L, D) {
  // Bước tiếp theo của đội trinh sát: tới ô chưa mở gần nhất, chỉ dùng thứ đội đã thấy. Trả về ô, hoặc chỗ đang đứng nếu phải đợi.
  function moTiep(m, s, dich) {
    const i = s.doan.findIndex(x => x.sat), x = s.doan[i], co = t => x.sat.some(d => D.thanDang(d) === t), f = { [x.at]: '' }, q = [x.at], xong = o => dich ? o === dich : !s.ro[o];
    const ke = o => [...m.o[o].loi, ...Object.keys(m.o[o].cua).filter(k => co(m.o[o].cua[k]))].filter(k => !L.khoa(m, k)); let het = '';
    while (q.length && !het) { const u = q.shift(); for (const k of ke(u)) if (!(k in f)) { f[k] = u; if (xong(k)) { het = k; break; } if (dich || s.ro[k]) q.push(k); } }
    if (!het) return x.at; const d = [het]; while (f[d[0]] !== x.at) d.unshift(f[d[0]]);
    if (d.length > 1 && !m.o[x.at].cua[d[0]] && D.can(m, s, i, d[1]) === '') return d[1]; return D.can(m, s, i, d[0]) === '' ? d[0] : x.at;
  }
  // Nghe vọng: ngách chưa mở gần nhất mà đội tới được. Đội thiếu thân thì nói thiếu thân nào.
  function vong(m, s) {
    const x = s.doan.find(z => z.sat); if (!x) return null; const co = t => x.sat.some(d => D.thanDang(d) === t), f = new Set([x.at]), q = [x.at], thieu = new Set();
    while (q.length) { const u = q.shift(); for (const k of [...m.o[u].loi, ...Object.keys(m.o[u].cua)]) { if (f.has(k) || L.khoa(m, k)) continue; const t = m.o[u].loi.includes(k) ? '' : m.o[u].cua[k]; if (t && !co(t)) { if (!s.ro[k]) thieu.add(t); continue; } f.add(k); if (!s.ro[k]) return { o: k }; q.push(k); } }
    return { o: '', thieu: [...thieu] };
  }
  const lenhSat = (m, s, o) => s.doan.map(x => x.sat && o !== x.at ? { k: 'di', o } : { k: 'yen' });
  // Mở hết map. Trả về số mùa, mất mấy con, chỗ mở xong. Chết cả đội thì cử lại, nhiều nhất ba lần.
  function trinhSat(m, s, doi) {
    let mat = 0, lan = 0; const cu = D.cu(m, s, doi); if (cu) return { loi: cu };
    while (s.pha === 'sat' && s.mua < 200) { const r = D.di(m, s, lenhSat(m, s, moTiep(m, s))); mat += r.filter(z => z[0] === 'can').reduce((a, z) => a + z[2], 0); if (s.pha === 'chon') { if (++lan > 2 || D.cu(m, s, doi)) return { loi: 'chết hết đội', mua: s.mua, mat }; } }
    return s.pha === 'vo' ? { mua: s.mua, mat, o: s.doan.find(x => x.sat).at, con: s.doan.find(x => x.sat).sat.length } : { loi: 'kẹt', mua: s.mua, mat };
  }
  // Bấm bừa một mùa, đủ mọi thứ người chơi làm được
  function bua(m, s, R) {
    const lay = a => a[Math.floor(R() * a.length)], TH = Object.keys(L.CHISO);
    if (s.pha === 'chon') { const co = Object.keys(s.nhom).filter(d => s.nhom[d].con > 1); if (!co.length) return 'hetnguoi'; D.cu(m, s, Array.from({ length: 1 + Math.floor(R() * 4) }, () => lay(co))); return ''; }
    if (s.pha === 'vo') { D.vo(m, s, Math.floor(R() * s.doan.find(x => x.sat).sat.length)); return ''; }
    if (s.pha === 'di') { if (R() < .06) D.nhap(s); if (R() < .05) { const i = Math.floor(R() * s.doan.length), x = s.doan[i]; if (!x.sat && x.ds.length > 1) D.tach(s, i, [lay(x.ds)]) } if (R() < .15) { const d = lay(TH); if (s.nho.includes(d)) D.nuoi(s, 0, d, lay(['tron', 'than', 'gen'])); } }
    const lenh = s.doan.map((x, i) => { if (R() < .15 && x.ds.length) { const d = lay(x.ds); return { k: 'chieu', d, o: lay(m.thu) }; } const o = m.thu.filter(k => k !== x.at && D.can(m, s, i, k) === ''); return R() < .2 || !o.length ? { k: 'yen' } : { k: 'di', o: lay(o) }; });
    return D.di(m, s, lenh);
  }
  return { moTiep, vong, lenhSat, trinhSat, bua };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat, typeof module !== 'undefined' ? require('./dan.js') : Dan);
if (typeof module !== 'undefined') module.exports = DanNguoi;
