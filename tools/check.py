#!/usr/bin/env python3
"""Fit, play and assembly checks on the exported meshes in parts/.
Writes checks.json (read by the viewer page) and prints a report."""
import json, os, math
import numpy as np, trimesh
from trimesh import transformations as tf

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
P = lambda n: trimesh.load(os.path.join(ROOT, "parts", n + ".stl"), force="mesh")
EPS = 2e-3  # mm^3 – below this two bodies are considered just touching

def union(ms):
    return ms[0] if len(ms) == 1 else trimesh.boolean.union(ms, engine="manifold")

GROUPS = {   # physical objects
    "Case base": ["base"], "Lid": ["lid"], "Button caps": ["caps"], "Tape pads": ["tape"],
    "OLED module": ["oled_pcb", "oled_glass", "oled_back", "oled_hdr"],
    "ESP32-C3 SuperMini": ["mcu_pcb", "mcu_usb", "mcu_chip", "mcu_parts"],
    "LiPo battery": ["battery"],
    "TP4056 board": ["tp_pcb", "tp_usb", "tp_chips"],
    "Tactile buttons": ["buttons_body", "buttons_top", "buttons_stem", "buttons_legs"],
    "Slide switch": ["sw_body", "sw_lever", "sw_pins"],
    "Diode": ["diode"], "M2 screws": ["screws"],
}
G = {k: union([P(n) for n in v]) for k, v in GROUPS.items()}
RIGID = P("base_rigid")   # base without the flexible snap hooks
SNAPS = P("hooks")


def ivol(a, b):
    if not (np.all(a.bounds[0] < b.bounds[1] - 1e-4) and np.all(b.bounds[0] < a.bounds[1] - 1e-4)):
        return 0.0
    try:
        i = trimesh.boolean.intersection([a, b], engine="manifold")
        return float(i.volume) if i is not None and len(i.faces) else 0.0
    except Exception:
        return 0.0

def moved(m, M):
    c = m.copy(); c.apply_transform(M); return c

res = {"overlaps": [], "room": [], "assembly": [], "print": [], "dims": {}}
names = list(G)

# ---------- 1. interference in the final assembled position ----------
EXPECTED = {("Case base", "M2 screws"): "screw cuts its thread into the 1.7 mm hole (intended)"}
for i, a in enumerate(names):
    for b in names[i + 1:]:
        v = ivol(G[a], G[b])
        if v > EPS:
            res["overlaps"].append({"a": a, "b": b, "vol": round(v, 3), "ok": (a, b) in EXPECTED,
                                    "note": EXPECTED.get((a, b), "COLLISION")})
print("Interference:", res["overlaps"])

# ---------- 2. room: how far each taped part can be misplaced sideways before it touches something ----------
DIRS = {"+X": [1, 0, 0], "-X": [-1, 0, 0], "+Y": [0, 1, 0], "-Y": [0, -1, 0]}
ROOM = {"LiPo battery": "front wall", "TP4056 board": "between SuperMini and buttons",
        "Tactile buttons": "behind the caps", "Slide switch": "lever in the wall slot",
        "Diode": "front-right corner"}
STEP, MAXD = 0.25, 3.0
for name, where in ROOM.items():
    others = union([G[k] for k in names if k not in (name, "M2 screws", "Tape pads")])
    row = {"part": name, "where": where}
    for d, v in DIRS.items():
        dist = None
        for k in range(1, int(MAXD / STEP) + 1):
            if ivol(moved(G[name], tf.translation_matrix(np.array(v) * k * STEP)), others) > EPS:
                dist = round((k - 1) * STEP, 2); break
        row[d] = dist if dist is not None else MAXD
    res["room"].append(row)
    print("room", row)

# SuperMini is held by the case itself: measure its wiggle in 0.05 mm steps, all 6 directions
D6 = dict(DIRS, **{"+Z": [0, 0, 1], "-Z": [0, 0, -1]})
others = union([G[k] for k in names if k not in ("ESP32-C3 SuperMini", "M2 screws", "Tape pads")])
mp = {}
for d, v in D6.items():
    mp[d] = 1.0
    for k in range(1, 21):
        if ivol(moved(G["ESP32-C3 SuperMini"], tf.translation_matrix(np.array(v) * k * 0.05)), others) > EPS:
            mp[d] = round((k - 1) * 0.05, 2); break
res["mcu_play"] = mp
print("SuperMini play", mp)

# ---------- 3. assembly: sweep each part along its insertion path ----------
def lin(vec, n=24):
    return [tf.translation_matrix(np.array(vec) * (1 - t / n)) for t in range(n + 1)]
