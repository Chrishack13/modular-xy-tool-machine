# Complete Wiring & Electronics Reference

This guide covers both the **Recommended Primary Controller (`MKS DLC32 v2.1` + `ESP32` + `FluidNC`)** and the **STM32 Alternative (`STM32F446RE` / `STM32F411` + `grblHAL`)**.

---

## 1. Primary Schematic: MKS DLC32 v2.1 (ESP32 + FluidNC)

![MKS DLC32 Wiring Schematic](../media/diagrams/wiring_schematic_mks_dlc32.png)

### 1.1 Power Bus & E-Stop (`16 AWG` Silicone Wire)
1. **230V AC → 24V 10A PSU:** Connect Line (`L`), Neutral (`N`), and Protective Earth (`PE`). Keep AC terminals covered with the PSU shroud!
2. **E-Stop Mushroom Switch (NC):** Wire in series on the **`+24V` positive feed** between the PSU `+V` terminal and the MKS DLC32 `DC IN +` screw terminal. Hitting the mushroom cuts `24V` instantly to motors, controller, and laser.
3. **12V Laser Exception:** If your diode laser is **12V** (check its label!), add a **24V → 12V 5A Buck Converter** and feed `+12V` directly to `GX16 Pin 1`. **CRITICAL:** Bond the `GND` of the 24V PSU, 12V Buck, MKS DLC32, and Laser at a single common ground!

### 1.2 Identifying Your NEMA 17 Stepper Coil Pairs (Never Guess!)
Your existing NEMA 17 motors may have non-standard wire colors. Before plugging them in:
1. Unplug the motor from everything.
2. Touch two motor wires together and spin the shaft by hand.
3. When you feel strong **magnetic resistance (detent cogging)**, those two wires are **Coil A (`1A / 1B`)**. The remaining two wires are **Coil B (`2A / 2B`)** (confirm with a multimeter: `~1.5–4.0 Ω` across a coil pair, infinite `OL` between separate coils).
4. Wire `1A, 1B, 2A, 2B` sequentially into the 4-pin JST-XH plug (`Motor A` → `X` slot, `Motor B` → `Y` slot).

> **CRITICAL RULE:** **NEVER disconnect or plug in a stepper motor cable while `24V` power is ON!** Doing so causes an inductive flyback spike that instantly destroys the `TMC2209` driver IC.

### 1.3 Tuning TMC2209 `Vref` Current
Set the small potentiometer on each TMC2209 **before** attaching motors (with `24V` on, multimeter `+` on pot screw, `-` on PSU `GND`):
$$\text{Vref} \approx I_{\text{RMS}} \times 1.0 \quad (\text{or } I_{\text{peak}} \times 0.71)$$
- For standard `1.5A` NEMA 17s: set **`Vref = 0.85 V – 0.95 V`** (`~0.9 A RMS`). Motors stay cool (`< 50°C`, safe for PETG mounts) while delivering strong CoreXY torque.
- Set microstepping jumpers under X, Y, Z slots to **`1/16`** (`MS1=HIGH, MS2=HIGH` or check board silkscreen — `80.0 steps/mm` assumes `1/16`).

### 1.4 GX16-4 Quick-Change Toolhead Umbilical Pinout

| GX16-4 Pin | Wire Gauge | Signal | Laser Mode | Phase 2 PCB CNC Mode |
| :---: | :---: | :--- | :--- | :--- |
| **Pin 1** | `18 AWG` (Red) | `+24V` (or `+12V` via Buck) | Laser Power `+V` | Spindle Power `+V` |
| **Pin 2** | `18 AWG` (Black) | `GND` (Common 0V) | Laser `GND` | Spindle `GND` + Probe Ref |
| **Pin 3** | `22 AWG` (Yellow) | `TTL PWM` (`GPIO 32`, `5 kHz`) | Laser `PWM` (`0–5V`) | Spindle Speed `PWM` |
| **Pin 4** | `22 AWG` (Green) | `Z-Probe` (`GPIO 22`) | Unused | Copper PCB Alligator Clip |
| *Aux Plug* | `22 AWG` (4-pin JST) | `Z-Axis Stepper` | Unplugged | Phase 2 3rd NEMA 17 |

### 1.5 Limit Switches (Normally Closed — Fail-Safe)
Wire every KW12-3 microswitch using **`COM` and `NC`** (leave `NO` unconnected):
- If a wire breaks or unplugs during homing, the machine immediately reads "triggered" and stops instead of crashing into the aluminum frame!
- **X-Min (`GPIO 36`):** Mounted on the left side of the moving X-gantry beam.
- **Y-Min (`GPIO 35`):** Mounted on the front of the Left Y-rail 2040 extrusion (`Y ≈ -185 mm`).
- **Z-Max (`GPIO 34`, Phase 2):** Mounted at the top of the Z-axis spindle frame.

---

## 2. STM32 Alternative Schematic (`STM32F446RE` / `F411` + `grblHAL`)

![STM32 grblHAL Wiring Schematic](../media/diagrams/wiring_schematic_stm32_grblhal.png)

Full pinout table, `3.3V → 5V` laser TTL level-shifter schematic, and `grblHAL` flashing instructions are documented in [`firmware/grblhal_stm32/README.md`](../firmware/grblhal_stm32/README.md).
