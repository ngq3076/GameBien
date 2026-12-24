"""Đóng game thành MỘT file .html, bấm đúp là chơi, không cần mạng, không cần cài gì.

    python tools/dong_goi.py [tên file]        ra build/<tên file>.html

Cần Godot 4.8 và bộ mẫu xuất Web của nó. Godot tìm theo biến môi trường GODOT_BIN, rồi tới lệnh `godot`.
Cách làm: xuất bản web, nén mã máy và dữ liệu rồi nhét hết vào trang. Trình duyệt mở file trên máy thì không cho
tải file khác, nên trang tự trả lời những lần tải đó từ phần đã nhét sẵn.
"""
import base64, gzip, json, os, pathlib, shutil, subprocess, sys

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

pack = lambda p: base64.b64encode(gzip.compress(p.read_bytes(), 9)).decode()
files = {p.name: pack(p) for p in sorted(WEB.iterdir()) if p.name in ("index.wasm", "index.pck") or p.name.endswith("worklet.js")}
sizes = {n: (WEB / n).stat().st_size for n in ("index.wasm", "index.pck")}
engine = (WEB / "index.js").read_text(encoding="utf-8").replace("</script", "<\\/script")

page = """<!doctype html>
<html lang="vi"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,user-scalable=no">
<title>Năm phút đầu</title>
<style>
html,body{margin:0;height:100%;background:#02070b;overflow:hidden;color:#cfe6ea;font:16px/1.5 system-ui,sans-serif}
canvas{display:block;position:absolute;inset:0;outline:none;touch-action:none}
#wait{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;gap:18px;text-align:center;padding:24px}
#bar{width:min(320px,60vw);height:3px;background:#12303a;border-radius:2px;overflow:hidden}
#fill{height:100%;width:0;background:#ffc26b;transition:width .25s}
</style></head><body>
<canvas id="canvas" tabindex="-1"></canvas>
<div id="wait"><div id="say">Đang mở nước</div><div id="bar"><div id="fill"></div></div></div>
<script>/*ENGINE*/</script>
<script>
const PACKED = /*FILES*/;
const SIZES = /*SIZES*/;
const say = (t) => { document.getElementById('say').textContent = t; };
const fill = (x) => { document.getElementById('fill').style.width = (100 * x).toFixed(1) + '%'; };
const type = (n) => n.endsWith('.wasm') ? 'application/wasm' : n.endsWith('.js') ? 'text/javascript' : 'application/octet-stream';
const ready = {}, sound = {};
async function unpack(n) {
  const raw = Uint8Array.from(atob(PACKED[n]), (c) => c.charCodeAt(0)); PACKED[n] = null;
  const stream = new Blob([raw]).stream().pipeThrough(new DecompressionStream('gzip'));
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
    if (!window.WebGL2RenderingContext || !window.WebAssembly || !window.DecompressionStream) { say('Trình duyệt này cũ quá. Mở bằng Chrome hoặc Edge bản mới nhé.'); return; }
    const names = Object.keys(PACKED); let k = 0;
    for (const n of names) { await unpack(n); fill(0.4 * ++k / names.length); await new Promise((r) => setTimeout(r)); }
    const engine = new Engine({ args: [], canvasResizePolicy: 2, executable: 'index', experimentalVK: false, fileSizes: SIZES, focusCanvas: true, gdextensionLibs: [], ensureCrossOriginIsolationHeaders: false });
    await engine.startGame({ onProgress: (now, all) => { if (all) fill(0.4 + 0.5 * now / all); } });
    document.getElementById('wait').remove();
  } catch (error) { say('Không mở được: ' + (error && error.message || error)); console.error(error); }
})();
</script></body></html>
"""
out = BUILD / f"{name}.html"
out.write_text(page.replace("/*FILES*/", json.dumps(files)).replace("/*SIZES*/", json.dumps(sizes)).replace("/*ENGINE*/", engine), encoding="utf-8")
print(f"Xong: {out.relative_to(ROOT)}  {out.stat().st_size / 1e6:.1f} MB  (mã máy {sizes['index.wasm'] / 1e6:.1f} MB, dữ liệu {sizes['index.pck'] / 1e6:.1f} MB)")
