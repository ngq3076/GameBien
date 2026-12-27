// Mở bản .html thật bằng Chromium, bấm như người chơi, xem có lỗi hay màn hình trống không.
//   node tools/thu_trinh_duyet.js build/NamPhutDau.html 640,505 [thư mục lưu ảnh]
// Số thứ hai là chỗ nút Chơi lại, kiem_sau.py hỏi game rồi đưa vào.
//   node tools/thu_trinh_duyet.js build/NamPhutDau.html muc=4,3,5 [thư mục lưu ảnh]
// Mở lần lượt ở từng mức đồ họa (số của Looks) trên một card chỉ đủ giới hạn thấp nhất mà WebGL 2 cho phép,
// rồi cho card sập giữa chừng xem trang có mời mở lại ở mức nhẹ không.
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
  const levels = /^muc=/.test(replay) ? replay.slice(4).split(',') : [];
  await page.addInitScript((least) => {
    const base = WebGL2RenderingContext.prototype, ask = base.getParameter;
    const low = { [base.MAX_TEXTURE_IMAGE_UNITS]: 16 };
    // Bảng giới hạn thấp nhất của OpenGL ES 3.0, riêng cỡ ảnh lấy 4096 vì card nào chạy được WebGL 2 cũng có
    if (least) Object.assign(low, { [base.MAX_COMBINED_TEXTURE_IMAGE_UNITS]: 32, [base.MAX_VERTEX_TEXTURE_IMAGE_UNITS]: 16, [base.MAX_TEXTURE_SIZE]: 4096,
      [base.MAX_FRAGMENT_UNIFORM_VECTORS]: 224, [base.MAX_VERTEX_UNIFORM_VECTORS]: 256, [base.MAX_VARYING_VECTORS]: 15, [base.MAX_UNIFORM_BLOCK_SIZE]: 16384 });
    base.getParameter = function (what) { return what in low ? low[what] : ask.call(this, what); };
    // Card thật thì báo lỗi lúc ghép shader. Máy này rộng hơn nên phải tự đếm
    const link = base.linkProgram;
    base.linkProgram = function (program) {
      link.call(this, program);
      if (!least) return;
      let images = 0;
      for (let i = 0; i < this.getProgramParameter(program, this.ACTIVE_UNIFORMS); i++) {
        const one = this.getActiveUniform(program, i);
        if ([this.SAMPLER_2D, this.SAMPLER_2D_ARRAY, this.SAMPLER_CUBE, this.SAMPLER_3D].includes(one.type)) images += one.size;
      }
      if (images > 16) console.error('một shader dùng ' + images + ' ảnh, card yếu chỉ có 16');
    };
  }, levels.length > 0);
  // Hình phải có chỗ sáng chỗ tối. Nền trống thì gần như một màu.
  const bright = {};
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
    bright[name] = mean;
    return `${spread.toFixed(0)} (sáng ${mean.toFixed(0)})`;
  };
  const click = (x, y, many = 1) => page.mouse.click(x / 2, y / 2, { clickCount: many });
  const wait = (ms) => page.waitForTimeout(ms);
  // Màn vừa tải xong cố ý để trống nên không soi độ sáng. Phím cách là Khởi động, rồi đợi vùng biển dựng xong
  const enter = async () => { await page.keyboard.press('Space'); await wait(9000); };
  const seen = [];
  if (levels.length) {
    for (const level of levels) {
      await page.goto('about:blank');
      await page.goto('file://' + path.resolve(file) + '#dohoa=' + level);
      await page.waitForFunction(() => !document.getElementById('wait'), null, { timeout: 90000 });
      await wait(3000);
      await enter();
      await page.keyboard.press('Space'); await wait(7000);
      seen.push('mức ' + level + ' ' + await look('muc-' + level));
    }
    // Mọi mức cùng một tông với mức Cao. Bản nháp đầu của mức Rất cao sáng hơn tới một phần ba vì vân nắng đổ lên cát
    for (const level of levels) {
      const share = bright['muc-' + level] / bright['muc-1'];
      if (share > 1.25 || share < 0.75) faults.push(`mức ${level} sáng bằng ${(share * 100).toFixed(0)}% mức Cao, phải nằm trong 75 tới 125`);
    }
    await page.evaluate(() => document.getElementById('canvas').getContext('webgl2').getExtension('WEBGL_lose_context').loseContext());
    const button = page.locator('#wait button');
    await button.waitFor({ timeout: 5000 }).catch(() => faults.push('card sập mà trang không mời mở lại'));
    if (out) await page.screenshot({ path: path.join(out, 'card-sap.png') });
    if (await button.count()) {
      await button.click();
      await page.waitForFunction(() => !document.getElementById('wait') && /dohoa=[34]/.test(location.hash), null, { timeout: 90000 }).catch(() => faults.push('card sập rồi mở lại không được'));
    }
    await browser.close();
    // Lỗi engine kêu ngay lúc card vừa sập là chuyện đương nhiên
    const real = [...new Set(faults)].filter((fault) => !/context|CONTEXT_LOST/i.test(fault));
    for (const fault of real) console.log('LỖI trình duyệt: ' + fault);
    console.log(`xong ${seen.length} mức đồ họa, ${seen.join(', ')}`);
    process.exit(real.length ? 1 : 0);
  }
  await page.goto('file://' + path.resolve(file));
  await page.waitForFunction(() => !document.getElementById('wait'), null, { timeout: 90000 });
  await wait(3000);
  if (out) await page.screenshot({ path: path.join(out, 'vua-tai-xong.png') });
  await enter();
  seen.push(await look('mo-dau'));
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
