// Tính một map có đi được không, bằng toán, không phải chơi thử. Dùng cho kiểu dời và lớn, tức từ map thứ hai.
//
// Ý chính là ĐƯỜNG ÊM: đường mà máu của mình không bao giờ lọt vào tầm ngửi của một con quái đang thức.
// Không ngửi thấy gì thì quái chỉ thức và ngủ theo đúng nhịp của nó, nên biết trước từng mùa nó ở đâu. Map có quái
// đuổi theo mùi biến thành bài tìm đường tránh vật cản có lịch sẵn, giải được trọn vẹn (đồ thị trải theo thời gian,
// khoảng an toàn). Có đường êm là chắc chắn đi được, không cần thử.
var Toan = (function (L) {

  // ---- Tầng 1: hình dạng của map, chưa cần biết ai đi ----
  // Lối đi được của thân đang tính: lối thường, cộng cửa riêng của thân đó
  const cuaCua = (m, v) => Object.keys(m.o[v].cua).filter(k => m.o[v].cua[k] === m.than && !m.o[v].loi.includes(k) && !L.khoa(m, k));
  const ke = (m, v) => [...m.o[v].loi.filter(k => !L.khoa(m, k)), ...cuaCua(m, v)];
  // Mỗi khu là một mảnh map liền nhau bằng lối thường. Muốn sang khu khác thì phải qua cửa.
  function khu(m) { const r = {}; let so = 0; for (const o of m.thu) if (!(o in r) && !L.khoa(m, o)) { const q = [o]; r[o] = so; while (q.length) for (const k of m.o[q.pop()].loi) if (!(k in r) && !L.khoa(m, k)) { r[k] = so; q.push(k); } so++; } return { cua: r, so }; }
  // Số đường không chung ô nào giữa hai ô (Menger): bằng số ô ít nhất phải chặn. Tìm bằng luồng cực đại, tách mỗi ô làm hai.
  function roi(m, a, b, bo = '') {
    const qua = {}, cua = (x, y) => (qua[x + '>' + y] || 0); let so = 0; const mo = v => v !== bo && !L.khoa(m, v);
    const suc = (x, y) => { const [u, i] = x, [v, j] = y; if (u === v) return i === 0 && j === 1 ? (u === a || u === b ? 99 : 1) : 0; return i === 1 && j === 0 ? 1 : 0; };
    const nut = v => [[v, 0], [v, 1]];
    for (;;) {
      const tu = { [a + 1]: null }, q = [[a, 1]]; let den = false;
      while (q.length && !den) { const x = q.shift(); for (const y of [...nut(x[0]), ...ke(m, x[0]).filter(mo).flatMap(nut)]) { const kx = x.join(''), ky = y.join(''); if (ky in tu || suc(x, y) - cua(kx, ky) <= 0) continue; tu[ky] = [x, y]; if (y[0] === b) { den = true; q.length = 0; q.push(y); break; } q.push(y); } }
      if (!den) return so; so++;
      let k = Object.keys(tu).find(z => z.startsWith(b) && tu[z]); while (tu[k]) { const [x] = tu[k], kx = x.join(''); qua[kx + '>' + k] = cua(kx, k) + 1; qua[k + '>' + kx] = cua(k, kx) - 1; k = kx; }
      if (so > 8) return so;
    }
  }
  function hinh(m) {
    const v = m.thu.filter(o => !L.khoa(m, o)); let e = 0; for (const o of v) e += ke(m, o).length; e /= 2;
    const khoi = bo => { const con = v.filter(o => o !== bo); if (!con.length) return 0; const thay = new Set(); let so = 0; for (const o of con) if (!thay.has(o)) { so++; const q = [o]; thay.add(o); while (q.length) for (const k of ke(m, q.pop())) if (k !== bo && !thay.has(k)) { thay.add(k); q.push(k); } } return so; };
    const lien = khoi(''), le = v.filter(o => ke(m, o).length % 2).length;
    const that = v.filter(o => khoi(o) > lien);                    // bịt ô này là map đứt đôi
    const cut = v.filter(o => ke(m, o).length === 1);
    return { o: v.length, loi: e, khoi: lien, vong: e - v.length + lien, re: v.filter(o => ke(m, o).length > 2).length, that, cut,
      euler: lien === 1 && le <= 2, le, hamilton: ham(m, v, that, cut) };
  }
  // Đi qua mỗi ô đúng một lần có được không. Bài khó nên loại nhanh trước: quá hai ô cụt là không thể.
  function ham(m, v, that, cut) {
    if (cut.length > 2) return false; const n = v.length, so = Object.fromEntries(v.map((o, i) => [o, i])), k = v.map(o => ke(m, o).map(x => so[x])); let buoc = 0;
    const di = (i, thay, d) => { if (d === n) return true; if (++buoc > 200000) return null; const t = k[i].filter(x => !thay[x]).sort((a, b) => k[a].filter(z => !thay[z]).length - k[b].filter(z => !thay[z]).length); for (const x of t) { thay[x] = 1; const r = di(x, thay, d + 1); if (r !== false) return r; thay[x] = 0; } return false; };
    for (const i of cut.length ? cut.map(o => so[o]) : v.map((_, i) => i)) { const t = new Array(n).fill(0); t[i] = 1; const r = di(i, t, 1); if (r !== false) return r; } return false;
  }

  // ---- Tầng 2: đường ngắn nhất tính bằng mùa, tùy chỉ số của dạng ----
  const gia = (m, c, v) => Math.max(m.o[v].xa ? L.may(c.toc, m.o[v].xa) : 1, m.o[v].ram ? L.may(c.ly, m.o[v].ram) : 1);
  function xa(m, c, tu) { // Dijkstra: vào ô v mất gia(v) mùa rồi mới ra được, riêng ô đích thì tới là tính
    const f = { [tu]: 0 }, xong = new Set();
    for (;;) { let u = ''; for (const o in f) if (!xong.has(o) && (!u || f[o] < f[u])) u = o; if (!u) return f; xong.add(u); const r = u === tu ? 0 : gia(m, c, u) - 1; for (const k of ke(m, u)) if (!(k in f) || f[u] + r + 1 < f[k]) f[k] = f[u] + r + 1; }
  }
  // Có mấy lối khác nhau từ a tới b, dài không quá đường ngắn nhất "du" mùa
  function dem(m, c, a, b, du = 2) {
    const ve = xa(m, c, b), het = xa(m, c, a)[b] + du; let so = 0; const thay = new Set([a]);
    const di = (u, t) => { if (so >= 99) return; for (const k of ke(m, u)) { if (thay.has(k)) continue; const s = t + 1; if (k === b) { if (s <= het) so++; continue; } const g = gia(m, c, k) - 1; if (s + g + 1 > het || s + Math.max(1, ve[k] - 0) > het + 1) continue; thay.add(k); di(k, s + g); thay.delete(k); } };
    di(a, 0); return so;
  }

  // ---- Tầng 3: đường êm ----
  // Nhịp thức ngủ của từng con khi không ngửi thấy gì. Hỏi thẳng luật, không chép lại luật.
  function lich(m, dang, dai) {
    const n = { ...m, kieu: 'lon', can: 99, tu: m.to, o: { ...m.o, [m.to]: { ...m.o[m.to], moi: 0 } } }, s = L.dau(n, dang), r = [], ghi = () => r.push(s.quai.map(q => q.loai !== 'day' && L.doi(q))); ghi();
    for (let i = 0; i < dai; i++) { L.di(n, s, m.to); ghi(); } return r;
  }
  // Bỏ hết quái ra thì từ mỗi thế còn ít nhất mấy mùa nữa. Dùng để máy chỉ xét những đường còn kịp (A*).
  // Một thế: ô, đã ở đó mấy mùa, chiêu còn nghỉ mấy mùa, đã ăn ở vùng sống nào, còn thiếu mấy phần ăn.
  function conLai(m, d, can, lon) {
    const { n, k, kc, g, moi, vo, to, tu, SC, dat } = d, C = can + 1, S = SC + 1, tong = n * S * 3 * 4 * C, f = new Int16Array(tong).fill(-1), ma = (i, s, e, l, r) => (((i * S + s) * 3 + e) * 4 + l) * C + r;
    const an = (j, s) => moi[j] > 0 && (j === tu || (s % vo[j] === 0 && s / vo[j] <= moi[j]));
    // Đi ngược từ đích: gom trước mọi bước đi xuôi rồi lật lại
    const dau = new Int32Array(tong + 1).fill(0), A = [], B = [];
    for (let i = 0; i < n; i++) for (let s = 1; s <= SC; s++) for (let e = 0; e < 3; e++) for (let l = 0; l < 4; l++) for (let r = 0; r <= can; r++) {
      const x = ma(i, s, e, l, r), toi = (j, s2, e2) => { let l2 = l, r2 = r; if (an(j, s2)) { if (dat[j] > 0) l2 |= dat[j]; r2 = Math.max(0, r - (dat[j] ? 2 : 1)); } A.push(x); B.push(ma(j, s2, e2, l2, r2)); };
      const e1 = Math.max(0, e - 1); toi(i, Math.min(SC, s + 1), e1); if (s >= g[i] || i === tu) { for (const j of k[i]) toi(j, 1, e1); if (!e) for (const j of kc[i]) toi(j, 1, 2); }
    }
    for (const b of B) dau[b + 1]++; for (let i = 0; i < tong; i++) dau[i + 1] += dau[i]; const cho = dau.slice(), nguoc = new Int32Array(A.length); for (let i = 0; i < A.length; i++) nguoc[cho[B[i]]++] = A[i];
    let q = []; for (let s = 1; s <= SC; s++) for (let e = 0; e < 3; e++) for (let l = 0; l < 4; l++) if (!lon || l === 3) { const x = ma(to, s, e, l, 0); f[x] = 0; q.push(x); }
    while (q.length) { const q2 = []; for (const x of q) for (let i = dau[x]; i < dau[x + 1]; i++) { const y = nguoc[i]; if (f[y] < 0) { f[y] = f[x] + 1; q2.push(y); } } q = q2; }
    return (i, s, e, l, r) => f[ma(i, s, e, l, r)];
  }
  // y: con, chiso, dai (nhiều nhất mấy mùa), toi (xét nhiều nhất mấy thế), cam (cửa không cho qua, dạng "A1B1")
  function tinh(m, dang, y = {}) {
    const c = y.chiso || L.CHISO[dang], con = y.con || m.con, than = m.than, lon = L.hai(m), DAI = y.dai || 60, v = m.thu.filter(o => !L.khoa(m, o)), so = Object.fromEntries(v.map((o, i) => [o, i])), n = v.length;
    const cu = L.CHISO[dang]; L.CHISO[dang] = c;
    try {
      const thuc = lich(m, dang, DAI + 8), quai = m.quai.map((q, i) => ({ ...q, i })).filter(q => q.loai !== 'day' && so[q.o] !== undefined), day = m.quai.filter(q => q.loai === 'day').map(q => q.o);
      const nam = v.map(o => o !== m.to && day.some(d => d === o || m.o[d].loi.includes(o)));  // nằm lại đây mùa thứ hai là bị siết
      const g = v.map(o => gia(m, c, o)), k = v.map(o => m.o[o].loi.filter(x => !L.khoa(m, x)).map(x => so[x])), to = so[m.to], tu = so[m.tu];
      const cam = new Set(y.cam || []), kc = v.map(o => cuaCua(m, o).filter(x => !cam.has(o + x) && !cam.has(x + o)).map(x => so[x]));
      const vo = v.map(o => m.o[o].vo ? L.may(c.cong, m.o[o].vo) : 1), moi = v.map(o => m.o[o].moi), minh = v.map(o => L.thanCua(m.o[o].dat) === than);
      const dat = v.map(o => 1 + L.THAN[than].dat.indexOf(m.o[o].dat));
      // Máu của một bữa đậm 3: mùa này ở o, rồi hai mùa sau trôi hai ô theo nước. Vừa trôi cùng máu cũ vừa ăn tiếp thì
      // máu dồn lại, đậm tới 6 và trôi xa hơn.
      const xuoi = v.map(o => m.o[o].nuoc && !L.khoa(m, m.o[o].nuoc) ? so[m.o[o].nuoc] : -1);
      const vet = v.map(o => { const r = [o]; let x = o; for (let i = 1; i < L.SO.tran; i++) { x = m.o[x].nuoc; if (!x) break; r.push(x); } return r; });
      const nghe = v.map((_, i) => vet[i].map(x => x === m.to || L.khoa(m, x) ? [] : quai.filter(q => L.xa(m, q.o, x) <= L.SO.tam).map(q => q.i)));
      const em = (i, t, dam) => nghe[i].every((ds, b) => b >= dam || ds.every(q => !thuc[t - 1 + b][q]));       // ăn ở ô i vào mùa t có yên không
      const giuong = v.map((_, i) => quai.filter(q => so[q.o] === i).map(q => q.i));
      const vao = (i, t) => !giuong[i].some(q => thuc[t - 1][q] || thuc[t][q]);
      const o = v.map((_, i) => i).filter(i => moi[i] > 0), cho = Object.fromEntries(o.map((i, z) => [i, 4 ** z]));  // mỗi ô mồi hai bit: đã ăn mấy
      const can = lon ? Math.max(0, m.can - con) * L.bua(m, { dang }) : 0, SC = Math.max(...v.map((_, i) => Math.max(g[i], moi[i] * vo[i] + 1)));
      const con_ = conLai(m, { n, k, kc, g, moi, vo, to, tu, SC, dat }, can, lon);
      let P = 1; for (; P <= 60; P++) { let d = true; for (let t = 12; t + P <= DAI + 8 && d; t++) d = thuc[t].every((x, i) => x === thuc[t + P][i]); if (d) break; } if (P > 60) P = 999;
      const pha = t => t < 12 ? t : 12 + (t - 12) % P, thay = new Set(), xo = []; let xet = 0;
      const them = x => { const h = con_(x.i, x.s, x.e, lon ? x.l : 0, x.r); if (h < 0) return; const f = x.t + h; if (f > DAI) return; (xo[f] = xo[f] || []).push(x); };
      them({ i: tu, s: SC, g: 0, a: 0, b: 0, e: 0, l: 0, r: can, t: 0, tu: null });
      for (let f = 0; f <= DAI; f++) while (xo[f] && xo[f].length) {
        const x = xo[f].pop(), ma = ((((((((x.a * 64 + x.i) * 8 + x.s) * 4 + x.g) * 8 + x.b) * 3 + x.e) * 72 + pha(x.t)) * 4 + x.l) * (can + 1)) + x.r; if (thay.has(ma)) continue; thay.add(ma);
        if (x.tu && x.i === to && x.r === 0 && (!lon || x.l === 3)) { const r = []; for (let z = x; z.tu; z = z.tu) r.push(v[z.i]); return { em: true, mua: x.t, duong: r.reverse(), xet }; }
        if (++xet > (y.toi || 400000)) return { em: false, chua: true, xet };
        const t = x.t + 1, roi_ = x.s >= g[x.i];
        const sang = (j, dung, e) => {
          if (dung && nam[j]) return; if (!vao(j, t)) return; if (!dung && nam[j] && g[j] > 1) return;
          let a = x.a, go = dung ? x.g : 0, b = xuoi[x.i] === j && x.b > 1 ? x.b - 1 : 0, l = x.l, r = x.r;
          if (moi[j] > 0) { const da = Math.floor(a / cho[j]) % 4; if (da === 0 && go + 1 < vo[j]) go++; else { b = Math.min(L.SO.tran, b + L.SO.mau); if (!em(j, t, b)) return; if (da < moi[j]) { if (++go >= vo[j]) { a += cho[j]; go = 0; l |= dat[j]; r = Math.max(0, r - (minh[j] ? 2 : 1)); } } else go = 0; } }
          them({ i: j, s: dung ? Math.min(SC, x.s + 1) : 1, g: go, a, b, e, l, r, t, tu: x });
        };
        const e1 = Math.max(0, x.e - 1); sang(x.i, true, e1); if (roi_) { for (const j of k[x.i]) sang(j, false, e1); if (!x.e) for (const j of kc[x.i]) sang(j, false, 2); }
      }
      return { em: false, xet };
    } finally { L.CHISO[dang] = cu; }
  }
  // Dù khéo tới đâu cũng không nhanh hơn số này: coi như không có con quái nào và mồi ăn mãi không hết. Không ra số nào
  // tức là chắc chắn không đi được. Mũi Lao được tính như lúc nào cũng lao được, trừ khúc cua gấp.
  function san(m, dang, y = {}) {
    const c = y.chiso || L.CHISO[dang], lon = L.hai(m), noi = L.THAN[m.than].dat, cu = L.CHISO[dang]; L.CHISO[dang] = c; const bua = L.bua(m, { dang }); L.CHISO[dang] = cu;
    const can = lon ? Math.max(0, m.can - (y.con || m.con)) * bua : 0, ben = {}, cua = {}, thuong = o => m.o[o].loi.filter(k => !L.khoa(m, k)), cam = new Set(y.cam || []);
    for (const o of m.thu) { const k = new Set(thuong(o)); if (dang === 'ML') for (const g of thuong(o)) if (!m.o[g].ram) for (const x of thuong(g)) if (x !== o && !L.gapKhuc(m, o, g, x)) k.add(x); ben[o] = [...k]; cua[o] = y.khongchieu ? [] : cuaCua(m, o).filter(x => !cam.has(o + x) && !cam.has(x + o)); }
    let lop = [[m.tu, 99, 0, 0, 0, 0]]; const thay = new Set();
    for (let t = 1; t < 99 && lop.length; t++) {
      const sau = [];
      for (const [i, s, go, loai, diem, e] of lop) for (const [j, e2] of s >= gia(m, c, i) ? [[i, 0], ...ben[i].map(j => [j, 0]), ...(e ? [] : cua[i].map(j => [j, 2]))] : [[i, 0]]) {
        const o = m.o[j], n = j === i ? Math.min(99, s + 1) : 1, vo = o.vo ? L.may(c.cong, o.vo) : 1; let g = j === i ? go : 0, l = loai, d = diem;
        // Nằm lì một chỗ thì hết mồi, phải đợi mọc lại
        if (o.moi && (n > 90 || n <= o.moi * vo || n > m.moc)) { if (++g >= vo) { g = 0; const z = noi.indexOf(o.dat); if (z >= 0) l |= 1 << z; d = Math.min(can, d + (z >= 0 ? 2 : 1)); } } else g = 0;
        if (j === m.to && (!lon || (l === 3 && d >= can))) return t;
        const f = e2 || Math.max(0, e - 1), n2 = n > 90 ? 99 : Math.min(n, 12), ma = [j, n2, g, l, d, f].join(); if (!thay.has(ma)) { thay.add(ma); sau.push([j, n2, g, l, d, f]); }
      }
      lop = sau;
    }
    return 0;
  }
  // Ba câu trả lời: "chắc" là có đường êm, "không" là bỏ hết quái ra vẫn không tới được, "liều" là chỉ còn đường phải dụ hay né quái
  function kha(m, dang, y = {}) {
    const it = san(m, dang, y); if (!it) return { muc: 'không', it };
    const r = tinh(m, dang, y); return { muc: r.em ? 'chắc' : 'liều', it, ...r };
  }
  // Đi lại đường tính được bằng luật thật, đúng một lần, để xác nhận
  function thu(m, dang, duong, con) { const n = { ...m, con: con || m.con }, s = L.dau(n, dang); let hong = ''; for (const o of duong) { if (s.ve) break; if (L.can(n, s, o) !== '') { hong = `mùa ${s.mua + 1} không sang được ${o}: ${L.can(n, s, o)}`; break; } const r = L.di(n, s, o); if (r.some(x => x[0] === 'can')) { hong = `mùa ${s.mua} bị cắn`; break; } } return s.ve ? '' : hong || 'tới cuối mà chưa xong'; }
  return { khu, cuaCua, ke, hinh, roi, xa, gia, dem, san, tinh, kha, thu };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat);
if (typeof module !== 'undefined') module.exports = Toan;
