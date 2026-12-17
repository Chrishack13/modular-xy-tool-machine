# Assembly, Calibration & Engineering Tradeoffs Guide

---

## 1. Dual-Plane CoreXY Belt Architecture

![Dual-Plane CoreXY Belt Routing Blueprint](../media/diagrams/corexy_belt_routing_diagram.png)

- **Plane A (Upper, `Z = 138.0 mm`, Cyan):** Driven by **Motor A (Rear-Left)**.
- **Plane B (Lower, `Z = 120.0 mm`, Amber):** Driven by **Motor B (Rear-Right)**.
- Because the two planes are separated by **`18 mm` vertically**, the belts **never cross or rub**, and **never twist 90°** anywhere in the machine.

---

## 2. Step-by-Step Mechanical Assembly

### Step 1: Prepare & Square the `600 × 600 × 18 mm` MDF Baseboard
1. Attach the 4 rubber feet under the corners of the MDF.
2. Seal the MDF edges/top with two coats of matte polyurethane or water-based varnish (optional, prevents humidity warping).
3. Draw centerlines (`X = 0`, `Y = 0`) and mark the 4 corner 2040 frame centers at **`(±260, ±240) mm`**.

### Step 2: Assemble & Square the `500 mm` 2040 Frame
1. Insert the `03_front_belt_tensioner_sled_x2` sleds (with `20T` smooth idlers on `M5×25` bolts) into `01_corner_riser_front_left` and `02_corner_riser_front_right`.
2. Loosely bolt the 4× `500 mm` 2040 extrusions into the Front & Rear corner risers (`Left Y`, `Right Y`, `Front`, `Rear`).
3. Measure the **two outer diagonals** from Front-Left corner to Rear-Right corner and Front-Right corner to Rear-Left corner. Tap gently until the diagonals match within **`<= 0.5 mm`**.
4. Tighten all 2040 bolts, then screw the 4 corner risers firmly into the MDF baseboard.

### Step 3: Clean, Lubricate & Mount the `450 mm` MGN12H Linear Rails
1. **Do NOT slide the MGN12H block off the rail!** Keep the plastic dummy rail inside if ever removed, or you will spill 30 tiny steel balls.
2. Wipe off the factory anti-rust oil, pack a small amount of Super Lube PTFE grease into the end wiper port, and cycle the carriage smoothly.
3. Bolt both Y-axis `MGN12H` rails onto the top center T-slot of the Left & Right 2040 beams (`M3×8 mm` + M3 T-nuts every 2nd hole). Snug lightly, slide the X-gantry across end-to-end to self-align parallelism, then torque tight!

### Step 4: Mount X-Gantry, XY Joiners & Rear NEMA 17 Pedestals
1. Bolt `08_xy_gantry_joiner_left` and `09_xy_gantry_joiner_right` to the Y-MGN12H blocks (`4× M3×8`), install the 4 staggered joiner idlers (`20T`), and bolt the `500 mm` X-gantry 2040 beam between them.
2. Mount the 3rd `MGN12H` rail on the lower front T-slot of the X-gantry (`Z = 120 mm`), and bolt `10_x_carriage_universal_plate` onto its carriage block.
3. Bolt `06_nema17_motor_mount_A` (`X = -190, Y = +276`) and `07_nema17_motor_mount_B` (`X = +190, Y = +276`) to the MDF and rear crossbar, with the `20T` drive pulleys aligned to `Z = 138 mm` (A) and `Z = 120 mm` (B).

### Step 5: Thread & Equal-Tension the `10 mm` GT2 Belts
1. Follow the Cyan (`Z = 138 mm`) and Amber (`Z = 120 mm`) paths in the diagram above. Lock both ends into the rear clamp tower of `10_x_carriage_universal_plate` using M3 pinch bolts.
2. Tighten both front tensioner sleds equally until the belts have a clean low bass twang (do NOT over-tighten until MGN12H carriages bind!).
3. **CoreXY Squaring Check:** Push the X-gantry forward/back by hand. If the X-beam skews slightly relative to the Y-rails, adjust one front tensioner by 1/2 turn until both belts share identical tension.

---

## 3. Calibration Sequence (Safe Pen Plotter First!)

1. **Dry-Run Motion:** Flash [`config_phase1_corexy_laser.yaml`](../firmware/fluidnc/config_phase1_corexy_laser.yaml) onto the MKS DLC32 (or `grblHAL` on STM32). Jog `+X`, `-X`, `+Y`, `-Y` **with no laser connected**:
   - If `X` moves diagonally → one stepper cable is unplugged or reversed.
   - If `X` and `Y` axes are swapped → swap `Motor A` and `Motor B` plugs.
   - If `+X` moves `-X` → invert `direction_pin` in YAML (or `$3` in `grblHAL`).
2. **Pen Plotter Test:** Slide `13_toolhead_pen_plotter_mount` onto the universal dovetail carriage with a Sharpie. Run a `100 × 100 mm` calibration square and measure with calipers (`100.0 ± 0.2 mm`).
3. **Laser Swap & Focus:** Disconnect power, swap to `11_toolhead_laser_mount_body` + `12_toolhead_laser_focus_slider`, plug in the `GX16-4` umbilical, put on **OD6+ goggles**, and perform a ramp-focus test on scrap cardboard over the **400 × 400 mm honeycomb bed**.

---

## 4. Phase 2: 3-Axis PCB Isolation Milling Workflow

1. Swap onto the dovetail carriage: `14_toolhead_z_axis_spindle_frame` + `15_toolhead_z_axis_spindle_clamp` + 3rd NEMA 17 + ER11 spindle.
2. Load [`config_phase2_corexy_pcb_cnc.yaml`](../firmware/fluidnc/config_phase2_corexy_pcb_cnc.yaml).
3. Clamp an `FR4` single-sided copper PCB flat onto a `10 mm` MDF/acrylic spoilboard using double-sided tape.
4. Export Gerber traces from **KiCad** → generate isolation G-code (`0.05–0.08 mm` cut depth) in **FlatCAM**.
5. **Crucial Step — Height-Map Auto-Leveling:** Connect the `GX16 Pin 4` Z-probe clip to the copper board and ground clip to the V-bit. Use **Candle** or **bCNC** to probe a `10 × 10 mm` mesh across the PCB (`G38.2`) — this mathematically compensates for `0.1 mm` PCB bow so you get crisp `0.25 mm` SMD traces!

---

## 5. Honest Engineering Assessment: Easy vs Difficult Parts

| Aspect | Difficulty | Engineering Reality |
| :--- | :---: | :--- |
| **Frame & Rail Assembly** | **Easy** | Zero cutting required (`5× 500 mm` 2040 + `3× 450 mm` MGN12H). Bolts together like industrial Lego. |
| **CoreXY Belt Threading** | **Medium** | Dual-plane (`138 / 120 mm`) eliminates belt twists, but **both belts must have equal tension** or diagonal cuts will skew slightly. |
| **Wiring & Safety** | **Medium** | Crimping GX16-4 + JST connectors takes patience; **NEVER hot-plug steppers** and **always verify 12V vs 24V laser voltage**. |
| **Phase 1 Laser & Pen** | **Easy** | LightBurn / LaserGRBL works out-of-the-box with FluidNC / grblHAL over USB or Wi-Fi. |
| **Phase 2 PCB Milling** | **Challenging** | Belt-driven CoreXY (`10 mm` GT2) handles light copper isolation (`0.05 mm` depth, `200–350 mm/min`) very well, **NOT heavy aluminum/hardwood routing**. Keep Z stick-out minimal and ALWAYS run Z-probe height-mapping! |
