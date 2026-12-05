# OLED Gift Box

A 3D-printed case for an **ESP32-C3 SuperMini** (25 × 18 mm, USB-C sticking out 1 mm) and an **M242OLED 2.42" SSD1309 128×64 OLED** (72.5 × 44 mm board), with a 1000 mAh LiPo (752248, up to 7.5 mm thick), a **TP4056 USB-C charger/protection board** (26.73 × 17.39 × 4.13 mm), two 6×6 buttons, a slide switch (8.55 × 3.73 × 3.58 mm) and a 1N5824 diode.

The SuperMini clicks into a cradle (rails, side guides, back stop with 2 snap hooks, front end 1 mm deep in a wall pocket); its USB-C socket (sticking out 1 mm) fills a hole of its own size + 0.3 mm. Every other part sits on a ~1 mm double-sided foam tape pad. Verified in PrusaSlicer for a 0.4 mm nozzle (`tools/slice.sh`). Lid and OLED are held by 4 × M2×10 countersunk machine screws that cut their own thread in 1.7 mm holes (no nuts). One port: the SuperMini's USB-C (powers, charges, uploads).

Outside size: **77.1 × 48.6 × 19.1 mm**.

## Files to print (`stl/`)
| File | Orientation | Notes |
|---|---|---|
| `case_base.stl` | open side up | No supports |
| `case_lid.stl` | display side down | 0.12 mm layers look nicest |
| `button_caps_x2.stl` | flanges down | Both caps in one file |

PLA or PETG, 0.2 mm layers, 3 walls, 20 % infill, no supports.

## Power
USB-C → SuperMini 5V pin → TP4056 IN+. Battery → TP4056 B+/B−. TP4056 OUT+ → slide switch → 1N5824 diode (stripe to the 5V pin) → SuperMini 5V pin. Ground = TP4056 OUT− (not B−). Switch sense: R1 10 kΩ from the diode anode (switched battery) to GPIO3, R2 10 kΩ from GPIO3 to GND, C2 100 nF from GPIO3 to GND; the firmware sleeps when the switch is OFF even with USB plugged in, and reads the battery level. C1 470 µF from 5V (+) to GND keeps the rail steady on battery. The 5V pin is the USB-C VBUS itself, so the diode is required: without it, plugging in USB would push 5 V straight into the battery past the charger.

OLED SPI: SCK GPIO4, MOSI GPIO10, RES GPIO7, DC GPIO6, CS GPIO5; buttons GPIO0/GPIO1 to GND.

## Changing sizes
All sizes are variables at the top of `case.scad`. Rebuild:

```sh
python3 tools/build.py        # export parts/ (viewer + checks) and stl/ (print)
python3 tools/check.py        # collision, room and assembly-path checks -> checks.json
python3 tools/pack_parts.py   # meshes for the web viewer -> parts.json, print.json
python3 tools/make_page.py    # oled_box.html: viewer.html with three.js (vendor/) and all data inlined
```
`oled_box.html` is the self-contained interactive page (published as the artifact). `viewer.html` is its source.
