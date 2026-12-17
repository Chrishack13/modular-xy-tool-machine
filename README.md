# Modular CoreXY Desktop Tool Machine (2-Axis Laser → 3-Axis PCB CNC)

[![CAD](https://img.shields.io/badge/CAD-OpenSCAD%20Parametric-f97316?style=for-the-badge)](cad/machine_showcase.scad)
[![3D Printable](https://img.shields.io/badge/3D%20Print-Ender%203%20V2%20PETG-22c55e?style=for-the-badge)](stl/printed_parts)
[![Firmware](https://img.shields.io/badge/Firmware-FluidNC%20%7C%20grblHAL%20STM32-38bdf8?style=for-the-badge)](firmware)
[![License: MIT](https://img.shields.io/badge/License-MIT-94a3b8?style=for-the-badge)](LICENSE)

![Modular CoreXY Desktop Tool Machine Showcase](media/renders/showcase_banner.png)

> **Launch the interactive 3D assembly explorer locally:**
> ```bash
> python -m http.server 8000 -d docs
> ```
> Then open **`http://localhost:8000`** in your browser to orbit the full machine, swap between the **10W Diode Laser**, **Pen / PCB Plotter**, and **3-Axis PCB CNC Spindle**, jog live `X / Y / Z` sliders, and slide the quick-change dovetail toolhead off the carriage!

---

## Project Overview & Design Philosophy

This is a **from-scratch, open-source 2-axis CoreXY desktop tool machine** built on a **`600 × 600 × 18 mm` MDF baseboard**, engineered specifically so you can:

1. **Reuse your existing 2× NEMA 17 stepper motors & Ender 3 V2 3D printer** (all 17 printed parts fit comfortably on a `220 × 220 mm` bed).
2. **Avoid cutting metal or linear rails:** Uses **5× identical `500 mm` 2040 V-Slot extrusions** and **3× identical `450 mm` MGN12H steel linear rails** right out of the box.
3. **Eliminate gantry racking & moving motor weight:** Stationary rear NEMA 17s drive a **dual-plane orthogonal (`Z = 138 mm / 120 mm`) `10 mm` GT2 CoreXY belt system** with zero belt twist and zero rubbing.
4. **Swap toolheads in under 60 seconds:** A universal **`45°` dovetail + `40 × 40 mm` M5 quick-change X-carriage** + **`GX16-4` aviation umbilical** lets you start with a **Diode Laser Cutter/Engraver** (or **Safe Pen/PCB Marker Plotter**) and upgrade later to a **Motorized 3-Axis Z-Actuator + ER11 Spindle** for copper PCB isolation milling.

---

## Key Specifications

| Parameter | Specification |
| :--- | :--- |
| **Footprint** | `600 × 600 mm` MDF baseboard (`18 mm` thick) |
| **Working Area (Phase 1 Laser / Plotter)** | **`360 × 330 mm`** centered over `400 × 400 × 20 mm` honeycomb bed |
| **Working Area (Phase 2 3-Axis PCB CNC)** | **`360 × 290 × 50 mm`** (with Z-probe height-map auto-leveling) |
| **Frame** | `5× 500 mm` `2040 V-Slot` Aluminum Extrusions (zero cutting) |
| **Linear Motion** | `3× 450 mm` `MGN12H` steel linear rails |
| **Kinematics & Belts** | Dual-Plane CoreXY (`Z_A = 138 mm`, `Z_B = 120 mm`), `10 mm` GT2 belts, `20T` pulleys (`80.0 steps/mm` @ `1/16`) |
| **Primary Controller ("Brain")** | **MKS DLC32 v2.1 (`ESP32` + `FluidNC`)** + `TMC2209` + `24V 10A` PSU |
| **STM32 Alternative Controller** | **STM32F446RE Nucleo-64 / STM32F411 Black Pill (`grblHAL`)** + modded CNC Shield v3 + `3.3V→5V` TTL buffer |
| **3D Printed Parts** | `17` parametric parts (`~800 g` PETG/PLA+, all `<= 180 mm`) |

---

## 3D CAD Gallery & Engineering Blueprints

| Phase 1: Diode Laser | Phase 1: Safe Pen Plotter | Phase 2: 3-Axis PCB CNC |
| :---: | :---: | :---: |
| ![Laser Mode](media/renders/hero_laser_iso.png) | ![Plotter Mode](media/renders/hero_plotter_iso.png) | ![PCB CNC Mode](media/renders/hero_pcb_cnc_3axis_iso.png) |

| Dual-Plane Rear CoreXY Motors | Quick-Change Dovetail Toolhead | Top-Down Belt Routing |
| :---: | :---: | :---: |
| ![Rear Motors](media/renders/detail_corexy_rear_motors.png) | ![Toolhead Exploded](media/renders/detail_modular_toolhead_closeup.png) | ![Top Belts](media/renders/overview_top_belts.png) |

---

## Controller ("Brain") Comparison: MKS DLC32 vs STM32

Can you build the controller from scratch using an **STM32**? **Yes — absolutely.** Both options are fully documented in this repository:

| Feature | **MKS DLC32 v2.1 (`ESP32` + `FluidNC`)** — *Recommended* | **STM32F446RE / STM32F411 (`grblHAL`)** — *DIY Embedded* |
| :--- | :--- | :--- |
| **Setup Speed** | Plug-and-play YAML config, built-in `24V→5V` buck, native `5V` laser PWM port | Requires external `24V→5V` buck + `3.3V` CNC Shield mod + `3.3V→5V` laser TTL shifter |
| **Connectivity** | Wi-Fi WebUI + USB-C + SD card standalone | USB Virtual COM (rock-solid real-time hardware timers) |
| **Software Compatibility** | LightBurn, LaserGRBL, Candle, bCNC | LightBurn, LaserGRBL, Candle, bCNC |
| **Best For** | Getting cutting & milling fast with zero electronics debugging | Leveraging your STM32 skills or adding custom DRO/CAN/encoder peripherals |

---

## Repository Index

| Folder / File | Description |
| :--- | :--- |
| [`docs/BOM.md`](docs/BOM.md) | Complete itemized Part List (already owned vs Phase 1 vs Phase 2 PCB upgrade, ~€315–€385 total w/ 10W laser) |
| [`docs/TOOLS_AND_PRINTING.md`](docs/TOOLS_AND_PRINTING.md) | Workshop tool list + Ender 3 V2 slicer settings & checklist for all 17 printable STLs |
| [`docs/WIRING.md`](docs/WIRING.md) | Wire-by-wire pinouts, coil pairing, TMC2209 Vref tuning, GX16-4 umbilical, and E-Stop |
| [`docs/ASSEMBLY_AND_CALIBRATION.md`](docs/ASSEMBLY_AND_CALIBRATION.md) | Step-by-step build, squaring, belt tensioning, calibration, PCB height-mapping, and difficulties vs easy parts |
| [`docs/SAFETY.md`](docs/SAFETY.md) | **Mandatory** OD6+ eye protection, MDF fire prevention, toxic laser blacklist (NO PVC/FR4), and dust extraction |
| [`cad/`](cad/) | Parametric OpenSCAD source files ([`params.scad`](cad/params.scad), [`printed_parts.scad`](cad/printed_parts.scad), [`machine_showcase.scad`](cad/machine_showcase.scad)) |
| [`stl/printed_parts/`](stl/printed_parts/) | Ready-to-slice binary `.stl` files (`01` through `17`) sized for Ender 3 V2 |
| [`stl/showcase/`](stl/showcase/) | Full-machine 3D assembly `.stl` models for Laser, Plotter, and 3-Axis PCB CNC |
| [`firmware/fluidnc/`](firmware/fluidnc/) | Ready-to-flash FluidNC YAML configs for Phase 1 Laser & Phase 2 PCB CNC |
| [`firmware/grblhal_stm32/`](firmware/grblhal_stm32/README.md) | `grblHAL` STM32F446RE / STM32F411 pinouts, `3.3V→5V` TTL schematic & `$$` settings |
| [`media/diagrams/`](media/diagrams/) | High-resolution wiring schematics (MKS DLC32 + STM32) and CoreXY belt blueprint |
| [`docs/index.html`](docs/index.html) | Interactive Three.js 3D assembly viewer |
| [`scripts/`](scripts/) | Automated OpenSCAD STL/PNG builder ([`build_assets.py`](scripts/build_assets.py)) & diagram generator ([`generate_diagrams.py`](scripts/generate_diagrams.py)) |
