# Modular CoreXY Desktop Tool Machine — 2-Axis Diode Laser to 3-Axis PCB CNC

[![Interactive 3D Simulator](https://img.shields.io/badge/3D%20Simulator-Live%20GitHub%20Pages-38bdf8?style=for-the-badge&logo=three.js&logoColor=white)](https://chrishack13.github.io/modular-xy-tool-machine/)
[![OpenSCAD](https://img.shields.io/badge/CAD-OpenSCAD%20Parametric-f97316?style=for-the-badge)](cad/machine_showcase.scad)
[![3D Printable](https://img.shields.io/badge/3D%20Print-Ender%203%20V2%20PETG-22c55e?style=for-the-badge)](stl/printed_parts)
[![Firmware](https://img.shields.io/badge/Firmware-FluidNC%20%7C%20grblHAL%20STM32-a855f7?style=for-the-badge)](firmware)
[![License: MIT](https://img.shields.io/badge/License-MIT-94a3b8?style=for-the-badge)](LICENSE)

![Modular CoreXY Desktop Tool Machine Showcase](media/renders/showcase_banner.png)

> **Launch the interactive 3D kinematics simulator:** **[chrishack13.github.io/modular-xy-tool-machine](https://chrishack13.github.io/modular-xy-tool-machine/)** — orbit and zoom the full `600 × 600 mm` CoreXY assembly in Three.js, swap toolheads live (**Diode Laser**, **Pen/PCB Plotter**, **3-Axis PCB CNC**), jog `X / Y / Z` axes with synchronized dual-plane belts & spinning rear motors, explode the `45°` dovetail quick-change carriage, and run live simulated laser/PCB toolpaths.

---

## Live Dual-Plane CoreXY Kinematics Preview

The animation below illustrates the exact differential kinematics ($\Delta A = \Delta X + \Delta Y$, $\Delta B = \Delta X - \Delta Y$), stationary rear NEMA 17 pulley rotation, dual-plane `10 mm` GT2 belt routing (`Z = 138 mm` / `Z = 120 mm`), and interchangeable Phase 1 → Phase 2 toolheads. Click the preview or the badge above to open the **[Full Interactive 3D Three.js Simulator](https://chrishack13.github.io/modular-xy-tool-machine/)**.

[![Modular CoreXY Live Kinematics Simulation](media/corexy_live_simulation.gif)](https://chrishack13.github.io/modular-xy-tool-machine/)

*(Offline local launch is also available via [`launch_3d_viewer.bat`](launch_3d_viewer.bat) or `python scripts/serve_viewer.py`, and full-assembly `.stl` files in [`stl/showcase/`](stl/showcase) can be inspected directly inside GitHub's native 3D STL viewer.)*

---

## Project Overview & Purpose

The objective of this project is to design a **parametric, open-source, desktop Modular CoreXY Tool Machine** that can be fabricated using off-the-shelf linear hardware and a standard desktop FDM 3D printer (`220 × 220 mm` bed) with **zero metal cutting or machining**.

The platform is engineered around a phased, interchangeable-toolhead architecture:

- **Phase 1A — 2-Axis Diode Laser Cutter & Engraver:** `360 × 330 mm` working envelope over a fire-safe metal honeycomb bed, manual dovetail Z-focus slider, air-assist routing, and `5W–10W` optical `450 nm` diode laser support.
- **Phase 1B — Pen & Etch-Resist PCB Plotter:** Spring-loaded marker mount enabling zero-hazard motion calibration, accuracy verification, and direct etch-resist PCB plotting.
- **Phase 2 — 3-Axis PCB Isolation Milling CNC:** Bolt-on Z-axis actuator (`50 mm` travel, `T8` leadscrew, `Ø8 mm` linear rods, `LM8UU` bearings, `ER11` collet spindle, and copper-surface `Z-probe`) turning the same CoreXY base into a `360 × 290 × 50 mm` desktop PCB mill.

### Core Architectural Principles

1. **Rigid `600 × 600 × 18 mm` MDF Baseboard:** Provides a heavy, dead-flat reference plane. All four corner risers and both rear motor pedestals bolt directly into the baseboard to lock squareness and damp gantry vibration.
2. **Zero-Cut Off-the-Shelf Motion Hardware:** Built exclusively around **5× identical `500 mm` `2040 V-Slot` aluminum extrusions** and **3× identical `450 mm` `MGN12H` linear rails**, eliminating manual metal cutting and drilling.
3. **Dual-Plane `10 mm` GT2 CoreXY Kinematics:** Both `NEMA 17` XY steppers remain stationary at the rear of the frame (removing motor inertia from the moving X-gantry). Two fiberglass-reinforced **`10 mm` GT2 belts** operate on vertically separated planes (`Z = 138 mm` and `Z = 120 mm`), avoiding belt crossings, twists, and rub points while doubling stiffness over standard `6 mm` printer belts.
4. **Universal Quick-Change Carriage (`45°` Dovetail + `GX16-4`):** Every toolhead shares a rigid `45°` dovetail interface, a `40 × 40 mm` M5 bolt pattern, and a 4-pin `GX16-4` aviation umbilical connector for sub-minute tool changes.

---

## System Architecture & Phased Roadmap

```mermaid
flowchart TB
    BASE["Rigid Base: 600x600x18 mm MDF + 5x 500 mm 2040 V-Slot + 3x 450 mm MGN12H Rails"] --> COREXY["Dual-Plane CoreXY: 2x Stationary Rear NEMA 17 + 10 mm GT2 Belts (Z=138 / Z=120 mm)"]
    COREXY --> CAR["Universal X-Carriage: 45° Dovetail + 40x40 mm M5 Grid + GX16-4 Umbilical"]
    CAR --> T1["Phase 1A: 5W/10W Diode Laser (Manual Z-Focus + Air Assist + 400x400 Honeycomb)"]
    CAR --> T2["Phase 1B: Spring Pen / Etch-Resist PCB Plotter (Zero-Hazard Calibration & Plotting)"]
    CAR --> T3["Phase 2: 3-Axis Z-Actuator (3rd NEMA 17 + T8 Leadscrew + ER11 Spindle + Z-Probe)"]
    T1 --> CTRL["Motion Controller: MKS DLC32 v2.1 (ESP32 FluidNC) OR STM32F446/F411 (grblHAL)"]
    T2 --> CTRL
    T3 --> CTRL
```

---

## Full 3D Showcase, Renders & Interactive Models

Every structural component is modeled parametrically in OpenSCAD ([`cad/params.scad`](cad/params.scad), [`cad/printed_parts.scad`](cad/printed_parts.scad), [`cad/machine_showcase.scad`](cad/machine_showcase.scad)) with all 17 printable parts constrained to **`≤ 180 mm`** for single-plate printing on an Ender 3 V2 or comparable `220 × 220 mm` FDM printer.

| Phase 1A: CoreXY Diode Laser (`360 × 330 mm`) | Phase 1B: Pen & PCB Marker Plotter |
| :---: | :---: |
| ![Phase 1 Diode Laser](media/renders/hero_laser_iso.png) | ![Phase 1 Pen Plotter](media/renders/hero_plotter_iso.png) |

| Phase 2: 3-Axis PCB Isolation CNC (`360 × 290 × 50 mm`) | Dual-Plane Rear CoreXY Motor Pedestals (`Z=138 / Z=120 mm`) |
| :---: | :---: |
| ![Phase 2 3-Axis PCB CNC](media/renders/hero_pcb_cnc_3axis_iso.png) | ![Rear CoreXY Motors](media/renders/detail_corexy_rear_motors.png) |

| Quick-Change `45°` Dovetail X-Carriage | Dual-Plane Belt Routing Top Overview |
| :---: | :---: |
| ![Quick-Change Toolhead](media/renders/detail_modular_toolhead_closeup.png) | ![Top Belt Overview](media/renders/overview_top_belts.png) |

### Interactive GitHub 3D Previews (`.stl`)
Click any full-assembly STL below to inspect it directly in GitHub's native 3D viewer:
- [`stl/showcase/corexy_machine_laser.stl`](stl/showcase/corexy_machine_laser.stl) — Complete assembly configured for **Diode Laser Cutting/Engraving**
- [`stl/showcase/corexy_machine_pen_plotter.stl`](stl/showcase/corexy_machine_pen_plotter.stl) — Complete assembly configured for **Pen / Etch-Resist PCB Plotting**
- [`stl/showcase/corexy_machine_3axis_pcb_cnc.stl`](stl/showcase/corexy_machine_3axis_pcb_cnc.stl) — Complete assembly upgraded to **3-Axis PCB Isolation CNC**

---

## Mechanical Design: Dual-Plane CoreXY & `10 mm` GT2 Tradeoffs

Selecting the motion topology for a dual-purpose laser/CNC desktop machine balances high-speed raster agility against cutting stiffness:

| Criterion | **CoreXY + `10 mm` GT2 + `MGN12H`** *(Selected)* | Cartesian (V-Wheels) | Full Leadscrew CNC (`SFU` / `T8`) |
| :--- | :--- | :--- | :--- |
| **Laser Engraving Speed** | **High (`9,000 mm/min`, low moving mass)** | Moderate (moving X motor mass) | Low (`~1,500 mm/min`) |
| **Gantry Squareness / Anti-Racking** | **High** (coupled dual-rail Y drive) | Prone to racking on single Y motor | Very High |
| **Light PCB Copper Milling (`0.05 mm` depth)** | **Capable** (`MGN12H` rigidity + `10 mm` GT2) | Insufficient stiffness | Optimal |
| **Heavy Aluminum / Hardwood Routing** | **Not targeted** (belt compliance under heavy loads) | Not targeted | Capable |
| **XY Stepper Count** | **2× NEMA 17 (stationary rear)** | 2–3× NEMA 17 (moving X motor) | 3–4× NEMA 17/23 |

![Dual-Plane CoreXY Belt Routing Blueprint](media/diagrams/corexy_belt_routing_diagram.png)

> **Design Scope:** The `10 mm` GT2 Dual-Plane CoreXY + `MGN12H` architecture is optimized for **high-speed diode laser processing, precision plotting, and shallow copper-clad PCB isolation milling (`0.05–0.08 mm` cut depth)** — not heavy metal or deep hardwood routing.

---

## Controller & Firmware Architecture

The electronics bay accommodates two complete, documented 32-bit motion-control paths — both compatible with **LightBurn**, **LaserGRBL**, **Candle**, and **bCNC**:

| Feature | **Option A: `MKS DLC32 v2.1` (ESP32 + FluidNC)** *(Primary)* | **Option B: `STM32F446RE` / `F411` (`grblHAL`)** *(Alternative)* |
| :--- | :--- | :--- |
| **Hardware Integration** | Integrated `24V → 5V` regulator, 3× TMC2209 sockets, and native `5V` TTL Laser PWM | `Nucleo-64` / `Black Pill` + `3.3V`-modded CNC Shield v3 + external `24V → 5V` buck + `3.3V → 5V` PWM level shifter |
| **Configuration** | Human-readable YAML ([Phase 1 Laser](firmware/fluidnc/config_phase1_corexy_laser.yaml) / [Phase 2 CNC](firmware/fluidnc/config_phase2_corexy_pcb_cnc.yaml)) + Wi-Fi WebUI | Bare-metal `.bin` via [grblHAL Web Builder](https://svn.io-engineering.com:8443/) + standard `$$` parameters ([STM32 Guide](firmware/grblhal_stm32/README.md)) |
| **Step Rate & Control** | Smooth 32-bit CoreXY kinematics with native Wi-Fi job upload | Deterministic 100+ kHz bare-metal ARM Cortex-M4 with extensible custom I/O |

| Option A: MKS DLC32 v2.1 (ESP32 + FluidNC) | Option B: STM32F446RE / F411 (`grblHAL`) |
| :---: | :---: |
| ![MKS DLC32 Wiring](media/diagrams/wiring_schematic_mks_dlc32.png) | ![STM32 grblHAL Wiring](media/diagrams/wiring_schematic_stm32_grblhal.png) |

---

## Bill of Materials (BOM) & Cost Breakdown

*(Full itemized part specifications, quantities, and alternatives are documented in [`docs/BOM.md`](docs/BOM.md).)*

### Phase 1 — Structural Frame & CoreXY Motion (`~€115 – €145`)
| Qty | Component | Specification | Est. Cost |
| :---: | :--- | :--- | :---: |
| **1** | **MDF Baseboard** | `600 × 600 × 18 mm` + 4× vibration-damping rubber feet | €15 |
| **5** | **2040 V-Slot Extrusions** | `500 mm` length (all identical — zero cutting required) | €35 |
| **3** | **MGN12H Linear Rails** | `450 mm` length with long MGN12H carriage blocks | €42 |
| **6 m** | **GT2 Timing Belt (`10 mm`)** | Fiberglass-reinforced `10 mm` width (high-stiffness CoreXY) | €13 |
| **2 + 12** | **20T GT2 Pulleys (`5 mm` bore)** | `2×` Drive + `8×` Toothed Idlers + `4×` Smooth Idlers (`10 mm` width) | €23 |
| **2** | **NEMA 17 Stepper Motors** | `1.8°`, `Ø5 mm` shaft (`40–48 mm` body, stationary rear XY) | €22 |
| **Set** | **Fasteners & Drag Chain** | M3/M5 SHCS, 20-series T-nuts, `4.5 × 25 mm` wood screws, `10 × 20 mm` drag chain | €21 |

### Phase 1 — Electronics, Laser Head & Safety (`~€165 – €240`)
| Qty | Component | Specification | Est. Cost |
| :---: | :--- | :--- | :---: |
| **1** | **Controller + 3× TMC2209** | `MKS DLC32 v2.1` (ESP32) *or* `STM32F446RE Nucleo` + modded CNC Shield v3 | €34 |
| **1** | **Power, E-Stop & Switches** | `24V 10A` (240W) PSU + Latching `NC` E-Stop + `3× KW12-3` NC limits + `GX16-4` | €35 |
| **1** | **5W or 10W Diode Laser** | `450 nm` module (`24V` preferred, `40×40` / `33×33 mm` body + air-assist nozzle) | €85–€135 |
| **1** | **Metal Honeycomb Bed** | `400 × 400 × 20 mm` steel/aluminum honeycomb + solid bottom reflector plate | €28 |
| **1** | **Safety Goggles & Air Assist** | Certified **OD6+ @ 190–540 nm** laser safety glasses + `≥ 30 L/min` air pump | €43 |

### Phase 2 — 3-Axis PCB Isolation Milling Add-On (`+€70 – €90`)
- **3rd NEMA 17 stepper**, **`T8` leadscrew (`150 mm`) + anti-backlash nut**, **2× `Ø8 × 150 mm` linear rods + `2× LM8UU`**, `608ZZ` thrust bearing, **`775` / `300W` ER11 collet spindle (`Ø44 mm`)**, carbide V-bits (`20°/30° 0.1 mm`), and **copper Z-probe clip**.

---

## 3D-Printed Parts & Fabrication Specs

*(Complete 17-part print table and workshop tool list: [`docs/TOOLS_AND_PRINTING.md`](docs/TOOLS_AND_PRINTING.md).)*

- **Printable Envelope:** All 17 structural STL parts in [`stl/printed_parts/`](stl/printed_parts) fit comfortably within `180 × 180 mm` (`~800 g` total filament).
- **Recommended Materials:** **PETG** for motor pedestals (`06`, `07`) and toolhead/Z mounts (`11`, `12`, `14`, `15`) to resist continuous `55–65°C` thermal creep; **PETG or PLA+** for corner risers, tensioner sleds, endstop brackets, and enclosure.
- **Slicer Profile (`0.4 mm` nozzle):** `0.20 mm` layer height, **`4–5` perimeters** (`1.6–2.0 mm` structural wall thickness), **`35–45%` Gyroid infill** (`50%` on the universal X-carriage and Z-axis frame).

---

## Assembly, Wiring & Calibration Overview

Full step-by-step mechanical, electrical, and calibration procedures are provided in dedicated technical guides:

- **Wiring & Electronics ([`docs/WIRING.md`](docs/WIRING.md)):** `24V` bus + `NC` E-stop cutoff, NEMA 17 coil identification, TMC2209 `Vref` tuning (`0.85–0.95 V` for `~0.9 A RMS`), fail-safe `NC` limit switch wiring, and unified `GX16-4` toolhead pinout (`+V`, `GND`, `TTL PWM`, `Z-Probe`).
- **Assembly & Calibration ([`docs/ASSEMBLY_AND_CALIBRATION.md`](docs/ASSEMBLY_AND_CALIBRATION.md)):** Diagonal squaring of the `2040` frame (`≤ 0.5 mm` delta), `MGN12H` PTFE lubrication and self-alignment, equal-tension CoreXY belt balancing, zero-hazard Pen Plotter `100 × 100 mm` calibration run, and Phase 2 FlatCAM + `G38.2` height-map auto-leveling for copper PCBs.

---

## Mandatory Safety Requirements

> [!CAUTION]
> **Class 4 Laser Hazard (`450 nm`) & Fire Risk**
> - **Always** wear certified **OD6+ @ 190–540 nm** laser safety goggles whenever the diode laser is powered.
> - **Never** operate the laser directly over bare MDF — a metal `400 × 400 mm` honeycomb bed with an underlying aluminum/steel reflector sheet is mandatory, and the machine must never run unattended.

> [!WARNING]
> **Hazardous Materials & Dust Control**
> - **Never laser-cut PVC, vinyl, faux leather, polycarbonate, or FR4 fiberglass PCBs** — they release corrosive hydrochloric acid (`HCl`) and toxic cyanide fumes that endanger health and destroy steel linear rails.
> - Produce PCBs exclusively via **Phase 1 etch-resist marker plotting** or **Phase 2 mechanical isolation milling** with active dust extraction or wet-milling dust suppression.

Review the complete safety reference in [`docs/SAFETY.md`](docs/SAFETY.md) prior to commissioning.

---

## Rebuilding CAD Models & Visual Assets

All dimensions are centrally controlled in [`cad/params.scad`](cad/params.scad). To regenerate the printable STLs, full-machine showcase STLs, Three.js viewer sub-meshes, and rendered documentation figures:

```bash
python scripts/build_assets.py       # Rebuilds all OpenSCAD STLs & showcase renders
python scripts/generate_diagrams.py  # Rebuilds CoreXY belt & wiring schematics
python scripts/serve_viewer.py       # Serves the interactive Three.js simulator locally
```

---

## Repository Structure

```text
modular-xy-tool-machine/
├── cad/
│   ├── params.scad                     # Single-source parametric machine dimensions
│   ├── printed_parts.scad              # All 17 Ender 3 V2 printable structural parts
│   └── machine_showcase.scad           # Complete machine assemblies (Laser / Plotter / CNC)
├── stl/
│   ├── printed_parts/                  # 17 print-ready structural STLs (<= 180 mm)
│   └── showcase/                       # Full-machine STLs for direct 3D preview
├── docs/
│   ├── index.html                      # Interactive Three.js CoreXY 3D simulator
│   ├── models/                         # Modular PBR STL meshes for the 3D simulator
│   ├── BOM.md                          # Complete itemized Bill of Materials
│   ├── WIRING.md                       # Power, TMC2209 Vref, GX16-4 & STM32 schematics
│   ├── ASSEMBLY_AND_CALIBRATION.md     # Mechanical build, CoreXY tension & PCB height-map guide
│   ├── TOOLS_AND_PRINTING.md           # Workshop tools & 17-part FDM print checklist
│   └── SAFETY.md                       # Class 4 laser, fire & FR4 dust safety protocol
├── firmware/
│   ├── fluidnc/                        # Phase 1 Laser & Phase 2 PCB CNC YAML configs
│   └── grblhal_stm32/                  # STM32F446RE / F411 pinout & grblHAL setup
├── media/
│   ├── corexy_live_simulation.gif      # Live animated Dual-Plane CoreXY kinematics preview
│   ├── renders/                        # High-resolution CAD renders & hero showcase banner
│   └── diagrams/                       # Dual-plane CoreXY belt & controller wiring schematics
├── scripts/
│   ├── build_assets.py                 # Automated OpenSCAD STL & render pipeline
│   ├── generate_diagrams.py            # Programmatic schematic & belt-routing generator
│   ├── generate_live_gif.py            # Live CoreXY kinematics GIF generator
│   └── serve_viewer.py                 # Local HTTP server for the 3D simulator
├── launch_3d_viewer.bat
├── LICENSE
└── README.md
```

---

## License

Released under the [MIT License](LICENSE).
