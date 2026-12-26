// Hai người chơi bằng máy, để biết map khó tới đâu với người chưa biết đường.
// bừa: bấm đại một ô đi được. thường: thấy cái gần nhất mình đang cần thì tới, chỉ biết né quái đang thức ngay cạnh,
// không tính máu trôi, không tính chiêu còn nghỉ mấy mùa.
var Nguoi = (function (L, T) {
  function bua(m, s, R) { const c = L.nuocDi(m, s).filter(x => x !== L.CHIEU); return c[Math.floor(R() * c.length)]; }
  function thuong(m, s, R, bang) {
    const loai = L.THAN[m.than].dat, thieu = loai.filter(d => !s.song[d]), con = o => s.moi[o] > 0;
    let dich = m.thu.filter(o => con(o) && thieu.includes(m.o[o].dat)); if (!dich.length && s.con < m.can) dich = m.thu.filter(o => con(o) && loai.includes(m.o[o].dat)); if (!dich.length && s.con < m.can) dich = m.thu.filter(con);
    if (!dich.length) dich = L.du(m, s) ? [m.to] : m.thu.filter(o => loai.includes(m.o[o].dat));
    if (con(s.at) && s.con < m.can && !quaiCanh(m, s, s.at)) return s.at;
    // Chờ quái mãi cũng sốt ruột, thỉnh thoảng cứ đi
    dich.sort((a, b) => bang[s.at][a] - bang[s.at][b]); const di = L.nuocDi(m, s).filter(x => x !== L.CHIEU), d = dich[0], tot = di.filter(x => R() < 0.15 || !quaiCanh(m, s, x)); const ds = tot.length ? tot : di;
    return ds.map(x => [bang[x][d] + 0.3 * R() + (x === s.at ? 0.5 : 0), x]).sort((a, b) => a[0] - b[0])[0][1];
  }
  const quaiCanh = (m, s, o) => s.quai.some(q => q.loai !== 'day' && L.doi(q) && L.xa(m, q.at, o) <= 1);
  // Chơi nhiều ván. Trả về: mấy phần trăm xong, xong thì trung bình mấy mùa, mấy phần trăm ván mất con.
  function choi(m, dang, kieu, van, R, toi = 150) {
    const bang = L.lapRieng(m, m.than); let xong = 0, mua = 0, dau = 0;
    for (let i = 0; i < van; i++) { const s = L.dau(m, dang); let bi = false; while (!s.ve && !s.thua && s.mua < toi) bi = L.di(m, s, kieu === 'bừa' ? bua(m, s, R) : thuong(m, s, R, bang)).some(x => x[0] === 'can' && x[2] > 0) || bi; if (s.ve) { xong++; mua += s.mua; } dau += bi; }
    return { xong: xong / van, mua: xong ? mua / xong : 0, dau: dau / van };
  }
  return { choi };
})(typeof module !== 'undefined' ? require('./luat.js') : Luat, typeof module !== 'undefined' ? require('./toan.js') : Toan);
if (typeof module !== 'undefined') module.exports = Nguoi;
