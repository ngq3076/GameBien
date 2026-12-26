// Đường êm cho cả đàn: đi chung một khối, không con quái nào ngửi thấy. Có đường là chắc chắn đi được (cùng ý với toan.js).
// Tính trên ba nhóm ba thân, đủ con như cửa đòi. Đi lại bằng luật thật trong dan.js để xác nhận.
var DanToan = (function (L, D) {
  const TT = ['V', 'L', 'T'], P3 = [1, 3, 9], GIAM = Array.from({ length: 27 }, (_, c) => P3.reduce((a, p) => a + Math.max(0, Math.floor(c / p) % 3 - 1) * p, 0));
  const TEAM = [['MD', 'ML', 'RX'], ['HN', 'ML', 'RX'], ['MD', 'ML', 'HC'], ['HN', 'ML', 'HC']];
  // Nhịp thức ngủ của từng con quái khi không ngửi thấy gì, kể từ mùa thứ T0 của tầng, có tính Mùi nước
  function lich(m, T0, dai, that) { const s = that ? D.chep(that) : D.dau(m, { nhom: { MD: 5 }, ro: true }), r = []; if (that) T0 = 0; /* that: thế đang chơi, để biết nhịp quái thật lúc này */ const ghi = () => r.push(s.quai.map(q => q.loai !== 'day' && L.doi(q))); for (let t = 0; t <= T0 + dai; t++) { if (t >= T0) ghi(); D.di(m, s, []); } return r; }
  // ds là các dạng trong đàn, đủ ba thân, mỗi thân một hoặc hai dạng. y: T0 mùa bắt đầu, con mỗi nhóm (một số, hoặc theo từng dạng), cua số mùa qua cửa, noi có bắt ăn đủ sáu nơi không, cam cửa cấm
  function tinh(m, ds, y = {}) {
    const T0 = y.T0 || 0, DAI = y.dai || 110, con0 = y.con || m.con, can = y.can || m.can, lonDan = y.cua !== 1, cam = new Set(y.cam || []), tuO = y.tu || m.tu, toO = y.to || m.to;
    const v = m.thu.filter(o => !L.khoa(m, o)), n = v.length, ix = Object.fromEntries(v.map((o, i) => [o, i])), c = ds.map(d => L.CHISO[d]), toc = Math.min(...c.map(z => z.toc)), ly = Math.max(...c.map(z => z.ly)), cong = Math.max(...c.map(z => z.cong));
    const g = v.map(o => Math.max(m.o[o].xa ? L.may(toc, m.o[o].xa) : 1, m.o[o].ram ? L.may(ly, m.o[o].ram) : 1)), loi = v.map(o => m.o[o].loi.filter(k => !L.khoa(m, k)).map(k => ix[k]));
    const cua = v.map(o => Object.keys(m.o[o].cua).filter(k => !cam.has(o + k) && !cam.has(k + o) && !m.o[o].loi.includes(k)).map(k => [ix[k], TT.indexOf(m.o[o].cua[k])]));
    const SEC = TT.flatMap(t => L.THAN[t].dat), loai = v.map(o => m.o[o].moi ? SEC.indexOf(m.o[o].dat) : -1), moi = v.map(o => m.o[o].moi), vo = v.map(o => m.o[o].vo ? L.may(cong, m.o[o].vo) : 1);
    const HET = 63, so = TT.map(t => ds.filter(d => D.thanDang(d) === t).length), r0 = TT.map(t => ds.filter(d => D.thanDang(d) === t).reduce((a, d) => a + Math.max(0, can - (con0[d] || con0)) * D.bua(d) - (y.an && y.an[d] || 0), 0)), S = (i, c, s) => (i * 27 + c) * 64 + s, tong = n * 27 * 64;
    // Còn ít nhất mấy mùa nữa nếu không có quái: đi ngược từ đích
    const A = [], B = [], G = []; for (let i = 0; i < n; i++) for (let c = 0; c < 27; c++) { const c1 = GIAM[c], c2 = GIAM[c1]; for (let s = 0; s < 64; s++) { const x = S(i, c, s), them = (j, cc, gia) => { let k = cc; for (let q = 1; q < g[j]; q++) k = GIAM[k]; A.push(x); B.push(S(j, k, loai[j] >= 0 ? s | 1 << loai[j] : s)); G.push(gia + g[j] - 1); }; if (c) { A.push(x); B.push(S(i, c1, s)); G.push(1); } for (const j of loi[i]) them(j, c1, 1); for (const [j, b] of cua[i]) if (Math.floor(c / P3[b]) % 3 === 0) lonDan ? them(j, c2 + P3[b], 2) : them(j, c1 + 2 * P3[b], 1); } }
    const dau = new Int32Array(tong + 1); for (const b of B) dau[b + 1]++; for (let i = 0; i < tong; i++) dau[i + 1] += dau[i]; const cho = dau.slice(), ng = new Int32Array(A.length); for (let i = 0; i < A.length; i++) ng[cho[B[i]]++] = i;
    const f = new Int16Array(tong).fill(-1), xo = [[]]; for (let c = 0; c < 27; c++) xo[0].push(S(ix[toO], c, HET)); for (let t = 0; t < xo.length; t++) for (const x of xo[t] || []) { if (f[x] >= 0) continue; f[x] = t; for (let k = dau[x]; k < dau[x + 1]; k++) { const e = ng[k]; if (f[A[e]] < 0) (xo[t + G[e]] = xo[t + G[e]] || []).push(A[e]); } }
    const it = f[S(ix[tuO], 0, 0)]; if (it < 0) return { em: false, it: 0 };
    if (y.chiIt) return { it };
    // Quái
    const thuc = lich(m, T0, DAI + 10, y.that), quai = m.quai.map((q, i) => ({ ...q, i })).filter(q => q.loai !== 'day'), day = m.quai.filter(q => q.loai === 'day').map(q => q.o), nam = v.map(o => !L.yen(m, o) && day.some(d => d === o || m.o[d].loi.includes(o)));
    const xuoi = v.map(o => m.o[o].nuoc && !L.khoa(m, m.o[o].nuoc) ? ix[m.o[o].nuoc] : -1), vet = v.map(o => { const r = [o]; let x = o; for (let i = 1; i < L.SO.tran; i++) { x = m.o[x].nuoc; if (!x) break; r.push(x); } return r; });
    const nghe = v.map((_, i) => vet[i].map(x => L.yen(m, x) || L.khoa(m, x) ? [] : quai.filter(q => L.xa(m, q.o, x) <= L.SO.tam).map(q => q.i))), em = (i, t, dam) => nghe[i].every((ds, b) => b >= dam || ds.every(q => !thuc[t - 1 + b][q])), giuong = v.map((_, i) => quai.filter(q => ix[q.o] === i).map(q => q.i)), vao = (i, t) => !giuong[i].some(q => thuc[t - 1][q] || thuc[t][q]);
    const o = v.map((_, i) => i).filter(i => moi[i] > 0), nhan = Object.fromEntries(o.map((i, z) => [i, 4 ** z])), thay = new Set(), hang = []; let xet = 0;
    const them = x => { const j = x.gi, h = j < 0 ? f[S(x.i, x.c, x.l)] : g[j] + f[S(j, GIAM[x.c], loai[j] >= 0 ? x.l | 1 << loai[j] : x.l)]; if (h < 0) return; // đang giữ cửa thì tính từ bên kia cửa
      const no = Math.max(0, x.r.reduce((a, b) => a + Math.ceil(b / 2), 0) - (6 - pop(x.l))); const k = x.t + h + (j < 0 ? Math.max(0, g[x.i] - x.w) : 0) + no; if (k > DAI) return; (hang[k] = hang[k] || []).push(x); }, pop = x => { let r = 0; while (x) { r += x & 1; x >>= 1; } return r; };
    them({ i: ix[tuO], w: 9, go: 0, c: 0, l: 0, e: 0, r: r0, a: 0, b: 0, t: 0, gi: -1, p: null });
    for (let k = 0; k <= DAI; k++) while (hang[k] && hang[k].length) {
      const x = hang[k].pop(), ma = [x.t, x.i, Math.min(x.w, 5), x.go, x.c, x.e, x.r, x.a, x.b, x.gi].join(); if (thay.has(ma)) continue; thay.add(ma);
      if (x.i === ix[toO] && x.l === HET && x.r.every(z => z <= 0)) { const d = []; for (let z = x; z.p; z = z.p) d.push(z.viec); return { em: true, mua: x.t, it, viec: d.reverse(), xet }; }
      if (++xet > (y.toi || 60000)) return { em: false, chua: true, it, xet };
      const t = x.t + 1, c1 = GIAM[x.c], roi = x.w >= g[x.i];
      const sang = (j, dung, c, gi, viec) => {
        if (dung && nam[j]) return; if (!vao(j, t)) return; if (!dung && nam[j] && g[j] > 1) return; let { a, l, r, e } = x, go = dung ? x.go : 0, b = xuoi[x.i] === j && x.b > 1 ? x.b - 1 : 0;
        if (moi[j] > 0) { const da = Math.floor(a / nhan[j]) % 4; if (da < moi[j]) { if (++go >= vo[j]) { b = Math.min(L.SO.tran, b + L.SO.mau); if (!em(j, t, b)) return; a += nhan[j]; go = 0; const h = Math.floor(loai[j] / 2), n3 = 3 ** loai[j]; if (Math.floor(e / n3) % 3 < so[h]) e += n3; if (Math.floor(e / n3) % 3 >= so[h]) l |= 1 << loai[j]; /* hai dạng cùng thân thì nơi đó phải ăn hai bữa */ r = r.slice(); r[h] = Math.max(0, r[h] - 2); } } else { go = 0; b = Math.min(L.SO.tran, b + L.SO.mau); if (!em(j, t, b)) return; } } // ăn hết rồi thì có thể mồi vừa mọc lại, nên cứ tính như có máu
        them({ i: j, w: dung ? Math.min(9, x.w + 1) : 1, go, c, l, e, r, a, b, t, gi, p: x, viec });
      };
      if (x.gi >= 0) { sang(x.gi, false, c1, -1, v[x.gi]); continue; }
      sang(x.i, true, c1, -1, v[x.i]); if (!roi) continue; for (const j of loi[x.i]) sang(j, false, c1, -1, v[j]);
      for (const [j, b] of cua[x.i]) if (Math.floor(x.c / P3[b]) % 3 === 0 && !giuong[j].some(q => thuc[x.t][q])) lonDan ? sang(x.i, true, c1 + 2 * P3[b], j, v[j]) : sang(j, false, c1 + 2 * P3[b], -1, v[j]);
    }
    return { em: false, it, xet };
  }
  // Đi lại bằng luật thật. Trả về rỗng nếu đúng như tính: không mất con nào, cuối cùng đủ để xuống tầng
  function thu(m, ds, r, y = {}) {
    const s = D.dau(m, { nhom: Object.fromEntries(ds.map(d => [d, y.con && y.con[d] || y.con || m.con])), ro: true, tu: y.tu }); for (let i = 0; i < (y.T0 || 0); i++) D.di(m, s, []);
    for (const o of r.viec) { const x = s.doan[0]; if (o !== x.at && D.can(m, s, 0, o)) return `mùa ${s.mua + 1} không sang được ${o}: ${D.can(m, s, 0, o)}`; const e = D.di(m, s, [{ k: o === x.at ? 'yen' : 'di', o }]); if (e.some(z => z[0] === 'can')) return `mùa ${s.mua} bị cắn ở ${s.doan[0].at}`; }
    return D.thieu(m, s).join(', ');
  }
  return { TEAM, tinh, thu, lich };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat, typeof module !== 'undefined' ? require('./dan.js') : Dan);
if (typeof module !== 'undefined') module.exports = DanToan;