def drop_then_slide(off, n=20):
    return [tf.translation_matrix([off[0], off[1], z]) for z in np.linspace(25, 0, 51)] + lin([off[0], off[1], 0], n)

# SuperMini: tilt it 20 deg (back end up) about the top edge of the USB-C hole, push the socket into the hole,
# then press the back end down: the 2 hooks flex and click over it
sock = P("mcu_usb").bounds
piv = [1.0, (sock[0][1] + sock[1][1]) / 2, sock[1][2] + 0.3]
def mT(theta, dx, dz):
    return tf.translation_matrix([dx, 0, dz]) @ tf.rotation_matrix(math.radians(theta), [0, 1, 0], piv)
TH = -20
mpath = [mT(TH, 6.0, z) for z in np.linspace(25, 0, 51)] + [mT(TH, dx, 0) for dx in np.linspace(6.0, 0, 41)] + \
        [mT(th, 0, 0) for th in np.linspace(TH, 0, 71)]

STEPS = [
    ("Tape pads", "Stick ~1 mm double-sided foam tape on the floor where each part goes (the grey pads).", None),
    ("ESP32-C3 SuperMini", "Tilt the board about 20° (back end up), push its USB-C socket into the hole in the left wall, then press the back end down until the 2 hooks click over it. No tape needed.", mpath),
    ("TP4056 board", "Press it onto its tape pad, its USB-C end towards the SuperMini.", lin([0, 0, 25], 50)),
    ("Slide switch", "Upside down (pins up). Hold it 5 mm from the right wall, push the lever out through the slot, press it down onto the tape.", drop_then_slide([-5.0, 0])),
    ("Diode", "Diode in heat-shrink, on its tape pad in the front-right corner.", lin([0, 0, 25], 50)),
    ("LiPo battery", "Press the battery onto its tape along the front wall.", lin([0, 0, 25], 50)),
    ("Button caps", "Drop each cap inside the back wall and push its plunger out through the hole.", drop_then_slide([0, -3.2], 16)),
    ("Tactile buttons", "Press each 6×6 button onto its tape right behind its cap (plunger towards the cap).", lin([0, 0, 25], 50)),
    ("OLED module", "Lay the OLED glass-up on the 4 posts, holes over the posts.", lin([0, 0, 25], 50)),
    ("Lid", "Put the lid on; its skirt drops inside the walls.", lin([0, 0, 25], 50)),
    ("M2 screws", "Screw 4× M2×10 machine screws through the lid and the OLED into the posts. They cut their own thread: snug, not tight. Tip: cut the threads once in the empty case first.", lin([0, 0, 12], 24)),
]
installed = []
for name, how, path in STEPS:
    rigid = union([RIGID] + [G[k] for k in installed])
    hard, snap = 0, 0
    if path is None:   # flexible tape, laid by hand
        path = []
    for M in path:
        m = moved(G[name], M)
        if name == "M2 screws":
            h = ivol(m, union([G[k] for k in installed]))
        elif name == "ESP32-C3 SuperMini":
            h = ivol(m, rigid)
            if ivol(m, SNAPS) > EPS: snap += 1
        else:
            h = ivol(m, union([G["Case base"]] + [G[k] for k in installed]))
        if h > EPS: hard += 1
    ok = hard == 0
    res["assembly"].append({"step": len(res["assembly"]) + 1, "part": name, "how": how,
                            "hard_collisions": hard, "snap_steps": snap, "ok": ok})
    print(f"assembly {name:20s} hard={hard} ok={ok}")
    installed.append(name)

# ---------- 4. printable parts ----------
for f in ["case_base", "case_lid", "button_caps_x2"]:
    m = trimesh.load(os.path.join(ROOT, "stl", f + ".stl"), force="mesh")
    # downward-facing area above the bed = bridges / overhangs that print in air
    n = m.face_normals; c = m.triangles_center
    down = (n[:, 2] < -0.5) & (c[:, 2] > 0.2)
    steep = (n[:, 2] < -0.71) & (c[:, 2] > 0.2)
    bodies = len(m.split(only_watertight=False))
    res["print"].append({"file": f + ".stl", "watertight": bool(m.is_watertight), "bodies": bodies,
                         "size": [round(float(x), 1) for x in m.extents],
                         "volume_cm3": round(float(m.volume) / 1000, 2),
                         "overhang_mm2": round(float(m.area_faces[steep].sum()), 1)})
bb = G["Case base"].bounds
res["dims"] = {"W": round(float(bb[1][0] - bb[0][0]), 1), "H": round(float(bb[1][1] - bb[0][1]), 1),
               "T": round(float(G["Lid"].bounds[1][2]), 1)}
print(res["print"], res["dims"])
json.dump(res, open(os.path.join(ROOT, "checks.json"), "w"), indent=1)
