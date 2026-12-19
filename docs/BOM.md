# Bill of Materials (BOM) — Modular CoreXY Tool Machine

This BOM specifies all hardware required to build the platform around a **`600 × 600 × 18 mm` MDF baseboard**, standard **NEMA 17 steppers**, an **FDM 3D printer (`220 × 220 mm` bed)**, and **uncut off-the-shelf `500 mm` extrusions and `450 mm` linear rails** (zero metal cutting required).

---

## 0. Base Fabrication Equipment & Standard Steppers

| Qty | Item | Notes |
| :---: | :--- | :--- |
| **2** | **NEMA 17 Stepper Motors** (40–48 mm body, 1.8°, 5 mm shaft) | Mounted stationary at rear (`Motor A` & `Motor B`). Check shaft length (`>= 20 mm`) for 20T pulley. |
| **1** | **FDM 3D Printer (`>= 220 × 220 mm`, e.g. Ender 3 V2)** | Prints all 17 structural brackets, mounts, carriage, toolheads, and electronics box (`~800 g` PETG/PLA+). |

---

## 1. Phase 1 — Core Mechanical & Motion (~€115–€145)

### 1.1 Baseboard & Linear Frame (Zero Cutting!)
| Qty | Part | Exact Specification | Est. Unit (€) | Subtotal (€) |
| :---: | :--- | :--- | :---: | :---: |
| **1** | **MDF Baseboard** | `600 × 600 × 18 mm` (cut to size at local hardware store / Leroy Merlin) | €12.00 | €12.00 |
| **4** | **Rubber Vibration Feet** | `Ø25–30 mm` stick-on or screw-on rubber bumpers | €0.75 | €3.00 |
| **5** | **2040 V-Slot Aluminum Extrusions** | **`500 mm` length** (all 5 identical: 2× Y-rails, Front, Rear, Moving X-Gantry) | €7.00 | €35.00 |
| **3** | **MGN12H Linear Rails + Blocks** | **`450 mm` length**, MGN12H (long carriage block, 20×20 mm M3 holes) | €14.00 | €42.00 |

### 1.2 CoreXY Belts, Pulleys & Idlers
| Qty | Part | Exact Specification | Est. Unit (€) | Subtotal (€) |
| :---: | :--- | :--- | :---: | :---: |
| **6 m** | **GT2 Timing Belt (10 mm wide!)** | **10 mm wide** fiberglass-reinforced PU or neoprene (NOT 6 mm — stiffer for PCB Phase 2!) | €2.20/m | €13.20 |
| **2** | **GT2 20T Drive Pulleys** | `5 mm` bore, `10 mm` belt width, dual grub screws | €2.00 | €4.00 |
| **8** | **GT2 20T Toothed Flanged Idlers** | `5 mm` bore, `10 mm` belt width (contact tooth side of belt) | €1.60 | €12.80 |
| **4** | **GT2 20T Smooth Flanged Idlers** | `5 mm` bore, `10 mm` belt width (contact smooth back of belt) | €1.60 | €6.40 |

### 1.3 Fasteners & Cable Management
| Qty | Part | Exact Specification | Est. Subtotal (€) |
| :---: | :--- | :--- | :---: |
| **40** | **M3 × 8 mm & M3 × 10 mm SHCS** | MGN12H rail-to-2040 & carriage-to-printed-part bolts | €3.50 |
| **40** | **M3 T-Nuts (Drop-in, 20-series)** | For mounting MGN12H rails onto 2040 V-slots | €4.00 |
| **30** | **M5 × 10 mm & M5 × 12 mm SHCS** | Frame corners, motor mounts, toolhead grid | €3.50 |
| **30** | **M5 T-Nuts (Hammer / Drop-in, 20-series)** | 2040 frame accessories & endstop mounts | €3.50 |
| **16** | **M5 × 25 mm / 30 mm Bolts + Nyloc Nuts** | Idler axles & front tensioner sled bolts | €3.50 |
| **24** | **4.5 × 25 mm Wood Screws** (or M5 inserts) | Bolting printed corner risers & motor pedestals to 18 mm MDF | €2.50 |
| **1 m** | **10 × 20 mm Cable Drag Chain** | Routes toolhead umbilical cleanly along X/Y | €5.00 |

---

## 2. Phase 1 — Electronics & Controller (~€55–€85, excl. Laser)

### Option A: Recommended Plug-and-Play Controller (MKS DLC32 + ESP32 + FluidNC)
| Qty | Part | Exact Specification | Est. Subtotal (€) |
| :---: | :--- | :--- | :---: |
| **1** | **MKS DLC32 v2.1 Mainboard** | ESP32 controller + built-in 24V→5V buck + Wi-Fi + dedicated 5V laser PWM | €22.00 |
| **3** | **TMC2209 Stepper Drivers** | Buy 3 now (use 2 for X/Y, keep 1 ready for Phase 2 Z-axis) | €12.00 |
| **1** | **24V 10A (240W) Switching PSU** | MeanWell LRS-240-24 or similar enclosed metal cage PSU | €22.00 |
| **1** | **Emergency Stop Mushroom Switch** | Latching **NC** (Normally Closed) 22 mm panel switch + box (`>= 10A DC`) | €6.00 |
| **3** | **KW12-3 Microswitch Endstops** | 3-pin lever switches wired **Normally Closed (COM + NC)** | €3.00 |
| **1** | **GX16-4 Aviation Connector Pair** | Male + Female 4-pin quick-disconnect for modular toolhead umbilical | €3.50 |
| **1** | **24V → 12V 5A Buck Converter** | *Only needed if your diode laser is 12V instead of 24V!* | €5.00 |

