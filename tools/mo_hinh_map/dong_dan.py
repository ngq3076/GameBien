# Gộp luật cả đàn và các phiếu vào khung thành một trang: python dong_dan.py <file html ra>
import glob, json, os, sys
NHA = os.path.dirname(os.path.abspath(__file__)) + "/"
doc = lambda ten: open(NHA + ten, encoding="utf-8").read()
MAU = [doc("map-2-dan/v1.txt")] + [doc(os.path.relpath(f, NHA)) for f in sorted(glob.glob(NHA + "map-2-dan/t?.txt"))]
LUAT = "\n".join(doc(f) for f in ("luat.js", "toan.js", "dan.js", "dan_toan.js", "dan_nguoi.js"))
trang = doc("khung_dan.html").replace("/*LUAT*/", LUAT).replace("/*MAU*/[]", json.dumps(MAU, ensure_ascii=False))
open(sys.argv[1], "w", encoding="utf-8").write(trang)
print(len(trang), "chữ")
