# Workshop Tools & Ender 3 V2 3D Printing Guide

---

## 1. Required Workshop & Wiring Tools

| Tool | Purpose |
| :--- | :--- |
| **Hex Key Set (2.0, 2.5, 3.0, 4.0 mm)** | Tightening M3/M5 SHCS bolts, pulley grub screws |
| **Cordless Drill + 3.0 mm & 5.0 mm Wood/Metal Bits** | Pre-drilling pilot holes in 18 mm MDF baseboard |
| **Carpenter's Try-Square & Tape Measure (or Steel Ruler)** | Squaring the `500 × 500 mm` 2040 frame diagonals (`<= 0.5 mm` delta) |
| **Digital Calipers** | Checking printed hole tolerances & MGN12H alignment |
| **Multimeter (Continuity + DC Volts)** | Identifying NEMA 17 coil pairs, setting TMC2209 `Vref`, testing NC E-stop & limits |
| **Wire Stripper + JST-XH & Ferrule Crimper** | Crimping motor extensions, limit switch leads, PSU 16 AWG ferrules |
| **Soldering Iron + Heat-Shrink Tubing** | Soldering GX16-4 aviation connector pins & STM32 3.3V→5V TTL buffer (if using STM32) |
| **PTFE / Lithium Grease (Super Lube)** | Flushing shipping oil from MGN12H linear blocks and lubricating balls |

---

## 2. Ender 3 V2 3D Printing Guide (`220 × 220 × 250 mm` Bed)

Every single printed part in [`stl/printed_parts/`](../stl/printed_parts/) is strictly **`<= 180 mm`** in all dimensions and oriented flat on its print bed face.

### Recommended Filament & Slicer Profile
- **Material:** **PETG** is strongly recommended for the **NEMA 17 Motor Mounts** (steppers run at `50–65°C` continuously, which softens standard PLA) and the **Laser Mount/Slider** (diode heatsink heat). **PLA+** is acceptable for the corner risers, tensioner sleds, endstops, and pen plotter if you keep motors below `50°C` (`0.8A RMS`).
- **Nozzle / Layer Height:** `0.4 mm` nozzle, `0.20 mm` layer height.
- **Perimeters (Walls):** **`4–5 walls`** (`1.6–2.0 mm` shell thickness — walls give structural stiffness, not high infill!).
- **Infill:** **`35–45% Gyroid`** (`50%` for `10_x_carriage_universal_plate.stl` and `14_toolhead_z_axis_spindle_frame.stl`).
- **Total Filament Needed:** `~780–850 g` (1 standard `1 kg` spool of PETG).

### Complete Print Checklist (All 17 Parts)

| File in `stl/printed_parts/` | Qty | Material | Supports | Est. Weight | Purpose |
| :--- | :---: | :--- | :---: | :---: | :--- |
| `01_corner_riser_front_left.stl` | 1 | PETG / PLA+ | None | ~58 g | Front-left MDF riser + Plane A tensioner pocket |
| `02_corner_riser_front_right.stl` | 1 | PETG / PLA+ | None | ~54 g | Front-right MDF riser + Plane B tensioner pocket |
| `03_front_belt_tensioner_sled_x2.stl` | **2** | PETG | None | ~14 g | Sliding M5 idler clevis for belt tensioning |
| `04_corner_riser_rear_left.stl` | 1 | PETG / PLA+ | Minimal (pocket) | ~76 g | Rear-left MDF riser + stacked Plane A/B idlers |
| `05_corner_riser_rear_right.stl` | 1 | PETG / PLA+ | Minimal (pocket) | ~76 g | Rear-right MDF riser + stacked Plane B/A idlers |
| `06_nema17_motor_mount_A.stl` | 1 | **PETG** | None | ~92 g | Stationary Motor A pedestal + twin guide idlers |
| `07_nema17_motor_mount_B.stl` | 1 | **PETG** | None | ~84 g | Stationary Motor B pedestal + twin guide idlers |
| `08_xy_gantry_joiner_left.stl` | 1 | PETG | Minimal | ~44 g | Links Left Y-MGN12H to X-beam + 2× joiner idlers |
| `09_xy_gantry_joiner_right.stl` | 1 | PETG | Minimal | ~44 g | Links Right Y-MGN12H to X-beam + 2× joiner idlers |
| `10_x_carriage_universal_plate.stl` | 1 | **PETG** | Touching Bed | ~52 g | Universal 45° dovetail + 40×40 M5 + rear belt clamps |
| `11_toolhead_laser_mount_body.stl` | 1 | **PETG** | None | ~28 g | Quick-change dovetail base + focus rail |
| `12_toolhead_laser_focus_slider.stl` | 1 | **PETG** | None | ~42 g | Manual Z-focus slider + 40×40 laser clamp + air clip |
| `13_toolhead_pen_plotter_mount.stl` | 1 | PLA+ / PETG | None | ~36 g | Spring-loaded Sharpie / PCB marker calibration mount |
| `14_toolhead_z_axis_spindle_frame.stl` | 1 | **PETG** | Minimal | ~78 g | Phase 2 Z-axis frame (NEMA 17 + Ø8 rods + 608ZZ) |
| `15_toolhead_z_axis_spindle_clamp.stl` | 1 | **PETG** | None | ~56 g | Phase 2 Z-carriage (2× LM8UU + T8 nut + ER11 clamp) |
| `16_endstop_bracket_xy_x2.stl` | **2** | PLA+ / PETG | None | ~8 g | KW12-3 NC microswitch brackets on 2040 V-slots |
| `17_electronics_enclosure_base.stl` | 1 | PLA+ / PETG | None | ~96 g | Ventilated MKS DLC32 / Nucleo enclosure under rear beam |

> **Print Calibration Tip:** Before printing the full plates, print `03_front_belt_tensioner_sled_x2.stl` first (`~25 min`). Verify an M5 bolt slides smoothly and an M5 hex nut seats tightly in its trap. Adjust *Horizontal Expansion* (`±0.05 mm`) in Cura/PrusaSlicer if needed!
