# STM32 Alternative Controller Guide — `grblHAL` on STM32F446RE / STM32F411CE

If you already have an **STM32F446RE Nucleo-64** or **STM32F411CE "Black Pill"** (or prefer building with an STM32 ecosystem), you can run **`grblHAL`** — a modern 32-bit, bare-metal, ultra-deterministic port of Grbl with native **CoreXY kinematics**, **Laser Mode (`$32=1`)**, **Z-Probing (`G38.2`)**, and **100+ kHz step rates**.

---

## 1. Recommended STM32 Boards & Driver Shield

| Option | MCU | Why It Works | Notes |
| :--- | :--- | :--- | :--- |
| **STM32F446RE Nucleo-64 + CNC Shield v3** | STM32F446RET6 (180 MHz) | Nucleo has **Arduino Uno R3 headers** that plug directly into a standard **CNC Shield v3** | **CRITICAL:** Bend/remove the `5V` header pin on the CNC Shield so `VDD` receives `3.3V` only! |
| **STM32F411CE Black Pill + Custom Protoboard** | STM32F411CEU6 (100 MHz) | Very compact & cheap (~€5) with USB-C DFU bootloader | Wire step/dir pins to 3× Pololu-style TMC2209 carrier sockets on perfboard |

> **Important 3.3V Logic Warning:** STM32 GPIOs are `3.3V` (many are 5V-tolerant inputs, **never 5V outputs**). Stepper drivers (`TMC2209`, `DRV8825`, `A4988`) work natively at `VDD = 3.3V`, **except** most diode laser TTL inputs expect `>= 4.5V` for full 100% power! Always add the `3.3V → 5V` non-inverting buffer (`74HCT125` or dual-transistor stage) shown in [`media/diagrams/wiring_schematic_stm32_grblhal.png`](../../media/diagrams/wiring_schematic_stm32_grblhal.png).

---

## 2. Pin Mapping (Nucleo-64 F446RE / CNC Shield v3 Board Map)

| Signal | Nucleo-64 Pin | CNC Shield v3 Label | Function |
| :--- | :--- | :--- | :--- |
| `X_STEP` | `PA10` | `D2` (`X.STEP`) | CoreXY Motor A Step |
| `Y_STEP` | `PB3` | `D3` (`Y.STEP`) | CoreXY Motor B Step |
| `Z_STEP` | `PB5` | `D4` (`Z.STEP`) | Phase 2 Z-Axis Step |
| `X_DIR` | `PB4` | `D5` (`X.DIR`) | CoreXY Motor A Dir |
| `Y_DIR` | `PB10` | `D6` (`Y.DIR`) | CoreXY Motor B Dir |
| `Z_DIR` | `PA8` | `D7` (`Z.DIR`) | Phase 2 Z-Axis Dir |
| `STEPPERS_EN` | `PA9` | `D8` (`EN`) | Active-Low Enable |
| `X_LIMIT` | `PC7` | `D9` (`X+ / X-`) | NC Switch + 100 nF filter |
| `Y_LIMIT` | `PB6` | `D10` (`Y+ / Y-`) | NC Switch + 100 nF filter |
| `SPINDLE_PWM` | `PA7` (`TIM3_CH2`) | `D11` (`Z+` on Grbl 1.1) | **3.3V → 5V Buffer → Laser TTL** |
| `Z_LIMIT` | `PA6` | `D12` (`SpnEn` / `Z_LIM`) | Phase 2 Z-Max Switch |
| `Z_PROBE` | `PC1` (`A4` / `SCL`) | `A5` (`Probe`) | Phase 2 Copper PCB Z-Probe |

---

## 3. Building & Flashing `grblHAL` (Zero Local Toolchain Pain)

1. Open the official **[grblHAL Web Builder](https://svn.io-engineering.com:8443/)**.
2. Select **Driver:** `STM32F4xx` → **Board:** `Nucleo-64 F446RE (CNC Shield)` or `BlackPill F411`.
3. Under **Kinematics**, check **CoreXY**.
4. Under **Features**, enable:
   - `Laser mode` / `M4 dynamic laser power`
   - `Soft limits` & `Homing`
5. Click **Generate & Download Firmware** (`.bin` / `.hex`).
6. Flash via **STM32CubeProgrammer** (ST-Link on Nucleo, or `BOOT0` USB DFU on Black Pill).

---

## 4. Essential Grbl Settings (`$$`) After Flashing

Send these commands via **LightBurn**, **LaserGRBL**, or **Universal Gcode Sender (115200 baud)**:

```gcode
$21=1        ; Hard limits ON
$22=1        ; Homing cycle ON
$23=3        ; Homing dir invert (seek X-min, Y-min)
$30=1000     ; Max laser/spindle PWM S-value
$31=0        ; Min PWM S-value
$32=1        ; Laser Mode ON (set $32=0 when using Phase 2 PCB CNC Spindle!)
$100=80.000  ; X steps/mm (20T GT2 + 1/16 microstep)
$101=80.000  ; Y steps/mm (20T GT2 + 1/16 microstep)
$102=400.000 ; Z steps/mm (Phase 2 T8x8 leadscrew; 1600 for T8x2)
$110=9000    ; X max rate (mm/min)
$111=9000    ; Y max rate (mm/min)
$120=1200    ; X accel (mm/sec^2)
$121=1200    ; Y accel (mm/sec^2)
$130=360     ; X max travel (mm)
$131=330     ; Y max travel (mm)
```
