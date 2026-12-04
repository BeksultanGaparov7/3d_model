#!/bin/sh
# Slice the print files with PrusaSlicer (0.4 mm nozzle, 0.2 mm layers, 3 walls, 20 % infill, PLA, no supports)
# to prove they print. Needs: apt-get install prusa-slicer
set -e
cd "$(dirname "$0")/.."
mkdir -p gcode
for f in case_base case_lid button_caps_x2; do
  prusa-slicer --export-gcode --nozzle-diameter 0.4 --layer-height 0.2 --first-layer-height 0.2 --perimeters 3 \
    --fill-density 20% --filament-type PLA --temperature 210 --bed-temperature 60 --center 100,100 \
    --gcode-flavor marlin2 --bed-shape 0x0,220x0,220x220,0x220 -o gcode/$f.gcode stl/$f.stl
  grep -E "^; (estimated printing time \(normal|filament used \[mm\])" gcode/$f.gcode
done
