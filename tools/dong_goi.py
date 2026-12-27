"""Đóng game thành MỘT file .html, bấm đúp là chơi, không cần mạng, không cần cài gì.

    python tools/dong_goi.py [tên file]        ra build/<tên file>.html

Cần Godot 4.8 và bộ mẫu xuất Web của nó. Godot tìm theo biến môi trường GODOT_BIN, rồi tới lệnh `godot`.
Cách làm: xuất bản web, nén mã máy và dữ liệu rồi nhét hết vào trang. Trình duyệt mở file trên máy thì không cho
tải file khác, nên trang tự trả lời những lần tải đó từ phần đã nhét sẵn.
"""
import gzip, json, os, pathlib, shutil, subprocess, sys

sys.stdout.reconfigure(encoding="utf-8")
ROOT = pathlib.Path(__file__).resolve().parents[1]
BUILD = ROOT / "build"; WEB = BUILD / "web"
name = sys.argv[1] if len(sys.argv) > 1 else "NamPhutDau"
godot = os.environ.get("GODOT_BIN") or shutil.which("godot")
if not godot:
    sys.exit("Không thấy Godot. Đặt biến môi trường GODOT_BIN trỏ tới file chạy Godot 4.8.")

shutil.rmtree(WEB, ignore_errors=True); WEB.mkdir(parents=True)
(BUILD / ".gdignore").touch()
done = subprocess.run([godot, "--headless", "--path", str(ROOT / "game"), "--export-release", "Web", str(WEB / "index.html")], capture_output=True, text=True, encoding="utf-8", errors="replace")
if not (WEB / "index.wasm").exists() or not (WEB / "index.pck").exists():
    sys.exit("Xuất bản web không được:\n" + (done.stdout + done.stderr)[-3000:])


def septets(data):
    """Viết dữ liệu thành chữ, mỗi chữ giữ 7 bit. Base64 chỉ giữ 6 nên file to hơn chừng một phần bảy.

    Cứ 7 byte thành 8 chữ. Tính cả cột một lần bằng số nguyên lớn cho nhanh. Ba mã trang web hiểu sai là
    0, xuống dòng kiểu cũ và dấu < thì cộng thêm 128, phía đọc chỉ lấy 7 bit cuối nên không cần biết.
    """
    data += bytes(-len(data) % 7)
    rows = len(data) // 7
    every = int.from_bytes(b"\1" * rows, "big")
    column = [int.from_bytes(data[i::7], "big") for i in range(7)]
    text = bytearray(rows * 8)
    for i in range(8):
        high = ((column[i - 1] & every * ((1 << i) - 1)) << (7 - i)) if i else 0
        low = (column[i] >> (i + 1)) & every * (127 >> i) if i < 7 else 0
        text[i::8] = (high | low).to_bytes(rows, "big")
    for bad in b"\0\r<":
        text = text.replace(bytes([bad]), chr(128 + bad).encode())
    return bytes(text)


def pack(path):
    small = gzip.compress(path.read_bytes(), 9)
    return len(small), septets(small)


files = {p.name: pack(p) for p in sorted(WEB.iterdir()) if p.name in ("index.wasm", "index.pck") or p.name.endswith("worklet.js")}
sizes = {n: (WEB / n).stat().st_size for n in ("index.wasm", "index.pck")}
engine = (WEB / "index.js").read_text(encoding="utf-8").replace("</script", "<\\/script")

