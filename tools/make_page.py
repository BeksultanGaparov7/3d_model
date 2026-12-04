#!/usr/bin/env python3
"""Build oled_box.html: viewer.html with three.js and all data inlined (one self-contained file).
No CDN, no extra files to fetch: works in in-app browsers that block either."""
import json, os
ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
rd = lambda *p: open(os.path.join(ROOT, *p), encoding="utf8").read()
html = rd("viewer.html")
cdn3 = '<script src="https://cdn.jsdelivr.net/npm/three@0.147.0/build/three.min.js"></script>'
cdnO = '<script src="https://cdn.jsdelivr.net/npm/three@0.147.0/examples/js/controls/OrbitControls.js"></script>'
assert cdn3 in html and cdnO in html
data = {n: json.loads(rd(n)) for n in ("parts.json", "print.json", "checks.json")}
blob = json.dumps(data, separators=(",", ":"))
assert "</" not in blob
html = html.replace(cdn3, "<script>" + rd("vendor", "three.min.js") + "</script>")
html = html.replace(cdnO, "<script>" + rd("vendor", "OrbitControls.js") + "</script>\n<script>window.__DATA=" + blob + ";</script>")
open(os.path.join(ROOT, "oled_box.html"), "w", encoding="utf8").write(html)
print("oled_box.html", os.path.getsize(os.path.join(ROOT, "oled_box.html")) // 1024, "KB")
