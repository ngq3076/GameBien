# Gộp luật và phiếu mẫu vào khung thành một trang: python dong.py <file html ra>
import glob, json, os, sys
NHA = os.path.dirname(os.path.abspath(__file__)) + "/"
doc = lambda ten: open(NHA + ten, encoding="utf-8").read()
MAU = json.loads(doc("mau.json")) + [doc(os.path.relpath(f, NHA)) for f in sorted(glob.glob(NHA + "map-*/*.txt"))]
trang = doc("khung.html").replace("/*LUAT*/", doc("luat.js")).replace("/*MAU*/[]", json.dumps(MAU, ensure_ascii=False))
open(sys.argv[1], "w", encoding="utf-8").write(trang)
print(len(trang), "chữ")
