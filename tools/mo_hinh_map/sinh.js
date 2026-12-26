// Tự nối lối cho một bộ ô có sẵn, tới khi map đủ rối mà vẫn chắc chắn đi được. Người thiết kế đặt ô, đất, tổ; máy tìm lối.
var Sinh = (function (L, T) {
  const xy = k => [k.charCodeAt(0) - 65, +k.slice(1)];
  const ng = h => () => { h = (h + 0x6D2B79F5) | 0; let t = Math.imul(h ^ (h >>> 15), 1 | h); t = (t + Math.imul(t ^ (t >>> 7), 61 | t)) ^ t; return ((t ^ (t >>> 14)) >>> 0) / 4294967296; }; // cùng một hạt thì ra cùng một map
  // Mọi lối có thể có: hai ô sát nhau, kể cả chéo
  function het(thu) { const r = []; thu.forEach((a, i) => thu.slice(i + 1).forEach(b => { const [x, y] = xy(a), [u, v] = xy(b); if (Math.max(Math.abs(x - u), Math.abs(y - v)) === 1) r.push([a, b]); })); return r; }
  const cheo = ([a, b]) => { const [x, y] = xy(a), [u, v] = xy(b); return x !== u && y !== v ? [Math.min(x, u), Math.min(y, v)].join() : ''; };
  // Nối: giữ bao nhiêu vòng, ô nào tối đa mấy lối. giu là lối phải có, cam là lối không được có
  function noi(m, R, y) {
    const n = { ...m, o: Object.fromEntries(m.thu.map(k => [k, { ...m.o[k], loi: [] }])) }, co = new Set(), tron = (a, w = () => 0) => a.map(x => [R() + w(x), x]).sort((p, q) => p[0] - q[0]).map(x => x[1]);
    const toi = k => (y.toi && y.toi[k]) || y.nhieu || 4, dat = ([a, b]) => { const c = cheo([a, b]); if (n.o[a].loi.includes(b) || (c && co.has(c)) || n.o[a].loi.length >= toi(a) || n.o[b].loi.length >= toi(b)) return false; n.o[a].loi.push(b); n.o[b].loi.push(a); if (c) co.add(c); return true; };
    const cam = new Set((y.cam || []).flatMap(([a, b]) => [a + b, b + a])), tat = het(m.thu).filter(([a, b]) => !cam.has(a + b)); (y.giu || []).forEach(dat);
    const ho = {}, goc = k => ho[k] && ho[k] !== k ? (ho[k] = goc(ho[k])) : k; (y.giu || []).forEach(([a, b]) => { ho[goc(a)] = goc(b); });
    const ds = tron(tat, e => cheo(e) ? 0.35 : 0); for (const [a, b] of ds) if (goc(a) !== goc(b) && dat([a, b])) ho[goc(a)] = goc(b);     // nối liền cả map trước
    const mo = m.thu.filter(k => !L.khoa(m, k)); let vong = mo.reduce((s, k) => s + n.o[k].loi.filter(x => !L.khoa(m, x)).length, 0) / 2 - mo.length + 1;
    for (const [a, b] of ds.sort((p, q) => Math.min(n.o[p[0]].loi.length, n.o[p[1]].loi.length) - Math.min(n.o[q[0]].loi.length, n.o[q[1]].loi.length))) { if (vong >= y.vong) break; if (!L.khoa(m, a) && !L.khoa(m, b) && dat([a, b])) vong++; }
    // Nước chảy từ chỗ vào ra cửa khóa, không bao giờ quẩn thành vòng
    const cua = m.thu.find(k => L.khoa(m, k)) || m.to, cao = {}; { const q = [cua]; cao[cua] = 0; while (q.length) { const h = q.shift(); for (const k of n.o[h].loi) if (!(k in cao)) { cao[k] = cao[h] + 1; q.push(k); } } }
    for (const k of m.thu) { const x = n.o[k].loi.filter(j => cao[j] < cao[k] && (j !== m.to)); n.o[k].nuoc = k === cua ? '' : x.length ? x[Math.floor(R() * x.length)] : n.o[k].loi.find(j => cao[j] < cao[k]) || ''; }
    n.xa = L.lap(n); return n;
  }
  // Lớp đầu chỉ xét hình: không ô cụt, không ô nào bịt là đứt đôi, hai nơi phải ghé luôn có ít nhất hai đường không chung ô
  function hinhTot(m, noiPhai, it = 2) { const h = T.hinh(m); if (h.khoi !== 1 || h.that.length || h.cut.length) return null; for (const [a, b] of noiPhai) if (T.roi(m, a, b) < it) return null; return h; }
  return { ng, het, noi, hinhTot };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat, typeof module !== 'undefined' ? require('./toan.js') : Toan);
if (typeof module !== 'undefined') module.exports = Sinh;
