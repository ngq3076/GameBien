// Soát phép tính trận trùm với số đo từ trận thật: node soat_trum.js [het]. Mỗi thế đã đo 300 trận bằng luật của game, bản 5.2.7.
// Đổi luật trận hay số của Kẻ Nuốt thì phải đo lại bảng này.
const T = require('./trum.js'), D = '../../game/data/', du = { boss: require(D + 'boss.json'), stats: require(D + 'stats.json'), formations: require(D + 'formations.json') };
const RX = 'bone_root', HC = 'sand_maw', MD = 'stone_shell', HN = 'venom_bloom', ML = 'lance_fin';
const DO = [ // đội, hình, mỗi nhóm mấy con, thắng bao nhiêu trên 100 khi đáp đúng 100%, 80%, 60%
  [[RX, MD, ML], 'ranks', 4, [100, 69, 19]], [[HC, HN, ML], 'ranks', 4, [100, 79, 27]], [[RX, MD, ML], 'scatter', 4, [100, 68, 18]], [[RX, MD, ML], 'wedge', 5, [100, 68, 21]],
  [[RX, MD, ML], 'ranks', 5, [100, 92, 49]], [[RX, HN, ML], 'ranks', 4, [100, 72, 22]], [[RX, HN, ML], 'ranks', 5, [100, 94, 50]], [[HC, MD, ML], 'ranks', 4, [100, 77, 23]], [[HC, MD, ML], 'ranks', 5, [100, 93, 54]], [[HC, HN, ML], 'ranks', 5, [100, 92, 53]],
  [[RX, MD, ML], 'scatter', 5, [100, 91, 53]], [[RX, MD, ML], 'crescent', 4, [100, 50, 10]], [[RX, MD, ML], 'crescent', 5, [100, 86, 44]], [[RX, MD, ML], 'wedge', 4, [100, 31, 3]], [[RX, MD, ML], 'ball', 4, [99, 10, 1]], [[RX, MD, ML], 'ball', 5, [100, 58, 8]]];
let tong = 0, n = 0, xa = 0;
for (const [doi, hinh, con, do_] of process.argv[2] === 'het' ? DO : DO.slice(0, 4)) {
  const tinh = [1, 0.8, 0.6].map(p => Math.round(100 * T.tinh(du, T.cho(du, doi, hinh), hinh, con, p).thang));
  tinh.forEach((x, i) => { const s = Math.abs(x - do_[i]); tong += s; n++; xa = Math.max(xa, s); }); console.log(`${hinh} ${con} con: tính ${tinh.join('/')}, đo ${do_.join('/')}`);
}
const hong = tong / n > 5; console.log(`${hong ? 'HỎNG ' : ''}lệch trung bình ${(tong / n).toFixed(1)}, xa nhất ${xa}`); process.exit(hong ? 1 : 0);