### Option B: STM32 Alternative (`STM32F446RE` / `F411` + `grblHAL`)
| Qty | Part | Exact Specification | Est. Subtotal (€) |
| :---: | :--- | :--- | :---: |
| **1** | **STM32F446RE Nucleo-64** (or F411 Black Pill) | 180 MHz ARM Cortex-M4 (`grblHAL` native CoreXY firmware) | €14.00 |
| **1** | **Arduino CNC Shield v3** | Modified for **3.3V VDD logic** + 3× TMC2209 | €6.00 |
| **1** | **24V → 5V 2A Buck + 74HCT125 / 2N2222** | 5V logic rail + `3.3V → 5V` TTL PWM laser level shifter | €4.50 |

---

## 3. Phase 1 — Diode Laser Module & Mandatory Safety (~€110–€170)

| Qty | Part | Exact Specification | Est. Subtotal (€) |
| :---: | :--- | :--- | :---: |
| **1** | **5W or 10W Optical Output Diode Laser** | e.g., **Tree / Laser Tree LT-80W-AA / Atomstack M50 / Neje A40640** (`24V` preferred; `40×40` or `33×33 mm` body + built-in air-assist nozzle) | €85–€135 |
| **1** | **400 × 400 × 20 mm Metal Honeycomb Bed** | Steel/aluminum grid + aluminum reflector plate underneath (**MANDATORY to stop MDF fires!**) | €28.00 |
| **1** | **Certified OD6+ 450 nm Laser Safety Goggles** | Real **OD6+ @ 190–540 nm** (e.g. Cloudray / NoIR / Eagle Pair — **DO NOT use cheap €3 green/red plastic glasses!**) | €25.00 |
| **1** | **Air-Assist Aquarium Pump + 6 mm Silicone Tube** | `>= 30 L/min` diaphragm pump (keeps smoke off lens & doubles cutting speed) | €18.00 |

> **Safe Calibration Toolhead (Pen Plotter):** Uses a standard **Sharpie Fine Point / Edding 140S PCB Etch-Resist Marker** + a `Ø14 mm` ballpoint compression spring (`~€2`). Zero laser hazard while testing homing, squaring, and G-code!

---

## 4. Phase 2 Upgrade — 3-Axis PCB Isolation Milling (~€65–€90)

Additional components required to add the **3rd Z-Axis Spindle Toolhead**:

| Qty | Part | Exact Specification | Est. Subtotal (€) |
| :---: | :--- | :--- | :---: |
| **1** | **3rd NEMA 17 Stepper Motor** | 40 mm body, 1.8° (mounts atop `14_toolhead_z_axis_spindle_frame.stl`) | €11.00 |
| **1** | **T8 Leadscrew (`150 mm`) + Anti-Backlash Brass Nut** | `T8×2` (1-start, 2 mm lead — high Z-torque) or `T8×8` | €7.00 |
| **1** | **5 mm → 8 mm Flexible Shaft Coupling** | Connects Z-motor shaft to T8 leadscrew | €2.50 |
| **2** | **Ø8 × 150 mm Hardened Smooth Rods + 2× LM8UU** | Linear guides for Z-axis carriage | €8.00 |
| **1** | **608ZZ Bearing** | Bottom thrust support for T8 leadscrew | €1.00 |
| **1** | **775 Motor + ER11 Collet Spindle (or 300W 48V ER11)** | `12,000 RPM` DC spindle (`Ø44 mm` body) + `1/8" (3.175 mm)` ER11 collet + PWM speed driver | €28.00 |
| **1 set** | **Carbide PCB V-Bits + Endmills** | `10×` `0.1 mm / 20°` or `30°` V-bits (`3.175 mm` shank) + `0.8 mm` drill bits | €9.00 |
| **1** | **Z-Probe Alligator Clip Lead** | 2-wire cable from `GX16 Pin 4` + `GND` to copper FR4 board & V-bit | €2.00 |
| **1** | **Spoilboard MDF/Acrylic Sub-plate** | `200 × 200 × 10 mm` flat sacrificial plate clamped onto bed | €4.00 |

---

## Budget Summary

| Build Milestone | Estimated Cost |
| :--- | :---: |
| **Phase 1 Frame + Motion + Electronics (excluding laser)** | **~€180 – €230** |
| **Phase 1 Complete w/ 10W Laser + Honeycomb + OD6+ Goggles + Air Assist** | **~€315 – €385** |
| **Phase 2 Add-on (3-Axis Z-Actuator + ER11 PCB Spindle + V-Bits)** | **+ €70 – €90** |
