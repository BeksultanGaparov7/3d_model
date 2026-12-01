# OLED Gift Box

A 3D-printed case for an **ESP32-C3 SuperMini** (25 × 18 mm, USB-C sticking out up to 2 mm) and an **M242OLED 2.42" SSD1309 128×64 OLED** (72.5 × 44 mm board), with a 1000 mAh LiPo (752248, up to 7.5 mm thick) and its own charger board, two 6×6 buttons and an SS12D00 power switch. Lid and OLED held by 4 × M2×10 machine screws that cut their own thread in 1.7 mm holes (no nuts). One port: USB-C (powers, charges, uploads).

Outside size: **77.1 × 48.6 × 18.7 mm**.

## Files to print (`stl/`)
| File | Orientation | Notes |
|---|---|---|
| `case_base.stl` | open side up | No supports |
| `case_lid.stl` | display side down | 0.12 mm layers look nicest |
| `button_caps_x2.stl` | flanges down | Both caps in one file |

PLA or PETG, 0.2 mm layers, 3 walls, 20 % infill, no supports.

## Power
USB-C → SuperMini 5V pin → charger board 5 V input. Battery output → SS12D00 switch → 1N5817 diode (stripe to the 5V pin) → SuperMini 5V pin. The 5V pin is the USB-C VBUS itself, so the diode is required: without it, plugging in USB would push 5 V straight into the battery past the charger. Ground = charger board output minus. OLED SPI: SCK GPIO4, MOSI GPIO10, RES GPIO7, DC GPIO6, CS GPIO5; buttons GPIO0/GPIO1 to GND.

## Changing sizes
All sizes are variables at the top of `case.scad`. Measure your OLED board, its hole positions, the glass size and the battery, then rebuild:

```sh
python3 tools/build.py        # export parts/ (viewer + checks) and stl/ (print)
python3 tools/check.py        # collision, wiggle and assembly-path checks -> checks.json
python3 tools/pack_parts.py   # meshes for the web viewer -> parts.json
```
`viewer.html` is the interactive page. It reads `parts.json` and `checks.json`.
