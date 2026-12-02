# deltabot

Custom Kossel-style linear-rail delta printer (Klipper), a.k.a. rk-delta.

Four levels, separated by three identical laser-cut frame plates:
0 feet (below plate 1) · 1 PSU, relay, IEC inlet, DC converter, fan
(plates 1–2) · 2 print volume: bed, carriages, endstops, effector
(plates 2–3) · 3 electronics: MCU, motors, fan converters (above plate 3).
The plates are clamped by M8 bolts through the 8 mm holes. Parametric OpenSCAD
source for the printed and laser-cut parts, consolidated from the original
Tinkercad projects.

## Layout

```
config.scad          all shared dimensions — parts read from here; organised as a
                     chain of reference values (machine -> kinematics -> effector
                     -> tool head), only PRIMARY values are free numbers
report.scad          prints the derived values (delta_radius, heights, motor axis…)
                     and runs the checks: `make report`
lib/util.scad        small 2D helpers (polar placement, rounding, tongues)
parts/               one file per part
  frame_plate.scad     laser cut, 3x (bottom pair + top)
  effector_plate.scad  laser cut
  extruder_v2.scad     WIP: worm extruder with the NEMA8 hanging below (ASA)
  hotend_mount_v2.scad WIP: platform for FluxHeat V6 + ALPS, three legs
assembly/            assemblies; effector_reference.scad places the original
                     effector-group STLs (target for the rebuild);
                     motor_down_study.scad: Customizer sliders for hanging
                     the extruder motor below the housing
vitamins/            bought parts as dimensioned envelopes: FluxHeat V6 + ALPS
                     hotend, NEMA8, worm drive (axle, bearings, wheel, drive
                     gear, worm), 20 mm fans
export/              generated SVG/DXF for laser cutting, STL for printing
reference/           original Tinkercad exports, kept for comparison
  level1/, level2/     corner brackets (tower-local: axis at 192.5,14, +X inward),
                       carriage, pulley holder, endstop mount, square bed platform
                       (STL is turned 90° vs the machine; holes sit in the panel slots)
  effector_group/      hotend mount, extruder housing + lever, NEMA8 holder,
                       fan ducts (fan_duct_ring_original.scad: CC BY-SA 3.0,
                       from the Delta Smart Effector parametric duct)
tools/               reach_map.py: which bed points the nozzle reaches and what
                     blocks the rest (rails, flat arms, belt, tensioner housing,
                     carriage floor), per ball offset / bed height / tensioner;
                     bed_study.py: bed size vs frame size vs arm length — fit
                     between the towers, reachable area, flattest arm;
                     snapshot.sh + snapshot_diff.py: export everything before and
                     after a change and prove what moved (or that nothing did);
                     compare/overlay scripts used by `make check`;
                     arm_clearance.py: sweeps the six arms over the print disk
                     and reports how close they come to a box or real STLs
                     (--stl) on the effector
render/              preview images
```

## Conventions

- Origin = machine centre / nozzle axis, units mm.
- Towers use Klipper naming: A 210°, B 330°, C 90° (CCW from +X).
- Laser parts are defined as 2D modules (`*_2d()`); the 3D module just
  extrudes them, for assembly previews.

## Build

```
make          # export all laser parts to export/*.svg and *.dxf
make check    # compare against the Tinkercad originals in reference/
make report   # derived values + checks
```

Before/after a refactor:

```
tools/snapshot.sh /tmp/before      # on the old version
tools/snapshot.sh /tmp/after       # on the new version
python3 tools/snapshot_diff.py /tmp/before /tmp/after
```

Requires OpenSCAD; `make check` also needs Python with numpy, shapely and matplotlib.
