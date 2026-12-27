// Cả đàn qua một tầng (D-082 tới D-087): nhiều nhóm đi cùng, tách hai đoàn, giúp nhau, mẫu gen, trinh sát, mùi nước.
// Quái, máu, nước vẫn dùng luật trong luat.js. Luật đọc ở docs/features/ca-dan/design.md, đổi luật thì sửa cả hai nơi.
var Dan = (function (L) {
  const SO = { doan: 2, nho: 5, than: 2, tron: 1, gen: 5, xac: 2, xacmua: 5, mau: 4, moi: 4, moc: 3 };
  const TH = ['V', 'L', 'T'], thanDang = d => TH.find(t => L.THAN[t].dang.includes(d));
  const co = d => L.CHISO[d], bua = d => 2 * L.may(co(d).sinh, 3);
  const nhomMoi = (con, x = {}) => ({ con, an: 0, song: {}, dan: true, ke: 0, met: 0, moi: false, ...x });

  // y.nhom: {MD: 4, ...}. y.ro: map đã mở sẵn. y.tu: xuất phát chỗ khác, dùng khi đội lùi về
  function dau(m, y) {
    const s = { mua: 0, pha: y.ro ? 'di' : 'chon', nhom: {}, doan: [], gen: {}, xac: [], don: null, moc: 0, ro: {}, roi: 0, thua: false,
      moi: {}, anmua: new Map(), mau: new Map(), noc: new Map(), bit: [], bay: [], cho: [], quai: [] };
    const ds = Object.keys(y.nhom).filter(d => y.nhom[d] > 0);
    for (const d of ds) { s.nhom[d] = nhomMoi(y.nhom[d]); s.gen[d] = Math.floor(y.nhom[d] / SO.mau); }
    if (y.gen) s.gen = { ...y.gen };
    s.doan.push(doanMoi(y.tu || m.tu, ds)); s.nho = [...new Set([...(y.nho || []), ...ds])]; // nho: những dạng đàn từng có
    for (const id of m.thu) { s.moi[id] = m.o[id].moi; if (y.ro) s.ro[id] = 1; }
    s.ro[m.tu] = 1;
    for (const q of m.quai) s.quai.push(q.loai === 'day' ? { loai: 'day', nha: q.o, at: q.o, long: 'canh', kien: 0, nghi: 0, thuc: 0, ngu: 0, up: 0 } : { loai: 'mut', nha: q.o, at: q.o, long: q.ngu ? 'no' : 'canh', kien: 0, nghi: q.ngu, thuc: q.thuc, ngu: q.ngu, up: 0 });
    dat(s); return s;
  }
  const doanMoi = (at, ds) => ({ at, tu: at, yen: at, vua: 99, go: 0, ds: [...ds], mui: ds.slice().sort((a, b) => co(b).thu - co(a).thu)[0] || '', giu: null, tron: null, sat: null });
  const chep = s => structuredClone(s);
  const dat = s => { s.cho = s.doan.map(d => d.at); };
  const dong = (s, x) => x.sat ? x.sat.length : x.ds.reduce((a, d) => a + s.nhom[d].con, 0) + (x.tron ? 1 : 0);
  const thanhVien = x => x.sat || x.ds;
  // Quãng xa theo nhóm chậm nhất, rừng rậm theo nhóm khôn nhất. Con trơn bám lưng nên không tính.
  function ket(m, x, o) { const v = thanhVien(x).map(co), p = m.o[o]; if (!v.length) return 1; return Math.max(p.xa ? L.may(Math.min(...v.map(c => c.toc)), p.xa) : 1, p.ram ? L.may(Math.max(...v.map(c => c.ly)), p.ram) : 1); }
  const san = (s, d) => { const n = s.nhom[d]; return n && n.con > 0 && n.dan && n.met === 0; };
  // Ai trong đoàn mở được cửa của thân t. Đội trinh sát có con dẫn đường nên thân nào có mặt là mở được.
  function moCua(s, x, t) { if (x.sat) return x.sat.some(d => thanDang(d) === t) && !(x.met[t] > 0) ? t : ''; return x.ds.find(d => thanDang(d) === t && san(s, d)) || ''; }
  const cuaCua = (m, a, b) => m.o[a].loi.includes(b) ? '' : m.o[a].cua[b] || '';
  const thucO = (s, o) => { const q = L.quaio(s, o); return !!q && q.loai !== 'day' && L.doi(q); };
  // Có ai của mình ở gần thì mới biết quái đang thức hay ngủ. Trườn nghe được ô kề bên dù còn tối.
  const thay = (m, s, o) => s.doan.some(x => x.at === o || (s.ro[o] || (x.sat && x.sat.some(d => thanDang(d) === 'T'))) && (m.o[x.at].loi.includes(o) || m.o[x.at].cua[o]));
  // Lướt đi riêng thì vọt được hai ô
  function vot(m, s, x, o) { if (o === x.at || m.o[x.at].loi.includes(o) || !(x.sat ? moCua(s, x, 'L') : x.ds.length === 1 && !x.tron && x.ds[0] === 'ML' && san(s, 'ML'))) return ''; return m.o[x.at].loi.find(g => m.o[g].loi.includes(o) && !L.khoa(m, g) && !m.o[g].ram && !L.gapKhuc(m, x.at, g, o) && !(thucO(s, g) && thay(m, s, g))) || ''; }

  // Vì sao không đi được, rỗng là được
  function can(m, s, i, o) {
    const x = s.doan[i]; if (!x) return 'không có đoàn này'; if (o === x.at) return '';
    if (!m.o[o] || L.khoa(m, o)) return 'ô khóa';
    if (x.vua < ket(m, x, x.at)) return `còn kẹt ${ket(m, x, x.at) - x.vua} mùa`;
    const c = cuaCua(m, x.at, o);
    if (c) { if (!(x.giu && x.giu.o === o) && !moCua(s, x, c) && !ben(s, i, o, c)) return thanhVien(x).some(d => thanDang(d) === c) ? 'chiêu mở cửa còn nghỉ' : `cửa ${L.CUA[c]} cần ${L.THAN[c].ten}`; }
    else if (!m.o[x.at].loi.includes(o) && !vot(m, s, x, o)) return 'không có lối';
    return thucO(s, o) && (!x.sat || thay(m, s, o)) ? 'có Bầy Mút đang thức' : '';
  }
  const ben = (s, i, o, t) => s.doan.find((x, j) => j !== i && x.at === o && moCua(s, x, t)); // đoàn kia đứng bên kia cửa giữ sẵn
  const muaCua = (m, s, i, o) => { const x = s.doan[i], t = cuaCua(m, x.at, o); return !t || dong(s, x) <= SO.nho || x.giu && x.giu.o === o || ben(s, i, o, t) ? 1 : 2; };

  function tieu(x, s, t, d) { if (x.sat) x.met[t] = 3; else s.nhom[d].met = 3; }
  const daMo = (m, s) => m.thu.every(o => s.ro[o] || L.khoa(m, o));
  function mo(m, s, x, o) { s.ro[o] = 1; if (x.sat.some(d => thanDang(d) === 'V')) for (const k of m.o[o].loi) s.ro[k] = 1; }

  // Cử đội: ds là danh sách dạng, mỗi phần tử một con. Đầu đàn ở lại nên nhóm phải còn ít nhất một con.
  function cu(m, s, ds) {
    const dem = {}; for (const d of ds) dem[d] = (dem[d] || 0) + 1;
    for (const d in dem) if (!s.nhom[d] || s.nhom[d].con <= dem[d]) return `${L.DANG[d].ten} không đủ con, đầu đàn phải ở lại`;
    for (const d in dem) s.nhom[d].con -= dem[d];
    s.doan.push({ ...doanMoi(m.tu, []), sat: [...ds], met: { V: 0, L: 0, T: 0 } }); s.pha = 'sat'; mo(m, s, s.doan[1], m.tu); dat(s); return '';
  }
  // Vỡ sáng: con thứ k trong đội vỡ ra
  function vo(m, s, k) { const x = s.doan.find(z => z.sat); if (s.pha !== 'vo' || !x) return []; const d = x.sat.splice(k, 1)[0], r = [['vo', x.at, d]]; L.de(s.mau, x.at, 3); for (const o of m.thu) s.ro[o] = 1; s.pha = 'di'; if (!x.sat.length) s.doan = s.doan.filter(z => z !== x); dat(s); return r; }
  function tach(s, i, ds) { const x = s.doan[i]; if (s.doan.length >= SO.doan || x.sat || !ds.length || ds.length >= x.ds.length) return false; x.ds = x.ds.filter(d => !ds.includes(d)); const n = doanMoi(x.at, ds); n.vua = x.vua; n.yen = x.yen; s.doan.push(n); if (!x.ds.includes(x.mui)) x.mui = doanMoi('', x.ds).mui; x.giu = null; dat(s); return true; }
  function nhap(s) {
    if (s.doan.length < 2 || s.doan[0].at !== s.doan[1].at || s.pha === 'sat' || s.pha === 'vo') return false; let [a, b] = s.doan; if (a.sat) [a, b] = [b, a];
    if (b.sat) for (const d of b.sat) { if (s.nhom[d]) s.nhom[d].con++; else { s.nhom[d] = nhomMoi(1, { moi: true, dan: false, ke: 4 }); } if (!a.ds.includes(d)) a.ds.push(d); }
    else { a.ds.push(...b.ds); a.tron = a.tron || b.tron; }
    a.vua = Math.min(a.vua, b.vua); a.mui = a.mui && a.ds.includes(a.mui) ? a.mui : doanMoi('', a.ds).mui; a.giu = null; s.doan = [a]; dat(s); return true;
  }
  // Đặt nuôi lại. cach: 'tron' 1 mồi, 'than' 2 mồi từ nhóm cùng thân, 'gen' 5 mồi và một mẫu
  function nuoi(s, i, d, cach) {
    const x = s.doan[i]; if (!x || x.sat) return 'đoàn này không nuôi được'; if (s.nhom[d]) return 'dạng này còn sống'; if (s.don || s.doan.some(z => z.tron)) return 'đang nuôi một dạng khác';
    if (cach === 'gen' && !(s.gen[d] > 0)) return 'hết mẫu gen'; if (cach === 'than' && !x.ds.some(z => thanDang(z) === thanDang(d))) return 'không có nhóm cùng thân';
    const xac = cach === 'gen' && s.xac.find(z => z.d === d && z.o === x.at); s.don = { d, cach, con: cach === 'gen' ? (xac ? SO.xac : SO.gen) : SO[cach], doan: i }; return '';
  }
  // Nhóm nào ăn: người chơi chỉ định, không thì nhóm hợp đất mà còn thiếu trước
  function aiAn(m, s, x, o) {
    if (x.an && x.ds.includes(x.an)) return x.an; const dat = m.o[o].dat, t = L.thanCua(dat), hop = x.ds.filter(d => thanDang(d) === t), muc = d => (s.nhom[d].song[dat] ? 10 : 0) + Math.max(0, s.nhom[d].con - 20) + s.nhom[d].con / 100;
    return (hop.length ? hop : x.ds).slice().sort((a, b) => muc(a) - muc(b))[0];
  }
  const doiCon = (m, n) => n.moi ? Math.min(SO.moi, m.can) : m.can;
  const duNhom = (m, s, d) => { const n = s.nhom[d]; return n.con >= doiCon(m, n) && Object.keys(n.song).length === 2; };
  // Đủ để xuống tầng hay vào trận chưa. Trả về những thứ còn thiếu
  function thieu(m, s) {
    const r = [], ds = Object.keys(s.nhom); if (s.pha !== 'di') r.push('chưa mở hết map');
    for (const d of ds) { const n = s.nhom[d], t = thanDang(d); if (n.con < doiCon(m, n)) r.push(`${L.DANG[d].ten} ${n.con}/${doiCon(m, n)} con`); for (const z of L.THAN[t].dat) if (!n.song[z]) r.push(`${L.DANG[d].ten} chưa ăn ở ${L.DAT[z][0]}`); }
    const cho = o => o === m.to || !!m.nap[o]; if (s.doan.some(x => !cho(x.at))) r.push(m.trum ? 'còn đoàn chưa tới chỗ nấp' : 'còn đoàn chưa tới cửa xuống');
    if (s.doan.some(x => x.tron) || s.don) r.push('đang nuôi lại dở'); if (m.trum) for (const t of TH) if (!ds.some(d => thanDang(d) === t)) r.push('thiếu thân ' + L.THAN[t].ten); return r;
  }

  // Một mùa. lenh[i] là việc của đoàn i: {k: 'di', o}, {k: 'yen'}, {k: 'chieu', d, o?}. Lúc trinh sát chỉ đội đi, đàn ngủ.
  function di(m, s, lenh) {
    const r = []; if (s.thua || s.pha === 'chon' || s.pha === 'vo') return r; s.mua++; s.bit = []; s.bay = []; const dung = [];
    s.doan.forEach((x, i) => {
      const c = s.pha === 'sat' && !x.sat ? { k: 'yen' } : lenh[i] || { k: 'yen' }; x.tu = x.at;
      if (c.k === 'di' && c.o !== x.at && can(m, s, i, c.o) === '') {
        const t = cuaCua(m, x.at, c.o), nhay = t ? '' : vot(m, s, x, c.o);
        if (t && muaCua(m, s, i, c.o) === 2) { const d = moCua(s, x, t); tieu(x, s, t, d); x.giu = { o: c.o, d }; x.vua++; r.push(['giu', x.at, c.o, d]); }
        else { if (t && !(x.giu && x.giu.o === c.o)) { const d = moCua(s, x, t), b = !d && ben(s, i, c.o, t); if (d) tieu(x, s, t, d); else tieu(b, s, t, moCua(s, b, t)); } if (nhay) tieu(x, s, 'L', 'ML'); r.push(['di', x.at, c.o, nhay, t]); x.at = c.o; x.vua = 1; x.go = 0; x.giu = null; if (x.sat) { if (nhay && s.pha === 'sat') mo(m, s, x, nhay); } }
      } else { x.vua++; x.giu = null; if (c.k === 'chieu' && !x.sat) chieu(m, s, x, c, r); }
      dung.push(x.tu === x.at);
    }); dat(s);
    for (const x of s.doan) if (!x.sat) an(m, s, x, r);
    for (const x of s.doan) if (x.tron) lon(m, s, x, r);
    for (const q of s.quai) san_(m, s, q, r);
    hoc(m, s, r); L.troi(m, s, 'mau'); L.nocTroi(m, s, r);
    for (const [o, mua] of s.anmua) if (s.moi[o] < m.o[o].moi && s.mua - mua >= m.moc) { s.moi[o]++; s.anmua.set(o, s.mua); }
    for (const d in s.nhom) { const n = s.nhom[d]; n.met = Math.max(0, n.met - 1); if (n.ke > 0 && --n.ke === 0) { n.dan = true; r.push(['kethua', d]); } }
    for (const x of s.doan) { if (x.sat) for (const t of TH) x.met[t] = Math.max(0, x.met[t] - 1); if (!L.quaio(s, x.at)) x.yen = x.at; }
    s.xac = s.xac.filter(z => z.het >= s.mua);
    while (s.moc < SO.moc && m.mui[s.moc] && s.mua >= m.mui[s.moc]) { s.moc++; for (const q of s.quai) if (q.loai !== 'day') q.thuc++; r.push(['mui', s.moc]); }
    if (s.pha === 'sat') { const x = s.doan.find(z => z.sat); if (!x) { toiLai(m, s); s.pha = 'chon'; r.push(['mat']); } else { mo(m, s, x, x.at); if (daMo(m, s)) { s.pha = 'vo'; r.push(['mohet']); } } }
    if (!s.doan.some(x => !x.sat)) { if (!s.doan.length) s.thua = true; else { const x = s.doan[0]; for (const d of x.sat) s.nhom[d] = s.nhom[d] ? { ...s.nhom[d], con: s.nhom[d].con + 1 } : nhomMoi(1, { moi: true, dan: false, ke: 4 }); s.doan = [{ ...doanMoi(x.at, [...new Set(x.sat)]), yen: x.yen }]; r.push(['consot']); } }
    dat(s); return r;
  }
  // Đội chết giữa chừng: khu nào mở trọn thì giữ, khu dở dang tối lại
  function toiLai(m, s) { const thay = new Set(); for (const o of m.thu) if (!thay.has(o)) { const q = [o], ks = [o]; thay.add(o); while (q.length) for (const k of m.o[q.pop()].loi) if (!thay.has(k) && !L.khoa(m, k)) { thay.add(k); q.push(k); ks.push(k); } if (!ks.every(k => s.ro[k])) for (const k of ks) delete s.ro[k]; } s.ro[m.tu] = 1; }
  function chieu(m, s, x, c, r) {
    const d = c.d; if (!x.ds.includes(d) || !san(s, d) || m.nap[x.at] === 'hoc') return;
    if (d === 'ML') { if (!c.o || !m.o[x.at].loi.some(g => m.o[g].loi.includes(c.o)) || L.yen(m, c.o)) return; L.de(s.mau, c.o, 3); }
    s.nhom[d].met = 3; if (d === 'RX') s.mau.delete(x.at); if (d === 'MD') s.bit.push(x.at); if (d === 'HC') s.bay.push(x.at); if (d === 'HN') L.de(s.noc, x.at, L.SO.noc); r.push(['chieu', d, c.o || x.at]);
  }
  function an(m, s, x, r) {
    const o = x.at; if (!(s.moi[o] > 0) || (s.noc.get(o) || 0) > 0 || m.nap[o] === 'hoc' || !x.ds.length) return;
    if (m.o[o].vo && ++x.go < L.may(Math.max(...x.ds.map(d => co(d).cong)), m.o[o].vo)) { r.push(['cay', o]); return; } x.go = 0;
    s.moi[o]--; s.anmua.set(o, s.mua); L.de(s.mau, o, L.SO.mau);
    if (s.don && s.doan[s.don.doan] === x) { const n = s.don; r.push(['annuoi', o, --n.con]); if (n.con <= 0) { s.don = null; if (n.cach === 'gen') { s.gen[n.d]--; s.nhom[n.d] = nhomMoi(1, { moi: true }); x.ds.push(n.d); r.push(['ra', n.d]); } else { x.tron = { d: n.d, than: n.cach === 'than' ? thanDang(n.d) : '', song: {}, dem: {} }; r.push(['tron', n.d]); } } return; }
    const d = aiAn(m, s, x, o), n = s.nhom[d], hop = L.thanCua(m.o[o].dat) === thanDang(d); if (hop) n.song[m.o[o].dat] = 1; n.an += hop ? 2 : 1; r.push(['an', o, d]);
    if (n.an >= bua(d) && n.con < L.SO.dong) { n.an -= bua(d); n.con++; r.push(['tach', d, n.con]); }
  }
  // Con trơn sống ở đủ hai nơi thì có thân, rồi làm việc lên dạng như lúc nuôi đàn ở Vùng 1
  function lon(m, s, x, r) {
    const n = x.tron, t = thanDang(n.d), dat = m.o[x.at].dat, roi = x.tu !== x.at;
    if (!n.than) { if (L.thanCua(dat) === t) n.song[dat] = 1; if (L.THAN[t].dat.every(z => n.song[z])) { n.than = t; r.push(['than', t]); } return; }
    const D = L.DANG[n.d], nam = !roi && L.thanCua(dat) === t, e = n.dem; if (D.viec === 'swims') e.v = roi ? (e.v || 0) + 1 : 0; else if (D.viec === 'in_blood') e.v = (e.v || 0) + ((s.mau.get(x.at) || 0) > 0 ? 1 : 0); else if (D.viec === 'near') e.v = (e.v || 0) + (m.o[x.at].loi.some(k => L.quaio(s, k)) ? 1 : 0); else e.v = nam ? (e.v || 0) + 1 : 0;
    if (e.v >= D.can && m.nap[x.at] !== 'hoc') { s.nhom[n.d] = nhomMoi(1, { moi: true }); x.ds.push(n.d); x.tron = null; r.push(['ra', n.d]); L.de(s.mau, x.at, L.SO.lot); for (const q of s.quai) if (q.long === 'no') { q.long = 'canh'; q.nghi = 0; q.up = 0; r.push(['thuc', q.at]); } }
  }
  function cat(m, s, x, q, r) {
    const k = L.QUAI[q.loai]; if (x.sat) { const d = x.sat.shift(); r.push(['can', q.at, 1, d, 'trinh sát']); if (!x.sat.length) s.doan = s.doan.filter(z => z !== x); return; }
    const d = x.mui, n = s.nhom[d], c = co(d); if (c.ne >= k.ly) { r.push(['can', q.at, 0, d]); return; }
    const mat = Math.min(n.con, Math.max(1, Math.floor(n.con * k.cong / (k.cong + c.thu)))), che = n.con >= 4; n.con -= mat; r.push(['can', q.at, mat, d]); if (!che && n.dan && n.con) { n.dan = false; n.ke = L.SO.ke + 1; }
    if (n.con <= 0) chet(s, x, d, r);
  }
  function chet(s, x, d, r) { delete s.nhom[d]; s.xac.push({ d, o: x.at, het: s.mua + SO.xacmua }); x.ds = x.ds.filter(z => z !== d); r.push(['chet', d]); x.mui = x.ds.length ? doanMoi('', x.ds).mui : ''; if (!x.ds.length) { s.doan = s.doan.filter(z => z !== x); if (s.don) s.don = null; } }
  function san_(m, s, q, r) {
    if (q.loai === 'day') {
      if ((s.noc.get(q.at) || 0) > 0) { q.long = 'no'; q.nghi = L.SO.choang; return; } if (q.long === 'no') { if (--q.nghi <= 0) { q.long = 'canh'; q.nghi = 0; } return; }
      const x = s.doan.find(z => z.tu === z.at && !L.yen(m, z.at) && !s.bit.includes(z.at) && (z.at === q.at || m.o[q.at].loi.includes(z.at))); if (x) { q.long = 'no'; q.nghi = L.SO.no; cat(m, s, x, q, r); } return;
    }
    if (L.dinhNoc(s, q)) { const t = q.at; L.hoang(m, s, q, ''); r.push(['hoang', t, q.at]); return; }
    const a = q.at, d = L.quaiDi(m, s, q); if (d.length) r.push(['quai', a, q.at]); const x = s.doan.find(z => z.at === q.at); if (!x || !L.doi(q)) return;
    if (s.bay.includes(q.at)) { q.long = 'ket'; q.nghi = L.SO.bay; r.push(['bay', q.at]); return; }
    q.long = 'no'; q.nghi = L.SO.no; const trong = o => o !== q.at && !L.quaio(s, o); const ve = trong(x.tu) ? x.tu : trong(x.yen) ? x.yen : m.o[q.at].loi.find(trong) || m.tu; cat(m, s, x, q, r); x.at = ve; x.vua = 1; x.go = 0; x.giu = null; dat(s);
  }
  // Có máu loang trong vực của trùm mà đang có người nấp trong hốc thì trùm quẫy, mỗi nhóm mất một con
  function hoc(m, s, r) {
    if (!m.trum) return; const vuc = new Set([m.trum]), q = [m.trum]; while (q.length) for (const k of m.o[q.pop()].loi) if (!vuc.has(k)) { vuc.add(k); q.push(k); } if (![...s.mau.keys()].some(o => vuc.has(o) && m.nap[o] !== 'tru')) return;
    for (const x of [...s.doan]) if (m.nap[x.at] === 'hoc') { r.push(['quay', x.at]); if (x.sat) { x.sat.shift(); if (!x.sat.length) s.doan = s.doan.filter(z => z !== x); } else for (const d of [...x.ds]) if (--s.nhom[d].con <= 0) chet(s, x, d, r); }
  }
  return { SO, TH, thanDang, nhomMoi, dau, chep, dong, ket, can, cuaCua, vot, moCua, muaCua, cu, vo, tach, nhap, nuoi, thieu, duNhom, doiCon, di, daMo, thay, aiAn, bua, san };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat);
if (typeof module !== 'undefined') module.exports = Dan;
