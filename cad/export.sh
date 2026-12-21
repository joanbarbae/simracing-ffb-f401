#!/usr/bin/env bash
# Exporta todas las piezas a STL (en orientación de impresión) y genera las imágenes de vista previa.
# Requiere OpenSCAD 2021.01+ (y xvfb-run en Linux sin pantalla para las imágenes).
set -euo pipefail
cd "$(dirname "$0")"
mkdir -p stl img

PARTS="pulley_80t pulley_72t_24t pulley_motor plate_front plate_rear base spacer washer washer_8 shaft_collar
motor_clamp motor_fan_shroud magnet_cap encoder_bracket wheel_hub
wheel_rim_segment wheel_center_plate electronics_box electronics_lid"

for p in $PARTS; do
  echo "== $p"
  openscad -q -D "part=\"$p\"" -o "stl/$p.stl" ffb_v1.scad
done

if command -v xvfb-run >/dev/null; then RUN="xvfb-run -a"; else RUN=""; fi
$RUN openscad -q -o img/assembly_iso.png --imgsize=1600,1200 --camera=0,30,100,58,0,140,700 \
  --colorscheme=Tomorrow ffb_v1.scad
$RUN openscad -q -o img/side_view.png --imgsize=1600,1300 --camera=0,40,95,90,0,90,480 \
  --colorscheme=Tomorrow --projection=o ffb_v1.scad
for p in pulley_72t_24t pulley_motor pulley_80t; do
  $RUN openscad -q -o "img/$p.png" --imgsize=900,900 --camera=0,0,0,55,0,30,200 --viewall --autocenter \
    --colorscheme=Tomorrow -D "part=\"$p\"" ffb_v1.scad
done
echo "Listo: stl/ e img/"
