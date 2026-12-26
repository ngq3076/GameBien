// Mở bản .html thật bằng Chromium, bấm như người chơi, xem có lỗi hay màn hình trống không.
//   node tools/thu_trinh_duyet.js build/NamPhutDau.html 640,505 [thư mục lưu ảnh]
// Số thứ hai là chỗ nút Chơi lại, kiem_sau.py hỏi game rồi đưa vào.
// Cần Playwright. Biến CHROMIUM trỏ tới file chạy Chromium nếu Playwright không tự tìm thấy.
const path = require('path');
const find = () => {
  for (const place of ['playwright', process.env.PLAYWRIGHT || '', '/opt/node-tools/node_modules/playwright']) {
    try { if (place) return require(place); } catch (_) { /* thử chỗ kế */ }
  }
  console.log('LỖI chưa có Playwright nên chưa thử trên trình duyệt thật. Cài: npm i -g playwright && npx playwright install chromium');
  process.exit(1);
};
const { chromium } = find();
const [file, replay, out] = process.argv.slice(2);
const [replayX, replayY] = (replay || '').split(',').map(Number);
const faults = [];

(async () => {
  const browser = await chromium.launch({ executablePath: process.env.CHROMIUM || undefined, args: ['--use-gl=angle', '--use-angle=swiftshader', '--enable-unsafe-swiftshader', '--ignore-gpu-blocklist'] });
  const page = await browser.newPage({ viewport: { width: 640, height: 360 } });
  page.on('console', (m) => { if (m.type() === 'error' || /ERROR/.test(m.text())) faults.push(m.text().split('\n')[0]); });
  page.on('pageerror', (e) => faults.push(String(e)));
  // Máy này cho shader dùng 32 ảnh, card thật thường chỉ có 16. Ép về 16 thì ảnh nào thừa sẽ vẽ sai như trên máy người chơi (L-029)
  await page.addInitScript(() => {
    const base = WebGL2RenderingContext.prototype, ask = base.getParameter;
    base.getParameter = function (what) { return what === this.MAX_TEXTURE_IMAGE_UNITS ? 16 : ask.call(this, what); };
  });
  // Hình phải có chỗ sáng chỗ tối. Nền trống thì gần như một màu.
  const look = async (name) => {
    const shot = await page.screenshot(out ? { path: path.join(out, name + '.png') } : {});
    const [spread, mean] = await page.evaluate(async (data) => {
      const image = new Image(); image.src = 'data:image/png;base64,' + data; await image.decode();
      const board = document.createElement('canvas'); board.width = 320; board.height = 180;
      const pen = board.getContext('2d'); pen.drawImage(image, 0, 0, 320, 180);
      // Chừa mép trên và mép dưới, nơi có chữ và nút
      const dots = pen.getImageData(0, 30, 320, 100).data; let sum = 0, square = 0; const n = dots.length / 4;
      for (let i = 0; i < dots.length; i += 4) { const light = (dots[i] + dots[i + 1] + dots[i + 2]) / 3; sum += light; square += light * light; }
      return [Math.sqrt(square / n - (sum / n) ** 2), sum / n];
    }, shot.toString('base64'));
    if (spread < 4) faults.push(`màn ${name} gần như trống, độ lệch sáng ${spread.toFixed(1)}`);
    // Đáy biển sâu lúc nào cũng tối. Bản 5.2.5 đúng màu đo được chừng 60, lúc lóe xanh là 170
    if (mean > 110) faults.push(`màn ${name} sáng quá, độ sáng trung bình ${mean.toFixed(0)}`);
    return `${spread.toFixed(0)} (sáng ${mean.toFixed(0)})`;
  };
  const click = (x, y, many = 1) => page.mouse.click(x / 2, y / 2, { clickCount: many });
  const wait = (ms) => page.waitForTimeout(ms);
  await page.goto('file://' + path.resolve(file));
  await page.waitForFunction(() => !document.getElementById('wait'), null, { timeout: 90000 });
  await wait(6000);
  const seen = [await look('mo-dau')];
  await page.keyboard.press('Space'); await wait(12000);
  seen.push(await look('choi'));
  // Tạm dừng, chơi lại bằng bấm đúp, ba lần liền: đúng chỗ người thiết kế từng gặp lỗi
  for (let i = 0; i < 3; i++) {
    await page.keyboard.press('Escape'); await wait(1500);
    await click(replayX, replayY, 2); await wait(5000);
  }
  seen.push(await look('choi-lai'));
  await browser.close();
  for (const fault of new Set(faults)) console.log('LỖI trình duyệt: ' + fault);
  console.log(`xong ${seen.length} màn, độ lệch sáng ${seen.join(', ')}`);
  process.exit(faults.length ? 1 : 0);
})().catch((error) => { console.log('LỖI trình duyệt: ' + error); process.exit(1); });
