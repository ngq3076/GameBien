# Gộp luật và phiếu mẫu vào khung thành một trang: python dong.py <file html ra>
import os, sys
NHA = os.path.dirname(os.path.abspath(__file__)) + "/"
doc = lambda ten: open(NHA + ten, encoding="utf-8").read()
trang = doc("khung.html").replace("/*LUAT*/", doc("luat.js")).replace("/*MAU*/[]", doc("mau.json"))
open(sys.argv[1], "w", encoding="utf-8").write(trang)
print(len(trang), "chữ")
