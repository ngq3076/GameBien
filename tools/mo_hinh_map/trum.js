// Tính một trận trùm thắng được bao nhiêu phần trăm, không cần đánh thử trận nào.
//
// Trận là một xích Markov: thế trận chỉ gồm Máu mỗi nhóm, Máu của trùm và đòn vừa ra. Mỗi nhịp, xác suất ở từng thế
// chảy sang các thế kế theo luật trận (game/systems/boss_battle.gd, cover.gd). Chảy hết số nhịp thì phần đã đọng ở
// "trùm gục" là xác suất thắng. Máu được chia thành nấc nhỏ, đó là chỗ duy nhất làm tròn.
var Trum = (function () {
  const phan = (a, b) => a + b > 0 ? a / (a + b) : 1; // phần được = số mình ÷ (số mình + số nó)
  const NUA = 2; // mỗi con chia làm hai nấc Máu

  // du: {boss, stats, formations} là ba file dữ liệu của game. doi: ba mã dạng theo chỗ đứng. p: đáp đúng bao nhiêu phần.
  function boi(du, hinh, don, cho, than, kin, toc) { // cover.gd, at()
    const f = du.formations.shapes[hinh], d = du.boss.moves[don], dung = than === du.boss.orders[d.answer]; let x;
    if (d.row === 'all') x = f.middle < 0 ? f.swim * 0.7 : cho === f.middle ? 0 : f.swim;
    else { const a = Math.min(...f.rank), b = Math.max(...f.rank); x = a === b ? f.swim : f.swim * Math.abs(f.rank[cho] - (d.row === 'front' ? a : b)); }
    if (!dung && than !== d.stand_in) return { phan: 0 };
    return { phan: (x > 0 ? phan(du.so[kin].speed, x * toc / 6) : 1) * (dung ? 1 : du.boss.half), dung, gan: x === 0 };
  }
  function sua(du) { const so = {}; for (const k in du.stats.kins) so[k] = Object.fromEntries(du.stats.order.map((x, i) => [x, du.stats.kins[k][i]])); return { ...du, so }; }
  // Đòn kế ra gì khi vừa ra đòn này: túi đòn xáo rồi rút dần, không ra hai lần liền. Tính đúng trên túi, rồi lấy trung bình.
  function tui(du) {
    const ten = Object.keys(du.boss.moves), day = ten.map(x => du.boss.moves[x].often), n = ten.length; let P = new Map([['-1|' + day.join(), 1]]);
    const M = ten.map(() => new Array(n).fill(0)), dau = new Array(n).fill(0);
    for (let t = 0; t < 40; t++) { const S = new Map(); for (const [k, w] of P) { const [c, r] = k.split('|'), cu = +c; let b = r.split(',').map(Number); if (!b.some((x, i) => x && i !== cu)) b = [...day]; const mo = b.reduce((s, x, i) => s + (i !== cu ? x : 0), 0); b.forEach((x, i) => { if (!x || i === cu) return; const q = w * x / mo, z = [...b]; z[i]--; if (cu < 0) dau[i] += q; else M[cu][i] += q; const kk = i + '|' + z.join(); S.set(kk, (S.get(kk) || 0) + q); }); } P = S; }
    M.forEach(h => { const s = h.reduce((a, b) => a + b, 0); h.forEach((x, i) => h[i] = x / s); }); return { ten, dau, M };
  }
  const THAN = { bone_root: 'crawler', sand_maw: 'crawler', stone_shell: 'dome', venom_bloom: 'dome', lance_fin: 'glider' };

  function mot(du, hinh, doi, song, don, lenh, dien, quen = '') { // một nhịp, trung bình: trùm mất bao nhiêu, mỗi nhóm mất bao nhiêu
    const b = du.boss, f = du.formations.shapes[hinh], no = { ...du.stats.foes[du.trum || 'swallower'] }, d = b.moves[don]; if (dien) Object.assign(no, no.rage);
    const than = doi.map(k => THAN[k]), goi = o => { let z = 0; doi.forEach((k, i) => { if (song[i] > 0 && than[i] === b.orders[o]) z = Math.max(z, boi(du, hinh, don, i, than[i], k, no.speed).phan * (b.orders[quen] === than[i] ? b.guessed[1] : 1)); }); return z; };
    let san = 0; doi.forEach((k, i) => { if (song[i] > 0 && b.orders[quen] !== than[i]) { const x = boi(du, hinh, don, i, than[i], k, no.speed); if (x.dung && x.gan) san = b.own; } });
    const co = o => doi.some((k, i) => song[i] > 0 && than[i] === b.orders[o]); let ph = Math.max(lenh ? goi(lenh) : 0, san);
    let luc = 0, doc = 0; doi.forEach((k, i) => { if (!song[i]) return; let x = song[i] * phan(du.so[k].attack, no.armor) * f.deal[i]; if (k === 'sand_maw' && ph >= 0.8) x *= b.pounce; luc += x; if (k === 'venom_bloom') doc = b.sting[0] + b.sting[1] * ph; });
    const danh = lenh ? luc * b.force * (b.clumsy + b.opening * ph) + doc : 0;
    const con = [0, 1, 2].filter(i => song[i] > 0), hang = con.map(i => f.rank[i]), trung = d.row === 'all' ? con : con.filter(i => f.rank[i] === (d.row === 'front' ? Math.min(...hang) : Math.max(...hang)));
    const mat = [0, 0, 0], luc2 = d.power * f.taken[d.kind] * (1 - b.blunt * ph) / (d.row === 'all' ? 1 : trung.length);
    for (const i of trung) mat[i] = luc2 * (1 - phan(du.so[doi[i]].armor, no.attack)) * (1 - phan(du.so[doi[i]].dodge, no.reason));
    if (d.swallow) { let nuot = Math.max(0, d.swallow + f.swallow) * (1 - ph); const c = trung.map(i => [i, song[i]]); while (nuot > 0.001 && c.length) { c.sort((x, y) => y[1] - x[1]); const x = Math.min(1, nuot); mat[c[0][0]] += x * b.cell * (1 - phan(du.so[doi[c[0][0]]].dodge, no.reason)); c[0][1] -= x; nuot -= x; } }
    return { danh, mat, ph, co, goi };
  }
  function tinh(du0, doi, hinh, con, p, nac = 40) {
    const du = sua(du0), b = du.boss, T = tui(du), n = con * NUA, W = n + 1, H = Math.ceil(b.health / nac), D = H + 1, K = T.ten.length, no = du.stats.foes[du.trum || 'swallower'], w = b.cell / NUA, dien = no.rage ? Math.floor(no.rage.below * H) : 0;
    const o = (x, y, z) => ((x * W + y) * W + z) * D, CO = W * W * W * D, ly = doi.reduce((s, k) => s + du.so[k].reason, 0) / 3, vo = 100 / (b.morale_loss * (1 - phan(ly, no.reason)));
    const con_ = u => u === n ? con : u % NUA ? Math.ceil(u / NUA) : u / NUA + (u ? 0.5 : 0), sinh = doi.map(k => phan(du.so[k].brood, b.birth)), nho = new Map(), buoc = [W * W * D, W * D, D];
    // Với từng lệnh có thể ra: xác suất ra lệnh đó, trùm mất bao nhiêu, mỗi nhóm mất bao nhiêu
    // Nó đoán ra khi một lệnh được gọi mấy nhịp liền, nên nhớ thêm lệnh vừa gọi và đã gọi liền chưa. Đủ ba thân mà đọc
    // đúng đòn thì không gặp, nên chỉ đội thiếu thân mới phải nhớ, cho nhanh.
    const lenh = Object.keys(b.orders), nhoDai = new Set(doi.map(k => THAN[k])).size < 3, G = nhoDai ? 1 + lenh.length * 2 : 1, sau = (g, x) => { if (!nhoDai || !x) return 0; const i = lenh.indexOf(x); return g === 1 + i || g === 1 + i + lenh.length ? 1 + i + lenh.length : 1 + i; };
    const ra = (song, k, gian, g0) => { const quen = g0 > lenh.length ? lenh[g0 - 1 - lenh.length] : '', ma = song.join() + '|' + k + gian + quen; if (nho.has(ma)) return nho.get(ma); const don = T.ten[k], g = mot(du, hinh, doi, song, don, '', gian, quen), mo = lenh.filter(g.co); let tot = '', cao = 0; for (const x of mo) if (g.goi(x) > cao + 0.001) { cao = g.goi(x); tot = x; }
      const sai = [...mo.filter(x => x !== tot), ''], r = [[tot, tot ? p : 0], ...sai.map(x => [x, (tot ? 1 - p : 1) / sai.length])].filter(x => x[1] > 0).map(([x, q]) => ({ q, x, ...mot(du, hinh, doi, song, don, x, gian, quen) })); nho.set(ma, r); return r; };
    const KG = K * G; let P = Array.from({ length: KG }, (_, j) => { const A = new Float64Array(CO); if (j < K) A[o(n, n, n) + H] = T.dau[j]; return A; }), thang = 0, thua = 0, nhip = 0;
    for (let t = 1; t <= b.beats; t++) {
      const S = P.map(() => new Float64Array(CO)); let gon = 0;
      for (let x = 0; x < W; x++) for (let y = 0; y < W; y++) for (let z = 0; z < W; z++) for (let kg = 0; kg < KG; kg++) {
        const A = P[kg], k = kg % K, g0 = (kg - k) / K, i = o(x, y, z), mau = [x, y, z], song = mau.map(con_);
        for (const gian of [false, true]) {
          let tu = gian ? 1 : dien + 1, den = gian ? dien : H; while (tu <= den && A[i + tu] < 1e-9) tu++; while (den >= tu && A[i + den] < 1e-9) den--; if (tu > den) continue;
          for (const r of ra(song, k, gian, g0)) { const B = S[k + sau(g0, r.x) * K];
            const d0 = Math.floor(r.danh / nac), d1 = r.danh / nac - d0; let ke = [[r.q, i]];
            for (let c = 0; c < 3; c++) { const m = r.mat[c] / w, m0 = Math.floor(m), m1 = m - m0, moi = []; for (const [q, v] of ke) { moi.push([q * (1 - m1), v - Math.min(mau[c], m0) * buoc[c]]); if (m1) moi.push([q * m1, v - Math.min(mau[c], m0 + 1) * buoc[c]]); } ke = moi; }
            for (const [q, v] of ke) for (let h = tu; h <= den; h++) for (let e = 0; e < 2; e++) { const s = A[i + h] * q * (e ? d1 : 1 - d1), h2 = h - d0 - e; if (h2 <= 0) { gon += s; } else B[v + h2] += s; }
          }
        }
      }
      thang += gon; nhip += gon * t;
      // Nở thêm con, rồi xem đội còn đứng được không
      for (const A of S) for (let c = 0; c < 3; c++) for (let i = CO - 1; i >= 0; i--) { if (!A[i]) continue; const u = Math.floor(i / buoc[c]) % W; if (u === 0 || u === n) continue; const s = A[i] * sinh[c]; A[i] -= s; A[i + (Math.min(n, u + NUA) - u) * buoc[c]] += s; }
      P = P.map(() => new Float64Array(CO));
      for (let x = 0; x < W; x++) for (let y = 0; y < W; y++) for (let z = 0; z < W; z++) { const c = con_(x) + con_(y) + con_(z), i = o(x, y, z), het = !c || 1 - c / (3 * con) >= vo || t === b.beats; for (let kg = 0; kg < KG; kg++) for (let h = 1; h <= H; h++) { const s = S[kg][i + h]; if (!s) continue; if (het) thua += s; else for (let j = 0; j < K; j++) P[kg - kg % K + j][i + h] += s * T.M[kg % K][j]; } }
    }
    return { thang, thua, nhip: thang ? nhip / thang : 0 };
  }
  // Công thức nhẩm: mấy nhịp thì trùm gục, mấy nhịp thì mình hết con, tính khi cả đội còn đủ. Tỉ số trên 1 là nghiêng về mình.
  function nham(du0, doi, hinh, con, p) {
    const du = sua(du0), b = du.boss, ten = Object.keys(b.moves), tong = ten.reduce((s, x) => s + b.moves[x].often, 0), song = [con, con, con]; let danh = 0, mat = 0;
    for (const x of ten) { const g = mot(du, hinh, doi, song, x, '', false), l = Object.keys(b.orders).sort((a, c) => g.goi(c) - g.goi(a)); [...l.map((y, i) => [y, i ? (1 - p) / 3 : p]), ['', (1 - p) / 3]].forEach(([y, q]) => { const r = mot(du, hinh, doi, song, x, y, false), k = q * b.moves[x].often / tong; danh += k * r.danh; mat += k * r.mat.reduce((s, z) => s + z, 0); }); }
    return { ha: b.health / danh, guc: 3 * con * b.cell / mat, hon: 3 * con * b.cell / mat * danh / b.health };
  }
  function cho(du0, doi, hinh) { // đứng thế nào thì đỡ được nhiều nhất
    const du = sua(du0), s = [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]; let tot = doi, cao = -1;
    for (const t of s) { const l = t.map(i => doi[i]); let g = 0; for (const x in du.boss.moves) g += du.boss.moves[x].often * Math.max(...l.map((k, i) => boi(du, hinh, x, i, THAN[k], k, du.stats.foes[du.trum || 'swallower'].speed).phan)); if (g > cao + 0.001) { cao = g; tot = l; } } return tot;
  }
  return { tinh, nham, cho, tui, THAN };
})();
if (typeof module !== 'undefined') module.exports = Trum;