page = """<!doctype html>
<html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,user-scalable=no">
<title>The Abyss</title>
<meta name="description" content="The Abyss: chiến thuật theo lượt dưới đáy biển. Turn-based strategy on the sea floor.">
<style>
html,body{margin:0;height:100%;background:#02070b;overflow:hidden;color:#cfe6ea;font:16px/1.5 system-ui,sans-serif}
canvas{display:block;position:absolute;inset:0;outline:none;touch-action:none}
#wait{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:18px;text-align:center;padding:24px}
#bar{width:min(320px,60vw);height:3px;background:#12303a;border-radius:2px;overflow:hidden}
#wait p{margin:0;max-width:34em;color:#9fbcc2}#wait button{font:inherit;color:#ffc26b;background:#1a170d;border:2px solid #ffc26b;border-radius:6px;padding:10px 22px;cursor:pointer}
#fill{height:100%;width:0;background:#ffc26b;transition:width .25s}
</style></head><body>
<canvas id="canvas" tabindex="-1"></canvas>
<div id="wait"><div id="say"></div><div id="bar"><div id="fill"></div></div></div>
/*DATA*/<script>/*ENGINE*/</script>
<script>
// Cùng thứ tiếng với game: đã chọn thì theo lựa chọn, chưa chọn thì theo trình duyệt
const tongue = (() => { try { const kept = localStorage.getItem('the-abyss-lang'); if (kept) return kept; } catch (_) { /* trình duyệt chặn ghi nhớ */ } return /^vi/i.test(navigator.language) ? 'vi' : 'en'; })();
const TOLD = /*TOLD*/;
const told = TOLD[tongue] || TOLD.en;
document.documentElement.lang = tongue;
document.getElementById('say').textContent = told.wait;
// Che cả màn bằng một lời báo, kèm một nút nếu có việc để làm. Trình duyệt và card hỏng kiểu gì cũng phải nói rõ cách qua.
function tell(title, more, button, act) {
  const box = document.getElementById('wait') || document.body.appendChild(Object.assign(document.createElement('div'), { id: 'wait' }));
  box.style.background = '#02070b'; box.replaceChildren();
  box.appendChild(Object.assign(document.createElement('div'), { textContent: title }));
  box.appendChild(Object.assign(document.createElement('p'), { textContent: more }));
  if (button) box.appendChild(Object.assign(document.createElement('button'), { textContent: button, onclick: act }));
}
// Card yếu hay hết bộ nhớ thì trình duyệt cắt ngang phần vẽ, engine chỉ biết hiện một câu tiếng Anh. Mở lại ở mức nhẹ hơn.
const plainAlert = window.alert.bind(window);
window.alert = (text) => {
  if (!/context lost/i.test(text)) return plainAlert(text);
  const lower = /dohoa=(3|4)/.test(location.hash) ? 4 : 3;   // số của Looks: 3 là Nhẹ, 4 là Rất nhẹ
  tell(told.lost, told.lost_more, told.lost_do,
    () => { location.hash = 'dohoa=' + lower; location.reload(); });
};
const PACKED = /*FILES*/;   // tên file và số byte sau khi nén
const SIZES = /*SIZES*/;
const say = (t) => { document.getElementById('say').textContent = t; };
const fill = (x) => { document.getElementById('fill').style.width = (100 * x).toFixed(1) + '%'; };
const type = (n) => n.endsWith('.wasm') ? 'application/wasm' : n.endsWith('.js') ? 'text/javascript' : 'application/octet-stream';
const ready = {}, sound = {};
async function unpack(n) {
  const box = document.getElementById(n), text = box.textContent, raw = new Uint8Array(text.length / 8 * 7); box.remove();
  for (let i = 0, k = 0; i < text.length; i += 8) {
    let left = text.charCodeAt(i) & 127;
    for (let j = 1; j < 8; j++) {
      const next = text.charCodeAt(i + j) & 127;
      raw[k++] = (left << j) | (next >> (7 - j)); left = next;
    }
  }
  const stream = new Blob([raw.subarray(0, PACKED[n])]).stream().pipeThrough(new DecompressionStream('gzip'));
  ready[n] = new Blob([await new Response(stream).arrayBuffer()], { type: type(n) });
  if (n.endsWith('.js')) sound[n] = 'data:text/javascript;charset=utf-8,' + encodeURIComponent(await ready[n].text());
}
const wanted = (url) => String(url && url.url || url).split('/').pop().split('?')[0];
const realFetch = window.fetch ? window.fetch.bind(window) : null;
window.fetch = (url, how) => { const n = wanted(url); return ready[n] ? Promise.resolve(new Response(ready[n], { status: 200, headers: { 'Content-Type': type(n) } })) : realFetch(url, how); };
delete Navigator.prototype.serviceWorker;   // mở từ file trên máy thì không dùng được, để lại chỉ sinh lỗi
if (window.AudioWorklet) {
  const add = AudioWorklet.prototype.addModule;
  AudioWorklet.prototype.addModule = function (url, how) { const n = wanted(url); return add.call(this, sound[n] || url, how); };
}
(async () => {
  try {
    if (!window.WebGL2RenderingContext || !window.WebAssembly || !window.DecompressionStream) { say(told.old); return; }
    const probe = document.createElement('canvas').getContext('webgl2');
    if (!probe) {
      tell(told.card, told.card_more);
      return;
    }
    const drop = probe.getExtension('WEBGL_lose_context'); if (drop) drop.loseContext();
    const names = Object.keys(PACKED); let k = 0;
    for (const n of names) { await unpack(n); fill(0.4 * ++k / names.length); await new Promise((r) => setTimeout(r)); }
    const engine = new Engine({ args: [], canvasResizePolicy: 2, executable: 'index', experimentalVK: true, fileSizes: SIZES, focusCanvas: true, gdextensionLibs: [], ensureCrossOriginIsolationHeaders: false });
    await engine.startGame({ onProgress: (now, all) => { if (all) fill(0.4 + 0.5 * now / all); } });
    document.getElementById('wait').remove();
  } catch (error) { say(told.failed + ' ' + (error && error.message || error)); console.error(error); }
})();
</script></body></html>
"""
# Lời của trang, hiện trước khi game kịp mở nên không lấy từ data/text_*.json được
told = {
    "vi": {"wait": "Đang mở nước", "old": "Trình duyệt này cũ quá. Mở bằng Chrome hoặc Edge bản mới.", "failed": "Không mở được:",
           "card": "Trình duyệt chưa dùng được card đồ họa",
           "card_more": 'Vào Cài đặt của trình duyệt, tìm chữ "đồ họa", bật mục dùng khả năng tăng tốc đồ họa khi có thể, rồi mở lại trình duyệt. Vẫn không được thì cập nhật trình điều khiển của card, hoặc thử Chrome, Edge, Firefox bản mới.',
           "lost": "Card đồ họa vừa ngắt giữa chừng", "lost_do": "Mở lại ở mức nhẹ",
           "lost_more": "Máy hết sức hoặc hết bộ nhớ hình. Game mở lại từ chỗ đã lưu gần nhất, với đồ họa nhẹ hơn. Muốn đổi lại thì vào Tạm dừng, chọn Đồ họa."},
    "en": {"wait": "The water is parting", "old": "This browser is too old. Open the game in a recent Chrome or Edge.", "failed": "The game could not open:",
           "card": "The browser cannot reach the graphics card",
           "card_more": 'Open the browser settings, search for "graphics", turn on graphics acceleration, then restart the browser. If that fails, update the graphics driver, or try a recent Chrome, Edge or Firefox.',
           "lost": "The graphics card dropped out", "lost_do": "Reopen with lighter graphics",
           "lost_more": "The machine ran out of strength or graphics memory. The game reopens from the last save with lighter graphics. To change it back, pause and choose Graphics."},
}
page = page.replace("/*TOLD*/", json.dumps(told, ensure_ascii=False))
out = BUILD / f"{name}.html"
data = b"".join(b'<script type="text/plain" id="' + n.encode() + b'">' + text + b"</script>\n" for n, (_, text) in files.items())
page = page.replace("/*FILES*/", json.dumps({n: size for n, (size, _) in files.items()})).replace("/*SIZES*/", json.dumps(sizes)).replace("/*ENGINE*/", engine)
# Ghi từng byte, vì Windows tự đổi dấu xuống dòng thì hỏng dữ liệu
out.write_bytes(page.encode().replace(b"/*DATA*/", data, 1))
print(f"Xong: {out.relative_to(ROOT)}  {out.stat().st_size / 1e6:.1f} MB  (mã máy {sizes['index.wasm'] / 1e6:.1f} MB, dữ liệu {sizes['index.pck'] / 1e6:.1f} MB)")
