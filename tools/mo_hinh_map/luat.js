// Luật một mùa của GameBien, bản tối giản. Chép đúng từng bước từ game/systems (turn, hunters, traces, kins, leaders).
var Luat = (function () {
  const DAT = { cat: ['cát', 'T'], hang: ['hang', 'T'], ran: ['rạn', 'V'], reu: ['rêu', 'V'], mo: ['mở', 'L'], xoay: ['xoáy', 'L'], qua: ['.', ''], khoa: ['khóa', ''] };
  const TEN = {}; for (const k in DAT) TEN[DAT[k][0]] = k;
  const THAN = { T: { ten: 'Trườn', dat: ['cat', 'hang'], dang: ['RX', 'HC'] }, V: { ten: 'Vòm', dat: ['ran', 'reu'], dang: ['MD', 'HN'] }, L: { ten: 'Lướt', dat: ['mo', 'xoay'], dang: ['ML'] } };
  // viec: tên mục đếm, bao nhiêu mùa; chieu: tên chiêu
  const DANG = {
    RX: { ten: 'Rễ Xương', viec: 'in_blood', can: 2, chieu: 'Rút xương', noi: 'đứng giữa máu' },
    HC: { ten: 'Hàm Cát', viec: 'lurk', can: 2, chieu: 'Giăng bẫy', noi: 'nằm yên liền ở vùng sống' },
    MD: { ten: 'Mai Đá', viec: 'still', can: 3, chieu: 'Khép tổ', noi: 'nằm yên liền ở vùng sống' },
    HN: { ten: 'Hoa Nọc', viec: 'near', can: 2, chieu: 'Gieo nọc', noi: 'ở sát quái' },
    ML: { ten: 'Mũi Lao', viec: 'swims', can: 3, chieu: 'Đột kích', noi: 'bơi liền không nghỉ' } };
  const SO = { mau: 3, tran: 6, tach: 2, dong: 12, hang: 5, du: 2, day: 2, chua: 2, tam: 2, toc: 2, tim: 2, no: 3, choang: 2, bay: 2, noc: 3, lot: 3, nghi: 2, che: 4, ke: 3, moi: 4, xa: 99 };
  const CHIEU = 'chieu', KIEU = { nuoi: 'nuôi', lon: 'lớn', doi: 'dời', tang: 'tầng' };
  // Cửa riêng nằm trên một lối. Chỉ một thân qua được, và qua là tốn chiêu: Trườn rút mình lách kẽ rễ, Vòm khép mai hay gieo
  // nọc mà đè qua gai, Lướt vọt qua luồng xiết. Quái không qua được cửa nào.
  const CUA = { T: 'kẽ', V: 'gai', L: 'xiết' };
  // nuôi: mọc thân rồi lên dạng. Từ map thứ hai: dời là tìm đường tới tổ mới, lớn là đã có dạng rồi, ăn ở cả hai vùng sống để lên bậc hai.
  // tầng cũng như lớn mà chưa lên bậc: đủ hai vùng sống, đủ con thì cửa xuống tầng dưới mới mở.
  // Sáu chỉ số, chỉ dùng ở kiểu dời và lớn, tức từ map thứ hai (D-067). Số của năm dạng chép từ game/data/stats.json.
  const CHISO = { RX: { cong: 2, thu: 2, ne: 2, toc: 2, ly: 3, sinh: 4 }, HC: { cong: 3, thu: 2, ne: 2, toc: 2, ly: 3, sinh: 3 }, MD: { cong: 2, thu: 5, ne: 1, toc: 1, ly: 4, sinh: 2 }, HN: { cong: 2, thu: 3, ne: 1, toc: 2, ly: 4, sinh: 3 }, ML: { cong: 3, thu: 1, ne: 4, toc: 5, ly: 1, sinh: 1 } };
  const QUAI = { mut: { ten: 'Bầy Mút', cong: 2, ly: 4 }, day: { ten: 'Dây Thắt', cong: 5, ly: 5 } };
  const DE = 3; // mỗi lần tách thì Sinh sản đọ với số này
  // Một phép tính cho mọi việc: phần của mình = mình / (mình + nó). Cộng dồn từng mùa, quá nửa thì xong.
  const may = (minh, no) => Math.ceil((minh + no) / (2 * minh));

  // Gõ không dấu, chữ hoa hay chữ thường đều hiểu
  const bo = t => String(t || '').normalize('NFD').replace(/[\u0300-\u036f]/g, '').replace(/đ/gi, 'd').toLowerCase().trim();
  const KHONG = {}; for (const k in TEN) KHONG[bo(k)] = TEN[k];
  const hoa = t => String(t || '').toUpperCase();
  const tim = (bang, ten) => Object.keys(bang).find(x => bo(bang[x].ten) === bo(ten)) || '';

  function doc(chu) {
    const m = { ten: 'Map mới', kieu: 'nuoi', than: 'T', can: 4, gioi: 0, moc: SO.moi, to: '', tu: '', con: 1, giap: 0, dang: '', o: {}, thu: [], quai: [], ca: [], nap: {}, trum: '', mui: [], gap: new Set() }, loi = [];
    chu.split(/\r?\n/).forEach((dong, so) => {
      const d = dong.trim(); if (!d) return;
      const sai = s => loi.push(`Dòng ${so + 1}: ${s}`);
      if (d[0] === '#') { m.ten = d.slice(1).trim(); return; }
      const t = d.split(/\s+/), dau = bo(t[0]), so1 = x => { if (!/^\d+$/.test(x || '')) { sai(`"${t[0]}" phải có một số`); return 0; } return +x; };
      if (/^[a-z]\d+$/i.test(t[0])) {
        const [trai, phai] = d.split(':'), p = trai.trim().split(/\s+/).slice(1);
        const o = { id: hoa(t[0]), dat: 'qua', moi: 0, nuoc: '', xa: 0, ram: 0, vo: 0, loi: [], cua: {} };
        for (const x of (phai || '').trim().split(/\s+/).filter(Boolean)) { const [k, c] = x.split('/'), t = c && Object.keys(CUA).find(z => bo(CUA[z]) === bo(c)); if (c && !t) sai(`không hiểu cửa "${c}"`); else if (c) o.cua[hoa(k)] = t; else if (!o.loi.includes(hoa(k))) o.loi.push(hoa(k)); }
        for (const x of p) {
          const so2 = /^(xa|ram|vo)(\d+)$/.exec(bo(x)); if (so2) { o[so2[1]] = +so2[2]; continue; }
          if (x[0] === '>') o.nuoc = hoa(x.slice(1)); else if (/^\d+$/.test(x)) o.moi = +x;
          else if (KHONG[bo(x)]) o.dat = KHONG[bo(x)]; else sai(`không hiểu "${x}"`);
        }
        if (m.o[o.id]) sai(`ô ${o.id} ghi hai lần`); else { m.o[o.id] = o; m.thu.push(o.id); }
      } else if (dau === 'kieu') {
        const k = bo(t[1]);
        if (k === 'dau') { m.kieu = 'dau'; m.than = ''; }
        else if (k === 'nuoi') { m.kieu = 'nuoi'; m.than = tim(THAN, t[2]); if (!m.than) { sai('nuôi phải có tên thân: Trườn, Vòm hoặc Lướt'); m.than = 'T'; } }
        else if (k === 'lon' || k === 'doi' || k === 'tang') { m.kieu = k; m.than = tim(THAN, t[2]); if (!m.than) { sai('tầng, lớn và dời phải có tên thân: Trườn, Vòm hoặc Lướt'); m.than = 'T'; } }
        else if (k === 'dan') { m.kieu = 'dan'; m.than = ''; }
        else if (k === 'the') { m.kieu = 'the'; m.gioi = so1(t[2]); m.dang = tim(DANG, t.slice(3).join(' ')); m.than = Object.keys(THAN).find(x => THAN[x].dang.includes(m.dang)) || ''; if (!m.dang) sai('thế phải có số mùa và tên dạng, ví dụ: kiểu thế 10 Mai Đá'); }
        else sai('kiểu là: đầu, nuôi, dời, tầng, lớn, đàn hoặc thế');
      } else if (dau === 'can') m.can = so1(t[1]); else if (dau === 'moc') m.moc = so1(t[1]);
      else if (dau === 'to') m.to = hoa(t[1]); else if (dau === 'tu') { m.tu = hoa(t[1]); if (t[2]) m.con = so1(t[2]) || 1; }
      else if (dau === 'nap') m.nap[hoa(t[1])] = bo(t[2]) === 'hoc' ? 'hoc' : 'tru'; else if (dau === 'trum') m.trum = hoa(t[1]); else if (dau === 'mui') m.mui = t.slice(1).map(Number).filter(Boolean);
      else if (dau === 'giap') m.giap = so1(t[1]);
      else if (dau === 'gap') { const [a, b, c] = t.slice(1).map(hoa); if (c) m.gap.add(a + ' ' + b + ' ' + c).add(c + ' ' + b + ' ' + a); else sai('gấp phải có ba ô: từ, qua, tới'); }
      else if (dau === 'quai' && bo(t[2]) === 'day') m.quai.push({ o: hoa(t[1]), loai: 'day', thuc: 0, ngu: 0 });
      else if (dau === 'quai') { const [a, b] = (t[2] || '0/0').split('/'); m.quai.push({ o: hoa(t[1]), loai: 'mut', thuc: +a || 0, ngu: +b || 0 }); }
      else if (dau === 'ca') { const [tr, ph] = d.split(':'), q = tr.trim().split(/\s+/), [a, b] = (q[3] || '').split('/'); m.ca.push({ vao: bo(q[1]) === 'vao' ? hoa(q[2]) : '', sau: bo(q[1]) === 'sau' ? hoa(q[2]) : '', mua: +a || 1, moi: +b || 9, duong: (ph || '').trim().split(/\s+/).filter(Boolean).map(x => { const [o, n] = x.split('/'); return { o: hoa(o), mau: +n || 3 }; }) }); }
      else sai(`không hiểu "${t[0]}"`);
    });
    for (const id of m.thu) for (const k of [...m.o[id].loi]) { if (!m.o[k]) { loi.push(`Ô ${id} nối tới ${k} nhưng chưa có ô ${k}`); m.o[id].loi = m.o[id].loi.filter(x => x !== k); } else if (!m.o[k].loi.includes(id)) m.o[k].loi.push(id); }
    for (const id of m.thu) for (const k in m.o[id].cua) { if (!m.o[k]) { loi.push(`Ô ${id} có cửa sang ${k} nhưng chưa có ô ${k}`); delete m.o[id].cua[k]; } else { if (m.o[k].cua[id] && m.o[k].cua[id] !== m.o[id].cua[k]) loi.push(`Cửa giữa ${id} và ${k} ghi hai kiểu`); m.o[k].cua[id] = m.o[id].cua[k]; } }
    for (const id of m.thu) { const n = m.o[id].nuoc; if (n && !m.o[id].loi.includes(n)) { loi.push(`Nước ở ${id} chảy sang ${n} nhưng hai ô không có lối nối`); m.o[id].nuoc = ''; } }
    m.quai = m.quai.filter(q => m.o[q.o] || (loi.push(`Quái đứng ở ${q.o} nhưng chưa có ô đó`), false));
    m.quai = m.quai.filter((q, i) => m.quai.findIndex(x => x.o === q.o) === i);
    m.ca = m.ca.filter(c => (m.o[c.vao || c.sau] && c.duong.length && c.duong.every(x => m.o[x.o])) || (loi.push('Dòng cá có ô chưa vẽ'), false));
    if (!m.o[m.to]) loi.push('Chưa có tổ'); if (!m.o[m.tu]) loi.push('Chưa có chỗ xuất phát');
    for (const g of m.gap) if (g.split(' ').some(x => !m.o[x])) { loi.push(`Cua gấp ${g} có ô chưa vẽ`); m.gap.delete(g); }
    if (m.trum && !m.o[m.trum]) loi.push(`Trùm nằm ở ${m.trum} nhưng chưa có ô đó`); for (const id in m.nap) if (!m.o[id]) { loi.push(`Chỗ nấp ${id} nhưng chưa có ô đó`); delete m.nap[id]; }
    if (m.kieu === 'dan') m.yen = [...new Set([m.tu, m.to, ...Object.keys(m.nap)])];
    m.loi = loi; m.xa = lap(m);
    return m;
  }
  function viet(m) {
    const r = ['# ' + m.ten];
    r.push(m.kieu === 'dau' ? 'kiểu đầu' : m.kieu === 'dan' ? 'kiểu đàn' : KIEU[m.kieu] ? `kiểu ${KIEU[m.kieu]} ` + (THAN[m.than] ? THAN[m.than].ten : '') : `kiểu thế ${m.gioi} ${m.dang ? DANG[m.dang].ten : ''}`.trim());
    r.push('cần ' + m.can, 'mọc ' + m.moc, 'tổ ' + m.to, 'từ ' + m.tu + (m.con > 1 ? ' ' + m.con : ''));
    if (m.giap) r.push('giáp ' + m.giap); if (m.mui.length) r.push('mùi ' + m.mui.join(' ')); if (m.trum) r.push('trùm ' + m.trum); for (const id in m.nap) r.push(`nấp ${id} ${m.nap[id] === 'hoc' ? 'hốc' : 'trú'}`);
    for (const id of m.thu) { const o = m.o[id]; r.push([id, DAT[o.dat][0], o.moi || '', o.xa ? 'xa' + o.xa : '', o.ram ? 'rậm' + o.ram : '', o.vo ? 'vỏ' + o.vo : '', o.nuoc ? '>' + o.nuoc : '', ':', ...o.loi, ...Object.keys(o.cua).map(k => k + '/' + CUA[o.cua[k]])].filter(x => x !== '').join(' ')); }
    for (const q of m.quai) r.push('quái ' + q.o + (q.loai === 'day' ? ' dây' : q.ngu ? ` ${q.thuc}/${q.ngu}` : ''));
    for (const g of m.gap) if (g < g.split(' ').reverse().join(' ')) r.push('gấp ' + g);
    for (const c of m.ca) r.push(`cá ${c.vao ? 'vào ' + c.vao : `sau ${c.sau} ${c.mua}/${c.moi}`} : ${c.duong.map(x => x.o + '/' + x.mau).join(' ')}`);
    return r.join('\n');
  }
  const yen = (m, o) => m.yen ? m.yen.includes(o) : o === m.to; // chỗ quái không vào được. Map đi một nhóm thì chỉ có tổ
  const khoa = (m, id) => m.o[id].dat === 'khoa';
  function _do(m, tu) { const f = { [tu]: 0 }, q = [tu]; while (q.length) { const h = q.shift(); if (khoa(m, h)) continue; for (const k of m.o[h].loi) if (!(k in f)) { f[k] = f[h] + 1; q.push(k); } } return f; }
  const lap = m => Object.fromEntries(m.thu.map(id => [id, _do(m, id)])); // bảng quãng cách giữa mọi cặp ô
  // Quãng cách của riêng một thân, tính cả cửa của nó. Quái thì dùng bảng ở trên vì không qua được cửa.
  function lapRieng(m, t) { const n = { ...m, o: Object.fromEntries(m.thu.map(id => [id, { ...m.o[id], loi: [...m.o[id].loi, ...Object.keys(m.o[id].cua).filter(k => m.o[id].cua[k] === t)] }])) }; return lap(n); }
  const xa = (m, a, b) => m.xa[a][b] ?? 99;
  function duong(m, a, b) { const r = []; let h = a; while (h !== b) { const k = m.o[h].loi.find(x => xa(m, x, b) < xa(m, h, b)); if (!k) return []; r.push(k); h = k; } return r; }

  // Kiểu nuôi: biển đếm nhóm còn thiếu bao nhiêu phần ăn rồi mới sinh mồi, ở ô ngẫu nhiên (D-090). Chép từ game/systems/food.gd.
  // hang: một nhóm nhiều nhất mấy con ở Vùng 1. du: đầu chuyến rải dư mấy con. day: một ô nhiều nhất mấy con. chua: chưa lên dạng thì chừa mấy con.
  const dongNhat = m => tre(m) ? SO.dong : SO.hang;
  const xuc = (s, k) => { let n = s.hat % 99991 * 131 + s.mua * 31 + k * 7 + 1; for (let i = 0; i < 3; i++) n = (n * 48271 + 11) % 2147483647; return Math.floor(n / 256); };
  const thieuAn = s => Math.max(Math.max(0, (SO.hang - s.con) * SO.tach - s.an), s.dang ? 0 : SO.chua);
  const mocDuoc = (m, s, rieng) => m.thu.filter(o => { const t = thanCua(m.o[o].dat); return t && (!rieng || t === m.than) && s.moi[o] < SO.day && !(conMua(s) && s.at === o) && !quaio(s, o) && !(s.noc.get(o) > 0); });
  const tha = (s, ds, k) => { if (ds.length) s.moi[ds[xuc(s, k) % ds.length]]++; };
  function rai(m, s) { for (const o of m.thu) s.moi[o] = 0; const nha = THAN[m.than].dat, n = thieuAn(s) + SO.du; for (let i = 0; i < n; i++) tha(s, i < nha.length ? mocDuoc(m, s, true).filter(o => m.o[o].dat === nha[i]) : mocDuoc(m, s, false), i); }
  function mocThem(m, s) { if (m.thu.reduce((a, o) => a + s.moi[o], 0) >= thieuAn(s)) return; const tro = !m.thu.some(o => s.moi[o] > 0 && thanCua(m.o[o].dat) === m.than), ds = mocDuoc(m, s, tro); tha(s, ds.length ? ds : mocDuoc(m, s, false), 0); }
  function dau(m, dang, hat = 7) {
    const s = { mua: 0, at: m.tu, con: m.con, an: 0, yen: m.tu, nha: false, dan: m.kieu !== 'dau', ke: 0, than: '', dang: m.kieu === 'the' ? m.dang : '', ngam: m.kieu === 'the' ? m.dang : '', met: 0,
      song: {}, swims: 0, in_blood: 0, still: 0, lurk: 0, near: 0, xong: [], giap: m.giap, moi: {}, anmua: new Map(), mau: new Map(), noc: new Map(), bit: [], bay: [], quai: [], ca: null, thay: {}, ve: false, thua: false };
    s.bac = false; s.vua = 99; s.go = 0; // bậc hai chưa, đã ở ô này mấy mùa, đã cạy vỏ mấy mùa
    if (tre(m)) { s.than = m.than; s.dang = s.ngam = THAN[m.than].dang.includes(dang) ? dang : THAN[m.than].dang[0]; }
    for (const id of m.thu) s.moi[id] = m.o[id].moi; s.hat = hat;
    m.quai.forEach(q => { if (q.loai === 'day') { s.quai.push({ loai: 'day', nha: q.o, at: q.o, long: 'canh', kien: 0, nghi: 0, thuc: 0, ngu: 0, up: 0 }); return; } const nghi = nuoi(m) ? (s.dang ? q.ngu : SO.xa) : 0; s.quai.push({ loai: 'mut', nha: q.o, at: q.o, long: nghi > 0 ? 'no' : 'canh', kien: 0, nghi, thuc: q.thuc, ngu: q.ngu, up: 0 }); });
    if (m.kieu === 'nuoi') rai(m, s);
    return s;
  }
  function chep(s) { return { ...s, song: { ...s.song }, xong: [...s.xong], moi: { ...s.moi }, anmua: new Map(s.anmua), mau: new Map(s.mau), noc: new Map(s.noc), bit: [...s.bit], bay: [...s.bay], quai: s.quai.map(q => ({ ...q })), ca: s.ca && { ...s.ca }, thay: { ...s.thay } }; }
  const doi = q => q && q.long !== 'no' && q.long !== 'ket';
  const chan = q => doi(q) && q.loai !== 'day'; // Dây Thắt nấp trong lá, bơi ngang qua nó thì được
  const quaio = (s, o) => s.quai.find(q => q.at === o);
  const san = s => s.dang !== '' && s.dan && s.met === 0;
  const hai = m => m.kieu === 'lon' || m.kieu === 'tang', tre = m => hai(m) || m.kieu === 'doi', nuoi = m => m.kieu === 'nuoi' || tre(m);
  const co = (m, s) => tre(m) ? CHISO[s.dang] : null; // chỉ số của nhóm, map đầu thì không dùng
  // Mấy mùa mới qua được một ô: quãng xa đọ Tốc độ, rừng rậm đọ Lý trí
  const ket = (m, s, id) => { const c = co(m, s), o = m.o[id]; return c ? Math.max(o.xa ? may(c.toc, o.xa) : 1, o.ram ? may(c.ly, o.ram) : 1) : 1; };
  const bua = (m, s) => { const c = co(m, s); return c ? 2 * may(c.sinh, DE) : SO.tach; };
  const du = (m, s) => m.kieu === 'doi' || s.con >= m.can && (!hai(m) || s.bac) && (m.kieu !== 'nuoi' || (s.dang !== '' && s.dan));
  const thanCua = dat => DAT[dat][1];
  const conMua = s => s.con > 0 && !s.nha;

  const gapKhuc = (m, a, b, c) => m.gap.has(a + ' ' + b + ' ' + c); // khúc cua từ 85 độ trở lên, đang lao thì không bẻ kịp (D-098)
  function lao(m, s, dich) { // Mũi Lao: qua ô nào để tới ô cách hai ô
    let f = ''; if (dich === s.at || m.o[s.at].loi.includes(dich) || !(s.dang === 'ML' && san(s))) return f;
    for (const g of m.o[s.at].loi) if (m.o[g].loi.includes(dich) && !khoa(m, g) && !m.o[g].ram && !gapKhuc(m, s.at, g, dich)) { f = g; if (!chan(quaio(s, g))) return g; }
    return f;
  }
  // Vì sao không đi được, rỗng là được
  function can(m, s, dich) {
    if (dich === CHIEU) return s.dang && s.dang !== 'ML' && san(s) ? '' : 'chiêu chưa sẵn';
    if (dich === s.at) return '';
    if (s.vua < ket(m, s, s.at)) return 'còn kẹt giữa ô';
    const c = m.o[s.at].cua[dich];
    if (c && !m.o[s.at].loi.includes(dich)) { if (c !== s.than) return `cửa ${CUA[c]} chỉ ${THAN[c].ten} qua được`; if (!san(s)) return 'chiêu chưa sẵn'; }
    else if (!m.o[s.at].loi.includes(dich) && lao(m, s, dich) === '') return 'không có lối';
    if (khoa(m, dich)) return 'ô khóa';
    if (dich === m.to && !nuoi(m) && !du(m, s)) return 'chưa đủ con để về';
    return chan(quaio(s, dich)) ? 'có quái đang thức' : '';
  }
  function nuocDi(m, s) { const r = [s.at, ...m.o[s.at].loi]; for (const k in m.o[s.at].cua) if (!r.includes(k)) r.push(k); if (s.dang === 'ML' && san(s)) for (const id of m.thu) if (!r.includes(id) && lao(m, s, id)) r.push(id); if (s.dang && s.dang !== 'ML') r.push(CHIEU); return r.filter(x => can(m, s, x) === ''); }
  const de = (v, o, n) => v.set(o, Math.min((v.get(o) || 0) + n, SO.tran));
  const viecCon = (s, d) => { d = d || nham(s); return !d || s.xong.includes(d) ? 0 : Math.max(0, DANG[d].can - s[DANG[d].viec]); };
  function nham(s) { if (s.ngam) return s.ngam; let b = ''; if (s.than) for (const d of THAN[s.than].dang) if (!b || Math.max(0, DANG[d].can - s[DANG[d].viec]) < Math.max(0, DANG[b].can - s[DANG[b].viec])) b = d; return b; }
  function chon(s, d) { if (!s.dang && s.than && THAN[s.than].dang.includes(d)) { s.ngam = d; return true; } return false; }

  // Một mùa. Sửa thẳng trên s, trả về các chuyện đã xảy ra.
  function di(m, s, lenh) {
    const r = []; if (s.ve || s.thua || can(m, s, lenh) !== '') return r;
    s.mua++; s.bit = []; s.bay = []; const tu = s.at, dich = lenh === CHIEU ? s.at : lenh;
    const cua = m.o[tu].loi.includes(dich) ? '' : m.o[tu].cua[dich] || '', qua = cua ? '' : lao(m, s, dich); if (qua || cua) s.met = SO.nghi + 1; s.at = dich; r.push(['di', tu, dich, qua, cua]); if (tu !== dich) { s.vua = 1; s.go = 0; } else s.vua++;
    _an(m, s, r);
    if (m.kieu === 'nuoi' && dich !== m.to) { const g = _song(m, s, tu !== dich); if (g) r.push(['viec', g]); }
    if (lenh === CHIEU) { s.met = SO.nghi + 1; if (s.dang === 'RX') s.mau.delete(s.at); if (s.dang === 'MD') s.bit.push(s.at); if (s.dang === 'HC') s.bay.push(s.at); if (s.dang === 'HN') de(s.noc, s.at, SO.noc); r.push(['chieu', DANG[s.dang].chieu]); }
    _ca(m, s, r);
    for (const q of s.quai) _san(m, s, q, tu, r);
    _troi(m, s, 'mau'); _nocTroi(m, s, r);
    if (m.kieu === 'nuoi') mocThem(m, s); else for (const [o, mua] of s.anmua) if (s.moi[o] < m.o[o].moi && s.mua - mua >= m.moc) { s.moi[o]++; s.anmua.set(o, s.mua); }
    if (s.ke > 0 && s.con > 0 && --s.ke === 0) { s.dan = true; r.push(['kethua']); }
    s.met = Math.max(0, s.met - 1);
    if (s.con > 0 && !s.dang) {
      if (!s.than) { for (const k of Object.keys(s.song)) { const t = thanCua(k); if (!s.than && THAN[t].dat.every(x => s.song[x] >= 1)) { s.than = t; r.push(['than', t]); } } }
      else if (s.dan && s.ngam && viecCon(s) === 0) { s.dang = s.ngam; r.push(['dang', s.dang]); de(s.mau, s.at, SO.lot); for (const q of s.quai) if (q.long === 'no') { q.long = 'canh'; q.nghi = 0; q.up = 0; r.push(['thuc', q.at]); } }
    }
    if (conMua(s)) { if (s.at === m.to && du(m, s)) { s.nha = true; r.push(['ve']); } else if (!quaio(s, s.at)) s.yen = s.at; }
    if (!conMua(s)) { s.thua = s.con <= 0; s.ve = !s.thua; }
    if (m.kieu === 'the' && !s.ve) s.thua = r.some(x => x[0] === 'can') || s.mua >= m.gioi;
    return r;
  }
  function _an(m, s, r) {
    const o = s.at; if ((s.moi[o] || 0) <= 0 || (s.noc.get(o) || 0) > 0) return;
    if (co(m, s) && m.o[o].vo && ++s.go < may(co(m, s).cong, m.o[o].vo)) { r.push(['cay', o]); return; } s.go = 0;
    s.moi[o]--; s.anmua.set(o, s.mua);
    if (hai(m) && thanCua(m.o[o].dat) === s.than && !s.bac) { s.song[m.o[o].dat] = 1; if (THAN[s.than].dat.every(x => s.song[x])) { s.bac = true; r.push(['bac', s.dang]); } } const no = s.con >= dongNhat(m) && !tre(m); s.an = no ? 0 : s.an + 1 + (s.than && thanCua(m.o[o].dat) === s.than ? 1 : 0); de(s.mau, o, SO.mau); r.push(['an', o]);
    const b = bua(m, s); if (s.an >= b && s.con < dongNhat(m)) { s.an -= b; s.con++; if (s.con >= dongNhat(m) && !tre(m)) s.an = 0; r.push(['tach', s.con]); }
  }
  function _song(m, s, roi) {
    const dat = m.o[s.at].dat, t = thanCua(dat);
    if (!s.than) { if (t !== m.than) return ''; const c = s.song[dat] || 0; s.song[dat] = c + 1; return c < 1 ? 'than' : ''; }
    const truoc = s.ngam ? viecCon(s, s.ngam) : 0, nam = !roi && t === s.than;
    s.swims = roi ? s.swims + 1 : 0; s.still = nam ? s.still + 1 : 0; s.lurk = nam ? s.lurk + 1 : 0;
    s.in_blood += (s.mau.get(s.at) || 0) > 0 ? 1 : 0; s.near += m.o[s.at].loi.some(k => quaio(s, k)) ? 1 : 0;
    for (const d of THAN[s.than].dang) if (viecCon(s, d) === 0 && !s.xong.includes(d)) s.xong.push(d);
    const sau = s.ngam ? viecCon(s, s.ngam) : 0; return sau === truoc ? '' : sau < truoc ? 'dung' : 'dut';
  }
  function _ca(m, s, r) {
    if (!s.ca) for (let i = 0; i < m.ca.length; i++) {
      const c = m.ca[i]; let den;
      if (c.vao) den = s.at === c.vao && conMua(s) && !('c' + i in s.thay);
      else { if (s.at === c.sau && conMua(s) && !(c.sau in s.thay)) s.thay[c.sau] = s.mua; const t = s.mua - s.thay[c.sau]; den = c.sau in s.thay && t >= c.mua && (t - c.mua) % c.moi === 0; }
      if (den) { s.thay['c' + i] = s.mua; s.ca = { i, b: -1 }; break; }
    }
    if (!s.ca) return; const c = m.ca[s.ca.i], b = ++s.ca.b, cuoi = b === c.duong.length - 1; de(s.mau, c.duong[b].o, c.duong[b].mau); r.push(['ca', c.duong[b].o]);
    if (cuoi) { s.thay['ca@' + c.duong[b].o] = s.mua; s.ca = null; }
  }
  const nguoi = (s, o) => s.cho ? s.cho.includes(o) : conMua(s) && s.at === o; // cho: nhiều đoàn thì là các ô đang có người
  const chiem = (s, q, o) => { const k = quaio(s, o); return !!k && k !== q; };
  // Nọc ở đúng ô của bầy, mà nó còn cựa quậy được (D-097)
  const dinhNoc = (s, q) => q.loai !== 'day' && q.long !== 'ket' && (s.noc.get(q.at) || 0) > 0;
  // Run lên rồi chạy hai ô, tránh phía nọc tới. Hết đường thì co rúm, mùa đó không cắn. nguon rỗng là nọc thả ngay trên đầu nó.
  function _hoang(m, s, q, nguon) {
    const mo = k => !(khoa(m, k) || yen(m, k) || s.bit.includes(k) || (s.noc.get(k) || 0) > 0 || chiem(s, q, k) || nguoi(s, k)); let nhat = [], diem = -1;
    for (const a of m.o[q.at].loi) {
      if (a === nguon || !mo(a)) continue;
      for (const w of [[a], ...m.o[a].loi.filter(b => b !== q.at && b !== nguon && mo(b)).map(b => [a, b])]) { const c = w[w.length - 1], d = w.length * 100 + (c === m.o[q.at].nuoc ? 0 : 10) + (nguon ? xa(m, nguon, c) : 0); if (d > diem) { diem = d; nhat = w; } }
    }
    if (!nhat.length) { q.long = 'ket'; q.nghi = nguon ? 2 : 1; return nhat; }
    q.at = nhat[nhat.length - 1]; q.long = 'tim'; q.nghi = 0; q.up = 0; q.kien = SO.tim; return nhat;
  }
  // Nọc trôi một chặng, chạm tới bầy nào thì bầy đó chạy ngay trong mùa
  function _nocTroi(m, s, r) {
    const toi = [...s.noc].filter(([, n]) => n > 1).map(([o]) => { const t = m.o[o].nuoc; return [o, s.bit.includes(o) || s.bit.includes(t) ? o : t]; }); _troi(m, s, 'noc');
    for (const [o, t] of toi) for (const q of s.quai) if (t && q.at === t && dinhNoc(s, q)) { _hoang(m, s, q, o); r.push(['hoang', t, q.at]); }
  }
  function _di1(m, s, q) { // một mùa của một bầy, trả về đường đã đi
    if (!doi(q)) { if (--q.nghi <= 0) { q.long = 've'; q.up = 0; } return []; }
    q.up++; let nhat = '';
    for (const [o, n] of s.mau) { if (khoa(m, o) || yen(m, o)) continue; const x = xa(m, q.at, o); if (x > SO.tam) continue; if (!nhat || n > s.mau.get(nhat) || (n === s.mau.get(nhat) && x < xa(m, q.at, nhat))) nhat = o; }
    if (nhat) { q.long = 'theo'; q.kien = SO.tim; return _buoc(m, s, q, nhat); }
    if (q.at === q.nha) { q.long = 'canh'; if (q.ngu > 0 && q.up >= q.thuc) { q.long = 'no'; q.nghi = q.ngu; } return []; }
    if (q.kien > 0) { q.kien--; q.long = 'tim'; return []; }
    q.long = 've'; return _buoc(m, s, q, q.nha);
  }
  function _buoc(m, s, q, dich) {
    const r = []; for (const k of duong(m, q.at, dich)) { if (r.length >= SO.toc || yen(m, k) || chiem(s, q, k) || (s.noc.get(k) || 0) > 0) break; if (s.bit.includes(k)) { q.long = 'ket'; q.nghi = SO.choang; break; } r.push(k); q.at = k; if (nguoi(s, k)) break; }
    return r;
  }
  function _day(m, s, q, tu, r) { // Dây Thắt không rời chỗ. Nó quấn chậm: ai ở sát nó sang mùa thứ hai thì bị siết.
    if ((s.noc.get(q.at) || 0) > 0) { q.long = 'no'; q.nghi = SO.choang; return; }
    if (q.long === 'no') { if (--q.nghi <= 0) { q.long = 'canh'; q.nghi = 0; } return; }
    if (!conMua(s) || tu !== s.at || s.at === m.to || s.bit.includes(s.at) || !(s.at === q.at || m.o[q.at].loi.includes(s.at))) return;
    q.long = 'no'; q.nghi = SO.no; _mat(m, s, q, r, s.at);
  }
  // Mất bao nhiêu con: Công của nó đọ Thủ của mình. Né quá nửa Lý trí của nó thì trượt.
  function _mat(m, s, q, r, ve) {
    const c = co(m, s), k = QUAI[q.loai], truot = c && c.ne >= k.ly, do_ = !truot && s.giap > 0;
    const mat = truot || do_ ? 0 : c ? Math.max(1, Math.floor(s.con * k.cong / (k.cong + c.thu))) : Math.ceil(s.con / 2), che = truot || do_ || s.con >= SO.che;
    if (do_) s.giap--; s.con -= mat; if (!che && s.dan) { s.dan = false; s.ke = s.con > 0 ? SO.ke + 1 : 0; }
    r.push(['can', q.at, mat, ve]);
  }
  function _san(m, s, q, tu, r) {
    if (q.loai === 'day') { _day(m, s, q, tu, r); return; }
    if (dinhNoc(s, q)) { const t = q.at; _hoang(m, s, q, ''); r.push(['hoang', t, q.at]); return; }
    const a = q.at, d = _di1(m, s, q); if (d.length) r.push(['quai', a, q.at]);
    if (s.thay['ca@' + q.at] === s.mua) { q.long = 'no'; q.nghi = SO.xa; r.push(['anca', q.at]); return; }
    if (!nguoi(s, q.at) || !doi(q)) return;
    if (s.bay.includes(q.at)) { q.long = 'ket'; q.nghi = SO.bay; r.push(['bay', q.at]); return; }
    q.long = 'no'; q.nghi = SO.no; const trong = o => o !== q.at && !quaio(s, o); let ve = '';
    if (trong(tu)) ve = tu; else if (trong(s.yen)) ve = s.yen; else if (m.kieu === 'dau') ve = m.tu;
    else { ve = trong(m.tu) ? m.tu : ''; for (const o of m.thu) if (o !== m.to && !khoa(m, o) && trong(o) && (!ve || xa(m, q.at, o) < xa(m, q.at, ve))) ve = o; ve = ve || m.tu; }
    _mat(m, s, q, r, ve); if (ve !== s.at) { s.vua = 1; s.go = 0; } s.at = ve; if (s.con <= 0 && m.kieu === 'dau') { s.con = 1; s.an = 0; r.push(['lai', ve]); }
  }
  function _troi(m, s, loai) {
    const sau = new Map(); for (const [o, n] of s[loai]) { let t = m.o[o].nuoc; if (s.bit.includes(o) || s.bit.includes(t)) t = o; if (t && n > 1) sau.set(t, Math.max(sau.get(t) || 0, n - 1)); } s[loai] = sau;
  }
  // Máy tự đi: tìm đường ít mùa nhất mà không bị cắn (A*). dang là dạng muốn lên. Trả về {duong, thu} hoặc {duong: null}.
  function giai(m, dang, toi = 200000, dauvao, chiu = false) { // chiu: chịu mất con, miễn là còn về được
    const v0 = dauvao ? chep(dauvao) : dau(m, dang), ke = [], thay = new Set(); let thu = 0;
    if (v0.than && !v0.ngam && dang) chon(v0, dang);
    const noi = nuoi(m) ? THAN[m.than].dat.map(d => m.thu.filter(o => m.o[o].dat === d)) : [];
    const gan = (a, ds) => Math.min(99, ...ds.map(o => xa(m, a, o)));
    const cua = m.thu.some(o => Object.keys(m.o[o].cua).length), bang = cua && lapRieng(m, m.than), rieng = (a, b) => cua ? bang[a][b] ?? 99 : xa(m, a, b);
    const uoc = s => { // số mùa ít nhất còn phải đi, không bao giờ đoán quá
      let h = rieng(s.at, m.to);
      if (m.kieu === 'nuoi') {
        const thieu = noi.filter((_, i) => !s.than && !(s.song[THAN[m.than].dat[i]] >= 1));
        for (const ds of thieu) h = Math.max(h, Math.min(...ds.map(o => Math.max(1, xa(m, s.at, o)) + xa(m, o, m.to))));
        if (!s.than) h = Math.max(h, thieu.length + 1); else if (!s.dang) h = Math.max(h, viecCon(s, dang || undefined) + (s.at === m.to ? 0 : 0));
      }
      if (hai(m) && !s.bac) for (const ds of noi.filter((_, i) => !s.song[THAN[m.than].dat[i]])) h = Math.max(h, Math.min(...ds.map(o => Math.max(1, rieng(s.at, o)) + rieng(o, m.to))));
      if (m.kieu === 'doi') return rieng(s.at, m.to); const can_ = Math.max(0, (m.can - s.con) * bua(m, s) - s.an); return Math.max(h, Math.ceil(can_ / (nuoi(m) ? 2 : 1)));
    };
    const ma = s => [s.at, s.con, s.an, s.dan, s.ke, s.than, s.dang, s.met, s.giap, tre(m) ? [s.bac, Object.keys(s.song), Math.min(s.vua, 6), s.go] : '', s.dang ? '' : [Object.keys(s.song), s.xong, Math.min(s.swims, 3), Math.min(s.in_blood, 2), Math.min(s.still, 3), Math.min(s.near, 2)], m.kieu === 'nuoi' ? s.mua + '~' + m.thu.map(o => s.moi[o]).join('') : m.thu.map(o => m.o[o].moi ? s.moi[o] + (s.moi[o] < m.o[o].moi ? '/' + Math.min(m.moc, s.mua - s.anmua.get(o)) : '') : '').join(''), [...s.mau].sort(), [...s.noc].sort(), s.quai.map(q => [q.at, q.long, q.kien, q.nghi, q.up % 50]), s.ca && [s.ca.i, s.ca.b], m.ca.length ? Object.entries(s.thay).map(([k, x]) => k + (s.mua - x)) : '', m.kieu === 'the' ? s.mua : ''].join(';');
    const them = (s, d) => { const f = d.length + uoc(s); (ke[f] || (ke[f] = [])).push([s, d]); };
    them(v0, []); 
    for (let f = 0; f < ke.length; f++) while (ke[f] && ke[f].length) {
      const [s, d] = ke[f].pop(), k = ma(s); if (thay.has(k)) continue; thay.add(k); if (++thu > toi) return { duong: null, thu, het: false };
      if (d.length > 60) continue;
      for (const n of nuocDi(m, s)) { const t = chep(s), r = di(m, t, n); if ((!chiu && r.some(x => x[0] === 'can')) || t.thua) continue; if (t.than && !t.ngam && !t.dang) chon(t, dang || THAN[t.than].dang[0]); const e = [...d, n]; if (t.ve) return { duong: e, thu }; them(t, e); }
    }
    return { duong: null, thu, het: true };
  }
  return { rai, quaiDi: _di1, troi: _troi, nocTroi: _nocTroi, hoang: _hoang, dinhNoc, gapKhuc, yen, de, quaio, TEN, CUA, hai, lapRieng, giai, lap, CHISO, QUAI, may, ket, bua, tre, nuoi, DAT, THAN, DANG, SO, CHIEU, doc, viet, dau, chep, can, di, nuocDi, chon, viecCon, nham, doi, du, xa, khoa, thanCua };
})();
if (typeof module !== 'undefined') module.exports = Luat;
